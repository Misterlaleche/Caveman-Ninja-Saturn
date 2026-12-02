/* Opt-in ordinary-memory bus: compare complete CPU/board/device state with
 * the original ROM-only sliced entry. Bus-call counters prove actual bypass;
 * observer and non-mapped device events must retain their exact order. */
#include "board.h"
#include "core/src/m68k/m68k_internal.h"
#include <stdio.h>
#include <string.h>

#ifndef M68K_MAPPED_BUS_API
typedef struct { u16 *words;u32 address,bytes; } M68kPlainRam;
#endif
enum { R8,R16,R32,W8,W16,W32,WIDTHS };
enum { NONE,FC,WAIT,HOOK,PC_HOOK,BEFORE_READ,BEFORE_WRITE,MMIO_FC,MMIO_READ,
       MMIO_WRITE,MMIO_WAIT,NESTED_OTHER,ACK_MUTATE,OBSERVERS };
static u8 rom[CN_PROGRAM_BYTES];
static M68kRead8Callback original_r8;
static M68kRead16Callback original_r16;
static M68kRead32Callback original_r32;
static M68kWrite8Callback original_w8;
static M68kWrite16Callback original_w16;
static M68kWrite32Callback original_w32;
static M68kIntAckCallback original_ack;
static unsigned calls[WIDTHS],events,event_hash,mode,mutated,fail_address;
static unsigned checks,failures,fast_calls;
static unsigned opcode_sweep;
#if defined(CN_FROZEN_MAPPED_ORACLE) && CN_FROZEN_MAPPED_ORACLE
extern int oracle_m68k_execute_sliced_rom_bus(M68kCpu*,int,M68kSliceCallback,const u8*,u32,unsigned*);
#endif

static void put16(unsigned p,unsigned v) { rom[p]=(u8)(v>>8);rom[p+1]=(u8)v; }
static void put32(unsigned p,u32 v) { put16(p,v>>16);put16(p+2,v); }
static void event(M68kCpu *c,unsigned kind,u32 address,u32 value)
{
    ++events;
    const unsigned words[]={kind,address,value,c->pc,c->sr,(unsigned)c->cycles_remaining,
        c->ir,c->ppc,c->fault_pc,c->fault_pc_valid,c->memory_callback_state,
        c->operand_program_space,c->a_regs[0].l,c->a_regs[7].l};
    for(unsigned i=0;i<sizeof(words)/sizeof(*words);i++)event_hash=event_hash*33u+words[i];
}
static void fc(M68kCpu *c,unsigned f) { event(c,0x20,f,0); }
static int wait_bus(M68kCpu *c,u32 a,M68kSize s,bool w)
{ event(c,0x30u+(unsigned)s,a,w);return 2; }
static void hook(M68kCpu *c,u32 p) { event(c,0x40,p,0); }
static int accelerated(M68kCpu *c,int cycles,M68kSliceCallback before,
                       const u8 *view,u32 bytes,const M68kPlainRam *ram,unsigned *words)
{
#ifdef M68K_MAPPED_BUS_API
    ++fast_calls;
    return m68k_execute_sliced_mapped_bus(c,cycles,before,view,bytes,ram,words);
#else
    (void)ram;
    return m68k_execute_sliced_rom_bus(c,cycles,before,view,bytes,words);
#endif
}
static u8 changed_r8(M68kCpu *c,u32 a);
static u16 changed_r16(M68kCpu *c,u32 a);
static u32 changed_r32(M68kCpu *c,u32 a);
static void changed_w8(M68kCpu *c,u32 a,u8 v);
static void changed_w16(M68kCpu *c,u32 a,u16 v);
static void changed_w32(M68kCpu *c,u32 a,u32 v);
static void mutate(M68kCpu *c)
{
    if(mutated++)return;
    if(mode==MMIO_FC || mode==ACK_MUTATE)c->fc_cb=fc;
    if(mode==MMIO_WAIT)c->wait_bus=wait_bus;
    if(mode==MMIO_READ || mode==BEFORE_READ) {
        c->read8_cb=changed_r8;c->read16_cb=changed_r16;c->read32_cb=changed_r32;
    }
    if(mode==MMIO_WRITE || mode==BEFORE_WRITE) {
        c->write8_cb=changed_w8;c->write16_cb=changed_w16;c->write32_cb=changed_w32;
    }
    if(mode==NESTED_OTHER) {
        M68kCpu other;m68k_init(&other,rom,sizeof(rom));other.pc=0x300;other.sr=0x2700;
        M68kPlainRam mapping={board.ram,0x184000,sizeof(board.ram)};
        unsigned words=0;
        int used=accelerated(&other,1,0,rom,sizeof(rom),&mapping,&words);
        if(used!=8 || other.d_regs[0].l!=0x1234 || words!=1)++failures;
    }
}
static void bus_event(M68kCpu *c,u32 a,unsigned size,unsigned write,u32 value)
{
    /* Complete ROM reads and work-RAM accesses are exactly the explicitly
     * promised ordinary regions. Counting these calls is instrumentation,
     * not a guest-visible callback side effect. */
    if((!write && a<=CN_PROGRAM_BYTES-size) ||
       (a>=0x184000u && a<=0x188000u-size))return;
    event(c,write?0x10u+size:size,a,value);
    if(mode>=MMIO_FC && mode<=NESTED_OTHER)mutate(c);
}
static u8 r8(M68kCpu *c,u32 a)
{
    ++calls[R8];bus_event(c,a,1,0,0);
    if(a==fail_address){m68k_raise_bus_error(c);return 0;}
    return original_r8(c,a);
}
static u16 r16(M68kCpu *c,u32 a)
{
    ++calls[R16];bus_event(c,a,2,0,0);
    if(a==fail_address){m68k_raise_bus_error(c);return 0;}
    return original_r16(c,a);
}
static u32 r32(M68kCpu *c,u32 a)
{
    ++calls[R32];bus_event(c,a,4,0,0);
    if(a==fail_address){m68k_raise_bus_error(c);return 0;}
    return original_r32(c,a);
}
static void w8(M68kCpu *c,u32 a,u8 v)
{ ++calls[W8];bus_event(c,a,1,1,v);original_w8(c,a,v);if(a==fail_address)m68k_raise_bus_error(c); }
static void w16(M68kCpu *c,u32 a,u16 v)
{ ++calls[W16];bus_event(c,a,2,1,v);original_w16(c,a,v);if(a==fail_address)m68k_raise_bus_error(c); }
static void w32(M68kCpu *c,u32 a,u32 v)
{ ++calls[W32];bus_event(c,a,4,1,v);original_w32(c,a,v);if(a==fail_address)m68k_raise_bus_error(c); }
static u8 changed_r8(M68kCpu *c,u32 a) { event(c,0x51,a,0);return r8(c,a)^0x5a; }
static u16 changed_r16(M68kCpu *c,u32 a) { event(c,0x52,a,0);return r16(c,a)^0x5aa5; }
static u32 changed_r32(M68kCpu *c,u32 a) { event(c,0x54,a,0);return r32(c,a)^0x5aa55aa5; }
static void changed_w8(M68kCpu *c,u32 a,u8 v) { event(c,0x61,a,v);w8(c,a,v^0x5a); }
static void changed_w16(M68kCpu *c,u32 a,u16 v) { event(c,0x62,a,v);w16(c,a,v^0x5aa5); }
static void changed_w32(M68kCpu *c,u32 a,u32 v) { event(c,0x64,a,v);w32(c,a,v^0x5aa55aa5); }
static int ack(M68kCpu *c,int level) { mutate(c);return original_ack(c,level); }
static int before(M68kCpu *c)
{ if(mode==BEFORE_READ || mode==BEFORE_WRITE)mutate(c);return 0; }

typedef struct { M68kCpu cpu;Board board;BoardDevices devices;BoardMapGenerations generations;
    unsigned events,hash,words;int used; } State;
static void save(State *s,unsigned words,int used)
{
    memset(s,0,sizeof(*s));s->cpu=cpu;memset(s->cpu.fault_trap,0,sizeof(s->cpu.fault_trap));
    s->board=board;board_get_devices(&s->devices);s->generations=board_map_generations;
    s->events=events;s->hash=event_hash;s->words=words;s->used=used;
}
static void setup(unsigned kind,u32 address,unsigned obs,int debt)
{
    memset(rom,0,opcode_sweep?0x610u:sizeof(rom));put32(0,0x187ff0);put32(4,0x100);
    for(unsigned i=2;i<64;i++)put32(i*4,0x200);
    put16(0x200,0x60fe);put16(0x300,0x303c);put16(0x302,0x1234);
    put32(0x600,0x12345678);put32(CN_PROGRAM_BYTES-4,0x89abcdef);
    const unsigned opcodes[]={0x1039,0x3039,0x2039,0x13c0,0x33c0,0x23c0,
        0x2018,0x3018,0x20c0,0x2100,0x3100,0x4eb9,0x4e75,0x48e7,0x4cdf,0x23f9,0x0839,0x4290};
    put16(0x100,opcodes[kind]);put32(0x102,address);
    if(kind==11)put32(0x102,0x200);
    if(kind==13 || kind==14)put16(0x102,0x8808);
    if(kind==15){put32(0x102,0x1bc042);put32(0x106,address);}
    if(kind==16){put16(0x102,7);put32(0x104,address);}
    board_reset(rom,CN_DEFAULT_DIP);
    memset(&board_map_generations,0,sizeof(board_map_generations));board_map_generations.epoch=1;
    for(unsigned i=0;i<8192;i++)board.ram[i]=(u16)(i*17u+0xa55au);
    original_r8=cpu.read8_cb;original_r16=cpu.read16_cb;original_r32=cpu.read32_cb;
    original_w8=cpu.write8_cb;original_w16=cpu.write16_cb;original_w32=cpu.write32_cb;original_ack=cpu.int_ack;
    cpu.read8_cb=r8;cpu.read16_cb=r16;cpu.read32_cb=r32;
    cpu.write8_cb=w8;cpu.write16_cb=w16;cpu.write32_cb=w32;
    for(unsigned i=0;i<8;i++){cpu.d_regs[i].l=0x89abcdefu+i*0x10203u;cpu.a_regs[i].l=0x184100u+i*16u;}
    cpu.a_regs[0].l=address;cpu.a_regs[7].l=kind>=11 && kind<=14?address:0x187ff0;
    if(kind==12 && !(address&1u))original_w32(&cpu,address,0x200);
    cpu.pc=0xfe000100;cpu.ppc=0x112233;cpu.ir=0xeeee;cpu.sr=0x271f;
    cpu.fault_address=0xabcdef;cpu.fault_pc=0x123456;cpu.fault_ir=0xfeed;cpu.fault_ssw=0xface;
    cpu.fault_pc_valid=true;cpu.fault_bus_word=0xcafe;
    cpu.cycles_remaining=debt;cpu.target_cycles=10000;
    if(obs==FC)cpu.fc_cb=fc;
    if(obs==WAIT)cpu.wait_bus=wait_bus;
    if(obs==HOOK)cpu.instr_hook_cb=hook;
    if(obs==PC_HOOK)cpu.pc_changed_cb=hook;
    if(obs==ACK_MUTATE){cpu.irq_level=5;cpu.sr=0x201f;cpu.int_ack=ack;}
    mode=obs;events=mutated=0;event_hash=2166136261u;memset(calls,0,sizeof(calls));
    /* Failed accesses are outside the ordinary mapping promise. Predecrement
     * long writes can commit their low word in RAM before this high-word fault. */
    fail_address=0x183ffe;
}
static M68kPlainRam descriptor(unsigned kind)
{
    M68kPlainRam ram={board.ram,0x184000,sizeof(board.ram)};
    if(kind==1)ram.words=0;
    if(kind==2)ram.words=(u16*)((u8*)board.ram+1);
    if(kind==3)ram.address|=1;
    if(kind==4)--ram.bytes;
    if(kind==5)ram.address=0xfffffe;
    if(kind==6)ram.words=(u16*)&cpu;
    if(kind==7)ram.words=(u16*)rom;
    if(kind==8)ram.address=0x100;
    if(kind==9)ram.bytes=0;
    if(kind==11)ram.words=(u16*)(UINTPTR_MAX-1u);
    return ram;
}
static int compare(unsigned kind,u32 address,unsigned obs,unsigned desc,int budget,int debt)
{
    State expected,actual;unsigned expected_calls[WIDTHS];
    setup(kind,address,obs,debt);unsigned words=0;
    int used=m68k_execute_sliced_rom_bus(&cpu,budget,before,rom,sizeof(rom),&words);
    save(&expected,words,used);memcpy(expected_calls,calls,sizeof(calls));
    setup(kind,address,obs,debt);words=0;M68kPlainRam ram=descriptor(desc);
    if(desc==10)ram.words=(u16*)&ram;
    used=accelerated(&cpu,budget,before,rom,sizeof(rom),&ram,&words);
    save(&actual,words,used);++checks;
    if(memcmp(&expected,&actual,sizeof(expected))) {
        ++failures;fprintf(stderr,"FAIL mapped kind%u addr%x obs%u desc%u budget%d debt%d PC%x/%x SR%x/%x cycles%d/%d events%u/%u words%u/%u\n",
            kind,address,obs,desc,budget,debt,expected.cpu.pc,actual.cpu.pc,expected.cpu.sr,actual.cpu.sr,
            expected.cpu.cycles_remaining,actual.cpu.cycles_remaining,expected.events,actual.events,expected.words,actual.words);
        return 0;
    }
    if(kind<6 && address==0x184100 && obs==NONE && !desc && budget==1 && !debt) {
        unsigned width=kind<3?kind:kind-3+W8;
        if(expected_calls[width]!=1 || calls[width]!=0) {
            ++failures;fprintf(stderr,"FAIL required data bypass kind%u original%u actual%u\n",kind,expected_calls[width],calls[width]);
        }
    }
    if(desc || (obs>=FC && obs<=PC_HOOK)) {
        if(memcmp(expected_calls,calls,sizeof(calls))) {
            ++failures;fprintf(stderr,"FAIL rejected mapping/observer changed callback count\n");return 0;
        }
    }
    return 1;
}

static u8 serialized[sizeof(M68kCpu)+1];
static int capture_context(M68kCpu *c)
{ m68k_get_context(c,serialized+1);return 0; }
static void check(int ok,const char *label)
{ ++checks;if(!ok){++failures;fprintf(stderr,"FAIL %s\n",label);} }
static void scope_and_storage(void)
{
    setup(1,0x184100,NONE,0);
    M68kPlainRam ram=descriptor(0);unsigned words=0;
    accelerated(&cpu,1,capture_context,rom,sizeof(rom),&ram,&words);
    check(calls[R16]==0,"ordinary data bypass active before scope restoration");
    check(cpu.rom_fetch_scope==0,"data scope restored after normal return");
    unsigned prior=calls[R16];(void)m68k_read_16(&cpu,0x184100);
    check(calls[R16]==prior+1,"ordinary public read uses original callback outside slice");
    M68kCpu restored;m68k_init(&restored,rom,sizeof(rom));restored.read16_cb=r16;
    m68k_set_context(&restored,serialized+1);
    check(restored.rom_fetch_scope==0,"context import excludes expired mapped scope");
    prior=calls[R16];(void)m68k_read_16(&restored,0x184100);
    check(calls[R16]==prior+1,"restored context uses its own original callback");

    /* With no supplied ROM, only ordinary RAM can bypass. Opcode and
     * extension fetches retain the callbacks, while the data read vanishes. */
    State expected,actual;
    setup(1,0x184100,NONE,0);words=0;
    int used=m68k_execute_sliced_rom_bus(&cpu,1,0,0,sizeof(rom),&words);
    save(&expected,words,used);unsigned original_reads=calls[R16];
    setup(1,0x184100,NONE,0);words=0;ram=descriptor(0);
    used=accelerated(&cpu,1,0,0,sizeof(rom),&ram,&words);save(&actual,words,used);
    check(!memcmp(&expected,&actual,sizeof(expected)),"NULL ROM preserves complete state");
    check(original_reads==calls[R16]+1 && !words,"NULL ROM bypasses only the data access");

    static u8 odd_storage[CN_PROGRAM_BYTES+2];
    u8 *odd=((uintptr_t)odd_storage&1u)?odd_storage:odd_storage+1;
    setup(2,0x600,NONE,0);memcpy(odd,rom,sizeof(rom));words=0;
    used=m68k_execute_sliced_rom_bus(&cpu,1,0,odd,sizeof(rom),&words);save(&expected,words,used);
    setup(2,0x600,NONE,0);memcpy(odd,rom,sizeof(rom));words=0;ram=descriptor(0);
    used=accelerated(&cpu,1,0,odd,sizeof(rom),&ram,&words);save(&actual,words,used);
    check(!memcmp(&expected,&actual,sizeof(expected)),"odd host ROM keeps byte order and complete state");
    check(cpu.d_regs[0].l==0x12345678 && !calls[R32],"odd host ROM data long bypass returns original value");

    setup(2,0x184100,NONE,0);words=0;
    used=m68k_execute_sliced_rom_bus(&cpu,1,0,rom,sizeof(rom),&words);save(&expected,words,used);
    setup(2,0x184100,NONE,0);words=0;
    used=accelerated(&cpu,1,0,rom,sizeof(rom),0,&words);save(&actual,words,used);
    check(!memcmp(&expected,&actual,sizeof(expected)) && calls[R32]==1,"NULL descriptor uses original ROM-only API");
}

#if defined(CN_FROZEN_MAPPED_ORACLE) && CN_FROZEN_MAPPED_ORACLE
static int frozen_opcodes(void)
{
    static const u32 addresses[]={0x184100,0x184101,0x184002,0x187ffe,
                                  0xfe184100,0x1bc042,0x184100,0x184100};
    static const unsigned observers[]={NONE,NONE,NONE,NONE,NONE,MMIO_FC,FC,ACK_MUTATE};
    opcode_sweep=1;
    for(unsigned opcode=0;opcode<65536;opcode++)for(unsigned f=0;f<8;f++) {
        State expected,actual;unsigned words=0;
        setup(2,addresses[f],observers[f],0);put16(0x100,opcode);
        int used=oracle_m68k_execute_sliced_rom_bus(&cpu,1,before,rom,sizeof(rom),&words);
        save(&expected,words,used);
        setup(2,addresses[f],observers[f],0);put16(0x100,opcode);words=0;
        M68kPlainRam ram=descriptor(0);
        used=accelerated(&cpu,1,before,rom,sizeof(rom),&ram,&words);save(&actual,words,used);
        ++checks;
        if(memcmp(&expected,&actual,sizeof(expected))) {
            ++failures;fprintf(stderr,"FAIL frozen mapped opcode%04x fixture%u PC%x/%x SR%x/%x remaining%d/%d events%u/%u\n",
                opcode,f,expected.cpu.pc,actual.cpu.pc,expected.cpu.sr,actual.cpu.sr,
                expected.cpu.cycles_remaining,actual.cpu.cycles_remaining,expected.events,actual.events);
            return 0;
        }
    }
    opcode_sweep=0;return 1;
}
#endif
int main(void)
{
    for(unsigned kind=0;kind<6;kind++)if(!compare(kind,0x184100,NONE,0,1,0))return 1;
    const u32 addresses[]={0x184000,0x184001,0x184002,0x184100,0x187ffc,0x187ffe,
        0x188000,0x183ffe,0xfe184100,0x600,0x601,0x1bc042,0x190004,0x144000,
        CN_PROGRAM_BYTES-4,CN_PROGRAM_BYTES-2,CN_PROGRAM_BYTES-1,CN_PROGRAM_BYTES};
    const int debts[]={0,-1,-17,-54};
    for(unsigned kind=0;kind<18;kind++)for(unsigned a=0;a<sizeof(addresses)/sizeof(*addresses);a++)
    for(unsigned obs=0;obs<OBSERVERS;obs++)for(unsigned d=0;d<sizeof(debts)/sizeof(*debts);d++)
        if(!compare(kind,addresses[a],obs,0,1,debts[d]))return 1;
    for(unsigned desc=1;desc<12;desc++)for(unsigned kind=0;kind<18;kind++)
        if(!compare(kind,0x184100,NONE,desc,1,0))return 1;
    for(unsigned kind=6;kind<=14;kind++)for(int budget=0;budget<=128;budget++)
        if(!compare(kind,kind==9?0x184002:0x184100,NONE,0,budget,0))return 1;
    scope_and_storage();
#if defined(CN_FROZEN_MAPPED_ORACLE) && CN_FROZEN_MAPPED_ORACLE
    if(!frozen_opcodes())return 1;
#endif
    printf("mapped bus: %u checks, %u mapped entries, %u failures\n",checks,fast_calls,failures);
    return failures!=0;
}
