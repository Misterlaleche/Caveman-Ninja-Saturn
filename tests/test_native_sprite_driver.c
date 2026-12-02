/* The unchanged interpreter is the oracle. Activity must be real wrapper
 * instructions: disabling the new kernel must fail the initial assertion,
 * while state, stack writes, metadata and observer ordering still match. */
#include "board.h"
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* A weak reference lets this test demonstrate RED on the preceding revision
 * as an activity failure, not a missing-symbol build failure. */
extern unsigned board_native_sprite_driver_instructions __attribute__((weak));
typedef struct {
    unsigned pc,budget,debt,sp,flags,guard,mode,target,alias,high,target_override;
} Case;
typedef struct {
    M68kCpu cpu;
    Board board;
    BoardDevices devices;
    unsigned events,hash;
} Result;
static unsigned char rom[CN_PROGRAM_BYTES];
static Result expected,actual;
static unsigned cases,events,event_hash,active[10];
static unsigned long long retired;
static M68kRead8Callback saved_read8;
static M68kRead16Callback saved_read16;
static M68kRead32Callback saved_read32;
static M68kWrite8Callback saved_write8;
static M68kWrite16Callback saved_write16;
static M68kWrite32Callback saved_write32;
static M68kIntAckCallback saved_ack;
static const unsigned entries[]={0x3172,0x3176,0x317a,0x3180,0x3186,0x318c,
                                  0x313c,0x3268,0x32ee,0x3380};
static unsigned native_count(void)
{ return &board_native_sprite_driver_instructions?board_native_sprite_driver_instructions:0; }
static void fail(const char *why) { fprintf(stderr,"FAIL %s\n",why);exit(1); }
static void event(unsigned n) { ++events;event_hash=(event_hash^n)*16777619u; }
static void observer(M68kCpu *c,u32 pc) { event(pc);event(c->sr); }
static void fc_observer(M68kCpu *c,unsigned fc) { (void)c;event(fc); }
static int wait_observer(M68kCpu *c,u32 a,M68kSize s,bool w)
{ (void)c;event(a);event((unsigned)s|(w?256u:0u));return 1; }
static u8 read8_observer(M68kCpu *c,u32 a) { event(a);return saved_read8(c,a); }
static u16 read16_observer(M68kCpu *c,u32 a) { event(a);return saved_read16(c,a); }
static u32 read32_observer(M68kCpu *c,u32 a) { event(a);return saved_read32(c,a); }
static void write8_observer(M68kCpu *c,u32 a,u8 v) { event(a);event(v);saved_write8(c,a,v); }
static void write16_observer(M68kCpu *c,u32 a,u16 v) { event(a);event(v);saved_write16(c,a,v); }
static void write32_observer(M68kCpu *c,u32 a,u32 v) { event(a);event(v);saved_write32(c,a,v); }
static int ack_observer(M68kCpu *c,int level) { event((unsigned)level);return saved_ack(c,level); }
static void reset_observer(M68kCpu *c) { event(c->pc); }
static int tas_observer(M68kCpu *c) { event(c->pc);return 1; }
static int illegal_observer(M68kCpu *c,int op) { event(c->pc);event((unsigned)op);return 0; }

static unsigned return_pc(unsigned pc)
{
    switch(pc){case 0x313c:return 0x317a;case 0x3268:return 0x3184;
               case 0x32ee:return 0x318a;case 0x3380:return 0x317e;default:return 0;}
}
static void capture(Result *out)
{
    memset(out,0,sizeof(*out));out->cpu=cpu;
    memset(out->cpu.fault_trap,0,sizeof(out->cpu.fault_trap));
    out->board=board;board_get_devices(&out->devices);
    out->events=events;out->hash=event_hash;
}
static unsigned run(Case t,int enabled,Result *out)
{
    board_reset(rom,CN_DEFAULT_DIP);
    board_set_native_blocks(0);board_set_fast_polls(0);
    board_set_native_functions(0);board_set_native_bodies(0);
    board_set_native_routines(enabled&&t.mode!=1);
    board_set_native_kernels(enabled&&t.mode!=2);
    board_set_slice_exec(enabled&&t.mode!=3);
    for(unsigned i=0;i<8;i++){
        cpu.d_regs[i].l=0x11223344u+i*0x1020304u;
        cpu.a_regs[i].l=0x184200u+i*32u;
    }
    cpu.d_regs[1].l=0;cpu.d_regs[4].l=0x12340002u;
    cpu.a_regs[0].l=t.alias?t.sp-t.alias:0x184200u;
    cpu.a_regs[3].l=0x18749au;
    cpu.a_regs[7].l=cpu.ssp=t.sp;cpu.usp=0x187e00u;
    board.ram[0]=0x60feu; /* An ordinary RAM stop loop, no ROM patch. */
    cpu.write32_cb(&cpu,0x184d92u,0x1a4000u);
    cpu.write16_cb(&cpu,cpu.a_regs[0].l,0x8080u);
    cpu.write16_cb(&cpu,cpu.a_regs[0].l+0xau,0x0193u);
    cpu.write16_cb(&cpu,cpu.a_regs[0].l+0x12u,0x02a4u);
    unsigned ret=return_pc(t.pc);
    if(ret){
        cpu.write32_cb(&cpu,t.sp,(t.target_override||t.target)?t.target:ret);
        cpu.write32_cb(&cpu,t.sp+4u,0x12340002u);
        cpu.write32_cb(&cpu,t.sp+8u,0x18749au);
        cpu.write32_cb(&cpu,t.sp+12u,0x184000u);
    }else if(t.pc==0x3172){
        cpu.write32_cb(&cpu,t.sp,0x184000u);
    }else{
        cpu.write32_cb(&cpu,t.sp,0x12340002u);
        cpu.write32_cb(&cpu,t.sp+4u,0x18749au);
        cpu.write32_cb(&cpu,t.sp+8u,0x184000u);
    }
    cpu.pc=t.pc|t.high;cpu.ppc=0x123456u;cpu.ir=0xa55a;
    cpu.sr=(u16)(0x2700u|t.flags);
    cpu.fault_pc=0xdeadfaceu;cpu.fault_pc_valid=true;
    cpu.fault_address=0xabcdefu;cpu.fault_ir=0x1234;cpu.fault_ssw=0x5678;
    cpu.fault_bus_word=0x9abc;cpu.fault_bus_word_valid=false;
    cpu.exception_thrown=7;cpu.in_address_error=true;cpu.in_bus_error=true;
    cpu.fault_program_access=true;cpu.fault_valid=true;cpu.group0_fault=true;
    cpu.memory_callback_state=2;cpu.cycles_remaining=-(int)t.debt;cpu.target_cycles=0;
    board_begin_scanline(8);
    switch(t.guard){
    case 1:cpu.sr|=0x8000u;break;
    case 2:cpu.sr&=(u16)~0x700u;cpu.irq_level=5;break;
    case 3:cpu.nmi_pending=true;break;
    case 4:cpu.trace_pending=true;break;
    case 5:cpu.stopped=true;break;
    case 6:cpu.model=M68K_MODEL_68010;break;
    case 7:cpu.instr_hook_cb=observer;break;
    case 8:cpu.pc_changed_cb=observer;break;
    case 9:cpu.fc_cb=fc_observer;break;
    case 10:cpu.wait_bus=wait_observer;break;
    case 11:saved_read16=cpu.read16_cb;cpu.read16_cb=read16_observer;break;
    case 12:saved_write16=cpu.write16_cb;cpu.write16_cb=write16_observer;break;
    case 13:saved_ack=cpu.int_ack;cpu.int_ack=ack_observer;break;
    case 14:cpu.reset_cb=reset_observer;break;
    case 15:cpu.tas_cb=tas_observer;break;
    case 16:cpu.illg_cb=illegal_observer;break;
    case 17:cpu.operand_program_space=true;break;
    case 18:cpu.fault_bus_word_valid=true;break;
    case 19:saved_read8=cpu.read8_cb;cpu.read8_cb=read8_observer;break;
    case 20:saved_read32=cpu.read32_cb;cpu.read32_cb=read32_observer;break;
    case 21:saved_write8=cpu.write8_cb;cpu.write8_cb=write8_observer;break;
    case 22:saved_write32=cpu.write32_cb;cpu.write32_cb=write32_observer;break;
    }
    events=0;event_hash=2166136261u;
    board_execute_cycles((int)t.budget);
    capture(out);
    return native_count();
}
static unsigned compare(Case t,int activity)
{
    unsigned baseline=run(t,0,&expected),native=run(t,1,&actual);++cases;
    if(baseline)fail("disabled wrapper retired instructions");
    if(memcmp(&expected,&actual,sizeof(expected))){
        fprintf(stderr,"case=%u pc=%x budget=%u debt=%u sp=%x flags=%x guard=%u mode=%u target=%x alias=%x high=%x native=%u\n",
            cases,t.pc,t.budget,t.debt,t.sp,t.flags,t.guard,t.mode,t.target,t.alias,t.high,native);
        fprintf(stderr,"pc=%x/%x ppc=%x/%x ir=%x/%x sr=%x/%x remaining=%d/%d faultpc=%x/%x valid=%u/%u sp=%x/%x\n",
            expected.cpu.pc,actual.cpu.pc,expected.cpu.ppc,actual.cpu.ppc,expected.cpu.ir,actual.cpu.ir,
            expected.cpu.sr,actual.cpu.sr,expected.cpu.cycles_remaining,actual.cpu.cycles_remaining,
            expected.cpu.fault_pc,actual.cpu.fault_pc,expected.cpu.fault_pc_valid,actual.cpu.fault_pc_valid,
            expected.cpu.a_regs[7].l,actual.cpu.a_regs[7].l);
        const unsigned char *a=(const unsigned char *)&expected,*b=(const unsigned char *)&actual;
        for(size_t i=0;i<sizeof(expected);i++)if(a[i]!=b[i]){
            fprintf(stderr,"first difference=%zu: %02x/%02x (Board=%zu Devices=%zu)\n",i,a[i],b[i],offsetof(Result,board),offsetof(Result,devices));break;
        }
        fail("sprite wrapper differs from interpreter");
    }
    if(activity>=0 && (activity?native<(unsigned)activity:native!=0)){
        fprintf(stderr,"case=%u pc=%x budget=%u sp=%x native=%u expected_activity=%d\n",cases,t.pc,t.budget,t.sp,native,activity);
        fail("complete interpreter state matches, but native wrapper activity is missing or forbidden");
    }
    retired+=native;return native;
}
static void run_next_irq(Case t,int enabled,Result *out)
{
    run(t,enabled,out);
    cpu.sr&=(u16)~0x700u;
    board_begin_scanline(248);
    board_execute_cycles(44);
    capture(out);
}
int main(void)
{
    FILE *f=fopen("data/regions/maincpu.bin","rb");
    if(!f||fread(rom,1,sizeof(rom),f)!=sizeof(rom)||fgetc(f)!=EOF)fail("original ROM unavailable");
    fclose(f);
    compare((Case){.pc=0x3172,.budget=1,.sp=0x187f00,.flags=31},1);
    for(unsigned e=0;e<10;e++)for(unsigned budget=0;budget<=752;budget++){
        Case t={.pc=entries[e],.budget=budget,.debt=(budget%17u==0)?7u:0u,
                .sp=0x187f00,.flags=(budget+7u*e)&31u};
        if(compare(t,budget>t.debt?1:0))++active[e];
    }
    for(unsigned e=0;e<10;e++){
        Case t={.pc=entries[e],.budget=1,.sp=0x187f00,.flags=31};
        for(unsigned flags=0;flags<32;flags++){t.flags=flags;compare(t,1);}
        t.flags=31;
        for(unsigned guard=1;guard<=22;guard++){t.guard=guard;compare(t,0);}
        t.guard=0;
        for(unsigned mode=1;mode<=3;mode++){t.mode=mode;compare(t,mode==3?1:0);}
        t.mode=0;t.high=0x1000000u;compare(t,0);t.high=0;
        static const unsigned stacks[]={0,0x183ff8,0x183ffe,0x184000,0x184001,0x184002,
            0x184004,0x184006,0x184008,0x18400c,0x187ff0,0x187ff4,0x187ff8,
            0x187ffc,0x187ffe,0x188000,0x188004,0x1a4000,0x1187f00};
        for(unsigned n=0;n<sizeof(stacks)/sizeof(*stacks);n++){
            t.sp=stacks[n];compare(t,-1);
        }
        t.sp=0x187f00;
        static const unsigned spans[][2]={{0x3172,12},{0x3180,4},{0x3186,4},{0x318c,4},
                                         {0x313c,2},{0x3268,2},{0x32ee,2},{0x3380,2}};
        for(unsigned s=0;s<8;s++)for(unsigned n=0;n<spans[s][1];n++){
            unsigned address=spans[s][0]+n;
            rom[address]^=1u;compare(t,0);rom[address]^=1u;
        }
        if(return_pc(t.pc)){
            t.target_override=1;t.target=0;compare(t,0);t.target_override=0;
            static const unsigned bad_returns[]={0x184000,0x200000,0xdeadbeef,0x317b,0x100317a,0x3172,0x188000};
            for(unsigned n=0;n<sizeof(bad_returns)/sizeof(*bad_returns);n++){
                t.target=bad_returns[n];compare(t,0);
            }
            t.target=0;
        }
        static const unsigned aliases[]={0x2c,0x30,0x34,0x38,0x3c};
        for(unsigned n=0;n<sizeof(aliases)/sizeof(*aliases);n++)for(unsigned budget=1;budget<=752;budget+=17){
            t.alias=aliases[n];t.budget=budget;compare(t,-1);
        }
    }
    /* A real scanline IRQ arrives after every possible partial budget. Its
     * actual supervisor stack frame must match after native calls/returns. */
    for(unsigned e=0;e<10;e++)for(unsigned budget=1;budget<=752;budget++){
        Case t={.pc=entries[e],.budget=budget,.sp=0x187f00,.flags=31};
        run_next_irq(t,0,&expected);run_next_irq(t,1,&actual);++cases;
        if(memcmp(&expected,&actual,sizeof(expected)))fail("next-scanline IRQ/stack differs");
    }
    for(unsigned e=0;e<10;e++)if(!active[e])fail("wrapper entry never accelerated");
    printf("Sprite driver: %u complete-state differential cases; all 10 entries accelerated; %llu native wrapper instructions\n",cases,retired);
    return 0;
}
