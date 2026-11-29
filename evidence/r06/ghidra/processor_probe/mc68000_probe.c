/* Independent MC68000 interpreter: untaken BNE, then its following NOP. */
#include "core/include/m68k.h"
#include <stdio.h>
#include <string.h>
int main(void) {
    unsigned char memory[4096]={0};
    const unsigned char fixture[]={0x66,0xff,0x4e,0x71,0x4e,0x75};
    M68kCpu cpu;
    memcpy(memory+0x100,fixture,sizeof(fixture));
    m68k_init(&cpu,memory,sizeof(memory));
    cpu.pc=0x100; cpu.sr=M68K_SR_S|M68K_SR_Z; cpu.a_regs[7].l=0x800;
    m68k_step_ex(&cpu,false);
    unsigned after_branch=cpu.pc, opcode=cpu.ir, branch_fault=cpu.exception_thrown;
    m68k_step_ex(&cpu,false);
    printf("{\"model\":%u,\"opcode\":%u,\"after_branch\":%u,"
           "\"after_nop\":%u,\"branch_exception\":%u,\"final_exception\":%u}\n",
           (unsigned)cpu.model,opcode,after_branch,cpu.pc,branch_fault,(unsigned)cpu.exception_thrown);
    return 0;
}
