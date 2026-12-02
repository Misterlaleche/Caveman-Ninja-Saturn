/* Compile this translation unit with -finstrument-functions and link the
 * ordinary core plus the frozen R14 oracle. No production counter is added.
 * The shared fixture compares the full CPU, board, devices and event stream. */
#define main native_hot_data_fixture_main
#include "test_native_hot_data.c"
#undef main

static unsigned probe_enabled,heavy_entries,entry_failures,entry_checks;
void __cyg_profile_func_enter(void *,void *) __attribute__((no_instrument_function));
void __cyg_profile_func_exit(void *,void *) __attribute__((no_instrument_function));
void __cyg_profile_func_enter(void *function,void *caller)
{
    (void)caller;
    if(probe_enabled && function==(void *)native_hot_run)++heavy_entries;
}
void __cyg_profile_func_exit(void *function,void *caller)
{(void)function;(void)caller;}

static void excluded(Case t)
{
    heavy_entries=0;probe_enabled=1;
    compare(t,0);
    probe_enabled=0;++entry_checks;
    if(heavy_entries){
        if(entry_failures<8)fprintf(stderr,"FAIL excluded MOVE %04x entered heavy runner %u times\n",t.code[0],heavy_entries);
        ++entry_failures;
    }
}
int main(int argc,char **argv)
{
    char *fixture_args[]={argv[0],argc>1?argv[1]:"data/regions/maincpu.bin","--red"};
    if(native_hot_data_fixture_main(3,fixture_args))return 1;
    const unsigned sizes[]={1,2,4};
    for(unsigned size=0;size<3;size++)for(unsigned source_mode=0;source_mode<8;source_mode++)
    for(unsigned source_reg=0;source_reg<8;source_reg++)for(unsigned dest_mode=3;dest_mode<=4;dest_mode++)
    for(unsigned dest_reg=0;dest_reg<8;dest_reg++){
        unsigned ext=source_mode==6?0x7000u:source_mode==5?0u:VALUE;
        excluded(move(sizes[size],source_mode,source_reg,dest_mode,dest_reg,ext,0));
    }
    /* The early exclusion leaves odd, high, MMIO, overlapping auto-update,
     * callback and exception semantics to exactly the same interpreter. */
    const u32 edges[]={0,1,0x184000,0x187ffe,0x188000,0x1bc042,0xfe184100};
    for(unsigned i=0;i<sizeof(edges)/sizeof(*edges);i++)for(unsigned dest=3;dest<=4;dest++)
    for(unsigned size=0;size<3;size++){
        Case t=move(sizes[size],3,7,dest,7,0,0);t.a[7]=edges[i];excluded(t);
    }
    for(unsigned g=1;g<=26;g++){
        Case t=move(4,3,0,4,0,0,0);t.guard=g;excluded(t);
    }
    /* An admitted instruction proves the function-entry probe was not
     * optimized away and that this test cannot pass by disabling the runner. */
    heavy_entries=0;probe_enabled=1;
    compare(move(4,0,0,0,1,0,0),1);
    probe_enabled=0;
    if(heavy_entries!=1)fail("valid MOVE must enter the instrumented runner once");
    printf("Hot prefilter: %u excluded complete-state cases; %u heavy-entry failures; admitted probe entered once; %u total frozen cases\n",
        entry_checks,entry_failures,cases);
    return entry_failures!=0 || activity_failures!=0;
}
