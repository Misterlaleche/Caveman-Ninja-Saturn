#include "board.h"
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <inttypes.h>
#include <stddef.h>
#include <time.h>

static unsigned char program[CN_PROGRAM_BYTES];
static uint32_t hits[CN_PROGRAM_BYTES/2], opcodes[65536];
static uint64_t call_count, candidate_count, outside_count, instruction_count;
static uint64_t slice_budget_count[3];
static uint64_t prepares[3], fetches, batches[2], iterations[2];
static unsigned pending[2];
void profile_prepare(M68kCpu *cpu)
{
    ++prepares[0];
    if (cpu->irq_level) ++prepares[1];
    if (cpu->stopped) ++prepares[2];
}
void profile_fetch(void) { ++fetches; }
static unsigned ram_byte(u32 address)
{
    unsigned word=board.ram[(address-0x184000u)>>1];
    return (address&1u) ? word&255u : word>>8;
}
static unsigned scan_iterations(M68kCpu *cpu, unsigned reserve)
{
    const unsigned cost=86;
    if(cpu->cycles_remaining<=(int)(cost+reserve))return 0;
    unsigned budget=(unsigned)(cpu->cycles_remaining-1-reserve)/cost;
    const unsigned count=cpu->d_regs[4].l&0xffffu;
    if(budget>count)budget=count;
    u32 list=cpu->a_regs[3].l;
    if(list<0x18749au || list>=0x1874e7u || count>=0x1874e7u-list)return 0;
    unsigned n=0;
    while(n<budget){
        unsigned index=ram_byte(list+n);
        if(index>76u)break;
        const unsigned char *p=program+0x36feu+index*4u;
        u32 object=(u32)p[0]<<24|(u32)p[1]<<16|(u32)p[2]<<8|p[3];
        if(object<0x184000u || object>=0x188000u || (ram_byte(object)&0x80u))break;
        ++n;
    }
    return n;
}
void profile_fuse(u32 address)
{
    ++call_count;
    switch (address) {
    case 0x1148u: case 0x115cu: case 0x484u: case 0x11e14u:
    case 0x25d24u: case 0x446u: case 0x44eu: case 0x3294u: case 0x32f0u:
        ++candidate_count;
        if (cpu.cycles_remaining > 316) ++slice_budget_count[0];
        if (cpu.cycles_remaining > 136) ++slice_budget_count[1];
        if (cpu.cycles_remaining > 40) ++slice_budget_count[2];
        break;
    }
}
void profile_opcode(M68kCpu *cpu, u32 address, u16 opcode)
{
    if(address==0x315a){
        for(unsigned policy=0;policy<2;++policy){
            if(pending[policy]){--pending[policy];continue;}
            unsigned n=scan_iterations(cpu,policy?90:0);
            if(n){
                pending[policy]=n-1;
                ++batches[policy];
                iterations[policy]+=n;
            }
        }
    }
    ++instruction_count;
    ++opcodes[opcode];
    if (address < CN_PROGRAM_BYTES) ++hits[address >> 1]; else ++outside_count;
}
static double seconds(struct timespec start, struct timespec finish)
{
    return (double)(finish.tv_sec-start.tv_sec)+(double)(finish.tv_nsec-start.tv_nsec)/1e9;
}
int main(int argc, char **argv)
{
    if(argc!=6)return 2;
    FILE *rom=fopen(argv[1],"rb"), *tape=fopen(argv[2],"rb");
    if(!rom||!tape||fread(program,1,sizeof(program),rom)!=sizeof(program))return 2;
    char *end;
    unsigned start_tick=strtoul(argv[3],&end,0), limit=strtoul(argv[4],&end,0), native=strtoul(argv[5],&end,0);
    fclose(rom);
    board_reset(program,CN_DEFAULT_DIP);
    board_set_native_blocks(native);
    board_set_fast_polls(native);
    unsigned char b[4];
    struct timespec start, finish;
    uint32_t start_iter[CN_NATIVE_BLOCK_COUNT], start_polls=0;
    unsigned start_slices=0;
    if (start_tick == 0) timespec_get(&start, TIME_UTC);
    for(unsigned frame=0;frame<limit;++frame){
        if(fread(b,1,4,tape)!=4)return 3;
        if(frame==start_tick && start_tick){
            for(unsigned i=0;i<CN_PROGRAM_BYTES/2;++i)hits[i]=0;
            for(unsigned i=0;i<65536;++i)opcodes[i]=0;
            call_count=candidate_count=outside_count=instruction_count=0;
            for (unsigned i=0;i<3;++i)slice_budget_count[i]=0;
            for(unsigned i=0;i<3;++i)prepares[i]=0;
            for(unsigned i=0;i<2;++i)batches[i]=iterations[i]=0;
            fetches=0;
            for(unsigned i=0;i<CN_NATIVE_BLOCK_COUNT;++i)start_iter[i]=board_native_iterations[i];
            start_polls=board_poll_skipped_iterations;
            start_slices=board_slice_executions;
            timespec_get(&start, TIME_UTC);
        }
        board_step((u16)(b[0]<<8|b[1]),(u16)(b[2]<<8|b[3]));
    }
    timespec_get(&finish, TIME_UTC);
    fclose(tape);
    printf("start %u end %u native %u seconds %.3f instructions %" PRIu64 " outside %" PRIu64 " callback_calls %" PRIu64 " candidate_pc %" PRIu64 " candidate_budget %" PRIu64 "/%" PRIu64 "/%" PRIu64 " slices %u polls %u\n",start_tick,limit,native,seconds(start,finish),instruction_count,outside_count,call_count,candidate_count,slice_budget_count[0],slice_budget_count[1],slice_budget_count[2],board_slice_executions-start_slices,board_poll_skipped_iterations-start_polls);
    printf("prepare %" PRIu64 " irq_nonzero %" PRIu64 " stopped %" PRIu64 " extension_fetches %" PRIu64 "\n",prepares[0],prepares[1],prepares[2],fetches);
    for(unsigned i=0;i<2;i++)printf("scan reserve_policy %u batches %" PRIu64 " iterations %" PRIu64 "\n",i,batches[i],iterations[i]);
    for (unsigned i=0;i<CN_NATIVE_BLOCK_COUNT;i++) printf("fused %u %u\n",i,board_native_iterations[i]-(start_tick?start_iter[i]:0));
    for (unsigned i=0;i<CN_PROGRAM_BYTES/2;i++) if(hits[i]) printf("pc %06x %04x %u\n",i*2,(unsigned)program[i*2]*256+program[i*2+1],hits[i]);
    for (unsigned i=0;i<65536;i++) if(opcodes[i]) printf("op %04x %u\n",i,opcodes[i]);
}
