/* Compare the public frame entry with the original per-line scheduler.
 * Full CPU/board/device state and observer ordering are authoritative;
 * fewer existing slice calls are the independent work-removal assertion. */
#include "../src/board.c"
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>

typedef struct {
    unsigned pc,count,flags,debt,raster,control,signal,buttons,latch,guard,mask;
    int extreme;
} Case;
typedef struct {
    M68kCpu cpu;
    Board board;
    BoardDevices devices;
    BoardMapGenerations generations;
    unsigned events,hash;
} State;
static u8 rom_image[CN_PROGRAM_BYTES];
static State expected,actual;
static unsigned cases,events,event_hash,reduced,active[13];
static void fail(const char *why){fprintf(stderr,"FAIL %s\n",why);exit(1);}
static void event(unsigned n){++events;event_hash=(event_hash^n)*16777619u;}
static void observer(M68kCpu *c,u32 p){event(p);event(c->sr);}
static void shorten_observer(M68kCpu *c,u32 p){event(p);m68k_end_timeslice(c);}
static void fc_observer(M68kCpu *c,unsigned n){(void)c;event(n);}
static int wait_observer(M68kCpu *c,u32 a,M68kSize s,bool w)
{(void)c;event(a);event((unsigned)s|(w?256u:0u));return 1;}
static u16 read_observer(M68kCpu *c,u32 a){event(a);return read_word(c,a);}
static void write_observer(M68kCpu *c,u32 a,u16 v){event(a);event(v);write_short(c,a,v);}
static int ack_observer(M68kCpu *c,int level){event((unsigned)level);return interrupt_ack(c,level);}
static void reset_observer(M68kCpu *c){event(c->pc);}
static int tas_observer(M68kCpu *c){event(c->pc);return 1;}
static int illegal_observer(M68kCpu *c,int op){event(c->pc);event((unsigned)op);return 0;}

static void original_step(unsigned short pad,unsigned short system)
{
    board.pad=pad;board.system=system;board.sound_count=0;
    cpu.target_cycles=0;
    for(unsigned line=0;line<CN_LINES;line++){
        board_begin_scanline(line);
        board_execute_cycles(CN_CYCLES_PER_LINE);
    }
    line_active=0;++board.ticks;
}

static void setup(Case t)
{
    board_map_generations=(BoardMapGenerations){.epoch=123};
    board_reset(rom_image,CN_DEFAULT_DIP);
    for(unsigned i=0;i<8;i++){
        cpu.d_regs[i].l=0x11223344u+i*0x1020304u;
        cpu.a_regs[i].l=0x184200u+i*32u;
    }
    cpu.d_regs[7].l=0xabcd0000u|t.count;
    cpu.a_regs[7].l=cpu.ssp=0x187ff0u;cpu.usp=0x187e00u;
    board.ram[0]=0x60feu;write_long(&cpu,0x187ff0u,0x184000u);
    board.ram[0xd1c/2]=(u16)(0xa15au|(t.signal?0x400u:0u));
    board.ram[0xd20/2]=(u16)t.count;board.ram[0xd22/2]=(u16)~t.count;
    board.ram[0xd0a/2]=(u16)t.buttons;
    board.ram[0x3498/2]=0xbeefu;
    write_short(&cpu,0x190000u,(u16)t.control);
    write_short(&cpu,0x190002u,(u16)t.raster);
    if(t.latch)write_short(&cpu,t.latch==3?0x1bc004u:0x1bc1c8u,t.latch==1?8:0);
    cpu.pc=t.pc;cpu.ppc=0x123456u;cpu.ir=0xa55au;
    cpu.sr=(u16)(0x2000u|(t.mask<<8)|t.flags);
    cpu.fault_pc=0xdeadfaceu;cpu.fault_pc_valid=true;
    cpu.fault_address=0xabcdefu;cpu.fault_ir=0x1234u;cpu.fault_ssw=0x5678u;
    cpu.fault_bus_word=0x9abcu;cpu.fault_bus_word_valid=false;
    cpu.exception_thrown=7;cpu.in_address_error=true;cpu.in_bus_error=true;
    cpu.fault_program_access=true;cpu.fault_valid=true;cpu.group0_fault=true;
    cpu.memory_callback_state=2;
    cpu.cycles_remaining=t.extreme?t.extreme:-(int)t.debt;cpu.target_cycles=0;
    switch(t.guard){
    case 1:cpu.sr|=0x8000u;break;
    case 2:cpu.irq_level=5;cpu.sr&=(u16)~0x700u;break;
    case 3:cpu.nmi_pending=true;break;
    case 4:cpu.trace_pending=true;break;
    case 5:cpu.stopped=true;break;
    case 6:cpu.model=M68K_MODEL_68010;break;
    case 7:cpu.instr_hook_cb=observer;break;
    case 8:cpu.pc_changed_cb=observer;break;
    case 9:cpu.fc_cb=fc_observer;break;
    case 10:cpu.wait_bus=wait_observer;break;
    case 11:cpu.read16_cb=read_observer;break;
    case 12:cpu.write16_cb=write_observer;break;
    case 13:cpu.int_ack=ack_observer;break;
    case 14:cpu.reset_cb=reset_observer;break;
    case 15:cpu.tas_cb=tas_observer;break;
    case 16:cpu.illg_cb=illegal_observer;break;
    case 17:cpu.operand_program_space=true;break;
    case 18:cpu.fault_bus_word_valid=true;break;
    case 19:board_set_native_kernels(0);break;
    case 20:board_set_native_routines(0);break;
    case 21:board_set_slice_exec(0);break;
    case 22:poll_signature_valid[0]=poll_signature_valid[1]=native_title_wait_valid=0;break;
    case 23:cpu.instr_hook_cb=shorten_observer;break;
    }
    events=0;event_hash=2166136261u;
}

static unsigned run(Case t,int candidate,State *out)
{
    setup(t);
    if(candidate)board_step(0xff7fu,0xfff7u);else original_step(0xff7fu,0xfff7u);
    memset(out,0,sizeof(*out));out->cpu=cpu;
    memset(out->cpu.fault_trap,0,sizeof(out->cpu.fault_trap));
    out->board=board;board_get_devices(&out->devices);
    out->generations=board_map_generations;out->events=events;out->hash=event_hash;
    return board_slice_executions;
}

static void compare(Case t,unsigned index,int require_reduction)
{
    unsigned before=run(t,0,&expected),after=run(t,1,&actual);
    ++cases;
    if(memcmp(&expected,&actual,sizeof(expected))){
        fprintf(stderr,"case=%u entry=%x count=%u flags=%x debt=%u raster=%u control=%u signal=%u buttons=%x latch=%u guard=%u mask=%u extreme=%d\n",cases,t.pc,t.count,t.flags,t.debt,t.raster,t.control,t.signal,t.buttons,t.latch,t.guard,t.mask,t.extreme);
        fprintf(stderr,"pc=%x/%x ppc=%x/%x ir=%x/%x sr=%x/%x remaining=%d/%d target=%d/%d faultpc=%x/%x valid=%u/%u slices=%u/%u\n",expected.cpu.pc,actual.cpu.pc,expected.cpu.ppc,actual.cpu.ppc,expected.cpu.ir,actual.cpu.ir,expected.cpu.sr,actual.cpu.sr,expected.cpu.cycles_remaining,actual.cpu.cycles_remaining,expected.cpu.target_cycles,actual.cpu.target_cycles,expected.cpu.fault_pc,actual.cpu.fault_pc,expected.cpu.fault_pc_valid,actual.cpu.fault_pc_valid,before,after);
        const unsigned char *a=(const unsigned char *)&expected,*b=(const unsigned char *)&actual;
        for(size_t i=0;i<sizeof(expected);i++)if(a[i]!=b[i]){fprintf(stderr,"first byte difference=%zu (%02x/%02x), Board=%zu Devices=%zu\n",i,a[i],b[i],offsetof(State,board),offsetof(State,devices));break;}
        fail("idle span changed original frame state");
    }
    if(after<before){++reduced;if(require_reduction)++active[index];}
}

int main(void)
{
    FILE *f=fopen("data/regions/maincpu.bin","rb");
    if(!f||fread(rom_image,1,sizeof(rom_image),f)!=sizeof(rom_image)||fgetc(f)!=EOF)fail("original ROM unavailable");
    fclose(f);
    const unsigned entries[]={0x1148,0x1150,0x1158,0x115c,0x1164,0x116c,0x225ba,0x225c2,0x225ca,0x225d2,0x2264c,0x22654,0x226ae};
    const unsigned counts[]={0,1,2,7,683,4096,65535};
    const unsigned debts[]={0,1,7,23,53,751};
    const unsigned raster[]={0,7,8,121,247,248,255};
    for(unsigned e=0;e<13;e++)for(unsigned c=0;c<7;c++)for(unsigned d=0;d<6;d++)for(unsigned r=0;r<7;r++){
        Case t={.pc=entries[e],.count=counts[c],.flags=e>=3&&e<=5?0:4,.debt=debts[d],.raster=raster[r],.control=(r&1)?0:16,.mask=7};
        compare(t,e,c>=5);
    }
    /* Every CCR, loop condition and enabled IRQ level at real line edges. */
    for(unsigned e=0;e<13;e++)for(unsigned f=0;f<32;f++)for(unsigned p=0;p<4;p++){
        Case t={.pc=entries[e],.count=65535,.flags=f,.debt=f%17,.raster=raster[f%7],.control=p&1?0:16,.signal=p==1,.buttons=p==2?0x8080u:0,.latch=p==3?1u:0,.mask=p==0?7u:(p+2u)};
        compare(t,e,0);
    }
    for(unsigned e=0;e<13;e++)for(unsigned g=1;g<=23;g++){
        Case t={.pc=entries[e],.count=65535,.flags=e>=3&&e<=5?0:4,.raster=121,.control=0,.guard=g,.mask=7};
        compare(t,e,0);
    }
    for(unsigned e=0;e<13;e++)for(unsigned k=0;k<4;k++){
        Case t={.pc=entries[e],.count=65535,.flags=e>=3&&e<=5?0:4,.raster=247,.control=0,.mask=7,.extreme=k==0?1:k==1?31:k==2?-753:INT_MIN};
        compare(t,e,0);
    }
    unsigned covered=0;for(unsigned i=0;i<13;i++)covered+=active[i]!=0;
    printf("Idle spans: %u complete-state cases, %u reduced-slice cases, %u/13 entry paths reduced\n",cases,reduced,covered);
    if(covered!=13)fail("eligible idle entries still invoke one CPU slice per line");
    return 0;
}
