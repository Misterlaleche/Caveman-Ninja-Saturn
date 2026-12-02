/* The frozen R14 core is an independent oracle for the original byte-copy
 * routine. Renderer invalidation generations are part of the full state.
 * Missing native activity must fail separately from any semantic mismatch. */
#include "../src/board.c"
#include <stdio.h>
#include <stdlib.h>
extern int oracle_m68k_execute(M68kCpu *,int);
#ifndef CN_NATIVE_PALETTE_COPY_IMPL
#define native_palette_copy_iterations 0u
#endif
enum { ENTRY=0x59a, RETURN_PC=0xb0000 };
static u8 image[CN_PROGRAM_BYTES],signature[22];
typedef struct {
    u32 pc,src,dst,count,epoch,generation;
    unsigned flags,pattern,last_byte,guard,mutation,gate,line,next_budget;
    int budget,debt;
} CopyCase;
typedef struct {
    M68kCpu cpu;Board board;BoardDevices devices;
    BoardMapGenerations maps;BoardPaletteGenerations palette;
    unsigned events,event_hash;
} State;
static State expected,actual;
static unsigned cases,active,activity_failures,events,event_hash,in_oracle,nested;
static unsigned long long iterations;
static void fail(const char *message){fprintf(stderr,"FAIL %s\n",message);exit(1);}
static void event(unsigned value){++events;event_hash=(event_hash^value)*16777619u;}
static void instruction_event(M68kCpu *c,u32 pc){event(pc);event(c->sr);}
static void pc_event(M68kCpu *c,u32 pc){(void)c;event(pc);}
static void fc_event(M68kCpu *c,unsigned fc){(void)c;event(fc);}
static int wait_event(M68kCpu *c,u32 a,M68kSize z,bool w)
{(void)c;event(a);event((unsigned)z|(w?256u:0u));return 1;}
static u8 r8(M68kCpu *c,u32 a){event(a);return read_byte(c,a);}
static u16 r16(M68kCpu *c,u32 a){event(a);return read_word(c,a);}
static u32 r32(M68kCpu *c,u32 a){event(a);return read_long(c,a);}
static void w8(M68kCpu *c,u32 a,u8 v){event(a);event(v);write_byte(c,a,v);}
static void w16(M68kCpu *c,u32 a,u16 v){event(a);event(v);write_short(c,a,v);}
static void w32(M68kCpu *c,u32 a,u32 v){event(a);event(v);write_long(c,a,v);}
static int ack_event(M68kCpu *c,int level){event((unsigned)level);return interrupt_ack(c,level);}
static void reset_event(M68kCpu *c){event(c->pc);}
static int tas_event(M68kCpu *c){event(c->pc);return 1;}
static int illegal_event(M68kCpu *c,int op){event(c->pc);event((unsigned)op);return 0;}
static void shorten_event(M68kCpu *c,u32 pc){event(pc);m68k_end_timeslice(c);}
static void nested_event(M68kCpu *c,u32 pc)
{
    event(pc);if(nested)return;
    ++nested;c->instr_hook_cb=0;
    if(in_oracle)oracle_m68k_execute(c,1);else board_execute_cycles(1);
    c->instr_hook_cb=nested_event;--nested;
}
static u8 fault_read(M68kCpu *c,u32 a)
{event(a);m68k_raise_bus_error(c);return 0;}
static void fault_write(M68kCpu *c,u32 a,u8 v)
{event(a);event(v);m68k_raise_bus_error(c);}
static void guard(unsigned n)
{
    switch(n){
    case 1:cpu.sr|=0x8000;break;
    case 2:cpu.sr&=(u16)~0x700u;cpu.irq_level=5;break;
    case 3:cpu.nmi_pending=true;break;
    case 4:cpu.trace_pending=true;break;
    case 5:cpu.stopped=true;break;
    case 6:cpu.model=M68K_MODEL_68010;break;
    case 7:cpu.instr_hook_cb=instruction_event;break;
    case 8:cpu.pc_changed_cb=pc_event;break;
    case 9:cpu.fc_cb=fc_event;break;
    case 10:cpu.wait_bus=wait_event;break;
    case 11:cpu.read8_cb=r8;break;
    case 12:cpu.read16_cb=r16;break;
    case 13:cpu.read32_cb=r32;break;
    case 14:cpu.write8_cb=w8;break;
    case 15:cpu.write16_cb=w16;break;
    case 16:cpu.write32_cb=w32;break;
    case 17:cpu.int_ack=ack_event;break;
    case 18:cpu.reset_cb=reset_event;break;
    case 19:cpu.tas_cb=tas_event;break;
    case 20:cpu.illg_cb=illegal_event;break;
    case 21:cpu.operand_program_space=true;break;
    case 22:cpu.fault_bus_word_valid=true;break;
    case 23:cpu.instr_hook_cb=shorten_event;break;
    case 24:cpu.instr_hook_cb=nested_event;break;
    case 25:cpu.read8_cb=fault_read;break;
    case 26:cpu.write8_cb=fault_write;break;
    }
}
static void put32(unsigned address,u32 value)
{for(unsigned i=0;i<4;i++)image[address+i]=(u8)(value>>(24-8*i));}
static CopyCase normal(void)
{
    return (CopyCase){.pc=ENTRY,.src=0x184100,.dst=0x19c400,.count=0xa55a0007,
        .epoch=123,.generation=45,.flags=31,.last_byte=0x80,.budget=97};
}
static void capture(State *out)
{
    memset(out,0,sizeof(*out));out->cpu=cpu;
    memset(out->cpu.fault_trap,0,sizeof(out->cpu.fault_trap));
    out->board=board;board_get_devices(&out->devices);
    out->maps=board_map_generations;out->palette=board_palette_generations;
    out->events=events;out->event_hash=event_hash;
}
static unsigned run(CopyCase t,int native,State *out)
{
    memcpy(image+ENTRY,signature,sizeof(signature));
    if(t.mutation)image[ENTRY+t.mutation-1u]^=1u;
    board_map_generations=(BoardMapGenerations){.epoch=99};
    board_palette_generations=(BoardPaletteGenerations){.epoch=88};
    board_reset(image,CN_DEFAULT_DIP);board_set_fast_polls(0);
    board_set_native_blocks(native && t.gate!=1);
    if(t.gate==2)board_set_native_routines(0);
    if(t.gate==3)board_set_native_kernels(0);
    if(t.gate==4)board_set_native_functions(0);
    if(t.gate==5)board_set_native_bodies(0);
    if(t.gate==6)board_set_slice_exec(0);
    if(t.gate==7)board_set_rom_bus(0);
    for(unsigned i=0;i<8192;i++)board.ram[i]=(u16)(0x6d3au+i*193u);
    for(unsigned i=0;i<4096;i++)board.pal[i]=(u16)(t.pattern==1?0:t.pattern==2?0xffff:0xa55a);
    for(unsigned i=0;i<8;i++){
        cpu.d_regs[i].l=0x12345678u+i*0x12345u;
        cpu.a_regs[i].l=0x185000u+i*128u;
    }
    if(t.src-0x184000u<=0x4000u-6u){
        for(unsigned i=0;i<6;i++){
            unsigned v=t.pattern==1?0:t.pattern==2?255:(i*53u+1u)&255u;
            if(i==5)v=t.last_byte;
            write_byte(&cpu,t.src+i,(u8)v);
        }
        if(t.pattern>=3 && t.dst-0x19c000u<=0x2000u-8u){
            static const unsigned index[]={0,0,1,2,3,3,4,5};
            for(unsigned i=0;i<8;i++){
                unsigned v=read_byte(&cpu,t.src+index[i]);
                if(t.pattern>=4 && i==t.pattern-4u)v^=1u;
                write_byte(&cpu,t.dst+i,(u8)v);
            }
        }
    }
    cpu.a_regs[0].l=t.dst;cpu.a_regs[1].l=t.src;cpu.d_regs[0].l=t.count;
    cpu.a_regs[7].l=0x187ff0;write_long(&cpu,0x187ff0,RETURN_PC);
    cpu.ssp=0x187ff0;cpu.usp=0x187e00;
    cpu.pc=t.pc;cpu.ppc=0x123456;cpu.ir=0xa55a;cpu.sr=(u16)(0x2700u|t.flags);
    cpu.fault_pc=0xdeadface;cpu.fault_pc_valid=true;cpu.fault_address=0xabcdef;
    cpu.fault_ir=0x1234;cpu.fault_ssw=0x5678;cpu.fault_bus_word=0x9abc;
    cpu.exception_thrown=7;cpu.in_address_error=true;cpu.in_bus_error=true;
    cpu.fault_program_access=true;cpu.fault_valid=true;cpu.group0_fault=true;
    cpu.memory_callback_state=2;cpu.target_cycles=0;cpu.cycles_remaining=t.debt;
    board_palette_generations=(BoardPaletteGenerations){.epoch=t.epoch,.word=t.generation};
    board_begin_scanline(8);
    if(t.line){cpu.sr&=(u16)~0x700u;raster_line=(u8)t.line;irq_control=0;}
    events=0;event_hash=2166136261u;nested=0;in_oracle=!native;guard(t.guard);
    unsigned before=native_palette_copy_iterations;
    if(native)board_execute_cycles(t.budget);else oracle_m68k_execute(&cpu,t.budget);
    if(t.line){
        board_begin_scanline(t.line);
        if(native)board_execute_cycles((int)t.next_budget);else oracle_m68k_execute(&cpu,(int)t.next_budget);
    }
    capture(out);return native_palette_copy_iterations-before;
}
static unsigned compare(CopyCase t,int activity)
{
    run(t,0,&expected);unsigned n=run(t,1,&actual);++cases;
    if(memcmp(&expected,&actual,sizeof(expected))){
        fprintf(stderr,"case%u entry%x src%x dst%x count%x budget%d debt%d flags%x pattern%u last%x guard%u sig%u gate%u line%u activity%u\n",
            cases,t.pc,t.src,t.dst,t.count,t.budget,t.debt,t.flags,t.pattern,t.last_byte,t.guard,t.mutation,t.gate,t.line,n);
        fprintf(stderr,"PC%x/%x PPC%x/%x IR%x/%x SR%x/%x debt%d/%d fault%x/%x valid%u/%u palette %u:%u/%u:%u\n",
            expected.cpu.pc,actual.cpu.pc,expected.cpu.ppc,actual.cpu.ppc,expected.cpu.ir,actual.cpu.ir,
            expected.cpu.sr,actual.cpu.sr,expected.cpu.cycles_remaining,actual.cpu.cycles_remaining,
            expected.cpu.fault_pc,actual.cpu.fault_pc,expected.cpu.fault_pc_valid,actual.cpu.fault_pc_valid,
            expected.palette.epoch,expected.palette.word,actual.palette.epoch,actual.palette.word);
        const u8 *a=(const u8*)&expected,*b=(const u8*)&actual;
        for(size_t i=0;i<sizeof(expected);i++)if(a[i]!=b[i]){
            fprintf(stderr,"first difference %zu %02x/%02x\n",i,a[i],b[i]);break;
        }
        fail("palette copy differs from frozen core");
    }
    if(activity>=0 && !!n!=!!activity){
        if(activity_failures<8)fprintf(stderr,"FAIL required palette activity budget%d expected%d actual%u\n",t.budget,activity,n);
        ++activity_failures;
    }
    active+=n!=0;iterations+=n;return n;
}
static void activity_and_budgets(void)
{
    const unsigned counts[]={0,1,7,127,65535};
    for(unsigned c=0;c<5;c++)for(unsigned odd=0;odd<4;odd++)for(int budget=0;budget<=752;budget++){
        CopyCase t=normal();t.count=0xa55a0000u|counts[c];t.src+=odd&1u;t.dst+=(odd>>1)&1u;
        t.budget=budget;t.flags=(budget+odd)&31u;
        compare(t,CN_NATIVE_BLOCKS && budget>96);
    }
}
static void details(void)
{
    const int budgets[]={0,1,12,13,84,85,96,97,105,106,107,109,110,111,752};
    const int debts[]={-753,-752,-111,-110,-106,-97,-96,-1,0};
    for(unsigned d=0;d<sizeof(debts)/sizeof(*debts);d++)for(unsigned b=0;b<sizeof(budgets)/sizeof(*budgets);b++){
        CopyCase t=normal();t.debt=debts[d];t.budget=budgets[b];compare(t,-1);
    }
    for(unsigned flags=0;flags<32;flags++)for(unsigned last=0;last<256;last++){
        CopyCase t=normal();t.flags=flags;t.last_byte=last;compare(t,CN_NATIVE_BLOCKS);
    }
    const u32 epochs[]={0,1,0xfffffffe,0xffffffff};
    for(unsigned e=0;e<4;e++)for(unsigned delta=0;delta<=9;delta++)for(unsigned pattern=0;pattern<12;pattern++)
    for(unsigned odd=0;odd<4;odd++){
        CopyCase t=normal();t.epoch=epochs[e];t.generation=0xffffffffu-delta;
        t.pattern=pattern;t.src+=odd&1u;t.dst+=(odd>>1)&1u;
        t.last_byte=pattern==1?0:pattern==2?255:0x80;compare(t,CN_NATIVE_BLOCKS);
    }
    const u32 sources[]={0,0x6fa00,0x183fff,0x184000,0x184001,0x187ff8,0x187ff9,
        0x187ffa,0x187ffb,0x188000,0x19c400,0x1bc000,0x190000,0x01184100,0xfffffffe};
    const u32 destinations[]={0,0x184100,0x19bfff,0x19c000,0x19c001,0x19dff6,0x19dff7,
        0x19dff8,0x19dff9,0x19e000,0x1a4000,0x1bc000,0x190000,0x0119c400,0xfffffffe};
    for(unsigned s=0;s<15;s++)for(unsigned d=0;d<15;d++)for(unsigned b=0;b<sizeof(budgets)/sizeof(*budgets);b++){
        CopyCase t=normal();t.src=sources[s];t.dst=destinations[d];t.budget=budgets[b];
        compare(t,-1);
    }
    for(unsigned guard=1;guard<=26;guard++){
        CopyCase t=normal();t.guard=guard;compare(t,guard==24?-1:0);
    }
    for(unsigned byte=0;byte<sizeof(signature);byte++){
        CopyCase t=normal();t.mutation=byte+1u;compare(t,0);
    }
    for(unsigned gate=0;gate<=7;gate++){
        CopyCase t=normal();t.gate=gate;compare(t,CN_NATIVE_BLOCKS && gate!=1);
    }
    /* No single partial instruction or extension word is a new entry. */
    for(unsigned pc=0x598;pc<=0x5b0;pc++){
        CopyCase t=normal();t.pc=pc;t.budget=1;compare(t,0);
        t.pc|=0x1000000u;compare(t,0);
    }
    for(unsigned line=0;line<2;line++)for(int budget=0;budget<=220;budget++){
        CopyCase t=normal();t.budget=budget;t.line=line?248u:9u;t.next_budget=61;compare(t,-1);
    }
}
int main(int argc,char **argv)
{
    const char *path=argc>1?argv[1]:"data/regions/maincpu.bin";
    FILE *f=fopen(path,"rb");
    if(!f || fread(image,1,sizeof(image),f)!=sizeof(image) || fgetc(f)!=EOF)fail("original ROM unavailable");
    fclose(f);memcpy(signature,image+ENTRY,sizeof(signature));
    for(unsigned vector=1;vector<64;vector++)put32(vector*4,RETURN_PC);
    image[RETURN_PC]=0x60;image[RETURN_PC+1]=0xfe;
    activity_and_budgets();
    if(argc<3 || strcmp(argv[2],"--red"))details();
    printf("Palette copy: %u frozen complete-state cases; %u active; %llu native iterations; %u activity failures\n",
        cases,active,iterations,activity_failures);
    return activity_failures!=0;
}
