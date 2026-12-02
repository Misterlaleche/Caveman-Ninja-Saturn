/* World-v4 title input wait, measured at 0x225ba after coin insertion.
 * Both tested input bytes are ordinary RAM, updated by guest interrupts.
 * Collapse only complete taken iterations within this scanline's budget;
 * all seven instruction entries retain exact tails and original exits. */
static unsigned char native_title_wait_valid;
static void prepare_native_title_wait(void)
{
    static const u8 first[]={
        0x13,0xfc,0x00,0x00,0x00,0x18,0x74,0x98,
        0x13,0xfc,0x00,0x00,0x00,0x18,0x74,0x99,
        0x08,0x39,0x00,0x07,0x00,0x18,0x4d,0x0b,
        0x67,0x00,0x00,0x78
    };
    static const u8 second[]={
        0x08,0x39,0x00,0x07,0x00,0x18,0x4d,0x0a,
        0x67,0x00,0x00,0x58
    };
    static const u8 repeat[]={0x51,0xcf,0xff,0x0a};
    native_title_wait_valid=
        !memcmp(program+0x225bau,first,sizeof(first)) &&
        !memcmp(program+0x2264cu,second,sizeof(second)) &&
        !memcmp(program+0x226aeu,repeat,sizeof(repeat));
}

static CN_FUSION_NOINLINE int fuse_native_title_wait(void)
{
    unsigned stage;
    switch(cpu.pc){
    case 0x225ba:stage=0;break;
    case 0x225c2:stage=1;break;
    case 0x225ca:stage=2;break;
    case 0x225d2:stage=3;break;
    case 0x2264c:stage=4;break;
    case 0x22654:stage=5;break;
    case 0x226ae:stage=6;break;
    default:return 0;
    }
    if(!native_title_wait_valid || !native_kernel_allowed())return 0;
    int remaining=cpu.cycles_remaining;
    u32 next=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
    u16 ir=cpu.ir;
    unsigned retired=0,valid=cpu.fault_pc_valid;
    while(remaining>0){
        if(stage==0){
            unsigned count=cpu.d_regs[7].l&0xffffu;
            /* MOVE.B + MOVE.B + BTST + BEQ + BTST + BEQ + DBF:
             * 20 + 20 + 20 + 10 + 20 + 10 + 10 = 110 cycles.
             * Preserve the terminating DBF (14 cycles) in the exact tail. */
            if(!(board.ram[0xd0a/2]&0x8080u) && remaining>=110 && count){
                unsigned loops=(unsigned)remaining/110u;
                if(loops>count)loops=count;
                board.ram[0x3498/2]=0;
                cpu.d_regs[7].l=(cpu.d_regs[7].l&0xffff0000u)|(count-loops);
                cpu.sr=(u16)((cpu.sr&~15u)|4u);
                remaining-=(int)(loops*110u);retired+=7u*loops;
                last=0x226aeu;ir=0x51cfu;fault=0x22654u;valid=0;next=0x225bau;
                if(remaining<=0)break;
            }
            board.ram[0x3498/2]&=0x00ffu;
            cpu.sr=(u16)((cpu.sr&~15u)|4u);
            remaining-=20;++retired;
            last=0x225bau;ir=0x13fcu;fault=0x225c0u;valid=1;next=0x225c2u;
            stage=1;
        }else if(stage==1){
            board.ram[0x3498/2]&=0xff00u;
            cpu.sr=(u16)((cpu.sr&~15u)|4u);
            remaining-=20;++retired;
            last=0x225c2u;ir=0x13fcu;fault=0x225c8u;valid=1;next=0x225cau;
            stage=2;
        }else if(stage==2 || stage==4){
            unsigned second=stage==4;
            unsigned set=board.ram[0xd0a/2]&(second?0x8000u:0x0080u);
            cpu.sr=(u16)((cpu.sr&~4u)|(set?0u:4u));
            remaining-=20;++retired;
            last=second?0x2264cu:0x225cau;ir=0x0839u;
            fault=last+8u;valid=1;next=fault;
            ++stage;
        }else if(stage==3 || stage==5){
            unsigned second=stage==5,taken=(cpu.sr&4u)!=0;
            remaining-=taken?10:12;++retired;
            last=second?0x22654u:0x225d2u;ir=0x6700u;valid=0;
            next=taken?(second?0x226aeu:0x2264cu):last+4u;
            if(!taken)break;
            ++stage;
        }else{
            unsigned count=(cpu.d_regs[7].l-1u)&0xffffu;
            unsigned taken=count!=0xffffu;
            cpu.d_regs[7].l=(cpu.d_regs[7].l&0xffff0000u)|count;
            remaining-=taken?10:14;++retired;
            last=0x226aeu;ir=0x51cfu;valid=0;
            next=taken?0x225bau:0x226b2u;
            if(!taken)break;
            stage=0;
        }
    }
    if(!retired)return 0;
    native_kernel_finish(next,last,ir,fault,(int)valid,remaining);
    board_native_kernel_instructions[CN_KERNEL_POLL]+=retired;
    return 1;
}
