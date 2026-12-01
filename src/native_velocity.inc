#ifndef CN_NATIVE_VELOCITY_INC
#define CN_NATIVE_VELOCITY_INC
/* R13 complete target-velocity bodies. Each transaction is a complete
 * original body or caller segment, with one operand/budget preflight.
 * Returns consume the physical guest stack and rejoin this family directly;
 * no hidden continuation, opcode decoder, or per-operation dispatch exists. */
unsigned board_native_velocity_instructions,board_native_velocity_entries;
unsigned board_native_velocity_dispatches;
static u8 native_velocity_valid;

static const u8 native_velocity_bytes_0[]={
0x4e,0x75,
};
static const u8 native_velocity_bytes_1[]={
0x08,0x28,0x00,0x07,0x00,0x52,0x67,0x00,0x00,0x0e,0x4e,0xba,0x0b,0x24,0x4e,0x71,0x4e,0xba,0x0b,0x6a,
0x4e,0x71,0x4e,0xba,0x00,0x06,0x4e,0x71,0x4e,0x75,
};
static const u8 native_velocity_bytes_2[]={
0x08,0x28,0x00,0x07,0x00,0x52,0x67,0x00,0xfe,0x1a,0x4e,0xba,0x09,0xc8,0x4e,0x71,0x4e,0xba,0x0a,0x0e,
0x4e,0x71,0x4e,0x75,
};
static const u8 native_velocity_bytes_3[]={
0x08,0x28,0x00,0x06,0x00,0x52,0x67,0x00,0xf4,0x46,0x08,0xa8,0x00,0x06,0x00,0x52,0x4e,0xba,0x01,0x0e,
0x4e,0x71,0x4e,0xba,0x00,0x06,0x4e,0x71,0x4e,0x75,0x22,0x28,0x00,0x42,0x20,0x28,0x00,0x0a,0x92,0x80,
0x30,0x39,0x00,0x18,0x65,0x60,0xe0,0xa1,0x21,0x41,0x00,0x4a,0x22,0x28,0x00,0x46,0x20,0x28,0x00,0x12,
0x92,0x80,0x30,0x39,0x00,0x18,0x65,0x60,0xe0,0xa1,0x21,0x41,0x00,0x4e,0x4e,0x75,0x42,0xa8,0x00,0x0e,
0x30,0x28,0x00,0x42,0x90,0x68,0x00,0x0a,0x08,0x00,0x00,0x0f,0x67,0x00,0x00,0x04,0x44,0x40,0x4e,0x71,
0x0c,0x40,0x00,0x02,0x65,0x00,0x00,0x08,0x21,0x68,0x00,0x4a,0x00,0x0e,0x42,0xa8,0x00,0x16,0x30,0x28,
0x00,0x46,0x90,0x68,0x00,0x12,0x08,0x00,0x00,0x0f,0x67,0x00,0x00,0x04,0x44,0x40,0x4e,0x71,0x0c,0x40,
0x00,0x02,0x65,0x00,0x00,0x08,0x21,0x68,0x00,0x4e,0x00,0x16,0x20,0x28,0x00,0x0e,0x08,0x00,0x00,0x1f,
0x67,0x00,0x00,0x04,0x44,0x80,0x4e,0x71,0x22,0x28,0x00,0x16,0x08,0x01,0x00,0x1f,0x67,0x00,0x00,0x04,
0x44,0x81,0x4e,0x71,0xd0,0x81,0x4a,0x80,0x66,0x00,0xf3,0x90,0x08,0xa8,0x00,0x07,0x00,0x52,0x4e,0x75,
};
static const u8 native_velocity_bytes_4[]={
0x43,0xfa,0x00,0xf8,0x4e,0x71,0x0c,0x68,0x00,0x08,0x00,0x04,0x65,0x00,0x00,0x08,0x43,0xfa,0x00,0x48,
0x4e,0x71,0x70,0x00,0x30,0x28,0x00,0x40,0x02,0x40,0x00,0x3f,0xe3,0x88,0x32,0x31,0x00,0x00,0x0c,0x68,
0x00,0x08,0x00,0x04,0x64,0x00,0x00,0x04,0xe3,0x41,0xd2,0x68,0xff,0xc2,0x31,0x41,0x00,0x42,0xd3,0xfc,
0x00,0x00,0x00,0x20,0x32,0x31,0x00,0x00,0x0c,0x68,0x00,0x08,0x00,0x04,0x64,0x00,0x00,0x04,0xe3,0x41,
0xd2,0x68,0xff,0xc6,0x31,0x41,0x00,0x46,0x4e,0x75,
};
static void prepare_native_velocity(void)
{
    native_velocity_valid=!memcmp(program+0x4530cu,native_velocity_bytes_0,sizeof(native_velocity_bytes_0)) &&
        !memcmp(program+0x4538eu,native_velocity_bytes_1,sizeof(native_velocity_bytes_1)) &&
        !memcmp(program+0x454eau,native_velocity_bytes_2,sizeof(native_velocity_bytes_2)) &&
        !memcmp(program+0x45ebeu,native_velocity_bytes_3,sizeof(native_velocity_bytes_3)) &&
        !memcmp(program+0x45fdeu,native_velocity_bytes_4,sizeof(native_velocity_bytes_4));
}


typedef struct {u32 address,value;unsigned size;} VelocityWrite;
typedef struct {
    u32 d0,d1,a1,sp,pc,ppc,fault;
    u16 sr,ir;
    int cycles,last,valid;
    unsigned retired,entries,writes;
    VelocityWrite write[6];
} VelocityPhase;

static inline int native_velocity_entry(u32 pc)
{
    return pc==0x4530cu || (pc>=0x4538eu && pc<0x453acu) ||
        (pc>=0x454eau && pc<0x45502u) ||
        (pc>=0x45ebeu && pc<0x45f86u) ||
        (pc>=0x45fdeu && pc<0x46038u);
}
static inline int velocity_record(u32 address,unsigned before,unsigned after)
{return !(address&1u) && address-0x184000u>=before && address-0x184000u<=0x4000u-after;}
static inline void velocity_store(VelocityPhase *p,u32 address,unsigned size,u32 value)
{
    p->write[p->writes++]=(VelocityWrite){address,value,size};
}
static u32 velocity_load(const VelocityPhase *p,u32 address,unsigned size)
{
    u32 value=native_read(address,size);
    /* Preserve a stack/object alias and the 45edc X-write/count-read alias.
     * All reads remain ordinary memory and are preflighted by the body. */
    for(unsigned i=0;i<p->writes;i++){
        const VelocityWrite *w=&p->write[i];
        if(address>=w->address+w->size || w->address>=address+size)continue;
        for(unsigned j=0;j<size;j++){
            u32 byte=address+j;
            if(byte>=w->address && byte<w->address+w->size){
                unsigned shift=(size-1u-j)*8u,source=(w->size-1u-byte+w->address)*8u;
                value=(value&~(255u<<shift))|(((w->value>>source)&255u)<<shift);
            }
        }
    }
    return value;
}
static inline void velocity_logic(VelocityPhase *p,u32 value,u32 sign)
{p->sr=(u16)((p->sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));}
static inline void velocity_bit(VelocityPhase *p,u32 value,u32 mask)
{p->sr=(u16)((p->sr&~4u)|((value&mask)?0u:4u));}
static inline void velocity_end(VelocityPhase *p,u32 pc,u32 ppc,u16 ir,int valid,int last)
{p->pc=pc;p->ppc=ppc;p->ir=ir;p->valid=valid;p->last=last;}
static int velocity_return(VelocityPhase *p,u32 rts)
{
    if(!native_memory_ok(p->sp,4,0))return 0;
    u32 target=velocity_load(p,p->sp,4);
    if(target&1u)return 0;
    p->sp+=4u;p->cycles+=16;++p->retired;
    velocity_end(p,target,rts,0x4e75u,0,16);return 1;
}
static int velocity_call(VelocityPhase *p,u32 call,u32 target)
{
    u32 stack=p->sp-4u;
    if(p->sp>0xffffffu || !native_memory_ok(stack,4,1))return 0;
    velocity_store(p,stack,4,call+4u);p->sp=stack;
    p->cycles+=18;++p->retired;p->fault=call+2u;
    velocity_end(p,target,call,0x4ebau,1,18);return 1;
}

/* 45f0a: threshold each signed-word distance, select its prepared velocity,
 * and finish motion when the wrapped sum of absolute long velocities is 0.
 * NEG.W/L deliberately retains the 8000/80000000 wrap of the original. */
static int velocity_select(VelocityPhase *p)
{
    u32 a=cpu.a_regs[0].l;
    if(!velocity_record(a,0,0x53u))return 0;
    unsigned negative=0,copies=0;
    for(unsigned axis=0;axis<2;axis++){
        unsigned position=axis?0x12u:0x0au,target=axis?0x46u:0x42u;
        unsigned speed=axis?0x16u:0x0eu,prepared=axis?0x4eu:0x4au;
        velocity_store(p,a+speed,4,0);
        u16 delta=(u16)(velocity_load(p,a+target,2)-velocity_load(p,a+position,2));
        if(delta&0x8000u){delta=(u16)(0u-delta);++negative;}
        if(delta>=2u){velocity_store(p,a+speed,4,velocity_load(p,a+prepared,4));++copies;}
    }
    u32 x=velocity_load(p,a+0x0eu,4),y=velocity_load(p,a+0x16u,4);
    unsigned negx=x>>31,negy=y>>31;
    if(negx)x=0u-x;
    if(negy)y=0u-y;
    p->d0=x+y;p->d1=y;
    p->sr=(u16)((p->sr&~31u)|((p->d0<x)?16u:0u));
    velocity_logic(p,p->d0,0x80000000u);
    p->cycles=282+(int)(6u*negative+30u*copies+8u*(negx+negy));
    p->retired=27u+negative+copies+negx+negy;
    p->fault=0x45f68u;++p->entries;
    if(!p->d0){
        u32 flags=velocity_load(p,a+0x52u,1);velocity_bit(p,flags,0x80u);
        velocity_store(p,a+0x52u,1,flags&~0x80u);
        p->cycles+=22;++p->retired;p->fault=0x45f82u;
        return velocity_return(p,0x45f84u);
    }
    return velocity_return(p,0x4530cu);
}

static inline u32 velocity_asr(u32 value,unsigned count)
{
    if(!count)return value;
    if(count>=32u)return value&0x80000000u?0xffffffffu:0;
    return (value>>count)|((value&0x80000000u)?(0xffffffffu<<(32u-count)):0);
}
/* 45edc: both deltas and variable ASR.L operations, including the second
 * live read of the shift source after publishing the staged X velocity. */
static int velocity_prepare_delta(VelocityPhase *p)
{
    u32 a=cpu.a_regs[0].l;
    if(!velocity_record(a,0,0x52u))return 0;
    unsigned total_shift=0;
    for(unsigned axis=0;axis<2;axis++){
        u32 target=velocity_load(p,a+(axis?0x46u:0x42u),4);
        u32 position=velocity_load(p,a+(axis?0x12u:0x0au),4);
        u16 shift=(u16)velocity_load(p,0x186560u,2);
        unsigned count=shift&63u;u32 delta=target-position;
        p->d0=(position&0xffff0000u)|shift;
        p->d1=velocity_asr(delta,count);total_shift+=count;
        unsigned extend=!count?(position>target):
            count>=32u?(delta>>31):((delta>>(count-1u))&1u);
        p->sr=(u16)((p->sr&~31u)|(extend?16u:0u));
        velocity_logic(p,p->d1,0x80000000u);
        velocity_store(p,a+(axis?0x4eu:0x4au),4,p->d1);
    }
    p->cycles=160+2*(int)total_shift;p->retired=12;p->fault=0x45f08u;++p->entries;
    return velocity_return(p,0x45f08u);
}

/* 45fde: table selection, two indexed values, optional signed-word doubling
 * and anchor addition. The table bytes remain live ROM data, not constants. */
static int velocity_prepare_target(VelocityPhase *p)
{
    u32 a=cpu.a_regs[0].l;
    if(!velocity_record(a,0x3eu,0x48u))return 0;
    unsigned small=velocity_load(p,a+4u,2)<8u;
    u32 table=small?0x460d8u:0x46038u;
    u32 index=(velocity_load(p,a+0x40u,2)&63u)*2u;
    p->d0=index;p->a1=table+0x20u;
    for(unsigned axis=0;axis<2;axis++){
        u32 address=table+axis*0x20u+index;
        if(!native_memory_ok(address,2,0))return 0;
        u16 value=(u16)velocity_load(p,address,2);
        if(small)value=(u16)(value*2u);
        u16 anchor=(u16)velocity_load(p,a-(axis?0x3au:0x3eu),2);
        u16 result=(u16)(value+anchor);
        p->d1=(p->d1&0xffff0000u)|result;
        p->sr=(u16)((p->sr&~31u)|((result<value)?16u:0u));
        velocity_logic(p,result,0x8000u);
        velocity_store(p,a+(axis?0x46u:0x42u),2,result);
    }
    p->cycles=small?236:230;p->retired=21;p->fault=0x46036u;++p->entries;
    return velocity_return(p,0x46036u);
}

static int velocity_guard_call(VelocityPhase *p,u32 pc,unsigned bit)
{
    u32 address=cpu.a_regs[0].l+0x52u;
    if(cpu.a_regs[0].l>0xffffffu || !native_memory_ok(address,1,0))return 0;
    u32 flags=velocity_load(p,address,1);velocity_bit(p,flags,bit);
    p->fault=pc+4u;p->cycles=16;p->retired=1;++p->entries;
    p->cycles+=(p->sr&4u)?10:12;++p->retired;
    if(p->sr&4u){
        if(pc==0x4538eu){velocity_end(p,0x453a4u,0x45394u,0x6700u,0,10);return 1;}
        return velocity_return(p,0x4530cu);
    }
    if(pc==0x45ebeu){
        if(!native_memory_ok(address,1,1))return 0;
        velocity_store(p,address,1,flags&~0x40u);p->cycles+=20;++p->retired;
        return velocity_call(p,0x45eceu,0x45fdeu);
    }
    return velocity_call(p,pc==0x4538eu?0x45398u:0x454f4u,0x45ebeu);
}
static int velocity_segment(VelocityPhase *p,u32 entry)
{
    switch(entry){
    case 0x45f0au:return velocity_select(p);
    case 0x45edcu:return velocity_prepare_delta(p);
    case 0x45fdeu:return velocity_prepare_target(p);
    case 0x4538eu:case 0x454eau:return velocity_guard_call(p,entry,0x80u);
    case 0x45ebeu:return velocity_guard_call(p,entry,0x40u);
    case 0x45394u:case 0x454f0u:case 0x45ec4u:{
        u32 target=(p->sr&4u)?(entry==0x45394u?0x453a4u:0x4530cu):entry+4u;
        p->cycles=(p->sr&4u)?10:12;p->retired=1;
        velocity_end(p,target,entry,0x6700u,0,p->cycles);return 1;
    }
    case 0x45398u:case 0x454f4u:return velocity_call(p,entry,0x45ebeu);
    case 0x4539cu:case 0x454f8u:p->cycles=4;p->retired=1;entry+=2u;/* fall through */
    case 0x4539eu:case 0x454fau:return velocity_call(p,entry,0x45f0au);
    case 0x453a2u:p->cycles=4;p->retired=1;/* fall through */
    case 0x453a4u:return velocity_call(p,0x453a4u,0x453acu);
    case 0x45ec8u:{
        u32 address=cpu.a_regs[0].l+0x52u;
        if(cpu.a_regs[0].l>0xffffffu || !native_memory_ok(address,1,1))return 0;
        u32 value=velocity_load(p,address,1);velocity_bit(p,value,0x40u);
        velocity_store(p,address,1,value&~0x40u);p->cycles=20;p->retired=1;
        return velocity_call(p,0x45eceu,0x45fdeu);
    }
    case 0x45eceu:return velocity_call(p,entry,0x45fdeu);
    case 0x45ed2u:p->cycles=4;p->retired=1;/* fall through */
    case 0x45ed4u:return velocity_call(p,0x45ed4u,0x45edcu);
    case 0x453a8u:case 0x454feu:case 0x45ed8u:
        p->cycles=4;p->retired=1;return velocity_return(p,entry+2u);
    case 0x4530cu:case 0x453aau:case 0x45500u:case 0x45edau:
    case 0x45f08u:case 0x45f84u:case 0x46036u:return velocity_return(p,entry);
    default:return 0;
    }
}

static CN_FUSION_NOINLINE int fuse_native_velocity(void)
{
    if(!native_velocity_entry(cpu.pc) || !native_velocity_valid || !native_function_allowed())return 0;
    unsigned done=0;
    while(cpu.cycles_remaining>0 && native_velocity_entry(cpu.pc)){
        VelocityPhase p;
        p.d0=cpu.d_regs[0].l;p.d1=cpu.d_regs[1].l;p.a1=cpu.a_regs[1].l;
        p.sp=cpu.a_regs[7].l;p.sr=cpu.sr;p.fault=cpu.fault_pc;
        p.cycles=0;p.retired=p.entries=p.writes=0;
        if(!velocity_segment(&p,cpu.pc) || cpu.cycles_remaining<=p.cycles-p.last)break;
        cpu.d_regs[0].l=p.d0;cpu.d_regs[1].l=p.d1;cpu.a_regs[1].l=p.a1;cpu.a_regs[7].l=p.sp;cpu.sr=p.sr;
        for(unsigned i=0;i<p.writes;i++)native_write(p.write[i].address,p.write[i].size,p.write[i].value);
        native_kernel_finish(p.pc,p.ppc,p.ir,p.fault,p.valid,cpu.cycles_remaining-p.cycles);
        board_native_velocity_instructions+=p.retired;board_native_velocity_entries+=p.entries;done=1;
    }
    board_native_velocity_dispatches+=done;return (int)done;
}
#endif
