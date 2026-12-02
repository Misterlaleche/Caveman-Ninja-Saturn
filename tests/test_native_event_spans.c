/* Full frame states against both a frozen core and the original line loop.
 * The activity assertion counts existing public slices, not a new product
 * counter or an instruction observer that would disable native execution. */
#define main previous_idle_span_tests
#include "test_idle_spans.c"
#undef main

extern int oracle_m68k_execute(M68kCpu *,int);
typedef struct {
    State state;
    BoardPaletteGenerations palette;
    unsigned trust;
} EventState;
static EventState event_oracle,event_old,event_new;
static unsigned event_cases,activity_misses,event_reductions,scene;
static unsigned long long slices_before,slices_after;
static u8 saved_vectors[8],saved_program[0x300];

static void rom_word(unsigned address,unsigned value)
{rom_image[address]=(u8)(value>>8);rom_image[address+1]=(u8)value;}
static void rom_long(unsigned address,unsigned value)
{rom_word(address,value>>16);rom_word(address+2,value);}
static void emit_words(unsigned *pc,const unsigned short *words,unsigned count)
{for(unsigned i=0;i<count;i++,*pc+=2)rom_word(*pc,words[i]);}
#define EMIT(...) do {const unsigned short words[]={__VA_ARGS__};emit_words(&p,words,sizeof(words)/sizeof(*words));} while(0)
static void program_scene(unsigned which)
{
    scene=which;
    /* Each loop calls the unchanged original clear. The suffix deliberately
     * forces refusal before beam/protection reads or raster-controller writes. */
    unsigned p=0x80000u;
    if(which==1){
        EMIT(0x3039,0x0019,0x0006);             /* MOVE.W status,D0 */
        EMIT(0x30c0);                           /* MOVE.W D0,(A0)+ */
    }else if(which==2){
        EMIT(0x33fc,0x0020,0x0019,0x0002);     /* raster line32 */
        EMIT(0x33fc,0x0000,0x0019,0x0000);     /* unmask level4 */
        EMIT(0x3039,0x0019,0x0006,0x30c0);
    }else if(which==3){
        EMIT(0x3039,0x001b,0xc1c8,0x30c0);     /* protection/vblank */
    }
    EMIT(0x43f9,0x001a,0x4000);                /* LEA sprites,A1 */
    EMIT(0x4eb9,0x0000,0x0484);                /* original clear */
    EMIT(0x4ef9,0x0008,0x0000);                /* JMP loop */
    p=0x80200u;
    EMIT(0x3c39,0x0019,0x0004);                /* raster acknowledge */
    EMIT(0x33fc,0x0000,0x0019,0x0004);         /* vblank acknowledge */
    EMIT(0x5279,0x0018,0x4020);                /* ADDQ.W #1,IRQ count */
    EMIT(0x4e73);                              /* RTE */
    for(unsigned v=27;v<=29;v++)rom_long(v*4u,0x80200u);
}
#undef EMIT

static void frozen_frame(unsigned short pad,unsigned short system)
{
    board.pad=pad;board.system=system;board.sound_count=0;
    cpu.target_cycles=0;
    for(unsigned line=0;line<CN_LINES;line++){
        board_begin_scanline(line);
        oracle_m68k_execute(&cpu,CN_CYCLES_PER_LINE);
    }
    line_active=0;++board.ticks;
}
static unsigned event_run(Case t,unsigned route,EventState *out)
{
    board_palette_generations=(BoardPaletteGenerations){.epoch=321};
    setup(t);
    cpu.a_regs[0].l=0x184100u;cpu.a_regs[1].l=0x1a4000u;
    write_long(&cpu,cpu.a_regs[7].l,0x80000u);
    if(t.guard==24){cpu.instr_hook_cb=observer;native_slice_callbacks_trusted=1;}
    if(t.guard==25)board_set_native_blocks(0);
    if(t.guard==26)board_set_native_bodies(0);
    if(t.guard==27)board_set_rom_bus(0);
    events=0;event_hash=2166136261u;
    if(route==0)frozen_frame(0xff7fu,0xfff7u);
    else if(route==1)original_step(0xff7fu,0xfff7u);
    else board_step(0xff7fu,0xfff7u);
    memset(out,0,sizeof(*out));out->state.cpu=cpu;
    memset(out->state.cpu.fault_trap,0,sizeof(out->state.cpu.fault_trap));
    out->state.board=board;board_get_devices(&out->state.devices);
    out->state.generations=board_map_generations;
    out->state.events=events;out->state.hash=event_hash;
    out->palette=board_palette_generations;
    out->trust=native_slice_callbacks_trusted;
    return board_slice_executions;
}
static void event_compare(Case t,int require_activity)
{
    event_run(t,0,&event_oracle);
    unsigned old=event_run(t,1,&event_old),now=event_run(t,2,&event_new);
    ++event_cases;slices_before+=old;slices_after+=now;
    if(memcmp(&event_oracle,&event_old,sizeof(event_old)) ||
       memcmp(&event_oracle,&event_new,sizeof(event_new))){
        const EventState *other=memcmp(&event_oracle,&event_old,sizeof(event_old))?&event_old:&event_new;
        fprintf(stderr,"event case=%u scene=%u pc=%x debt=%u raster=%u control=%u guard=%u mask=%u extreme=%d old/new slices=%u/%u\n",
          event_cases,scene,t.pc,t.debt,t.raster,t.control,t.guard,t.mask,t.extreme,old,now);
        fprintf(stderr,"PC=%x/%x PPC=%x/%x IR=%x/%x SR=%x/%x remaining=%d/%d target=%d/%d fault=%x/%x valid=%u/%u\n",
          event_oracle.state.cpu.pc,other->state.cpu.pc,event_oracle.state.cpu.ppc,other->state.cpu.ppc,
          event_oracle.state.cpu.ir,other->state.cpu.ir,event_oracle.state.cpu.sr,other->state.cpu.sr,
          event_oracle.state.cpu.cycles_remaining,other->state.cpu.cycles_remaining,
          event_oracle.state.cpu.target_cycles,other->state.cpu.target_cycles,
          event_oracle.state.cpu.fault_pc,other->state.cpu.fault_pc,
          event_oracle.state.cpu.fault_pc_valid,other->state.cpu.fault_pc_valid);
        const u8 *a=(const u8 *)&event_oracle,*b=(const u8 *)other;
        for(unsigned i=0;i<sizeof(event_oracle);i++)if(a[i]!=b[i]){
            fprintf(stderr,"first byte=%u %02x/%02x State=%zu CPU=%zu Board=%zu Devices=%zu\n",i,a[i],b[i],sizeof(State),sizeof(M68kCpu),offsetof(State,board),offsetof(State,devices));break;}
        fail(other==&event_old?"old line scheduler vs independent core":"native event spans vs independent core");
    }
    if(now<old)++event_reductions;
    if(require_activity && now>=old)++activity_misses;
}

int main(void)
{
    FILE *f=fopen("data/regions/maincpu.bin","rb");
    if(!f || fread(rom_image,1,sizeof(rom_image),f)!=sizeof(rom_image) || fgetc(f)!=EOF)fail("original ROM unavailable");
    fclose(f);
    memcpy(saved_vectors,rom_image+27u*4u,sizeof(saved_vectors));
    memcpy(saved_program,rom_image+0x80000u,sizeof(saved_program));
    /* Every possible one-line inherited debt, including the exact boundary. */
    for(unsigned s=0;s<4;s++){
        program_scene(s);
        for(unsigned debt=0;debt<=CN_CYCLES_PER_LINE;debt++){
            Case t={.pc=0x484,.debt=debt,.mask=s==2?0u:7u,.raster=121,.control=0,.flags=debt&31u};
            event_compare(t,s==0);
        }
    }
    const unsigned raster_values[]={0,7,8,9,31,32,121,247,248,255};
    const unsigned entries[]={0x484,0x48a,0x490,0x496,0x80000};
    for(unsigned s=0;s<4;s++){
        program_scene(s);
        for(unsigned r=0;r<10;r++)for(unsigned e=0;e<5;e++)for(unsigned mask=0;mask<8;mask+=3){
            Case t={.pc=entries[e],.debt=(r*73u+e*17u)%753u,.mask=mask,.raster=raster_values[r],.control=(r&1u)?16u:0u,.latch=s==3?(r%3u+1u):0u};
            event_compare(t,0);
        }
        for(unsigned g=1;g<=27;g++){
            Case t={.pc=0x484,.debt=17,.mask=7,.raster=32,.control=0,.guard=g};
            event_compare(t,0);
        }
        for(unsigned k=0;k<4;k++){
            Case t={.pc=0x484,.mask=7,.raster=247,.control=0,.extreme=k==0?1:k==1?31:k==2?-753:INT_MIN};
            event_compare(t,0);
        }
    }
    printf("Native event spans: %u full-state triples, %u reduced cases, %llu -> %llu slices, %u missing activity assertions\n",
      event_cases,event_reductions,slices_before,slices_after,activity_misses);
    if(activity_misses)fail("complete states match but active native spans still stop at every line");
    return 0;
}
