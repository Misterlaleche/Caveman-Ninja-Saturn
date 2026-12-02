/* Complete-state oracle, exact old-selector counters and real outer-call
 * activity. No instruction or memory observer is installed for profiling. */
#include "../src/board.c"
#include <stdlib.h>
#include "fixtures/sprite_chain_original_selector.inc"
extern int oracle_m68k_execute(M68kCpu *,int);
static void chain_execute(int);
#define board_execute_cycles chain_execute
#define main existing_native_routine_tests
#include "test_native_routines.c"
#undef main
#undef board_execute_cycles

static const unsigned chain_entries[]={
#include "fixtures/sprite_chain_entries.inc"
};
typedef struct {
    unsigned gate,sp,alias,target,target_set,next_irq,extra_guard,zero_sp;
} ChainOptions;
typedef struct {
    Result state;
    BoardMapGenerations maps;
    BoardPaletteGenerations palette;
} ChainState;
typedef struct {
    unsigned routines,driver,kernels[CN_KERNEL_COUNT],functions[CN_FUNCTION_COUNT];
    unsigned function_entries[CN_FUNCTION_COUNT],blocks[CN_NATIVE_BLOCK_COUNT];
    unsigned objects,object_entries,object_dispatches,maps,map_entries,map_dispatches;
    unsigned velocity,velocity_entries,velocity_dispatches,chains,links,hot,sort,palette;
} ChainCounters;
static ChainState chain_oracle,chain_old,chain_new;
static ChainCounters counters_old,counters_new;
static ChainOptions chain_options;
static Case chain_case;
static unsigned route,setup_needed,nested,outer_calls,activity_failures,chain_cases;
static unsigned long long calls_old_total,calls_new_total,calls_removed;
static M68kSliceCallback actual_before_step;

extern int __real_m68k_execute_sliced_mapped_bus(M68kCpu *,int,M68kSliceCallback,
    const u8 *,u32,const M68kPlainRam *,unsigned *);
static int count_before_step(M68kCpu *c)
{++outer_calls;return actual_before_step(c);}
int __wrap_m68k_execute_sliced_mapped_bus(M68kCpu *c,int cycles,M68kSliceCallback before,
    const u8 *image,u32 bytes,const M68kPlainRam *ram,unsigned *words)
{
    M68kSliceCallback saved=actual_before_step;
    actual_before_step=before;
    int result=__real_m68k_execute_sliced_mapped_bus(c,cycles,count_before_step,image,bytes,ram,words);
    actual_before_step=saved;
    return result;
}
static void raw_long(unsigned address,unsigned value)
{
    if((address&1u) || address-0x184000u>0x3ffcu)return;
    board.ram[(address-0x184000u)/2u]=(u16)(value>>16);
    board.ram[(address-0x184000u)/2u+1u]=(u16)value;
}
static unsigned expected_return(unsigned pc)
{
    switch(pc){case 0x313c:return 0x317a;case 0x3268:return 0x3184;
        case 0x32ee:return 0x318a;case 0x3380:return 0x317e;default:return 0;}
}
static void end_observer(M68kCpu *c,u32 pc)
{event(24,pc);m68k_end_timeslice(c);}
static void nested_observer(M68kCpu *c,u32 pc)
{
    event(25,pc);if(nested)return;
    ++nested;c->instr_hook_cb=0;
    chain_execute(1);
    c->instr_hook_cb=nested_observer;--nested;
}
static void chain_execute(int budget)
{
    if(setup_needed){
        setup_needed=0;
        /* Existing complete-state fixture supplies all ordinary operands.
         * Add real saved-frame layouts and independent runtime switches. */
        board_set_native_blocks(chain_options.gate!=1);
        if(chain_options.gate==2)board_set_native_routines(0);
        if(chain_options.gate==3)board_set_native_kernels(0);
        if(chain_options.gate==4)board_set_native_functions(0);
        if(chain_options.gate==5)board_set_native_bodies(0);
        if(chain_options.gate==6)board_set_slice_exec(0);
        if(chain_options.gate==7)board_set_rom_bus(0);
        if(chain_options.sp || chain_options.zero_sp)cpu.a_regs[7].l=cpu.ssp=chain_options.sp;
        unsigned sp=cpu.a_regs[7].l;
        if(chain_options.alias)cpu.a_regs[0].l=sp-chain_options.alias;
        unsigned ret=expected_return(chain_case.pc);
        if(ret){
            raw_long(sp,chain_options.target_set?chain_options.target:ret);
            raw_long(sp+4u,0x12340002u);raw_long(sp+8u,0x18749au);raw_long(sp+12u,0x1148u);
        }else if(chain_case.pc==0x318c){
            raw_long(sp,0x12340002u);raw_long(sp+4u,0x18749au);raw_long(sp+8u,0x1148u);
        }
        if(chain_options.extra_guard==1)cpu.instr_hook_cb=end_observer;
        if(chain_options.extra_guard==2)cpu.instr_hook_cb=nested_observer;
    }
    if(route==0)oracle_m68k_execute(&cpu,budget);
    else if(route==1)frozen_board_execute_cycles(budget);
    else board_execute_cycles(budget);
}
static void capture_counters(ChainCounters *r)
{
    memset(r,0,sizeof(*r));
    r->routines=board_native_routine_instructions;r->driver=board_native_sprite_driver_instructions;
    memcpy(r->kernels,board_native_kernel_instructions,sizeof(r->kernels));
    memcpy(r->functions,board_native_function_instructions,sizeof(r->functions));
    memcpy(r->function_entries,board_native_function_entries,sizeof(r->function_entries));
    memcpy(r->blocks,board_native_iterations,sizeof(r->blocks));
    r->objects=board_native_objects_instructions;r->object_entries=board_native_objects_entries;
    r->object_dispatches=board_native_objects_dispatches;
    r->maps=board_native_maps_instructions;r->map_entries=board_native_maps_entries;
    r->map_dispatches=board_native_maps_dispatches;r->velocity=board_native_velocity_instructions;
    r->velocity_entries=board_native_velocity_entries;r->velocity_dispatches=board_native_velocity_dispatches;
    r->chains=board_native_body_chains;r->links=board_native_body_links;
#if CN_NATIVE_ROUTINES && CN_SLICE_EXEC
    r->hot=board_native_hot_control_instructions;
#endif
#if CN_NATIVE_BLOCKS
    r->sort=native_sort_tail_instructions;r->palette=native_palette_copy_iterations;
#endif
}
static unsigned chain_run(Case t,unsigned which,ChainState *out,ChainCounters *counts)
{
    route=which;chain_case=t;setup_needed=1;nested=0;outer_calls=0;
    board_map_generations=(BoardMapGenerations){.epoch=17};
    board_palette_generations=(BoardPaletteGenerations){.epoch=23};
    if(t.mutation)rom[t.mutation]^=(u8)t.mutation_mask;
    memset(out,0,sizeof(*out));run(t,1,&out->state);
    if(chain_options.next_irq){
        cpu.sr&=(u16)~0x700u;board_begin_scanline(248);
        chain_execute(44);
        memset(&out->state,0,sizeof(out->state));out->state.cpu=cpu;
        memset(out->state.cpu.fault_trap,0,sizeof(out->state.cpu.fault_trap));
        out->state.board=board;board_get_devices(&out->state.devices);
        out->state.events=events;out->state.event_hash=event_hash;
    }
    out->maps=board_map_generations;out->palette=board_palette_generations;
    if(t.mutation)rom[t.mutation]^=(u8)t.mutation_mask;
    if(counts)capture_counters(counts);
    return outer_calls;
}
static void mismatch(const char *which,Case t,const ChainState *a,const ChainState *b)
{
    fprintf(stderr,"FAIL %s pc=%x budget=%u debt=%u flags=%x pattern=%u layout=%u guard=%u mutation=%x high=%x gate=%u sp=%x alias=%x target=%x override=%u irq=%u extra=%u\n",
        which,t.pc,t.budget,t.debt,t.flags,t.pattern,t.layout,t.guard,t.mutation,t.high_pc,
        chain_options.gate,chain_options.sp,chain_options.alias,chain_options.target,
        chain_options.target_set,chain_options.next_irq,chain_options.extra_guard);
    fprintf(stderr,"PC=%x/%x PPC=%x/%x IR=%x/%x SR=%x/%x remaining=%d/%d fault=%x/%x valid=%u/%u\n",
        a->state.cpu.pc,b->state.cpu.pc,a->state.cpu.ppc,b->state.cpu.ppc,a->state.cpu.ir,b->state.cpu.ir,
        a->state.cpu.sr,b->state.cpu.sr,a->state.cpu.cycles_remaining,b->state.cpu.cycles_remaining,
        a->state.cpu.fault_pc,b->state.cpu.fault_pc,a->state.cpu.fault_pc_valid,b->state.cpu.fault_pc_valid);
    const u8 *x=(const u8 *)a,*y=(const u8 *)b;
    for(size_t i=0;i<sizeof(*a);i++)if(x[i]!=y[i]){fprintf(stderr,"first differing byte=%zu %02x/%02x\n",i,x[i],y[i]);break;}
    exit(1);
}
static void chain_compare(Case t,int require_reduction)
{
    chain_run(t,0,&chain_oracle,0);
    unsigned old=chain_run(t,1,&chain_old,&counters_old);
    unsigned now=chain_run(t,2,&chain_new,&counters_new);++chain_cases;
    if(memcmp(&chain_oracle,&chain_old,sizeof(chain_old)))mismatch("frozen old selector vs independent core",t,&chain_oracle,&chain_old);
    if(memcmp(&chain_oracle,&chain_new,sizeof(chain_new)))mismatch("candidate vs independent core",t,&chain_oracle,&chain_new);
    if(memcmp(&counters_old,&counters_new,sizeof(counters_old)))fail("original family counters or priority changed");
    calls_old_total+=old;calls_new_total+=now;if(now<old)calls_removed+=old-now;
    if(require_reduction && !(old>1u && now<old)){
        ++activity_failures;
        if(activity_failures<=8)fprintf(stderr,"ACTIVITY missing pc=%x budget=%u old_calls=%u candidate_calls=%u (complete states and counters match)\n",t.pc,t.budget,old,now);
    }
}
static void completeness(void)
{
    if(sizeof(chain_entries)/sizeof(*chain_entries)!=141u)fail("entry fixture extent");
#if CN_NATIVE_ROUTINES
    for(unsigned pc=0x3118;pc<0x3400;pc++){
        unsigned expected_entry=0;
        for(unsigned i=0;i<141;i++)expected_entry|=chain_entries[i]==pc;
        if(!!native_dispatch_entry(pc)!=(int)expected_entry)fail("source-derived full-PC entry completeness");
        if(native_dispatch_entry(pc|0x1000000u))fail("high alias entered dispatch");
        if(!expected_entry)continue;
        if(pc-0x1148u<0x26u || pc-0x3354au<0x124u || pc==0x11e44u ||
           pc==0x1145au || pc-0x225bau<0xf8u)fail("sprite entry overlaps higher-priority kernel/title");
    }
#endif
}
int main(int argc,char **argv)
{
    const char *path=argc>1?argv[1]:"data/regions/maincpu.bin";
    FILE *f=fopen(path,"rb");if(!f||fread(rom,1,sizeof(rom),f)!=sizeof(rom)||fgetc(f)!=EOF)fail("original ROM unavailable");fclose(f);
    completeness();
    for(unsigned i=0;i<141;i++)for(unsigned budget=0;budget<=752;budget++){
        Case t={.pc=chain_entries[i],.budget=budget,.debt=budget%17u==0?7u:0u,
                .flags=(budget+i*7u)&31u,.pattern=0};
        chain_compare(t,0);
    }
    static const unsigned boundary_budgets[]={1,4,16,17,24,25,28,29,63,96,97,272,273,511,751,752};
    for(unsigned i=0;i<141;i++){
        Case t={.pc=chain_entries[i],.budget=752,.flags=31};
        for(unsigned layout=1;layout<=8;layout++){t.layout=layout;chain_compare(t,0);}t.layout=0;
        for(unsigned guard=1;guard<=23;guard++){t.guard=guard;chain_compare(t,0);}t.guard=0;
        for(unsigned pattern=1;pattern<=8;pattern++){t.pattern=pattern;chain_compare(t,0);}t.pattern=0;
        for(unsigned gate=1;gate<=7;gate++){chain_options.gate=gate;chain_compare(t,0);}chain_options.gate=0;
        for(unsigned extra=1;extra<=2;extra++){chain_options.extra_guard=extra;chain_compare(t,0);}chain_options.extra_guard=0;
        t.high_pc=0x1000000u;chain_compare(t,0);t.high_pc=0;
        chain_options.next_irq=1;
        for(unsigned b=0;b<sizeof(boundary_budgets)/sizeof(*boundary_budgets);b++){
            t.budget=boundary_budgets[b];chain_compare(t,0);
        }
        chain_options.next_irq=0;
    }
    static const unsigned stack_sites[]={0x3172,0x3176,0x317a,0x3180,0x3186,0x318c,0x313c,0x3268,0x32ee,0x3380};
    static const unsigned stack_addresses[]={0x183ff8,0x183ffe,0x184000,0x184001,0x184002,0x184004,0x184008,
        0x187490,0x18749a,0x187f00,0x187ff0,0x187ff4,0x187ff8,0x187ffc,0x187ffe,0x188000,0x1a4000,0x1187f00};
    for(unsigned i=0;i<10;i++){
        Case t={.pc=stack_sites[i],.budget=752,.flags=31};
        chain_options.zero_sp=1;chain_compare(t,0);chain_options.zero_sp=0;
        for(unsigned s=0;s<sizeof(stack_addresses)/sizeof(*stack_addresses);s++){
            chain_options.sp=stack_addresses[s];chain_compare(t,0);
        }
        chain_options.sp=0x187f00;
        for(unsigned a=0;a<5;a++)for(unsigned b=0;b<sizeof(boundary_budgets)/sizeof(*boundary_budgets);b++){
            chain_options.alias=0x2cu+a*4u;t.budget=boundary_budgets[b];chain_compare(t,0);
        }
        chain_options.alias=0;chain_options.sp=0;t.budget=752;
        if(expected_return(t.pc)){
            static const unsigned targets[]={0,0x3172,0x317b,0x184000,0x188000,0x100317a,0xdeadbeef};
            chain_options.target_set=1;
            for(unsigned j=0;j<sizeof(targets)/sizeof(*targets);j++){chain_options.target=targets[j];chain_compare(t,0);}
            chain_options.target_set=0;chain_options.target=0;
        }
    }
    /* Mutations test both a first refusal and a completed prefix whose next
     * helper declines. They do not patch the successful production path. */
    static const unsigned mutation_sites[]={0x3118,0x311c,0x313c,0x315a,0x3172,0x3176,0x318c,0x3268,0x3294,0x32f0,0x3350,0x3380};
    for(unsigned m=0;m<sizeof(mutation_sites)/sizeof(*mutation_sites);m++)for(unsigned byte=0;byte<2;byte++){
        for(unsigned i=0;i<141;i+=7){
            Case t={.pc=chain_entries[i],.budget=752,.flags=31,.mutation=mutation_sites[m]+byte,.mutation_mask=1};
            chain_compare(t,0);
        }
    }
    for(unsigned budget=128;budget<=752;budget+=32){
        Case t={.pc=0x3172,.budget=budget,.flags=31};
        chain_compare(t,CN_NATIVE_ROUTINES && CN_SLICE_EXEC);
    }
    printf("Sprite chain: %u complete-state triple comparisons; old outer calls=%llu candidate=%llu removed=%llu activity_failures=%u; all original family counters identical\n",
        chain_cases,calls_old_total,calls_new_total,calls_removed,activity_failures);
    if(activity_failures)fail("complete states/counters match, but bounded chaining activity is absent");
    return 0;
}
