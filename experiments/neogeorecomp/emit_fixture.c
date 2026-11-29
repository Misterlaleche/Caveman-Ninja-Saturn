/* Isolated adapter for the unmodified MIT neogeorecomp decoder/emitter. */
#include "vendor/tools/m68krecomp/recomp.h"
#include "samples.h"
#include <stdlib.h>
static const SpikeSample *current;
static uint16_t read_word(uint32_t a, int *ok) {
 if ((a & 1) || a < SPIKE_PC || (a-SPIKE_PC)/2 >= current->nwords) { *ok=0; return 0; }
 return current->words[(a-SPIKE_PC)/2];
}
int rc_in_routine(const rc_ctx_t *ctx, uint32_t addr) {
 (void)ctx; (void)addr; return 0; /* Exactly one instruction per function. */
}
int rc_base_cycles(uint16_t opcode) {
 for (size_t i=0;i<SPIKE_COUNT;i++)
  if (spike_samples[i].words[0]==opcode) return spike_samples[i].base_cycles;
 fprintf(stderr,"unsupported timing opcode %04x\n",opcode); abort();
}
int main(int argc,char **argv) {
 if(argc!=2) return 2;
 FILE *o=fopen(argv[1],"w"); if(!o) return 3;
 fprintf(o,"/* Generated from synthetic fixtures by neogeorecomp at af96b2b4. */\n");
 fprintf(o,"#include <neogeorecomp/cpu.h>\n#include <neogeorecomp/bus.h>\n");
 printf("{\"samples\":[");
 for(size_t i=0;i<SPIKE_COUNT;i++) {
  current=&spike_samples[i]; insn_t in; rc_ctx_t ctx={SPIKE_PC,NULL,0};
  if(m68k_decode(SPIKE_PC,read_word,&in)!=0 || in.len!=(int)(current->nwords*2) || in.op==OP_ILLEGAL) return 4;
  fprintf(o,"void spike_case%zu(void) {\n",i);
  rc_emit_insn(o,&ctx,&in);
  fprintf(o,"CPU.pc=0x%06Xu;\n}\n",SPIKE_PC+(unsigned)in.len);
  printf("%s{\"name\":\"%s\",\"opcode\":\"%04x\",\"decoded\":\"%s\",\"bytes\":%d,\"base_cycles\":%d}",i?",":"",current->name,in.opcode,op_name(in.op),in.len,current->base_cycles);
 }
 fprintf(o,"void (*const spike_cases[])(void)={");
 for(size_t i=0;i<SPIKE_COUNT;i++) fprintf(o,"%sspike_case%zu",i?",":"",i);
 fprintf(o,"};\n"); fclose(o); puts("]}"); return 0;
}
