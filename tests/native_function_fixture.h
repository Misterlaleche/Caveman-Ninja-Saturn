/* Test-only complete-state restoration. Include the actual board in this TU
 * so private device latches can be restored without adding a product API. */
#ifndef CN_NATIVE_FUNCTION_FIXTURE_H
#define CN_NATIVE_FUNCTION_FIXTURE_H
#include "../src/board.c"
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>

#ifndef CN_NATIVE_FUNCTIONS_API
enum { CN_FUNCTION_MOVEMENT, CN_FUNCTION_COLLISION, CN_FUNCTION_COUNT };
static unsigned board_native_function_instructions[CN_FUNCTION_COUNT];
static unsigned board_native_function_entries[CN_FUNCTION_COUNT];
static void board_set_native_functions(int enabled) { (void)enabled; }
#endif

typedef struct {
    M68kCpu cpu;
    Board board;
    BoardDevices devices;
    unsigned observer_calls,observer_hash;
} NfState;
static unsigned char nf_rom[CN_PROGRAM_BYTES];
static unsigned nf_checks,nf_observer_calls,nf_observer_hash;
static NfState nf_reference,nf_actual;

static inline unsigned nf_mix(unsigned x)
{x^=x>>16;x*=0x7feb352du;x^=x>>15;x*=0x846ca68bu;return x^(x>>16);}
static inline void nf_record(unsigned x)
{++nf_observer_calls;nf_observer_hash=(nf_observer_hash^x)*16777619u;}
static void nf_instruction(M68kCpu *c,u32 pc) {nf_record(pc);nf_record(c->sr);}
static void nf_changed(M68kCpu *c,u32 pc) {(void)c;nf_record(pc);}
static void nf_fc(M68kCpu *c,unsigned value) {(void)c;nf_record(value);}
static int nf_wait(M68kCpu *c,u32 address,M68kSize size,bool writing)
{(void)c;nf_record(address);nf_record((unsigned)size+writing);return 2;}
static u16 nf_read_observer(M68kCpu *c,u32 address)
{nf_record(address);return read_word(c,address);}
static int nf_ack(M68kCpu *c,int level)
{(void)c;nf_record((unsigned)level);return M68K_INT_ACK_AUTOVECTOR;}
static void nf_reset_hook(M68kCpu *c) {nf_record(c->pc);}
static int nf_tas(M68kCpu *c) {nf_record(c->pc);return 1;}
static int nf_illegal(M68kCpu *c,int opcode) {(void)c;nf_record((unsigned)opcode);return 0;}
static inline void nf_guard(unsigned guard)
{
    switch(guard){
    case 1:cpu.instr_hook_cb=nf_instruction;break;
    case 2:cpu.pc_changed_cb=nf_changed;break;
    case 3:cpu.fc_cb=nf_fc;break;
    case 4:cpu.wait_bus=nf_wait;break;
    case 5:cpu.read16_cb=nf_read_observer;break;
    case 6:cpu.int_ack=nf_ack;break;
    case 7:cpu.reset_cb=nf_reset_hook;break;
    case 8:cpu.tas_cb=nf_tas;break;
    case 9:cpu.illg_cb=nf_illegal;break;
    case 10:cpu.sr|=0x8000;break;
    case 11:cpu.sr&=(u16)~0x700u;cpu.irq_level=5;break;
    case 12:cpu.nmi_pending=true;break;
    case 13:cpu.trace_pending=true;break;
    case 14:cpu.model=M68K_MODEL_68010;break;
    case 15:cpu.stopped=true;break;
    case 16:cpu.operand_program_space=true;break;
    case 17:cpu.fault_bus_word_valid=true;break;
    case 18:board_set_native_functions(0);break;
    case 19:board_set_native_routines(0);break;
    }
}
static inline void nf_save(NfState *out)
{
    memset(out,0,sizeof(*out));out->cpu=cpu;
    memset(out->cpu.fault_trap,0,sizeof(out->cpu.fault_trap));
    out->board=board;board_get_devices(&out->devices);
    out->observer_calls=nf_observer_calls;out->observer_hash=nf_observer_hash;
}
static inline void nf_restore(const NfState *in)
{
    board_reset(nf_rom,CN_DEFAULT_DIP);
    memcpy(&cpu,&in->cpu,offsetof(M68kCpu,wait_bus));
    board=in->board;
    const BoardDevices *d=&in->devices;
    memcpy(protection_ram,d->ram,sizeof(protection_ram));
    xor_value=d->xor_value;nand_value=d->nand_value;
    latch_address=d->latch_address;latch_data=d->latch_data;
    protection_bank=d->bank;latch_valid=d->latch_valid;
    raster_line=d->raster_line;irq_control=d->irq_control;
    raster_pending=d->raster_pending;vblank_pending=d->vblank_pending;
    in_vblank=d->in_vblank;line_active=d->line_active;line_start_cycles=d->line_start_cycles;
    nf_observer_calls=0;nf_observer_hash=2166136261u;
}
static inline void nf_load_rom(void)
{
    (void)board_native_function_entries;
    FILE *f=fopen("data/regions/maincpu.bin","rb");
    if(!f || fread(nf_rom,1,sizeof(nf_rom),f)!=sizeof(nf_rom) || fgetc(f)!=EOF){
        fputs("requires original World v4 program ROM\n",stderr);exit(2);
    }
    fclose(f);
}
static inline void nf_default(unsigned pc,unsigned seed)
{
    board_reset(nf_rom,CN_DEFAULT_DIP);
    for(unsigned i=0;i<8192;i++)board.ram[i]=(u16)nf_mix(seed+i);
    for(unsigned i=0;i<1024;i++)board.sprites[i]=(u16)nf_mix(~seed+i);
    for(unsigned i=0;i<8;i++){
        cpu.a_regs[i].l=0x184800u+i*0x100u;
        cpu.d_regs[i].l=nf_mix(seed+i);
    }
    cpu.a_regs[7].l=cpu.ssp=0x187e00;cpu.usp=0x187d00;
    write_long(&cpu,cpu.a_regs[7].l,0x1148);
    cpu.pc=pc;cpu.sr=(u16)(0x2700u|(seed&31u));
    cpu.ppc=0x234566;cpu.ir=0x9876;cpu.fault_pc=0xabcdef;cpu.fault_pc_valid=true;
    cpu.fault_address=0x654321;cpu.fault_ir=0x1234;cpu.fault_ssw=0x7654;
    cpu.fault_bus_word=0x9876;cpu.exception_thrown=7;
    cpu.fault_program_access=true;cpu.fault_valid=true;
    cpu.in_address_error=true;cpu.in_bus_error=true;cpu.group0_fault=true;
    cpu.fault_trap_active=true;cpu.memory_callback_state=1;
    cpu.cycles_remaining=0;cpu.target_cycles=0;
    board_begin_scanline(8);
    nf_observer_calls=0;nf_observer_hash=2166136261u;
}
static inline unsigned nf_run(const NfState *in,int native,int cycles,
                              unsigned guard,int sliced,unsigned family,NfState *out)
{
    nf_restore(in);
    board_set_fast_polls(native);board_set_native_blocks(native);
    board_set_native_routines(native);board_set_native_kernels(native);
    board_set_native_functions(native);board_set_slice_exec(native && sliced);
    nf_guard(guard);
    board_execute_cycles(cycles);nf_save(out);
    return board_native_function_instructions[family];
}
/* Removing a native body must fail its activity assertion. A wrong branch,
 * write, cycle, CCR or fault field must fail the independent full-state run. */
static inline unsigned nf_compare(const NfState *in,int cycles,unsigned guard,
                                  int sliced,unsigned family,int minimum)
{
    unsigned off=nf_run(in,0,cycles,guard,sliced,family,&nf_reference);
    unsigned on=nf_run(in,1,cycles,guard,sliced,family,&nf_actual);
    ++nf_checks;
    if(off || memcmp(&nf_reference,&nf_actual,sizeof(nf_reference)) ||
       (minimum>=0 && (minimum?on<(unsigned)minimum:on!=0))){
        fprintf(stderr,"native function mismatch at pc=%06x cycles=%d guard=%u sliced=%d family=%u retired=%u min=%d\n",
                in->cpu.pc,cycles,guard,sliced,family,on,minimum);
        fprintf(stderr,"PC %x/%x SR %x/%x cycles %d/%d PPC %x/%x IR %x/%x faultPC %x/%x valid%d/%d\n",
                nf_reference.cpu.pc,nf_actual.cpu.pc,nf_reference.cpu.sr,nf_actual.cpu.sr,
                nf_reference.cpu.cycles_remaining,nf_actual.cpu.cycles_remaining,
                nf_reference.cpu.ppc,nf_actual.cpu.ppc,nf_reference.cpu.ir,nf_actual.cpu.ir,
                nf_reference.cpu.fault_pc,nf_actual.cpu.fault_pc,
                nf_reference.cpu.fault_pc_valid,nf_actual.cpu.fault_pc_valid);
        const unsigned char *a=(const unsigned char *)&nf_reference;
        const unsigned char *b=(const unsigned char *)&nf_actual;
        for(size_t i=0;i<sizeof(nf_reference);i++)if(a[i]!=b[i]){
            fprintf(stderr,"first differing state byte %zu: %02x/%02x\n",i,a[i],b[i]);break;
        }
        exit(1);
    }
    return on;
}
/* Raw records are expanded from the verified private .entries.gz captures.
 * Header and context sizes are checked before any restoration. */
static inline int nf_read_capture(FILE *file,NfState *out,unsigned *tick)
{
    u32 header[4];size_t n=fread(header,1,sizeof(header),file);
    if(!n && !ferror(file))return 0;
    if(n!=sizeof(header) || header[3]!=offsetof(M68kCpu,wait_bus)+sizeof(Board)+sizeof(BoardDevices)){
        fputs("unsupported or truncated entry capture header\n",stderr);exit(2);
    }
    memset(out,0,sizeof(*out));
    if(fread(&out->cpu,1,offsetof(M68kCpu,wait_bus),file)!=offsetof(M68kCpu,wait_bus) ||
       fread(&out->board,1,sizeof(Board),file)!=sizeof(Board) ||
       fread(&out->devices,1,sizeof(BoardDevices),file)!=sizeof(BoardDevices) ||
       out->cpu.pc!=header[1] || out->board.ticks!=header[0] || out->cpu.memory){
        fputs("invalid entry capture context\n",stderr);exit(2);
    }
    *tick=header[0];return 1;
}
#endif
