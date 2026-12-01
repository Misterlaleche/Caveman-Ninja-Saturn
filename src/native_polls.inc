/* Preserve the original wait and its scanline-sized cycle budget, including
 * the formerly interpreted final ADDI/bit/branch. Whole waiting iterations
 * collapse to one counter update; an incomplete final iteration publishes
 * exactly the instruction boundary the original CPU would have reached. */
static CN_FUSION_NOINLINE int fuse_native_polls(void)
{
    unsigned which,stage;
    switch(cpu.pc){
    case 0x1148:which=0;stage=0;break;
    case 0x1150:which=0;stage=1;break;
    case 0x1158:which=0;stage=2;break;
    case 0x115c:which=1;stage=0;break;
    case 0x1164:which=1;stage=1;break;
    case 0x116c:which=1;stage=2;break;
    default:return 0;
    }
    if(!poll_signature_valid[which] || !native_kernel_allowed())return 0;
    unsigned base=which?0x115cu:0x1148u;
    unsigned period=which?54u:58u;
    u16 *counter=&board.ram[(which?0xd22u:0xd20u)/2u];
    int remaining=cpu.cycles_remaining;
    u32 next=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
    u16 ir=cpu.ir;
    unsigned retired=0,valid=cpu.fault_pc_valid;
    while(remaining>0){
        if(stage==0){
            /* Without a latch the verified protection bit is exactly the
             * fixed blank level for this slice. A matching or unrelated
             * pending latch must instead be consumed by the first BTST. */
            int waiting=which?(!latch_valid && in_vblank):
                              !(board.ram[0xd1c/2]&0x400u);
            if(waiting && remaining>=(int)period){
                unsigned loops=(unsigned)remaining/period;
                u16 result=(u16)(*counter+loops);
                native_arithmetic_flags(1,(u16)(result-1u),result,0xffffu,0x8000u,0,0);
                cpu.sr=(u16)((cpu.sr&~4u)|(which?0u:4u));
                *counter=result;
                remaining-=(int)(loops*period);retired+=3u*loops;
                last=base+16u;ir=which?0x66eeu:0x67eeu;
                fault=base+16u;valid=0;next=base;
                if(remaining<=0)break;
            }
            u16 old=*counter;
            *counter=(u16)(old+1u);
            native_arithmetic_flags(1,old,*counter,0xffffu,0x8000u,0,0);
            remaining-=24;++retired;
            last=base;ir=0x0679u;fault=base+8u;valid=1;next=base+8u;
            stage=1;
        }else if(stage==1){
            unsigned set;
            if(which){
                set=latch_valid?(protection_read(0x1c8u)&8u):in_vblank;
                remaining-=20;ir=0x0839u;
            }else{
                set=board.ram[0xd1c/2]&0x400u;
                board.ram[0xd1c/2]&=(u16)~0x400u;
                remaining-=24;ir=0x08b9u;
            }
            cpu.sr=(u16)((cpu.sr&~4u)|(set?0u:4u));
            ++retired;last=base+8u;fault=base+16u;valid=1;next=base+16u;
            stage=2;
        }else{
            int taken=which?!(cpu.sr&4u):(cpu.sr&4u)!=0;
            remaining-=taken?10:8;++retired;
            last=base+16u;ir=which?0x66eeu:0x67eeu;valid=0;
            next=taken?base:base+18u;
            if(!taken)break;
            stage=0;
        }
    }
    if(!retired)return 0;
    native_kernel_finish(next,last,ir,fault,(int)valid,remaining);
    board_native_kernel_instructions[CN_KERNEL_POLL]+=retired;
    return 1;
}
