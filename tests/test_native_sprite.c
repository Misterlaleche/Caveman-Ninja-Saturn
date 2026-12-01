/* Original sprite-packet loops versus the real 68000 interpreter.
 * Catches byte-lane/flip/offset mistakes, descriptor overrides, register-lane
 * corruption, slice debt, out-of-window accesses and bypassed observations.
 * --emit serializes completed CPU/Board/device states for a separately built
 * R05 oracle; it does not require the new native counters to exist. */
#include "board.h"
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static unsigned char rom[CN_PROGRAM_BYTES];
/* World ver.4 bytes 003294..00334f, independently listed by Ghidra. */
static const unsigned char normal_code[]={
    0x34,0xa8,0x00,0x32,0x32,0x2b,0x00,0x06,0xd3,0x52,0x02,0x52,
    0x01,0xff,0x12,0x13,0x83,0x12,0x35,0x6b,0x00,0x02,0x00,0x02,
    0x35,0x68,0x00,0x30,0x00,0x04,0x32,0x2b,0x00,0x04,0xd3,0x6a,
    0x00,0x04,0x02,0x6a,0x01,0xff,0x00,0x04,0x12,0x28,0x00,0x01,
    0x4a,0x2b,0x00,0x01,0x67,0x00,0x00,0x06,0x12,0x2b,0x00,0x01,
    0x83,0x2a,0x00,0x04,0x8d,0x6a,0x00,0x04,0xd5,0xfc,0x00,0x00,
    0x00,0x08,0xd7,0xfc,0x00,0x00,0x00,0x08,0x51,0xc8,0xff,0xae,
    0x23,0xca,0x00,0x18,0x4d,0x92,0x4e,0x75
};
static const unsigned char flip_code[]={
    0x34,0xa8,0x00,0x32,0x32,0x2b,0x00,0x06,0xd3,0x52,0x02,0x52,
    0x01,0xff,0x12,0x13,0x83,0x12,0x08,0x52,0x00,0x05,0x35,0x6b,
    0x00,0x02,0x00,0x02,0x35,0x68,0x00,0x30,0x00,0x04,0x32,0x2b,
    0x00,0x04,0x44,0x41,0x06,0x41,0xff,0xf0,0xd3,0x6a,0x00,0x04,
    0x02,0x6a,0x01,0xff,0x00,0x04,0x12,0x28,0x00,0x01,0x4a,0x2b,
    0x00,0x01,0x67,0x00,0x00,0x06,0x12,0x2b,0x00,0x01,0x83,0x2a,
    0x00,0x04,0x8d,0x6a,0x00,0x04,0xd5,0xfc,0x00,0x00,0x00,0x08,
    0xd7,0xfc,0x00,0x00,0x00,0x08,0x51,0xc8,0xff,0xa4,0x60,0x98
};
typedef struct {
    unsigned flip,variant,count,budget,flags,object,source,dest,x,y,dx,dy,palette;
    unsigned guard,entry,mutation,debt;
} SpriteCase;
typedef struct {M68kCpu cpu;Board board;BoardDevices devices;unsigned calls;} Result;
static Result expected,actual;
static unsigned checks,fused_cases,observer_calls,emitting;
static M68kRead8Callback saved_read8;
static M68kRead16Callback saved_read16;
static M68kRead32Callback saved_read32;
static M68kWrite8Callback saved_write8;
static M68kWrite16Callback saved_write16;
static M68kWrite32Callback saved_write32;
static void observer(M68kCpu *c,u32 a){(void)c;(void)a;++observer_calls;}
static void fc_observer(M68kCpu *c,unsigned a){(void)c;(void)a;++observer_calls;}
static int wait_observer(M68kCpu *c,u32 a,M68kSize s,bool w)
{(void)c;(void)a;(void)s;(void)w;++observer_calls;return 0;}
static u8 read8_observer(M68kCpu *c,u32 a){++observer_calls;return saved_read8(c,a);}
static u16 read16_observer(M68kCpu *c,u32 a){++observer_calls;return saved_read16(c,a);}
static u32 read32_observer(M68kCpu *c,u32 a){++observer_calls;return saved_read32(c,a);}
static void write8_observer(M68kCpu *c,u32 a,u8 v){++observer_calls;saved_write8(c,a,v);}
static void write16_observer(M68kCpu *c,u32 a,u16 v){++observer_calls;saved_write16(c,a,v);}
static void write32_observer(M68kCpu *c,u32 a,u32 v){++observer_calls;saved_write32(c,a,v);}
static void apply_guard(unsigned kind)
{
    switch(kind){
    case 1:cpu.sr|=0x8000u;break;
    case 2:cpu.sr=0x2000;cpu.irq_level=5;break;
    case 3:cpu.instr_hook_cb=observer;break;
    case 4:cpu.pc_changed_cb=observer;break;
    case 5:cpu.fc_cb=fc_observer;break;
    case 6:cpu.wait_bus=wait_observer;break;
    case 7:saved_read8=cpu.read8_cb;cpu.read8_cb=read8_observer;break;
    case 8:saved_read16=cpu.read16_cb;cpu.read16_cb=read16_observer;break;
    case 9:saved_read32=cpu.read32_cb;cpu.read32_cb=read32_observer;break;
    case 10:saved_write8=cpu.write8_cb;cpu.write8_cb=write8_observer;break;
    case 11:saved_write16=cpu.write16_cb;cpu.write16_cb=write16_observer;break;
    case 12:saved_write32=cpu.write32_cb;cpu.write32_cb=write32_observer;break;
    case 13:cpu.model=M68K_MODEL_68010;break;
    case 14:cpu.stopped=true;break;
    case 15:cpu.nmi_pending=true;break;
    case 16:cpu.trace_pending=true;break;
    }
}
static void rom_word(unsigned address,unsigned value)
{rom[address]=(u8)(value>>8);rom[address+1]=(u8)value;}
static void prepare_rom(void)
{
    for(unsigned i=0;i<sizeof(rom);i++)rom[i]=(u8)(i*13u+(i>>8));
    memset(rom,0,256);rom_word(0,0x18);rom_word(2,0x7ff0);
    for(unsigned v=1;v<64;v++)rom_word(v*4+2,0x200);
    rom[0x200]=0x60;rom[0x201]=0xfe;
}
static void run(SpriteCase t,int accelerated,Result *result)
{
    memcpy(rom+0x3294,normal_code,sizeof(normal_code));
    memcpy(rom+0x32f0,flip_code,sizeof(flip_code));
    if(t.mutation)rom[t.mutation]^=1;
    if(t.source>=0x4000&&t.source<CN_PROGRAM_BYTES&&!(t.source&1u)){
        for(unsigned i=0;i<64&&t.source+i*8<=CN_PROGRAM_BYTES-8;i++){
            unsigned address=t.source+i*8;
            rom[address]=(u8)(0x35u+i*7u);
            rom[address+1]=(u8)((t.variant==1||(t.variant==2&&(i&1u)))?(0x81u+i*0x19u):0);
            rom_word(address+2,0x1400u+i*3u);
            rom_word(address+4,t.dx+i*0x111u);rom_word(address+6,t.dy-i*0x117u);
        }
    }
    board_reset(rom,CN_DEFAULT_DIP);board_set_fast_polls(0);
    board_set_native_blocks(accelerated);board_set_slice_exec(accelerated);
    for(unsigned i=0;i<8192;i++)board.ram[i]=(u16)(i*23u+0xa55au);
    for(unsigned i=0;i<1024;i++)board.sprites[i]=(u16)(i*11u+0x5432u);
    for(unsigned i=0;i<8;i++){
        cpu.d_regs[i].l=0x98765432u+i*0x14131211u;
        cpu.a_regs[i].l=0x184100u+i*0x80u;
    }
    if(t.object>=0x184000&&t.object<=0x187fcc&&!(t.object&1u)){
        unsigned index=(t.object-0x184000)/2;
        board.ram[index]=0xc512;board.ram[index+0x30/2]=(u16)t.x;board.ram[index+0x32/2]=(u16)t.y;
    }
    cpu.pc=t.flip?0x32f0:0x3294;cpu.ppc=0x328c;cpu.ir=0x6600;
    cpu.sr=(u16)(0x2700u|t.flags);cpu.a_regs[0].l=t.object;
    cpu.a_regs[2].l=t.dest;cpu.a_regs[3].l=t.source;
    cpu.a_regs[7].l=0x187ff0;cpu.write32_cb(&cpu,0x187ff0,0x200);
    cpu.d_regs[0].l=0xabcd0000u|t.count;cpu.d_regs[1].l=0x87654321u;
    cpu.d_regs[6].l=0xcafe0000u|t.palette;
    if(t.entry&&t.entry!=cpu.pc){
        unsigned steps=0;
        while(cpu.pc!=t.entry&&steps++<64)m68k_step(&cpu);
        if(cpu.pc!=t.entry){fprintf(stderr,"fixture failed to reach %x from %x\n",t.entry,t.flip?0x32f0:0x3294);exit(2);}
    }
    cpu.cycles_remaining=-(int)t.debt;cpu.target_cycles=0;
    board_begin_scanline(8);apply_guard(t.guard);observer_calls=0;
    board_execute_cycles((int)t.budget);
    memset(result,0,sizeof(*result));result->cpu=cpu;
    memset(result->cpu.fault_trap,0,sizeof(result->cpu.fault_trap));
    result->board=board;board_get_devices(&result->devices);result->calls=observer_calls;
}
static void emit(const void *data,size_t bytes)
{if(fwrite(data,1,bytes,stdout)!=bytes)exit(3);}
static unsigned compare(SpriteCase t,int expected_fusion)
{
    run(t,0,&expected);run(t,1,&actual);++checks;
    unsigned fused=0;for(unsigned i=0;i<CN_NATIVE_BLOCK_COUNT;i++)fused+=board_native_iterations[i];
    if(memcmp(&expected,&actual,sizeof(expected))){
        fprintf(stderr,"sprite differential failed case=%u flip=%u variant=%u count=%u budget=%u debt=%u flags=%x object=%x source=%x dest=%x guard=%u entry=%x mutation=%x fused=%u PC=%x/%x SR=%x/%x cycles=%d/%d\n",checks,t.flip,t.variant,t.count,t.budget,t.debt,t.flags,t.object,t.source,t.dest,t.guard,t.entry,t.mutation,fused,expected.cpu.pc,actual.cpu.pc,expected.cpu.sr,actual.cpu.sr,expected.cpu.cycles_remaining,actual.cpu.cycles_remaining);
        const unsigned char *e=(const unsigned char *)&expected,*a=(const unsigned char *)&actual;
        for(size_t i=0;i<sizeof(expected);i++)if(e[i]!=a[i]){fprintf(stderr,"first differing result byte %zu: %02x/%02x\n",i,e[i],a[i]);break;}
        exit(1);
    }
    if(!emitting&&expected_fusion>=0&&((fused!=0)!=(expected_fusion!=0))){
        fprintf(stderr,"sprite fusion expectation failed case=%u flip=%u count=%u budget=%u expected=%d got=%u\n",checks,t.flip,t.count,t.budget,expected_fusion,fused);exit(1);
    }
    if(fused)++fused_cases;
    if(emitting){
        emit(&actual.cpu,offsetof(M68kCpu,wait_bus));emit(&actual.board,sizeof(actual.board));
        emit(&actual.devices,sizeof(actual.devices));emit(&actual.calls,sizeof(actual.calls));
    }
    return fused;
}
static SpriteCase normal_case(unsigned flip)
{
    SpriteCase t={0};t.flip=flip;t.count=7;t.budget=752;t.flags=0x1f;
    t.object=0x184e16;t.source=0x6002;t.dest=0x1a4002;
    t.x=0x0102;t.y=0x0201;t.dx=0xfffdu;t.dy=0x7fff;t.palette=0x1234;return t;
}
int main(int argc,char **argv)
{
    if(argc>2||(argc==2&&strcmp(argv[1],"--emit")))return 2;
    emitting=argc==2;prepare_rom();
    for(unsigned flip=0;flip<2;flip++){
        SpriteCase t=normal_case(flip);compare(t,1);
        for(unsigned variant=0;variant<3;variant++){
            t=normal_case(flip);t.variant=variant;
            /* No debt in this sweep: every requested budget is a distinct
             * effective cut. Debt is varied independently below. */
            for(unsigned budget=0;budget<=1100;budget++){
                t.budget=budget;t.debt=0;t.flags=budget&31u;compare(t,-1);
            }
        }
        /* Prefix before final DBF; its last instruction may overdraw. */
        const unsigned rejected[2][2]={{262,276},{290,304}};
        for(unsigned variant=0;variant<2;variant++){
            t=normal_case(flip);t.variant=variant;t.count=1;
            t.budget=rejected[flip][variant];compare(t,0);
            ++t.budget;
            unsigned fused=compare(t,1);
            if(!emitting&&fused!=1){fprintf(stderr,"boundary must fuse exactly one iteration\n");return 1;}
        }
        const unsigned debts[]={1,17,18,19,20,752};
        const unsigned effective[]={0,1,272,286,300,314,562,563,576,577,618,619,632,633,752,1100};
        for(unsigned variant=0;variant<2;variant++)
        for(unsigned d=0;d<sizeof(debts)/sizeof(*debts);d++)
        for(unsigned e=0;e<sizeof(effective)/sizeof(*effective);e++){
            t=normal_case(flip);t.variant=variant;t.count=1;t.debt=debts[d];
            t.budget=effective[e]+t.debt;t.flags=(d+e)&31u;
            unsigned first=(flip?300u:272u)+(variant?14u:0u);
            unsigned wanted=(effective[e]>rejected[flip][variant])+
                (effective[e]>first+rejected[flip][variant]);
            unsigned fused=compare(t,wanted!=0);
            if(!emitting&&fused!=wanted){fprintf(stderr,"debt case must preserve the exact effective-budget admission\n");return 1;}
        }
        const unsigned counts[]={0,1,2,3,7,255,65535};
        const unsigned offsets[]={0,1,0x100,0x1ff,0x7fff,0x8000,0xffff};
        for(unsigned c=0;c<7;c++)for(unsigned o=0;o<7;o++){
            t=normal_case(flip);t.count=counts[c];t.x=offsets[o];t.y=offsets[6-o];
            t.dx=offsets[(o+2)%7];t.dy=offsets[(o+3)%7];t.palette=offsets[(o+4)%7];
            t.variant=o%3;t.budget=2000;compare(t,1);
        }
        for(unsigned i=0;i<20;i++){
            t=normal_case(flip);t.dest=0x1a4800-i*2u;compare(t,-1);
            t=normal_case(flip);t.source=CN_PROGRAM_BYTES-i*2u;compare(t,-1);
            t=normal_case(flip);t.object=0x188000-0x34u-i*2u;compare(t,1);
        }
        const unsigned bad_obj[]={0x184e17,0x184000-2,0x187fce,0x1a4000,0x1bc000,0x1184e16,0xfffffffe};
        const unsigned bad_src[]={0x6003,0x184e16,0x1bc000,CN_PROGRAM_BYTES,0x1006002,0xfffffffc};
        const unsigned bad_dst[]={0x1a4001,0x1a3ffe,0x1a47fa,0x1a4800,0x184000,0x1bc000,0x11a4000,0xfffffffc};
        /* Preserve full-budget parity even if an interpreted high address
         * wraps into a valid terminal packet. A one-packet budget separately
         * checks that the invalid entry itself never accelerates. */
        for(unsigned i=0;i<sizeof(bad_obj)/sizeof(*bad_obj);i++){t=normal_case(flip);t.object=bad_obj[i];t.count=1;compare(t,-1);t.budget=400;compare(t,0);}
        for(unsigned i=0;i<sizeof(bad_src)/sizeof(*bad_src);i++){t=normal_case(flip);t.source=bad_src[i];t.count=1;compare(t,-1);t.budget=400;compare(t,0);}
        for(unsigned i=0;i<sizeof(bad_dst)/sizeof(*bad_dst);i++){t=normal_case(flip);t.dest=bad_dst[i];t.count=1;compare(t,-1);t.budget=400;compare(t,0);}
        for(unsigned guard=1;guard<=16;guard++){t=normal_case(flip);t.guard=guard;compare(t,0);}
        unsigned start=flip?0x32f0:0x3294,bytes=flip?sizeof(flip_code):sizeof(normal_code);
        for(unsigned i=0;i<bytes;i++){t=normal_case(flip);t.mutation=start+i;t.count=1;compare(t,0);}
        t=normal_case(flip);t.mutation=0x32e8;t.count=1;compare(t,0);
        const unsigned normal_entries[]={0x3298,0x329c,0x329e,0x32a2,0x32a4,0x32a6,0x32ac,0x32b2,0x32b6,0x32ba,0x32c0,0x32c4,0x32c8,0x32cc,0x32d0,0x32d4,0x32d8,0x32de,0x32e4,0x32e8,0x32ee};
        const unsigned flip_entries[]={0x32f4,0x32f8,0x32fa,0x32fe,0x3300,0x3302,0x3306,0x330c,0x3312,0x3316,0x3318,0x331c,0x3320,0x3326,0x332a,0x332e,0x3332,0x3336,0x333a,0x333e,0x3344,0x334a,0x334e};
        unsigned n=flip?sizeof(flip_entries)/sizeof(*flip_entries):sizeof(normal_entries)/sizeof(*normal_entries);
        for(unsigned i=0;i<n;i++)for(unsigned budget=1;budget<=752;budget+=31){
            t=normal_case(flip);t.variant=1;t.count=0;t.entry=flip?flip_entries[i]:normal_entries[i];t.budget=budget;compare(t,0);
        }
    }
    fprintf(stderr,"sprite loops: %u differential/guard cases passed; %u accelerated\n",checks,fused_cases);
    return 0;
}
