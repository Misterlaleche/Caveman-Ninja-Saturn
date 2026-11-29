/* Isolated diagnostic only: PC/register/object setup, original ROM unchanged.
 * Measures the original core's per-iteration budget for a candidate fusion. */
#include "board.h"
#include <stdio.h>
#include <stdlib.h>
static unsigned char program[CN_PROGRAM_BYTES];
int main(int argc,char **argv)
{
    if(argc!=2)return 2;
    FILE *f=fopen(argv[1],"rb");
    if(!f||fread(program,1,sizeof(program),f)!=sizeof(program))return 2;
    fclose(f);
    for(unsigned flip=0;flip<2;flip++)for(unsigned attr=0;attr<2;attr++){
        unsigned source=0x4000;
        for(;source<0x5000;source+=2)if((program[source+1]!=0)==(attr!=0))break;
        if(source==0x5000)return 3;
        board_reset(program,CN_DEFAULT_DIP);
        cpu.pc=flip?0x32f0:0x3294;cpu.ppc=0;cpu.sr=0x271f;cpu.cycles_remaining=10000;
        cpu.a_regs[0].l=0x184e16;cpu.a_regs[2].l=0x1a4000;cpu.a_regs[3].l=source;
        cpu.d_regs[0].l=0xabcd0001;cpu.d_regs[1].l=0x87654321;cpu.d_regs[6].l=0x1234;
        board.ram[0xe16/2]=0xc512;board.ram[(0xe16+0x30)/2]=0x0102;board.ram[(0xe16+0x32)/2]=0x0201;
        unsigned entry=cpu.pc,instructions=0;
        do{m68k_step(&cpu);++instructions;if(instructions>32)return 4;}while(cpu.pc!=entry);
        printf("entry=%06x,attribute_override=%u,rom_record=%06x,instructions=%u,cycles=%d,d0=%08x,d1=%08x,sr=%04x,sprite=%04x/%04x/%04x/%04x\n",entry,attr,source,instructions,10000-cpu.cycles_remaining,cpu.d_regs[0].l,cpu.d_regs[1].l,cpu.sr,board.sprites[0],board.sprites[1],board.sprites[2],board.sprites[3]);
    }
    return 0;
}
