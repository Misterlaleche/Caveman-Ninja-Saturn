/* One original eight-byte palette expansion and its DBF. The block caller
 * has already checked enabled blocks and live CPU/callback observability.
 * Partial iterations and the RTS retain their existing interpreter owner. */
#define CN_NATIVE_PALETTE_COPY_IMPL 1
static unsigned char native_palette_copy_valid;
static unsigned native_palette_copy_iterations;
static void prepare_native_palette_copy(void)
{
    static const unsigned char signature[]={
        0x10,0xd1,0x10,0xd9,0x10,0xd9,0x10,0xd9,
        0x10,0xd1,0x10,0xd9,0x10,0xd9,0x10,0xd9,
        0x51,0xc8,0xff,0xee,0x4e,0x75};
    native_palette_copy_valid=memcmp(program+0x59au,signature,sizeof(signature))==0;
    native_palette_copy_iterations=0;
}
static CN_FUSION_NOINLINE int fuse_native_palette_copy(void)
{
    u32 source=cpu.a_regs[1].l,dest=cpu.a_regs[0].l;
    /* Eight MOVE.B operations cost 96; DBF must have positive budget to
     * begin. Byte operands may be odd, but both complete extents must fit
     * the canonical disjoint regions before the first mutation. */
    if(!native_palette_copy_valid || cpu.cycles_remaining<=96 ||
       source-0x184000u>0x4000u-6u || dest-0x19c000u>0x2000u-8u ||
       cpu.operand_program_space || cpu.fault_bus_word_valid)return 0;
#if CN_SLICE_EXEC
    if(!native_slice_callbacks_trusted)
#endif
        if(cpu.int_ack!=interrupt_ack || cpu.reset_cb || cpu.tas_cb || cpu.illg_cb)return 0;

    unsigned value=0;
    for(unsigned i=0;i<8;i++,dest++){
        value=native_sort_byte(source);
        u16 *word=&board.pal[(dest-0x19c000u)>>1],previous=*word;
        *word=(u16)((dest&1u)?(previous&0xff00u)|value:
                    (previous&255u)|(value<<8));
        /* Preserve each original effective byte write, including both
         * updates to one word and generation/epoch rollover. */
        board_palette_notify(previous^*word);
        if(i&3u)++source;
    }
    unsigned count=(cpu.d_regs[0].l-1u)&0xffffu;
    cpu.d_regs[0].l=(cpu.d_regs[0].l&0xffff0000u)|count;
    cpu.a_regs[0].l=dest;cpu.a_regs[1].l=source;
    cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&128u)?8u:0u));
    cpu.cycles_remaining-=count==0xffffu?110:106;
    native_block_finish(count==0xffffu?0x5aeu:0x59au,0x5aau,0x51c8u,0x5acu);
    ++native_palette_copy_iterations;
    return 1;
}
