/* Original World ver4 adjacent object-ordering pass. Included only with
 * CN_NATIVE_BLOCKS, after the ordinary board memory accessors. The caller
 * requires execution_is_unobserved() before entering this block. */
#define CN_NATIVE_SORT_TAIL_IMPL 1
static unsigned native_sort_tail_instructions;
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
    native_sort_tail_instructions=0;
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

/* The bulk comparison above keeps first refusal. These exact resumptions
 * own only its budget-limited remainder and return before the next pair. */
static inline int native_sort_tail_entry(u32 pc)
{
    switch(pc){
    case 0x25d24:case 0x25d26:case 0x25d28:case 0x25d2a:case 0x25d2c:
    case 0x25d2e:case 0x25d30:case 0x25d32:case 0x25d34:case 0x25d36:
    case 0x25d3a:case 0x25d3e:case 0x25d42:case 0x25d46:case 0x25d48:
    case 0x25d4c:case 0x25d50:case 0x25d54:case 0x25d56:case 0x25d5a:
    case 0x25d5e:case 0x25d60:case 0x25d64:case 0x25d66:case 0x25d6a:
    case 0x25d6c:case 0x25d6e:case 0x25d70:case 0x25d72:case 0x25d74:return 1;
    default:return 0;
    }
}
static inline int native_sort_ram(u32 address,unsigned size)
{
    return (size==1u || !(address&1u)) && address-0x184000u<=0x4000u-size;
}
static inline int native_sort_rom_pointer(u32 address)
{return !(address&1u) && address<=CN_PROGRAM_BYTES-4u;}
static inline u32 native_sort_read_pointer(u32 address)
{
    return ((u32)m68k_rom_word(program+address)<<16)|m68k_rom_word(program+address+2u);
}
static inline u16 native_sort_logic(u16 sr,u32 value,u32 sign)
{return (u16)((sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));}
static inline u16 native_sort_cmp(u16 sr,u32 source,u32 dest,u32 mask,u32 sign)
{
    source&=mask;dest&=mask;u32 result=(dest-source)&mask;
    return (u16)((sr&~15u)|(source>dest?1u:0u)|
        (((source^dest)&(result^dest)&sign)?2u:0u)|
        (result?0u:4u)|((result&sign)?8u:0u));
}
static inline u16 native_sort_subq(u16 sr,unsigned old)
{
    unsigned result=(old-1u)&255u;
    return (u16)((sr&~31u)|(old==0u?17u:0u)|(old==128u?2u:0u)|
        (result?0u:4u)|((result&128u)?8u:0u));
}
static CN_FUSION_NOINLINE int fuse_native_sort_tail(void)
{
    if(!native_blocks_enabled || !native_signature_valid[CN_NATIVE_OBJECT_SORT] ||
       cpu.cycles_remaining<=0 || !native_execution_is_unobserved() ||
       cpu.operand_program_space || cpu.fault_bus_word_valid)return 0;
#if CN_SLICE_EXEC
    if(!native_slice_callbacks_trusted)
#endif
        if(cpu.int_ack!=interrupt_ack || cpu.reset_cb || cpu.tas_cb || cpu.illg_cb)return 0;

    u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
    u32 d0=cpu.d_regs[0].l,d1=cpu.d_regs[1].l,d2=cpu.d_regs[2].l,d3=cpu.d_regs[3].l;
    u32 a2=cpu.a_regs[2].l,a3=cpu.a_regs[3].l,a4=cpu.a_regs[4].l,a5=cpu.a_regs[5].l;
    u16 sr=cpu.sr,ir=cpu.ir;
    unsigned valid=cpu.fault_pc_valid,retired=0;
    int remaining=cpu.cycles_remaining;
    while(remaining>0){
        u32 next=pc+2u,next_last=pc,next_fault=fault;
        unsigned next_valid=0,count=1;
        u16 opcode;
        int cost=4;
        switch(pc){
        case 0x25d24:
            /* Nine instructions, 60 cycles. The final LSL begins at 48.
             * Both list reads precede every write; their small indices
             * prove the final shift clears X/C/V/N without intermediate flags. */
            if(remaining>48 && native_sort_ram(a2,1) && native_sort_ram(a3,1)){
                unsigned first=native_sort_byte(a2),second=native_sort_byte(a3);
                d1=(native_sort_swap((d1&~255u)|first)&~255u)|second;
                d2=first<<2;d3=second<<2;sr=(u16)((sr&~31u)|(d3?0u:4u));
                next=0x25d36;next_last=0x25d34;next_fault=0x25d2c;
                opcode=0xe58b;cost=60;count=9;break;
            }
            d2=0;sr=(u16)((sr&~15u)|4u);opcode=0x7400;break;
        case 0x25d26:
            d3=0;sr=(u16)((sr&~15u)|4u);opcode=0x7600;break;
        case 0x25d28:case 0x25d2a:{
            u32 address=pc==0x25d28?a2:a3;
            if(!native_sort_ram(address,1))goto done;
            unsigned value=native_sort_byte(address);
            if(pc==0x25d28){d2=(d2&~255u)|value;opcode=0x1412;}
            else {d3=(d3&~255u)|value;opcode=0x1613;}
            sr=native_sort_logic(sr,value,128u);cost=8;next_fault=pc+2u;next_valid=1;break;
        }
        case 0x25d2c:case 0x25d30:{
            unsigned value=(pc==0x25d2c?d2:d3)&255u;
            d1=(d1&~255u)|value;sr=native_sort_logic(sr,value,128u);
            opcode=pc==0x25d2c?0x1202:0x1203;break;
        }
        case 0x25d2e:case 0x25d6a:case 0x25d6e:
            d1=native_sort_swap(d1);sr=native_sort_logic(sr,d1,0x80000000u);opcode=0x4841;break;
        case 0x25d32:case 0x25d34:{
            u32 old=pc==0x25d32?d2:d3,value=old<<2;
            if(pc==0x25d32){d2=value;opcode=0xe58a;}else {d3=value;opcode=0xe58b;}
            sr=native_sort_logic(sr,value,0x80000000u);
            sr=(u16)((sr&~17u)|((old&0x40000000u)?17u:0u));cost=12;break;
        }
        case 0x25d36:{
            u32 address=cpu.a_regs[0].l+(u32)(s32)(s16)d2;
            if(!native_sort_rom_pointer(address))goto done;
            u32 left=native_sort_read_pointer(address);
            /* All five instructions begin with remaining>60. Preflight
             * the second lookup and both primary reads before grouping. */
            u32 other=cpu.a_regs[0].l+(u32)(s32)(s16)d3;
            if(remaining>60 && native_sort_rom_pointer(other)){
                u32 right=native_sort_read_pointer(other);
                if(native_sort_ram(left+0x1fu,1) && native_sort_ram(right+0x1fu,1)){
                    a4=left;a5=right;
                    d2=(d2&~255u)|native_sort_byte(left+0x1fu);
                    d3=(d3&~255u)|native_sort_byte(right+0x1fu);
                    sr=native_sort_cmp(sr,d3,d2,255u,128u);
                    next=0x25d48;next_last=0x25d46;next_fault=0x25d44;
                    opcode=0xb403;cost=64;count=5;break;
                }
            }
            a4=left;next=0x25d3a;next_fault=0x25d38;next_valid=1;opcode=0x2870;cost=18;break;
        }
        case 0x25d3a:{
            u32 address=cpu.a_regs[0].l+(u32)(s32)(s16)d3;
            if(!native_sort_rom_pointer(address))goto done;
            a5=native_sort_read_pointer(address);
            next=0x25d3e;next_fault=0x25d3c;next_valid=1;opcode=0x2a70;cost=18;break;
        }
        case 0x25d3e:case 0x25d42:{
            u32 address=(pc==0x25d3e?a4:a5)+0x1fu;
            if(!native_sort_ram(address,1))goto done;
            unsigned value=native_sort_byte(address);
            if(pc==0x25d3e){d2=(d2&~255u)|value;opcode=0x142c;}
            else {d3=(d3&~255u)|value;opcode=0x162d;}
            sr=native_sort_logic(sr,value,128u);next=pc+4u;next_fault=pc+2u;next_valid=1;cost=12;break;
        }
        case 0x25d46:
            sr=native_sort_cmp(sr,d3,d2,255u,128u);opcode=0xb403;break;
        case 0x25d48:case 0x25d4c:case 0x25d66:{
            unsigned taken=pc==0x25d4c?!(sr&4u):(sr&1u);
            if(pc==0x25d48)next=taken?0x25d6a:0x25d4c;
            else if(pc==0x25d4c)next=taken?0x25d6c:0x25d50;
            else next=taken?0x25d6c:0x25d6a;
            opcode=pc==0x25d4c?0x6600:0x6500;cost=taken?10:12;break;
        }
        case 0x25d50:
            /* Four side-effect-free word reads replace every prior lane
             * in D2/D3. Only the final long CMP flags remain observable. */
            if(remaining>56 && native_sort_ram(a4+0x1au,2) && native_sort_ram(a4+0x3au,2) &&
               native_sort_ram(a5+0x1au,2) && native_sort_ram(a5+0x3au,2)){
                d2=((u32)board.ram[(a4+0x1au-0x184000u)>>1]<<16)|board.ram[(a4+0x3au-0x184000u)>>1];
                d3=((u32)board.ram[(a5+0x1au-0x184000u)>>1]<<16)|board.ram[(a5+0x3au-0x184000u)>>1];
                sr=native_sort_cmp(sr,d2,d3,0xffffffffu,0x80000000u);
                next=0x25d66;next_last=0x25d64;next_fault=0x25d62;
                opcode=0xb682;cost=62;count=7;break;
            }
            /* FALLTHROUGH */
        case 0x25d56:case 0x25d5a:case 0x25d60:{
            unsigned left=pc==0x25d50 || pc==0x25d56;
            u32 address=(left?a4:a5)+(pc==0x25d50 || pc==0x25d5a?0x1au:0x3au);
            if(!native_sort_ram(address,2))goto done;
            unsigned value=board.ram[(address-0x184000u)>>1];
            if(left){d2=(d2&~65535u)|value;opcode=0x342c;}
            else {d3=(d3&~65535u)|value;opcode=0x362d;}
            sr=native_sort_logic(sr,value,0x8000u);next=pc+4u;next_fault=pc+2u;next_valid=1;cost=12;break;
        }
        case 0x25d54:
            d2=native_sort_swap(d2);sr=native_sort_logic(sr,d2,0x80000000u);opcode=0x4842;break;
        case 0x25d5e:
            d3=native_sort_swap(d3);sr=native_sort_logic(sr,d3,0x80000000u);opcode=0x4843;break;
        case 0x25d64:
            sr=native_sort_cmp(sr,d2,d3,0xffffffffu,0x80000000u);opcode=0xb682;cost=6;break;
        case 0x25d6c:
            /* Five instructions; the BNE begins after 24 cycles. Keep
             * both byte stores in original order, including exact aliases. */
            if(remaining>24 && native_sort_ram(a2,1) && native_sort_ram(a3,1)){
                native_sort_write_byte(a2,d1);d1=native_sort_swap(d1);native_sort_write_byte(a3,d1);
                ++a2;++a3;unsigned old=d0&255u;d0=(d0&~255u)|((old-1u)&255u);
                sr=native_sort_subq(sr,old);next=old==1u?0x25d76:0x25d24;
                next_last=0x25d74;next_fault=0x25d74;opcode=0x66ae;cost=old==1u?32:34;count=5;break;
            }
            /* FALLTHROUGH */
        case 0x25d70:{
            u32 address=pc==0x25d6c?a2:a3;
            if(!native_sort_ram(address,1))goto done;
            native_sort_write_byte(address,d1);
            if(pc==0x25d6c){++a2;opcode=0x14c1;}else {++a3;opcode=0x16c1;}
            sr=native_sort_logic(sr,d1&255u,128u);next_fault=pc+4u;next_valid=1;cost=8;break;
        }
        case 0x25d72:{
            unsigned old=d0&255u;d0=(d0&~255u)|((old-1u)&255u);
            sr=native_sort_subq(sr,old);opcode=0x5300;break;
        }
        case 0x25d74:
            next=sr&4u?0x25d76:0x25d24;opcode=0x66ae;cost=sr&4u?8:10;break;
        default:goto done;
        }
        pc=next;last=next_last;ir=opcode;fault=next_fault;valid=next_valid;
        remaining-=cost;retired+=count;
        if(pc==0x25d24 || pc==0x25d76)break;
    }
done:
    if(!retired)return 0;
    cpu.d_regs[0].l=d0;cpu.d_regs[1].l=d1;cpu.d_regs[2].l=d2;cpu.d_regs[3].l=d3;
    cpu.a_regs[2].l=a2;cpu.a_regs[3].l=a3;cpu.a_regs[4].l=a4;cpu.a_regs[5].l=a5;
    cpu.sr=sr;cpu.cycles_remaining=remaining;
    native_block_finish(pc,last,ir,fault);cpu.fault_pc_valid=valid!=0;
    native_sort_tail_instructions+=retired;
    return 1;
}
