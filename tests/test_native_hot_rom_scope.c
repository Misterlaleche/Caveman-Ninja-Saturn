/* The frozen core owns expected execution. This fixture requires a real
 * no-mutation fallback for odd host ROM buffers, with aligned native positive
 * controls; complete guest state must agree for both host placements. */
#define main native_hot_data_fixture_main
#include "test_native_hot_data.c"
#undef main

_Alignas(2) static u8 host_rom[CN_PROGRAM_BYTES+2];
static State seed_state,before_attempt,after_attempt;
static unsigned host_cases,decline_checks,decline_failures,host_activity_failures;
static unsigned aligned_positive_checks;

static void setup_host(const Case *t,unsigned offset)
{
    /* Reuse the fixture's initial state, without executing an instruction.
     * Both actual and oracle runs begin after this same zero-budget setup. */
    Case zero=*t;zero.budget=0;zero.debt=0;
    run(&zero,1,&seed_state);
    memcpy(host_rom+offset,test_rom,CN_PROGRAM_BYTES);
    program=host_rom+offset;
    cpu.cycles_remaining=-t->debt;cpu.target_cycles=0;
    events=0;event_hash=2166136261u;callback_depth=0;
    if(((uintptr_t)program&1u)!=offset)fail("host ROM fixture alignment");
}
static unsigned execute_host(const Case *t,unsigned offset,int native,State *out)
{
    setup_host(t,offset);in_oracle=!native;
    unsigned first=board_native_hot_control_instructions;
    if(native)board_execute_cycles(t->budget);else oracle_m68k_execute(&cpu,t->budget);
    capture(out);return board_native_hot_control_instructions-first;
}
static void compare_host(Case t,unsigned offset,int expect_native)
{
    execute_host(&t,offset,0,&expected);
    unsigned n=execute_host(&t,offset,1,&actual);++host_cases;
    if(memcmp(&expected,&actual,sizeof(expected))){
        fprintf(stderr,"host case %u offset%u op%04x pc%x budget%d guard%u retired%u\n",
            host_cases,offset,t.code[0],t.pc,t.budget,t.guard,n);
        fprintf(stderr,"PC%x/%x PPC%x/%x IR%x/%x SR%x/%x cycles%d/%d fault%x/%x valid%u/%u\n",
            expected.cpu.pc,actual.cpu.pc,expected.cpu.ppc,actual.cpu.ppc,
            expected.cpu.ir,actual.cpu.ir,expected.cpu.sr,actual.cpu.sr,
            expected.cpu.cycles_remaining,actual.cpu.cycles_remaining,
            expected.cpu.fault_pc,actual.cpu.fault_pc,
            expected.cpu.fault_pc_valid,actual.cpu.fault_pc_valid);
        fail("host ROM scope differs from frozen execution");
    }
    if((offset && n) || (!offset && expect_native>0 && !n)){
        if(host_activity_failures<8)
            fprintf(stderr,"FAIL host activity offset%u op%04x budget%d retired%u\n",
                offset,t.code[0],t.budget,n);
        ++host_activity_failures;
    }
    if(!offset && expect_native>0)++aligned_positive_checks;
}
static void direct_decline(Case t)
{
    setup_host(&t,1);cpu.cycles_remaining=t.budget>0?t.budget:1;
    native_slice_callbacks_trusted=1;
    unsigned first=board_native_hot_control_instructions;
    capture(&before_attempt);
    int handled=fuse_native_hot_control();
    capture(&after_attempt);native_slice_callbacks_trusted=0;
    ++decline_checks;
    if(handled || first!=board_native_hot_control_instructions ||
       memcmp(&before_attempt,&after_attempt,sizeof(before_attempt))){
        if(decline_failures<8)
            fprintf(stderr,"FAIL odd host must decline unchanged op%04x handled%d retired%u\n",
                t.code[0],handled,board_native_hot_control_instructions-first);
        ++decline_failures;
    }
}
static void one_instruction(Case t,int positive)
{
    t.budget=1;direct_decline(t);
    compare_host(t,0,positive);compare_host(t,1,0);
}
static void fetch_and_data_edges(void)
{
    Case t=normal();append(&t,0x4e71);one_instruction(t,1);
    t=normal();append(&t,0x70a5);one_instruction(t,1);
    t=normal();append(&t,0x6002);one_instruction(t,1);
    t=normal();append(&t,0x6000);append(&t,4);one_instruction(t,1);
    t=normal();append(&t,0x51c8);append(&t,4);t.d[0]=1;one_instruction(t,1);
    t=normal();append(&t,0x4e75);t.memory_address=t.a[7];t.memory_value=CODE+32;
    one_instruction(t,1);
    const u16 control[]={0x4eb9,0x41f9,0x4ef9};
    for(unsigned n=0;n<sizeof(control)/sizeof(*control);n++){
        t=normal();append(&t,control[n]);append(&t,CALLEE>>16);append(&t,CALLEE);
        one_instruction(t,1);
    }
    const unsigned sizes[]={1,2,4};
    const u32 addresses[]={0,1,2,CN_PROGRAM_BYTES-4,CN_PROGRAM_BYTES-3,
        CN_PROGRAM_BYTES-2,CN_PROGRAM_BYTES-1,CN_PROGRAM_BYTES,
        0x184000,0x184001,0x187ffc,0x187ffe,0x187fff,0x188000,
        0x1bc042,0xfe184100};
    for(unsigned z=0;z<3;z++)for(unsigned a=0;a<sizeof(addresses)/sizeof(*addresses);a++){
        t=move(sizes[z],7,1,0,1,addresses[a],0);one_instruction(t,-1);
        t=move(sizes[z],2,0,0,1,0,0);t.a[0]=addresses[a];one_instruction(t,-1);
        t=move(sizes[z],7,4,7,1,0x89abcdef,addresses[a]);one_instruction(t,-1);
        t=cmp(sizes[z],7,1,0x89abcdef,addresses[a]);one_instruction(t,-1);
        if(z==0){t=bit(0,7,1,7,addresses[a]);one_instruction(t,-1);}
    }
    const unsigned edge_ops[]={0x6000,0x51c8,0x4eb9,0x41f9,0x303c,0x203c,
        0x33f9,0x23fc,0x207c,0x0839,0x0cb9};
    for(unsigned n=0;n<sizeof(edge_ops)/sizeof(*edge_ops);n++)for(unsigned tail=2;tail<=10;tail+=2){
        t=normal();append(&t,edge_ops[n]);append(&t,0x0018);append(&t,0x4100);
        append(&t,0x0018);append(&t,0x4200);t.pc=CN_PROGRAM_BYTES-tail;
        one_instruction(t,-1);
    }
}
static void prefixes_guards_and_mutations(void)
{
    static const u16 code[][16]={
        {0x203c,0x1234,0x5678,0x23c0,0x0018,0x4100,0x3039,0x0000,0x1000,0x4e71},
        {0x4e71,0x33fc,0x1234,0x001b,0xc042,0x4e71},
        {0x4e71,0x23fc,0x1234,0x5678,0x0018,0x7ffe,0x4e71},
        {0x4e71,0x4ef9,0x0018,0x4000},
        {0x4e71,0x2039,0x000b,0xfffe,0x4e71},
        {0x4e71,0x6001,0x4e71},
        {0x4e71,0x20d8,0x4e71}
    };
    const unsigned lengths[]={10,6,7,4,5,3,3};
    for(unsigned p=0;p<sizeof(code)/sizeof(*code);p++)for(int budget=0;budget<=96;budget++){
        Case t=normal();for(unsigned i=0;i<lengths[p];i++)append(&t,code[p][i]);
        t.budget=budget;t.debt=budget%13==0?7:0;
        compare_host(t,0,0);compare_host(t,1,0);
    }
    for(unsigned g=1;g<=26;g++)for(unsigned offset=0;offset<2;offset++){
        Case t=move(4,7,1,0,0,0x1000,0);t.guard=g;t.budget=1;
        compare_host(t,offset,0);
    }
    /* Successive setup replaces the backing buffer and actual instruction
     * bytes. No decoded opcode or alignment promise may survive a return. */
    for(unsigned mutation=0;mutation<64;mutation++){
        Case t=normal();append(&t,0x7000u|(mutation^0xa5u));t.budget=1;
        compare_host(t,mutation&1u,!(mutation&1u));
    }
}
int main(int argc,char **argv)
{
    const char *path=argc>1?argv[1]:"data/regions/maincpu.bin";
    FILE *f=fopen(path,"rb");
    if(!f || fread(test_rom,1,sizeof(test_rom),f)!=sizeof(test_rom) || fgetc(f)!=EOF)
        fail("original ROM unavailable");
    fclose(f);
    memcpy(original_tail,test_rom+CN_PROGRAM_BYTES-sizeof(original_tail),sizeof(original_tail));
    fetch_and_data_edges();prefixes_guards_and_mutations();
    printf("Hot ROM scope: %u complete frozen-state cases; %u odd no-mutation checks; "
           "%u aligned positive controls; %u decline failures; %u activity failures\n",
        host_cases,decline_checks,aligned_positive_checks,decline_failures,host_activity_failures);
    return decline_failures!=0 || host_activity_failures!=0;
}
