/* The separately linked, frozen R14 core is the execution oracle. The real
 * board dispatcher must retire supported instructions, while every rejection
 * preserves the complete CPU/board/device state and callback ordering. */
#include "../src/board.c"
#include <stdio.h>
#include <stdlib.h>
#include <limits.h>

extern int oracle_m68k_execute(M68kCpu *,int);
extern unsigned board_native_hot_control_instructions __attribute__((weak));
enum { CODE=0xb0000, TARGET=0xb0100 };
typedef struct {
    unsigned pc,op,ext,low,sp,target,areg,index,count,flags,guard,mode,program;
    int budget,debt;
} Case;
typedef struct {
    M68kCpu cpu;
    Board board;
    BoardDevices devices;
    BoardMapGenerations generations;
    unsigned events,hash;
} State;
static u8 test_rom[CN_PROGRAM_BYTES];
static u8 original_tail[8];
static State expected,actual;
static unsigned cases,active,events,event_hash,in_oracle,callback_depth;
static unsigned long long retired;
static void fail(const char *why){fprintf(stderr,"FAIL %s\n",why);exit(1);}
static void event(unsigned x){++events;event_hash=(event_hash^x)*16777619u;}
static void observer(M68kCpu *c,u32 pc){event(pc);event(c->sr);}
static void fc_observer(M68kCpu *c,unsigned fc){(void)c;event(fc);}
static int wait_observer(M68kCpu *c,u32 a,M68kSize s,bool w)
{(void)c;event(a);event((unsigned)s|(w?256u:0u));return 1;}
static u8 r8(M68kCpu *c,u32 a){event(a);return read_byte(c,a);}
static u16 r16(M68kCpu *c,u32 a){event(a);return read_word(c,a);}
static u32 r32(M68kCpu *c,u32 a){event(a);return read_long(c,a);}
static void w8(M68kCpu *c,u32 a,u8 v){event(a);event(v);write_byte(c,a,v);}
static void w16(M68kCpu *c,u32 a,u16 v){event(a);event(v);write_short(c,a,v);}
static void w32(M68kCpu *c,u32 a,u32 v){event(a);event(v);write_long(c,a,v);}
static int ack(M68kCpu *c,int l){event((unsigned)l);return interrupt_ack(c,l);}
static void reset_hook(M68kCpu *c){event(c->pc);}
static int tas_hook(M68kCpu *c){event(c->pc);return 1;}
static int illegal_hook(M68kCpu *c,int op){event(c->pc);event((unsigned)op);return 0;}
static void shorten_hook(M68kCpu *c,u32 pc){event(pc);m68k_end_timeslice(c);}
static void nested_hook(M68kCpu *c,u32 pc)
{
    event(pc);
    if(callback_depth)return;
    ++callback_depth;c->instr_hook_cb=0;
    if(in_oracle)oracle_m68k_execute(c,17);else board_execute_cycles(17);
    c->instr_hook_cb=nested_hook;--callback_depth;
}
static void put16(unsigned a,unsigned v){test_rom[a]=(u8)(v>>8);test_rom[a+1]=(u8)v;}
static void put32(unsigned a,u32 v){put16(a,v>>16);put16(a+2,v);}
static void patch(Case t)
{
    memcpy(test_rom+CN_PROGRAM_BYTES-sizeof(original_tail),original_tail,sizeof(original_tail));
    for(unsigned a=CODE;a<CODE+64;a+=2)put16(a,0x4e71);
    put16(CODE,t.op);put16(CODE+2,t.ext);put16(CODE+4,t.low);
    put16(TARGET,0x4ef9);put32(TARGET+2,0x184000);
    if(t.program){
        /* NOP; MOVEQ #-1,D0; JSR target; NOP; LEA 8(A0),A1;
         * DBF D7; JMP ordinary RAM. The callee writes the real stack with
         * MOVEQ and returns; the tail must preserve exact last metadata. */
        static const u16 words[]={0x4e71,0x70ff,0x4eb9,0x000b,0x0120,
            0x4e71,0x43e8,0x0008,0x51cf,0xfff0,0x4ef9,0x0018,0x4000};
        for(unsigned i=0;i<sizeof(words)/sizeof(*words);i++)put16(CODE+2*i,words[i]);
        put16(TARGET+0x20,0x7207);put16(TARGET+0x22,0x4e75);
        if(t.program>=2 && t.program<=4){
            /* An unsupported SR/STOP operation divides two admitted bursts. */
            put16(CODE+10,t.program==4?0x4e72:0x46fc);
            put16(CODE+12,t.program==3?0xa700:0x2000);
            put16(CODE+14,0x4e71);
        }
        if(t.program==6){
            /* A real callee replaces its caller's return address in RAM. */
            put16(TARGET+0x20,0x2ebc);put32(TARGET+0x22,TARGET);
            put16(TARGET+0x26,0x4e75);
        }
    }
    if(t.pc>=CN_PROGRAM_BYTES-6u && t.pc<=CN_PROGRAM_BYTES-2u && !(t.pc&1u)){
        put16(t.pc,t.op);
        if(t.pc<=CN_PROGRAM_BYTES-4u)put16(t.pc+2u,t.ext);
        if(t.pc<=CN_PROGRAM_BYTES-6u)put16(t.pc+4u,t.low);
    }
}
static void guard(unsigned n)
{
    switch(n){
    case 1:cpu.sr|=0x8000;break;
    case 2:cpu.sr&=(u16)~0x700u;cpu.irq_level=5;break;
    case 3:cpu.nmi_pending=true;break;
    case 4:cpu.trace_pending=true;break;
    case 5:cpu.stopped=true;break;
    case 6:cpu.model=M68K_MODEL_68010;break;
    case 7:cpu.instr_hook_cb=observer;break;
    case 8:cpu.pc_changed_cb=observer;break;
    case 9:cpu.fc_cb=fc_observer;break;
    case 10:cpu.wait_bus=wait_observer;break;
    case 11:cpu.read8_cb=r8;break;
    case 12:cpu.read16_cb=r16;break;
    case 13:cpu.read32_cb=r32;break;
    case 14:cpu.write8_cb=w8;break;
    case 15:cpu.write16_cb=w16;break;
    case 16:cpu.write32_cb=w32;break;
    case 17:cpu.int_ack=ack;break;
    case 18:cpu.reset_cb=reset_hook;break;
    case 19:cpu.tas_cb=tas_hook;break;
    case 20:cpu.illg_cb=illegal_hook;break;
    case 21:cpu.operand_program_space=true;break;
    case 22:cpu.fault_bus_word_valid=true;break;
    case 23:cpu.instr_hook_cb=shorten_hook;break;
    case 24:cpu.instr_hook_cb=nested_hook;break;
    }
}
static unsigned count(void)
{unsigned *volatile value=&board_native_hot_control_instructions;return value?*value:0;}
static void capture(State *out)
{
    memset(out,0,sizeof(*out));out->cpu=cpu;
    memset(out->cpu.fault_trap,0,sizeof(out->cpu.fault_trap));
    out->board=board;board_get_devices(&out->devices);
    out->generations=board_map_generations;out->events=events;out->hash=event_hash;
}
static unsigned run(Case t,int native,State *out)
{
    patch(t);board_map_generations=(BoardMapGenerations){.epoch=123};
    board_reset(test_rom,CN_DEFAULT_DIP);
    board_set_native_routines(native);board_set_native_functions(native);
    board_set_native_blocks(native);board_set_fast_polls(native);
    board_set_slice_exec(native && t.mode!=1);board_set_rom_bus(t.mode!=2);
    if(t.mode==4)board_set_native_bodies(0);
    if(t.mode==5)board_set_native_functions(0);
    for(unsigned i=0;i<8192;i++)board.ram[i]=(u16)(0xa55au+i*17u);
    board.ram[0]=0x60fe;
    for(unsigned i=0;i<8;i++){
        cpu.d_regs[i].l=0x11223344u+i*0x1020304u;
        cpu.a_regs[i].l=t.areg;
    }
    cpu.d_regs[0].l=t.index;cpu.d_regs[7].l=t.count;
    cpu.a_regs[7].l=t.sp;cpu.ssp=0x187ff0;cpu.usp=0x187e00;
    if(!(t.sp&1u) && t.sp-0x184000u<=0x3ffcu)write_long(&cpu,t.sp,t.target);
    cpu.pc=t.pc;cpu.ppc=0x123456;cpu.ir=0xa55a;cpu.sr=(u16)(0x2700u|t.flags);
    cpu.fault_pc=0xdeadfaceu;cpu.fault_pc_valid=true;
    cpu.fault_address=0xabcdef;cpu.fault_ir=0x1234;cpu.fault_ssw=0x5678;
    cpu.fault_bus_word=0x9abc;cpu.fault_bus_word_valid=false;
    cpu.exception_thrown=7;cpu.in_address_error=true;cpu.in_bus_error=true;
    cpu.fault_program_access=true;cpu.fault_valid=true;cpu.group0_fault=true;
    cpu.memory_callback_state=2;cpu.cycles_remaining=-t.debt;cpu.target_cycles=0;
    board_begin_scanline(8);events=0;event_hash=2166136261u;callback_depth=0;
    in_oracle=!native;
    if(t.mode==3 || t.mode==6){
        if(native)board_execute_cycles(1);else oracle_m68k_execute(&cpu,1);
        cpu.pc=t.pc;cpu.cycles_remaining=-t.debt;
        if(t.mode==6)put16(CODE,0x7eff);
    }
    guard(t.guard);
    if(t.program==2 || t.program==4)cpu.irq_level=5;
    unsigned before=count();
    if(native)board_execute_cycles(t.budget);else oracle_m68k_execute(&cpu,t.budget);
    capture(out);return count()-before;
}
static unsigned compare(Case t,int minimum)
{
    run(t,0,&expected);unsigned n=run(t,1,&actual);++cases;
    if(memcmp(&expected,&actual,sizeof(expected)) || (minimum>=0 &&
       (minimum?n<(unsigned)minimum:n!=0))){
        fprintf(stderr,"case=%u pc=%x op=%04x ext=%04x low=%04x budget=%d debt=%d sp=%x target=%x areg=%x index=%x count=%x flags=%x guard=%u mode=%u program=%u retired=%u min=%d\n",
            cases,t.pc,t.op,t.ext,t.low,t.budget,t.debt,t.sp,t.target,t.areg,t.index,t.count,t.flags,t.guard,t.mode,t.program,n,minimum);
        fprintf(stderr,"PC %x/%x PPC %x/%x IR %x/%x SR %x/%x cycles %d/%d faultPC %x/%x valid %u/%u events %u/%u\n",
            expected.cpu.pc,actual.cpu.pc,expected.cpu.ppc,actual.cpu.ppc,expected.cpu.ir,actual.cpu.ir,expected.cpu.sr,actual.cpu.sr,
            expected.cpu.cycles_remaining,actual.cpu.cycles_remaining,expected.cpu.fault_pc,actual.cpu.fault_pc,expected.cpu.fault_pc_valid,actual.cpu.fault_pc_valid,expected.events,actual.events);
        const u8 *a=(const u8 *)&expected,*b=(const u8 *)&actual;
        for(size_t i=0;i<sizeof(expected);i++)if(a[i]!=b[i]){
            fprintf(stderr,"first state difference %zu %02x/%02x (board=%zu devices=%zu)\n",i,a[i],b[i],offsetof(State,board),offsetof(State,devices));break;
        }
        fail("hot control differs from frozen interpreter or did not execute");
    }
    retired+=n;active+=n!=0;return n;
}
static Case normal(unsigned opcode)
{
    return (Case){.pc=CODE,.op=opcode,.ext=0,.low=TARGET,.sp=0x187ff0,
        .target=TARGET,.areg=TARGET,.index=0,.count=0xa55a0001,.flags=31,.budget=1};
}
int main(int argc,char **argv)
{
    FILE *f=fopen("data/regions/maincpu.bin","rb");
    if(!f || fread(test_rom,1,sizeof(test_rom),f)!=sizeof(test_rom) || fgetc(f)!=EOF)fail("original ROM unavailable");
    fclose(f);memcpy(original_tail,test_rom+CN_PROGRAM_BYTES-sizeof(original_tail),sizeof(original_tail));
    Case t=normal(0x4e71);t.program=1;t.budget=110;compare(t,2);
    if(argc==2 && !strcmp(argv[1],"--red"))return 0;
    /* Each whitelisted operation must really execute, including a false
     * branch with an odd target and a terminating DBF with that target. */
    const unsigned operations[]={0x4e71,0x70ff,0x4e75,0x60fe,0x6100,0x6701,
        0x51cf,0x4eb9,0x4eba,0x4ef9,0x41f8,0x43e8};
    for(unsigned i=0;i<sizeof(operations)/sizeof(*operations);i++){
        t=normal(operations[i]);t.flags=0;t.count=0;
        if(t.op==0x4eb9 || t.op==0x4ef9){t.ext=TARGET>>16;t.low=TARGET&65535u;}
        else t.ext=0x00fe;
        if(t.op==0x51cf)t.ext=1;
        compare(t,1);
    }
    /* Exhaustive dispatch discrimination: every opcode, not just known PCs. */
    for(unsigned op=0;op<65536;op++){
        t=normal(op);t.flags=op&31u;t.ext=(op&1u)?0x8001:0;t.low=0x100;
        compare(t,-1);
    }
    /* Every branch condition, CCR, displacement size and counter wrap. */
    const unsigned disps[]={0,2,0x7e,0x80,0xfe,0xff};
    const unsigned counter[]={0,1,2,0x7fff,0x8000,0xffff};
    for(unsigned cc=0;cc<16;cc++)for(unsigned flags=0;flags<32;flags++)
    for(unsigned d=0;d<6;d++){
        t=normal(0x6000u|(cc<<8)|disps[d]);t.flags=flags;t.ext=0x00fe;
        compare(t,-1);
        t=normal(0x50c8u|(cc<<8)|7u);t.flags=flags;t.ext=0x00fe;
        t.count=0x12340000u|counter[d];compare(t,-1);
    }
    /* All control addressing modes, index widths/signs, and A7 overlap. */
    const unsigned ext[]={0,8,0xfffe,0x000b,0x0802,0x8002,0x8802,0x98fe};
    const unsigned index[]={0,2,0xfffe,0xffff0000,0x80000000};
    for(unsigned kind=0;kind<3;kind++)for(unsigned mode=0;mode<8;mode++)
    for(unsigned reg=0;reg<8;reg++)for(unsigned x=0;x<8;x++)for(unsigned v=0;v<5;v++){
        t=normal((kind==0?0x4e80u:kind==1?0x4ec0u:0x4fc0u)|(mode<<3)|reg);
        t.ext=ext[x];t.low=TARGET;t.index=index[v];compare(t,-1);
    }
    const unsigned stacks[]={0x183ffe,0x184000,0x184002,0x184004,0x184006,
        0x187ffa,0x187ffc,0x187ffe,0x188000,0x184001,0x190000,0x1187ff0,0,0xfffffffe};
    const unsigned targets[]={0,TARGET,TARGET+1,0xbffff,0xc0000,0x184000,0x190000,0x10b0100,0xffffffff};
    for(unsigned k=0;k<3;k++)for(unsigned s=0;s<sizeof(stacks)/sizeof(*stacks);s++)
    for(unsigned a=0;a<sizeof(targets)/sizeof(*targets);a++){
        t=normal(k==0?0x4e75:k==1?0x4eb9:0x6100);t.sp=stacks[s];t.target=targets[a];
        t.ext=k==1?targets[a]>>16:0x00fe;t.low=targets[a]&65535u;compare(t,-1);
    }
    /* Every partial budget includes real control chains and unsupported
     * operations that can change IRQ/trace/STOP between those chains. */
    for(unsigned program=1;program<=6;program++)for(int budget=0;budget<=752;budget++){
        t=normal(0x4e71);t.program=program;t.budget=budget;
        t.debt=budget%17==0?7:0;compare(t,-1);
    }
    for(unsigned g=1;g<=24;g++)for(unsigned mode=0;mode<5;mode++){
        t=normal(0x4e71);t.guard=g;t.mode=mode;t.program=1;t.budget=1;
        compare(t,g==24?-1:0);
    }
    for(unsigned mode=1;mode<7;mode++){
        t=normal(0x4e71);t.mode=mode;t.program=1;t.budget=110;
        compare(t,mode==1 || mode==4 || mode==5?0:1);
    }
    const unsigned edge_ops[]={0x4e71,0x4e75,0x70ff,0x60fe,0x51cf,0x4eb9,0x41f8,0x41d0};
    for(unsigned i=0;i<sizeof(edge_ops)/sizeof(*edge_ops);i++)for(unsigned tail=2;tail<=6;tail+=2){
        t=normal(edge_ops[i]);t.pc=CN_PROGRAM_BYTES-tail;t.ext=TARGET>>16;t.low=TARGET;
        compare(t,-1);
    }
    const unsigned bad_pc[]={CODE+1,CODE|0x1000000u,CODE|0xff000000u,CN_PROGRAM_BYTES,0xfffffffeu};
    for(unsigned i=0;i<sizeof(bad_pc)/sizeof(*bad_pc);i++){
        t=normal(0x4e71);t.pc=bad_pc[i];compare(t,0);
    }
    for(int debt=-1;debt<=753;debt+=377){
        t=normal(0x4e71);t.program=1;t.debt=debt;t.budget=0;compare(t,-1);
    }
    /* A self-call must keep pushing physical return words, never a host
     * continuation. Every positive budget retains its ordinary overshoot. */
    for(int budget=1;budget<=752;budget++){
        t=normal(0x4eb9);t.ext=CODE>>16;t.low=CODE;t.budget=budget;compare(t,1);
    }
    /* Matching old kernels always get first refusal. The JMP reaches the
     * existing RTS wrapper with exactly its expected return address. */
    t=normal(0x4ef9);t.ext=0;t.low=0x313c;t.target=0x317a;t.budget=14;
    if(compare(t,1)!=1 || board_native_sprite_driver_instructions!=1)
        fail("hot burst bypassed an existing native entry");
    t=normal(0x4e75);t.pc=0x313c;
    if(compare(t,1)!=1 || board_native_sprite_driver_instructions)
        fail("declining native wrapper did not hand off to checked control");
    printf("Hot control: %u frozen-core complete-state cases; %u active; %llu retired instructions\n",cases,active,retired);
    return 0;
}
