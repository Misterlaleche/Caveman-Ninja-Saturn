#include "board.h"
#include <stdio.h>
#include <stdlib.h>
static unsigned char program[CN_PROGRAM_BYTES];
int main(int argc,char **argv){
    if(argc!=2)return 2;
    FILE *rom=fopen(argv[1],"rb");
    if(!rom||fread(program,1,sizeof(program),rom)!=sizeof(program))return 2;
    fclose(rom);
    for(unsigned type=0;type<2;++type) for(unsigned count=0;count<2;++count) {
        board_reset(program,CN_DEFAULT_DIP);
        cpu.pc=type?0x3366c:0x315a;
        cpu.a_regs[3].l=0x18749a;
        cpu.a_regs[0].l=0x186516;
        cpu.d_regs[4].l=0xdead0000u+count;
        cpu.d_regs[0].l=0xbeef0000u+count;
        cpu.cycles_remaining=1000;
        cpu.sr=0x201f;
        unsigned total=type?4:9;
        for(unsigned i=0;i<total;++i) {
            unsigned ip=cpu.pc, before=cpu.cycles_remaining;
            m68k_step(&cpu);
            printf("count=%u pc=%06x next=%06x cycles=%u left=%d sr=%04x d0=%08x a0=%08x d4=%08x a3=%08x\n",count,ip,cpu.pc,before-cpu.cycles_remaining,cpu.cycles_remaining,cpu.sr,cpu.d_regs[0].l,cpu.a_regs[0].l,cpu.d_regs[4].l,cpu.a_regs[3].l);
        }
    }
}
