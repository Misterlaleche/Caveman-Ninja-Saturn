/* Five update lists and one collision list share an inactive-slot path.
 * Only its BTST, taken BEQ, address advance and DBF are replaced. */
static const struct {
    u32 entry;
    u8 advance_offset;
} object_walks[]={
    {0x3354au,0x32},{0x3359au,0x2c},{0x335e2u,0x2c},
    {0x33624u,0x32},{0x3366cu,0x32},{0x11e44u,0x38}
};
static u8 object_walk_valid[sizeof(object_walks)/sizeof(*object_walks)];

static void prepare_native_object_walk(void)
{
    static const u8 update_head[][8]={
        {0x08,0x10,0x00,0x07,0x67,0x00,0x00,0x26},
        {0x08,0x10,0x00,0x07,0x67,0x00,0x00,0x2c}
    };
    static const u8 update_tail[][10]={
        {0xd1,0xfc,0x00,0x00,0x00,0x80,0x51,0xc8,0xff,0xcc},
        {0xd1,0xfc,0x00,0x00,0x00,0x80,0x51,0xc8,0xff,0xc6}
    };
    static const u8 collision_head[]={0x08,0x11,0x00,0x07,0x67,0x32};
    static const u8 collision_tail[]={0x43,0xe9,0x00,0x80,0x51,0xca,0xff,0xc2};
    for(unsigned i=0;i<sizeof(object_walks)/sizeof(*object_walks);i++){
        const u8 *head=program+object_walks[i].entry;
        const u8 *tail=head+object_walks[i].advance_offset;
        if(object_walks[i].entry==0x11e44u){
            object_walk_valid[i]=!memcmp(head,collision_head,sizeof(collision_head)) &&
                                 !memcmp(tail,collision_tail,sizeof(collision_tail));
        }else{
            unsigned form=object_walks[i].advance_offset==0x32;
            object_walk_valid[i]=!memcmp(head,update_head[form],sizeof(update_head[form])) &&
                                 !memcmp(tail,update_tail[form],sizeof(update_tail[form]));
        }
    }
}

static CN_FUSION_NOINLINE int fuse_native_object_walk(void)
{
    unsigned i;
    for(i=0;i<sizeof(object_walks)/sizeof(*object_walks);i++)
        if(cpu.pc==object_walks[i].entry)break;
    if(i==sizeof(object_walks)/sizeof(*object_walks) || !object_walk_valid[i] ||
       !native_kernel_allowed())return 0;

    u32 entry=cpu.pc,advance=entry+object_walks[i].advance_offset;
    int collision=entry==0x11e44u;
    /* BTST=12, taken BEQ=10, LEA=8 or ADDA.L=16, DBF=10/14. */
    int taken_cycles=collision?40:48,remaining=cpu.cycles_remaining;
    unsigned a=collision?1:0,d=collision?2:0;
    u32 address=cpu.a_regs[a].l;
    u16 count=cpu.d_regs[d].w;
    unsigned retired=0;
    do{
        int cost=taken_cycles+(count==0?4:0);
        if(remaining<cost || address-0x184000u>=0x4000u)break;
        const u16 word=board.ram[(address-0x184000u)>>1];
        if(word&((address&1u)?0x0080u:0x8000u))break;
        address+=128;--count;remaining-=cost;retired+=4;
    }while(count!=0xffffu);
    if(!retired)return 0;

    cpu.a_regs[a].l=address;cpu.d_regs[d].w=count;
    cpu.sr|=4u; /* Inactive BTST changes only Z. */
    u32 dbf=advance+(collision?4u:6u);
    /* DBF clears fault_pc_valid. Its stale numeric value comes from LEA's
     * displacement EA in the collision scan, and from BTST in update scans. */
    native_kernel_finish(count==0xffffu?dbf+4u:entry,dbf,
                         collision?0x51cau:0x51c8u,
                         collision?advance+2u:entry+4u,0,remaining);
    board_native_kernel_instructions[CN_KERNEL_OBJECT_WALK]+=retired;
    return 1;
}
