/* Complete-instruction comparison against a frozen, separately linked core.
 * No handler semantics are reimplemented here. Every opcode and deterministic
 * edge/observer fixture runs on both cores with the same CPU and bus callbacks.
 * The only excluded CPU bytes are the active host recovery jmp_buf. */
#include "core/src/m68k/m68k_internal.h"
#include <stdio.h>
#include <string.h>

extern void oracle_m68k_step_ex(M68kCpu*,bool);
extern int oracle_m68k_execute_sliced_rom_bus(M68kCpu*,int,M68kSliceCallback,const u8*,u32,unsigned*);

enum { BYTES=4096, FIXTURES=12 };
static u8 memory[BYTES], initial[BYTES], expected_memory[BYTES];
static M68kCpu cpu;
static unsigned reads, accesses, hash, fixture, checks, failures;
static unsigned direct;

static void put16(unsigned p,unsigned v) { memory[p]=(u8)(v>>8);memory[p+1]=(u8)v; }
static void put32(unsigned p,u32 v) { put16(p,v>>16);put16(p+2,v); }
static void event(M68kCpu *c,unsigned type,u32 address,u32 value)
{
    ++accesses;
    const unsigned words[]={type,address,value,c->pc,c->sr,(unsigned)c->cycles_remaining,
        c->ir,c->ppc,c->fault_pc,c->fault_pc_valid,c->memory_callback_state,
        c->operand_program_space,c->a_regs[7].l,c->d_regs[2].l};
    for(unsigned i=0;i<sizeof(words)/sizeof(*words);++i)hash=(hash^words[i])*16777619u;
}
static void on_read(M68kCpu *c,u32 a,unsigned size)
{
    event(c,size,a,0);++reads;
    if((fixture==5 && reads==1) || (fixture==6 && reads==2))m68k_raise_bus_error(c);
    if(fixture==7 && reads==1) {
        c->d_regs[2].l^=0x9abcdef0;c->a_regs[3].l+=2;c->sr^=0x1f;
        c->cycles_remaining-=3;
    }
}
static u8 read8(M68kCpu *c,u32 a)
{
    on_read(c,a,1);
    if(a>=BYTES){m68k_raise_bus_error(c);return 0;}
    return memory[a];
}
static u16 read16(M68kCpu *c,u32 a)
{
    on_read(c,a,2);
    if(a>=BYTES-1){m68k_raise_bus_error(c);return 0;}
    return (u16)((memory[a]<<8)|memory[a+1]);
}
static u32 read32(M68kCpu *c,u32 a)
{
    on_read(c,a,4);
    if(a>=BYTES-3){m68k_raise_bus_error(c);return 0;}
    return (u32)memory[a]<<24|(u32)memory[a+1]<<16|(u32)memory[a+2]<<8|memory[a+3];
}
static void write8(M68kCpu *c,u32 a,u8 v)
{ event(c,0x11,a,v);if(a<BYTES)memory[a]=v;else m68k_raise_bus_error(c); }
static void write16(M68kCpu *c,u32 a,u16 v)
{ event(c,0x12,a,v);if(a<BYTES-1)put16(a,v);else m68k_raise_bus_error(c); }
static void write32(M68kCpu *c,u32 a,u32 v)
{
    event(c,0x14,a,v);
    if(fixture==8)m68k_raise_bus_error(c);
    if(a<BYTES-3)put32(a,v);else m68k_raise_bus_error(c);
}
static void fc(M68kCpu *c,unsigned f) { event(c,0x20,f,0); }
static int wait_bus(M68kCpu *c,u32 a,M68kSize s,bool w)
{ event(c,0x30u+(unsigned)s,a,w);return 2; }
static void hook(M68kCpu *c,u32 p) { event(c,0x40,p,0); }
static void pc_changed(M68kCpu *c,u32 p) { event(c,0x41,p,0); }
static int int_ack(M68kCpu *c,int level)
{ event(c,0x42,level,0);return M68K_INT_ACK_AUTOVECTOR; }

static void setup(unsigned opcode,unsigned which)
{
    fixture=which;memcpy(memory,initial,sizeof(memory));m68k_init(&cpu,memory,sizeof(memory));
    for(unsigned i=0;i<64;i++)put32(i*4,0x800);
    put16(0x100,opcode);
    static const unsigned extensions[]={0,0x8000,0x0600,0x2008};
    put16(0x102,extensions[which&3u]);put16(0x104,0x0600);
    put16(0x106,0x4e71);put16(0x108,0x60fe);
    for(unsigned i=0;i<8;i++) {
        cpu.d_regs[i].l=0x80000000u+i*0x010003u+which*0x131u;
        cpu.a_regs[i].l=(which==2?0x601u:which==3?0xffeu:0x600u)+i*8u;
    }
    if(which==1)cpu.d_regs[2].l=0;
    if(which==4)for(unsigned i=0;i<8;i++)cpu.a_regs[i].l|=0xfe000000u;
    cpu.a_regs[7].l=0xe00;put32(0xe00,which==2?0x801:0x800);
    cpu.pc=0x100;cpu.ppc=0xf0;cpu.ir=0xaaaa;cpu.sr=(u16)(0x2700u+(which*7u&31u));
    cpu.target_cycles=12345;cpu.cycles_remaining=0;cpu.usp=0xc00;cpu.ssp=0xe00;
    cpu.fault_address=0x23456789;cpu.fault_pc=0x456789ab;cpu.fault_ir=0xface;
    cpu.fault_ssw=0x8123;cpu.fault_bus_word=0xbeef;cpu.fault_pc_valid=true;
    cpu.model=which==10?M68K_MODEL_68010:M68K_MODEL_68000;
    if(which>=4) {
        cpu.read8_cb=read8;cpu.read16_cb=read16;cpu.read32_cb=read32;
        cpu.write8_cb=write8;cpu.write16_cb=write16;cpu.write32_cb=write32;
    }
    if(which==9){cpu.fc_cb=fc;cpu.wait_bus=wait_bus;cpu.instr_hook_cb=hook;cpu.pc_changed_cb=pc_changed;}
    if(which==10)cpu.sr|=0x8000;
    if(which==11){cpu.sr=0x201f;cpu.irq_level=5;cpu.int_ack=int_ack;}
    reads=accesses=direct=0;hash=2166136261u;
}
static int execute(int old,int sliced)
{
    if(sliced) {
        if(old)return oracle_m68k_execute_sliced_rom_bus(&cpu,1,0,memory,sizeof(memory),&direct);
        return m68k_execute_sliced_rom_bus(&cpu,1,0,memory,sizeof(memory),&direct);
    }
    if(old)oracle_m68k_step_ex(&cpu,true);else m68k_step_ex(&cpu,true);
    return cpu.cycles_remaining;
}
static int compare(unsigned opcode,unsigned which,int sliced)
{
    setup(opcode,which);int expected_used=execute(1,sliced);
    M68kCpu expected=cpu;memset(expected.fault_trap,0,sizeof(expected.fault_trap));
    memcpy(expected_memory,memory,sizeof(memory));
    unsigned e_reads=reads,e_events=accesses,e_hash=hash,e_direct=direct;
    setup(opcode,which);int used=execute(0,sliced);memset(cpu.fault_trap,0,sizeof(cpu.fault_trap));
    ++checks;
    if(used!=expected_used || memcmp(&expected,&cpu,sizeof(cpu)) ||
       memcmp(expected_memory,memory,sizeof(memory)) || reads!=e_reads || accesses!=e_events || hash!=e_hash || direct!=e_direct) {
        ++failures;fprintf(stderr,"FAIL opcode%04x fixture%u sliced%d PC%x/%x SR%x/%x cycles%d/%d events%u/%u direct%u/%u\n",
            opcode,which,sliced,expected.pc,cpu.pc,expected.sr,cpu.sr,
            expected.cycles_remaining,cpu.cycles_remaining,e_events,accesses,e_direct,direct);
        const u8 *a=(const u8*)&expected,*b=(const u8*)&cpu;
        for(unsigned i=0;i<sizeof(cpu);i++)if(a[i]!=b[i])fprintf(stderr," CPU byte%u %02x/%02x\n",i,a[i],b[i]);
        return 0;
    }
    return 1;
}
int main(void)
{
    for(unsigned i=0;i<sizeof(initial);i++)initial[i]=(u8)(i*17u+37u);
    for(unsigned opcode=0;opcode<65536;opcode++)
    for(unsigned which=0;which<FIXTURES;which++) {
        if(!compare(opcode,which,0) || !compare(opcode,which,1))return 1;
    }
    printf("frozen opcode differential: %u complete-state cases, %u failures\n",checks,failures);
    return failures!=0;
}
