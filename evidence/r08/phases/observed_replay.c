/* Fixed two-player pad/coin tape only. This verifier never modifies emulated
 * program bytes, PC, RAM, devices, scene selectors or saved state. */
#include "board.h"
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static unsigned char program[CN_PROGRAM_BYTES];
#include "snapshot.inc"
static void observe(M68kCpu *c,u32 pc)
{
    if(pc==0x33ada || pc==0x33aec || pc==0x33af4 || pc==0x33b12 || pc==0x33b24 || pc==0x33b2c || pc==0x33b52 || pc==0x33b7e || pc==0x17cc || pc==0x1812 || pc==0x184c || pc==0x46732 || pc==0x44552){
        unsigned object=c->a_regs[0].l;
        unsigned index=object>=0x184000u&&object<0x187f80u?(object-0x184000u)/2:0;
        fprintf(stderr,"instruction,tick=%u,pc=%06x,d5=%08x,d2=%08x,a0=%08x,a1=%08x,obj_type=%04x,obj_variant=%04x,obj_x=%u,obj_y=%u,exit_timer=%u\n",board.ticks,pc,c->d_regs[5].l,c->d_regs[2].l,object,c->a_regs[1].l,board.ram[index+1],board.ram[index+2],board.ram[index+5],board.ram[index+9],board.ram[index+40]);
    }
}
static unsigned fnv(const void *data,size_t bytes,unsigned h)
{
    const unsigned char *p=data;
    for(size_t i=0;i<bytes;i++){h^=p[i];h*=16777619u;}
    return h;
}
int main(int argc,char **argv)
{
    if(argc!=6)return 2;
    FILE *rom=fopen(argv[1],"rb"),*tape=fopen(argv[2],"rb");
    if(!rom||!tape||fread(program,1,sizeof(program),rom)!=sizeof(program))return 2;
    fclose(rom);board_reset(program,CN_DEFAULT_DIP);
    unsigned wanted=(unsigned)strtoul(argv[3],0,0),trace=(unsigned)strtoul(argv[4],0,0);
    unsigned last_scene=~0u,last_round=~0u;unsigned char b[4];
    while(fread(b,1,4,tape)==4){
        cpu.instr_hook_cb=trace&&((board.ticks>=52250&&board.ticks<=52350)||(board.ticks>=73800&&board.ticks<=73950)||(board.ticks>=75650&&board.ticks<=75800)||(board.ticks>=83050&&board.ticks<=83200)||(board.ticks>=88350&&board.ticks<=88500)||(board.ticks>=103350&&board.ticks<=103500)||(board.ticks>=112050&&board.ticks<=112200)||(board.ticks>=124150&&board.ticks<=129100))?observe:0;
        board_step((u16)(b[0]<<8|b[1]),(u16)(b[2]<<8|b[3]));
        BoardDevices d;board_get_devices(&d);M68kCpu state=cpu;
        if(state.memory)return 3;
        memset(state.fault_trap,0,sizeof(state.fault_trap));
        unsigned scene=d.ram[d.bank][0],round=d.ram[d.bank][3];
        if(scene!=last_scene||round!=last_round||board.ticks==60000||board.ticks==76000||board.ticks==84000||board.ticks==90000||board.ticks==106000||board.ticks==115000||board.ticks==124500||board.ticks==128000||board.ticks==129000){
            unsigned h=fnv(&state,offsetof(M68kCpu,wait_bus),2166136261u);
            h=fnv(&board,sizeof(board),h);h=fnv(&d,sizeof(d),h);
            fprintf(stderr,"state,tick=%u,selector=%02x,round=%u,attract=%u,demo=%u,p1x=%u,p1y=%u,p2x=%u,p2y=%u,state_fnv32=%08x\n",board.ticks,scene,round,board.ram[0xd7a/2],board.ram[0xd7c/2],board.ram[0xe20/2],board.ram[0xe28/2],board.ram[0xea0/2],board.ram[0xea8/2],h);
            last_scene=scene;last_round=round;
        }
        if(board.ticks==60000||board.ticks==76000||board.ticks==84000||board.ticks==90000||board.ticks==106000||board.ticks==115000||board.ticks==124500||board.ticks==128000||board.ticks==129000){
            char path[4096];
            if(snprintf(path,sizeof(path),"%s_tick%u",argv[5],board.ticks)>=(int)sizeof(path))return 4;
            save_snapshot(path);
        }
        /* Read-only probe: no serialized stream is retained. */
    }
    fclose(tape);
    fprintf(stderr,"completed,ticks=%u,record_bytes=%zu\n",board.ticks,offsetof(M68kCpu,wait_bus)+sizeof(board)+sizeof(BoardDevices));
    return board.ticks!=wanted;
}
