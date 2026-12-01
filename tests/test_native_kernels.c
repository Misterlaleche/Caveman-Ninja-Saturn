/* Compare the original interpreter with the real-ROM object/tile kernels.
 * The recovery jmp_buf is private to each host invocation. All remaining
 * CPU bytes, board RAM/registers and device state must match. */
#include "board.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifndef CN_NATIVE_KERNELS_API
enum { CN_KERNEL_OBJECT_WALK, CN_KERNEL_TILE_QUERY, CN_KERNEL_COUNT };
static unsigned board_native_kernel_instructions[CN_KERNEL_COUNT];
static void board_set_native_kernels(int enabled) { (void)enabled; }
#endif

static unsigned char rom[CN_PROGRAM_BYTES];
static unsigned checks, observer_calls, observer_hash;
static const unsigned entries[]={0x3354a,0x3359a,0x335e2,0x33624,0x3366c,0x11e44,0x1145a};
enum { COLLISION=5, TILE=6 };
enum { NORMAL, FIRST_ODD, LAST_LONG, CROSS_EDGE, ALIAS, PROTECTION,
       SECOND_ODD, SECOND_CROSS, SECOND_ALIAS, SECOND_PROTECTION,
       ROM_PAYLOAD, SPRITE_PAYLOAD, OVERLAP, ROM_TABLE, SPRITE_TABLE,
       ZERO_PAYLOAD, NEGATIVE_PAYLOAD };

typedef struct {
    unsigned site, seed, cycles, debt, count, first_active, layout, guard;
    unsigned mutate, high_pc, sliced, routines_off, kernels_off;
} Case;
typedef struct {
    M68kCpu cpu;
    Board board;
    BoardDevices devices;
    unsigned calls, hash;
} Result;
static Result reference, optimized;

static unsigned mix(unsigned x)
{
    x^=x>>16;x*=0x7feb352du;x^=x>>15;x*=0x846ca68bu;
    return x^(x>>16);
}
static void record(unsigned x)
{ ++observer_calls;observer_hash=(observer_hash^x)*16777619u; }
static void instruction(M68kCpu *c,u32 pc) { record(pc);record(c->sr); }
static void changed(M68kCpu *c,u32 pc) { (void)c;record(pc); }
static void fc(M68kCpu *c,unsigned value) { (void)c;record(value); }
static int wait_bus(M68kCpu *c,u32 addr,M68kSize size,bool write)
{ (void)c;record(addr);record((unsigned)size+write);return 2; }
static M68kRead16Callback ordinary_read;
static u16 read_observer(M68kCpu *c,u32 addr) { record(addr);return ordinary_read(c,addr); }
static int ack(M68kCpu *c,int level) { (void)c;record((unsigned)level);return M68K_INT_ACK_AUTOVECTOR; }
static void reset_hook(M68kCpu *c) { record(c->pc); }
static int tas_hook(M68kCpu *c) { record(c->pc);return 1; }
static int illegal_hook(M68kCpu *c,int op) { (void)c;record((unsigned)op);return 0; }
static void guarded(unsigned guard)
{
    switch(guard){
    case 1:cpu.instr_hook_cb=instruction;break;
    case 2:cpu.pc_changed_cb=changed;break;
    case 3:cpu.fc_cb=fc;break;
    case 4:cpu.wait_bus=wait_bus;break;
    case 5:ordinary_read=cpu.read16_cb;cpu.read16_cb=read_observer;break;
    case 6:cpu.int_ack=ack;break;
    case 7:cpu.reset_cb=reset_hook;break;
    case 8:cpu.tas_cb=tas_hook;break;
    case 9:cpu.illg_cb=illegal_hook;break;
    case 10:cpu.sr|=0x8000;break;
    case 11:cpu.sr&=(u16)~0x700;cpu.irq_level=5;break;
    case 12:cpu.nmi_pending=true;break;
    case 13:cpu.trace_pending=true;break;
    case 14:cpu.model=M68K_MODEL_68010;break;
    case 15:cpu.stopped=true;break;
    case 16:cpu.operand_program_space=true;break;
    case 17:cpu.fault_bus_word_valid=true;break;
    }
}
static void setup_walk(Case t)
{
    unsigned address=0x184800;
    switch(t.layout){
    case FIRST_ODD:address++;break; /* BTST.B permits odd addresses. */
    case LAST_LONG:address=0x187fff;break;
    case CROSS_EDGE:address=0x188000;break;
    case ALIAS:address|=0x1000000u;break;
    case PROTECTION:address=0x1bc000;break;
    }
    cpu.a_regs[t.site==COLLISION?1:0].l=address;
    unsigned d=t.site==COLLISION?2:0;
    cpu.d_regs[d].l=(cpu.d_regs[d].l&0xffff0000u)|t.count;
    for(unsigned i=0;i<16 && address>=0x184000u && address<0x188000u;i++,address+=128){
        unsigned value=mix(t.seed+i)&127u;
        cpu.write8_cb(&cpu,address,(u8)(value|(i==t.first_active?128u:0u)));
    }
}
static void setup_tile(Case t)
{
    /* Choose an ordinary table cell under signed coordinates. Adjacent
     * longwords contain different data, catching incorrect index arithmetic. */
    int x=(int)(short)cpu.d_regs[3].l, y=(int)(short)cpu.d_regs[2].l;
    int col=(x<0?(x-255)/256:x/256)*4, row=(y<0?(y-255)/256:y/256)*32;
    unsigned table=0x185400,tile=0x186800;
    unsigned offset=(((unsigned)y&0xf0u)*4)+(((unsigned)x&0xf0u)/4);
    switch(t.layout){
    case FIRST_ODD:table++;break;
    case LAST_LONG:table=0x187ffc;tile=0x187ffc-offset;break;
    case CROSS_EDGE:table=0x187ffe;break;
    case ALIAS:table|=0x1000000u;break;
    case PROTECTION:table=0x1bc000;break;
    case SECOND_ODD:tile++;break;
    case SECOND_CROSS:tile=0x187ffeu-offset;break;
    case SECOND_ALIAS:tile|=0x1000000u;break;
    case SECOND_PROTECTION:tile=0x1bc000-offset;break;
    case ROM_PAYLOAD:tile=0x60000;break;
    case SPRITE_PAYLOAD:tile=0x1a4000;break;
    case OVERLAP:tile=table-offset;break;
    case ROM_TABLE:table=0xbd64a;break; /* original bank-selected tile table */
    case SPRITE_TABLE:table=0x1a4200;break;
    case ZERO_PAYLOAD:cpu.write32_cb(&cpu,tile+offset,0);break;
    case NEGATIVE_PAYLOAD:cpu.write32_cb(&cpu,tile+offset,0x80000000u);break;
    }
    cpu.a_regs[2].l=table-(unsigned)(row+col);
    if(((table>=0x184000 && table<=0x187ffc) || table==0x1a4200) && !(table&1u))
        cpu.write32_cb(&cpu,table,tile);
}
static unsigned run(Case t,int native,Result *result)
{
    board_reset(rom,CN_DEFAULT_DIP);
    board_set_native_blocks(0);board_set_fast_polls(0);
    board_set_slice_exec(native && t.sliced);
    board_set_native_routines(native && !t.routines_off);
    board_set_native_kernels(native && !t.kernels_off);
    for(unsigned i=0;i<8192;i++)board.ram[i]=(u16)mix(t.seed+i);
    for(unsigned i=0;i<1024;i++)board.sprites[i]=(u16)mix(~t.seed+i);
    for(unsigned i=0;i<8;i++){
        cpu.a_regs[i].l=0x184100u+i*0x80u;
        cpu.d_regs[i].l=mix(t.seed+i);
    }
    if(t.seed<8){
        static const unsigned boundary[]={0,1,0x7fff,0x8000,0xffff,0xff0,0xfff0,0x8001};
        cpu.d_regs[2].l=(cpu.d_regs[2].l&0xffff0000u)|boundary[t.seed];
        cpu.d_regs[3].l=(cpu.d_regs[3].l&0xffff0000u)|boundary[7-t.seed];
    }
    cpu.a_regs[7].l=cpu.ssp=0x187e00;cpu.usp=0x187d00;
    cpu.write32_cb(&cpu,cpu.ssp,0x1148); /* stable execution after RTS */
    cpu.write16_cb(&cpu,0x1bc000,0x5aa5);
    if(t.site==TILE)setup_tile(t);else setup_walk(t);
    cpu.pc=entries[t.site]|t.high_pc;cpu.sr=(u16)(0x2700|(t.seed&31u));
    cpu.ppc=0x234567;cpu.ir=0x9876;cpu.fault_pc=0xabcdef;cpu.fault_pc_valid=true;
    cpu.fault_address=0x654321;cpu.fault_ir=0x1234;cpu.fault_ssw=0x7654;cpu.fault_bus_word=0x9876;
    cpu.exception_thrown=7;cpu.fault_program_access=true;cpu.fault_valid=true;
    cpu.in_address_error=true;cpu.in_bus_error=true;cpu.group0_fault=true;
    cpu.fault_trap_active=true;cpu.memory_callback_state=1;
    cpu.cycles_remaining=-(int)t.debt;cpu.target_cycles=0;
    board_begin_scanline(8);guarded(t.guard);
    observer_hash=2166136261u;observer_calls=0;
    board_execute_cycles((int)t.cycles);
    result->cpu=cpu;
    memset(result->cpu.fault_trap,0,sizeof(result->cpu.fault_trap));
    result->board=board;board_get_devices(&result->devices);
    result->calls=observer_calls;result->hash=observer_hash;
    return board_native_kernel_instructions[t.site==TILE?CN_KERNEL_TILE_QUERY:CN_KERNEL_OBJECT_WALK];
}
static unsigned compare(Case t,int expected_count)
{
    if(t.mutate)rom[t.mutate]^=1;
    unsigned off=run(t,0,&reference), on=run(t,1,&optimized);
    if(t.mutate)rom[t.mutate]^=1;
    ++checks;
    if(off || memcmp(&reference,&optimized,sizeof(reference)) ||
       (expected_count>=0 && on!=(unsigned)expected_count)){
        fprintf(stderr,"FAIL pc=%x cycles=%u debt=%u seed=%x count=%x active=%u layout=%u guard=%u mutation=%x sliced=%u native=%u expected=%d\n",
                entries[t.site]|t.high_pc,t.cycles,t.debt,t.seed,t.count,t.first_active,
                t.layout,t.guard,t.mutate,t.sliced,on,expected_count);
        fprintf(stderr,"PC %x/%x SR %x/%x debt %d/%d fault PC %x/%x valid %d/%d\n",
                reference.cpu.pc,optimized.cpu.pc,reference.cpu.sr,optimized.cpu.sr,
                reference.cpu.cycles_remaining,optimized.cpu.cycles_remaining,
                reference.cpu.fault_pc,optimized.cpu.fault_pc,
                reference.cpu.fault_pc_valid,optimized.cpu.fault_pc_valid);
        exit(1);
    }
    return on;
}
int main(void)
{
    FILE *f=fopen("data/regions/maincpu.bin","rb");
    if(!f || fread(rom,1,sizeof rom,f)!=sizeof rom || fgetc(f)!=EOF){
        fprintf(stderr,"requires the World v4 original program ROM\n");return 1;
    }
    fclose(f);
    unsigned missed=0;
    for(unsigned site=0;site<=TILE;site++){
        Case t={.site=site,.cycles=site==TILE?134u:site==COLLISION?40u:48u,
                .seed=31,.sliced=1,.count=2,.first_active=99};
        unsigned retired=compare(t,-1),expected=site==TILE?14u:4u;
        if(retired!=expected){
            fprintf(stderr,"missing kernel at %05x: retired %u expected %u\n",entries[site],retired,expected);
            ++missed;
        }
    }
    if(missed)return 1;
    for(unsigned site=0;site<=TILE;site++){
        unsigned full=site==TILE?134u:site==COLLISION?40u:48u;
        Case t={.site=site,.cycles=full,.seed=31,.sliced=1,.count=2,.first_active=99};
        compare(t,site==TILE?14:4);
        t.sliced=0;compare(t,site==TILE?14:4);t.sliced=1;
        t.routines_off=1;compare(t,0);t.routines_off=0;
        t.kernels_off=1;compare(t,0);t.kernels_off=0;
        t.high_pc=0x1000000u;compare(t,0);t.high_pc=0;
        for(unsigned g=1;g<=17;g++){t.guard=g;compare(t,0);}t.guard=0;
        /* Last byte of a skipped instruction is part of its signature. */
        static const unsigned tails[]={0x33585,0x335cf,0x33617,0x3365f,0x336a7,0x11e83,0x11481};
        t.mutate=tails[site];compare(t,0);
        t.mutate=entries[site]+3;compare(t,0);t.mutate=0;
        for(unsigned n=0;n<=full+6u;n++){
            t.cycles=n;t.debt=n%5;t.seed=n;t.sliced=n&1;compare(t,-1);
        }
        t.debt=0;t.sliced=1;
        for(unsigned n=0;n<96;n++){
            t.cycles=site==TILE?full:full*(n%8u+1u)+4;
            t.seed=n;t.count=n%3==0?0xffff:n%6;t.first_active=n%9;
            compare(t,site==TILE?14:-1);
        }
        t.count=4;t.first_active=99;t.seed=0;t.cycles=full;
        if(site==TILE){
            for(unsigned layout=FIRST_ODD;layout<=NEGATIVE_PAYLOAD;layout++){
                t.layout=layout;
                int safe=layout==LAST_LONG || layout>=ROM_PAYLOAD;
                compare(t,safe?14:0);
            }
        }else{
            t.first_active=0;compare(t,0);
            t.cycles=full*3;t.first_active=2;compare(t,8);
            t.count=0;t.first_active=99;t.cycles=full+4;compare(t,4);
            t.count=0xffff;t.cycles=full;compare(t,4);
            t.layout=FIRST_ODD;compare(t,4);
            t.layout=LAST_LONG;t.cycles=full*2;compare(t,4);
            t.cycles=full;
            for(unsigned layout=CROSS_EDGE;layout<=PROTECTION;layout++){t.layout=layout;compare(t,0);}
        }
    }
    printf("object/tile kernels: %u complete-state comparisons, six walker entries and one tile entry accelerated\n",checks);
    return 0;
}
