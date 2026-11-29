#include "board.h"
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static unsigned char program[CN_PROGRAM_BYTES];
static uint32_t pc_hits[CN_PROGRAM_BYTES / 2];
static uint64_t instructions, pc_outside;
static uint64_t irq[8][8][2], prepares, stopped;
static uint64_t fetches, fetch_slow_required;
static uint64_t major_opcode[16], fetches_by_major[16];
static unsigned major;

void observe_prepare(M68kCpu *c)
{
    ++prepares;
    stopped += c->stopped;
    unsigned level=(unsigned)c->irq_level;
    if(level < 8) ++irq[level][(c->sr >> 8) & 7][c->nmi_pending];
}

void observe_opcode(u32 pc,u16 opcode)
{
    ++instructions;
    if(pc<CN_PROGRAM_BYTES) ++pc_hits[pc >> 1]; else ++pc_outside;
    major=opcode >> 12;
    ++major_opcode[major];
}

void observe_fetch(M68kCpu *c)
{
    ++fetches;
    const u32 masked=c->pc&0xffffffu;
    if((masked&1u)||masked>=CN_PROGRAM_BYTES-1||c->wait_bus||c->fc_cb) ++fetch_slow_required;
    ++fetches_by_major[major];
}

int main(int argc,char **argv)
{
    if(argc!=5)return 2;
    FILE *rom=fopen(argv[1],"rb");
    FILE *tape=strcmp(argv[2],"play-v1")==0?NULL:fopen(argv[2],"rb");
    if(!rom||fread(program,1,sizeof(program),rom)!=sizeof(program)||(!tape&&strcmp(argv[2],"play-v1")!=0))return 2;
    fclose(rom);
    unsigned begin=strtoul(argv[3],NULL,0), end=strtoul(argv[4],NULL,0);
    if(end<=begin)return 2;
    board_reset(program,CN_DEFAULT_DIP);
    unsigned start_iter[CN_NATIVE_BLOCK_COUNT]={0}, start_polls=0;
    for(unsigned frame=0;frame<end;++frame){
        if(frame==begin){
            memset(pc_hits,0,sizeof(pc_hits));
            memset(irq,0,sizeof(irq));
            memset(major_opcode,0,sizeof(major_opcode));
            memset(fetches_by_major,0,sizeof(fetches_by_major));
            instructions=pc_outside=prepares=stopped=fetches=fetch_slow_required=0;
            memcpy(start_iter,board_native_iterations,sizeof(start_iter));
            start_polls=board_poll_skipped_iterations;
        }
        u16 pad=0xffffu, system=0xfff7u;
        if(tape){
            unsigned char b[4];
            if(fread(b,1,4,tape)!=4)return 3;
            pad=(u16)(b[0]<<8|b[1]);
            system=(u16)(b[2]<<8|b[3]);
        }else{
            if(frame>=300&&frame<305)system&=~1u;
            if(frame>=360&&frame<365)pad&=~128u;
            if(frame>=480&&frame<1500){
                pad&=~8u;
                if(frame%20<10)pad&=~16u;
                if(frame%120>=80&&frame%120<90)pad&=~32u;
            }
        }
        board_step(pad,system);
    }
    if(tape)fclose(tape);
    printf("ticks %u %u instructions %" PRIu64 " prepares %" PRIu64 " stopped %" PRIu64 " pc_outside %" PRIu64 " fetches %" PRIu64 " fetch_slow_required %" PRIu64 "\n",begin,end,instructions,prepares,stopped,pc_outside,fetches,fetch_slow_required);
    for(unsigned level=0;level<8;++level)for(unsigned mask=0;mask<8;++mask)for(unsigned nmi=0;nmi<2;++nmi)
        if(irq[level][mask][nmi])printf("irq %u %u %u %" PRIu64 "\n",level,mask,nmi,irq[level][mask][nmi]);
    for(unsigned f=0;f<16;++f)printf("opcode_family %x %" PRIu64 " %" PRIu64 "\n",f,major_opcode[f],fetches_by_major[f]);
    for(unsigned b=0;b<CN_NATIVE_BLOCK_COUNT;++b)printf("native %u %u\n",b,board_native_iterations[b]-start_iter[b]);
    printf("polls %u\n",board_poll_skipped_iterations-start_polls);
    for(unsigned i=0;i<CN_PROGRAM_BYTES/2;++i)if(pc_hits[i])
        printf("pc %06x %02x%02x %u\n",i*2,program[i*2],program[i*2+1],pc_hits[i]);
    return 0;
}
