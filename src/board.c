/* Caveman Ninja World ver.4 board, based on MAME 0.276 cninja_map,
 * deco104 and deco_irq. Original-ROM semantics use the CPU interpreter and
 * optional guarded translations; the program and game state are not patched.
 */
#include "board.h"
#include <string.h>

typedef struct {
    short source;
    unsigned char mapping[4],use_xor,use_nand;
} Deco104Port;
#include "deco104_table.inc"

Board board;
M68kCpu cpu;
unsigned board_poll_skipped_iterations;
unsigned board_native_iterations[CN_NATIVE_BLOCK_COUNT];
unsigned board_native_routine_instructions;
unsigned board_native_sprite_driver_instructions;
unsigned board_native_kernel_instructions[CN_KERNEL_COUNT];
unsigned board_native_function_instructions[CN_FUNCTION_COUNT];
unsigned board_native_function_entries[CN_FUNCTION_COUNT];
unsigned board_slice_executions,board_slice_fallbacks;
unsigned board_rom_bus_fetches;
static const unsigned char *program;
static unsigned short protection_ram[2][128],xor_value,nand_value;
static unsigned short latch_address,latch_data;
static unsigned char protection_bank,latch_valid;
static unsigned char raster_line,irq_control,raster_pending,vblank_pending;
static unsigned char in_vblank,line_active;
static int line_start_cycles;
#ifndef CN_FAST_POLLS
#define CN_FAST_POLLS 0
#endif
#ifndef CN_NATIVE_BLOCKS
#define CN_NATIVE_BLOCKS 0
#endif
#ifndef CN_SLICE_EXEC
#define CN_SLICE_EXEC 0
#endif
#ifndef CN_NATIVE_ROUTINES
#define CN_NATIVE_ROUTINES 0
#endif
#if !CN_NATIVE_ROUTINES
/* The diagnostic API remains linkable in a plain interpreter build. */
unsigned board_native_objects_instructions,board_native_objects_entries,board_native_objects_dispatches;
unsigned board_native_maps_instructions,board_native_maps_entries,board_native_maps_dispatches;
unsigned board_native_velocity_instructions,board_native_velocity_entries,board_native_velocity_dispatches;
unsigned board_native_body_chains,board_native_body_links;
#endif
#if CN_SLICE_EXEC && defined(__GNUC__)
/* The per-instruction selector must stay a leaf for ordinary PCs. Inlining
 * the rare loop bodies into it makes SH-2 save seven registers plus PR and
 * allocate their scratch stack before it can reject a nonmatching PC. */
#define CN_FUSION_NOINLINE __attribute__((noinline))
#else
#define CN_FUSION_NOINLINE
#endif
#if CN_SLICE_EXEC
static unsigned char slice_exec_enabled;
static unsigned char rom_bus_enabled;
#if CN_FAST_POLLS || CN_NATIVE_BLOCKS || CN_NATIVE_ROUTINES
/* Owned by board_execute_cycles' stack scope, never by the guest context. */
static unsigned char native_slice_callbacks_trusted;
#endif
#endif
#if CN_NATIVE_BLOCKS
static unsigned char native_blocks_enabled,native_signature_valid[CN_NATIVE_BLOCK_COUNT];
static const unsigned char native_sprite_signature[]={
    0x22,0xbc,0x01,0x80,0x00,0x00,0xd3,0xfc,0x00,0x00,0x00,0x08,
    0xb3,0xfc,0x00,0x1a,0x48,0x00,0x66,0xec,0x4e,0x75};
static const unsigned char native_stride_signature[]={
    0x2c,0x86,0x4d,0xee,0x00,0x80,0x51,0xcf,0xff,0xf8,0x4e,0x75};
#endif
#if CN_FAST_POLLS
static unsigned char fast_polls_enabled;
#endif
#if CN_FAST_POLLS || CN_NATIVE_ROUTINES
static unsigned char poll_signature_valid[2];
static const unsigned char poll_signature[2][20]={{
    0x06,0x79,0x00,0x01,0x00,0x18,0x4d,0x20,
    0x08,0xb9,0x00,0x02,0x00,0x18,0x4d,0x1c,
    0x67,0xee,0x4e,0x75
},{
    0x06,0x79,0x00,0x01,0x00,0x18,0x4d,0x22,
    0x08,0x39,0x00,0x03,0x00,0x1b,0xc1,0xc9,
    0x66,0xee,0x4e,0x75
}};
/* Both the conservative R01 fusion and R10 tail completion depend on the
 * same ROM/device contract. Validate it once, even when either is disabled
 * independently at runtime. */
static void prepare_native_polls(void)
{
    poll_signature_valid[0]=memcmp(program+0x1148u,poll_signature[0],20)==0;
    const Deco104Port *port=&deco104_ports[(0x1c8u^0x2a4u)>>1];
    poll_signature_valid[1]=memcmp(program+0x115cu,poll_signature[1],20)==0 &&
        port->source==-2 && !port->use_xor && !port->use_nand &&
        port->mapping[0]==0 && port->mapping[1]==16 &&
        port->mapping[2]==16 && port->mapping[3]==16;
}
#endif

static void update_irq(void)
{
    /* The raster outputs are independently asserted until ack/mask.
     * Changing the target affects future edges, not an asserted line. */
    m68k_set_irq(&cpu,vblank_pending?5:(raster_pending&2u)?4:(raster_pending&1u)?3:0);
}
static int interrupt_ack(M68kCpu *unused,int level)
{
    (void)unused;(void)level;
    /* The controller owns the level. CPU acknowledgement does not clear it. */
    return M68K_INT_ACK_AUTOVECTOR;
}
static unsigned short protection_read(unsigned address)
{
    /* The CNinja mapping passes an offset from 1bc000, not a full bus
     * address. Its A11..A13 end outside the 15-bit DECO address, so the
     * 16KiB CPU window mirrors the same 2KiB protection region. */
    unsigned offset=address&0x7ffu;
    if(latch_valid && offset==latch_address){latch_valid=0;return latch_data;}
    latch_valid=0;
    const Deco104Port *port=&deco104_ports[(offset^0x2a4u)>>1];
    unsigned value;
    if(port->source>=0)value=protection_ram[protection_bank][port->source>>1];
    else if(port->source==-1)value=board.pad;
    else if(port->source==-2)value=(board.system&~8u)|(in_vblank?8u:0u);
    else value=board.dip;
    unsigned result=deco104_wiring[port->mapping[0]][value&15u]
        |deco104_wiring[port->mapping[1]][(value>>4)&15u]
        |deco104_wiring[port->mapping[2]][(value>>8)&15u]
        |deco104_wiring[port->mapping[3]][value>>12];
    if(port->use_xor)result^=xor_value;
    if(port->use_nand)result&=~nand_value;
    if(port->source==0x66)protection_bank^=1;
    return (unsigned short)result;
}
static unsigned short combine(unsigned short previous,unsigned short value,unsigned short mask)
{return (unsigned short)((previous&~mask)|(value&mask));}
static void protection_write(unsigned address,unsigned short value,unsigned short mask)
{
    unsigned offset=address&0x7ffu;
    latch_address=(unsigned short)offset;latch_data=value;latch_valid=1;
    unsigned short *word=&protection_ram[protection_bank][(offset&255u)>>1];
    *word=combine(*word,value,mask);
    switch(offset&255u){
    case 0x42:xor_value=combine(xor_value,value,mask);break;
    case 0xee:nand_value=combine(nand_value,value,mask);break;
    case 0xa8:
        if(board.sound_count<sizeof(board.sounds))board.sounds[board.sound_count++]=(unsigned char)value;
        break;
    }
}
static unsigned short *video_word(unsigned address,int writing)
{
    if(address<0x140000u || address>=0x160000u)return 0;
    unsigned chip=(address-0x140000u)>>16,offset=address&0xffffu;
    if(offset<16u)return writing?&board.ctrl[chip][offset>>1]:0;
    if(offset>=0x4000u && offset<0x5000u)return &board.map[chip*2][(offset&0xfffu)>>1];
    if(offset>=0x6000u && offset<0x7000u)return &board.map[chip*2+1][(offset&0xfffu)>>1];
    if(offset>=0xc000u && offset<0xc800u)
        return writing||chip?&board.row[chip*2][(offset&0x7ffu)>>1]:0;
    if(offset>=0xe000u && offset<0xe800u)return &board.row[chip*2+1][(offset&0x7ffu)>>1];
    return 0;
}
static u16 read_word(M68kCpu *unused,u32 address)
{
    (void)unused;address&=0xffffffu;
    if(address<CN_PROGRAM_BYTES-1u)return m68k_rom_word(program+address);
    unsigned short *word=video_word(address,0);
    if(word)return *word;
    if(address>=0x184000u && address<0x188000u)return board.ram[(address&0x3fffu)>>1];
    if(address>=0x19c000u && address<0x19e000u)return board.pal[(address&0x1fffu)>>1];
    if(address>=0x1a4000u && address<0x1a4800u)return board.sprites[(address&0x7ffu)>>1];
    if(address>=0x1bc000u && address<0x1c0000u)return protection_read(address-0x1bc000u);
    if((address&~7u)==0x190000u){
        switch(address&6u){
        case 2:return (u16)(0xff00u|raster_line);
        case 4:raster_pending=0;update_irq();return 0xffff;
        case 6:{
            /* At instruction boundaries, 512 CPU clocks cover visible X.
             * Sub-instruction bus timing is outside this scanline model. */
            unsigned hblank=line_active && (unsigned)(m68k_cycles_run(&cpu)-line_start_cycles)>=512u;
            return (u16)(0xff80u|(vblank_pending<<4)|(raster_pending?0x20u:0u)|(in_vblank<<1)|hblank);
        }
        }
    }
    return 0xffff;
}
BoardMapGenerations board_map_generations={.epoch=1};
BoardPaletteGenerations board_palette_generations={.epoch=1};

static void advance_map_epoch(void)
{
    /* Zero sticks after the epoch itself wraps. Renderers then always
     * refresh, including a view left disabled for arbitrarily many writes. */
    if(board_map_generations.epoch)++board_map_generations.epoch;
}

void board_map_notify(unsigned plane,unsigned changed_bits)
{
    if(!changed_bits)return;
    unsigned wrapped=++board_map_generations.word[plane]==0;
    if(changed_bits&0xfffu)wrapped|=++board_map_generations.id[plane]==0;
    if(wrapped)advance_map_epoch();
}

static void advance_palette_epoch(void)
{
    /* Sticky zero prevents any old view matching after epoch wrap. */
    if(board_palette_generations.epoch)++board_palette_generations.epoch;
}

void board_palette_notify(unsigned changed_bits)
{
    if(changed_bits && ++board_palette_generations.word==0)
        advance_palette_epoch();
}

static void write_word(u32 address,u16 value,u16 mask)
{
    address&=0xffffffu;
    unsigned short *word=video_word(address,1);
    if(word){
        u16 previous=*word;
        *word=combine(previous,value,mask);
        /* Exactly the two 4 KiB map windows on each DECO16. */
        if((address&0xfed000u)==0x144000u)
            board_map_notify(((address>>15)&2u)|((address>>13)&1u),previous^*word);
        return;
    }
    if(address>=0x184000u && address<0x188000u)word=&board.ram[(address&0x3fffu)>>1];
    if(!word && address>=0x19c000u && address<0x19e000u){
        word=&board.pal[(address&0x1fffu)>>1];
        u16 previous=*word;
        *word=combine(previous,value,mask);
        board_palette_notify(previous^*word);
        return;
    }
    if(!word && address>=0x1a4000u && address<0x1a4800u)word=&board.sprites[(address&0x7ffu)>>1];
    if(word){*word=combine(*word,value,mask);return;}
    if(address>=0x1bc000u && address<0x1c0000u){protection_write(address-0x1bc000u,value,mask);return;}
    if(address==0x1b4000u){memcpy(board.display,board.sprites,sizeof(board.display));++board.dmas;return;}
    if((address&~7u)==0x190000u && (mask&255u)){
        switch(address&6u){
        case 0:irq_control=(unsigned char)value;if(value&2u)raster_pending=0;update_irq();break;
        case 2:raster_line=(unsigned char)value;break;
        case 4:vblank_pending=0;update_irq();break;
        }
    }
}
static u8 read_byte(M68kCpu *c,u32 address)
{
    /* IRQ registers occupy only the low lane. Reading the unmapped high
     * lane must not accidentally acknowledge a pending raster interrupt. */
    if((address&0xfffff9u)==0x190000u)return 0xff;
    u16 value=read_word(c,address&~1u);return (u8)((address&1u)?value:value>>8);
}
static u32 read_long(M68kCpu *c,u32 address)
{u32 high=read_word(c,address);return (high<<16)|read_word(c,address+2);}
static void write_byte(M68kCpu *c,u32 address,u8 value)
{(void)c;if(address&1u)write_word(address&~1u,value,255);else write_word(address,(u16)value<<8,0xff00);}
static void write_short(M68kCpu *c,u32 address,u16 value)
{(void)c;write_word(address,value,0xffff);}
static void write_long(M68kCpu *c,u32 address,u32 value)
{write_short(c,address,(u16)(value>>16));write_short(c,address+2,(u16)value);}

void board_get_devices(BoardDevices *state)
{
    memset(state,0,sizeof(*state));
    memcpy(state->ram,protection_ram,sizeof(protection_ram));
    state->xor_value=xor_value;state->nand_value=nand_value;
    state->latch_address=latch_address;state->latch_data=latch_data;
    state->bank=protection_bank;state->latch_valid=latch_valid;
    state->raster_line=raster_line;state->irq_control=irq_control;
    state->raster_pending=raster_pending;state->vblank_pending=vblank_pending;
    state->in_vblank=in_vblank;state->line_active=line_active;
    state->line_start_cycles=line_start_cycles;
}

void board_set_fast_polls(int enabled)
{
#if CN_FAST_POLLS
    fast_polls_enabled=enabled!=0;
#else
    (void)enabled;
#endif
}
void board_set_native_blocks(int enabled)
{
#if CN_NATIVE_BLOCKS
    native_blocks_enabled=enabled!=0;
#else
    (void)enabled;
#endif
}
void board_set_slice_exec(int enabled)
{
#if CN_SLICE_EXEC
    slice_exec_enabled=enabled!=0;
#else
    (void)enabled;
#endif
}
void board_set_rom_bus(int enabled)
{
#if CN_SLICE_EXEC
    rom_bus_enabled=enabled!=0;
#else
    (void)enabled;
#endif
}
#if CN_FAST_POLLS || CN_NATIVE_BLOCKS || CN_NATIVE_ROUTINES
static inline int native_cpu_state_is_unobserved(void)
{
    return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
       !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
       cpu.irq_level<=(int)((cpu.sr>>8)&7u);
}
static int execution_is_unobserved(void)
{
    return native_cpu_state_is_unobserved() &&
       !cpu.instr_hook_cb && !cpu.pc_changed_cb && !cpu.fc_cb && !cpu.wait_bus &&
       cpu.read8_cb==read_byte && cpu.read16_cb==read_word && cpu.read32_cb==read_long &&
       cpu.write8_cb==write_byte && cpu.write16_cb==write_short && cpu.write32_cb==write_long;
}
static inline int native_execution_is_unobserved(void)
{
#if CN_SLICE_EXEC
    if(native_slice_callbacks_trusted)return native_cpu_state_is_unobserved();
#endif
    return execution_is_unobserved();
}
#if CN_NATIVE_ROUTINES
static inline int native_routine_execution_is_unobserved(void)
{
    /* Callback identity is immutable only during the trusted board slice.
     * IRQ/SR/STOP/trace and transient operand/fault state remain live checks. */
#if CN_SLICE_EXEC
    if(native_slice_callbacks_trusted)
        return native_cpu_state_is_unobserved() &&
            !cpu.operand_program_space && !cpu.fault_bus_word_valid;
#endif
    return execution_is_unobserved() && cpu.int_ack==interrupt_ack &&
        !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
        !cpu.operand_program_space && !cpu.fault_bus_word_valid;
}
#endif
#endif
#if CN_NATIVE_BLOCKS
#include "native_sort.inc"
#include "native_palette_copy.inc"
#include "native_sprite_clear.inc"
#include "native_stage.inc"
#include "native_sprite.inc"
#include "native_object_scan.inc"
static CN_FUSION_NOINLINE int fuse_native_iterations(void)
{
    /* Original World ver4 loops, independently decoded with Ghidra and
     * instruction-profiled with Rocket68. Sort and sprite-packet kernels
     * publish the exact flags, last instruction and access/fault metadata,
     * including the final branch. The strided/stage loops retain a tail.
     * No scanline edge can occur within this slice.
     * Sprite data is ordinary RAM, not DMA; record fields may be only word
     * aligned, so each emulated longword is two native 16-bit writes. */
    if(!native_blocks_enabled || !native_execution_is_unobserved())return 0;
    if(cpu.pc==0x25d24u)return fuse_native_object_sort();
    if(cpu.pc==0x59au)return fuse_native_palette_copy();
    if(cpu.pc==0x446u || cpu.pc==0x44eu)return fuse_native_stage();
    if(cpu.pc==0x3294u || cpu.pc==0x32f0u)return fuse_native_sprite_packets();
    if(cpu.pc==0x315au)return fuse_native_object_scan();
    if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u)
        return fuse_native_sprite_clear();
    if(cpu.pc==0x11e14u){
        /* MOVE.L D6,(A6); LEA 128(A6),A6; DBF D7: 12+8+10=30.
         * A zero low counter terminates after the current original store;
         * every replaced DBF must still take its branch. */
        unsigned address=cpu.a_regs[6].l,count=cpu.d_regs[7].l&0xffffu;
        if(!native_signature_valid[CN_NATIVE_STRIDED_CLEAR] ||
           (address&1u) || address<0x184000u || address>0x187ffcu ||
           !count || cpu.cycles_remaining<=60)return 0;
        unsigned iterations=(unsigned)(cpu.cycles_remaining-1)/30u-1u;
        unsigned available=(0x187ffcu-address)/128u+1u;
        if(iterations>count)iterations=count;
        if(iterations>available)iterations=available;
        unsigned index=(address-0x184000u)/2u;
        u32 value=cpu.d_regs[6].l;
        for(unsigned i=0;i<iterations;i++,index+=64u){
            board.ram[index]=(u16)(value>>16);board.ram[index+1]=(u16)value;
        }
        cpu.a_regs[6].l=address+iterations*128u;
        cpu.d_regs[7].l=(cpu.d_regs[7].l&0xffff0000u)|(count-iterations);
        cpu.cycles_remaining-=(int)(iterations*30u);
        board_native_iterations[CN_NATIVE_STRIDED_CLEAR]+=iterations;
        return 1;
    }
    return 0;
}
#endif
#if CN_FAST_POLLS
static CN_FUSION_NOINLINE int fuse_poll_iterations(void)
{
    /* These are CNinja's original polling loops, each validated by all 20
     * bytes including its RTS. At 1148: ADDI.W 24 + BCLR 24 + BEQ 10.
     * At 115c: ADDI.W 24 + BTST 20 + BNE 10. Port 1bc1c8, after the read
     * address XOR, is table entry 036c: pure low input-B nibble, no bank,
     * XOR or NAND effects. With no pending latch its bit 3 is the fixed
     * scanline vblank level. A read that consumes a latch is never fused.
     * Only complete interior iterations are fused. At least one full
     * iteration remains in the interpreter, which recreates flags and
     * all instruction/fault metadata, even at counter wrap and overflow.
     * The IRQ scheduler never advances inside this scanline slice.
     * Ordinary memory callbacks have no observer or MMIO side effect.
     */
    if(!fast_polls_enabled || !native_execution_is_unobserved())return 0;
    unsigned cycles,counter;
    if(cpu.pc==0x1148u){
        if(!poll_signature_valid[0] || (board.ram[0xd1c/2]&0x0400u))return 0;
        cycles=58;counter=0xd20/2;
    }else if(cpu.pc==0x115cu){
        if(!poll_signature_valid[1] || latch_valid || !in_vblank)return 0;
        cycles=54;counter=0xd22/2;
    }else return 0;
    if(cpu.cycles_remaining<=(int)(2u*cycles))return 0;
    unsigned iterations=(unsigned)(cpu.cycles_remaining-1)/cycles-1u;
    board.ram[counter]=(unsigned short)(board.ram[counter]+iterations);
    cpu.cycles_remaining-=(int)(iterations*cycles);
    board_poll_skipped_iterations+=iterations;
    return 1;
}
#endif
#if CN_NATIVE_ROUTINES
#include "native_routines.inc"
#include "native_kernels.inc"
#include "native_title_wait.inc"
#include "native_sprite_driver.inc"
#include "native_functions.inc"
#endif
void board_set_native_routines(int enabled)
{
#if CN_NATIVE_ROUTINES
    native_routines_enabled=enabled!=0;
#else
    (void)enabled;
#endif
}
void board_set_native_kernels(int enabled)
{
#if CN_NATIVE_ROUTINES
    native_kernels_enabled=enabled!=0;
#else
    (void)enabled;
#endif
}
void board_set_native_functions(int enabled)
{
#if CN_NATIVE_ROUTINES
    native_functions_enabled=enabled!=0;
#else
    (void)enabled;
#endif
}
void board_set_native_bodies(int enabled)
{
#if CN_NATIVE_ROUTINES
    native_bodies_enabled=enabled!=0;
#else
    (void)enabled;
#endif
}
#if CN_FAST_POLLS || CN_NATIVE_BLOCKS || CN_NATIVE_ROUTINES
#include "native_dispatch.inc"
#if CN_SLICE_EXEC && CN_NATIVE_ROUTINES
#include "native_hot_control.inc"
#else
static inline int fuse_native_hot_control(void){return 0;}
#endif
#if CN_NATIVE_ROUTINES
#include "native_sprite_chain.inc"
#endif
static int board_fuse_step(M68kCpu *unused)
{
    (void)unused;
#if CN_NATIVE_BLOCKS && !CN_NATIVE_ROUTINES
    if(!native_dispatch_entry(cpu.pc) && !native_sort_tail_entry(cpu.pc))goto hot_fallback;
#else
    if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
#endif
#if CN_NATIVE_ROUTINES
    if(cpu.pc-0x3118u<0x2e8u){
        if(fuse_native_sprite_chain())return 1;
        goto hot_fallback;
    }
#endif
    /* One small selector rejects ordinary PCs before any kernel guards.
     * R10 completes polls; the existing bulk fusions keep priority over
     * the broader R09 translations and R11 active function bodies. */
    static const unsigned char entry_low_byte[256]={
        [0x48]=1,[0x50]=1,[0x58]=1,[0x5c]=1,[0x64]=1,[0x6c]=1,
        [0x4a]=1,[0x9a]=1,[0xe2]=1,[0x24]=1,[0x44]=1,[0x5a]=1,
        [0x84]=1,[0x14]=1,[0x46]=1,[0x4e]=1,[0x94]=1,[0xf0]=1,
        [0xba]=1,[0xc2]=1,[0xca]=1,[0xd2]=1,[0x4c]=1,[0x54]=1,[0xae]=1,
        [0x8a]=1,[0x90]=1,[0x96]=1,
        [0x72]=1,[0x76]=1,[0x7a]=1,[0x80]=1,[0x86]=1,[0x8c]=1,
        [0x3c]=1,[0x68]=1,[0xee]=1,
    };
    if(entry_low_byte[cpu.pc&255u]){
#if CN_NATIVE_ROUTINES
    if(fuse_native_kernels())return 1;
    if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
#endif
#if CN_FAST_POLLS
    if(cpu.pc==0x1148u || cpu.pc==0x115cu){
        if(fuse_poll_iterations())return 1;
        goto hot_fallback;
    }
#endif
#if CN_NATIVE_BLOCKS
    if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
       cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
       (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
       cpu.pc==0x315au)
       if(fuse_native_iterations())return 1;
#endif
    }
#if CN_NATIVE_BLOCKS
    if(cpu.pc-0x25d24u<=0x50u && fuse_native_sort_tail())return 1;
#endif
#if CN_NATIVE_ROUTINES
    if(cpu.pc-0x25d0cu<0x6cu){
        if(fuse_native_routines())return 1;
    }else if(fuse_native_functions())return 1;
#endif
hot_fallback:
    /* One shared tail keeps eligibility/fetch/decode out of every native
     * return path, while each old family retains its original first refusal. */
    return fuse_native_hot_control();
}
#endif
#if CN_SLICE_EXEC
static int slice_callbacks_are_trusted(void)
{
    /* The slice recovery target must remain valid until the slice returns.
     * Board callbacks never re-enter this CPU or replace its context. User
     * callbacks retain per-step recovery, including instruction observers
     * that may themselves use the public single-step/context APIs. */
    return !cpu.instr_hook_cb && !cpu.pc_changed_cb && !cpu.fc_cb && !cpu.wait_bus &&
       !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb && cpu.int_ack==interrupt_ack &&
       cpu.read8_cb==read_byte && cpu.read16_cb==read_word && cpu.read32_cb==read_long &&
       cpu.write8_cb==write_byte && cpu.write16_cb==write_short && cpu.write32_cb==write_long;
}
#endif
void board_execute_cycles(int cycles)
{
#if CN_SLICE_EXEC && (CN_FAST_POLLS || CN_NATIVE_BLOCKS || CN_NATIVE_ROUTINES)
    unsigned char previous_trust=native_slice_callbacks_trusted;
    native_slice_callbacks_trusted=0;
#endif
#if CN_SLICE_EXEC
    if(slice_exec_enabled){
        if(slice_callbacks_are_trusted()){
            ++board_slice_executions;
#if CN_FAST_POLLS || CN_NATIVE_BLOCKS || CN_NATIVE_ROUTINES
            M68kSliceCallback fuse=board_fuse_step;
            native_slice_callbacks_trusted=1;
#else
            M68kSliceCallback fuse=0;
#endif
            if(rom_bus_enabled){
                const M68kPlainRam ram={board.ram,0x184000u,sizeof(board.ram)};
                m68k_execute_sliced_mapped_bus(&cpu,cycles,fuse,program,CN_PROGRAM_BYTES,
                                               &ram,&board_rom_bus_fetches);
            }
            else m68k_execute_sliced_rom(&cpu,cycles,fuse,program,CN_PROGRAM_BYTES);
            goto finished;
        }
        ++board_slice_fallbacks;
    }
#endif
#if CN_FAST_POLLS || CN_NATIVE_BLOCKS || CN_NATIVE_ROUTINES
    if(0
#if CN_FAST_POLLS
       || fast_polls_enabled
#endif
#if CN_NATIVE_BLOCKS
       || native_blocks_enabled
#endif
#if CN_NATIVE_ROUTINES
       || native_routines_enabled
#endif
    ){
        m68k_modify_timeslice(&cpu,cycles);
        while(cpu.cycles_remaining>0){
            if(board_fuse_step(&cpu))continue;
            m68k_step(&cpu);
        }
        goto finished;
    }
#endif
    m68k_execute(&cpu,cycles);
#if CN_SLICE_EXEC || CN_FAST_POLLS || CN_NATIVE_BLOCKS || CN_NATIVE_ROUTINES
finished:
#if CN_SLICE_EXEC && (CN_FAST_POLLS || CN_NATIVE_BLOCKS || CN_NATIVE_ROUTINES)
    native_slice_callbacks_trusted=previous_trust;
#endif
    return;
#endif
}

void board_reset(unsigned char *rom,unsigned short dip)
{
    program=rom;memset(&board,0,sizeof(board));board_poll_skipped_iterations=0;
    advance_map_epoch();
    advance_palette_epoch();board_palette_generations.word=0;
    board_slice_executions=board_slice_fallbacks=0;
    board_rom_bus_fetches=0;
    board_native_routine_instructions=0;
    board_native_sprite_driver_instructions=0;
    memset(board_native_kernel_instructions,0,sizeof(board_native_kernel_instructions));
    memset(board_native_function_instructions,0,sizeof(board_native_function_instructions));
    memset(board_native_function_entries,0,sizeof(board_native_function_entries));
#if !CN_NATIVE_ROUTINES
    board_native_objects_instructions=board_native_objects_entries=board_native_objects_dispatches=0;
    board_native_maps_instructions=board_native_maps_entries=board_native_maps_dispatches=0;
    board_native_velocity_instructions=board_native_velocity_entries=board_native_velocity_dispatches=0;
    board_native_body_chains=board_native_body_links=0;
#endif
    memset(board_native_iterations,0,sizeof(board_native_iterations));
    memset(protection_ram,255,sizeof(protection_ram));
    xor_value=nand_value=latch_data=0;latch_address=0xffff;latch_valid=protection_bank=0;
    raster_line=raster_pending=vblank_pending=0;irq_control=2;in_vblank=1;line_active=0;line_start_cycles=0;
    board.pad=0xffff;board.system=0xfff7;board.dip=dip;
    m68k_init(&cpu,0,0);
    cpu.read8_cb=read_byte;cpu.read16_cb=read_word;cpu.read32_cb=read_long;
    cpu.write8_cb=write_byte;cpu.write16_cb=write_short;cpu.write32_cb=write_long;
    cpu.int_ack=interrupt_ack;
    m68k_reset(&cpu);
#if CN_SLICE_EXEC
    slice_exec_enabled=1;
    rom_bus_enabled=1;
#endif
#if CN_FAST_POLLS || CN_NATIVE_ROUTINES
    prepare_native_polls();
#endif
#if CN_NATIVE_ROUTINES
    prepare_native_routines();native_routines_enabled=1;prepare_native_kernels();
#if CN_SLICE_EXEC
    board_native_hot_control_instructions=0;
#endif
    prepare_native_title_wait();
    prepare_native_sprite_driver();
    prepare_native_functions();
#endif
#if CN_NATIVE_BLOCKS
    native_signature_valid[CN_NATIVE_SPRITE_CLEAR]=memcmp(program+0x484u,
        native_sprite_signature,sizeof(native_sprite_signature))==0;
    native_signature_valid[CN_NATIVE_STRIDED_CLEAR]=memcmp(program+0x11e14u,
        native_stride_signature,sizeof(native_stride_signature))==0;
    prepare_native_object_sort();
    prepare_native_palette_copy();
    prepare_native_stage();
    prepare_native_sprite_packets();
    prepare_native_object_scan();
    native_blocks_enabled=1;
#endif
#if CN_FAST_POLLS
    fast_polls_enabled=1;
#endif
}
void board_begin_scanline(unsigned line)
{
    line_active=1;in_vblank=(unsigned char)(line<8u || line>=248u);
    if(line==raster_line && line>=8u && line<248u && !(irq_control&2u)){
        raster_pending|=(irq_control&16u)?1u:2u;update_irq();
    }
    if(line==248u){vblank_pending=1;update_irq();}
    /* The physical line begins at the previous slice's nominal target.
     * An instruction may already have crossed that boundary, leaving
     * negative cycles_remaining. Its debt is horizontal time in this
     * line, not a reason to delay the HBlank edge. */
    line_start_cycles=cpu.target_cycles;
}

#if CN_SLICE_EXEC && CN_NATIVE_ROUTINES
/* Only native bodies run in an enlarged budget. Their admitted accesses can
 * observe protection latch/bank state and the fixed vblank level, but never
 * horizontal position or the IRQ controller. A refused suffix returns to the
 * ordinary scheduler before any unsupported instruction executes. Stage map
 * updates are excluded: their notification grouping depends on slice size. */
static CN_FUSION_NOINLINE unsigned native_event_scanlines(unsigned line)
{
    if(!slice_exec_enabled || !native_routines_enabled ||
       !native_cpu_state_is_unobserved() || !slice_callbacks_are_trusted() ||
       cpu.operand_program_space || cpu.fault_bus_word_valid ||
       cpu.cycles_remaining>0 || cpu.cycles_remaining<-(int)CN_CYCLES_PER_LINE ||
       cpu.pc==0x446u || cpu.pc==0x44eu || !native_dispatch_entry(cpu.pc))return 0;
    unsigned end=line<8u?8u:line<248u?248u:CN_LINES;
    if(!(irq_control&2u) && raster_line>line && raster_line<end &&
       raster_line>=8u && raster_line<248u)end=raster_line;
    if(end-line<=1u)return 0;
    int previous_target=cpu.target_cycles,previous_remaining=cpu.cycles_remaining;
    unsigned char previous_trust=native_slice_callbacks_trusted;
    native_slice_callbacks_trusted=1;
    m68k_modify_timeslice(&cpu,(int)((end-line)*CN_CYCLES_PER_LINE));
    unsigned progressed=0;
    while(cpu.cycles_remaining>0){
        if(cpu.pc==0x446u || cpu.pc==0x44eu || !board_fuse_step(&cpu))break;
        progressed=1;
    }
    native_slice_callbacks_trusted=previous_trust;
    if(!progressed){
        cpu.target_cycles=previous_target;cpu.cycles_remaining=previous_remaining;
        return 0;
    }
    if(cpu.cycles_remaining<=0){
        line_start_cycles=cpu.target_cycles-CN_CYCLES_PER_LINE;
        return end-line;
    }
    /* Publish the same containing physical line before ordinary execution.
     * Exact boundaries begin the next line with zero debt. A positive native
     * remainder proves that this line is still before the next board event. */
    int executed=cpu.target_cycles-cpu.cycles_remaining;
    unsigned completed=(unsigned)(executed-previous_target)/CN_CYCLES_PER_LINE;
    cpu.target_cycles=previous_target+(int)(completed*CN_CYCLES_PER_LINE);
    cpu.cycles_remaining=cpu.target_cycles-executed;
    if(completed)board_begin_scanline(line+completed);
    board_execute_cycles(CN_CYCLES_PER_LINE);
    return completed+1u;
}

/* A proved waiting kernel cannot observe the intervening horizontal edges.
 * Admit only unchanged loop conditions and stop before the next different
 * board event. The ordinary kernels still execute every original cycle. */
static unsigned native_idle_scanlines(unsigned line)
{
    unsigned which,phase=0;
    switch(cpu.pc){
    case 0x1148u:case 0x1150u:which=0;break;
    case 0x1158u:if(!(cpu.sr&4u))return 1;which=0;break;
    case 0x115cu:case 0x1164u:which=1;break;
    case 0x116cu:if(cpu.sr&4u)return 1;which=1;break;
    case 0x225bau:which=2;break;
    case 0x225c2u:which=2;phase=20;break;
    case 0x225cau:which=2;phase=40;break;
    case 0x225d2u:if(!(cpu.sr&4u))return 1;which=2;phase=60;break;
    case 0x2264cu:which=2;phase=70;break;
    case 0x22654u:if(!(cpu.sr&4u))return 1;which=2;phase=90;break;
    case 0x226aeu:which=2;phase=100;break;
    default:return 1;
    }
    if(which<2u){
        if(!poll_signature_valid[which])return 1;
        if(which?(!in_vblank || latch_valid):(board.ram[0xd1c/2]&0x400u))return 1;
    }else if(!native_title_wait_valid || (board.ram[0xd0a/2]&0x8080u) ||
             !(cpu.d_regs[7].l&0xffffu))return 1;
    if(!slice_exec_enabled || !native_routines_enabled || !native_kernels_enabled ||
       !native_cpu_state_is_unobserved() || !slice_callbacks_are_trusted() ||
       cpu.operand_program_space || cpu.fault_bus_word_valid ||
       cpu.cycles_remaining>0 || cpu.cycles_remaining<-(int)CN_CYCLES_PER_LINE)
        return 1;
    unsigned end=line<8u?8u:line<248u?248u:CN_LINES;
    if(!(irq_control&2u) && raster_line>line && raster_line<end &&
       raster_line>=8u && raster_line<248u)
        end=raster_line;
    unsigned span=end-line;
    if(which==2u){
        /* A terminating DBF must remain under the original scheduler. End
         * no later than the last proved taken DBF, including carried debt. */
        unsigned safe=(cpu.d_regs[7].l&0xffffu)*110u-phase;
        unsigned lines=(safe+(unsigned)-cpu.cycles_remaining)/CN_CYCLES_PER_LINE;
        if(span>lines)span=lines;
    }
    return span>1u?span:1u;
}
#endif

void board_step(unsigned short pad,unsigned short system)
{
    board.pad=pad;board.system=system;board.sound_count=0;
    /* Keep the signed core timeslice accumulator bounded. Negative residual
     * cycles still carry over: no original instruction or debt is dropped. */
    cpu.target_cycles=0;
    for(unsigned line=0;line<CN_LINES;){
        board_begin_scanline(line);
        unsigned span=1;
#if CN_SLICE_EXEC && CN_NATIVE_ROUTINES
        span=native_event_scanlines(line);
        if(span){line+=span;continue;}
        span=native_idle_scanlines(line);
#endif
        board_execute_cycles((int)(span*CN_CYCLES_PER_LINE));
        /* Skipped boundaries had no event or beam-position access, but the
         * public device snapshot still names the final physical scanline. */
        if(span>1u)line_start_cycles=cpu.target_cycles-CN_CYCLES_PER_LINE;
        line+=span;
    }
    line_active=0;++board.ticks;
}
