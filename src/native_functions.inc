/* R11 complete active movement and collision bodies. Each family resumes
 * through the original guest PC/registers/stack, so a scanline boundary or
 * an unsupported access can return directly to the ordinary CPU. */
static unsigned char native_functions_enabled;

static int native_function_allowed(void)
{
    return native_functions_enabled && native_routines_enabled &&
        execution_is_unobserved() && cpu.int_ack==interrupt_ack &&
        !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
        !cpu.operand_program_space && !cpu.fault_bus_word_valid;
}

#include "native_movement.inc"
#include "native_collision.inc"
#include "native_objects.inc"
#include "native_maps.inc"
#include "native_velocity.inc"

static unsigned char native_bodies_enabled;
unsigned board_native_body_chains,board_native_body_links;

/* Stay in native code across a caller, its translated behavior and the
 * existing movement/collision kernels. Every family publishes an ordinary
 * guest PC and real stack. No host continuation survives a slice boundary. */
static CN_FUSION_NOINLINE int fuse_native_bodies(void)
{
    unsigned completed=0;
    do {
        int progressed=0;
        if(cpu.pc-0x3354au<0x124u)progressed=fuse_native_object_walk();
        if(!progressed && native_objects_entry(cpu.pc))progressed=fuse_native_objects();
        if(!progressed && cpu.pc-0x22a38u<0x162u && native_maps_entry(cpu.pc))
            progressed=fuse_native_maps();
        if(!progressed && native_velocity_entry(cpu.pc))progressed=fuse_native_velocity();
        if(!progressed && cpu.pc-0x10e06u<0x67eu){
            if(cpu.pc==0x1145au)progressed=fuse_native_tile_query();
            if(!progressed)progressed=fuse_native_movement();
        }else if(!progressed && cpu.pc-0x11e20u<0x2c4u){
            if(cpu.pc==0x11e44u)progressed=fuse_native_object_walk();
            if(!progressed)progressed=fuse_native_collision();
        }
        if(!progressed)break;
        ++completed;
    }while(cpu.cycles_remaining>0);
    if(!completed)return 0;
    ++board_native_body_chains;
    board_native_body_links+=completed-1u;
    return 1;
}

static void prepare_native_functions(void)
{
    prepare_native_movement();prepare_native_collision();
    prepare_native_objects();prepare_native_maps();prepare_native_velocity();
    board_native_objects_instructions=board_native_objects_entries=board_native_objects_dispatches=0;
    board_native_maps_instructions=board_native_maps_entries=board_native_maps_dispatches=0;
    board_native_velocity_instructions=board_native_velocity_entries=board_native_velocity_dispatches=0;
    board_native_body_chains=board_native_body_links=0;
    native_bodies_enabled=1;
    native_functions_enabled=1;
}

static inline int fuse_native_functions(void)
{
    /* Reject ordinary PCs before the callback/state guards or a function
     * prologue. R10's inactive scan and tile primitive retain first refusal. */
    if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
    if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
    if(native_bodies_enabled &&
       (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
        cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
    return 0;
}
