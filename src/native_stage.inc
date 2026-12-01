/* Original World ver.4 map/row initializer and animated map-strip copier.
 * Entered only at their first instruction after execution_is_unobserved(). */
static void prepare_native_stage(void)
{
    static const unsigned char fill[] = {
        0x20,0xc0,0x51,0xc9,0xff,0xfc,0x4e,0x75
    };
    static const unsigned char copy[] = {
        0x22,0xd8,0x20,0x09,0x02,0x80,0x00,0x00,0x00,0x1f,0x66,0x00,0x00,0x08,
        0xd3,0xfc,0x00,0x00,0x00,0x20,0x51,0xc9,0xff,0xea,0x4e,0x75
    };
    native_signature_valid[CN_NATIVE_STAGE_FILL]=memcmp(program+0x446,fill,sizeof(fill))==0;
    native_signature_valid[CN_NATIVE_STAGE_COPY]=memcmp(program+0x44e,copy,sizeof(copy))==0;
}

/* Return only a contiguous original map or rowscroll array. Do not apply
 * the board's 24-bit bus mask: aliases, split and odd accesses stay generic. */
static unsigned short *stage_destination(unsigned address,int copy,unsigned *bytes)
{
    if(address<0x140000u || address>=0x160000u || (address&1u))return 0;
    unsigned offset=address&0xffffu;
    unsigned plane=(address>>16&1u)*2u+(offset>>13&1u);
    unsigned within=offset&0x1fffu;
    switch(offset&0xe000u){
    case 0x4000u:case 0x6000u:
        if(within>=0x1000u)return 0;
        *bytes=0x1000u-within;
        return &board.map[plane][within>>1];
    case 0xc000u:case 0xe000u:
        if(copy || within>=0x800u)return 0;
        *bytes=0x800u-within;
        return &board.row[plane][within>>1];
    default:return 0;
    }
}

static int fuse_native_stage(void)
{
    int copy=cpu.pc==0x44eu;
    unsigned id=copy?CN_NATIVE_STAGE_COPY:CN_NATIVE_STAGE_FILL;
    unsigned count=cpu.d_regs[1].l&0xffffu;
    if(!native_signature_valid[id] || !count)return 0;
    unsigned address=cpu.a_regs[copy?1:0].l,bytes=0;
    unsigned short *dest=stage_destination(address,copy,&bytes);
    if(!dest || bytes<8u)return 0;

    /* Keep a complete in-window original iteration, even when the source or
     * destination ends before DBF. Its execution restores the core's last
     * instruction and bus metadata before an arbitrary slice can return. */
    unsigned used=0,changed_bits=0;
    int is_map=(address&0x8000u)==0; /* stage_destination validated the window. */
    if(!copy){
        if(cpu.cycles_remaining<=44)return 0;
        used=(unsigned)(cpu.cycles_remaining-1)/22u-1u;
        if(used>count)used=count;
        if(used>bytes/4u-1u)used=bytes/4u-1u;
        unsigned value=cpu.d_regs[0].l;
        u16 high=(u16)(value>>16),low=(u16)value;
        for(unsigned i=0;i<used;++i){
            if(is_map)changed_bits|=(dest[0]^high)|(dest[1]^low);
            *dest++=high;*dest++=low;
        }
        cpu.a_regs[0].l+=4u*used;
        cpu.cycles_remaining-=(int)(22u*used);
    }else{
        unsigned src=cpu.a_regs[0].l;
        if((src&1u) || src>CN_PROGRAM_BYTES-8u)return 0;
        unsigned index=0,offset=0;
        while(used<count){
            unsigned alignment=(address+offset+4u)&31u;
            unsigned advance=alignment?4u:36u,cycles=alignment?60u:78u;
            /* MOVE.L; MOVE.L A1,D0; ANDI.L; BNE.W; [ADDA.L]; DBF. */
            if(cpu.cycles_remaining<=(int)(cycles+78u) ||
               advance+4u>bytes-offset || src>CN_PROGRAM_BYTES-8u)break;
            u16 high=(u16)((unsigned)program[src]<<8|program[src+1]);
            u16 low=(u16)((unsigned)program[src+2]<<8|program[src+3]);
            changed_bits|=(dest[index]^high)|(dest[index+1]^low);
            dest[index]=high;dest[index+1]=low;
            src+=4u;offset+=advance;index+=advance/2u;
            cpu.d_regs[0].l=alignment;
            cpu.cycles_remaining-=(int)cycles;
            ++used;
        }
        cpu.a_regs[0].l=src;cpu.a_regs[1].l=address+offset;
    }
    if(!used)return 0;
    if(changed_bits)board_map_notify(((address>>15)&2u)|((address>>13)&1u),changed_bits);
    cpu.d_regs[1].l=(cpu.d_regs[1].l&0xffff0000u)|(count-used);
    board_native_iterations[id]+=used;
    return 1;
}
