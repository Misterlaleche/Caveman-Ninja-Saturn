/* Original-ROM loops compared against the unchanged instruction interpreter.
 * Catches skipped cycles/writes, wrong byte order, upper-register corruption,
 * crossing slice boundaries and fusion while a callback/IRQ must be observed.
 */
#include "board.h"
#include <stdio.h>
#include <string.h>

static unsigned char rom[CN_PROGRAM_BYTES];
static unsigned checks,failures,observer_calls;
static const unsigned char sprite_code[]={
 0x22,0xbc,0x01,0x80,0x00,0x00,0xd3,0xfc,0x00,0x00,0x00,0x08,
 0xb3,0xfc,0x00,0x1a,0x48,0x00,0x66,0xec,0x4e,0x75};
static const unsigned char stride_code[]={
 0x2c,0x86,0x4d,0xee,0x00,0x80,0x51,0xcf,0xff,0xf8,0x4e,0x75};
#define CHECK(label,test) do{++checks;if(!(test)){++failures; \
 fprintf(stderr,"FAIL %s at line %d\n",label,__LINE__);}}while(0)

static void prepare_rom(void)
{
 memset(rom,0,sizeof(rom));
 rom[1]=0x18;rom[2]=0x7f;rom[3]=0xf0;
 for(unsigned vector=1;vector<64;vector++)rom[vector*4+2]=2;
 rom[0x200]=0x60;rom[0x201]=0xfe;
 memcpy(rom+0x484,sprite_code,sizeof(sprite_code));
 memcpy(rom+0x11e14,stride_code,sizeof(stride_code));
}
static void setup(unsigned loop,unsigned entry,unsigned address,unsigned counter,
                  unsigned value,unsigned flags,int enabled)
{
 board_reset(rom,CN_DEFAULT_DIP);board_set_fast_polls(0);
 board_set_native_blocks(enabled);observer_calls=0;
 for(unsigned i=0;i<8192;i++)board.ram[i]=(unsigned short)(0xa55au+i*13u);
 for(unsigned i=0;i<1024;i++)board.sprites[i]=(unsigned short)(0x5aa5u+i*7u);
 for(unsigned i=0;i<8;i++){
  cpu.d_regs[i].l=0x12345678u+i*0x11111111u;
  cpu.a_regs[i].l=0x184100u+i*0x40u;
 }
 cpu.a_regs[7].l=0x187ff0;cpu.write32_cb(&cpu,0x187ff0,0x200);
 cpu.a_regs[loop?6:1].l=address;
 cpu.d_regs[6].l=value;cpu.d_regs[7].l=0xabcd0000u|counter;
 cpu.pc=entry;cpu.ppc=0x166;cpu.sr=(unsigned short)(0x2700u|flags);
 board_begin_scanline(8);
}
static int compare(unsigned loop,unsigned entry,unsigned address,unsigned counter,
                   unsigned value,unsigned flags,unsigned budget)
{
 setup(loop,entry,address,counter,value,flags,0);board_execute_cycles((int)budget);
 Board before=board;M68kCpu expected=cpu;BoardDevices devices;
 board_get_devices(&devices);memset(expected.fault_trap,0,sizeof(expected.fault_trap));
 setup(loop,entry,address,counter,value,flags,1);board_execute_cycles((int)budget);
 M68kCpu actual=cpu;BoardDevices actual_devices;board_get_devices(&actual_devices);
 memset(actual.fault_trap,0,sizeof(actual.fault_trap));++checks;
 if(memcmp(&before,&board,sizeof(board)) || memcmp(&expected,&actual,sizeof(cpu)) ||
    memcmp(&devices,&actual_devices,sizeof(devices))){
  ++failures;fprintf(stderr,"FAIL differential loop%u entry%x address%x count%u value%x flags%x budget%u PC%x/%x SR%x/%x cycles%d/%d\n",
    loop,entry,address,counter,value,flags,budget,expected.pc,actual.pc,
    expected.sr,actual.sr,expected.cycles_remaining,actual.cycles_remaining);return 0;
 }
 return 1;
}
static void hand_checked(void)
{
 setup(0,0x484,0x1a4000,0,0,0x10,1);board_execute_cycles(240);
 CHECK("sprite fusion is exercised",board_native_iterations[CN_NATIVE_SPRITE_CLEAR]>0);
 CHECK("sprite pointer advances four entries",cpu.a_regs[1].l==0x1a4020);
 CHECK("sprite interior cost remains exact",cpu.pc==0x484 && cpu.cycles_remaining==0);
 CHECK("CMPA flags preserve X",cpu.sr==0x2719);
 for(unsigned i=0;i<4;i++){
  CHECK("sprite high word",board.sprites[i*4]==0x0180);
  CHECK("sprite low word",board.sprites[i*4+1]==0);
  CHECK("sprite other words preserved",board.sprites[i*4+2]==(unsigned short)(0x5aa5u+(i*4+2)*7));
 }
 setup(1,0x11e14,0x184e3a,76,0x80001234u,0x10,1);board_execute_cycles(120);
 CHECK("strided fusion is exercised",board_native_iterations[CN_NATIVE_STRIDED_CLEAR]>0);
 CHECK("strided pointer advances four records",cpu.a_regs[6].l==0x18503a);
 CHECK("DBF retains high word",cpu.d_regs[7].l==0xabcd0048u);
 CHECK("strided cost remains exact",cpu.pc==0x11e14 && cpu.cycles_remaining==0);
 CHECK("MOVE flags and X",cpu.sr==0x2718);
 for(unsigned i=0;i<4;i++){
  CHECK("unaligned long high word",board.ram[0xe3a/2+i*64]==0x8000);
  CHECK("unaligned long low word",board.ram[0xe3a/2+i*64+1]==0x1234);
 }
}
static void differential(void)
{
 const unsigned sprite_entries[]={0x484,0x48a,0x490,0x496};
 const unsigned stride_entries[]={0x11e14,0x11e16,0x11e1a};
 const unsigned sprite_addresses[]={0x1a4000,0x1a4058,0x1a47f0,0x1a47f8};
 const unsigned stride_counts[]={0,1,2,76,0xffff};
 for(unsigned budget=0;budget<=752;budget++)for(unsigned flags=0;flags<32;flags++){
  for(unsigned i=0;i<4;i++)if(!compare(0,0x484,sprite_addresses[i],0,0,flags,budget))return;
  for(unsigned i=0;i<5;i++)if(!compare(1,0x11e14,0x184e3a,stride_counts[i],0x89abcdefu,flags,budget))return;
 }
 for(unsigned budget=0;budget<=752;budget++){
  for(unsigned i=1;i<4;i++)if(!compare(0,sprite_entries[i],0x1a4058,0,0,0x1f,budget))return;
  for(unsigned i=1;i<3;i++)if(!compare(1,stride_entries[i],0x184e3a,76,0x80000000u,0x1f,budget))return;
 }
 const unsigned addresses0[]={0x1a3ff8,0x1a4001,0x1a4002,0x1a47fc,0x1a4800,0x1a4808};
 const unsigned addresses1[]={0x183ffe,0x184000,0x184e3b,0x18743a,0x187ffc,0x187ffe,0x188000};
 const unsigned values[]={0,1,0x80000000u,0xffffffffu};
 for(unsigned budget=1;budget<=752;budget+=7){
  for(unsigned i=0;i<6;i++)if(!compare(0,0x484,addresses0[i],0,0,0x1f,budget))return;
  for(unsigned i=0;i<7;i++)for(unsigned j=0;j<4;j++)
   if(!compare(1,0x11e14,addresses1[i],76,values[j],0x1f,budget))return;
 }
}
static M68kRead16Callback saved_read;
static M68kWrite32Callback saved_write;
static void observer(M68kCpu *c,u32 a){(void)c;(void)a;++observer_calls;}
static void fc_observer(M68kCpu *c,unsigned a){(void)c;(void)a;++observer_calls;}
static int wait_observer(M68kCpu *c,u32 a,M68kSize s,bool w)
{(void)c;(void)a;(void)s;(void)w;++observer_calls;return 0;}
static u16 read_observer(M68kCpu *c,u32 a){++observer_calls;return saved_read(c,a);}
static void write_observer(M68kCpu *c,u32 a,u32 v){++observer_calls;saved_write(c,a,v);}
static void guard(unsigned kind)
{
 switch(kind){
 case 0:cpu.sr|=0x8000;break;
 case 1:cpu.sr=0x2000;cpu.irq_level=5;break;
 case 2:cpu.instr_hook_cb=observer;break;
 case 3:cpu.pc_changed_cb=observer;break;
 case 4:cpu.wait_bus=wait_observer;break;
 case 5:cpu.fc_cb=fc_observer;break;
 case 6:saved_read=cpu.read16_cb;cpu.read16_cb=read_observer;break;
 case 7:saved_write=cpu.write32_cb;cpu.write32_cb=write_observer;break;
 case 8:cpu.model=M68K_MODEL_68010;break;
 case 9:cpu.stopped=true;break;
 case 10:cpu.nmi_pending=true;break;
 }
}
static void guards(void)
{
 for(unsigned loop=0;loop<2;loop++)for(unsigned kind=0;kind<12;kind++){
  unsigned entry=loop?0x11e14:0x484,address=loop?0x184e3a:0x1a4000;
  if(kind==11)rom[entry+1]^=1; /* Different, still valid original opcode. */
  setup(loop,entry,address,76,0x12345678,0,0);guard(kind);board_execute_cycles(752);
  Board expected_board=board;M68kCpu expected=cpu;BoardDevices expected_devices;
  board_get_devices(&expected_devices);unsigned calls=observer_calls;
  memset(expected.fault_trap,0,sizeof(expected.fault_trap));
  setup(loop,entry,address,76,0x12345678,0,1);guard(kind);board_execute_cycles(752);
  M68kCpu actual=cpu;BoardDevices actual_devices;board_get_devices(&actual_devices);
  memset(actual.fault_trap,0,sizeof(actual.fault_trap));
  CHECK("guard preserves board",memcmp(&expected_board,&board,sizeof(board))==0);
  CHECK("guard preserves full CPU",memcmp(&expected,&actual,sizeof(cpu))==0);
  CHECK("guard preserves private devices",memcmp(&expected_devices,&actual_devices,sizeof(actual_devices))==0);
  CHECK("guard preserves observers",observer_calls==calls);
  CHECK("guard refuses native iterations",board_native_iterations[loop]==0);
  if(kind==11)rom[entry+1]^=1;
 }
}
int main(void)
{
 prepare_rom();hand_checked();
 if(!failures){differential();guards();}
 printf("native blocks: %u checks, %u failures\n",checks,failures);
 return failures?1:0;
}
