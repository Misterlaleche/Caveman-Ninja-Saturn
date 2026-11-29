/* Compare the production timeslice route with original single-step recovery.
 * A slice must retain every instruction boundary, exception, callback, device
 * side effect and signed cycle residue. Only the transient jmp_buf is excluded
 * from full-state comparisons. No instruction semantics are reimplemented. */
#include "board.h"
#include <stdio.h>
#include <string.h>
#if defined(CN_ORIGINAL_ORACLE) && CN_ORIGINAL_ORACLE
/* Linked only by the R04 oracle harness: the original 59cb28c core object,
 * with its execute/step exports renamed and its other exports localized. */
extern int m68k_execute_legacy(M68kCpu *,int);
#endif

static unsigned char rom[CN_PROGRAM_BYTES];
static unsigned checks,failures,events,event_hash,callback_faults,bus_fault_address;
static M68kRead8Callback saved_read8;
static M68kRead16Callback saved_read16;
static M68kRead32Callback saved_read32;
static M68kWrite8Callback saved_write8;
static M68kWrite16Callback saved_write16;
static M68kWrite32Callback saved_write32;
static M68kIntAckCallback saved_ack;
enum { NORMAL, ODD_FETCH, ODD_READ, ODD_WRITE, ODD_JUMP, ILLEGAL,
       DIV_ZERO, CHK, TRAPV, PRIVILEGE, TRACE, IRQ, NMI, STOPPED,
       STOP_IRQ, MMIO, SPRITE, STRIDE, POLL, MODEL10, LATE_FAULT,
       REPEATED_FAULT, READ_BUS_ERROR, WRITE_BUS_ERROR, FETCH_BUS_ERROR,
       INVALID_EA, CASE_COUNT };
enum { NO_OBSERVER, INSTR, PC, FC, WAIT, READ8, READ16, READ32,
       WRITE8, WRITE16, WRITE32, ACK, RESET, TAS, ILLG, END_SLICE,
       EXTEND_SLICE, NESTED_STEP, OBSERVER_COUNT };
typedef struct { unsigned kind,observer,budget,flags;int debt; } Case;
#define CHECK(label,test) do{++checks;if(!(test)){++failures; \
 fprintf(stderr,"FAIL %s at line %d\n",label,__LINE__);}}while(0)
static void event(unsigned tag,unsigned value)
{++events;event_hash=(event_hash^tag)*16777619u;event_hash=(event_hash^value)*16777619u;}
static void put16(unsigned a,unsigned v){rom[a]=(u8)(v>>8);rom[a+1]=(u8)v;}
static void put32(unsigned a,unsigned v){put16(a,v>>16);put16(a+2,v);}
static void code(unsigned a,const u16 *words,unsigned count)
{for(unsigned i=0;i<count;i++)put16(a+2*i,words[i]);}
static void hook(M68kCpu *c,u32 a){event(1,a);event(2,c->sr);}
static void pc_hook(M68kCpu *c,u32 a){(void)c;event(3,a);}
static void fc_hook(M68kCpu *c,unsigned fc){(void)c;event(4,fc);}
static int wait_hook(M68kCpu *c,u32 a,M68kSize s,bool w)
{(void)c;event(5,a);event(6,(unsigned)s|(w?0x100u:0));return 2;}
static u8 read8_hook(M68kCpu *c,u32 a){event(7,a);return saved_read8(c,a);}
static u16 read16_hook(M68kCpu *c,u32 a){event(8,a);return saved_read16(c,a);}
static u32 read32_hook(M68kCpu *c,u32 a){event(9,a);return saved_read32(c,a);}
static void write8_hook(M68kCpu *c,u32 a,u8 v){event(10,a);event(11,v);saved_write8(c,a,v);}
static void write16_hook(M68kCpu *c,u32 a,u16 v){event(12,a);event(13,v);saved_write16(c,a,v);}
static void write32_hook(M68kCpu *c,u32 a,u32 v){event(14,a);event(15,v);saved_write32(c,a,v);}
static int ack_hook(M68kCpu *c,int level){event(16,(unsigned)level);return saved_ack(c,level);}
static void reset_hook(M68kCpu *c){event(17,c->pc);}
static int tas_hook(M68kCpu *c){event(18,c->pc);return 1;}
static int illg_hook(M68kCpu *c,int op){event(19,(unsigned)op);event(20,c->pc);return 0;}
static void end_hook(M68kCpu *c,u32 a){event(21,a);m68k_end_timeslice(c);}
static void extend_hook(M68kCpu *c,u32 a)
{event(22,a);if(events==1)m68k_modify_timeslice(c,31);}
static void nested_hook(M68kCpu *c,u32 a)
{
    /* This is why the board keeps external observers on the original entry:
     * a hook can legally single-step before the outer instruction starts. */
    event(23,a);c->instr_hook_cb=0;m68k_step(c);c->instr_hook_cb=nested_hook;
}
static u16 bus_read_hook(M68kCpu *c,u32 a)
{
    event(24,a);
    if(a==bus_fault_address){++callback_faults;m68k_raise_bus_error(c);return 0;}
    return saved_read16(c,a);
}
static void bus_write_hook(M68kCpu *c,u32 a,u16 v)
{
    event(25,a);event(26,v);
    if(a==0x184100u){++callback_faults;m68k_raise_bus_error(c);return;}
    saved_write16(c,a,v);
}
static void prepare_rom(void)
{
    static const u16 normal[]={0x5240,0x33c0,0x0018,0x4100,0x5341,0xb142,0x60f2};
    static const u16 mmio[]={0x33fc,0xabcd,0x001b,0xc004,0x3039,0x001b,0xc004,
        0x3239,0x001b,0xc004,0x33fc,0x0034,0x001b,0xc0a8,
        0x33fc,0x0000,0x001b,0x4000,0x3439,0x0019,0x0006,
        0x33fc,0x0000,0x0019,0x0004,0x60cc};
    static const u16 sprite[]={0x22bc,0x0180,0x0000,0xd3fc,0x0000,0x0008,
        0xb3fc,0x001a,0x4800,0x66ec,0x4e75};
    static const u16 stride[]={0x2c86,0x4dee,0x0080,0x51cf,0xfff8,0x4e75};
    static const u16 poll[]={0x0679,0x0001,0x0018,0x4d20,0x08b9,0x0002,
        0x0018,0x4d1c,0x67ee,0x4e75};
    memset(rom,0,sizeof(rom));put32(0,0x187ff0);
    for(unsigned i=1;i<64;i++)put32(4*i,0x200);
    put16(0x200,0x60fe);code(0x300,normal,sizeof(normal)/sizeof(*normal));
    code(0x600,mmio,sizeof(mmio)/sizeof(*mmio));
    code(0x484,sprite,sizeof(sprite)/sizeof(*sprite));
    code(0x11e14,stride,sizeof(stride)/sizeof(*stride));
    code(0x1148,poll,sizeof(poll)/sizeof(*poll));
}
static void setup(const Case *t,int sliced)
{
    prepare_rom();
    board_reset(rom,CN_DEFAULT_DIP);board_set_slice_exec(sliced);
    for(unsigned i=0;i<8192;i++)board.ram[i]=(u16)(0xa55au+i*17u);
    for(unsigned i=0;i<1024;i++)board.sprites[i]=(u16)(0x5aa5u+i*7u);
    for(unsigned i=0;i<8;i++){
        cpu.d_regs[i].l=0x12345678u+i*0x11111111u;
        cpu.a_regs[i].l=0x184100u+i*0x40u;
    }
    cpu.a_regs[7].l=0x187ff0;cpu.ssp=0x187ff0;cpu.usp=0x187ef0;
    cpu.write32_cb(&cpu,0x187ff0,0x200);
    cpu.pc=0x300;cpu.ppc=0x2fe;cpu.ir=0x4e71;cpu.sr=(u16)(0x2700|t->flags);
    switch(t->kind){
    case ODD_FETCH:cpu.pc=0x301;break;
    case ODD_READ:put16(0x300,0x3010);cpu.a_regs[0].l|=1;break;
    case ODD_WRITE:put16(0x300,0x3080);cpu.a_regs[0].l|=1;break;
    case ODD_JUMP:put16(0x300,0x4ed0);cpu.a_regs[0].l=0x201;break;
    case ILLEGAL:put16(0x300,0x4afc);break;
    case DIV_ZERO:put16(0x300,0x80c1);cpu.d_regs[1].l=0;break;
    case CHK:put16(0x300,0x4181);cpu.d_regs[0].l=2;cpu.d_regs[1].l=1;break;
    case TRAPV:put16(0x300,0x4e76);cpu.sr|=2;break;
    case PRIVILEGE:put16(0x300,0x4e72);cpu.sr=(u16)t->flags;break;
    case TRACE:cpu.sr|=0x8000;break;
    case IRQ:cpu.sr=(u16)(0x2000|t->flags);cpu.irq_level=5;break;
    case NMI:cpu.irq_level=7;cpu.nmi_pending=true;break;
    case STOPPED:cpu.stopped=true;break;
    case STOP_IRQ:cpu.stopped=true;cpu.sr=(u16)(0x2000|t->flags);cpu.irq_level=5;break;
    case MMIO:cpu.pc=0x600;break;
    case SPRITE:cpu.pc=0x484;cpu.a_regs[1].l=0x1a4058;break;
    case STRIDE:cpu.pc=0x11e14;cpu.a_regs[6].l=0x184e3a;cpu.d_regs[7].l=0xabcd004c;break;
    case POLL:cpu.pc=0x1148;board.ram[0xd1c/2]&=~0x400u;break;
    case MODEL10:cpu.model=M68K_MODEL_68010;break;
    case LATE_FAULT:
    case REPEATED_FAULT:
        put16(0x308,0x3212);cpu.a_regs[2].l=0x184121;
        if(t->kind==REPEATED_FAULT)put32(12,0x300);
        break;
    case READ_BUS_ERROR:put16(0x308,0x3010);break;
    case WRITE_BUS_ERROR:put16(0x306,0x4102);put16(0x308,0x3080);break;
    case FETCH_BUS_ERROR:put16(0x308,0x4e71);break;
    case INVALID_EA:put16(0x308,0x303d);break;
    default:break;
    }
    saved_read8=cpu.read8_cb;saved_read16=cpu.read16_cb;saved_read32=cpu.read32_cb;
    saved_write8=cpu.write8_cb;saved_write16=cpu.write16_cb;saved_write32=cpu.write32_cb;
    saved_ack=cpu.int_ack;
    bus_fault_address=t->kind==FETCH_BUS_ERROR?0x308u:0x184100u;
    if(t->kind==READ_BUS_ERROR || t->kind==FETCH_BUS_ERROR)cpu.read16_cb=bus_read_hook;
    if(t->kind==WRITE_BUS_ERROR)cpu.write16_cb=bus_write_hook;
    switch(t->observer){
    case INSTR:cpu.instr_hook_cb=hook;break;
    case PC:cpu.pc_changed_cb=pc_hook;break;
    case FC:cpu.fc_cb=fc_hook;break;
    case WAIT:cpu.wait_bus=wait_hook;break;
    case READ8:cpu.read8_cb=read8_hook;break;
    case READ16:cpu.read16_cb=read16_hook;break;
    case READ32:cpu.read32_cb=read32_hook;break;
    case WRITE8:cpu.write8_cb=write8_hook;break;
    case WRITE16:cpu.write16_cb=write16_hook;break;
    case WRITE32:cpu.write32_cb=write32_hook;break;
    case ACK:cpu.int_ack=ack_hook;break;
    case RESET:cpu.reset_cb=reset_hook;if(t->kind==NORMAL)put16(0x300,0x4e70);break;
    case TAS:cpu.tas_cb=tas_hook;if(t->kind==NORMAL)put16(0x300,0x4ad0);break;
    case ILLG:cpu.illg_cb=illg_hook;break;
    case END_SLICE:cpu.instr_hook_cb=end_hook;break;
    case EXTEND_SLICE:cpu.instr_hook_cb=extend_hook;break;
    case NESTED_STEP:cpu.instr_hook_cb=nested_hook;break;
    }
    cpu.cycles_remaining=t->debt;cpu.target_cycles=0;
    board_begin_scanline(8);events=0;event_hash=2166136261u;callback_faults=0;
}
static int execute(const Case *t,int direct,int sliced)
{
    if(direct){
        if(sliced)return m68k_execute_sliced(&cpu,(int)t->budget,0);
#if defined(CN_ORIGINAL_ORACLE) && CN_ORIGINAL_ORACLE
        return m68k_execute_legacy(&cpu,(int)t->budget);
#else
        return m68k_execute(&cpu,(int)t->budget);
#endif
    }
    board_execute_cycles((int)t->budget);return m68k_cycles_run(&cpu);
}
static int compare(const Case *t,int direct)
{
    setup(t,0);int expected_cycles=execute(t,direct,0);
    Board expected_board=board;M68kCpu expected=cpu;BoardDevices expected_devices;
    board_get_devices(&expected_devices);memset(expected.fault_trap,0,sizeof(expected.fault_trap));
    unsigned expected_events=events,expected_hash=event_hash,expected_faults=callback_faults;
    unsigned expected_native[CN_NATIVE_BLOCK_COUNT];
    memcpy(expected_native,board_native_iterations,sizeof(expected_native));
    unsigned expected_polls=board_poll_skipped_iterations;
    setup(t,1);int actual_cycles=execute(t,direct,1);
    M68kCpu actual=cpu;BoardDevices actual_devices;board_get_devices(&actual_devices);
    memset(actual.fault_trap,0,sizeof(actual.fault_trap));++checks;
    if(expected_cycles!=actual_cycles || memcmp(&expected_board,&board,sizeof(board)) ||
       memcmp(&expected,&actual,sizeof(cpu)) || memcmp(&expected_devices,&actual_devices,sizeof(actual_devices)) ||
       events!=expected_events || event_hash!=expected_hash || callback_faults!=expected_faults ||
       memcmp(expected_native,board_native_iterations,sizeof(expected_native)) ||
       expected_polls!=board_poll_skipped_iterations){
        ++failures;fprintf(stderr,"FAIL slice kind%u observer%u budget%u flags%x debt%d direct%d PC%x/%x SR%x/%x cycles%d/%d events%u/%u\n",
            t->kind,t->observer,t->budget,t->flags,t->debt,direct,expected.pc,actual.pc,
            expected.sr,actual.sr,expected.cycles_remaining,actual.cycles_remaining,expected_events,events);
        return 0;
    }
    if(!direct){
        int fallback=t->observer || (t->kind>=READ_BUS_ERROR && t->kind<=FETCH_BUS_ERROR);
        CHECK("selected route actually executed",board_slice_executions==(fallback?0u:1u));
        CHECK("external callbacks use original step recovery",board_slice_fallbacks==(fallback?1u:0u));
    }
    return !failures;
}
static void hand_checked(void)
{
    Case t={.kind=SPRITE,.budget=240};setup(&t,1);execute(&t,0,1);
    CHECK("slice execution selected",board_slice_executions==1);
    CHECK("native callback route selected",board_native_iterations[CN_NATIVE_SPRITE_CLEAR]>0);
    CHECK("native cycle total unchanged",cpu.cycles_remaining==0 && cpu.pc==0x484);
    t.kind=READ_BUS_ERROR;t.budget=80;setup(&t,1);execute(&t,1,1);
    CHECK("callback bus error is raised on sliced route",callback_faults>0);
    CHECK("bus error exception frame is complete",cpu.a_regs[7].l==0x187fe2);
    CHECK("fault escape clears active trap",!cpu.fault_trap_active && !cpu.exception_depth);
    CHECK("operand bus error preserves fault address",cpu.fault_address==0x184100);
    t.kind=REPEATED_FAULT;t.budget=752;setup(&t,1);execute(&t,0,1);
    CHECK("one recovery target handles repeated faults",cpu.a_regs[7].l<=0x187ff0u-28u);
    CHECK("progress before faults is retained",board.ram[0x100/2]!=0xa55au+(0x100/2)*17u);
    CHECK("repeated faults leave no live trap",!cpu.fault_trap_active && !cpu.exception_depth);
    const unsigned observer_cases[]={NORMAL,NORMAL,ODD_JUMP,NORMAL,NORMAL,POLL,
        NORMAL,ODD_READ,POLL,NORMAL,ODD_READ,IRQ,NORMAL,NORMAL,ILLEGAL,
        NORMAL,NORMAL,NORMAL};
    for(unsigned observer=1;observer<OBSERVER_COUNT;observer++){
        t.kind=observer_cases[observer];t.observer=observer;setup(&t,1);execute(&t,0,1);
        CHECK("installed observer is actually invoked",events>0);
        CHECK("invoked observer uses original recovery",board_slice_executions==0 && board_slice_fallbacks==1);
    }
}
static void differential(void)
{
    for(unsigned kind=0;kind<CASE_COUNT;kind++)for(unsigned budget=0;budget<=752;budget++){
        Case t={.kind=kind,.budget=budget,.flags=budget&31u};
        if(!compare(&t,0))return;
        if(!compare(&t,1))return;
    }
    const int debts[]={-752,-260,-54,-17,-1,0,19};
    for(unsigned kind=0;kind<CASE_COUNT;kind++)for(unsigned flags=0;flags<32;flags++)
    for(unsigned d=0;d<sizeof(debts)/sizeof(*debts);d++){
        Case t={.kind=kind,.budget=752,.flags=flags,.debt=debts[d]};
        if(!compare(&t,0))return;
    }
    for(unsigned observer=1;observer<OBSERVER_COUNT;observer++)
    for(unsigned kind=0;kind<CASE_COUNT;kind++){
        Case t={.kind=kind,.observer=observer,.budget=752,.flags=31,.debt=-7};
        if(!compare(&t,0))return;
        /* Direct API observers are non-reentrant by contract. The board's
         * recursive-hook case above must use original per-step recovery. */
        if(observer!=NESTED_STEP && !compare(&t,1))return;
    }
    for(unsigned kind=READ_BUS_ERROR;kind<=FETCH_BUS_ERROR;kind++)
    for(unsigned budget=0;budget<=752;budget++){
        Case t={.kind=kind,.budget=budget,.flags=budget&31u};
        if(!compare(&t,1))return;
    }
}
static void boundary_sequence(void)
{
    Case t={.kind=MMIO,.flags=31,.debt=-12};
    Board expected_board;M68kCpu expected;BoardDevices expected_devices;
    for(int sliced=0;sliced<2;sliced++){
        setup(&t,sliced);
        for(unsigned line=0;line<274;line++){
            board_begin_scanline(line);
            board_execute_cycles(508);board_execute_cycles(4);board_execute_cycles(240);
        }
        M68kCpu actual=cpu;memset(actual.fault_trap,0,sizeof(actual.fault_trap));
        BoardDevices devices;board_get_devices(&devices);
        if(!sliced){expected_board=board;expected=actual;expected_devices=devices;}
        else{
            CHECK("multi-line board memory and DMA match",!memcmp(&expected_board,&board,sizeof(board)));
            CHECK("multi-line complete CPU and debt match",!memcmp(&expected,&actual,sizeof(actual)));
            CHECK("multi-line HBlank/VBlank/IRQ latches match",!memcmp(&expected_devices,&devices,sizeof(devices)));
            CHECK("every split scanline uses sliced execution",board_slice_executions==274u*3u);
        }
    }
}
int main(void)
{
    hand_checked();if(!failures)differential();if(!failures)boundary_sequence();
    printf("slice executor: %u checks, %u failures\n",checks,failures);
    return failures?1:0;
}
