/* Focused event-prefix edges. Production sources are included unchanged.
 * Complete state uses the frozen R14 core and the existing per-line runner.
 * Stage generation chunking has a separate current-per-line reference: that
 * existing native API intentionally batches notifications, unlike the core. */
#define main inherited_idle_edge_tests
#include "test_idle_spans.c"
#undef main

extern int oracle_m68k_execute(M68kCpu *,int);
typedef struct {
    State state;
    BoardPaletteGenerations palette;
    unsigned trust;
} EdgeState;
enum {
    EDGE_STOP,EDGE_HBLANK,EDGE_BANK,EDGE_ODD_READ,EDGE_ODD_RETURN,
    EDGE_ILLEGAL,EDGE_RASTER,EDGE_STAGE_FILL,EDGE_STAGE_COPY
};
typedef struct {
    unsigned pc,line,debt,raster,control,mask,prior_trust,suffix;
    unsigned bank,latch,post_lines,guard,initial_stage;
    int expected_span,expected_hblank;
} EdgeCase;
static EdgeState edge_expected,edge_old,edge_new;
static unsigned edge_cases,edge_triples,edge_stage_pairs,edge_progress;
static unsigned edge_native_protection,edge_first_refusals,edge_boundary_checks;
static unsigned edge_bank_port;

static void edge_word(unsigned address,unsigned value)
{rom_image[address]=(u8)(value>>8);rom_image[address+1]=(u8)value;}
static void edge_long(unsigned address,unsigned value)
{edge_word(address,value>>16);edge_word(address+2,value);}
static void edge_emit(unsigned *pc,const unsigned short *words,unsigned count)
{for(unsigned i=0;i<count;i++,*pc+=2)edge_word(*pc,words[i]);}
#define EDGE_EMIT(...) do {const unsigned short w[]={__VA_ARGS__};edge_emit(&p,w,sizeof(w)/sizeof(*w));} while(0)
static void edge_program(unsigned suffix,unsigned raster)
{
    unsigned p=0x80000;
    if(suffix==EDGE_HBLANK || suffix==EDGE_RASTER){
        if(suffix==EDGE_RASTER){
            EDGE_EMIT(0x33fc,raster,0x0019,0x0002);
            EDGE_EMIT(0x33fc,0x0000,0x0019,0x0000);
        }
        EDGE_EMIT(0x3039,0x0019,0x0006,0x3080);
    }else if(suffix==EDGE_BANK){
        EDGE_EMIT(0x3039,0x001b,0xc000u+edge_bank_port,0x3080);
    }else if(suffix==EDGE_ODD_READ){
        EDGE_EMIT(0x3039,0x0018,0x4001);
    }else if(suffix==EDGE_ILLEGAL){
        EDGE_EMIT(0x4afc);
    }else if(suffix==EDGE_STAGE_FILL){
        EDGE_EMIT(0x41f9,0x0014,0x4000,0x7260,0x203c,0x1234,0x5678);
        EDGE_EMIT(0x4ef9,0x0000,0x0446);
    }else if(suffix==EDGE_STAGE_COPY){
        EDGE_EMIT(0x41f9,0x0009,0x0000,0x43f9,0x0014,0x4000,0x7260);
        EDGE_EMIT(0x4ef9,0x0000,0x044e);
    }
    EDGE_EMIT(0x4e72,0x2700);
    p=0x80400;EDGE_EMIT(0x4e72,0x2700);
    p=0x80410;
    EDGE_EMIT(0x3c39,0x0019,0x0004,0x33fc,0x0000,0x0019,0x0004);
    EDGE_EMIT(0x5279,0x0018,0x4020,0x4e73);
    for(unsigned v=2;v<=11;v++)edge_long(v*4,0x80400);
    for(unsigned v=27;v<=29;v++)edge_long(v*4,0x80410);
}
#undef EDGE_EMIT

static void edge_setup(EdgeCase t)
{
    edge_program(t.suffix,t.line+2);
    Case base={.pc=t.pc,.debt=t.debt,.raster=t.raster,.control=t.control,
               .mask=t.mask,.flags=17,.count=65535};
    setup(base);
    board_palette_generations=(BoardPaletteGenerations){.epoch=321};
    native_slice_callbacks_trusted=(unsigned char)t.prior_trust;
    cpu.a_regs[0].l=0x184100;cpu.a_regs[1].l=0x1a47f8;
    write_long(&cpu,cpu.a_regs[7].l,t.suffix==EDGE_ODD_RETURN?0x80001:0x80000);
    write_long(&cpu,cpu.a_regs[7].l+4,0x80400);
    board.ram[0x100/2]=0xaaaa;
    protection_bank=(unsigned char)t.bank;
    for(unsigned i=0;i<128;i++){
        protection_ram[0][i]=(u16)(0x1357u+i*17u);
        protection_ram[1][i]=(u16)(0xace0u-i*23u);
    }
    xor_value=0x8241;nand_value=0x1080;latch_valid=0;
    if(t.latch){
        latch_valid=1;latch_address=t.latch==3?0x40:0x5f4;
        latch_data=t.latch==1?0x52:0x62;
    }
    if(t.pc==0x1164){
        latch_address=t.latch==3?0x40:0x1c8;
        latch_data=t.latch==1?0:8;
    }
    if(t.initial_stage){
        cpu.d_regs[0].l=0x12345678;cpu.d_regs[1].l=96;
        cpu.a_regs[0].l=t.pc==0x446?0x144000:0x90000;
        cpu.a_regs[1].l=0x144000;
    }
    if(t.guard==1){cpu.instr_hook_cb=observer;native_slice_callbacks_trusted=1;}
    if(t.guard==2)native_signature_valid[CN_NATIVE_SPRITE_CLEAR]=0;
    if(t.guard==3)cpu.a_regs[1].l=0x1a47f9;
    if(t.guard==4)cpu.fault_bus_word_valid=true;
    if(t.guard==5)cpu.a_regs[1].l=0x1a4000;
    cpu.target_cycles=(int)(t.line*CN_CYCLES_PER_LINE);
    board_begin_scanline(t.line);
}

static void edge_save(EdgeState *out)
{
    memset(out,0,sizeof(*out));out->state.cpu=cpu;
    memset(out->state.cpu.fault_trap,0,sizeof(out->state.cpu.fault_trap));
    out->state.board=board;board_get_devices(&out->state.devices);
    out->state.generations=board_map_generations;
    out->state.events=events;out->state.hash=event_hash;
    out->palette=board_palette_generations;out->trust=native_slice_callbacks_trusted;
}
static void edge_reference(EdgeCase t,unsigned span,int frozen,EdgeState *out)
{
    edge_setup(t);
    for(unsigned i=0;i<span+t.post_lines;i++){
        if(i)board_begin_scanline(t.line+i);
        if(frozen)oracle_m68k_execute(&cpu,CN_CYCLES_PER_LINE);
        else board_execute_cycles(CN_CYCLES_PER_LINE);
    }
    edge_save(out);
}
static void edge_equal(const EdgeState *a,const EdgeState *b,EdgeCase t,const char *which)
{
    if(!memcmp(a,b,sizeof(*a)))return;
    fprintf(stderr,"edge=%u %s pc=%x line=%u debt=%u suffix=%u bank=%u latch=%u trust=%u guard=%u\n",
        edge_cases,which,t.pc,t.line,t.debt,t.suffix,t.bank,t.latch,t.prior_trust,t.guard);
    const u8 *x=(const u8 *)a,*y=(const u8 *)b;
    for(unsigned i=0;i<sizeof(*a);i++)if(x[i]!=y[i]){
        fprintf(stderr,"first byte=%u %02x/%02x CPU=%zu Board=%zu Devices=%zu Generations=%zu\n",
            i,x[i],y[i],sizeof(M68kCpu),offsetof(State,board),offsetof(State,devices),offsetof(State,generations));break;
    }
    fprintf(stderr,"PC=%x/%x SR=%x/%x PPC=%x/%x IR=%x/%x target=%d/%d remain=%d/%d fault=%x/%x\n",
        a->state.cpu.pc,b->state.cpu.pc,a->state.cpu.sr,b->state.cpu.sr,
        a->state.cpu.ppc,b->state.cpu.ppc,a->state.cpu.ir,b->state.cpu.ir,
        a->state.cpu.target_cycles,b->state.cpu.target_cycles,
        a->state.cpu.cycles_remaining,b->state.cpu.cycles_remaining,
        a->state.cpu.fault_pc,b->state.cpu.fault_pc);
    fail("event-prefix complete-state edge");
}
static void edge_compare(EdgeCase t,int stage_pair)
{
    ++edge_cases;edge_setup(t);
    unsigned span=native_event_scanlines(t.line);
    unsigned native_objects=board_native_objects_instructions;
    if(t.expected_span>=0 && span!=(unsigned)t.expected_span){
        fprintf(stderr,"edge=%u expected span=%d actual=%u pc=%x line=%u debt=%u suffix=%u\n",
            edge_cases,t.expected_span,span,t.pc,t.line,t.debt,t.suffix);
        fail("event-prefix admission/rebase activity");
    }
    if(span)++edge_progress;else ++edge_first_refusals;
    if(t.pc==0x3bc06 && span){
        if(!native_objects)fail("protection fixture did not retire native object work");
        ++edge_native_protection;
    }
    for(unsigned i=0;i<t.post_lines;i++){
        board_begin_scanline(t.line+span+i);board_execute_cycles(CN_CYCLES_PER_LINE);
    }
    edge_save(&edge_new);
    edge_reference(t,span,0,&edge_old);edge_equal(&edge_old,&edge_new,t,"current per-line");
    if(stage_pair)++edge_stage_pairs;
    else{
        edge_reference(t,span,1,&edge_expected);edge_equal(&edge_expected,&edge_old,t,"frozen/current");
        edge_equal(&edge_expected,&edge_new,t,"frozen/candidate");++edge_triples;
    }
    if(t.expected_hblank>=0){
        if((edge_new.state.board.ram[0x100/2]&1u)!=(unsigned)t.expected_hblank)
            fail("explicit HBlank511/512 boundary");
        ++edge_boundary_checks;
    }
    if(t.pc==0x3bc06 && span && t.suffix!=EDGE_BANK && edge_new.state.devices.bank!=t.bank)
        fail("native protection lookup changed selected bank");
    if(t.suffix==EDGE_BANK && span && edge_new.state.devices.bank!=(t.bank^1u))
        fail("generic bank-toggle suffix did not run exactly once");
}

int main(void)
{
    FILE *f=fopen("data/regions/maincpu.bin","rb");
    if(!f || fread(rom_image,1,sizeof(rom_image),f)!=sizeof(rom_image) || fgetc(f)!=EOF)
        fail("original ROM unavailable");
    fclose(f);
    for(unsigned i=0;i<1024;i++)if(deco104_ports[i].source==0x66){edge_bank_port=(i*2u)^0x2a4u;break;}
    if(deco104_ports[(edge_bank_port^0x2a4u)>>1].source!=0x66)fail("bank-toggle port unavailable");

    /* The final original clear iteration consumes58 cycles and RTS16; the
     * absolute-word EA charges12 before the status read: debt425/426 ->511/512. */
    for(unsigned debt=423;debt<=429;debt++){
        EdgeCase t={.pc=0x484,.line=100,.debt=debt,.raster=121,.mask=7,
            .suffix=EDGE_HBLANK,.expected_span=1,.expected_hblank=debt>=426};
        edge_compare(t,0);
    }
    const unsigned lines[]={0,5,7,8,9,120,121,122,245,247,248,272,273};
    const unsigned debts[]={0,1,23,58,511,512,751,752};
    for(unsigned l=0;l<sizeof(lines)/sizeof(*lines);l++)for(unsigned d=0;d<8;d++)
        for(unsigned s=0;s<=EDGE_RASTER;s++){
            EdgeCase t={.pc=0x484,.line=lines[l],.debt=debts[d],.raster=121,.mask=7,
                .suffix=s,.prior_trust=(d&1)?1u:0u,.expected_span=-1,.expected_hblank=-1};
            edge_compare(t,0);
        }
    for(unsigned bank=0;bank<2;bank++)for(unsigned latch=0;latch<4;latch++)
        for(unsigned l=0;l<3;l++)for(unsigned debt=0;debt<=752;debt+=188){
            EdgeCase t={.pc=0x3bc06,.line=l==0?5u:l==1?100u:248u,.debt=debt,
                .raster=121,.mask=7,.bank=bank,.latch=latch,.suffix=latch==1?EDGE_BANK:EDGE_STOP,
                .prior_trust=bank?255u:0u,.expected_span=-1,.expected_hblank=-1};
            edge_compare(t,0);
        }
    for(unsigned l=0;l<3;l++)for(unsigned latch=0;latch<4;latch++){
        EdgeCase t={.pc=0x1164,.line=l==0?5u:l==1?100u:248u,.debt=23,
            .raster=121,.mask=7,.bank=l&1u,.latch=latch,.suffix=EDGE_STOP,
            .expected_span=-1,.expected_hblank=-1};edge_compare(t,0);
    }
    for(unsigned pc=0;pc<2;pc++)for(unsigned trust=0;trust<2;trust++){
        EdgeCase t={.pc=pc?0x44e:0x446,.line=100,.debt=17,.raster=121,.mask=7,
            .prior_trust=trust,.initial_stage=1,.suffix=EDGE_STOP,
            .expected_span=0,.expected_hblank=-1};edge_compare(t,0);
        t.pc=0x484;t.initial_stage=0;t.suffix=pc?EDGE_STAGE_COPY:EDGE_STAGE_FILL;
        t.expected_span=1;edge_compare(t,1);
    }
    for(unsigned guard=1;guard<=4;guard++){
        EdgeCase t={.pc=0x484,.line=100,.debt=17,.raster=121,.mask=7,.guard=guard,
            .prior_trust=1,.suffix=EDGE_STOP,.expected_span=0,.expected_hblank=-1};edge_compare(t,0);
    }
    /* Cross an event with native work, then execute its first ordinary line. */
    for(unsigned l=0;l<3;l++)for(unsigned debt=0;debt<=752;debt+=94){
        EdgeCase t={.pc=0x484,.line=l==0?5u:l==1?119u:245u,.debt=debt,
            .raster=121,.mask=0,.guard=5,.suffix=EDGE_HBLANK,.post_lines=1,
            .expected_span=l==1?2:3,.expected_hblank=-1};edge_compare(t,0);
    }
    printf("Native event-span edges: %u cases; %u complete frozen/current/candidate triples; %u exact stage-generation pairs; %u progressed; %u first refusals; %u native protection cases; %u explicit HBlank boundaries\n",
        edge_cases,edge_triples,edge_stage_pairs,edge_progress,edge_first_refusals,
        edge_native_protection,edge_boundary_checks);
    if(!edge_native_protection || edge_stage_pairs!=4 || edge_boundary_checks!=7)
        fail("edge activity coverage incomplete");
    return 0;
}
