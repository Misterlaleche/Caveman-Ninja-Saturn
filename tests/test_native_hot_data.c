/* Frozen R14 is the independent execution oracle. The production board may
 * retire a bounded ordinary-data instruction only after its entire preflight.
 * Full state and exact one-op activity prevent a fallback-only implementation
 * from passing. Synthetic registers/ROM live only in this fixture. */
#include "../src/board.c"
#include <stdio.h>
#include <stdlib.h>

extern int oracle_m68k_execute(M68kCpu *,int);
enum { CODE=0xb0000, CALLEE=0xb0100, VALUE=0x184100, WORDS=32 };
typedef struct {
    u16 code[WORDS];
    unsigned words,pc,flags,guard,mode,program;
    u32 a[8],d[8],memory_address,memory_value;
    int budget,debt;
} Case;
typedef struct {
    M68kCpu cpu;Board board;BoardDevices devices;BoardMapGenerations generations;
    unsigned events,hash;
} State;
static u8 test_rom[CN_PROGRAM_BYTES],original_tail[64];
static State expected,actual;
static unsigned cases,active,activity_failures,events,event_hash,in_oracle,callback_depth;
static unsigned long long retired;
static void fail(const char *why){fprintf(stderr,"FAIL %s\n",why);exit(1);}
static void event(unsigned value){++events;event_hash=(event_hash^value)*16777619u;}
static void observer(M68kCpu *c,u32 pc){event(pc);event(c->sr);}
static void fc_observer(M68kCpu *c,unsigned fc){(void)c;event(fc);}
static int wait_observer(M68kCpu *c,u32 a,M68kSize size,bool write)
{(void)c;event(a);event((unsigned)size|(write?256u:0u));return 2;}
static u8 r8(M68kCpu *c,u32 a){event(a);return read_byte(c,a);}
static u16 r16(M68kCpu *c,u32 a){event(a);return read_word(c,a);}
static u32 r32(M68kCpu *c,u32 a){event(a);return read_long(c,a);}
static void w8(M68kCpu *c,u32 a,u8 v){event(a);event(v);write_byte(c,a,v);}
static void w16(M68kCpu *c,u32 a,u16 v){event(a);event(v);write_short(c,a,v);}
static void w32(M68kCpu *c,u32 a,u32 v){event(a);event(v);write_long(c,a,v);}
static int ack(M68kCpu *c,int level){event((unsigned)level);return interrupt_ack(c,level);}
static void reset_hook(M68kCpu *c){event(c->pc);}
static int tas_hook(M68kCpu *c){event(c->pc);return 1;}
static int illegal_hook(M68kCpu *c,int op){event(c->pc);event((unsigned)op);return 0;}
static void shorten_hook(M68kCpu *c,u32 pc){event(pc);m68k_end_timeslice(c);}
static void nested_hook(M68kCpu *c,u32 pc)
{
    event(pc);if(callback_depth)return;
    ++callback_depth;c->instr_hook_cb=0;
    if(in_oracle)oracle_m68k_execute(c,1);else board_execute_cycles(1);
    c->instr_hook_cb=nested_hook;--callback_depth;
}
static u32 fault_read(M68kCpu *c,u32 a)
{event(a);u32 high=read_word(c,a);(void)high;m68k_raise_bus_error(c);return 0;}
static void fault_write(M68kCpu *c,u32 a,u32 v)
{event(a);write_short(c,a,(u16)(v>>16));m68k_raise_bus_error(c);}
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
    case 25:cpu.read32_cb=fault_read;break;
    case 26:cpu.write32_cb=fault_write;break;
    }
}
static void put16(unsigned a,unsigned v){test_rom[a]=(u8)(v>>8);test_rom[a+1]=(u8)v;}
static void put32(unsigned a,u32 v){put16(a,v>>16);put16(a+2,v);}
static void append(Case *t,unsigned value)
{if(t->words==WORDS)fail("fixture code too long");t->code[t->words++]=(u16)value;}
static void extension(Case *t,unsigned mode,unsigned reg,unsigned size,u32 value)
{
    if(mode==5 || mode==6 || (mode==7 && (reg==0 || reg==2 || reg==3)))append(t,value);
    else if(mode==7 && (reg==1 || (reg==4 && size==4))){append(t,value>>16);append(t,value);}
    else if(mode==7 && reg==4)append(t,value);
}
static Case normal(void)
{
    Case t={.pc=CODE,.flags=31,.budget=1,.memory_address=VALUE,.memory_value=0x89abcdef};
    for(unsigned i=0;i<8;i++){t.a[i]=VALUE;t.d[i]=0x89abcdefu+i*0x10203u;}
    t.a[7]=0x187ff0;t.d[7]=0;return t;
}
static Case move(unsigned size,unsigned sm,unsigned sr,unsigned dm,unsigned dr,u32 sv,u32 dv)
{
    Case t=normal();unsigned top=size==1?1:size==2?3:2;
    append(&t,(top<<12)|(dr<<9)|(dm<<6)|(sm<<3)|sr);
    extension(&t,sm,sr,size,sv);extension(&t,dm,dr,size,dv);return t;
}
static Case bit(unsigned dynamic,unsigned mode,unsigned reg,unsigned bitno,u32 address)
{
    Case t=normal();append(&t,(dynamic?0x0f00u:0x0800u)|(mode<<3)|reg);
    if(dynamic)t.d[7]=bitno;else append(&t,bitno);
    extension(&t,mode,reg,1,address);return t;
}
static Case cmp(unsigned size,unsigned mode,unsigned reg,u32 immediate,u32 address)
{
    Case t=normal();append(&t,0x0c00u|((size==1?0:size==2?1:2)<<6)|(mode<<3)|reg);
    extension(&t,7,4,size,immediate);extension(&t,mode,reg,size,address);return t;
}
static void patch(const Case *t)
{
    memcpy(test_rom+CN_PROGRAM_BYTES-sizeof(original_tail),original_tail,sizeof(original_tail));
    for(unsigned a=CODE;a<CODE+128;a+=2)put16(a,0x4e71);
    put16(CALLEE,0x2ebc);put32(CALLEE+2,CODE+64);put16(CALLEE+6,0x4e75);
    put16(CODE+64,0x4ef9);put32(CODE+66,0x184000);
    for(unsigned i=0;i<t->words;i++)if(CODE+i*2u<CN_PROGRAM_BYTES)put16(CODE+i*2u,t->code[i]);
    if(t->pc>=CN_PROGRAM_BYTES-64u && t->pc<CN_PROGRAM_BYTES && !(t->pc&1u))
        for(unsigned i=0;i<t->words && t->pc+i*2u<CN_PROGRAM_BYTES;i++)put16(t->pc+i*2u,t->code[i]);
}
static void capture(State *out)
{
    memset(out,0,sizeof(*out));out->cpu=cpu;
    memset(out->cpu.fault_trap,0,sizeof(out->cpu.fault_trap));
    out->board=board;board_get_devices(&out->devices);out->generations=board_map_generations;
    out->events=events;out->hash=event_hash;
}
static unsigned run(const Case *t,int native,State *out)
{
    patch(t);board_map_generations=(BoardMapGenerations){.epoch=123};board_reset(test_rom,CN_DEFAULT_DIP);
    board_set_native_routines(native);board_set_native_functions(native);
    board_set_native_blocks(native);board_set_fast_polls(native);
    board_set_slice_exec(native && t->mode!=1);board_set_rom_bus(t->mode!=2);
    if(t->mode==3)board_set_native_bodies(0);
    if(t->mode==4)board_set_native_functions(0);
    for(unsigned i=0;i<8192;i++)board.ram[i]=(u16)(0xa55au+i*17u);
    board.ram[0]=0x60fe;
    for(unsigned i=0;i<8;i++){cpu.a_regs[i].l=t->a[i];cpu.d_regs[i].l=t->d[i];}
    if(t->memory_address>=0x184000u && t->memory_address<=0x187ffcu && !(t->memory_address&1u))
        write_long(&cpu,t->memory_address,t->memory_value);
    cpu.pc=t->pc;cpu.ppc=0x123456;cpu.ir=0xa55a;cpu.sr=(u16)(0x2700u|t->flags);
    cpu.ssp=0x187ff0;cpu.usp=0x187e00;
    cpu.fault_pc=0xdeadfaceu;cpu.fault_pc_valid=true;cpu.fault_address=0xabcdef;
    cpu.fault_ir=0x1234;cpu.fault_ssw=0x5678;cpu.fault_bus_word=0x9abc;
    cpu.fault_bus_word_valid=false;cpu.exception_thrown=7;cpu.in_address_error=true;
    cpu.in_bus_error=true;cpu.fault_program_access=true;cpu.fault_valid=true;cpu.group0_fault=true;
    cpu.memory_callback_state=2;cpu.cycles_remaining=-t->debt;cpu.target_cycles=0;
    board_begin_scanline(8);events=0;event_hash=2166136261u;callback_depth=0;in_oracle=!native;
    guard(t->guard);unsigned before=board_native_hot_control_instructions;
    if(native)board_execute_cycles(t->budget);else oracle_m68k_execute(&cpu,t->budget);
    capture(out);return board_native_hot_control_instructions-before;
}
static unsigned compare(Case t,int exact)
{
    run(&t,0,&expected);unsigned n=run(&t,1,&actual);++cases;
    if(memcmp(&expected,&actual,sizeof(expected))){
        fprintf(stderr,"case=%u pc=%x op=%04x words=%u budget=%d debt=%d guard=%u mode=%u retired=%u\n",
            cases,t.pc,t.code[0],t.words,t.budget,t.debt,t.guard,t.mode,n);
        fprintf(stderr,"PC%x/%x PPC%x/%x IR%x/%x SR%x/%x cycles%d/%d faultPC%x/%x valid%u/%u events%u/%u\n",
            expected.cpu.pc,actual.cpu.pc,expected.cpu.ppc,actual.cpu.ppc,expected.cpu.ir,actual.cpu.ir,
            expected.cpu.sr,actual.cpu.sr,expected.cpu.cycles_remaining,actual.cpu.cycles_remaining,
            expected.cpu.fault_pc,actual.cpu.fault_pc,expected.cpu.fault_pc_valid,actual.cpu.fault_pc_valid,
            expected.events,actual.events);
        const u8 *a=(const u8*)&expected,*b=(const u8*)&actual;
        for(size_t i=0;i<sizeof(expected);i++)if(a[i]!=b[i]){fprintf(stderr,"first difference %zu %02x/%02x\n",i,a[i],b[i]);break;}
        fail("data path differs from frozen interpreter");
    }
    if(exact>=0 && n!=(unsigned)exact){
        if(activity_failures<12)fprintf(stderr,"FAIL required data retirement op%04x expected%d actual%u\n",t.code[0],exact,n);
        ++activity_failures;
    }
    active+=n!=0;retired+=n;return n;
}
static void activity(void)
{
    const unsigned sizes[]={1,2,4};
    const unsigned modes[][2]={{0,0},{1,0},{2,0},{5,0},{6,0},{7,1},{7,4}};
    for(unsigned z=0;z<3;z++)for(unsigned m=0;m<7;m++){
        unsigned mode=modes[m][0],reg=modes[m][1];
        u32 value=mode==6?0x7000u:mode==5?0u:mode==7 && reg==4?0x12345678u:VALUE;
        if(!(sizes[z]==1 && mode==1))compare(move(sizes[z],mode,reg,0,1,value,0),1);
        if(sizes[z]>1)compare(move(sizes[z],mode,reg,1,1,value,0),1);
    }
    const unsigned dest[][2]={{0,1},{2,1},{5,1},{7,1}};
    for(unsigned z=0;z<3;z++)for(unsigned m=0;m<4;m++)
        compare(move(sizes[z],0,0,dest[m][0],dest[m][1],0,dest[m][0]==5?0:VALUE),1);
    for(unsigned z=0;z<3;z++)for(unsigned m=0;m<7;m++){
        unsigned mode=modes[m][0],reg=modes[m][1];if(mode==1 || (mode==7 && reg==4))continue;
        u32 address=mode==6?0x7000u:mode==5?0:VALUE;
        compare(cmp(sizes[z],mode,reg,0x12345678,address),1);
        if(z==0){compare(bit(0,mode,reg,7,address),1);compare(bit(1,mode,reg,31,address),1);}
    }
}
static void exhaustive(void)
{
    const u32 address[]={VALUE,VALUE+1,0x187ffe,0xfe184100,0x1bc042,VALUE,VALUE,VALUE};
    for(unsigned op=0;op<65536;op++)for(unsigned fixture=0;fixture<8;fixture++){
        Case t=normal();append(&t,op);append(&t,0x0018);append(&t,0x4100);
        append(&t,0x0018);append(&t,0x4200);t.flags=op&31u;
        for(unsigned r=0;r<7;r++)t.a[r]=address[fixture];
        if(fixture==5)t.guard=9;
        if(fixture==6)t.guard=2;
        if(fixture==7){t.d[7]=0xffff8000u;t.memory_value=0x80000000u;}
        compare(t,-1);
    }
}
static void boundaries(void)
{
    const unsigned sizes[]={1,2,4};
    const u32 addresses[]={0,1,2,0x600,CN_PROGRAM_BYTES-4,CN_PROGRAM_BYTES-2,
        CN_PROGRAM_BYTES-1,CN_PROGRAM_BYTES,0x183ffe,0x184000,0x184001,0x184002,
        VALUE,0x187ffc,0x187ffe,0x187fff,0x188000,0x1bc042,0x190004,0x144000,
        0x1a4000,0xfe184100,0xfffffffeu};
    for(unsigned z=0;z<3;z++)for(unsigned a=0;a<sizeof(addresses)/sizeof(*addresses);a++){
        u32 addr=addresses[a];unsigned size=sizes[z];
        compare(move(size,7,1,0,1,addr,0),-1);
        compare(move(size,0,0,7,1,0,addr),-1);
        compare(move(size,7,1,7,1,addr,VALUE),-1);
        compare(move(size,7,1,7,1,VALUE,addr),-1);
        compare(cmp(size,7,1,0x12345678,addr),-1);
        if(z==0){compare(bit(0,7,1,31,addr),-1);compare(bit(1,7,1,31,addr),-1);}
        for(unsigned mode=2;mode<=6;mode++){
            Case t=move(size,mode,0,0,1,mode==6?0x7000:0,0);t.a[0]=addr;compare(t,-1);
            t=move(size,0,0,mode,1,0,mode==6?0x7000:0);t.a[1]=addr;compare(t,-1);
            t=cmp(size,mode,0,0x89abcdef,mode==6?0x7000:0);t.a[0]=addr;compare(t,-1);
            t=bit(0,mode,0,7,mode==6?0x7000:0);t.a[0]=addr;compare(t,-1);
        }
    }
    /* Reads precede writes even where byte lanes or longwords overlap. */
    for(unsigned z=0;z<3;z++)for(int delta=-4;delta<=4;delta++){
        Case t=move(sizes[z],7,1,7,1,VALUE,VALUE+(u32)delta);compare(t,-1);
        t=move(sizes[z],2,0,2,0,0,0);compare(t,-1);
    }
    /* Unsupported PC-relative, abs.W, auto-update and indexed stores must
     * retain the exact generic fault/commit behavior, including A7 aliases. */
    for(unsigned z=0;z<3;z++)for(unsigned sm=0;sm<8;sm++)for(unsigned sr=0;sr<8;sr++)
    for(unsigned dm=0;dm<8;dm++)for(unsigned dr=0;dr<8;dr++){
        u32 sv=sm==6?0x7000u:sm==5?0u:VALUE,dv=dm==6?0x7000u:dm==5?0u:VALUE;
        compare(move(sizes[z],sm,sr,dm,dr,sv,dv),-1);
    }
    const u32 indices[]={0,2,0xfffe,0xffff8000,0x80000000,0xffffffff};
    const unsigned disps[]={0,2,0x7f,0x80,0xfe,0xff};
    for(unsigned bank=0;bank<2;bank++)for(unsigned xr=0;xr<8;xr++)
    for(unsigned wide=0;wide<2;wide++)for(unsigned d=0;d<6;d++)for(unsigned v=0;v<6;v++){
        u16 ext=(u16)((bank<<15)|(xr<<12)|(wide<<11)|disps[d]);
        for(unsigned z=0;z<3;z++){
            Case t=move(sizes[z],6,0,0,xr,ext,0);
            if(bank)t.a[xr]=indices[v];else t.d[xr]=indices[v];compare(t,-1);
            t=cmp(sizes[z],6,0,0x80008080,ext);
            if(bank)t.a[xr]=indices[v];else t.d[xr]=indices[v];compare(t,-1);
        }
    }
}
static void flags_and_guards(void)
{
    const u32 values[]={0,1,0x7f,0x80,0xff,0x7fff,0x8000,0xffff,
        0x7fffffff,0x80000000,0xffffffff,0xa55a8080};
    const unsigned sizes[]={1,2,4};
    for(unsigned z=0;z<3;z++)for(unsigned f=0;f<32;f++)
    for(unsigned s=0;s<sizeof(values)/sizeof(*values);s++)for(unsigned d=0;d<sizeof(values)/sizeof(*values);d++){
        Case t=cmp(sizes[z],0,0,values[s],0);t.d[0]=values[d];t.flags=f;compare(t,1);
        t=move(sizes[z],0,0,0,1,0,0);t.d[0]=values[s];t.d[1]=values[d];t.flags=f;compare(t,1);
    }
    for(unsigned dynamic=0;dynamic<2;dynamic++)for(unsigned bitno=0;bitno<256;bitno++)
    for(unsigned f=0;f<32;f++){
        Case t=bit(dynamic,0,0,bitno,0);t.flags=f;t.d[0]=(bitno&1u)?0xa55a8080u:0;compare(t,1);
        t=bit(dynamic,7,1,bitno,VALUE+1);t.flags=f;compare(t,1);
    }
    const unsigned guards=26;
    for(unsigned g=1;g<=guards;g++)for(unsigned form=0;form<5;form++){
        Case t=form==0?move(4,7,1,7,1,VALUE,VALUE+4):form==1?move(4,7,4,1,7,VALUE,0):
            form==2?bit(0,7,1,31,VALUE):form==3?cmp(4,7,1,0x89abcdef,VALUE):move(4,3,0,4,0,0,0);
        t.guard=g;compare(t,g==24?-1:0);
    }
    for(unsigned mode=1;mode<=4;mode++){
        Case t=move(4,7,1,0,0,VALUE,0);t.mode=mode;compare(t,mode==2?1:0);
    }
    const unsigned edge_ops[]={0x303c,0x203c,0x33f9,0x23fc,0x207c,0x0839,0x0cb9};
    for(unsigned o=0;o<sizeof(edge_ops)/sizeof(*edge_ops);o++)for(unsigned tail=2;tail<=10;tail+=2){
        Case t=normal();append(&t,edge_ops[o]);append(&t,0x0018);append(&t,0x4100);
        append(&t,0x0018);append(&t,0x4200);t.pc=CN_PROGRAM_BYTES-tail;compare(t,-1);
    }
}
static void mixed(void)
{
    static const u16 programs[][24]={
        {0x203c,0x8000,0x0000,0x0c80,0x8000,0x0000,0x6702,0x7207,0x0800,31,0x6602,0x7409,0x4ef9,0x0018,0x4000},
        {0x2e7c,0x0018,0x7ff0,0x4eb9,0x000b,0x0100,0x4e71,0x4ef9,0x0018,0x4000},
        {0x23fc,0x1234,0x5678,0x0018,0x4100,0x2039,0x0018,0x4102,0x33fc,0x1234,0x001b,0xc042,0x4ef9,0x0018,0x4000},
        {0x203c,0x1234,0x5678,0x23c0,0x0018,0x7ffe,0x4ef9,0x0018,0x4000},
        {0x203c,0x1234,0x5678,0x20d8,0x2100,0x4ef9,0x0018,0x4000},
        {0x203c,0x1234,0x5678,0x46fc,0x2000,0x0c80,0x1234,0x5678,0x4ef9,0x0018,0x4000},
        {0x0800,7,0x203c,0x1234,0x5678,0x4ef9,0x0018,0x4000}
    };
    const unsigned length[]={15,10,15,9,9,11,8};
    for(unsigned p=0;p<sizeof(programs)/sizeof(*programs);p++)for(int budget=0;budget<=512;budget++){
        Case t=normal();for(unsigned i=0;i<length[p];i++)append(&t,programs[p][i]);
        t.budget=budget;t.debt=budget%17==0?7:0;
        if(p==5)t.guard=2;
        compare(t,-1);
    }
    /* A data prefix reaches an existing wrapper, whose expected live return
     * slot preserves the original body's first refusal. */
    Case t=move(4,0,0,0,1,0,0);append(&t,0x4ef9);append(&t,0);append(&t,0x313c);
    t.memory_address=t.a[7];t.memory_value=0x317a;t.budget=18;
    if(compare(t,2)!=2 || board_native_sprite_driver_instructions!=1)
        fail("data/control burst bypassed original native priority");
}
int main(int argc,char **argv)
{
    const char *path=argc>1?argv[1]:"data/regions/maincpu.bin";
    FILE *f=fopen(path,"rb");
    if(!f || fread(test_rom,1,sizeof(test_rom),f)!=sizeof(test_rom) || fgetc(f)!=EOF)
        fail("original ROM unavailable");
    fclose(f);
    memcpy(original_tail,test_rom+CN_PROGRAM_BYTES-sizeof(original_tail),sizeof(original_tail));
    activity();
    if(argc<3 || strcmp(argv[2],"--red")){
        exhaustive();boundaries();flags_and_guards();mixed();
    }
    printf("Hot data: %u frozen-state cases; %u active; %llu retired; %u activity failures\n",
        cases,active,retired,activity_failures);
    return activity_failures!=0;
}
