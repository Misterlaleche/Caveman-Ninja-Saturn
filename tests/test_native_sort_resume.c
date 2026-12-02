/* Real sort resume PCs, independently executed by the frozen R14 core.
 * Includes the real board only to observe the new private activity counter. */
#include "../src/board.c"
#include <stdlib.h>
extern int oracle_m68k_execute(M68kCpu *,int);
extern void oracle_m68k_step(M68kCpu *);
static void resume_reset(unsigned char *,unsigned short);
#define m68k_step oracle_m68k_step
#define board_reset resume_reset
#define main existing_sort_tests
#include "test_native_sort.c"
#undef main
#undef m68k_step
#undef board_reset
#ifndef CN_NATIVE_SORT_TAIL_IMPL
#define native_sort_tail_instructions 0u
#endif

typedef struct {
    M68kCpu cpu;
    Board board;
    BoardDevices devices;
    BoardMapGenerations generations;
    unsigned observer_calls,event_hash;
} SortState;
typedef struct {
    unsigned variant,gate,signature_byte,next_line,next_budget,flags_override;
    u32 address,value;
} ResumeOptions;
static ResumeOptions options;
static unsigned char original_table[77*4];
static SortState resume_expected,resume_actual;
static unsigned resume_cases,resume_active[30];
static unsigned long long resume_retired;
static unsigned event_hash,in_oracle,nested_depth;
static const unsigned resume_pcs[]={
    0x25d24,0x25d26,0x25d28,0x25d2a,0x25d2c,0x25d2e,0x25d30,
    0x25d32,0x25d34,0x25d36,0x25d3a,0x25d3e,0x25d42,0x25d46,
    0x25d48,0x25d4c,0x25d50,0x25d54,0x25d56,0x25d5a,0x25d5e,
    0x25d60,0x25d64,0x25d66,0x25d6a,0x25d6c,0x25d6e,0x25d70,
    0x25d72,0x25d74
};
static void event(unsigned value)
{++observer_calls;event_hash=(event_hash^value)*16777619u;}
static void step_observer(M68kCpu *c,u32 pc){event(pc);event(c->sr);}
static void change_observer(M68kCpu *c,u32 pc){(void)c;event(pc);}
static void function_observer(M68kCpu *c,unsigned fc){(void)c;event(fc);}
static int bus_observer(M68kCpu *c,u32 a,M68kSize z,bool w)
{(void)c;event(a);event((unsigned)z|(w?256u:0u));return 1;}
static u8 read8_event(M68kCpu *c,u32 a){event(a);return read_byte(c,a);}
static u16 read16_event(M68kCpu *c,u32 a){event(a);return read_word(c,a);}
static u32 read32_event(M68kCpu *c,u32 a){event(a);return read_long(c,a);}
static void write8_event(M68kCpu *c,u32 a,u8 v){event(a);event(v);write_byte(c,a,v);}
static void write16_event(M68kCpu *c,u32 a,u16 v){event(a);event(v);write_short(c,a,v);}
static void write32_event(M68kCpu *c,u32 a,u32 v){event(a);event(v);write_long(c,a,v);}
static int ack_event(M68kCpu *c,int level){event((unsigned)level);return interrupt_ack(c,level);}
static void reset_event(M68kCpu *c){event(c->pc);}
static int tas_event(M68kCpu *c){event(c->pc);return 1;}
static int illegal_event(M68kCpu *c,int op){event(c->pc);event((unsigned)op);return 0;}
static void shorten_event(M68kCpu *c,u32 pc){event(pc);m68k_end_timeslice(c);}
static void nested_event(M68kCpu *c,u32 pc)
{
    event(pc);if(nested_depth)return;
    ++nested_depth;c->instr_hook_cb=0;
    if(in_oracle)oracle_m68k_execute(c,1);else board_execute_cycles(1);
    c->instr_hook_cb=nested_event;--nested_depth;
}
static u16 fault_read_event(M68kCpu *c,u32 a)
{event(a);if(a>=0x184000u && a<0x188000u){m68k_raise_bus_error(c);return 0;}return read_word(c,a);}
static void fault_write_event(M68kCpu *c,u32 a,u8 v)
{event(a);event(v);m68k_raise_bus_error(c);}
static void resume_guard(unsigned kind)
{
    apply_guard(kind);
    switch(kind){
    case 3:cpu.instr_hook_cb=step_observer;break;
    case 4:cpu.pc_changed_cb=change_observer;break;
    case 5:cpu.fc_cb=function_observer;break;
    case 6:cpu.wait_bus=bus_observer;break;
    case 7:cpu.read8_cb=read8_event;break;
    case 8:cpu.read16_cb=read16_event;break;
    case 9:cpu.read32_cb=read32_event;break;
    case 10:cpu.write8_cb=write8_event;break;
    case 11:cpu.write16_cb=write16_event;break;
    case 12:cpu.write32_cb=write32_event;break;
    case 17:cpu.int_ack=ack_event;break;
    case 18:cpu.reset_cb=reset_event;break;
    case 19:cpu.tas_cb=tas_event;break;
    case 20:cpu.illg_cb=illegal_event;break;
    case 21:cpu.operand_program_space=true;break;
    case 22:cpu.fault_bus_word_valid=true;break;
    case 23:cpu.instr_hook_cb=shorten_event;break;
    case 24:cpu.instr_hook_cb=nested_event;break;
    case 25:cpu.read16_cb=fault_read_event;break;
    case 26:cpu.write8_cb=fault_write_event;break;
    }
}
static void resume_reset(unsigned char *image,unsigned short dip)
{
    if(options.signature_byte)image[0x25d24u+options.signature_byte-1u]^=1u;
    /* A test-only safe caller avoids executing unrelated startup code after RTS. */
    image[0xb0000]=0x60;image[0xb0001]=0xfe;
    if(options.variant==5){
        rom32(0x36fe,options.address);rom32(0x3702,options.value);
        rom32(0x3706,options.address);
    }
    board_reset(image,dip);
}
static unsigned resume_run(SortCase t,int native,SortState *out)
{
    board_map_generations=(BoardMapGenerations){.epoch=123};
    memcpy(rom+0x36fe,original_table,sizeof(original_table));
    unsigned guard=t.guard;t.guard=0;setup(&t,native);
    cpu.write32_cb(&cpu,0x187ff0,0xb0000);
    if(options.variant==1){
        cpu.d_regs[0].l=options.value;cpu.d_regs[1].l=options.value^0x89abcdefu;
        cpu.d_regs[2].l=options.value;cpu.d_regs[3].l=options.value^0x40000000u;
    }
    if(options.variant==2){cpu.a_regs[2].l=options.address;cpu.a_regs[3].l=options.value;}
    if(options.variant==3){cpu.a_regs[4].l=options.address;cpu.a_regs[5].l=options.value;}
    if(options.variant==4){
        cpu.a_regs[0].l=options.address;cpu.d_regs[2].l=options.value;cpu.d_regs[3].l=options.value;
    }
    if(options.variant==6){
        cpu.fault_pc=0xdeadface;cpu.fault_pc_valid=true;cpu.fault_address=0xabcdef;
        cpu.fault_ir=0x1234;cpu.fault_ssw=0x5678;cpu.fault_bus_word=0x9abc;
        cpu.exception_thrown=7;cpu.in_address_error=true;cpu.in_bus_error=true;
        cpu.fault_program_access=true;cpu.fault_valid=true;cpu.group0_fault=true;
        cpu.memory_callback_state=2;
    }
    if(options.flags_override)cpu.sr=(u16)(0x2700u|((options.flags_override-1u)&31u));
    if(options.gate==1)board_set_native_blocks(0);
    if(options.gate==2)board_set_native_routines(0);
    if(options.gate==3)board_set_native_kernels(0);
    if(options.gate==4)board_set_native_functions(0);
    if(options.gate==5)board_set_native_bodies(0);
    if(options.gate==6)board_set_slice_exec(0);
    if(options.gate==7)board_set_rom_bus(0);
    if(options.next_line){
        cpu.sr&=(u16)~0x700u;raster_line=(u8)options.next_line;irq_control=0;
    }
    event_hash=2166136261u;observer_calls=0;nested_depth=0;in_oracle=!native;resume_guard(guard);
    unsigned before=native_sort_tail_instructions;
    if(native)board_execute_cycles((int)t.budget);
    else oracle_m68k_execute(&cpu,(int)t.budget);
    if(options.next_line){
        board_begin_scanline(options.next_line);
        if(native)board_execute_cycles((int)options.next_budget);
        else oracle_m68k_execute(&cpu,(int)options.next_budget);
    }
    memset(out,0,sizeof(*out));out->cpu=cpu;
    memset(out->cpu.fault_trap,0,sizeof(out->cpu.fault_trap));
    out->board=board;board_get_devices(&out->devices);
    out->generations=board_map_generations;out->observer_calls=observer_calls;out->event_hash=event_hash;
    return native_sort_tail_instructions-before;
}
static unsigned resume_compare(SortCase t,unsigned site)
{
    resume_run(t,0,&resume_expected);
    unsigned n=resume_run(t,1,&resume_actual);++resume_cases;
    if(memcmp(&resume_expected,&resume_actual,sizeof(resume_expected))){
        fprintf(stderr,"FAIL sort resume state entry=%x budget=%u debt=%d flags=%x mode=%u retired=%u PC=%x/%x SR=%x/%x remaining=%d/%d faultPC=%x/%x valid=%u/%u\n",
            t.entry,t.budget,t.debt,t.flags,t.mode,n,resume_expected.cpu.pc,resume_actual.cpu.pc,
            resume_expected.cpu.sr,resume_actual.cpu.sr,resume_expected.cpu.cycles_remaining,
            resume_actual.cpu.cycles_remaining,resume_expected.cpu.fault_pc,resume_actual.cpu.fault_pc,
            resume_expected.cpu.fault_pc_valid,resume_actual.cpu.fault_pc_valid);
        fprintf(stderr,"options variant%u gate%u sig%u line%u flags%u address%x value%x\n",
            options.variant,options.gate,options.signature_byte,options.next_line,
            options.flags_override,options.address,options.value);
        const u8 *a=(const u8*)&resume_expected,*b=(const u8*)&resume_actual;
        for(size_t i=0;i<sizeof(resume_expected);i++)if(a[i]!=b[i]){
            fprintf(stderr,"first byte difference %zu: %02x/%02x\n",i,a[i],b[i]);break;
        }
        exit(1);
    }
    if(n)++resume_active[site];
    resume_retired+=n;
    return n;
}
static void gates(void)
{
    for(unsigned gate=0;gate<=7;gate++)for(unsigned site=0;site<30;site++){
        options=(ResumeOptions){.gate=gate};
        SortCase t={.mode=EQUAL_KEYS,.count=76,.entry=resume_pcs[site],.budget=1};
        unsigned n=resume_compare(t,site);
        CHECK("runtime gate retains independent block ownership",n==(CN_NATIVE_BLOCKS && gate!=1?1u:0u));
        if(gate==1 && CN_NATIVE_ROUTINES)
            CHECK("blocks disabled retains generated routine activity",board_native_routine_instructions>0);
    }
    options=(ResumeOptions){0};
#if CN_NATIVE_BLOCKS
    for(unsigned pc=0x25d20;pc<=0x25d7a;pc++){
        unsigned want=0;for(unsigned i=0;i<30;i++)want|=pc==resume_pcs[i];
        CHECK("membership excludes odd and extension words",native_sort_tail_entry(pc)==(int)want);
        CHECK("membership excludes high aliases",!native_sort_tail_entry(pc|0x1000000u));
    }
#endif
}
static void budgets_and_paths(void)
{
    /* Every entry is reached by the frozen original instructions. All 30
     * appear on equal keys, including the optional preserve-order SWAP. */
    for(unsigned site=0;site<30;site++)for(unsigned budget=0;budget<=752;budget++){
        SortCase t={.mode=EQUAL_KEYS,.count=76,.entry=resume_pcs[site],
            .flags=(budget+site)&31u,.budget=budget};
        resume_compare(t,site);
    }
    for(unsigned mode=0;mode<5;mode++)for(unsigned budget=0;budget<=752;budget++){
        SortCase t={.mode=mode,.count=76,.entry=0x25d24,.flags=budget&31u,.budget=budget};
        resume_compare(t,0);
    }
    const int debts[]={-753,-752,-261,-227,-65,-61,-35,-25,-13,-1,0};
    const unsigned boundaries[]={0,1,4,5,8,9,12,13,18,19,24,25,48,49,56,57,60,61,64,65,752};
    for(unsigned site=0;site<30;site++)for(unsigned d=0;d<sizeof(debts)/sizeof(*debts);d++)
    for(unsigned b=0;b<sizeof(boundaries)/sizeof(*boundaries);b++){
        SortCase t={.mode=EQUAL_KEYS,.count=76,.entry=resume_pcs[site],.flags=31,
            .budget=boundaries[b],.debt=debts[d]};resume_compare(t,site);
    }
    const u32 lanes[]={0,1,0x7f,0x80,0xff,0x100,0xffff,0x7fffffff,0x80000000,0xffffffff,0xa55a8080};
    for(unsigned site=0;site<30;site++)for(unsigned v=0;v<sizeof(lanes)/sizeof(*lanes);v++)
    for(unsigned flags=0;flags<32;flags++){
        options=(ResumeOptions){.variant=1,.value=lanes[v],.flags_override=flags+1u};
        SortCase t={.mode=EQUAL_KEYS,.count=76,.entry=resume_pcs[site],.budget=1};
        resume_compare(t,site);
    }
    options=(ResumeOptions){0};
    const unsigned counts[]={0,1,2,76,77,128,255};
    for(unsigned c=0;c<sizeof(counts)/sizeof(*counts);c++)for(unsigned budget=0;budget<=260;budget++){
        SortCase t={.mode=EQUAL_KEYS,.count=counts[c],.entry=0x25d6c,.flags=31,.budget=budget};
        resume_compare(t,25);
    }
}
static void aliases_and_guards(void)
{
    const u32 addresses[]={0,1,0x36fe,0x183fff,0x184000,0x184001,0x184002,
        0x187499,0x18749a,0x18749b,0x187ffc,0x187ffe,0x187fff,0x188000,
        0x1a4000,0x1bc000,0x190000,0x0118499a,0xfffffffe,0xffffffff};
    const unsigned entries[]={0x25d28,0x25d2a,0x25d6c,0x25d70};
    const unsigned budgets[]={1,8,9,24,25,60,61,752};
    for(unsigned a=0;a<sizeof(addresses)/sizeof(*addresses);a++)for(int delta=-1;delta<=1;delta++)
    for(unsigned e=0;e<4;e++)for(unsigned b=0;b<sizeof(budgets)/sizeof(*budgets);b++){
        options=(ResumeOptions){.variant=2,.address=addresses[a],.value=addresses[a]+(u32)delta};
        SortCase t={.mode=EQUAL_KEYS,.count=76,.entry=entries[e],.flags=31,.budget=budgets[b]};
        resume_compare(t,0);
    }
    const unsigned key_entries[]={0x25d3e,0x25d42,0x25d50,0x25d56,0x25d5a,0x25d60};
    for(unsigned a=0;a<sizeof(addresses)/sizeof(*addresses);a++)for(unsigned e=0;e<6;e++)
    for(unsigned b=0;b<sizeof(budgets)/sizeof(*budgets);b++){
        options=(ResumeOptions){.variant=3,.address=addresses[a]-0x1au,.value=addresses[a]-0x3au};
        SortCase t={.mode=EQUAL_KEYS,.count=76,.entry=key_entries[e],.flags=31,.budget=budgets[b]};
        resume_compare(t,0);
    }
    const u32 tables[]={0,1,0x36fe,0x3702,CN_PROGRAM_BYTES-4,CN_PROGRAM_BYTES-2,
        CN_PROGRAM_BYTES,0x184000,0x011836fe,0xffffffff};
    const u32 indices[]={0,2,4,0x7fff,0x8000,0xffff,0xffff8000};
    for(unsigned a=0;a<sizeof(tables)/sizeof(*tables);a++)for(unsigned i=0;i<7;i++)
    for(unsigned e=0;e<2;e++)for(unsigned b=0;b<sizeof(budgets)/sizeof(*budgets);b++){
        options=(ResumeOptions){.variant=4,.address=tables[a],.value=indices[i]};
        SortCase t={.mode=EQUAL_KEYS,.count=76,.entry=e?0x25d3a:0x25d36,.flags=31,.budget=budgets[b]};
        resume_compare(t,0);
    }
    const u32 objects[]={0x184e16,0x185216,0x187480,0x187481,0x18749a-0x1fu,
        0x187fc4,0x187fc6,0x1bc000,0x01184e16};
    for(unsigned a=0;a<sizeof(objects)/sizeof(*objects);a++)for(unsigned mode=0;mode<5;mode++)
    for(unsigned budget=0;budget<=752;budget++){
        options=(ResumeOptions){.variant=5,.address=objects[a],.value=objects[(a+1)%9]};
        SortCase t={.mode=mode,.count=76,.entry=0x25d24,.flags=31,.budget=budget};
        resume_compare(t,0);
    }
    options=(ResumeOptions){0};
    for(unsigned guard=1;guard<=26;guard++)for(unsigned site=0;site<30;site++){
        SortCase t={.mode=EQUAL_KEYS,.count=76,.entry=resume_pcs[site],.flags=31,.budget=1,.guard=guard};
        unsigned n=resume_compare(t,site);
        if(guard!=24)CHECK("guard rejects before new-tail mutation",n==0);
    }
    for(unsigned i=0;i<sizeof(sort_code);i++){
        options=(ResumeOptions){.signature_byte=i+1u};
        SortCase t={.mode=EQUAL_KEYS,.count=76,.entry=0x25d24,.budget=1};
        CHECK("entire code signature is required",resume_compare(t,0)==0);
    }
    options=(ResumeOptions){.variant=6};
    for(unsigned site=0;site<30;site++)for(unsigned b=0;b<sizeof(budgets)/sizeof(*budgets);b++){
        SortCase t={.mode=EQUAL_KEYS,.count=76,.entry=resume_pcs[site],.flags=31,.budget=budgets[b]};
        resume_compare(t,site);
    }
    for(unsigned line=0;line<2;line++)for(unsigned site=0;site<30;site++)for(unsigned budget=0;budget<=260;budget++){
        options=(ResumeOptions){.next_line=line?248u:9u,.next_budget=61};
        SortCase t={.mode=EQUAL_KEYS,.count=76,.entry=resume_pcs[site],.flags=31,.budget=budget};
        resume_compare(t,site);
    }
    options=(ResumeOptions){0};
}
int main(int argc,char **argv)
{
    const char *path=argc>1 && strcmp(argv[1],"--gates")?argv[1]:"data/regions/maincpu.bin";
    FILE *f=fopen(path,"rb");
    if(!f || fread(rom,1,sizeof(rom),f)!=sizeof(rom) || fgetc(f)!=EOF)return 2;
    fclose(f);
    if(memcmp(rom+0x25d24,sort_code,sizeof(sort_code)))return 3;
    memcpy(original_table,rom+0x36fe,sizeof(original_table));
    gates();
    if(argc<2 || strcmp(argv[argc-1],"--gates")){budgets_and_paths();aliases_and_guards();}
    unsigned active=0;for(unsigned i=0;i<30;i++)active+=resume_active[i]!=0;
    printf("Sort resumes: %u frozen-core complete-state cases, %u/30 active entries, %llu retired instructions\n",
           resume_cases,active,resume_retired);
    if(failures || active!=(CN_NATIVE_BLOCKS?30u:0u)){
        fputs("FAIL required partial-sort activity absent or unwanted\n",stderr);return 1;
    }
    return 0;
}
