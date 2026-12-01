/* R12 admission/retirement contract, using the original independent fixture. */
#include "board.h"
static unsigned poison;
static void tail_execute(int cycles);
#define board_execute_cycles tail_execute
#define main legacy_sort_suite_main
#include "test_native_sort.c"
#undef main
#undef board_execute_cycles
static void tail_execute(int cycles)
{
    if(poison){
        cpu.fault_bus_word=0x1234;cpu.fault_bus_word_valid=true;
        cpu.fault_pc=0x324567;cpu.fault_pc_valid=true;
        cpu.fault_address=0xabcdef;cpu.fault_ir=0xca93;cpu.fault_ssw=0xa5ce;
        cpu.exception_thrown=4;cpu.fault_program_access=true;
        cpu.in_address_error=true;cpu.in_bus_error=true;cpu.fault_valid=true;
        cpu.group0_fault=true;cpu.fault_trap_active=true;cpu.memory_callback_state=2;
        cpu.operand_program_space=true;
    }
    board_execute_cycles(cycles);
}
int main(void)
{
    prepare_rom();
    const unsigned prefix[]={162,170,244,250,250};
    for(poison=0;poison<2;poison++)
    for(unsigned mode=0;mode<5;mode++)for(unsigned count=1;count<=2;count++)
    for(unsigned flags=0;flags<32;flags++)for(unsigned debt=0;debt<=17;debt+=17){
        SortCase t={.mode=mode,.count=count,.flags=flags,
                    .budget=prefix[mode]+debt,.debt=-(int)debt};
        if(!compare(&t,0,1))return 1;
        ++t.budget;
        if(!compare(&t,1,0))return 1;
        CHECK("exactly one completed adjacent comparison",board_native_iterations[CN_NATIVE_OBJECT_SORT]==1);
        CHECK("last original instruction is BNE",cpu.ppc==0x25d74u && cpu.ir==0x66aeu);
        CHECK("branch outcome follows count",cpu.pc==(count==1?0x25d76u:0x25d24u));
        CHECK("final instruction retains exact negative debt",cpu.cycles_remaining==(count==1?-7:-9));
    }
    printf("R12 sort tails: %u checks, %u failures\n",checks,failures);
    return failures?1:0;
}
