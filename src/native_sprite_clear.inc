/* Complete original 0x484 sprite clear, including scanline-limited tails.
 * This helper is called only after the native-block observability guard.
 * The ordinary interpreter retains invalid/misaligned memory and the RTS. */
static CN_FUSION_NOINLINE int fuse_native_sprite_clear(void)
{
    unsigned stage;
    switch(cpu.pc){
    case 0x484:stage=0;break;
    case 0x48a:stage=1;break;
    case 0x490:stage=2;break;
    case 0x496:stage=3;break;
    default:return 0;
    }
    u32 address=cpu.a_regs[1].l;
    if(!native_signature_valid[CN_NATIVE_SPRITE_CLEAR] ||
       (address&7u) || address<0x1a4000u || address>0x1a4800u ||
       cpu.int_ack!=interrupt_ack || cpu.reset_cb || cpu.tas_cb || cpu.illg_cb ||
       cpu.operand_program_space || cpu.fault_bus_word_valid)return 0;
    int remaining=cpu.cycles_remaining;
    u32 next=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
    u16 ir=cpu.ir;
    unsigned valid=cpu.fault_pc_valid,retired=0,completed=0;
    while(remaining>0){
        if(stage==0){
            address=cpu.a_regs[1].l;
            if(address>0x1a47f8u)break;
            /* An interior MOVE/ADDA/CMPA/BNE costs 20+16+14+10.
             * Reserve the last iteration for its shorter untaken branch. */
            unsigned until_last=(0x1a4800u-address)/8u-1u;
            if(remaining>=60 && until_last){
                unsigned count=(unsigned)remaining/60u;
                if(count>until_last)count=until_last;
                unsigned index=(address-0x1a4000u)/2u;
                for(unsigned i=0;i<count;i++,index+=4u){
                    board.sprites[index]=0x0180;board.sprites[index+1]=0;
                }
                address+=count*8u;cpu.a_regs[1].l=address;
                /* The final CMPA compares an address below 0x1a4800.
                 * N and C are set; X and all non-CCR bits are preserved. */
                cpu.sr=(u16)((cpu.sr&~15u)|9u);
                remaining-=(int)(count*60u);retired+=count*4u;completed+=count;
                last=0x496u;ir=0x66ecu;fault=0x48cu;valid=0;next=0x484u;
                if(remaining<=0)break;
            }
            unsigned index=(address-0x1a4000u)/2u;
            board.sprites[index]=0x0180;board.sprites[index+1]=0;
            cpu.sr&=(u16)~15u;
            remaining-=20;++retired;
            last=0x484u;ir=0x22bcu;fault=0x48cu;valid=1;next=0x48au;
            stage=1;
        }else if(stage==1){
            cpu.a_regs[1].l+=8u;
            remaining-=16;++retired;
            last=0x48au;ir=0xd3fcu;valid=0;next=0x490u;stage=2;
        }else if(stage==2){
            u32 value=cpu.a_regs[1].l,result=value-0x1a4800u;
            unsigned carry=value<0x1a4800u;
            unsigned overflow=((value^0x1a4800u)&(value^result)&0x80000000u)!=0;
            cpu.sr=(u16)((cpu.sr&~15u)|carry|(overflow?2u:0u)|
                        (result?0u:4u)|((result&0x80000000u)?8u:0u));
            remaining-=14;++retired;
            last=0x490u;ir=0xb3fcu;valid=0;next=0x496u;stage=3;
        }else{
            unsigned taken=!(cpu.sr&4u);
            remaining-=taken?10:8;++retired;++completed;
            last=0x496u;ir=0x66ecu;valid=0;next=taken?0x484u:0x498u;
            if(!taken)break;
            stage=0;
        }
    }
    if(!retired)return 0;
    cpu.cycles_remaining=remaining;
    native_block_finish(next,last,ir,fault);
    cpu.fault_pc_valid=valid!=0;
    board_native_iterations[CN_NATIVE_SPRITE_CLEAR]+=completed;
    return 1;
}
