/* Keep consecutive original sprite helpers in this slice. Their real guest
 * stack, metadata publication, guards and independent runtime gates remain
 * authoritative; no host continuation or new instruction body is introduced. */
static CN_FUSION_NOINLINE int fuse_native_sprite_chain(void)
{
    unsigned completed=0;
    do {
        int progressed=0;
        switch(cpu.pc){
        /* The driver has first refusal at precisely its existing entries. */
        case 0x3172:case 0x3176:case 0x317a:case 0x3180:case 0x3186:case 0x318c:
        case 0x313c:case 0x3268:case 0x32ee:case 0x3380:
            progressed=fuse_native_sprite_driver();break;
#if CN_NATIVE_BLOCKS
        /* Existing bulk work retains priority over the generated resumes. */
        case 0x315a:case 0x3294:case 0x32f0:
            progressed=fuse_native_iterations();break;
#endif
        }
        if(!progressed)progressed=fuse_native_routines();
        if(!progressed)break;
        completed=1;
        /* Every accepted helper consumes real cycles. A refused suffix is
         * left at its original PC for the outer hot/interpreter fallback. */
    }while(cpu.cycles_remaining>0 && cpu.pc-0x3118u<0x2e8u &&
           native_dispatch_entry(cpu.pc));
    return (int)completed;
}
