#include "native_function_fixture.h"

static NfState initial;
static void object(unsigned a,unsigned descriptor)
{
    for(unsigned i=0;i<0x80;i+=2)write_word(a+i,0,0xffff);
    write_byte(&cpu,a,0x80);write_byte(&cpu,a+0x21,0x80);
    write_word(a+0x0a,100,0xffff);write_word(a+0x12,100,0xffff);
    write_word(a+0x36,20,0xffff);write_long(&cpu,a+0x3c,descriptor);
}
static void rom_word(unsigned a,unsigned value)
{nf_rom[a]=(unsigned char)(value>>8);nf_rom[a+1]=(unsigned char)value;}
static void rom_long(unsigned a,unsigned value)
{rom_word(a,value>>16);rom_word(a+2,value);}
static void synthetic_rom(void)
{
    rom_long(0xa4062,0xb0000);rom_long(0xa4066,0xb0100);
    for(unsigned base=0xb0000;base<=0xb0100;base+=0x100){
        memset(nf_rom+base,0,64);nf_rom[base]=32;
        rom_word(base+2,0x0101);rom_word(base+4,3);
        nf_rom[base+10]=8;nf_rom[base+11]=8;
    }
}
static void setup(unsigned pc,unsigned seed)
{
    nf_default(pc,seed);
    cpu.a_regs[0].l=0x184d96;cpu.a_regs[1].l=0x184e16;
    object(cpu.a_regs[0].l,0x1000);object(cpu.a_regs[1].l,0x1004);
    cpu.a_regs[2].l=0xb0002;cpu.a_regs[3].l=0xb0102;
    write_word(0x184d68,0,0xffff);write_byte(&cpu,0x184d27,1);
    nf_save(&initial);
}
static void check(unsigned cycles,int active)
{
    nf_save(&initial);
    unsigned retired=nf_compare(&initial,(int)cycles,0,1,CN_FUNCTION_COLLISION,active?1:-1);
    if(active && !board_native_function_entries[CN_FUNCTION_COLLISION] &&
       (initial.cpu.pc==0x11e20u || initial.cpu.pc==0x11eb2u ||
        initial.cpu.pc==0x11ef6u || initial.cpu.pc==0x11f2au ||
        initial.cpu.pc==0x11fbau || initial.cpu.pc==0x120b4u)){
        fprintf(stderr,"missing native entry accounting at %x retired %u\n",initial.cpu.pc,retired);exit(1);
    }
    nf_restore(&initial);
}
static void budgets(unsigned maximum)
{
    nf_save(&initial);
    for(unsigned budget=0;budget<=maximum;budget++)
        nf_compare(&initial,(int)budget,0,1,CN_FUNCTION_COLLISION,-1);
    nf_compare(&initial,(int)maximum,0,0,CN_FUNCTION_COLLISION,1);
    nf_restore(&initial);
}
static void leaf_paths(void)
{
    static const unsigned coordinates[][4]={
        {100,100,100,100},{100,116,100,100},{100,115,100,100},
        {100,117,100,100},{116,100,100,100},{100,100,100,116},
        {100,100,116,100},{0,0xffff,0x8000,0x7fff},
        {0x8000,0,0xffff,0},{0x7fff,0xffff,0,0xffff}
    };
    static const unsigned offsets[]={0,0x7fff,0x8000,0xffff};
    static const unsigned radii[]={0,1,127,128,255};
    for(unsigned flag=0;flag<32;flag++){
        for(unsigned i=0;i<sizeof(coordinates)/sizeof(*coordinates);i++){
            synthetic_rom();setup(0x11ef6u,flag);
            write_word(cpu.a_regs[0].l+10u,(u16)coordinates[i][0],0xffff);
            write_word(cpu.a_regs[1].l+10u,(u16)coordinates[i][1],0xffff);
            nf_rom[0xb0000]=(u8)radii[i%5];nf_rom[0xb0100]=(u8)radii[(i/2)%5];
            check(194,1);
            if(flag==0)budgets(194);
            setup(0x11f2au,flag);
            write_word(cpu.a_regs[0].l+10u,(u16)coordinates[i][0],0xffff);
            write_word(cpu.a_regs[1].l+10u,(u16)coordinates[i][1],0xffff);
            write_word(cpu.a_regs[0].l+18u,(u16)coordinates[i][2],0xffff);
            write_word(cpu.a_regs[1].l+18u,(u16)coordinates[i][3],0xffff);
            write_byte(&cpu,cpu.a_regs[0].l,(u8)(0x80u|((i&1u)?0x40u:0)));
            write_byte(&cpu,cpu.a_regs[1].l,(u8)(0x80u|((i&2u)?0x40u:0)));
            rom_word(0xb0006,offsets[i%4]);rom_word(0xb0106,offsets[(i/2)%4]);
            rom_word(0xb0008,offsets[(i+1)%4]);rom_word(0xb0108,offsets[(i/3)%4]);
            if(i==9)rom_word(0xb0002,0);
            check(420,1);
            if(flag==0)budgets(420);
        }
        for(unsigned mask=0;mask<256;mask++){
            setup(0x120b4u,flag);cpu.d_regs[6].w=(u16)(0xab00u|mask);
            cpu.d_regs[5].w=(u16)((mask<<8)|mask);check(156,1);
            if(flag==0 && !(mask%31))budgets(156);
        }
    }
}
static void paired_and_response_paths(void)
{
    static const unsigned timers[]={0,1,2,3,0x7fff,0x8000,0xffff};
    for(unsigned t0=0;t0<7;t0++)for(unsigned t1=0;t1<7;t1++){
        synthetic_rom();setup(0x11fba,31u-t0);
        write_word(cpu.a_regs[0].l+0x34u,(u16)timers[t0],0xffff);
        write_word(cpu.a_regs[1].l+0x34u,(u16)timers[t1],0xffff);
        write_word(cpu.a_regs[0].l+0x36u,(u16)((t0+t1)%4),0xffff);
        write_word(cpu.a_regs[1].l+0x36u,(u16)((t0+t1+1)%4),0xffff);
        write_word(0x184d68,(u16)(2*((t0+t1)%4)),0xffff);
        check(1600,1);
        if(t0<2 && t1<3)budgets(1600);
    }
    for(unsigned rows=0;rows<3;rows++)for(unsigned cols=0;cols<3;cols++){
        synthetic_rom();nf_rom[0xb0001]=(u8)rows;nf_rom[0xb0101]=(u8)cols;
        for(unsigned i=0;i<3;i++){
            unsigned a=0xb0002+10*i,b=0xb0102+10*i;
            rom_word(a,0x0101);rom_word(b,0x0101);rom_word(a+2,3);rom_word(b+2,3);
            rom_word(a+4,0);rom_word(b+4,0);rom_word(a+6,0);rom_word(b+6,0);
            nf_rom[a+8]=nf_rom[b+8]=8;nf_rom[a+9]=nf_rom[b+9]=8;
        }
        for(unsigned hit=0;hit<4;hit++){
            for(unsigned i=0;i<3;i++)rom_word(0xb0002+10*i,(i==hit)?0x0101:0);
            setup(0x11eb2,rows*4+cols);check(5000,1);
            if(rows==1 && cols==1)budgets(2200);
        }
    }
}
static void outer_paths(void)
{
    static const unsigned timers[]={0,1,2,3,0x7fff,0x8000,0xffff};
    for(unsigned variant=0;variant<28;variant++){
        synthetic_rom();setup(0x11e20u,variant);
        for(unsigned a=0x184e96;a<=0x185296;a+=128)write_byte(&cpu,a,0);
        write_word(cpu.a_regs[0].l+0x34u,(u16)timers[variant%7],0xffff);
        write_word(cpu.a_regs[1].l+0x34u,(u16)timers[(variant/2)%7],0xffff);
        write_byte(&cpu,cpu.a_regs[0].l+0x25u,(u8)((variant&1u)?0x40:0));
        write_byte(&cpu,cpu.a_regs[1].l+0x25u,(u8)((variant&2u)?0x40:0));
        if(variant>=21)write_byte(&cpu,cpu.a_regs[variant&1u].l+((variant&2u)?0x21u:0x25u),(variant&2u)?0:0x80);
        check(3000,1);
        if(variant<7)budgets(1100);
    }
    for(unsigned bit=0;bit<2;bit++)for(unsigned gate=0;gate<2;gate++){
        synthetic_rom();setup(0x11e20,bit+gate);
        cpu.a_regs[0].l=bit?0x184d96:0x184d16;object(cpu.a_regs[0].l,0x1000);
        write_byte(&cpu,0x184d27,(u8)gate);budgets(90);
    }
}
static void guards(void)
{
    synthetic_rom();setup(0x11ef6,31);nf_save(&initial);
    for(unsigned guard=1;guard<=19;guard++)
        nf_compare(&initial,180,guard,1,CN_FUNCTION_COLLISION,0);
    static const unsigned entries[]={0x11e20,0x11eb2,0x11ef6,0x11f2a,0x11fba,0x120b4};
    for(unsigned i=0;i<6;i++){
        setup(entries[i]|0x1000000u,i);nf_save(&initial);
        nf_compare(&initial,1,0,1,CN_FUNCTION_COLLISION,0);
    }
    static const unsigned mutations[]={0x11e20,0x11f6e,0x120e3};
    for(unsigned i=0;i<3;i++){
        setup(0x11ef6,19);nf_save(&initial);nf_rom[mutations[i]]^=1u;
        nf_compare(&initial,180,0,1,CN_FUNCTION_COLLISION,0);nf_rom[mutations[i]]^=1u;
    }
}
static void complete_retirement(void)
{
    static const unsigned entries[]={0x11e20,0x11eb2,0x11ef6,0x11f2a,0x11fba,0x120b4};
    for(unsigned variant=0;variant<18;variant++){
        synthetic_rom();setup(entries[variant%6],variant);
        cpu.d_regs[5].w=0x0101;cpu.d_regs[6].w=1;
        if(variant%6==0){
            for(unsigned a=0x184e16;a<=0x185296;a+=128)object(a,0x1004);
            write_word(cpu.a_regs[0].l+0x34u,(u16)(variant/6),0xffff);
        }
        if(variant>=6 && variant%6!=5){
            rom_word(0xb0002,variant<12?0:0x0101);
            nf_rom[0xb0001]=nf_rom[0xb0101]=1;
            rom_word(0xb000c,0);rom_word(0xb010c,0);
        }
        nf_save(&initial);
        unsigned operations=0,functions=0;
        u32 stack=cpu.a_regs[7].l;
        while(cpu.pc!=0x1148u || cpu.a_regs[7].l!=stack+4u){
            for(unsigned i=0;i<6;i++)functions+=cpu.pc==entries[i];
            m68k_step(&cpu);
            if(++operations>2000){fputs("unbounded collision fixture\n",stderr);exit(1);}
        }
        int cycles=-cpu.cycles_remaining;
        unsigned retired=nf_compare(&initial,cycles,0,1,CN_FUNCTION_COLLISION,1);
        if(retired!=operations || board_native_function_entries[CN_FUNCTION_COLLISION]!=functions){
            fprintf(stderr,"incomplete native body pc=%x variant=%u operations=%u/%u entries=%u/%u\n",
                    initial.cpu.pc,variant,retired,operations,
                    board_native_function_entries[CN_FUNCTION_COLLISION],functions);exit(1);
        }
    }
}
static void alias_and_boundaries(void)
{
    static const unsigned pointers[]={0x184000,0x187fc0,0x187fc2,0x187ffe,
        0x183ffe,0x188000,0x184d97,0x1184d96,0xfffffffe};
    for(unsigned i=0;i<sizeof(pointers)/sizeof(*pointers);i++){
        synthetic_rom();setup(0x11ef6,19);
        cpu.a_regs[0].l=pointers[i];nf_save(&initial);
        nf_compare(&initial,180,0,1,CN_FUNCTION_COLLISION,-1);
        setup(0x11f2a,19);cpu.a_regs[2].l=pointers[i];nf_save(&initial);
        nf_compare(&initial,420,0,1,CN_FUNCTION_COLLISION,0);
    }
    static const unsigned stacks[]={0x184000,0x187ffc,0x187ffe,0x187fff,
        0x188000,0x1187e00,0xfffffffe,0x184da2,0x184da6};
    for(unsigned i=0;i<sizeof(stacks)/sizeof(*stacks);i++){
        synthetic_rom();setup(0x11eb2,19);cpu.a_regs[7].l=stacks[i];nf_save(&initial);
        nf_compare(&initial,752,0,1,CN_FUNCTION_COLLISION,-1);
        setup(0x11f2a,19);cpu.a_regs[7].l=stacks[i];nf_save(&initial);
        nf_compare(&initial,420,0,1,CN_FUNCTION_COLLISION,-1);
    }
    static const unsigned targets[]={0x1149,0x1001148,0x184000,0x400000,0xfffffffe};
    for(unsigned i=0;i<sizeof(targets)/sizeof(*targets);i++){
        synthetic_rom();setup(0x120b4,19);cpu.d_regs[6].w=0;
        write_long(&cpu,cpu.a_regs[7].l,targets[i]);nf_save(&initial);
        nf_compare(&initial,38,0,1,CN_FUNCTION_COLLISION,(targets[i]&1u)?0:1);
    }
    for(unsigned overlap=0;overlap<64;overlap+=2){
        synthetic_rom();setup(0x11eb2,19);
        cpu.a_regs[1].l=cpu.a_regs[0].l+overlap;nf_save(&initial);
        nf_compare(&initial,752,0,1,CN_FUNCTION_COLLISION,-1);
        setup(0x11fba,19);cpu.a_regs[1].l=cpu.a_regs[0].l+overlap;nf_save(&initial);
        nf_compare(&initial,1600,0,1,CN_FUNCTION_COLLISION,-1);
    }
    /* The difficulty word is read after the first health store. A record
     * whose health aliases 0x184d68 must see that newly written value. */
    for(unsigned offset=0x24;offset<=0x36;offset+=2){
        synthetic_rom();setup(0x11fee,19);
        cpu.a_regs[0].l=0x184d68u-offset;object(cpu.a_regs[0].l,0x1000);
        write_word(cpu.a_regs[0].l+0x36u,21,0xffff);
        write_byte(&cpu,cpu.a_regs[1].l+0x26u,1);cpu.d_regs[7].w=1;
        check(752,1);budgets(752);
    }
}
static void captures(const char *path)
{
    static NfState captured,next;
    static const unsigned budgets[]={0,1,8,16,17,52,53,80,95,96,97,117,118,
        119,133,177,178,179,263,264,265,381,382,383,397,398,399,521,522,751,752,753};
    FILE *f=fopen(path,"rb");if(!f){perror(path);exit(2);}
    unsigned tick,records=0,retired=0,entry_count=0;
    while(nf_read_capture(f,&captured,&tick)){
        unsigned pc=captured.cpu.pc;
        if(pc!=0x11e20 && pc!=0x11eb2 && pc!=0x11ef6 && pc!=0x11f2a)continue;
        ++records;
        nf_compare(&captured,0,0,1,CN_FUNCTION_COLLISION,-1);
        int now=captured.cpu.target_cycles-captured.cpu.cycles_remaining;
        for(unsigned debt=0;debt<2;debt++){
            next=captured;next.cpu.cycles_remaining=debt?-7:0;
            next.cpu.target_cycles=now+next.cpu.cycles_remaining;
            for(unsigned b=0;b<sizeof(budgets)/sizeof(*budgets);b++)
                nf_compare(&next,(int)budgets[b],0,1,CN_FUNCTION_COLLISION,-1);
        }
        next=captured;next.cpu.cycles_remaining=0;next.cpu.target_cycles=now;
        retired+=nf_compare(&next,752,0,0,CN_FUNCTION_COLLISION,1);
        entry_count+=board_native_function_entries[CN_FUNCTION_COLLISION];
        if(!board_native_function_entries[CN_FUNCTION_COLLISION]){
            fprintf(stderr,"capture had no native entry pc=%x tick=%u\n",pc,tick);exit(1);
        }
        /* Finish the captured physical line, then begin the next line with
         * the actual carried debt and device edge before executing it. */
        nf_compare(&captured,0,0,1,CN_FUNCTION_COLLISION,-1);next=nf_actual;
        unsigned line=(unsigned)(captured.devices.line_start_cycles/CN_CYCLES_PER_LINE);
        for(unsigned i=1;i<=3 && line+i<CN_LINES;i++){
            nf_restore(&next);board_begin_scanline(line+i);nf_save(&next);
            nf_compare(&next,752,0,1,CN_FUNCTION_COLLISION,-1);next=nf_actual;
        }
    }
    if(ferror(f)){perror(path);exit(2);}fclose(f);
    if(!records){fprintf(stderr,"no collision records in %s\n",path);exit(2);}
    printf("collision capture %s: %u records, %u instructions / %u entries in 752-cycle checks\n",
           path,records,retired,entry_count);
}
static void phase_activity(void)
{
    static const unsigned phases[]={
        0x11e20,0x11e44,0x11e4a,0x11e52,0x11e5a,0x11e62,0x11e6a,
        0x11e70,0x11e76,0x11e7a,0x11e7c,0x11e80,0x11e84,0x11e86,0x11e9c,
        0x11eb2,0x11eb6,0x11eb8,0x11ebc,0x11ece,0x11ed2,0x11ed4,
        0x11ed8,0x11edc,0x11ee0,0x11eee,0x11ef6,0x11f2a,
        0x11fba,0x11fbe,0x11fc2,0x11fd4,0x11fd6,0x11fda,
        0x11fe4,0x11fe6,0x11fe8,0x11fec,0x11fee,
        0x12028,0x1203e,0x1204a,0x12060,0x12092,0x12094,0x120aa,0x120b4
    };
    unsigned seen[sizeof(phases)/sizeof(*phases)]={0};
    static NfState resume,phase_input;
    for(unsigned variant=0;variant<24;variant++){
        synthetic_rom();setup(variant<8?0x11e20:0x11fba,variant);
        for(unsigned a=0x184e16;a<=0x185296;a+=128)object(a,0x1004);
        unsigned a0=cpu.a_regs[0].l,a1=cpu.a_regs[1].l;
        write_word(a0+0x34u,(u16)(variant%4),0xffff);
        write_word(a1+0x34u,(u16)((variant/4)%4),0xffff);
        write_word(a0+0x36u,(u16)(((variant&1u) || variant==12)?0:20),0xffff);
        if(variant>=16){
            rom_word(0xb0002,0);nf_rom[0xb0001]=nf_rom[0xb0101]=1;
            rom_word(0xb000c,0);rom_word(0xb010c,0);
        }
        u32 stack=cpu.a_regs[7].l;unsigned operations=0;
        while(cpu.pc!=0x1148u || cpu.a_regs[7].l!=stack+4u){
            for(unsigned i=0;i<sizeof(phases)/sizeof(*phases);i++)if(cpu.pc==phases[i]){
                nf_save(&resume);phase_input=resume;
                phase_input.cpu.target_cycles-=phase_input.cpu.cycles_remaining;
                phase_input.cpu.cycles_remaining=0;
                nf_compare(&phase_input,752,0,1,CN_FUNCTION_COLLISION,1);
                nf_restore(&resume);++seen[i];break;
            }
            m68k_step(&cpu);
            if(++operations>3000){fputs("unbounded phase fixture\n",stderr);exit(1);}
        }
    }
    for(unsigned i=0;i<sizeof(phases)/sizeof(*phases);i++)if(!seen[i]){
        fprintf(stderr,"untested native phase %x\n",phases[i]);exit(1);
    }
    printf("collision native activity: all %zu phase entries exercised\n",sizeof(phases)/sizeof(*phases));
}
int main(int argc,char **argv)
{
    static const unsigned entries[]={0x120b4,0x11ef6,0x11f2a,0x11eb2,0x11fba,0x11e20};
    nf_load_rom();synthetic_rom();
    for(unsigned i=0;i<sizeof(entries)/sizeof(*entries);i++){
        setup(entries[i],17+i);cpu.d_regs[6].w=0;nf_save(&initial);
        nf_compare(&initial,752,0,1,CN_FUNCTION_COLLISION,1);
    }
    leaf_paths();paired_and_response_paths();outer_paths();guards();
    complete_retirement();alias_and_boundaries();phase_activity();
    nf_load_rom();
    for(int i=1;i<argc;i++)captures(argv[i]);
    printf("native collision: %u complete-state checks passed\n",nf_checks);
    return 0;
}
