/* Compare one real profiled instruction, including hidden CPU metadata.
 * The pre-implementation control deliberately executes the existing path. */
#include "board.h"
#include <stdio.h>
#include <string.h>
#ifndef CN_NATIVE_ROUTINES_API
static unsigned board_native_routine_instructions;
static void board_set_native_routines(int enabled){(void)enabled;}
#endif
static unsigned char rom[CN_PROGRAM_BYTES];
typedef struct {M68kCpu cpu;Board board;BoardDevices devices;} Result;
static Result expected,actual;
static void run(int enabled,Result *out)
{
    board_reset(rom,CN_DEFAULT_DIP);
    board_set_fast_polls(0);board_set_native_blocks(0);
    board_set_slice_exec(1);board_set_native_routines(enabled);
    cpu.pc=0x3118;cpu.sr=0x201f;cpu.a_regs[0].l=0x184100;
    cpu.d_regs[1].l=0x12345678;cpu.fault_pc=0xdeadface;
    board.ram[(0x10a)/2]=0x8000;
    board_begin_scanline(8);board_execute_cycles(1);
    memset(out,0,sizeof(*out));out->cpu=cpu;
    memset(out->cpu.fault_trap,0,sizeof(out->cpu.fault_trap));
    out->board=board;board_get_devices(&out->devices);
}
int main(void)
{
    FILE *f=fopen("data/regions/maincpu.bin","rb");
    if(!f||fread(rom,1,sizeof(rom),f)!=sizeof(rom))return 2;
    fclose(f);run(0,&expected);run(1,&actual);
    if(memcmp(&expected,&actual,sizeof(expected))){fputs("FAIL: translated instruction differs from reference state\n",stderr);return 1;}
    if(!board_native_routine_instructions){fputs("FAIL: no native instruction replaced the interpreted display instruction\n",stderr);return 1;}
    printf("Native display smoke: exact state, %u native instructions\n",board_native_routine_instructions);return 0;
}
