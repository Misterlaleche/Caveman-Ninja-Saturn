/* A transparent word-bus counter distinguishes opcode reads from immediate
 * reads. This direct-API fixture explicitly supplies its immutable mapping. */
#include "board.h"
#include <stdio.h>
static u8 rom[CN_PROGRAM_BYTES];
static unsigned reads, address, failures;
static M68kRead16Callback board_read;
static u16 instrument(M68kCpu *c,u32 a)
{
    ++reads;
    address=a;
    return board_read(c,a);
}
static void check(const char *name,int condition)
{
    if(!condition){fprintf(stderr,"FAIL %s\n",name);++failures;}
}
int main(void)
{
    /* MOVE.W #$1234,D0 at the last complete word of a shorter ROM view. */
    rom[0x100]=0x30;rom[0x101]=0x3c;
    rom[0x102]=0x12;rom[0x103]=0x34;
    const u32 sizes[]={0,1,0x101,0x102,0x104};
    const unsigned expected_reads[]={2,2,2,1,1};
    for(unsigned i=0;i<sizeof(sizes)/sizeof(*sizes);i++){
        board_reset(rom,CN_DEFAULT_DIP);
        board_read=cpu.read16_cb;cpu.read16_cb=instrument;
        cpu.pc=0xfe000100;reads=0;address=0;
#ifdef CN_ROM_FETCH_RED_CONTROL
        int cycles=m68k_execute_sliced(&cpu,1,0);
#else
        int cycles=m68k_execute_sliced_rom(&cpu,1,0,rom,sizes[i]);
#endif
        check("immediate value",cpu.d_regs[0].l==0x1234);
        check("raw PC alias survives both words",cpu.pc==0xfe000104);
        check("MOVE.W immediate cost and debt",cycles==8 && cpu.cycles_remaining==-7);
        check("only the opcode word may bypass the bus",reads==expected_reads[i]);
        check("extension always uses original word bus",address==0x102);
    }
    printf("ROM fetch contract: %u failures\n",failures);
    return failures!=0;
}
