/* R10 poll kernels: the unchanged interpreter is the state oracle. Require
 * actual native activity at all six instruction entries, including budgets
 * ending after ADDI, bit access, and branch; compare devices as well as CPU. */
#include "board.h"
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifndef CN_NATIVE_KERNELS_API
enum { CN_KERNEL_POLL, CN_KERNEL_OBJECT_WALK, CN_KERNEL_TILE_QUERY, CN_KERNEL_COUNT };
static unsigned board_native_kernel_instructions[CN_KERNEL_COUNT];
static void board_set_native_kernels(int enabled) { (void)enabled; }
#endif

typedef struct {
    unsigned pc,budget,debt,counter,flags,signal,blank,latch,guard,mode,high;
} Case;
typedef struct {
    M68kCpu cpu;
    Board board;
    BoardDevices devices;
    unsigned events,hash;
} Result;
static unsigned char rom[CN_PROGRAM_BYTES];
static Result expected,actual;
static unsigned cases,active[6],events,event_hash;
static unsigned long long retired;
static M68kRead16Callback saved_read;
static M68kWrite16Callback saved_write;
static M68kIntAckCallback saved_ack;
static void fail(const char *why) { fprintf(stderr,"FAIL %s\n",why);exit(1); }
static void event(unsigned n) { ++events;event_hash=(event_hash^n)*16777619u; }
static void observer(M68kCpu *c,u32 pc) { event(pc);event(c->sr); }
static void fc_observer(M68kCpu *c,unsigned fc) { (void)c;event(fc); }
static int wait_observer(M68kCpu *c,u32 a,M68kSize s,bool w)
{ (void)c;event(a);event((unsigned)s|(w?256u:0u));return 1; }
static u16 read_observer(M68kCpu *c,u32 a) { event(a);return saved_read(c,a); }
static void write_observer(M68kCpu *c,u32 a,u16 v) { event(a);event(v);saved_write(c,a,v); }
static int ack_observer(M68kCpu *c,int level) { event((unsigned)level);return saved_ack(c,level); }
static void reset_observer(M68kCpu *c) { event(c->pc); }
static int tas_observer(M68kCpu *c) { event(c->pc);return 1; }
static int illegal_observer(M68kCpu *c,int op) { event(c->pc);event((unsigned)op);return 0; }

static unsigned run(Case t,int enabled,Result *out)
{
    board_reset(rom,CN_DEFAULT_DIP);
    board_set_native_blocks(0);board_set_fast_polls(0);
    board_set_native_routines(enabled&&t.mode!=1);
    board_set_native_kernels(enabled&&t.mode!=2);
    board_set_slice_exec(enabled&&t.mode!=3);
    for(unsigned i=0;i<8;i++){
        cpu.d_regs[i].l=0x11223344u+i*0x1020304u;
        cpu.a_regs[i].l=0x184200u+i*32u;
    }
    cpu.a_regs[7].l=0x187ff0u;cpu.ssp=0x187ff0u;cpu.usp=0x187e00u;
    /* RTS leaves original ROM and enters a harmless ordinary-RAM BRA loop;
     * no replacement of ROM code is required for terminating poll cases. */
    board.ram[0]=0x60feu;cpu.write32_cb(&cpu,0x187ff0u,0x184000u);
    board.ram[0xd20/2]=board.ram[0xd22/2]=(u16)t.counter;
    board.ram[0xd1c/2]=(u16)(0xa15au|(t.signal?0x400u:0));
    board.system=0xa555u;
    cpu.write16_cb(&cpu,0x1bc042u,(u16)(t.counter^0xf0f0u));
    cpu.write16_cb(&cpu,0x1bc0eeu,(u16)(t.counter^0x0f0fu));
    cpu.write16_cb(&cpu,0x1bc0a8u,0x56u);
    (void)cpu.read16_cb(&cpu,0x1bc22cu);
    if(t.flags&1u)(void)cpu.read16_cb(&cpu,0x1bc34cu);
    if(t.latch==1)cpu.write16_cb(&cpu,0x1bc1c8u,8);
    if(t.latch==2)cpu.write16_cb(&cpu,0x1bc1c8u,0);
    if(t.latch==3)cpu.write16_cb(&cpu,0x1bc004u,0xabcd);
    cpu.pc=t.pc|t.high;cpu.ppc=0x123456u;cpu.ir=0xa55a;
    cpu.sr=(u16)(0x2700u|t.flags);
    cpu.fault_pc=0xdeadfaceu;cpu.fault_pc_valid=true;
    cpu.fault_address=0xabcdefu;cpu.fault_ir=0x1234;cpu.fault_ssw=0x5678;
    cpu.fault_bus_word=0x9abc;cpu.fault_bus_word_valid=false;
    cpu.exception_thrown=7;cpu.in_address_error=true;cpu.in_bus_error=true;
    cpu.fault_program_access=true;cpu.fault_valid=true;cpu.group0_fault=true;
    cpu.memory_callback_state=2;
    cpu.cycles_remaining=-(int)t.debt;cpu.target_cycles=0;
    board_begin_scanline(t.blank?0u:8u);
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
    case 11:saved_read=cpu.read16_cb;cpu.read16_cb=read_observer;break;
    case 12:saved_write=cpu.write16_cb;cpu.write16_cb=write_observer;break;
    case 13:saved_ack=cpu.int_ack;cpu.int_ack=ack_observer;break;
    case 14:cpu.reset_cb=reset_observer;break;
    case 15:cpu.tas_cb=tas_observer;break;
    case 16:cpu.illg_cb=illegal_observer;break;
    case 17:cpu.operand_program_space=true;break;
    case 18:cpu.fault_bus_word_valid=true;break;
    }
    events=0;event_hash=2166136261u;
    board_execute_cycles((int)t.budget);
    memset(out,0,sizeof(*out));out->cpu=cpu;
    memset(out->cpu.fault_trap,0,sizeof(out->cpu.fault_trap));
    out->board=board;board_get_devices(&out->devices);
    out->events=events;out->hash=event_hash;
    return board_native_kernel_instructions[CN_KERNEL_POLL];
}
static unsigned compare(Case t,int forbidden)
{
    unsigned baseline=run(t,0,&expected),native=run(t,1,&actual);
    ++cases;
    if(baseline)fail("disabled kernels retired instructions");
    if(memcmp(&expected,&actual,sizeof(expected))){
        fprintf(stderr,"case=%u pc=%x budget=%u debt=%u counter=%x flags=%x signal=%u blank=%u latch=%u guard=%u mode=%u high=%x native=%u\n",
            cases,t.pc,t.budget,t.debt,t.counter,t.flags,t.signal,t.blank,t.latch,t.guard,t.mode,t.high,native);
        fprintf(stderr,"pc=%x/%x ppc=%x/%x ir=%x/%x sr=%x/%x remaining=%d/%d faultpc=%x/%x valid=%u/%u\n",
            expected.cpu.pc,actual.cpu.pc,expected.cpu.ppc,actual.cpu.ppc,expected.cpu.ir,actual.cpu.ir,
            expected.cpu.sr,actual.cpu.sr,expected.cpu.cycles_remaining,actual.cpu.cycles_remaining,
            expected.cpu.fault_pc,actual.cpu.fault_pc,expected.cpu.fault_pc_valid,actual.cpu.fault_pc_valid);
        const unsigned char *a=(const unsigned char *)&expected,*b=(const unsigned char *)&actual;
        for(size_t i=0;i<sizeof(expected);i++)if(a[i]!=b[i]){
            fprintf(stderr,"first difference=%zu: %02x/%02x (Board=%zu Devices=%zu)\n",i,a[i],b[i],offsetof(Result,board),offsetof(Result,devices));break;
        }
        fail("poll differs from original interpreter");
    }
    if(forbidden&&native)fail("guarded poll accelerated");
    retired+=native;return native;
}
int main(void)
{
    FILE *f=fopen("data/regions/maincpu.bin","rb");
    if(!f||fread(rom,1,sizeof(rom),f)!=sizeof(rom)||fgetc(f)!=EOF)fail("original ROM unavailable");
    fclose(f);
    static const unsigned entries[]={0x1148,0x1150,0x1158,0x115c,0x1164,0x116c};
    static const unsigned counters[]={0,1,0x7ffe,0x7fff,0x8000,0xfffe,0xffff};
    static const unsigned edges[]={1,8,9,20,21,24,25,44,45,48,49,54,55,58,59,752};
    /* All per-scanline budget residues, with both loop conditions and the
     * pending same-address or unrelated protection latch states. */
    for(unsigned e=0;e<6;e++)for(unsigned budget=0;budget<=752;budget++)for(unsigned p=0;p<4;p++){
        Case t={entries[e],budget,(budget%17u==0)?7u:0u,counters[(budget+p)%7],
            (budget+p*7u)&31u,p&1u,(p>>1)&1u,p,0,0,0};
        if(compare(t,0))++active[e];
    }
    /* Every CCR at overflow/wrap boundaries and both blank levels. */
    for(unsigned e=0;e<6;e++)for(unsigned c=0;c<7;c++)for(unsigned flags=0;flags<32;flags++)
    for(unsigned n=0;n<sizeof(edges)/sizeof(*edges);n++){
        Case t={entries[e],edges[n],0,counters[c],flags,n&1u,(n>>1)&1u,n&3u,0,0,0};
        if(compare(t,0))++active[e];
    }
    for(unsigned e=0;e<6;e++){
        Case t={entries[e],1,0,0xffff,31,0,1,0,0,0,0};
        for(unsigned guard=1;guard<=18;guard++){t.guard=guard;compare(t,1);}
        t.guard=0;t.budget=752;
        for(unsigned mode=1;mode<=3;mode++){t.mode=mode;compare(t,mode!=3);}
        t.mode=0;t.high=0x1000000u;compare(t,1);
        t.high=0;
        unsigned base=e<3?0x1148u:0x115cu;
        for(unsigned n=0;n<20;n++){
            rom[base+n]^=1u;compare(t,1);rom[base+n]^=1u;
        }
    }
    for(unsigned e=0;e<6;e++)if(!active[e]){
        fprintf(stderr,"unaccelerated poll entry=%x\n",entries[e]);fail("no new native poll execution at required entry");
    }
    printf("R10 polls: %u complete-state differential cases; all 6 entries accelerated; %llu native instructions\n",cases,retired);
    return 0;
}
