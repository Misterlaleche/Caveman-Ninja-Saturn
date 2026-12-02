/* Instrument host function entry only; no guest observer is installed.
 * Every encoding follows an already committed NOP, so unsupported forms must
 * publish that prefix and retain the frozen interpreter's full suffix state. */
#define main native_hot_data_fixture_main
#include "test_native_hot_data.c"
#undef main

static unsigned probe_enabled,runner_depth,inside_classifications,outside_classifications;
static unsigned dispatch_checks,dispatch_failures,positive_controls;
void __cyg_profile_func_enter(void *,void *) __attribute__((no_instrument_function));
void __cyg_profile_func_exit(void *,void *) __attribute__((no_instrument_function));
void __cyg_profile_func_enter(void *function,void *caller)
{
    (void)caller;if(!probe_enabled)return;
    if(function==(void *)native_hot_run)++runner_depth;
    if(function==(void *)native_hot_kind){
        if(runner_depth)++inside_classifications;else ++outside_classifications;
    }
}
void __cyg_profile_func_exit(void *function,void *caller)
{
    (void)caller;
    if(probe_enabled && function==(void *)native_hot_run)--runner_depth;
}
static unsigned dispatch_case(Case t,int one_prefilter)
{
    runner_depth=0;inside_classifications=outside_classifications=0;
    probe_enabled=1;unsigned n=compare(t,-1);probe_enabled=0;
    ++dispatch_checks;
    if(runner_depth || !outside_classifications || n<1 || n>2)
        fail("dispatch probe or native-prefix positive control");
    if(one_prefilter && (outside_classifications!=1 || n!=2))
        fail("two-op native positive control must have one entry prefilter");
    if(one_prefilter)++positive_controls;
    if(inside_classifications){
        if(dispatch_failures<8)
            fprintf(stderr,"FAIL continuation op%04x calls numeric classifier %u times inside runner\n",
                t.code[1],inside_classifications);
        ++dispatch_failures;
    }
    return n;
}
int main(int argc,char **argv)
{
    const char *path=argc>1?argv[1]:"data/regions/maincpu.bin";
    FILE *f=fopen(path,"rb");
    if(!f || fread(test_rom,1,sizeof(test_rom),f)!=sizeof(test_rom) || fgetc(f)!=EOF)
        fail("original ROM unavailable");
    fclose(f);
    memcpy(original_tail,test_rom+CN_PROGRAM_BYTES-sizeof(original_tail),sizeof(original_tail));
    FILE *matrix=argc>2?fopen(argv[2],"wb"):NULL;
    if(argc>2 && !matrix)fail("cannot create opcode activity matrix");
    for(unsigned op=0;op<65536;op++){
        Case t=normal();append(&t,0x4e71);append(&t,op);
        append(&t,0x0018);append(&t,0x4100);append(&t,0x0018);append(&t,0x4200);
        t.budget=5;t.flags=op&31u;
        unsigned n=dispatch_case(t,0);
        if(matrix && fputc((int)n,matrix)==EOF)fail("opcode activity matrix write");
    }
    if(matrix && fclose(matrix))fail("opcode activity matrix close");
    const u16 controls[]={0x4e71,0x70a5,0x6002,0x303c,0x0800,0x0c40};
    for(unsigned i=0;i<sizeof(controls)/sizeof(*controls);i++){
        Case t=normal();append(&t,0x4e71);append(&t,controls[i]);
        append(&t,7);t.budget=5;dispatch_case(t,1);
    }
    printf("Hot direct dispatch: %u complete frozen-state prefix cases; %u positive controls; "
           "%u internal-classifier failures; activity matrix covers every opcode\n",
        dispatch_checks,positive_controls,dispatch_failures);
    return dispatch_failures!=0 || activity_failures!=0;
}
