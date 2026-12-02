/* Scalar EA results must preserve every side effect of the aggregate API.
 * The existing aggregate entry points are the semantic oracle; the activity
 * check keeps an unavailable scalar API from passing by universal fallback. */
#include "core/src/m68k/m68k_internal.h"
#include <stdio.h>
#include <string.h>

#if defined(CN_FROZEN_EA_ORACLE) && CN_FROZEN_EA_ORACLE
extern M68kEA oracle_m68k_calc_ea(M68kCpu*,int,int,M68kSize);
extern M68kEA oracle_m68k_calc_ea_ctl(M68kCpu*,int,int,bool);
extern M68kEA oracle_m68k_calc_ea_addr_nocost(M68kCpu*,int,int,M68kSize);
#define aggregate_value oracle_m68k_calc_ea
#define aggregate_control oracle_m68k_calc_ea_ctl
#define aggregate_address oracle_m68k_calc_ea_addr_nocost
#else
#define aggregate_value m68k_calc_ea
#define aggregate_control m68k_calc_ea_ctl
#define aggregate_address m68k_calc_ea_addr_nocost
#endif

enum { MEMORY_BYTES = 65536 };
enum { VALUE, CONTROL, ADDRESS };
static u8 memory[MEMORY_BYTES], initial[MEMORY_BYTES], expected_memory[MEMORY_BYTES];
static M68kCpu cpu;
static unsigned events, event_hash, reads, observer, scalar_calls, cases, failures;

static void put16(unsigned p, unsigned v) { initial[p]=(u8)(v>>8);initial[p+1]=(u8)v; }
static void put32(unsigned p, unsigned v) { put16(p,v>>16);put16(p+2,v); }
static void event(M68kCpu *c,unsigned kind,unsigned address)
{
    ++events;
    const unsigned words[]={kind,address,c->pc,c->sr,(unsigned)c->cycles_remaining,
                            c->fault_pc,c->fault_pc_valid,c->memory_callback_state,
                            c->operand_program_space,c->a_regs[7].l};
    for(unsigned i=0;i<sizeof(words)/sizeof(*words);++i) event_hash=event_hash*33u+words[i];
}
static void observe_read(M68kCpu *c,u32 a,unsigned size)
{
    event(c,size,a);++reads;
    if((observer==4 && reads==1) || (observer==5 && reads==2))m68k_raise_bus_error(c);
    if(observer==6 && reads==1) {
        /* Mutation by a memory callback is visible to subsequent EA work. */
        c->d_regs[2].l^=0x12345678u;c->a_regs[3].l+=2;c->sr^=0x1fu;
        c->cycles_remaining-=3;
    }
}
static u8 read8(M68kCpu *c,u32 a)
{
    observe_read(c,a,1);
    if(a>=MEMORY_BYTES){m68k_raise_bus_error(c);return 0;}
    return memory[a];
}
static u16 read16(M68kCpu *c,u32 a)
{
    observe_read(c,a,2);
    if(a>=MEMORY_BYTES-1){m68k_raise_bus_error(c);return 0;}
    return (u16)((memory[a]<<8)|memory[a+1]);
}
static u32 read32(M68kCpu *c,u32 a)
{
    observe_read(c,a,4);
    if(a>=MEMORY_BYTES-3){m68k_raise_bus_error(c);return 0;}
    return (u32)memory[a]<<24|(u32)memory[a+1]<<16|(u32)memory[a+2]<<8|memory[a+3];
}
static void fc(M68kCpu *c,unsigned f) { event(c,0x10,f); }
static int wait_bus(M68kCpu *c,u32 a,M68kSize s,bool w)
{ event(c,0x20u+(unsigned)s+(w?8u:0u),a);return 3; }

static void setup(unsigned mode,unsigned reg,unsigned seed,unsigned obs,u32 base)
{
    memcpy(memory,initial,sizeof(memory));m68k_init(&cpu,memory,sizeof(memory));
    for(unsigned i=0;i<8;i++) {
        cpu.d_regs[i].l=0x81000000u+(i*0x010203u)+seed;
        cpu.a_regs[i].l=base+i*2u;
    }
    cpu.a_regs[7].l=0xf000;
    if(mode>=2 && mode<=6)cpu.a_regs[reg].l=base;
    cpu.pc=0x100;cpu.ppc=0xfe;cpu.ir=0x3030;cpu.sr=(u16)(0x2700u+(seed&31u));
    cpu.target_cycles=10000;cpu.cycles_remaining=5000;
    cpu.fault_address=0xaabbccddu;cpu.fault_pc=0x11223344u;
    cpu.fault_ir=0x55aa;cpu.fault_ssw=0xaffe;cpu.fault_bus_word=0xcafe;
    cpu.fault_pc_valid=(seed&1u)!=0;cpu.operand_program_space=(seed&2u)!=0;
    cpu.model=(seed&4u)?M68K_MODEL_68010:M68K_MODEL_68000;
    observer=obs;events=reads=0;event_hash=2166136261u;
    if(obs) { cpu.read8_cb=read8;cpu.read16_cb=read16;cpu.read32_cb=read32; }
    if(obs==2)cpu.fc_cb=fc;
    if(obs==3)cpu.wait_bus=wait_bus;
}

static u32 execute(unsigned kind,int mode,int reg,M68kSize size,int scalar)
{
    cpu.fault_trap_active=true;
    if(setjmp(cpu.fault_trap)!=0) { cpu.fault_trap_active=false;return 0xf0f0f0f0; }
    u32 value;
#ifdef M68K_SCALAR_EA_API
    if(scalar) {
        ++scalar_calls;
        if(kind==VALUE)value=m68k_calc_ea_value(&cpu,mode,reg,size);
        else if(kind==CONTROL)value=m68k_calc_ea_control_address(&cpu,mode,reg,size==SIZE_LONG);
        else value=m68k_calc_ea_address_nocost(&cpu,mode,reg,size);
    } else
#else
    (void)scalar;
#endif
    {
        if(kind==VALUE)value=aggregate_value(&cpu,mode,reg,size).value;
        else if(kind==CONTROL)value=aggregate_control(&cpu,mode,reg,size==SIZE_LONG).address;
        else value=aggregate_address(&cpu,mode,reg,size).address;
    }
    cpu.fault_trap_active=false;
    return value;
}

static void normalize(M68kCpu *c) { memset(c->fault_trap,0,sizeof(c->fault_trap)); }
static int compare(unsigned kind,int mode,int reg,M68kSize size,unsigned seed,unsigned obs,u32 base)
{
    setup((unsigned)mode,(unsigned)reg,seed,obs,base);
    u32 expected_value=execute(kind,mode,reg,size,0);
    M68kCpu expected=cpu;normalize(&expected);
    memcpy(expected_memory,memory,sizeof(memory));
    unsigned expected_events=events,expected_hash=event_hash,expected_reads=reads;
    setup((unsigned)mode,(unsigned)reg,seed,obs,base);
    u32 actual_value=execute(kind,mode,reg,size,1);normalize(&cpu);++cases;
    if(expected_value!=actual_value || memcmp(&expected,&cpu,sizeof(cpu)) ||
       memcmp(expected_memory,memory,sizeof(memory)) || expected_events!=events ||
       expected_hash!=event_hash || expected_reads!=reads) {
        ++failures;
        fprintf(stderr,"FAIL scalar EA kind%u mode%d reg%d size%d seed%u obs%u base%x value%x/%x PC%x/%x faultPC%x/%x cycles%d/%d events%u/%u\n",
                kind,mode,reg,size,seed,obs,base,expected_value,actual_value,
                expected.pc,cpu.pc,expected.fault_pc,cpu.fault_pc,
                expected.cycles_remaining,cpu.cycles_remaining,expected_events,events);
        return 0;
    }
    return 1;
}

int main(void)
{
    static const u32 bases[]={0,1,0x200,0x201,0xfffc,0xffff,0xfe000200,0x00fffffe};
    static const M68kSize sizes[]={SIZE_BYTE,SIZE_WORD,SIZE_LONG};
    static const unsigned extensions[]={0,0x8001,0x3008,0x9800};
    for(unsigned i=0;i<sizeof(initial);i++)initial[i]=(u8)(i*17u+37u);
    for(unsigned i=0;i<64;i++)put32(i*4,0x400);
    for(unsigned ext=0;ext<sizeof(extensions)/sizeof(*extensions);++ext) {
        put16(0x100,extensions[ext]);put16(0x102,0x0200);
        for(unsigned kind=VALUE;kind<=ADDRESS;++kind)
        for(int mode=0;mode<8;mode++)for(int reg=0;reg<8;reg++)
        for(unsigned sz=0;sz<sizeof(sizes)/sizeof(*sizes);sz++)
        for(unsigned obs=0;obs<7;obs++) {
            u32 base=bases[((unsigned)(mode+reg)+sz+obs+ext) & 7u];
            if(!compare(kind,mode,reg,sizes[sz],ext+obs,obs,base))return 1;
        }
    }
    if(!scalar_calls) { ++failures;fprintf(stderr,"FAIL scalar EA fast API has no activity\n"); }
    printf("scalar EA: %u complete-state cases, %u scalar calls, %u failures\n",cases,scalar_calls,failures);
    return failures!=0;
}
