/* Limited semantic comparison against the existing Rocket 68 core.
 * No Neo Geo board, dispatcher, ROM loader or emulator runtime is imported. */
#include <neogeorecomp/cpu.h>
#include <neogeorecomp/bus.h>
#include "core/include/m68k.h"
#include "samples.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
ng_cpu_t ng_cpu;
int64_t ng_cycles,ng_next_event;
uint64_t ng_icount;
uint8_t *ng_rmap[256],*ng_wmap[256];
extern void (*const spike_cases[])(void);
static uint8_t native_memory[65536],reference_memory[65536];
typedef struct { uint32_t addr,value,write,size; } Event;
typedef struct { Event events[8]; unsigned count,reads,writes; uint16_t value; } TestBus;
static TestBus nb,rb;
static uint32_t read_io(TestBus *b,uint32_t a,unsigned size) {
 if(b->count>=8) abort();
 uint32_t v=b->value; b->events[b->count++]=(Event){a,v,0,size}; b->reads++; return v;
}
static void write_io(TestBus *b,uint32_t a,uint32_t v,unsigned size) {
 if(b->count>=8) abort();
 b->events[b->count++]=(Event){a,v,1,size}; b->writes++;
}
uint8_t ng_r8_slow(uint32_t a){return (uint8_t)read_io(&nb,a,1);}
uint16_t ng_r16_slow(uint32_t a){return (uint16_t)read_io(&nb,a,2);}
void ng_w8_slow(uint32_t a,uint8_t v){write_io(&nb,a,v,1);}
void ng_w16_slow(uint32_t a,uint16_t v){write_io(&nb,a,v,2);}
static u8 rr8(M68kCpu*c,u32 a){(void)c;return a<65536?reference_memory[a]:(u8)read_io(&rb,a,1);}
static u16 rr16(M68kCpu*c,u32 a){(void)c;return a<65535?(u16)((reference_memory[a]<<8)|reference_memory[a+1]):(u16)read_io(&rb,a,2);}
static u32 rr32(M68kCpu*c,u32 a){return ((u32)rr16(c,a)<<16)|rr16(c,a+2);}
static void rw8(M68kCpu*c,u32 a,u8 v){(void)c;if(a<65536)reference_memory[a]=v;else write_io(&rb,a,v,1);}
static void rw16(M68kCpu*c,u32 a,u16 v){(void)c;if(a<65535){reference_memory[a]=v>>8;reference_memory[a+1]=(u8)v;}else write_io(&rb,a,v,2);}
static void rw32(M68kCpu*c,u32 a,u32 v){rw16(c,a,(u16)(v>>16));rw16(c,a+2,(u16)v);}
int main(void) {
 static const uint32_t values[8]={0,1,0xffff,0x7fff,0x8000,0xffffffff,0x7fffffff,0x80000000};
 static const uint8_t flags[8]={0,0x10,0x1f,4,0xb,1,0x1a,0x15};
 unsigned total=0,failures=0,timing_failures=0,reads=0,writes=0;
 printf("{\"cases\":[");
 for(size_t i=0;i<SPIKE_COUNT;i++){
  unsigned bad=0,tbad=0; int min_cycles=1000,max_cycles=0;
  for(unsigned j=0;j<8;j++){
   M68kCpu ref;
   memset(native_memory,0,sizeof(native_memory));
   for(unsigned k=0;k<spike_samples[i].nwords;k++){
    native_memory[SPIKE_PC+2*k]=(uint8_t)(spike_samples[i].words[k]>>8);
    native_memory[SPIKE_PC+2*k+1]=(uint8_t)spike_samples[i].words[k];
   }
   native_memory[0x8000]=(uint8_t)(values[j]>>8);native_memory[0x8001]=(uint8_t)values[j];
   memcpy(reference_memory,native_memory,sizeof(native_memory));
   memset(&ng_cpu,0,sizeof(ng_cpu)); memset(&nb,0,sizeof(nb));memset(&rb,0,sizeof(rb));
   nb.value=rb.value=(uint16_t)(values[j]^0xa55a);
   m68k_init(&ref,reference_memory,sizeof(reference_memory));
   ref.read8_cb=rr8;ref.read16_cb=rr16;ref.read32_cb=rr32;
   ref.write8_cb=rw8;ref.write16_cb=rw16;ref.write32_cb=rw32;
   ref.sr=(uint16_t)(0x2000|flags[j]);ref.pc=SPIKE_PC;
   ref.cycles_remaining=1000;ref.target_cycles=1000;
   ng_cpu.s=1;ng_set_ccr(flags[j]);ng_cpu.pc=SPIKE_PC;
   for(unsigned k=0;k<8;k++){
    ng_cpu.d[k]=ref.d_regs[k].l=0x11223344u+k*0x01010101u;
    ng_cpu.a[k]=ref.a_regs[k].l=0x8000u+k*0x100u;
   }
   ng_cpu.d[0]=ref.d_regs[0].l=values[j];
   ng_cpu.a[7]=ref.a_regs[7].l=0x9000u;
   memset(ng_rmap,0,sizeof(ng_rmap));memset(ng_wmap,0,sizeof(ng_wmap));
   ng_rmap[0]=ng_wmap[0]=native_memory;
   ng_cycles=0;ng_icount=0;ng_next_event=1000;
   spike_cases[i]();m68k_step(&ref);
   int semantic_bad=ng_cpu.pc!=ref.pc || ng_get_sr()!=ref.sr || ng_cpu.stopped!=ref.stopped || ng_icount!=1;
   for(unsigned k=0;k<8;k++)
    semantic_bad|=ng_cpu.d[k]!=ref.d_regs[k].l || ng_cpu.a[k]!=ref.a_regs[k].l;
   semantic_bad|=memcmp(native_memory,reference_memory,sizeof(native_memory))!=0;
   semantic_bad|=nb.count!=rb.count || nb.reads!=rb.reads || nb.writes!=rb.writes;
   if(nb.count==rb.count) semantic_bad|=memcmp(nb.events,rb.events,nb.count*sizeof(Event))!=0;
   int ref_cycles=1000-ref.cycles_remaining;
   int timing_bad=ng_cycles!=ref_cycles;
   if(ref_cycles<min_cycles)min_cycles=ref_cycles;if(ref_cycles>max_cycles)max_cycles=ref_cycles;
   if(semantic_bad||timing_bad)fprintf(stderr,"%s variant %u: semantics=%d cycles native=%lld reference=%d PC native=%x reference=%x SR native=%x reference=%x\n",spike_samples[i].name,j,semantic_bad,(long long)ng_cycles,ref_cycles,ng_cpu.pc,ref.pc,ng_get_sr(),ref.sr);
   bad+=(unsigned)semantic_bad;tbad+=(unsigned)timing_bad;
   reads+=nb.reads;writes+=nb.writes;total++;
  }
  failures+=bad;timing_failures+=tbad;
  printf("%s{\"name\":\"%s\",\"variants\":8,\"semantic_failures\":%u,\"timing_calibration_mismatches\":%u,\"reference_cycles_min\":%d,\"reference_cycles_max\":%d}",i?",":"",spike_samples[i].name,bad,tbad,min_cycles,max_cycles);
 }
 printf("],\"total_cases\":%u,\"semantic_failures\":%u,\"timing_calibration_mismatches\":%u,\"mmio_reads\":%u,\"mmio_writes\":%u}\n",total,failures,timing_failures,reads,writes);
 return failures||timing_failures?1:0;
}
