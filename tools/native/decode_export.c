/* Offline bridge to the vendored MIT MC68000 decoder. No emulator runtime. */
#include "decode.h"
#include <stdio.h>
static unsigned char rom[0xc0000];
static uint16_t word(uint32_t a,int *ok)
{
    if(a>=sizeof(rom)-1){*ok=0;return 0;}
    return (uint16_t)((rom[a]<<8)|rom[a+1]);
}
static void ea(const ea_t *e)
{
    printf("{\"mode\":%d,\"reg\":%d,\"disp\":%d,\"xreg\":%d,\"xlong\":%d,\"value\":%u}",
        e->mode,e->reg,e->disp,e->xreg,e->xlong,e->value);
}
int main(int argc,char **argv)
{
    if(argc!=2)return 2;
    FILE *f=fopen(argv[1],"rb");
    if(!f||fread(rom,1,sizeof(rom),f)!=sizeof(rom))return 2;
    if(fgetc(f)!=EOF){fclose(f);return 2;}fclose(f);
    unsigned pc;
    while(scanf("%x",&pc)==1){
        insn_t i;if(m68k_decode(pc,word,&i))return 3;
        printf("{\"pc\":%u,\"opcode\":%u,\"op\":\"%s\",\"size\":%d,\"len\":%d,\"cond\":%d,\"target\":%u,\"data\":%d,\"shift_reg\":%d,\"src\":",
            pc,i.opcode,op_name(i.op),i.size,i.len,i.cond,i.target,i.data,i.shift_reg);
        ea(&i.src);printf(",\"dst\":");ea(&i.dst);puts("}");
    }
    return ferror(stdin)?4:0;
}
