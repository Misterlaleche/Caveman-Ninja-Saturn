/* Investigation-only ordinary-input continuation of the R05 fixed tape.
 * No ROM, PC, RAM, selector or device mutation. Feedback only selects buttons. */
#include "board.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static unsigned char program[CN_PROGRAM_BYTES];
static unsigned long long hits[CN_PROGRAM_BYTES/2];
static unsigned observed;
#include "snapshot.inc"
static void observe(M68kCpu *c,u32 pc)
{
    (void)c;
    if(pc<CN_PROGRAM_BYTES && !(pc&1u))++hits[pc/2];
    if(pc==0x33ada || pc==0x33aec || pc==0x33af4 || pc==0x33b24 || pc==0x33b52 || pc==0x33b7e || pc==0x1812 || pc==0x184c)
        fprintf(stderr,"instruction,%u,%06x,%04x,%08x,%08x,%08x,%08x\n",board.ticks,pc,cpu.sr,cpu.d_regs[0].l,cpu.d_regs[1].l,cpu.a_regs[0].l,cpu.a_regs[1].l);
}
int main(int argc,char **argv)
{
    if(argc!=8){fprintf(stderr,"usage: continue_probe ROM TAPE ticks jump attack mode tape_out\n");return 2;}
    FILE *f=fopen(argv[1],"rb"),*tape=fopen(argv[2],"rb"),*out=fopen(argv[7],"wb");
    if(!f||!tape||!out||fread(program,1,sizeof program,f)!=sizeof program)return 3;
    fclose(f);board_reset(program,CN_DEFAULT_DIP);
    unsigned ticks=strtoul(argv[3],0,0),jump=strtoul(argv[4],0,0),attack=strtoul(argv[5],0,0),mode=strtoul(argv[6],0,0);
    unsigned previous=~0u,retreat[2]={0,0};
    puts("tick,selector,round,attract,demo,p1x,p1y,p2x,p2y,scrollx,scrolly,p1mode,p2mode,pad,system");
    for(unsigned i=0;i<ticks;i++){
        unsigned pad=0xffff,system=0xfff7;
        unsigned char b[4];
        if(fread(b,1,4,tape)==4){pad=b[0]<<8|b[1];system=b[2]<<8|b[3];}
        else {
            BoardDevices d;board_get_devices(&d);
            unsigned scene=d.ram[d.bank][0];
            unsigned coin_period=mode>=3?120:900,start_period=mode>=3?60:200;
            if(i>=300&&(i-300)%coin_period<4)system&=~3u;
            for(unsigned player=0;player<2;player++){
                unsigned p=255,x=board.ram[(0xe20+player*0x80)/2];
                if(i>=360&&(i-360)%start_period<4)p&=~128u;
                p&=~8u;
                if(i%attack<attack/2)p&=~16u;
                if(i%jump<5)p&=~32u;
                if(mode==0&&board.ctrl[0][3]<832){p=0xf7;if(i%31<7)p&=~32u;if(i%18<3)p&=~16u;retreat[player]=0;}
                if(mode==0&&board.ctrl[0][3]==832){
                    p=255;if(x<1030)retreat[player]=0;if(x>=1065)retreat[player]=1;
                    if(!retreat[player])p&=~8u;else if(x>1056)p&=~4u;
                    if(i%attack<attack/2)p&=~16u;
                    if(i%jump<5)p&=~32u;
                    if(i%200<4)p&=~128u;
                }
                if((mode==2||mode==4)&&scene==4&&x>=1000){p&=~1u;}
                if(mode>=5&&(scene==8||scene==12)&&board.ctrl[0][4]==0){
                    unsigned bx=board.ram[0x2520/2];
                    p|=12u;
                    if(mode==5){
                        if(x<145)p&=~8u;
                        else if(x>155)p&=~4u;
                        else if(i%attack==0)p&=~(bx<x?4u:8u);
                    }else{
                        if(bx<x)p&=~4u;else p&=~8u;
                        if((bx<x?x-bx:bx-x)<64)p|=12u;
                    }
                    if(i%jump<jump/2)p&=~32u;
                }
                pad=(pad&~(255u<<(player*8)))|(p<<(player*8));
            }
        }
        b[0]=(unsigned char)(pad>>8);b[1]=(unsigned char)pad;b[2]=(unsigned char)(system>>8);b[3]=(unsigned char)system;
        if(fwrite(b,1,4,out)!=4)return 4;
        if(getenv("CN_PHASE_OBSERVE")&&board.ticks>=11000){cpu.instr_hook_cb=observe;observed=1;}
        board_step((u16)pad,(u16)system);
        if(getenv("CN_PHASE_SNAPSHOT") && board.ticks==(unsigned)strtoul(getenv("CN_PHASE_SNAPSHOT"),0,0))save_snapshot(argv[7]);
        BoardDevices d;board_get_devices(&d);unsigned scene=d.ram[d.bank][0];
        if(i%120==0||scene!=previous)
            printf("%u,%u,%u,%u,%u,%u,%u,%u,%u,%u,%u,%04x,%04x,%04x,%04x\n",board.ticks,scene,d.ram[d.bank][3],board.ram[0xd7a/2],board.ram[0xd7c/2],board.ram[0xe20/2],board.ram[0xe28/2],board.ram[0xea0/2],board.ram[0xea8/2],board.ctrl[0][3],board.ctrl[0][4],board.ram[0xe16/2],board.ram[0xe96/2],pad,system);
        for(unsigned s=0;s<board.sound_count;s++)fprintf(stderr,"sound,%u,%u,%02x\n",board.ticks,scene,board.sounds[s]);
        previous=scene;
    }
    if(observed){for(unsigned k=0;k<80;k++){unsigned best=0;for(unsigned i=0;i<CN_PROGRAM_BYTES/2;i++)if(hits[i]>hits[best])best=i;if(!hits[best])break;fprintf(stderr,"profile,%06x,%llu\n",best*2,hits[best]);hits[best]=0;}}
    fclose(tape);fclose(out);return 0;
}
