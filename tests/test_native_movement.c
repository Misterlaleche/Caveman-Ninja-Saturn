/* Complete movement functions, checked against the independent MC68000 core.
 * Synthetic state seeds preserve unrelated bytes; captures are actual play.
 */
#include "native_function_fixture.h"
static NfState input;
static const unsigned movement_entries[]={0x10e06,0x10e94,0x10f34,0x11322,0x11348,0x11368,0x1140c};
/* Independently enumerated from the original-ROM CFG, including cold paths. */
static const unsigned movement_sites[]={
    0x10e06,0x10e08,0x10e0c,0x10e0e,0x10e12,0x10e16,0x10e18,0x10e1e,0x10e22,0x10e26,0x10e28,0x10e2e,
    0x10e32,0x10e36,0x10e38,0x10e40,0x10e46,0x10e48,0x10e4e,0x10e54,0x10e58,0x10e5a,0x10e5e,0x10e60,
    0x10e68,0x10e6a,0x10e6e,0x10e72,0x10e76,0x10e7a,0x10e7e,0x10e82,0x10e8a,0x10e92,0x10e94,0x10e98,
    0x10e9c,0x10ea0,0x10ea4,0x10eaa,0x10eae,0x10eb0,0x10eb4,0x10eb6,0x10ebc,0x10ec0,0x10ec2,0x10ec4,
    0x10ec6,0x10eca,0x10ecc,0x10ed0,0x10ed2,0x10ed6,0x10ed8,0x10ede,0x10ee0,0x10ee2,0x10ee8,0x10eec,
    0x10eee,0x10ef0,0x10ef2,0x10ef8,0x10efc,0x10efe,0x10f02,0x10f04,0x10f06,0x10f08,0x10f0a,0x10f0c,
    0x10f10,0x10f12,0x10f1a,0x10f22,0x10f24,0x10f26,0x10f2a,0x10f32,0x10f34,0x10f38,0x10f3a,0x10f3e,
    0x10f42,0x10f48,0x10f4c,0x10f50,0x10f58,0x10f5c,0x10f60,0x10f66,0x10f6a,0x10f6c,0x10f72,0x10f76,
    0x10f78,0x10f7e,0x10f84,0x10f88,0x10f8a,0x10f90,0x10f94,0x10f96,0x10f9c,0x10fa2,0x10fa8,0x10fac,
    0x10fae,0x10fb4,0x10fba,0x10fc0,0x10fc6,0x10fcc,0x10fd4,0x10fd8,0x10fdc,0x10fe2,0x10fe6,0x10fe8,
    0x10fee,0x10ff4,0x10ffa,0x10ffe,0x11002,0x11008,0x1100c,0x1100e,0x11014,0x11016,0x1101c,0x1101e,
    0x11026,0x11028,0x1102e,0x11030,0x11036,0x11038,0x1103c,0x1103e,0x11044,0x1104c,0x1104e,0x11054,
    0x11058,0x1105c,0x11064,0x11066,0x1106a,0x1106e,0x11072,0x11074,0x1107a,0x1107e,0x11080,0x11084,
    0x1108a,0x1108e,0x11092,0x11098,0x1109a,0x110a0,0x110a4,0x110a6,0x110a8,0x110ac,0x110ae,0x110b2,
    0x110b6,0x110b8,0x110be,0x110c2,0x110c4,0x110c6,0x110cc,0x110ce,0x110d6,0x110d8,0x110dc,0x110e0,
    0x110e6,0x110ea,0x110f0,0x110f2,0x110fa,0x110fe,0x11104,0x1110c,0x1110e,0x11114,0x11118,0x1111c,
    0x11120,0x11124,0x11128,0x11130,0x11132,0x11138,0x1113c,0x11140,0x11144,0x1114c,0x1114e,0x11154,
    0x1115a,0x1115e,0x11164,0x11166,0x1116a,0x11172,0x11176,0x1117a,0x1117e,0x11186,0x11188,0x11190,
    0x11192,0x11198,0x1119c,0x111a0,0x111a2,0x111a4,0x111aa,0x111ae,0x111b0,0x111b6,0x111ba,0x111bc,
    0x111be,0x111c4,0x111c6,0x111cc,0x111d2,0x111d8,0x111da,0x111dc,0x111e0,0x111e8,0x111ec,0x111f4,
    0x111f8,0x111fe,0x11200,0x11208,0x1120a,0x11212,0x11216,0x1121c,0x11222,0x11228,0x11230,0x11232,
    0x11236,0x1123a,0x11240,0x11248,0x1124c,0x11252,0x11254,0x1125c,0x1125e,0x11266,0x1126a,0x11270,
    0x11278,0x1127a,0x1127e,0x11282,0x11288,0x1128c,0x11290,0x11296,0x1129a,0x112a0,0x112a4,0x112a8,
    0x112aa,0x112b0,0x112b6,0x112ba,0x112c0,0x112c4,0x112c8,0x112ca,0x112d0,0x112d6,0x112dc,0x112e0,
    0x112e4,0x112e6,0x112ec,0x112f2,0x112f6,0x112fc,0x11300,0x11302,0x11306,0x11308,0x11310,0x11312,
    0x1131a,0x1131c,0x11320,0x11322,0x11324,0x1132a,0x1132e,0x11330,0x11332,0x11334,0x11338,0x1133a,
    0x1133c,0x11340,0x11342,0x11344,0x11346,0x11348,0x1134a,0x11350,0x11354,0x11356,0x11358,0x1135a,
    0x1135e,0x11360,0x11362,0x11364,0x11366,0x11368,0x1136a,0x11370,0x11374,0x11376,0x1137c,0x1137e,
    0x11382,0x11384,0x11386,0x1138a,0x1138e,0x11390,0x11396,0x1139a,0x1139c,0x113a4,0x113a6,0x113ae,
    0x113b0,0x113b4,0x113b6,0x113be,0x113c0,0x113c4,0x113c6,0x113ca,0x1140c,0x1140e,0x11414,0x11418,
    0x1141a,0x11420,0x11422,0x11428,0x1142a,0x11430,0x11432,0x11438,0x1143a,0x11440,0x11446,0x11448,
    0x1144e,0x11450,0x11456,0x1145a,0x1145c,0x1145e,0x11462,0x11464,0x11466,0x1146a,0x1146c,0x11470,
    0x11474,0x11476,0x1147a,0x1147c,0x1147e,0x11482,
};
static const int movement_budgets[]={1,3,4,5,7,8,9,15,16,17,31,32,33,63,64,65,95,96,97,133,134,135,189,190,191,255,511,751,752,753,1504};

static void movement_default(unsigned pc,unsigned seed)
{
    nf_default(pc,seed);
    cpu.a_regs[0].l=0x185000;
    cpu.a_regs[1].l=0x11a5c;
    cpu.a_regs[2].l=0xbcebe;
    cpu.d_regs[0].l=0;cpu.d_regs[1].l=0;
    cpu.d_regs[2].l=0x0080;cpu.d_regs[3].l=0x0100;
    cpu.d_regs[4].l=0x0080;cpu.d_regs[5].l=0x0100;
    cpu.d_regs[6].l=0x87;cpu.d_regs[7].l=0;
    write_byte(&cpu,0x185000,0xc0);
    write_long(&cpu,0x18500a,0x01000000);
    write_long(&cpu,0x18500e,0x00010000);
    write_long(&cpu,0x185012,0x00800000);
    write_long(&cpu,0x185016,0);
    write_byte(&cpu,0x185020,0x87);
    write_short(&cpu,0x185022,0);
    write_byte(&cpu,0x185028,0);
    write_short(&cpu,0x18502a,8);write_short(&cpu,0x18502c,16);
    for(unsigned a=0x1874f6;a<=0x187516;a+=2)write_short(&cpu,a,0);
    write_short(&cpu,0x187504,0x100);write_short(&cpu,0x187506,0x80);
    write_short(&cpu,0x187510,8);write_short(&cpu,0x187512,8);
    protection_ram[0][0]=0;protection_ram[1][0]=0;
    protection_bank=seed&1u;latch_valid=0;
}
static void compare_budgets(unsigned minimum)
{
    nf_save(&input);
    for(unsigned j=0;j<sizeof(movement_budgets)/sizeof(*movement_budgets);j++)
        nf_compare(&input,movement_budgets[j],0,j&1,CN_FUNCTION_MOVEMENT,
                   movement_budgets[j]>=752?(int)minimum:-1);
}
static void test_entries(void)
{
    for(unsigned i=0;i<sizeof(movement_entries)/sizeof(*movement_entries);i++){
        movement_default(movement_entries[i],31+i);
        compare_budgets(1);
    }
    /* The first non-memory instruction is independently native at tiny budgets. */
    movement_default(0x10e06,31);nf_save(&input);
    nf_compare(&input,1,0,1,CN_FUNCTION_MOVEMENT,1);
}
static void test_integrate_and_edges(void)
{
    static const unsigned values[]={0,1,0x7fff,0x8000,0xffff,0x7fffffff,0x80000000,0xffffffff};
    for(unsigned i=0;i<8;i++)for(unsigned flags=0;flags<32;flags++){
        movement_default(0x10e06,flags);
        write_byte(&cpu,0x185020,0);
        write_long(&cpu,0x18500a,values[i]);write_long(&cpu,0x18500e,values[(i+1)&7]);
        write_long(&cpu,0x185012,values[(i+2)&7]);write_long(&cpu,0x185016,values[(i+3)&7]);
        nf_save(&input);
        nf_compare(&input,190,0,flags&1,CN_FUNCTION_MOVEMENT,1);
        nf_compare(&input,189,0,flags&1,CN_FUNCTION_MOVEMENT,1);
        for(unsigned e=0;e<2;e++)for(unsigned facing=0;facing<2;facing++){
            movement_default(e?0x11348:0x11322,flags);
            cpu.d_regs[3].l=values[(i+3)&7];
            write_short(&cpu,0x18500e,values[i]);write_short(&cpu,0x187510,values[(i+1)&7]);
            write_byte(&cpu,0x185000,facing?0x40:0);
            nf_save(&input);nf_compare(&input,100,0,flags&1,CN_FUNCTION_MOVEMENT,1);
        }
    }
}
static void test_guards(void)
{
    for(unsigned e=0;e<sizeof(movement_entries)/sizeof(*movement_entries);e++){
        movement_default(movement_entries[e],31);nf_save(&input);
        for(unsigned guard=1;guard<=19;guard++)
            nf_compare(&input,1,guard,1,CN_FUNCTION_MOVEMENT,0);
    }
}

static void test_all_sites(void)
{
    static const unsigned values[]={0,1,0x7fff,0x8000,0xffff,0x7fffffff,0x80000000,0xffffffff};
    unsigned sites_with_activity=0;
    for(unsigned i=0;i<sizeof(movement_sites)/sizeof(*movement_sites);i++){
        unsigned activity=0;
        for(unsigned seed=0;seed<32;seed++){
            movement_default(movement_sites[i],seed);
            for(unsigned d=0;d<8;d++)cpu.d_regs[d].l=values[(seed+d)&7];
            write_short(&cpu,0x18500e,(u16)values[seed&7]);
            write_short(&cpu,0x185016,(u16)values[(seed+1)&7]);
            write_byte(&cpu,0x185028,(u8)values[(seed+2)&7]);
            write_long(&cpu,0x1874f6,values[(seed+3)&7]);
            write_long(&cpu,0x1874fa,values[(seed+4)&7]);
            write_long(&cpu,0x1874fe,values[(seed+5)&7]);
            write_short(&cpu,0x187502,(u16)values[(seed+6)&7]);
            protection_ram[protection_bank][0]=(u16)(4*(seed%16));
            nf_save(&input);
            nf_compare(&input,1,0,seed&1,CN_FUNCTION_MOVEMENT,-1);
            nf_compare(&input,17,0,seed&1,CN_FUNCTION_MOVEMENT,-1);
            activity+=nf_compare(&input,752,0,seed&1,CN_FUNCTION_MOVEMENT,-1);
        }
        sites_with_activity+=activity!=0;
    }
    if(sites_with_activity!=sizeof(movement_sites)/sizeof(*movement_sites)){
        fputs("every selected instruction start must reach native movement work\n",stderr);exit(1);
    }
    printf("movement original instruction starts exercised: %u; native continuation activity: %u\n",
           (unsigned)(sizeof(movement_sites)/sizeof(*movement_sites)),sites_with_activity);
}
static void test_protection_and_terrain(void)
{
    static const unsigned pc[]={0x10ed8,0x11074,0x11376,0x1140c,0x1140e};
    for(unsigned i=0;i<sizeof(pc)/sizeof(*pc);i++)for(unsigned stage=0;stage<16;stage++)
    for(unsigned latch=0;latch<3;latch++)for(unsigned bits=0;bits<4;bits++){
        movement_default(pc[i],bits);
        cpu.a_regs[1].l=pc[i]==0x11376?0x113cc:0x11a5c;
        protection_ram[protection_bank][0]=(u16)(stage*4);
        latch_valid=latch!=0;latch_address=latch==1?0x80:0x82;latch_data=0x10;
        write_byte(&cpu,0x185028,bits&1?8:0);
        write_short(&cpu,0x185016,bits&2?0xffff:0);
        write_short(&cpu,0x185012,stage&1?0x9f:0xa0);
        nf_save(&input);
        nf_compare(&input,1,0,1,CN_FUNCTION_MOVEMENT,1);
        nf_compare(&input,752,0,1,CN_FUNCTION_MOVEMENT,1);
    }
    /* Two committed reads must consume a matching latch once, then read RAM. */
    movement_default(0x1140e,31);
    protection_ram[protection_bank][0]=4;latch_valid=1;latch_address=0x80;latch_data=0x10;
    nf_save(&input);nf_compare(&input,1,0,1,CN_FUNCTION_MOVEMENT,1);
    input=nf_reference;input.cpu.pc=0x1140e;
    input.cpu.target_cycles-=input.cpu.cycles_remaining;input.cpu.cycles_remaining=0;
    nf_compare(&input,1,0,1,CN_FUNCTION_MOVEMENT,1);
    if(nf_actual.devices.latch_valid || (nf_actual.cpu.d_regs[7].l&0xffffu)!=4){
        fputs("protection latch read was repeated or lost\n",stderr);exit(1);
    }
    /* Actual guest call linkage is required even for excluded rare handlers. */
    movement_default(0x1107e,31);cpu.a_regs[1].l=0x11484;nf_save(&input);
    nf_compare(&input,1,0,1,CN_FUNCTION_MOVEMENT,1);
    if(nf_actual.cpu.pc!=0x11484 || nf_actual.cpu.a_regs[7].l!=input.cpu.a_regs[7].l-4u ||
       nf_actual.board.ram[(input.cpu.a_regs[7].l-4u-0x184000u)/2]!=1 ||
       nf_actual.board.ram[(input.cpu.a_regs[7].l-2u-0x184000u)/2]!=0x1080){
        fputs("rare terrain JSR linkage is not preserved\n",stderr);exit(1);
    }
    movement_default(0x1136a,31);nf_save(&input);
    nf_compare(&input,1,0,1,CN_FUNCTION_MOVEMENT,1);
    if(nf_actual.cpu.pc!=0x22bba){fputs("special video-row dependency was not handed off\n",stderr);exit(1);}
}
static void test_bad_pointers_and_signatures(void)
{
    static const unsigned pointer[]={0,1,0xbffff,0x184001,0x187ffe,0x188000,0x190004,0x1bc080,0x10185000,0xfff00000};
    static const unsigned pcs[]={0x10e08,0x10e6a,0x10ede,0x1107a,0x1107e,0x110ae,0x11346,0x11366,0x11456,0x1146c,0x1147e};
    for(unsigned i=0;i<sizeof(pcs)/sizeof(*pcs);i++)for(unsigned j=0;j<sizeof(pointer)/sizeof(*pointer);j++){
        movement_default(pcs[i],31);
        unsigned r=(pcs[i]==0x10e08 || pcs[i]==0x10e6a)?0:
                   (pcs[i]==0x11346 || pcs[i]==0x11366)?7:pcs[i]==0x1146c?2:1;
        cpu.a_regs[r].l=pointer[j];nf_save(&input);
        nf_compare(&input,1,0,1,CN_FUNCTION_MOVEMENT,-1);
        nf_compare(&input,752,0,1,CN_FUNCTION_MOVEMENT,-1);
    }
    for(unsigned i=0;i<7;i++){
        movement_default(movement_entries[i],31);cpu.pc|=0x1000000;nf_save(&input);
        nf_compare(&input,1,0,1,CN_FUNCTION_MOVEMENT,0);
    }
    /* Every instruction and extension byte belongs to the complete signature. */
    for(unsigned a=0x10e06;a<0x11484;a++){
        if(a>=0x113cc && a<0x1140c)continue;
        unsigned char old=nf_rom[a];nf_rom[a]^=1;
        movement_default(0x10e06,31);nf_save(&input);
        nf_compare(&input,1,0,1,CN_FUNCTION_MOVEMENT,0);
        nf_rom[a]=old;
    }
    for(unsigned e=0;e<2;e++)for(unsigned j=0;j<sizeof(pointer)/sizeof(*pointer);j++){
        movement_default(e?0x11366:0x11346,31);write_long(&cpu,cpu.a_regs[7].l,pointer[j]);nf_save(&input);
        nf_compare(&input,1,0,1,CN_FUNCTION_MOVEMENT,(pointer[j]&1)?0:1);
    }
}


static void test_aliases_and_accounting(void)
{
    static const unsigned stacks[]={0x18500a,0x18500e,0x185020,0x187502,0x187504,0x187510};
    for(unsigned e=0;e<7;e++)for(unsigned a=0;a<sizeof(stacks)/sizeof(*stacks);a++){
        movement_default(movement_entries[e],31);
        cpu.a_regs[7].l=stacks[a];write_long(&cpu,stacks[a],0x1148);
        nf_save(&input);nf_compare(&input,752,0,1,CN_FUNCTION_MOVEMENT,1);
    }
    movement_default(0x10e06,31);write_byte(&cpu,0x185020,0);nf_save(&input);
    unsigned retired=nf_compare(&input,190,0,1,CN_FUNCTION_MOVEMENT,12);
    if(retired!=12 || board_native_function_entries[CN_FUNCTION_MOVEMENT]!=1){
        fputs("direct integration must count 12 instructions and one function entry\n",stderr);exit(1);
    }
    /* Both counters describe retirement; the first native MOVEQ is an entry. */
    nf_compare(&input,1,0,1,CN_FUNCTION_MOVEMENT,1);
    if(board_native_function_entries[CN_FUNCTION_MOVEMENT]!=1){
        fputs("partial integration entry was not counted\n",stderr);exit(1);
    }
    /* R11 is independently selectable when only the older R10 kernels stop. */
    nf_run(&input,0,190,0,1,CN_FUNCTION_MOVEMENT,&nf_reference);
    nf_restore(&input);
    board_set_fast_polls(1);board_set_native_blocks(1);board_set_native_routines(1);
    board_set_native_kernels(0);board_set_native_functions(1);board_set_slice_exec(1);
    board_execute_cycles(190);nf_save(&nf_actual);++nf_checks;
    if(memcmp(&nf_reference,&nf_actual,sizeof(nf_reference)) ||
       board_native_function_instructions[CN_FUNCTION_MOVEMENT]!=12){
        fputs("disabling R10 must leave R11 movement enabled\n",stderr);exit(1);
    }
    /* Disabling just R11 leaves the existing tile primitive available. */
    movement_default(0x1145a,31);cpu.a_regs[2].l=read_long(&cpu,0xbcebe);nf_save(&input);
    nf_compare(&input,134,18,1,CN_FUNCTION_MOVEMENT,0);
    if(board_native_kernel_instructions[CN_KERNEL_TILE_QUERY]!=14){
        fputs("disabling R11 must leave R10 tile lookup enabled\n",stderr);exit(1);
    }
    /* The existing fourteen-operation primitive retains its own accounting. */
    movement_default(0x1140c,31);nf_save(&input);
    nf_compare(&input,752,0,1,CN_FUNCTION_MOVEMENT,1);
    if(board_native_kernel_instructions[CN_KERNEL_TILE_QUERY]!=14 ||
       board_native_function_entries[CN_FUNCTION_MOVEMENT]!=1){
        fputs("tile primitive handoff or movement entry accounting was lost\n",stderr);exit(1);
    }
}
static void test_captures(int argc,char **argv)
{
    unsigned captures=0;
    for(int arg=1;arg<argc;arg++){
        FILE *f=fopen(argv[arg],"rb");if(!f){perror(argv[arg]);exit(2);}
        unsigned tick;
        while(nf_read_capture(f,&input,&tick)){
            unsigned pc=input.cpu.pc;
            if(pc!=0x10e06 && pc!=0x11322 && pc!=0x11348)continue;
            ++captures;
            NfState captured=input;
            s32 now=input.cpu.target_cycles-input.cpu.cycles_remaining;
            input.cpu.cycles_remaining=0;input.cpu.target_cycles=now;
            for(unsigned j=0;j<sizeof(movement_budgets)/sizeof(*movement_budgets);j++)
                nf_compare(&input,movement_budgets[j],0,j&1,CN_FUNCTION_MOVEMENT,
                           movement_budgets[j]>=752?1:-1);
            /* Preserve physical entry time while carrying 15 cycles of debt. */
            input.cpu.cycles_remaining=-15;input.cpu.target_cycles=now-15;
            nf_compare(&input,752,0,1,CN_FUNCTION_MOVEMENT,1);
            /* Finish the captured scanline, then open actual new scanlines. */
            nf_compare(&captured,0,0,1,CN_FUNCTION_MOVEMENT,-1);
            captured=nf_reference;
            unsigned line=(unsigned)(captured.devices.line_start_cycles/CN_CYCLES_PER_LINE);
            for(unsigned next=1;next<=2;next++){
                nf_restore(&captured);board_begin_scanline((line+next)%CN_LINES);nf_save(&captured);
                nf_compare(&captured,CN_CYCLES_PER_LINE,0,1,CN_FUNCTION_MOVEMENT,-1);
                captured=nf_reference;
            }
        }
        fclose(f);
    }
    printf("movement capture records: %u\n",captures);
}
int main(int argc,char **argv)
{
    nf_load_rom();
    if(argc==3 && !strcmp(argv[1],"--red-entry")){
        movement_default((unsigned)strtoul(argv[2],0,16),31);nf_save(&input);
        nf_compare(&input,752,0,1,CN_FUNCTION_MOVEMENT,1);return 0;
    }
    test_entries();test_integrate_and_edges();test_guards();
    test_all_sites();test_protection_and_terrain();test_bad_pointers_and_signatures();test_aliases_and_accounting();test_captures(argc,argv);
    printf("native movement: %u full-state comparisons\n",nf_checks);
    return 0;
}
