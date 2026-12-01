/* Differential proof of the real-ROM display and object-ordering sites.
 * The baseline uses the unchanged instruction interpreter. No generated-code
 * decoder or semantic helper is shared with this fixture. Synthetic CPU/RAM
 * setup is confined to these tests; campaign evidence uses ordinary inputs.
 */
#include "board.h"
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Before the implementation exists, run the real baseline on both sides.
 * State equality must pass and the final activity assertion must fail RED. */
#ifndef CN_NATIVE_ROUTINES_API
static unsigned board_native_routine_instructions;
static void board_set_native_routines(int enabled) { (void)enabled; }
#endif

#define MAX_SITES 512
static unsigned char rom[CN_PROGRAM_BYTES], seen[CN_PROGRAM_BYTES/2];
static unsigned sites[MAX_SITES], site_count, checks, fused_cases, fused_sites;
static unsigned long long retired;
static unsigned events, event_hash;
static M68kRead8Callback saved_read8;
static M68kRead16Callback saved_read16;
static M68kRead32Callback saved_read32;
static M68kWrite8Callback saved_write8;
static M68kWrite16Callback saved_write16;
static M68kWrite32Callback saved_write32;
static M68kIntAckCallback saved_ack;

typedef struct {
    unsigned pc, budget, debt, flags, pattern, layout, guard;
    unsigned mutation, mutation_mask, high_pc;
} Case;
typedef struct {
    M68kCpu cpu;
    Board board;
    BoardDevices devices;
    unsigned events, event_hash;
} Result;
static Result expected, actual;

static void fail(const char *message)
{ fprintf(stderr,"FAIL %s\n",message); exit(1); }
static void event(unsigned tag,unsigned value)
{ ++events; event_hash=(event_hash^tag)*16777619u; event_hash=(event_hash^value)*16777619u; }
static void observer(M68kCpu *c,u32 a) { event(1,a); event(2,c->sr); }
static void pc_observer(M68kCpu *c,u32 a) { (void)c; event(3,a); }
static void fc_observer(M68kCpu *c,unsigned a) { (void)c; event(4,a); }
static int wait_observer(M68kCpu *c,u32 a,M68kSize s,bool w)
{ (void)c; event(5,a); event(6,(unsigned)s|(w?256u:0u)); return 1; }
static u8 read8_observer(M68kCpu *c,u32 a) { event(7,a); return saved_read8(c,a); }
static u16 read16_observer(M68kCpu *c,u32 a) { event(8,a); return saved_read16(c,a); }
static u32 read32_observer(M68kCpu *c,u32 a) { event(9,a); return saved_read32(c,a); }
static void write8_observer(M68kCpu *c,u32 a,u8 v)
{ event(10,a); event(11,v); saved_write8(c,a,v); }
static void write16_observer(M68kCpu *c,u32 a,u16 v)
{ event(12,a); event(13,v); saved_write16(c,a,v); }
static void write32_observer(M68kCpu *c,u32 a,u32 v)
{ event(14,a); event(15,v); saved_write32(c,a,v); }
static int ack_observer(M68kCpu *c,int level) { event(16,(unsigned)level); return saved_ack(c,level); }
static void reset_observer(M68kCpu *c) { event(17,c->pc); }
static int tas_observer(M68kCpu *c) { event(18,c->pc); return 1; }
static int illegal_observer(M68kCpu *c,int op) { event(19,c->pc); event(20,(unsigned)op); return 0; }
static u16 fault_read(M68kCpu *c,u32 a)
{
    event(21,a);
    if(a==0x18420au){ m68k_raise_bus_error(c); return 0; }
    return saved_read16(c,a);
}

static unsigned value(unsigned pattern,unsigned index)
{
    static const unsigned boundary[]={0,1,0x7fffu,0x8000u,0xffffu,
        0x7fffffffu,0x80000000u,0xffffffffu};
    if(pattern<8)return boundary[pattern];
    unsigned v=0x9e3779b9u*(index+1u)+0x31415926u;
    v^=v<<13;v^=v>>17;v^=v<<5;return v;
}
static void apply_guard(unsigned guard)
{
    switch(guard){
    case 1:cpu.sr|=0x8000u;break;
    case 2:cpu.sr&=(u16)~0x700u;cpu.irq_level=5;break;
    case 3:cpu.nmi_pending=true;break;
    case 4:cpu.trace_pending=true;break;
    case 5:cpu.stopped=true;break;
    case 6:cpu.model=M68K_MODEL_68010;break;
    case 7:cpu.instr_hook_cb=observer;break;
    case 8:cpu.pc_changed_cb=pc_observer;break;
    case 9:cpu.fc_cb=fc_observer;break;
    case 10:cpu.wait_bus=wait_observer;break;
    case 11:saved_read8=cpu.read8_cb;cpu.read8_cb=read8_observer;break;
    case 12:saved_read16=cpu.read16_cb;cpu.read16_cb=read16_observer;break;
    case 13:saved_read32=cpu.read32_cb;cpu.read32_cb=read32_observer;break;
    case 14:saved_write8=cpu.write8_cb;cpu.write8_cb=write8_observer;break;
    case 15:saved_write16=cpu.write16_cb;cpu.write16_cb=write16_observer;break;
    case 16:saved_write32=cpu.write32_cb;cpu.write32_cb=write32_observer;break;
    case 17:saved_ack=cpu.int_ack;cpu.int_ack=ack_observer;break;
    case 18:cpu.reset_cb=reset_observer;break;
    case 19:cpu.tas_cb=tas_observer;break;
    case 20:cpu.illg_cb=illegal_observer;break;
    case 21:saved_read16=cpu.read16_cb;cpu.read16_cb=fault_read;break;
    case 22:cpu.operand_program_space=true;break;
    case 23:cpu.fault_bus_word_valid=true;break;
    }
}
static unsigned run(Case t,int enabled,Result *r)
{
    board_reset(rom,CN_DEFAULT_DIP);
    board_set_fast_polls(0);board_set_native_blocks(0);
    board_set_native_routines(enabled);board_set_slice_exec(enabled);
    for(unsigned i=0;i<8192;i++)board.ram[i]=(u16)value(t.pattern,i);
    for(unsigned i=0;i<4096;i++)board.pal[i]=(u16)value(t.pattern,i+11u);
    for(unsigned i=0;i<1024;i++){
        board.sprites[i]=(u16)value(t.pattern,i+13u);
        board.display[i]=(u16)value(t.pattern,i+17u);
    }
    for(unsigned p=0;p<4;p++){
        for(unsigned i=0;i<2048;i++)board.map[p][i]=(u16)value(t.pattern,i+p*31u);
        for(unsigned i=0;i<1024;i++)board.row[p][i]=(u16)value(t.pattern,i+p*37u);
    }
    for(unsigned i=0;i<8;i++){
        cpu.d_regs[i].l=value(t.pattern,i+23u);
        cpu.a_regs[i].l=0x184200u+i*0x80u;
    }
    cpu.a_regs[1].l=0x18749au;
    cpu.a_regs[2].l=0x1a4100u;
    cpu.a_regs[3].l=0x70000u;
    if(t.pc>=0x25d0c&&t.pc<0x25d78){
        cpu.a_regs[0].l=0x36feu;cpu.a_regs[2].l=0x18749au;
        cpu.a_regs[3].l=0x18749bu;
    }
    switch(t.layout){
    case 1:for(unsigned i=0;i<7;i++)cpu.a_regs[i].l=0x184200u+i*0x80u;break;
    case 2:for(unsigned i=0;i<7;i++)cpu.a_regs[i].l=0x70000u+i*0x80u;break;
    case 3:for(unsigned i=0;i<7;i++)cpu.a_regs[i].l=0x184200u;break;
    case 4:for(unsigned i=0;i<7;i++)cpu.a_regs[i].l=0x184201u+i*0x80u;break;
    case 5:for(unsigned i=0;i<7;i++)cpu.a_regs[i].l=0x1184200u+i*0x80u;break;
    case 6:for(unsigned i=0;i<7;i++)cpu.a_regs[i].l=0x1bc000u;break;
    case 7:{
        const unsigned edges[]={0x183ffe,0x184000,0x187ffe,0x187fff,
            0x188000,0xbfffe,0x1a47fe};
        for(unsigned i=0;i<7;i++)cpu.a_regs[i].l=edges[i];
        break;
    }
    case 8:for(unsigned i=0;i<7;i++)cpu.a_regs[i].l=0x190004u;break;
    }
    cpu.a_regs[7].l=0x187f00u;cpu.ssp=0x187f00u;cpu.usp=0x187e00u;
    /* Harmless original polling entry for any return executed in a longer
     * slice; original vectors and code remain intact. */
    cpu.write32_cb(&cpu,0x187f00u,0x1148u);
    cpu.write16_cb(&cpu,0x1bc000u,0x5aa5u);
    cpu.pc=t.pc|t.high_pc;cpu.ppc=0xabcdefu;cpu.ir=0xa55au;
    cpu.sr=(u16)(0x2700u|t.flags);
    cpu.fault_pc=0x13579bdu;cpu.fault_pc_valid=true;
    cpu.fault_address=0x2468aceu;cpu.fault_ir=0x7654u;cpu.fault_ssw=0x3210u;
    cpu.fault_bus_word=0x9876u;cpu.fault_bus_word_valid=false;
    cpu.exception_thrown=7;cpu.fault_program_access=true;cpu.fault_valid=true;
    cpu.in_address_error=true;cpu.in_bus_error=true;cpu.group0_fault=true;
    cpu.cycles_remaining=-(int)t.debt;cpu.target_cycles=0;
    if(t.layout==8){
        cpu.write16_cb(&cpu,0x190000u,0);
        cpu.write16_cb(&cpu,0x190002u,8);
    }
    board_begin_scanline(8);apply_guard(t.guard);
    events=0;event_hash=2166136261u;
    board_execute_cycles((int)t.budget);
    memset(r,0,sizeof(*r));r->cpu=cpu;
    memset(r->cpu.fault_trap,0,sizeof(r->cpu.fault_trap));
    r->board=board;board_get_devices(&r->devices);
    r->events=events;r->event_hash=event_hash;
    return board_native_routine_instructions;
}
static unsigned compare(Case t,int must_not_fuse)
{
    if(t.mutation)rom[t.mutation]^=(u8)t.mutation_mask;
    unsigned baseline_retired=run(t,0,&expected);
    unsigned native_retired=run(t,1,&actual);
    if(t.mutation)rom[t.mutation]^=(u8)t.mutation_mask;
    ++checks;
    if(baseline_retired)fail("disabled native routines retired instructions");
    if(memcmp(&expected,&actual,sizeof(expected))){
        fprintf(stderr,"FAIL native differential case=%u pc=%x budget=%u debt=%u flags=%x pattern=%u layout=%u guard=%u mutation=%x highpc=%x retired=%u\n",
            checks,t.pc,t.budget,t.debt,t.flags,t.pattern,t.layout,t.guard,
            t.mutation,t.high_pc,native_retired);
        fprintf(stderr,"PC=%x/%x PPC=%x/%x IR=%x/%x SR=%x/%x debt=%d/%d faultPC=%x/%x valid=%u/%u events=%u/%u\n",
            expected.cpu.pc,actual.cpu.pc,expected.cpu.ppc,actual.cpu.ppc,
            expected.cpu.ir,actual.cpu.ir,expected.cpu.sr,actual.cpu.sr,
            expected.cpu.cycles_remaining,actual.cpu.cycles_remaining,
            expected.cpu.fault_pc,actual.cpu.fault_pc,
            expected.cpu.fault_pc_valid,actual.cpu.fault_pc_valid,
            expected.events,actual.events);
        const unsigned char *a=(const unsigned char *)&expected,*b=(const unsigned char *)&actual;
        for(size_t i=0;i<sizeof(expected);i++)if(a[i]!=b[i]){
            fprintf(stderr,"first different byte=%zu expected=%02x actual=%02x; CPU size=%zu Board offset=%zu Devices offset=%zu\n",
                i,a[i],b[i],sizeof(M68kCpu),offsetof(Result,board),offsetof(Result,devices));break;
        }
        exit(1);
    }
    if(must_not_fuse&&native_retired)fail("guarded/mutated instruction unexpectedly accelerated");
    if(native_retired){++fused_cases;retired+=native_retired;}
    return native_retired;
}
static int compare_unsigned(const void *a,const void *b)
{
    unsigned x=*(const unsigned *)a,y=*(const unsigned *)b;
    return x<y?-1:x>y;
}
static void load_inputs(void)
{
    FILE *f=fopen("data/regions/maincpu.bin","rb");
    if(!f)fail("requires original data/regions/maincpu.bin");
    if(fread(rom,1,sizeof(rom),f)!=sizeof(rom)||fgetc(f)!=EOF)fail("original program size mismatch");
    fclose(f);
    const char *profiles[]={
        "evidence/r07/irq_fastpath/profile/play-v1_600_1200.tsv",
        "evidence/r07/irq_fastpath/profile/campaign_600_1200.tsv",
        "evidence/r07/irq_fastpath/profile/campaign_40000_42000.tsv"};
    char line[256];
    for(unsigned i=0;i<sizeof(profiles)/sizeof(*profiles);i++){
        f=fopen(profiles[i],"r");if(!f)fail("requires retained independent PC profile");
        while(fgets(line,sizeof(line),f)){
            unsigned pc,opcode;unsigned long long count;
            if(sscanf(line,"pc %x %x %llu",&pc,&opcode,&count)!=3)continue;
            if(!((pc>=0x3118u&&pc<0x3400u)||(pc>=0x25d0cu&&pc<0x25d78u)))continue;
            if((pc&1u)||pc+1>=sizeof(rom))fail("invalid profiled instruction address");
            if((((unsigned)rom[pc]<<8)|rom[pc+1])!=opcode)fail("profile does not match original opcode");
            if(seen[pc/2])continue;
            if(site_count==MAX_SITES)fail("too many profiled sites");
            seen[pc/2]=1;sites[site_count++]=pc;
        }
        fclose(f);
    }
    if(site_count!=183)fail("expected all 183 independently observed instruction sites");
    qsort(sites,site_count,sizeof(*sites),compare_unsigned);
}
static int excluded_opcode(unsigned opcode)
{
    return (opcode&0xffc0u)==0x4e80u || opcode==0x4e75u ||
        ((opcode&0xfb80u)==0x4880u&&(opcode&0x38u)!=0);
}
static Case normal(unsigned pc)
{
    Case t={0};t.pc=pc;t.budget=1;t.pattern=0;return t;
}
int main(void)
{
    load_inputs();
    static const unsigned budgets[]={0,1,7,8,11,12,19,20,39,40,99,100,751,752,753};
    for(unsigned site=0;site<site_count;site++){
        unsigned pc=sites[site],opcode=((unsigned)rom[pc]<<8)|rom[pc+1],hit=0;
        for(unsigned flags=0;flags<32;flags++)for(unsigned pattern=0;pattern<9;pattern++){
            Case t=normal(pc);t.flags=flags;t.pattern=pattern;
            hit|=compare(t,excluded_opcode(opcode));
        }
        for(unsigned b=0;b<sizeof(budgets)/sizeof(*budgets);b++)for(unsigned pattern=0;pattern<9;pattern++){
            Case t=normal(pc);t.budget=budgets[b];t.pattern=pattern;t.flags=(b+pattern)&31u;
            t.debt=(b&1u)?3u:0u;compare(t,t.budget<=t.debt);
        }
        for(unsigned layout=1;layout<=8;layout++){
            Case t=normal(pc);t.layout=layout;t.pattern=8;t.flags=31;
            hit|=compare(t,excluded_opcode(opcode));t.budget=100;compare(t,0);
        }
        for(unsigned guard=1;guard<=23;guard++){
            Case t=normal(pc);t.guard=guard;t.pattern=8;t.flags=31;
            compare(t,1);
        }
        Case t=normal(pc);t.high_pc=0xfe000000u;compare(t,1);
        if(!excluded_opcode(opcode)){
            t=normal(pc);t.mutation=pc+1;t.mutation_mask=1;compare(t,1);
        }
        if(!excluded_opcode(opcode)&&!hit){
            fprintf(stderr,"FAIL missing native coverage at PC 0x%x (opcode 0x%04x)\n",pc,opcode);
            return 1;
        }
        if(hit)++fused_sites;
    }
    /* Exact extension words of original instructions, never injected code. */
    static const unsigned extensions[]={0x311au,0x3120u,0x3124u,0x3148u,
        0x3152u,0x3158u,0x3162u,0x3168u,0x3228u,0x3252u,0x3278u,
        0x329au,0x32a0u,0x32a8u,0x331au,0x25d38u};
    for(unsigned i=0;i<sizeof(extensions)/sizeof(*extensions);i++){
        Case t=normal(0x3118);t.mutation=extensions[i];t.mutation_mask=1;
        compare(t,1);
    }
    /* A successful native prefix must publish exact state before a later
     * odd access or side-effecting MMIO read is left to the interpreter. */
    Case t=normal(0x3358);t.layout=4;t.pattern=8;t.flags=31;t.budget=100;
    unsigned prefix_odd=compare(t,0);
    t=normal(0x315a);t.layout=6;t.pattern=8;t.flags=31;t.budget=12;
    unsigned prefix_mmio=compare(t,0);
    fprintf(stderr,"native routines: %u complete-state differential cases; %u/%u sites accelerated; %u accelerated cases; %llu native instructions; guarded-prefix activity odd=%u MMIO=%u\n",
        checks,fused_sites,site_count,fused_cases,retired,prefix_odd,prefix_mmio);
    if(!retired||!prefix_odd||!prefix_mmio)
        fail("native execution must cover every eligible observed site and both guarded prefixes");
    return 0;
}
