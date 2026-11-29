/* Read-only original-ROM audio command trace for the same input schedule as
   trace.lua's natural scenario.  No audio chip or game state is modified. */
#include "board.h"
#include <stdio.h>
#include <stdlib.h>
int main(int argc,char **argv)
{
    if(argc!=3){fprintf(stderr,"usage: trace_board MAIN.BIN OUTPUT.tsv\n");return 2;}
    FILE *rom=fopen(argv[1],"rb");
    unsigned char *program=malloc(CN_PROGRAM_BYTES);
    if(!rom || !program || fread(program,1,CN_PROGRAM_BYTES,rom)!=CN_PROGRAM_BYTES)return 2;
    fclose(rom);
    FILE *out=fopen(argv[2],"w");if(!out)return 2;
    fputs("frame\ttick\tcommand\n",out);
    board_reset(program,CN_DEFAULT_DIP);
    for(unsigned frame=0;frame<1800;++frame){
        unsigned short pad=0xffff,system=0xffff;
        if(frame>=90 && frame<96)system&=(unsigned short)~1u;
        if(frame>=150 && frame<156)pad&=(unsigned short)~0x80u;
        if(frame>220){
            if(frame%600<450)pad&=(unsigned short)~8u;
            if(frame%12<6)pad&=(unsigned short)~0x10u;
            if(frame%105<5)pad&=(unsigned short)~0x20u;
        }
        board_step(pad,system);
        for(unsigned i=0;i<board.sound_count;++i)
            fprintf(out,"%u\t%u\t%02X\n",frame,board.ticks,board.sounds[i]);
    }
    fclose(out);free(program);return 0;
}
