/* Original stage-loop slices compared with single-instruction execution. */
#include "board.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static unsigned char rom[CN_PROGRAM_BYTES];
static const unsigned char loops[] = {
    0x20,0xc0,0x51,0xc9,0xff,0xfc,0x4e,0x75,
    0x22,0xd8,0x20,0x09,0x02,0x80,0x00,0x00,0x00,0x1f,0x66,0x00,0x00,0x08,
    0xd3,0xfc,0x00,0x00,0x00,0x20,0x51,0xc9,0xff,0xea,0x4e,0x75
};
static const unsigned maps[] = {0x144000,0x146000,0x154000,0x156000};
static const unsigned rows[] = {0x14c000,0x14e000,0x15c000,0x15e000};
static unsigned checks, observed;
static M68kRead32Callback original_read;

static void observe(M68kCpu *c,u32 pc){(void)c;(void)pc;++observed;}
static u32 observe_read(M68kCpu *c,u32 a){++observed;return original_read(c,a);}
static int observe_bus(M68kCpu *c,u32 a,M68kSize size,bool w)
{(void)c;(void)a;(void)size;(void)w;++observed;return 0;}

typedef struct {
    unsigned entry,src,dst,count,value,sr,budget,debt,guard;
} Case;
typedef struct {
    M68kCpu cpu_state;
    Board board_state;
    BoardDevices devices;
    unsigned callbacks;
} Result;
static Result reference,actual;

static void run(Case t,int accelerated,Result *result)
{
    board_reset(rom,CN_DEFAULT_DIP);
    board_set_native_blocks(accelerated);board_set_fast_polls(0);
    board_set_slice_exec(accelerated);
    memset(board.map,0x65,sizeof(board.map));memset(board.row,0xa3,sizeof(board.row));
    cpu.pc=t.entry;cpu.ppc=0x166;cpu.sr=(u16)t.sr;
    cpu.a_regs[0].l=t.entry==0x446 || t.entry==0x448 ? t.dst:t.src;
    cpu.a_regs[1].l=t.dst;cpu.a_regs[7].l=0x187ff0;
    cpu.write32_cb(&cpu,0x187ff0,0x200);cpu.d_regs[0].l=t.value;
    cpu.d_regs[1].l=0x879a0000u|t.count;cpu.cycles_remaining=-(int)t.debt;
    board_begin_scanline(8);
    observed=0;
    switch(t.guard){
    case 1:cpu.instr_hook_cb=observe;break;
    case 2:original_read=cpu.read32_cb;cpu.read32_cb=observe_read;break;
    case 3:cpu.wait_bus=observe_bus;break;
    case 4:cpu.irq_level=5;cpu.sr&=~0x700;break;
    case 5:cpu.trace_pending=true;break;
    case 6:cpu.sr|=0x8000;break;
    case 7:cpu.nmi_pending=true;break;
    case 8:cpu.stopped=true;break;
    case 9:cpu.model=M68K_MODEL_68010;break;
    }
    board_execute_cycles((int)t.budget);
    result->cpu_state=cpu;memset(result->cpu_state.fault_trap,0,sizeof(cpu.fault_trap));
    result->board_state=board;board_get_devices(&result->devices);
    result->callbacks=observed;
}

static void compare(Case t,int require_fast)
{
    run(t,0,&reference);run(t,1,&actual);++checks;
    unsigned fused=board_native_iterations[CN_NATIVE_STAGE_FILL]+board_native_iterations[CN_NATIVE_STAGE_COPY];
    if(memcmp(&reference,&actual,sizeof(reference)) ||
       (require_fast>=0 && (fused!=0)!=(require_fast!=0))){
        fprintf(stderr,"stage case %u failed pc=%x src=%x dst=%x count=%x budget=%u debt=%u guard=%u, expected fast=%d got %u; states equal=%d\n",
            checks,t.entry,t.src,t.dst,t.count,t.budget,t.debt,t.guard,require_fast,fused,
            memcmp(&reference,&actual,sizeof(reference))==0);
        exit(1);
    }
}

/* The only change is in the first fused iteration. The interpreted suffix
   writes already-identical words and cannot accidentally notify on its behalf. */
static void test_fused_map_notification(unsigned copy,unsigned delta)
{
    board_reset(rom,CN_DEFAULT_DIP);
    unsigned plane=copy?2:1;
    for(unsigned i=0;i<2048;++i)
        board.map[plane][i]=0x6565;
    board.map[plane][1]^=(u16)delta;
    memset(rom+0x802,0x65,256);
    cpu.pc=copy?0x44e:0x446;cpu.sr=0x2700;
    cpu.a_regs[0].l=copy?0x802:maps[plane];cpu.a_regs[1].l=maps[plane];
    cpu.d_regs[0].l=0x65656565;cpu.d_regs[1].l=127;
    BoardMapGenerations before=board_map_generations;
    board_execute_cycles(600);
    unsigned id=copy?CN_NATIVE_STAGE_COPY:CN_NATIVE_STAGE_FILL;
    ++checks;
    if(!board_native_iterations[id] || board.map[plane][1]!=0x6565 ||
       (board_map_generations.id[plane]!=before.id[plane])!=((delta&4095u)!=0) ||
       (board_map_generations.word[plane]!=before.word[plane])!=(delta!=0)){
        fprintf(stderr,"missing stage notification copy=%u delta=%x\n",copy,delta);exit(1);
    }
}

int main(void)
{
    for(unsigned i=0;i<sizeof(rom);++i)rom[i]=(unsigned char)(i*13u+(i>>8));
    memset(rom,0,256);rom[1]=0x18;rom[2]=0x7f;rom[3]=0xf0;
    for(unsigned v=1;v<64;v++)rom[v*4+2]=2;
    rom[0x200]=0x60;rom[0x201]=0xfe;memcpy(rom+0x446,loops,sizeof(loops));
    const unsigned bad_dst[]={0x144001,0x1144000,0xfffffffc,0x140000,0x1bc000,0x1b4000,0x145000};
    const unsigned bad_src[]={0x801,0x1000800,0xfffffffc,CN_PROGRAM_BYTES,0x184000,0x1bc000};
    for(unsigned copy=0;copy<2;copy++){
        Case t={copy?0x44e:0x446,0x802,0x144000,127,0xfedc1234,0x271f,752,0,0};
        compare(t,1);
        for(unsigned plane=0;plane<4;plane++){
            t.dst=maps[plane];compare(t,1);
            t.dst=rows[plane];compare(t,copy?0:1);
        }
        t.dst=maps[1]+2u;
        for(unsigned budget=0;budget<=752;budget++){
            t.budget=budget;t.debt=budget%13;t.sr=0x2700|(budget&31);compare(t,-1);
        }
        t.budget=752;t.debt=0;
        for(unsigned residue=0;residue<32;residue+=2){
            t.dst=maps[1]+residue;t.count=65535;compare(t,1);
            t.count=0;compare(t,0);t.count=1;compare(t,-1);
        }
        t.count=127;
        for(unsigned i=0;i<sizeof(bad_dst)/sizeof(*bad_dst);++i){t.dst=bad_dst[i];compare(t,0);}
        for(unsigned i=0;i<12;i++){t.dst=maps[2]+4096-2*i;compare(t,-1);}
        if(copy){
            t.dst=maps[2];
            for(unsigned i=0;i<sizeof(bad_src)/sizeof(*bad_src);++i){t.src=bad_src[i];
                /* Generic execution wraps 0xfffffffc to ROM address zero.
                 * The following valid iterations may then legitimately fuse. */
                t.budget=t.src==0xfffffffcu?60:752;compare(t,0);
                t.budget=752;}
            for(unsigned i=0;i<12;i++){t.src=CN_PROGRAM_BYTES-2*i;compare(t,-1);}
        }
        t.src=0x802;t.dst=maps[2];
        for(unsigned g=1;g<=9;g++){t.guard=g;compare(t,0);}
        t.guard=0;
        unsigned end=copy?0x468:0x44e;
        for(unsigned a=t.entry;a<end;a++){
            rom[a]^=1;compare(t,0);rom[a]^=1;
        }
        Case middle=t;
        const unsigned fill_entries[]={0x448,0x44c};
        const unsigned copy_entries[]={0x450,0x452,0x458,0x45c,0x462,0x466};
        for(unsigned i=0;i<(copy?6u:2u);++i){
            middle.entry=copy?copy_entries[i]:fill_entries[i];
            for(unsigned b=1;b<753;b+=19){middle.budget=b;compare(middle,-1);}
        }
    }
    for(unsigned copy=0;copy<2;++copy){
        test_fused_map_notification(copy,0);
        test_fused_map_notification(copy,0xb000);
        test_fused_map_notification(copy,0x1234);
    }
    printf("%u stage loop differential/guard cases passed\n",checks);
    return 0;
}
