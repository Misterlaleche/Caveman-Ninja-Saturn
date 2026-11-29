/* Differential proof of the original 0x315a inactive-object scan.
 * The reference is the unchanged MC68000 interpreter, not a C model.
 * Synthetic active callees return immediately: these cases prove that fusion
 * stops before active work, not that the game's active-object routines work.
 */
#include "board.h"
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static unsigned char rom[CN_PROGRAM_BYTES];
static const unsigned char scan_code[]={
    0x70,0x00,0x10,0x1b,0xe5,0x88,0x41,0xfa,0x05,0x9c,0x4e,0x71,
    0x20,0x70,0x00,0x00,0x08,0x10,0x00,0x07,0x67,0x00,0x00,0x20,
    0x48,0xe7,0x08,0x10,0x4e,0xba,0xff,0xa0,0x4e,0xba,0x01,0xd4,
    0x4e,0x71,0x4e,0xba,0x00,0x84,0x4e,0x71,0x4e,0xba,0x00,0xe2,
    0x4e,0x71,0x4c,0xdf,0x08,0x10,0x51,0xcc,0xff,0xc8
};
typedef struct {
    unsigned count,budget,debt,flags,list,object,index,active_at,guard,mutation,entry;
    unsigned object_odd,slice;
} ScanCase;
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
static void rom_word(unsigned a,unsigned v){rom[a]=(u8)(v>>8);rom[a+1]=(u8)v;}
static void rom_long(unsigned a,unsigned v){rom_word(a,v>>16);rom_word(a+2,v);}
static void ram_byte(unsigned a,unsigned v)
{
    if(a<0x184000u||a>=0x188000u)return;
    unsigned i=(a-0x184000u)>>1,shift=(a&1u)?0:8;
    board.ram[i]=(u16)((board.ram[i]&~(255u<<shift))|((v&255u)<<shift));
}
static void prepare_rom(void)
{
    memset(rom,0,sizeof(rom));rom_long(0,0x187ff0);
    for(unsigned v=1;v<64;v++)rom_long(v*4,0x200);
    rom_word(0x200,0x60fe);
    const unsigned returns[]={0x3118,0x3350,0x3206,0x326a,0x3194};
    for(unsigned i=0;i<sizeof(returns)/sizeof(*returns);i++)rom_word(returns[i],0x4e75);
}
static void run(ScanCase t,int accelerated,Result *r)
{
    memcpy(rom+0x315a,scan_code,sizeof(scan_code));
    for(unsigned i=0;i<256;i++)rom_long(0x36feu+i*4,0x184000u+i*32u+t.object_odd);
    if(t.object)rom_long(0x36feu+(t.index&255u)*4,t.object);
    if(t.mutation)rom[t.mutation]^=1u;
    board_reset(rom,CN_DEFAULT_DIP);board_set_fast_polls(0);
    board_set_native_blocks(accelerated);board_set_slice_exec(accelerated&&t.slice);
    for(unsigned i=0;i<8192;i++)board.ram[i]=(u16)(i*23u+0xa55au);
    for(unsigned i=0;i<256;i++)ram_byte(0x184000u+i*32u+t.object_odd,0x35);
    if(t.object)ram_byte(t.object,0x35);
    for(unsigned i=0;i<64;i++){
        unsigned id=(t.index+i*73u)&255u;
        ram_byte(t.list+i,id);
        if(i==t.active_at){
            unsigned object=(i==0&&t.object)?t.object:0x184000u+id*32u+t.object_odd;
            ram_byte(object,0xb5);
        }
    }
    for(unsigned i=0;i<8;i++){
        cpu.d_regs[i].l=0x98765432u+i*0x14131211u;
        cpu.a_regs[i].l=0x184100u+i*0x80u;
    }
    cpu.a_regs[3].l=t.list;cpu.a_regs[7].l=0x187ff0;
    cpu.write32_cb(&cpu,0x187ff0,0x200);
    cpu.d_regs[4].l=t.count;cpu.pc=0x315a;cpu.ppc=0x3156;cpu.ir=0x383c;
    cpu.sr=(u16)(0x2700u|t.flags);
    cpu.fault_pc=0x13579bdu;cpu.fault_pc_valid=true;
    cpu.fault_address=0x2468aceu;cpu.fault_ir=0x7654;cpu.fault_ssw=0x3210;
    if(t.entry&&t.entry!=cpu.pc){
        if(t.entry&0xff000000u)cpu.pc=t.entry;
        else{
            unsigned steps=0;
            while(cpu.pc!=t.entry&&steps++<32)m68k_step(&cpu);
            if(cpu.pc!=t.entry){fprintf(stderr,"fixture failed to reach %x\n",t.entry);exit(2);}
        }
    }
    cpu.cycles_remaining=-(int)t.debt;cpu.target_cycles=0;
    board_begin_scanline(8);apply_guard(t.guard);observer_calls=0;
    board_execute_cycles((int)t.budget);
    memset(r,0,sizeof(*r));r->cpu=cpu;
    memset(r->cpu.fault_trap,0,sizeof(r->cpu.fault_trap));
    r->board=board;board_get_devices(&r->devices);r->calls=observer_calls;
}
static void emit(const void *data,size_t bytes)
{if(fwrite(data,1,bytes,stdout)!=bytes)exit(3);}
static unsigned compare(ScanCase t,int want_fusion)
{
    run(t,0,&expected);run(t,1,&actual);++checks;
    unsigned fused=0;for(unsigned i=0;i<CN_NATIVE_BLOCK_COUNT;i++)fused+=board_native_iterations[i];
    if(memcmp(&expected,&actual,sizeof(expected))){
        fprintf(stderr,"scan differential failed case=%u count=%x budget=%u debt=%u flags=%x list=%x object=%x index=%u active=%u guard=%u mutation=%x entry=%x slice=%u fused=%u PC=%x/%x SR=%x/%x cycles=%d/%d\n",
            checks,t.count,t.budget,t.debt,t.flags,t.list,t.object,t.index,t.active_at,
            t.guard,t.mutation,t.entry,t.slice,fused,expected.cpu.pc,actual.cpu.pc,
            expected.cpu.sr,actual.cpu.sr,expected.cpu.cycles_remaining,actual.cpu.cycles_remaining);
        const unsigned char *e=(const unsigned char *)&expected,*a=(const unsigned char *)&actual;
        for(size_t i=0;i<sizeof(expected);i++)if(e[i]!=a[i]){
            fprintf(stderr,"first result difference byte %zu: %02x/%02x\n",i,e[i],a[i]);break;
        }
        exit(1);
    }
    if(!emitting&&want_fusion>=0&&((fused!=0)!=(want_fusion!=0))){
        fprintf(stderr,"scan fusion expectation failed case=%u expected=%d got=%u\n",checks,want_fusion,fused);exit(1);
    }
    if(fused)++fused_cases;
    if(emitting){
        emit(&actual.cpu,offsetof(M68kCpu,wait_bus));emit(&actual.board,sizeof(actual.board));
        emit(&actual.devices,sizeof(actual.devices));emit(&actual.calls,sizeof(actual.calls));
    }
    return fused;
}
static ScanCase normal_case(void)
{
    ScanCase t={0};t.count=0xabcd0007;t.budget=752;t.flags=31;
    t.list=0x18749a;t.index=5;t.active_at=~0u;t.slice=1;return t;
}
int main(int argc,char **argv)
{
    if(argc>2||(argc==2&&strcmp(argv[1],"--emit")))return 2;
    emitting=argc==2;prepare_rom();ScanCase t=normal_case();compare(t,1);
    /* Every possible slice cut, both byte lanes, all CCR inputs. */
    for(unsigned odd=0;odd<4;odd++)for(unsigned budget=0;budget<=1100;budget++){
        t=normal_case();t.list+=odd&1u;t.object_odd=odd>>1;t.budget=budget;
        t.flags=(budget+odd)&31u;compare(t,-1);
    }
    /* Continuing scan=86 cycles; preserve more than terminal scan=90. */
    for(unsigned slice=0;slice<2;slice++){
        t=normal_case();t.slice=slice;t.count=0xbeef0001;t.budget=176;compare(t,0);
        t.budget=177;unsigned n=compare(t,1);
        if(!emitting&&n!=1){fputs("expected exactly one skipped iteration\n",stderr);return 1;}
        t=normal_case();t.slice=slice;compare(t,1);
    }
    const unsigned debts[]={0,1,17,85,90,751};
    const unsigned effective[]={0,1,85,86,90,91,175,176,177,262,263,752};
    for(unsigned d=0;d<6;d++)for(unsigned e=0;e<12;e++){
        t=normal_case();t.count=0xfedc0001;t.debt=debts[d];t.budget=debts[d]+effective[e];
        compare(t,effective[e]>176);
    }
    const unsigned counts[]={0,1,2,7,76,255,65535,0xffff0000u,0x1234ffffu};
    for(unsigned c=0;c<9;c++)for(unsigned index=0;index<256;index+=17){
        t=normal_case();t.count=counts[c];t.index=index;compare(t,(counts[c]&65535u)!=0);
    }
    for(unsigned active=0;active<8;active++)for(unsigned budget=1;budget<=1800;budget+=23){
        t=normal_case();t.active_at=active;t.budget=budget;compare(t,-1);
    }
    const unsigned lists[]={0x184000,0x184001,0x187ffe,0x187fff,0x188000,
        0x183fff,0x1bc1c8,0x118749a,0xfffffffe};
    const unsigned objects[]={0x184000,0x184001,0x187ffe,0x187fff,0x188000,
        0x183fff,0x1bc1c8,0x1184001,0xfffffffe,0x18749a};
    for(unsigned i=0;i<sizeof(lists)/sizeof(*lists);i++){
        t=normal_case();t.list=lists[i];t.count=1;compare(t,-1);
    }
    for(unsigned i=0;i<sizeof(objects)/sizeof(*objects);i++){
        t=normal_case();t.object=objects[i];t.count=1;
        compare(t,(objects[i]>=0x184000&&objects[i]<0x188000)?-1:0);
    }
    for(unsigned guard=1;guard<=16;guard++){t=normal_case();t.guard=guard;compare(t,0);}
    for(unsigned i=0;i<24;i++){t=normal_case();t.mutation=0x315a+i;t.count=1;compare(t,0);}
    for(unsigned i=0;i<4;i++){t=normal_case();t.mutation=0x3190+i;t.count=1;compare(t,0);}
    const unsigned entries[]={0x315c,0x315e,0x3160,0x3164,0x3166,0x316a,0x316e,0x3190,0x3194};
    for(unsigned e=0;e<9;e++)for(unsigned budget=1;budget<=752;budget+=31){
        t=normal_case();t.count=0;t.entry=entries[e];t.budget=budget;compare(t,0);
    }
    t=normal_case();t.entry=0x100315a;t.count=1;compare(t,0);
    fprintf(stderr,"object scan: %u differential/guard cases passed; %u accelerated\n",checks,fused_cases);
    return 0;
}
