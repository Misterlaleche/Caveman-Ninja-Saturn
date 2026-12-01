/* R12 admission/retirement contract, using the original independent fixture. */
#include "board.h"
static unsigned poison;
static void tail_execute(int cycles);
#define board_execute_cycles tail_execute
#define main legacy_sprite_suite_main
#include "test_native_sprite.c"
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
    for(poison=0;poison<2;poison++)
    for(unsigned flip=0;flip<2;flip++)for(unsigned variant=0;variant<2;variant++)
    for(unsigned count=0;count<2;count++)for(unsigned flags=0;flags<32;flags++)
    for(unsigned debt=0;debt<=17;debt+=17){
        SpriteCase t=normal_case(flip);t.variant=variant;t.count=count;
        t.flags=flags;t.debt=debt;
        unsigned prefix=(flip?300u:272u)+(variant?14u:0u)-10u;
        t.budget=prefix+debt;compare(t,0);
        ++t.budget;
        if(compare(t,1)!=1){fputs("exactly one packet must retire\n",stderr);return 1;}
        if(cpu.ppc!=(flip?0x334au:0x32e4u)||cpu.ir!=0x51c8u||
           cpu.pc!=(count?(flip?0x32f0u:0x3294u):(flip?0x334eu:0x32e8u))||
           cpu.cycles_remaining!=(count?-9:-13)){
            fputs("packet final DBF metadata/debt differs\n",stderr);return 1;
        }
    }
    printf("R12 sprite tails: %u exact differential cases\n",checks);
    return 0;
}
