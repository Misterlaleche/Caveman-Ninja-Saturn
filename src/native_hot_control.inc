/* Checked 68000 control and ordinary-data instructions between native bodies.
 * Only trusted board slices enter this runner. Its whitelist cannot change
 * interrupt masks, trace/STOP state or device registers. Each instruction is
 * preflighted before mutation; the ordinary interpreter owns every rejection.
 * Real registers and work-RAM stack words remain authoritative throughout. */
unsigned board_native_hot_control_instructions;

enum { HOT_NONE,HOT_BRANCH,HOT_MOVEQ,HOT_RTS,HOT_NOP,HOT_CONTROL,HOT_DBCC,
       HOT_MOVE,HOT_BTST,HOT_CMPI };
static inline unsigned native_hot_kind(u16 opcode)
{
    switch(opcode>>12){
    case 1:case 2:case 3:
        /* Auto-update destinations are never admitted. Reject their static
         * form before saving the runner frame or decoding an operand. */
        return (((opcode>>6)&7u)-3u<=1u)?HOT_NONE:HOT_MOVE;
    case 0:
        if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
        if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
        break;
    case 6:return HOT_BRANCH;
    case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
    case 5:return (opcode&0xf0f8u)==0x50c8u?HOT_DBCC:HOT_NONE;
    case 4:
        if(opcode==0x4e75u)return HOT_RTS;
        if(opcode==0x4e71u)return HOT_NOP;
        if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
           (opcode&0xf1c0u)==0x41c0u)return HOT_CONTROL;
        break;
    }
    return HOT_NONE;
}
static inline int native_hot_rom(u32 address,unsigned bytes)
{return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
static inline int native_hot_stack(u32 address)
{return !(address&1u) && address-0x184000u<=0x3ffcu;}
static inline int native_hot_data_ok(u32 address,unsigned size,int writing)
{
    return (size==1u || !(address&1u)) &&
        ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
}
static inline u16 native_hot_rom_word(const u8 *p)
{
    /* Only the guarded runner calls this helper. Its host ROM base is even;
     * each caller has also checked the complete guest access and even offset.
     * No callback or admitted write can replace that base within the burst. */
#if defined(__GNUC__) && defined(__BYTE_ORDER__) && __BYTE_ORDER__ == __ORDER_BIG_ENDIAN__
    typedef u16 NativeHotRomWord __attribute__((__may_alias__));
    return *(const NativeHotRomWord *)p;
#else
    return (u16)(((u16)p[0]<<8)|p[1]);
#endif
}
static inline u32 native_hot_data_read(u32 address,unsigned size)
{
    if(address<CN_PROGRAM_BYTES){
        if(size==1u)return program[address];
        u32 high=native_hot_rom_word(program+address);
        return size==2u?high:(high<<16)|native_hot_rom_word(program+address+2u);
    }
    const u16 *word=&board.ram[(address-0x184000u)>>1];
    if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
    return size==2u?word[0]:((u32)word[0]<<16)|word[1];
}
static inline void native_hot_data_write(u32 address,unsigned size,u32 value)
{
    u16 *word=&board.ram[(address-0x184000u)>>1];
    if(size==1u){
        if(address&1u)word[0]=(u16)((word[0]&0xff00u)|(value&255u));
        else word[0]=(u16)((word[0]&255u)|((value&255u)<<8));
    }else if(size==2u)word[0]=(u16)value;
    else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
}
static inline unsigned native_hot_condition(unsigned condition)
{
    /* C,V,Z,N are SR bits 0..3. Avoid a variable shift on SH-2. */
    static const u8 truth[16][16]={
    {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
    {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
    {1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0},
    {0,1,0,1,1,1,1,1,0,1,0,1,1,1,1,1},
    {1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0},
    {0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1},
    {1,1,1,1,0,0,0,0,1,1,1,1,0,0,0,0},
    {0,0,0,0,1,1,1,1,0,0,0,0,1,1,1,1},
    {1,1,0,0,1,1,0,0,1,1,0,0,1,1,0,0},
    {0,0,1,1,0,0,1,1,0,0,1,1,0,0,1,1},
    {1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0},
    {0,0,0,0,0,0,0,0,1,1,1,1,1,1,1,1},
    {1,1,0,0,1,1,0,0,0,0,1,1,0,0,1,1},
    {0,0,1,1,0,0,1,1,1,1,0,0,1,1,0,0},
    {1,1,0,0,0,0,0,0,0,0,1,1,0,0,0,0},
    {0,0,1,1,1,1,1,1,1,1,0,0,1,1,1,1},
    };
    return truth[condition][cpu.sr&15u];
}

static CN_FUSION_NOINLINE int native_hot_run(u16 opcode)
{
    if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved() ||
       ((uintptr_t)program&1u))return 0;
    u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
    u16 last_ir=cpu.ir;
    unsigned retired=0,last_valid=cpu.fault_pc_valid;
    int remaining=cpu.cycles_remaining;
    for(;;){
        u32 next=pc+2u,next_fault=fault;
        unsigned valid=0;
        int cost=4;
        unsigned kind;
        /* Decode the actual opcode directly to its handler. Only the shared
         * data body needs a local discriminator; no kind survives a commit. */
        switch(opcode>>12){
        case 1:case 2:case 3:
            kind=HOT_MOVE;goto hot_data;
        case 0:
            if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)kind=HOT_BTST;
            else if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)kind=HOT_CMPI;
            else goto hot_done;
            goto hot_data;
        case 7:
            if(opcode&0x100u)goto hot_done;
            u32 value=(u32)(s32)(s8)opcode;
            cpu.d_regs[(opcode>>9)&7u].l=value;
            native_logic_flags(value,0xffffffffu,0x80000000u);
            break;
        case 4:
            if(opcode==0x4e75u){
                u32 sp=cpu.a_regs[7].l;
                if(!native_hot_stack(sp))goto hot_done;
                const u16 *word=&board.ram[(sp-0x184000u)>>1];
                next=((u32)word[0]<<16)|word[1];
                if(!native_hot_rom(next,2))goto hot_done;
                cpu.a_regs[7].l=sp+4u;cost=16;
                break;
            }
            if(opcode==0x4e71u)break;
            if((opcode&0xffc0u)!=0x4e80u && (opcode&0xffc0u)!=0x4ec0u &&
               (opcode&0xf1c0u)!=0x41c0u)goto hot_done;
            {
                unsigned mode=(opcode>>3)&7u,reg=opcode&7u;
                unsigned lea=(opcode&0xf1c0u)==0x41c0u;
                unsigned call=(opcode&0xffc0u)==0x4e80u,index;
                u32 address;
                if(mode==2u){address=cpu.a_regs[reg].l;index=0;}
                else{
                    if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))goto hot_done;
                    unsigned bytes=mode==7u && reg==1u?6u:4u;
                    if(!native_hot_rom(pc,bytes))goto hot_done;
                    u16 ext=native_hot_rom_word(program+pc+2u);
                    next=pc+bytes;
                    if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
                    else if(mode==7u && reg==0u){address=(u32)(s32)(s16)ext;index=3;}
                    else if(mode==7u && reg==1u){
                        address=((u32)ext<<16)|native_hot_rom_word(program+pc+4u);index=4;
                    }else if(mode==7u && reg==2u){address=pc+2u+(u32)(s32)(s16)ext;index=5;}
                    else{
                        unsigned xr=(ext>>12)&7u;
                        u32 value=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
                        if(!(ext&0x800u))value=(u32)(s32)(s16)value;
                        address=(mode==6u?cpu.a_regs[reg].l:pc+2u)+value+(u32)(s32)(s8)ext;
                        index=mode==6u?2u:6u;
                    }
                }
                static const u8 lea_cost[7]={4,8,12,8,12,8,12};
                static const u8 jump_cost[7]={8,10,14,10,12,10,14};
                if(!lea){
                    if(!native_hot_rom(address,2))goto hot_done;
                    if(call){
                        u32 sp=cpu.a_regs[7].l-4u;
                        if(!native_hot_stack(sp))goto hot_done;
                        u16 *word=&board.ram[(sp-0x184000u)>>1];
                        cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
                    }
                }
                /* LEA merely computes an address: odd/high/MMIO values remain
                 * legal results. They are never dereferenced by this operation. */
                if(lea)cpu.a_regs[(opcode>>9)&7u].l=address;
                else next=address;
                cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
                next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
                valid=1;
            }
            break;
        case 5:case 6:{
            unsigned dbcc=(opcode>>12)==5u;
            if(dbcc && (opcode&0xf0f8u)!=0x50c8u)goto hot_done;
            unsigned condition=(opcode>>8)&15u;
            unsigned wide=dbcc || !(opcode&255u);
            s32 displacement=(s8)opcode;
            if(wide){
                if(!native_hot_rom(pc,4))goto hot_done;
                displacement=(s16)native_hot_rom_word(program+pc+2u);next=pc+4u;
            }
            if(dbcc){
                if(native_hot_condition(condition))cost=12;
                else{
                    unsigned reg=opcode&7u;
                    u16 count=(u16)(cpu.d_regs[reg].w-1u);
                    if(count!=0xffffu){
                        next=pc+2u+(u32)displacement;
                        if(!native_hot_rom(next,2))goto hot_done;
                        cost=10;
                    }else cost=14;
                    cpu.d_regs[reg].w=count;
                }
            }else if(condition==1u){
                u32 target=pc+2u+(u32)displacement,sp=cpu.a_regs[7].l-4u;
                if(!native_hot_rom(target,2) || !native_hot_stack(sp))goto hot_done;
                u16 *word=&board.ram[(sp-0x184000u)>>1];
                cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
                next=target;cost=18;
            }else if(native_hot_condition(condition)){
                next=pc+2u+(u32)displacement;
                if(!native_hot_rom(next,2))goto hot_done;
                cost=10;
            }else cost=wide?12:8;
            break;
        }
        default:goto hot_done;
        }
        goto hot_commit;
hot_data:
        {
            unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
            u32 source=0,value;
            if(kind==HOT_MOVE){
                unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
                size=top==1u?1u:top==3u?2u:4u;
                /* No auto-update, indexed store, PC-relative or abs.W form
                 * enters this tranche. No source can alter the destination
                 * address while the complete operation is being preflighted. */
                if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
                    !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
                   (size==1u && (dmode==1u || mode==1u)))goto hot_done;
            }else{
                if(mode==1u || (mode==7u && reg!=1u))goto hot_done;
                if(kind==HOT_BTST){
                    size=mode==0u?4u:1u;
                    if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
                    else{
                        if(!native_hot_rom(next,2))goto hot_done;
                        source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
                    }
                }else{
                    unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
                    unsigned bytes=size==4u?4u:2u;
                    if(!native_hot_rom(next,bytes))goto hot_done;
                    source=native_hot_rom_word(program+next);
                    if(size==4u)source=(source<<16)|native_hot_rom_word(program+next+2u);
                    next+=bytes;cost=(size==4u?8:4)+(size==4u && mode==0u?6:4);
                }
            }
            if(mode==0u)value=cpu.d_regs[reg].l;
            else if(mode==1u)value=cpu.a_regs[reg].l;
            else if(mode==7u && reg==4u){
                unsigned bytes=size==4u?4u:2u;
                if(!native_hot_rom(next,bytes))goto hot_done;
                value=native_hot_rom_word(program+next);
                if(size==4u)value=(value<<16)|native_hot_rom_word(program+next+2u);
                next+=bytes;cost+=size==4u?8:4;
            }else{
                u32 address;
                next_fault=next;valid=1;
                if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
                else if(mode==5u || mode==6u){
                    if(!native_hot_rom(next,2))goto hot_done;
                    u16 ext=native_hot_rom_word(program+next);next+=2u;
                    address=cpu.a_regs[reg].l;
                    if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
                    else{
                        unsigned xr=(ext>>12)&7u;
                        u32 index=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
                        if(!(ext&0x800u))index=(u32)(s32)(s16)index;
                        address+=index+(u32)(s32)(s8)ext;cost+=10;
                    }
                }else if(mode==7u && reg==1u){
                    if(!native_hot_rom(next,4))goto hot_done;
                    address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
                    next+=4u;next_fault+=4u;cost+=12;
                }else goto hot_done;
                if(size==4u)cost+=4;
                if(!native_hot_data_ok(address,size,0))goto hot_done;
                value=native_hot_data_read(address,size);
            }
            u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
            u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
            value&=mask;
            if(kind==HOT_MOVE){
                unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
                if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
                else if(dmode==1u)cpu.a_regs[dreg].l=size==2u?(u32)(s32)(s16)value:value;
                else{
                    u32 address;
                    next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
                    if(dmode==2u){address=cpu.a_regs[dreg].l;cost+=4;}
                    else if(dmode==5u){
                        if(!native_hot_rom(next,2))goto hot_done;
                        address=cpu.a_regs[dreg].l+(u32)(s32)(s16)native_hot_rom_word(program+next);
                        next+=2u;cost+=8;
                    }else{
                        if(!native_hot_rom(next,4))goto hot_done;
                        address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
                        next+=4u;cost+=12;
                    }
                    if(size==4u)cost+=4;
                    if(!native_hot_data_ok(address,size,1))goto hot_done;
                    native_hot_data_write(address,size,value);
                }
                if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
            }else if(kind==HOT_BTST){
                /* One bounded lookup replaces a variable SH-2 shift helper. */
                static const u32 bits[32]={
                    1u,2u,4u,8u,16u,32u,64u,128u,256u,512u,1024u,2048u,4096u,8192u,16384u,32768u,
                    0x10000u,0x20000u,0x40000u,0x80000u,0x100000u,0x200000u,0x400000u,0x800000u,
                    0x1000000u,0x2000000u,0x4000000u,0x8000000u,0x10000000u,0x20000000u,0x40000000u,0x80000000u
                };
                cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
            }else{
                source&=mask;u32 result=(value-source)&mask;
                unsigned flags=(source>value?1u:0u)|
                    (((source^value)&(result^value)&sign)?2u:0u)|
                    (result?0u:4u)|((result&sign)?8u:0u);
                cpu.sr=(u16)((cpu.sr&~15u)|flags);
            }
        }
hot_commit:

        last=pc;last_ir=opcode;last_valid=valid;fault=next_fault;
        pc=next;remaining-=cost;++retired;
        /* Native routines retain first refusal at every subsequent entry.
         * An overshooting final instruction is retired exactly once. */
        if(remaining<=0 || native_dispatch_entry(pc) || !native_hot_rom(pc,2))break;
        opcode=native_hot_rom_word(program+pc);
    }
hot_done:
    if(!retired)return 0;
    native_kernel_finish(pc,last,last_ir,fault,(int)last_valid,remaining);
    board_native_hot_control_instructions+=retired;
    return 1;
}
static inline int fuse_native_hot_control(void)
{
    if(!native_slice_callbacks_trusted || !native_routines_enabled ||
       !native_functions_enabled || !native_bodies_enabled ||
       !native_hot_rom(cpu.pc,2))return 0;
    u16 opcode=m68k_rom_word(program+cpu.pc);
    unsigned kind=native_hot_kind(opcode);
    return kind?native_hot_run(opcode):0;
}
