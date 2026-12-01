/* Common World v4 coordinate lookup. The original code selects A2 and
 * performs the protection read before reaching this entry. */
static u8 native_tile_valid;
static void prepare_native_tile_query(void)
{
    static const u8 bytes[]={
        0x30,0x03,0xec,0x40,0x02,0x40,0xff,0xfc,0x32,0x02,
        0xe6,0x41,0x02,0x41,0xff,0xe0,0xd2,0x40,0x22,0x72,
        0x10,0x00,0x02,0x43,0x00,0xf0,0xe4,0x4b,0x02,0x42,
        0x00,0xf0,0xe5,0x4a,0xd4,0x43,0x2e,0x31,0x20,0x00
    };
    native_tile_valid=memcmp(program+0x1145au,bytes,sizeof(bytes))==0;
}
static CN_FUSION_NOINLINE int fuse_native_tile_query(void)
{
    /* Retire the complete fourteen instructions. The interpreter can stop
     * at any intermediate instruction if this slice has fewer cycles. */
    if(cpu.pc!=0x1145au || !native_tile_valid || cpu.cycles_remaining<134 ||
       !native_kernel_allowed())return 0;
    u16 x=cpu.d_regs[3].w,y=cpu.d_regs[2].w;
    u16 column=(u16)(((u32)(s32)(s16)x>>6)&0xfffcu);
    u16 row=(u16)(((u32)(s32)(s16)y>>3)&0xffe0u);
    u16 cell=(u16)(row+column);
    u32 table=cpu.a_regs[2].l;
    u32 table_address=table+(u32)(s32)(s16)cell;
    if(table>0xffffffu || !native_memory_ok(table_address,4,0))return 0;
    u32 tiles=native_read(table_address,4);
    u16 tile_x=(x&0xf0u)>>2;
    u16 tile_offset=(u16)(((y&0xf0u)<<2)+tile_x);
    u32 tile_address=tiles+tile_offset;
    if(tiles>0xffffffu || !native_memory_ok(tile_address,4,0))return 0;
    u32 value=native_read(tile_address,4);

    cpu.d_regs[0].w=column;cpu.d_regs[1].w=cell;
    cpu.d_regs[2].w=tile_offset;cpu.d_regs[3].w=tile_x;
    cpu.a_regs[1].l=tiles;cpu.d_regs[7].l=value;
    /* Final ADD.W of two nonnegative fields cannot carry into X. MOVE.L
     * sets N/Z from the tile value and clears V/C, preserving that zero X. */
    cpu.sr=(u16)((cpu.sr&~31u)|(value==0?4u:0u)|(value>>31?8u:0u));
    native_kernel_finish(0x11482u,0x1147eu,0x2e31u,0x11480u,1,cpu.cycles_remaining-134);
    board_native_kernel_instructions[CN_KERNEL_TILE_QUERY]+=14;
    return 1;
}
