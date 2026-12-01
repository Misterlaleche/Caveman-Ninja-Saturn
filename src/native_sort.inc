/* Original World ver4 adjacent object-ordering pass. Included only with
 * CN_NATIVE_BLOCKS, after the ordinary board memory accessors. The caller
 * requires execution_is_unobserved() before entering this block. */
/* Completed iterations publish the exact original instruction boundary. */
static inline void native_block_finish(u32 pc,u32 ppc,u16 ir,u32 fault_pc)
{
    cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;
    cpu.fault_pc=fault_pc;cpu.fault_pc_valid=false;
    cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
    cpu.fault_program_access=false;cpu.fault_valid=false;cpu.group0_fault=false;
    cpu.fault_trap_active=false;cpu.memory_callback_state=0;
    /* Both loops execute successful MOVE stores, clearing only validity. */
    cpu.fault_bus_word_valid=false;
}
static void prepare_native_object_sort(void)
{
    static const unsigned char signature[]={
        0x74,0x00,0x76,0x00,0x14,0x12,0x16,0x13,0x12,0x02,0x48,0x41,
        0x12,0x03,0xe5,0x8a,0xe5,0x8b,0x28,0x70,0x20,0x00,0x2a,0x70,
        0x30,0x00,0x14,0x2c,0x00,0x1f,0x16,0x2d,0x00,0x1f,0xb4,0x03,
        0x65,0x00,0x00,0x20,0x66,0x00,0x00,0x1e,0x34,0x2c,0x00,0x1a,
        0x48,0x42,0x34,0x2c,0x00,0x3a,0x36,0x2d,0x00,0x1a,0x48,0x43,
        0x36,0x2d,0x00,0x3a,0xb6,0x82,0x65,0x00,0x00,0x04,0x48,0x41,
        0x14,0xc1,0x48,0x41,0x16,0xc1,0x53,0x00,0x66,0xae,0x4e,0x75};
    native_signature_valid[CN_NATIVE_OBJECT_SORT]=
        memcmp(program+0x25d24u,signature,sizeof(signature))==0;
}
static unsigned native_sort_byte(unsigned address)
{
    unsigned word=board.ram[(address-0x184000u)>>1];
    return (address&1u)?word&255u:word>>8;
}
static void native_sort_write_byte(unsigned address,unsigned value)
{
    unsigned short *word=&board.ram[(address-0x184000u)>>1];
    *word=(unsigned short)((address&1u)?
        (*word&0xff00u)|(value&255u):(*word&255u)|((value&255u)<<8));
}
static u32 native_sort_pointer(unsigned index)
{
    const unsigned char *p=program+0x36feu+index*4u;
    return ((u32)p[0]<<24)|((u32)p[1]<<16)|((u32)p[2]<<8)|p[3];
}
static u32 native_sort_swap(u32 value)
{return (value<<16)|(value>>16);}
static int fuse_native_object_sort(void)
{
    /* An interior comparison costs 172..260 cycles. Its common suffix
     * at 25d6c (MOVE.B, SWAP, MOVE.B, SUBQ.B, BNE taken) costs 34. */
    const unsigned suffix_cycles=34;
    if(!native_signature_valid[CN_NATIVE_OBJECT_SORT] || cpu.cycles_remaining<=172-(int)suffix_cycles)
        return 0;
    unsigned count=cpu.d_regs[0].l&255u;
    u32 left=cpu.a_regs[2].l,right=cpu.a_regs[3].l;
    if(!count || count>76u || cpu.a_regs[0].l!=0x36feu ||
       left<0x18749au || left>0x1874e5u || right!=left+1u ||
       count>0x1874e6u-left)return 0;
    unsigned first=native_sort_byte(left),second=native_sort_byte(right);
    if(first>76u || second>76u)return 0;

    /* Read the actual immutable table every iteration. A changed table is
     * valid if its addresses remain ordinary RAM; never assume its original
     * 128-byte object layout or silently apply the board's 24-bit bus mask. */
    u32 a4=native_sort_pointer(first),a5=native_sort_pointer(second);
    if(((a4|a5)&1u) || a4<0x184000u || a5<0x184000u ||
       a4>0x187fc4u || a5>0x187fc4u)return 0;
    unsigned primary4=native_sort_byte(a4+0x1fu),primary5=native_sort_byte(a5+0x1fu);
    u32 d2=((first*4u)&~255u)|primary4,d3=((second*4u)&~255u)|primary5;
    unsigned preserve,cycles;
    if(primary4<primary5){preserve=1;cycles=172;}
    else if(primary4>primary5){preserve=0;cycles=180;}
    else{
        unsigned index4=(a4-0x184000u)>>1,index5=(a5-0x184000u)>>1;
        d2=((u32)board.ram[index4+0x1au/2u]<<16)|board.ram[index4+0x3au/2u];
        d3=((u32)board.ram[index5+0x1au/2u]<<16)|board.ram[index5+0x3au/2u];
        preserve=d2<=d3;cycles=preserve?260u:254u;
    }
    unsigned prefix_cycles=cycles-suffix_cycles;
    if(cpu.cycles_remaining<=(int)prefix_cycles)return 0;

    /* This is one sequential adjacent comparison, not a complete sort.
     * MOVE.B and SWAP retain live lanes in D1; unequal primary keys retain
     * bits 8..9 of the shifted index in D2/D3. Both stores retain the other
     * byte of their native RAM word, including when they share that word. */
    u32 d1=native_sort_swap((cpu.d_regs[1].l&~255u)|first);
    d1=(d1&~255u)|second;
    if(preserve)d1=native_sort_swap(d1);
    cpu.d_regs[2].l=d2;cpu.d_regs[3].l=d3;
    cpu.a_regs[4].l=a4;cpu.a_regs[5].l=a5;
    if(cpu.cycles_remaining<=(int)(cycles-10u)){
        /* Enough time for the key comparisons and at least one cycle of
         * budget for the original first MOVE.B. It therefore runs before
         * this slice can return, overwriting NZVC and access metadata.
         * X was cleared by shifting the two validated small indices. */
        cpu.d_regs[1].l=d1;
        cpu.sr&=(u16)~M68K_SR_X;
        cpu.pc=0x25d6cu;
        cpu.cycles_remaining-=(int)prefix_cycles;
        return 1;
    }
    native_sort_write_byte(left,d1);
    d1=native_sort_swap(d1);
    native_sort_write_byte(right,d1);
    cpu.d_regs[0].l=(cpu.d_regs[0].l&~255u)|(count-1u);
    cpu.d_regs[1].l=d1;
    cpu.a_regs[2].l=left+1u;cpu.a_regs[3].l=right+1u;
    /* Last BNE is ten cycles taken, eight when SUBQ.B produces zero.
     * The preceding MOVE.B D1,(A3)+ leaves numeric fault_pc=25d74. */
    cpu.sr=(u16)((cpu.sr&~0x1fu)|(count==1u?M68K_SR_Z:0u));
    cpu.cycles_remaining-=(int)(cycles-(count==1u?2u:0u));
    native_block_finish(count==1u?0x25d76u:0x25d24u,
                        0x25d74u,0x66aeu,0x25d74u);
    ++board_native_iterations[CN_NATIVE_OBJECT_SORT];
    return 1;
}
