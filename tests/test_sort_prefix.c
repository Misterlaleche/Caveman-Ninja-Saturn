/* Link with -Wl,--wrap=m68k_exec_move without LTO. The wrapper counts real
 * interpreted MOVEs without installing a CPU hook that disables fusion. */
#define main full_sort_suite_main
#include "test_native_sort.c"
#undef main
void __real_m68k_exec_move(M68kCpu *,u16);
static unsigned loads,stores;
void __wrap_m68k_exec_move(M68kCpu *c,u16 opcode)
{
    if(c->ppc==0x25d28)++loads;
    if(c->ppc==0x25d6c)++stores;
    __real_m68k_exec_move(c,opcode);
}
static void dirty_latches(void)
{
    cpu.fault_bus_word=0x1234;cpu.fault_bus_word_valid=true;
    cpu.fault_pc=0x324567;cpu.fault_pc_valid=true;
    cpu.fault_address=0xabcdef;cpu.fault_ir=0xca93;cpu.fault_ssw=0xa5ce;
    cpu.exception_thrown=4;cpu.fault_program_access=true;
    cpu.in_address_error=true;cpu.in_bus_error=true;cpu.fault_valid=true;
    cpu.group0_fault=true;cpu.fault_trap_active=true;cpu.memory_callback_state=2;
    cpu.operand_program_space=true;
}
static void boundary(unsigned mode,unsigned cost,int delta,unsigned flags,int dirty)
{
    SortCase t={.mode=mode,.count=2,.flags=flags,.budget=cost+delta+7,.debt=-7};
    M68kCpu reference;Board expected_board;BoardDevices expected_devices;
    for(int native=0;native<=1;native++){
        setup(&t,native);
        if(dirty)dirty_latches();
        loads=stores=0;
        board_execute_cycles((int)t.budget);
        M68kCpu result=cpu;memset(result.fault_trap,0,sizeof(result.fault_trap));
        BoardDevices devices;board_get_devices(&devices);
        if(!native){
            reference=result;expected_board=board;expected_devices=devices;
            CHECK("reference enters key load",loads==1);
        }else{
            CHECK("complete CPU including dirty latches and debt agrees",!memcmp(&reference,&result,sizeof(result)));
            CHECK("both object byte lanes and devices agree",!memcmp(&expected_board,&board,sizeof(board)) && !memcmp(&expected_devices,&devices,sizeof(devices)));
            CHECK("partial work never counts a complete native comparison",board_native_iterations[CN_NATIVE_OBJECT_SORT]==0);
            if(!dirty)CHECK("bounded tail also replaces budget-limited key loads",loads==0);
        }
        if(!native || dirty)
            CHECK("unguarded fallback interprets first store at its original boundary",stores==(unsigned)(delta>0));
        else
            CHECK("bounded native tail owns the first store",stores==0);
        if(delta==1){
            CHECK("first MOVE leaves correct PC, IR and signed debt",cpu.ppc==0x25d6c && cpu.ir==0x14c1 && cpu.pc==0x25d6e && cpu.cycles_remaining==-7);
            CHECK("earlier logical shifts clear X before first store",!(cpu.sr&M68K_SR_X));
        }
    }
}
int main(void)
{
    const unsigned costs[]={138,146,220,226,226};
    prepare_rom();
    for(unsigned mode=0;mode<5;mode++)for(int delta=-1;delta<=12;delta++)
    for(unsigned flags=0;flags<32;flags+=31)for(int dirty=0;dirty<2;dirty++)
        boundary(mode,costs[mode],delta,flags,dirty);
    printf("sort prefix: %u checks, %u failures\n",checks,failures);
    return failures!=0;
}
