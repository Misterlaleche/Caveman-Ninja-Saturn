/* Original World ver.4 inactive-object scan at 00315a.
 * Active objects continue through the original interpreter and callees. */
static void prepare_native_object_scan(void)
{
    static const unsigned char prefix[]={
        0x70,0x00,0x10,0x1b,0xe5,0x88,0x41,0xfa,0x05,0x9c,0x4e,0x71,
        0x20,0x70,0x00,0x00,0x08,0x10,0x00,0x07,0x67,0x00,0x00,0x20
    };
    static const unsigned char branch[]={0x51,0xcc,0xff,0xc8};
    native_signature_valid[CN_NATIVE_OBJECT_SCAN]=
        memcmp(program+0x315au,prefix,sizeof(prefix))==0 &&
        memcmp(program+0x3190u,branch,sizeof(branch))==0;
}
static unsigned native_object_ram_byte(unsigned address)
{
    unsigned word=board.ram[(address-0x184000u)>>1];
    return (address&1u)?(word&255u):(word>>8);
}
static int fuse_native_object_scan(void)
{
    unsigned count=cpu.d_regs[4].l&0xffffu,source=cpu.a_regs[3].l;
    unsigned used=0,index=0,object=0;
    int remaining=cpu.cycles_remaining;
    if(!native_signature_valid[CN_NATIVE_OBJECT_SCAN])return 0;
    /* 4+8+12+8+4+18+12+10+10 = 86 cycles for an inactive taken
     * iteration. Preserve more than the 90-cycle terminal iteration.
     * This also reaches the next original BTST (66 cycles), restoring
     * the numeric fault_pc latch as well as ordinary instruction metadata.
     * MOVEQ alone would not restore that latch. */
    while(count && remaining>176 && source>=0x184000u && source<0x188000u){
        index=native_object_ram_byte(source)*4u;
        const unsigned char *entry=program+0x36feu+index;
        object=((unsigned)entry[0]<<24)|((unsigned)entry[1]<<16)|
               ((unsigned)entry[2]<<8)|entry[3];
        if(object<0x184000u || object>=0x188000u ||
           (native_object_ram_byte(object)&0x80u))break;
        /* Publish the last completed iteration, never a rejected lookahead. */
        cpu.d_regs[0].l=index;cpu.a_regs[0].l=object;
        ++source;--count;++used;remaining-=86;
    }
    if(!used)return 0;
    cpu.a_regs[3].l=source;
    cpu.d_regs[4].l=(cpu.d_regs[4].l&0xffff0000u)|count;
    /* LSL.L #2 of a zero-extended byte clears X/N/V/C; inactive BTST
     * sets Z. LEA, MOVEA, NOP and DBF leave these flags unchanged. */
    cpu.sr=(u16)((cpu.sr&0xffe0u)|4u);
    cpu.cycles_remaining=remaining;
    board_native_iterations[CN_NATIVE_OBJECT_SCAN]+=used;
    return 1;
}
