/* Include the real board so compiler instrumentation can count private guard
 * and family entries without changing production code. Compile this one file
 * with -finstrument-functions; link the ordinary core, not board.c again.
 * State is always compared with the unfused single-step interpreter. */
#include "../src/board.c"
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>

typedef struct {
    M68kCpu cpu;
    Board board;
    BoardDevices devices;
    unsigned events,hash;
} Result;
typedef struct { unsigned pc,budget,guard,dynamic,mode; int debt; } Case;
static unsigned char test_rom[CN_PROGRAM_BYTES];
static Result expected,actual;
static unsigned checks,failures,events,event_hash,probe_enabled;
static unsigned family_calls,slow_guard_calls,trust_checks;
static M68kRead16Callback saved_read16;
static M68kIntAckCallback saved_ack;

void __cyg_profile_func_enter(void *,void *) __attribute__((no_instrument_function));
void __cyg_profile_func_exit(void *,void *) __attribute__((no_instrument_function));
void __cyg_profile_func_enter(void *fn,void *caller)
{
    (void)caller;
    if(!probe_enabled)return;
    if(fn==(void *)execution_is_unobserved)++slow_guard_calls;
    if(fn==(void *)slice_callbacks_are_trusted)++trust_checks;
    if(fn==(void *)fuse_native_functions || fn==(void *)fuse_native_routines ||
       fn==(void *)fuse_native_kernels || fn==(void *)fuse_native_bodies ||
       fn==(void *)native_objects_entry)++family_calls;
}
void __cyg_profile_func_exit(void *fn,void *caller) { (void)fn;(void)caller; }
static void check(int ok,const char *label)
{
    ++checks;
    if(!ok){++failures;fprintf(stderr,"FAIL %s\n",label);}
}
static void event(unsigned value)
{ ++events;event_hash=(event_hash^value)*16777619u; }
static void observer(M68kCpu *c,u32 pc) { event(pc);event(c->sr); }
static void fc_observer(M68kCpu *c,unsigned fc) { (void)c;event(fc); }
static int wait_observer(M68kCpu *c,u32 a,M68kSize size,bool writing)
{ (void)c;event(a);event((unsigned)size|(writing?256u:0u));return 1; }
static u16 read16_observer(M68kCpu *c,u32 a)
{ event(a);return saved_read16(c,a); }
static int ack_observer(M68kCpu *c,int level)
{ event((unsigned)level);return saved_ack(c,level); }
static void reset_observer(M68kCpu *c) { event(c->pc); }
static int tas_observer(M68kCpu *c) { event(c->pc);return 1; }
static int illegal_observer(M68kCpu *c,int op)
{ event(c->pc);event((unsigned)op);return 0; }
static void nested_observer(M68kCpu *c,u32 pc)
{
    event(pc);c->instr_hook_cb=0;
    board_execute_cycles(17);
    c->instr_hook_cb=nested_observer;
}
static void put16(unsigned pc,unsigned word)
{ test_rom[pc]=(u8)(word>>8);test_rom[pc+1]=(u8)word; }
static void capture(Result *r)
{
    memset(r,0,sizeof(*r));r->cpu=cpu;
    memset(r->cpu.fault_trap,0,sizeof(r->cpu.fault_trap));
    r->board=board;board_get_devices(&r->devices);
    r->events=events;r->hash=event_hash;
}
static void setup(unsigned pc,int enabled,int debt)
{
    board_reset(test_rom,CN_DEFAULT_DIP);
    board_set_native_routines(enabled);board_set_native_kernels(enabled);
    board_set_native_functions(enabled);board_set_native_bodies(enabled);
    board_set_native_blocks(enabled);board_set_fast_polls(enabled);
    board_set_slice_exec(enabled);
    for(unsigned i=0;i<8;i++){
        cpu.d_regs[i].l=0x11223344u+i*0x1020304u;
        cpu.a_regs[i].l=0x184200u+i*128u;
    }
    cpu.d_regs[7].l=0xa55affffu;
    cpu.a_regs[7].l=cpu.ssp=0x187ff0u;cpu.usp=0x187e00u;
    board.ram[0]=0x60feu;cpu.write32_cb(&cpu,0x187ff0u,0x184000u);
    board.ram[0xd0a/2]=0;board.ram[0x3498/2]=0xa53c;
    cpu.write16_cb(&cpu,0x1bc042u,0x7e35);
    cpu.write16_cb(&cpu,0x1bc0eeu,0x15a9);
    cpu.pc=pc;cpu.ppc=0x123456u;cpu.ir=0xa55a;cpu.sr=0x271f;
    cpu.fault_pc=0xdeadfaceu;cpu.fault_pc_valid=true;
    cpu.fault_address=0xabcdefu;cpu.fault_ir=0x1234;cpu.fault_ssw=0x5678;
    cpu.fault_bus_word=0x9abc;cpu.fault_bus_word_valid=false;
    cpu.exception_thrown=7;cpu.in_address_error=true;cpu.in_bus_error=true;
    cpu.fault_program_access=true;cpu.fault_valid=true;cpu.group0_fault=true;
    cpu.memory_callback_state=2;cpu.cycles_remaining=-debt;cpu.target_cycles=0;
    board_begin_scanline(8);events=0;event_hash=2166136261u;
}
static void apply_guard(unsigned guard)
{
    switch(guard){
    case 1:cpu.instr_hook_cb=observer;break;
    case 2:cpu.pc_changed_cb=observer;break;
    case 3:cpu.fc_cb=fc_observer;break;
    case 4:cpu.wait_bus=wait_observer;break;
    case 5:saved_read16=cpu.read16_cb;cpu.read16_cb=read16_observer;break;
    case 6:saved_ack=cpu.int_ack;cpu.int_ack=ack_observer;break;
    case 7:cpu.reset_cb=reset_observer;break;
    case 8:cpu.tas_cb=tas_observer;break;
    case 9:cpu.illg_cb=illegal_observer;break;
    case 10:cpu.instr_hook_cb=nested_observer;break;
    case 11:cpu.sr|=0x8000u;break;
    case 12:cpu.trace_pending=true;break;
    case 13:cpu.sr&=(u16)~0x700u;cpu.irq_level=5;break;
    case 14:cpu.nmi_pending=true;break;
    case 15:cpu.stopped=true;break;
    case 16:cpu.model=M68K_MODEL_68010;break;
    case 17:cpu.operand_program_space=true;break;
    case 18:cpu.fault_bus_word_valid=true;break;
    }
}
static void run(Case t,int enabled,Result *r)
{
    setup(t.pc,enabled,t.debt);
    if(t.mode==1)board_set_rom_bus(0);
    if(t.mode==2)board_set_slice_exec(0);
    if(t.mode==3){
        /* A caller owns the CPU again after this trusted slice returns. */
        cpu.pc=0x225bau;board_execute_cycles(112);
        cpu.pc=t.pc;cpu.cycles_remaining=-t.debt;
    }
    apply_guard(t.guard);
    if(t.dynamic){
        /* These real opcodes end immediately at a valid title entry. Their
         * SR/STOP changes must be rechecked before native code is admitted. */
        cpu.pc=0x225b6u;
        put16(0x225b6u,(t.dynamic>=3u)?0x4e72u:0x46fcu);
        put16(0x225b8u,(t.dynamic==2u)?0xa700u:
                           (t.dynamic==3u)?0x2700u:0x2000u);
        if(t.dynamic==1u || t.dynamic==4u)cpu.irq_level=5;
    }
    board_execute_cycles((int)t.budget);
    capture(r);
}
static void compare(Case t)
{
    run(t,0,&expected);run(t,1,&actual);
    ++checks;
    if(memcmp(&expected,&actual,sizeof(expected))){
        ++failures;
        fprintf(stderr,"FAIL state pc=%x budget=%u guard=%u dynamic=%u mode=%u debt=%d; pc %x/%x sr %x/%x remaining %d/%d\n",
            t.pc,t.budget,t.guard,t.dynamic,t.mode,t.debt,expected.cpu.pc,actual.cpu.pc,
            expected.cpu.sr,actual.cpu.sr,expected.cpu.cycles_remaining,actual.cpu.cycles_remaining);
        if(failures>30)exit(1);
    }
}
static void activity(void)
{
    const unsigned ordinary[]={0x100u,0x311au,0x3119u,0x11e22u,
        0x22a3au,0x3354cu,0x45390u,0x1003118u,0xfffffffeu};
    for(unsigned i=0;i<sizeof(ordinary)/sizeof(*ordinary);i++){
        setup(ordinary[i],1,0);cpu.cycles_remaining=752;
        capture(&expected);family_calls=slow_guard_calls=0;probe_enabled=1;
        int accepted=board_fuse_step(&cpu);probe_enabled=0;capture(&actual);
        check(!accepted && !memcmp(&expected,&actual,sizeof(expected)),"ordinary PC rejection must preserve complete state");
        if(family_calls || slow_guard_calls)
            fprintf(stderr,"ordinary pc=%x family_calls=%u slow_guard_calls=%u\n",
                ordinary[i],family_calls,slow_guard_calls);
        check(!family_calls && !slow_guard_calls,"ordinary PC must reject before native families and guards");
    }
    setup(0x225bau,1,0);family_calls=slow_guard_calls=trust_checks=0;
    probe_enabled=1;board_execute_cycles(752);probe_enabled=0;
    check(board_native_kernel_instructions[CN_KERNEL_POLL]>0,"trusted slice must retain actual native execution");
    fprintf(stderr,"trusted slice trust_checks=%u repeated_slow_guards=%u\n",trust_checks,slow_guard_calls);
    check(trust_checks==1u,"trusted callback identity must be established once per slice");
    check(!slow_guard_calls,"trusted slice must not repeat full callback identity checks");
    /* A direct fusion has no slice-owned trust and must recheck the caller. */
    setup(0x225bau,1,0);cpu.cycles_remaining=752;cpu.instr_hook_cb=observer;
    capture(&expected);probe_enabled=1;int accepted=board_fuse_step(&cpu);probe_enabled=0;
    capture(&actual);
    check(!accepted && !memcmp(&expected,&actual,sizeof(expected)),"trust must not escape its execution slice");
}
int main(void)
{
    FILE *f=fopen("data/regions/maincpu.bin","rb");
    if(!f || fread(test_rom,1,sizeof(test_rom),f)!=sizeof(test_rom) || fgetc(f)!=EOF){
        fprintf(stderr,"Original ROM unavailable\n");return 2;
    }
    fclose(f);activity();
    static const unsigned entries[]={0x1148,0x1150,0x225ba,0x225c2,0x225ca,0x225d2,
        0x2264c,0x22654,0x226ae,0x3172,0x3176,0x318c,0x3118,
        0x484,0x48a,0x490,0x496,0x10e06,0x11e20,0x3354a,0x22a38,0x4530c};
    static const unsigned budgets[]={0,1,4,10,14,20,40,58,110,111,112,751,752,1024};
    for(unsigned e=0;e<sizeof(entries)/sizeof(*entries);e++)
    for(unsigned b=0;b<sizeof(budgets)/sizeof(*budgets);b++)
    for(unsigned mode=0;mode<4;mode++){
        Case t={entries[e],budgets[b],0,0,mode,(b&1u)?7:0};compare(t);
    }
    for(unsigned guard=1;guard<=18;guard++)for(unsigned mode=0;mode<4;mode++)
    for(unsigned b=0;b<sizeof(budgets)/sizeof(*budgets);b++){
        Case t={0x225ba,budgets[b],guard,0,mode,0};compare(t);
    }
    for(unsigned dynamic=1;dynamic<=4;dynamic++)for(unsigned budget=0;budget<=752;budget++){
        Case t={0x225ba,budget,0,dynamic,0,(budget%17u==0)?7:0};compare(t);
    }
    printf("R15 native dispatch: %u checks, %u failures\n",checks,failures);
    return failures?1:0;
}
