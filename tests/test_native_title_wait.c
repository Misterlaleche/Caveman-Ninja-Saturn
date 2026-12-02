/* The original interpreter is the oracle for the counted title input wait.
 * Removing the native path must fail activity assertions; wrong writes,
 * branches, cycles, flags, fault metadata or observer ordering must fail the
 * complete CPU/board/device comparison. No original program bytes are patched
 * except deliberate signature-rejection cases, applied to both executions. */
#include "board.h"
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    unsigned pc,budget,debt,count,flags,buttons,output,guard,mode,high;
} Case;
typedef struct {
    M68kCpu cpu;
    Board board;
    BoardDevices devices;
    unsigned events,hash;
} Result;
static unsigned char rom[CN_PROGRAM_BYTES];
static Result expected,actual;
static unsigned cases,active[7],events,event_hash;
static unsigned long long retired;
static M68kRead8Callback saved_read8;
static M68kRead16Callback saved_read16;
static M68kRead32Callback saved_read32;
static M68kWrite8Callback saved_write8;
static M68kWrite16Callback saved_write16;
static M68kWrite32Callback saved_write32;
static M68kIntAckCallback saved_ack;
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

static unsigned run(Case t,int enabled,Result *out)
{
    board_reset(rom,CN_DEFAULT_DIP);
    board_set_native_blocks(0);board_set_fast_polls(0);
    board_set_native_functions(0);
    board_set_native_routines(enabled&&t.mode!=1);
    board_set_native_kernels(enabled&&t.mode!=2);
    board_set_slice_exec(enabled&&t.mode!=3);
    for(unsigned i=0;i<8;i++){
        cpu.d_regs[i].l=0x11223344u+i*0x1020304u;
        cpu.a_regs[i].l=0x184200u+i*32u;
    }
    cpu.d_regs[7].l=t.count;
    cpu.a_regs[7].l=cpu.ssp=0x187ff0u;cpu.usp=0x187e00u;
    /* A completed DBF/RTS enters an ordinary RAM loop, leaving the ROM intact. */
    board.ram[0]=0x60feu;cpu.write32_cb(&cpu,0x187ff0u,0x184000u);
    board.ram[0xd0a/2]=(u16)t.buttons;
    board.ram[0x3498/2]=(u16)t.output;
    /* Distinct surrounding words expose a wrong byte lane or address. */
    board.ram[0xd08/2]=0x4ea2;board.ram[0xd0c/2]=0x59d3;
    board.ram[0x3496/2]=0xabcd;board.ram[0x349a/2]=0x1234;
    cpu.write16_cb(&cpu,0x1bc042u,0x7e35);
    cpu.write16_cb(&cpu,0x1bc0eeu,0x15a9);
    cpu.write16_cb(&cpu,0x1bc0a8u,0x56);
    cpu.pc=t.pc|t.high;cpu.ppc=0x123456u;cpu.ir=0xa55a;
    cpu.sr=(u16)(0x2700u|t.flags);
    cpu.fault_pc=0xdeadfaceu;cpu.fault_pc_valid=true;
    cpu.fault_address=0xabcdefu;cpu.fault_ir=0x1234;cpu.fault_ssw=0x5678;
    cpu.fault_bus_word=0x9abc;cpu.fault_bus_word_valid=false;
    cpu.exception_thrown=7;cpu.in_address_error=true;cpu.in_bus_error=true;
    cpu.fault_program_access=true;cpu.fault_valid=true;cpu.group0_fault=true;
    cpu.memory_callback_state=2;
    cpu.cycles_remaining=-(int)t.debt;cpu.target_cycles=0;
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
    memset(out,0,sizeof(*out));out->cpu=cpu;
    memset(out->cpu.fault_trap,0,sizeof(out->cpu.fault_trap));
    out->board=board;board_get_devices(&out->devices);
    out->events=events;out->hash=event_hash;
    return board_native_kernel_instructions[CN_KERNEL_POLL];
}
static unsigned compare(Case t,int minimum)
{
    unsigned baseline=run(t,0,&expected),native=run(t,1,&actual);
    ++cases;
    if(baseline)fail("disabled kernels retired instructions");
    if(memcmp(&expected,&actual,sizeof(expected)) ||
       (minimum>=0 && (minimum?native<(unsigned)minimum:native!=0))){
        fprintf(stderr,"case=%u pc=%x budget=%u debt=%u count=%x flags=%x buttons=%x output=%x guard=%u mode=%u high=%x native=%u minimum=%d\n",
            cases,t.pc,t.budget,t.debt,t.count,t.flags,t.buttons,t.output,t.guard,t.mode,t.high,native,minimum);
        fprintf(stderr,"pc=%x/%x ppc=%x/%x ir=%x/%x sr=%x/%x remaining=%d/%d faultpc=%x/%x valid=%u/%u\n",
            expected.cpu.pc,actual.cpu.pc,expected.cpu.ppc,actual.cpu.ppc,expected.cpu.ir,actual.cpu.ir,
            expected.cpu.sr,actual.cpu.sr,expected.cpu.cycles_remaining,actual.cpu.cycles_remaining,
            expected.cpu.fault_pc,actual.cpu.fault_pc,expected.cpu.fault_pc_valid,actual.cpu.fault_pc_valid);
        const unsigned char *a=(const unsigned char *)&expected,*b=(const unsigned char *)&actual;
        for(size_t i=0;i<sizeof(expected);i++)if(a[i]!=b[i]){
            fprintf(stderr,"first difference=%zu: %02x/%02x (Board=%zu Devices=%zu)\n",i,a[i],b[i],offsetof(Result,board),offsetof(Result,devices));break;
        }
        fail("title wait differs from interpreter or did not accelerate");
    }
    retired+=native;return native;
}
int main(void)
{
    FILE *f=fopen("data/regions/maincpu.bin","rb");
    if(!f||fread(rom,1,sizeof(rom),f)!=sizeof(rom)||fgetc(f)!=EOF)fail("original ROM unavailable");
    fclose(f);
    static const unsigned entries[]={0x225ba,0x225c2,0x225ca,0x225d2,0x2264c,0x22654,0x226ae};
    static const unsigned counts[]={0,1,2,0x7fff,0x8000,0xfffe,0xffffffff};
    static const unsigned edges[]={1,10,11,14,15,20,21,40,41,60,61,70,71,90,91,100,101,110,111,114,115,752};
    /* This fails on the previous production code because the measured
     * seven-instruction hot path still executes entirely in the interpreter. */
    compare((Case){0x225ba,752,0,0x1234ffff,31,0,0xa53c,0,0,0},42);
    for(unsigned e=0;e<7;e++)for(unsigned budget=0;budget<=752;budget++)for(unsigned p=0;p<4;p++){
        Case t={entries[e],budget,(budget%17u==0)?7u:0u,counts[(budget+p)%7],
            (budget+p*7u)&31u,(p&1u?0x80u:0u)|(p&2u?0x8000u:0u),0xa53c,0,0,0};
        if(compare(t,-1))++active[e];
    }
    /* Every CCR and counter termination/wrap, including preserved D7 high bits. */
    for(unsigned e=0;e<7;e++)for(unsigned c=0;c<7;c++)for(unsigned flags=0;flags<32;flags++)
    for(unsigned n=0;n<sizeof(edges)/sizeof(*edges);n++){
        Case t={entries[e],edges[n],0,counts[c]|0x5a5a0000u,flags,0,0x5ac3,0,0,0};
        if(compare(t,1))++active[e];
    }
    for(unsigned e=0;e<7;e++){
        Case t={entries[e],1,0,0xa5a5ffff,31,0,0xa53c,0,0,0};
        for(unsigned guard=1;guard<=22;guard++){t.guard=guard;compare(t,0);}
        t.guard=0;t.budget=752;
        for(unsigned mode=1;mode<=3;mode++){t.mode=mode;compare(t,mode==3?1:0);}
        t.mode=0;t.high=0x1000000u;t.budget=1;compare(t,0);
        t.high=0;
        static const unsigned spans[][2]={{0x225ba,28},{0x2264c,12},{0x226ae,4}};
        for(unsigned s=0;s<3;s++)for(unsigned n=0;n<spans[s][1];n++){
            unsigned address=spans[s][0]+n;
            rom[address]^=1u;compare(t,0);rom[address]^=1u;
        }
    }
    for(unsigned e=0;e<7;e++)if(!active[e])fail("title entry never accelerated");
    printf("R14 title wait: %u complete-state differential cases; all 7 entries accelerated; %llu native instructions\n",cases,retired);
    return 0;
}
