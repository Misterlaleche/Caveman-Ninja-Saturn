/* Differential contract for the opt-in, slice-scoped immutable-ROM bus.
 * State and cycle comparisons use the original opcode-only API as oracle.
 * Exact direct-fetch counts prevent a universal fallback from passing. */
#include "board.h"
#include "core/src/m68k/m68k_internal.h"
#include <stdio.h>
#include <string.h>

static u8 rom[CN_PROGRAM_BYTES];
static M68kRead16Callback original_read;
static unsigned reads, events, checks, failures, injected, fail_address;
static unsigned direct_words;
enum { IMM_WORD, IMM_LONG, ABS_READ, PC_READ, ODD_FETCH, ODD_DATA,
       END_ROM, BAD_EXTENSION, TRACED, INTERRUPT, CASES };
enum { PLAIN, FC, WAIT, HOOK, PC_HOOK, CHANGE_READER, CHANGE_FC, CHANGE_WAIT,
       NEST_OTHER_CPU, OBSERVERS };

#define CHECK(name, value) do { ++checks; if (!(value)) { ++failures; \
    fprintf(stderr, "FAIL %s line %d\n", name, __LINE__); } } while (0)
static void put16(unsigned p,unsigned v) { rom[p]=(u8)(v>>8);rom[p+1]=(u8)v; }
static void put32(unsigned p,unsigned v) { put16(p,v>>16);put16(p+2,v); }
static u16 counted_read(M68kCpu *c,u32 a)
{
    ++reads;
    if(a==fail_address) { m68k_raise_bus_error(c);return 0; }
    return original_read(c,a);
}
static u16 changed_read(M68kCpu *c,u32 a) { return counted_read(c,a); }
static void fc(M68kCpu *c,unsigned f) { (void)c;events=events*33u+f+1; }
static int wait_bus(M68kCpu *c,u32 a,M68kSize s,bool w)
{ (void)c;events=events*33u+a+(unsigned)s+w;return 1; }
static void hook(M68kCpu *c,u32 p) { (void)c;events=events*33u+p; }
static void pc_hook(M68kCpu *c,u32 p) { hook(c,p); }

static int accelerated(M68kCpu *c,int cycles,M68kSliceCallback before,
                       const u8 *view,u32 bytes,unsigned *count)
{
#ifdef M68K_ROM_BUS_API
    return m68k_execute_sliced_rom_bus(c,cycles,before,view,bytes,count);
#else
    (void)count;
    return m68k_execute_sliced_rom(c,cycles,before,view,bytes);
#endif
}
static unsigned observer;
static int mutate_before(M68kCpu *c)
{
    if(injected++)return 0;
    if(observer==CHANGE_READER)c->read16_cb=changed_read;
    if(observer==CHANGE_FC)c->fc_cb=fc;
    if(observer==CHANGE_WAIT)c->wait_bus=wait_bus;
    if(observer==NEST_OTHER_CPU) {
        M68kCpu other;
        m68k_init(&other,rom,sizeof(rom));other.pc=0x100;other.sr=0x2700;
        unsigned count=0;
        int used=accelerated(&other,1,0,rom,sizeof(rom),&count);
        CHECK("nested distinct CPU value",other.d_regs[0].l==0x1234);
        CHECK("nested distinct CPU cycles",used==8);
        CHECK("nested distinct CPU uses its view",count==1);
    }
    return 0;
}

static void setup(unsigned kind,unsigned obs,int debt)
{
    memset(rom,0,sizeof(rom));put32(0,0x187ff0);put32(4,0x100);
    for(unsigned i=2;i<64;i++)put32(i*4,0x200);
    put16(0x200,0x60fe);
    put16(0x100,0x303c);put16(0x102,0x1234);
    if(kind==IMM_LONG) { put16(0x100,0x203c);put32(0x102,0x12345678); }
    if(kind==ABS_READ) { put16(0x100,0x3039);put32(0x102,0x184100); }
    if(kind==PC_READ) { put16(0x100,0x303a);put16(0x102,0x10);put16(0x112,0x5678); }
    if(kind==ODD_DATA) { put16(0x100,0x3039);put32(0x102,0x184101); }
    if(kind==END_ROM)put16(CN_PROGRAM_BYTES-2,0x303c);
    board_reset(rom,CN_DEFAULT_DIP);
    for(unsigned i=0;i<8192;i++)board.ram[i]=(u16)(0xa55au+i*17u);
    cpu.pc=kind==ODD_FETCH?0x101:kind==END_ROM?CN_PROGRAM_BYTES-2:0xfe000100;
    cpu.sr=0x271f;cpu.a_regs[7].l=0x187ff0;cpu.cycles_remaining=debt;
    cpu.d_regs[0].l=0xaabbccdd;
    if(kind==TRACED)cpu.sr|=0x8000;
    if(kind==INTERRUPT) { cpu.sr=0x201f;cpu.irq_level=5; }
    original_read=cpu.read16_cb;cpu.read16_cb=counted_read;
    if(obs==FC)cpu.fc_cb=fc;
    if(obs==WAIT)cpu.wait_bus=wait_bus;
    if(obs==HOOK)cpu.instr_hook_cb=hook;
    if(obs==PC_HOOK)cpu.pc_changed_cb=pc_hook;
    reads=events=injected=0;fail_address=kind==BAD_EXTENSION?0x102:~0u;
    direct_words=0;observer=obs;
}
typedef struct { M68kCpu c;Board b;BoardDevices d;unsigned events;int used; } State;
static void save(State *s,int used)
{
    memset(s,0,sizeof(*s));s->c=cpu;
    memset(&s->c.fault_trap,0,sizeof(s->c.fault_trap));
    s->b=board;board_get_devices(&s->d);s->events=events;s->used=used;
}

static void differential(void)
{
    static const u32 lengths[]={0,1,0x101,0x102,0x103,0x104,0x105,0x106,CN_PROGRAM_BYTES};
    static const int debts[]={0,-1,-4,-60};
    for(unsigned kind=0;kind<CASES;kind++)for(unsigned obs=0;obs<OBSERVERS;obs++) {
        if(obs==NEST_OTHER_CPU && kind!=IMM_WORD)continue;
        for(unsigned n=0;n<sizeof(lengths)/sizeof(*lengths);n++) {
            u32 bytes=lengths[n];
            if(kind==BAD_EXTENSION && bytes>0x102)continue;
            for(unsigned d=0;d<sizeof(debts)/sizeof(*debts);d++) {
                State control,fast;
                setup(kind,obs,debts[d]);
                int used=m68k_execute_sliced_rom(&cpu,1,mutate_before,rom,bytes);
                unsigned original_reads=reads;
                save(&control,used);
                setup(kind,obs,debts[d]);
                used=accelerated(&cpu,1,mutate_before,rom,bytes,&direct_words);
                save(&fast,used);
                CHECK("full CPU/Board/Devices/cycles/observer equality",!memcmp(&control,&fast,sizeof(control)));
                CHECK("every bypassed word accounts for one bus read",original_reads==reads+direct_words);
                unsigned extensions=kind==IMM_LONG || kind==ABS_READ || kind==ODD_DATA?2:1;
                unsigned expected=bytes>0x102?(bytes-0x102)/2:0;
                if(expected>extensions)expected=extensions;
                if(obs!=PLAIN && obs!=NEST_OTHER_CPU)expected=0;
                if(kind==ODD_FETCH || kind==END_ROM || kind==BAD_EXTENSION || kind==INTERRUPT || debts[d]<0)expected=0;
                CHECK("eligible extension count",direct_words==expected);
                cpu.pc=0x102;unsigned before=reads;
                (void)m68k_fetch(&cpu);
                CHECK("view restored after slice",reads==before+1);
            }
        }
    }
}

static void board_contract(void)
{
    for(unsigned blocked=0;blocked<6;blocked++) {
        setup(IMM_LONG,PLAIN,0);cpu.read16_cb=original_read;
        board_set_slice_exec(1);
        if(blocked==1)cpu.fc_cb=fc;
        if(blocked==2)cpu.wait_bus=wait_bus;
        if(blocked==3)cpu.instr_hook_cb=hook;
        if(blocked==4)cpu.read16_cb=counted_read;
#ifdef CN_ROM_BUS_API
        if(blocked==5)board_set_rom_bus(0);
#endif
        board_execute_cycles(1);
        CHECK("board immediate value",cpu.d_regs[0].l==0x12345678);
#ifdef CN_ROM_BUS_API
        CHECK("board requires original unobserved callbacks",board_rom_bus_fetches==(blocked?0u:2u));
#else
        CHECK("board fast bus API enabled",blocked!=0);
#endif
    }
}
static u8 serialized[sizeof(M68kCpu)+1];
static int save_context(M68kCpu *c)
{
    /* Public context buffers need not have M68kCpu alignment. */
    m68k_get_context(c,serialized+1);
    return 0;
}
static void scope_lifetime(void)
{
    setup(IMM_WORD,PLAIN,0);
    accelerated(&cpu,1,save_context,rom,sizeof(rom),&direct_words);
    CHECK("context capture runs inside a live direct view",direct_words==1);
    M68kCpu restored;
    m68k_init(&restored,rom,sizeof(rom));
    m68k_set_read16_callback(&restored,counted_read);
    m68k_set_context(&restored,serialized+1);
#ifdef M68K_ROM_BUS_API
    CHECK("restoring guest context never imports an expired ROM scope",restored.rom_fetch_scope==0);
    if(restored.rom_fetch_scope)return; /* A RED failure must not dereference the expired owner. */
#endif
    unsigned before=reads;
    CHECK("restored CPU fetches its original word",m68k_fetch(&restored)==0x303c);
    CHECK("restored CPU retains its own bus",reads==before+1);

    setup(IMM_WORD,PLAIN,0);
    accelerated(&cpu,1,0,0,sizeof(rom),&direct_words);
    CHECK("NULL view preserves both original reads",reads==2 && direct_words==0);
    CHECK("NULL view preserves value",cpu.d_regs[0].l==0xaabb1234u);

    setup(IMM_WORD,PLAIN,0);
    u8 storage[0x222];
    u8 *odd=((uintptr_t)storage&1u)?storage:storage+1;
    memcpy(odd,rom,0x220);
    accelerated(&cpu,1,0,odd,0x220,&direct_words);
    CHECK("odd host buffer has the same ROM words",direct_words==1 && cpu.d_regs[0].l==0xaabb1234u);
}
int main(void)
{
    differential();board_contract();scope_lifetime();
    printf("ROM bus: %u checks, %u failures\n",checks,failures);
    return failures!=0;
}
