/* R10 compact operations; the complete interpreter remains the fallback.
 * This file follows native_routines.inc, sharing its checked plain-memory
 * access helpers and flag arithmetic without changing the generated path. */
static unsigned char native_kernels_enabled;

static int native_kernel_allowed(void)
{
    return native_kernels_enabled && native_routines_enabled &&
        execution_is_unobserved() && cpu.int_ack==interrupt_ack &&
        !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
        !cpu.operand_program_space && !cpu.fault_bus_word_valid;
}
static inline void native_kernel_finish(u32 pc,u32 ppc,u16 ir,u32 fault_pc,
                                       int fault_pc_valid,int remaining)
{
    cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
    cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
    cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
    cpu.fault_program_access=false;cpu.fault_valid=false;cpu.group0_fault=false;
    cpu.fault_trap_active=false;cpu.memory_callback_state=0;
}

#include "native_polls.inc"
#include "native_object_walk.inc"
#include "native_tile_query.inc"

static void prepare_native_kernels(void)
{
    prepare_native_object_walk();prepare_native_tile_query();
    native_kernels_enabled=1;
}

static inline int fuse_native_kernels(void)
{
    if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
    if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
    if(cpu.pc==0x1145au)return fuse_native_tile_query();
    return 0;
}
