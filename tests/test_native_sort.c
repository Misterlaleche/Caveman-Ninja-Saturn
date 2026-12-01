/* Compare the production ordering block against real 68000 instructions.
 * Detects wrong branch timing/order, partial-register/byte-lane corruption,
 * skipped slice debt, stale table assumptions, and bypassed observers/faults.
 */
#include "board.h"
#include <stdio.h>
#include <string.h>

static unsigned char rom[CN_PROGRAM_BYTES];
static unsigned checks,failures,observer_calls,accelerated_cases;
static const unsigned char sort_code[]={
 0x74,0x00,0x76,0x00,0x14,0x12,0x16,0x13,0x12,0x02,0x48,0x41,
 0x12,0x03,0xe5,0x8a,0xe5,0x8b,0x28,0x70,0x20,0x00,0x2a,0x70,
 0x30,0x00,0x14,0x2c,0x00,0x1f,0x16,0x2d,0x00,0x1f,0xb4,0x03,
 0x65,0x00,0x00,0x20,0x66,0x00,0x00,0x1e,0x34,0x2c,0x00,0x1a,
 0x48,0x42,0x34,0x2c,0x00,0x3a,0x36,0x2d,0x00,0x1a,0x48,0x43,
 0x36,0x2d,0x00,0x3a,0xb6,0x82,0x65,0x00,0x00,0x04,0x48,0x41,
 0x14,0xc1,0x48,0x41,0x16,0xc1,0x53,0x00,0x66,0xae,0x4e,0x75};
enum { PRIMARY_ASC, PRIMARY_DESC, SECONDARY_DESC, SECONDARY_ASC, EQUAL_KEYS };
typedef struct {
 unsigned mode,count,flags,budget,offset,entry,guard,mutation,seed;
 int debt;
} SortCase;
#define CHECK(label,test) do{++checks;if(!(test)){++failures; \
 fprintf(stderr,"FAIL %s at line %d\n",label,__LINE__);}}while(0)
static unsigned mix(unsigned x){x^=x<<13;x^=x>>17;x^=x<<5;return x;}
static void rom32(unsigned address,unsigned value)
{for(unsigned i=0;i<4;i++)rom[address+i]=(unsigned char)(value>>(24-8*i));}
static unsigned rb(unsigned address){return cpu.read8_cb(&cpu,address);}
static void wb(unsigned address,unsigned value){cpu.write8_cb(&cpu,address,(u8)value);}
static void ww(unsigned address,unsigned value){cpu.write16_cb(&cpu,address,(u16)value);}
static void prepare_rom(void)
{
 memset(rom,0,sizeof(rom));rom32(0,0x187ff0);
 for(unsigned vector=1;vector<64;vector++)rom32(vector*4,0x200);
 rom[0x200]=0x60;rom[0x201]=0xfe; /* Safe caller/exception return target. */
 for(unsigned i=0;i<77;i++)rom32(0x36feu+4*i,0x184e16u+128*i);
 memcpy(rom+0x25d24,sort_code,sizeof(sort_code));
}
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
static void setup(const SortCase *t,int enabled)
{
 /* Mutations affect the actual ROM/table before reset, never a native helper. */
 memcpy(rom+0x25d24,sort_code,sizeof(sort_code));
 rom32(0x3706,0x184f16); /* ID 2, restored between cases. */
 if(t->mutation==1)rom[0x25d25]=1;
 if(t->mutation==2)rom[0x25d77]=0x71;
 if(t->mutation==3)rom32(0x3706,0x184e17); /* Odd secondary-word access. */
 if(t->mutation==4)rom32(0x3706,0x1bc000); /* Protection side effects. */
 if(t->mutation==5)rom32(0x3706,0x187fc6); /* Last word would leave RAM. */
 if(t->mutation==6)rom32(0x3706,0x01184e16); /* 24-bit bus alias. */
 if(t->mutation==7)rom32(0x3706,0x185216); /* Changed but valid object. */
 board_reset(rom,CN_DEFAULT_DIP);board_set_fast_polls(0);board_set_native_blocks(enabled);
 unsigned seed=t->seed?t->seed:0x71bd5e3du;
 for(unsigned i=0;i<8192;i++){seed=mix(seed);board.ram[i]=(u16)seed;}
 for(unsigned i=0;i<8;i++){seed=mix(seed);cpu.d_regs[i].l=seed;seed=mix(seed);cpu.a_regs[i].l=seed;}
 for(unsigned i=0;i<77;i++){
  unsigned address=0x184e16u+128*i;
  unsigned key=t->mode==SECONDARY_DESC?0xffffffffu-i*0x02000000u:
      t->mode==EQUAL_KEYS?0x80008000u:i*0x02000000u;
  wb(0x18749au+i,i);
  wb(address+0x1f,t->mode==PRIMARY_ASC?3*i:t->mode==PRIMARY_DESC?228-3*i:0x80);
  ww(address+0x1a,key>>16);ww(address+0x3a,key);
 }
 if(t->mutation==3)wb(0x184e36,3); /* Match ID 1's primary; force odd word read. */
 if(t->mutation==4)cpu.write16_cb(&cpu,0x1bc004,0xa55a); /* Consumed by later MMIO read. */
 if(t->mutation==8)wb(0x18749c,255); /* Bad next ID after a valid first pair. */
 if(t->mutation==9)wb(0x18749a,255);
 cpu.pc=0x25d24;cpu.ppc=0x25d1e;cpu.ir=0x47f9;cpu.sr=(u16)(0x2700u|t->flags);
 cpu.d_regs[0].l=0x0340ff00u|t->count;cpu.d_regs[1].l=0xaabbccddu^seed;
 cpu.a_regs[0].l=0x36fe;cpu.a_regs[2].l=0x18749au+t->offset;cpu.a_regs[3].l=cpu.a_regs[2].l+1;
 cpu.a_regs[7].l=0x187ff0;cpu.write32_cb(&cpu,0x187ff0,0x200);
 if(t->mutation==10)cpu.a_regs[0].l=0x3702;
 if(t->mutation==11)cpu.a_regs[3].l+=1;
 if(t->mutation==12){cpu.a_regs[2].l=0x187499;cpu.a_regs[3].l=0x18749a;}
 if(t->mutation==13){cpu.a_regs[2].l=0x1874e6;cpu.a_regs[3].l=0x1874e7;}
 if(t->entry && t->entry!=0x25d24){
  unsigned steps=0;
  while(cpu.pc!=t->entry && steps++<64)m68k_step(&cpu);
  CHECK("tail fixture reaches actual instruction entry",cpu.pc==t->entry);
 }
 cpu.cycles_remaining=t->debt;cpu.target_cycles=0;
 board_begin_scanline(8);apply_guard(t->guard);observer_calls=0;
}
static int compare(const SortCase *t,int require_fused,int require_unfused)
{
 setup(t,0);board_execute_cycles((int)t->budget);
 Board expected_board=board;M68kCpu expected=cpu;BoardDevices expected_devices;
 board_get_devices(&expected_devices);unsigned calls=observer_calls;
 memset(expected.fault_trap,0,sizeof(expected.fault_trap));
 setup(t,1);board_execute_cycles((int)t->budget);
 M68kCpu actual=cpu;BoardDevices actual_devices;board_get_devices(&actual_devices);
 memset(actual.fault_trap,0,sizeof(actual.fault_trap));++checks;
 if(memcmp(&expected_board,&board,sizeof(board)) || memcmp(&expected,&actual,sizeof(cpu)) ||
    memcmp(&expected_devices,&actual_devices,sizeof(actual_devices)) || calls!=observer_calls){
  ++failures;fprintf(stderr,"FAIL sort differential mode%u count%u flags%x budget%u offset%u entry%x guard%u mutation%u debt%d PC%x/%x SR%x/%x cycles%d/%d fused%u\n",
    t->mode,t->count,t->flags,t->budget,t->offset,t->entry,t->guard,t->mutation,t->debt,
    expected.pc,actual.pc,expected.sr,actual.sr,expected.cycles_remaining,actual.cycles_remaining,
    board_native_iterations[CN_NATIVE_OBJECT_SORT]);return 0;
 }
 if(board_native_iterations[CN_NATIVE_OBJECT_SORT])++accelerated_cases;
 if(require_fused)CHECK("eligible original ordering pass is accelerated",board_native_iterations[CN_NATIVE_OBJECT_SORT]>0);
 if(require_unfused){
  if(board_native_iterations[CN_NATIVE_OBJECT_SORT])fprintf(stderr,"unexpected fusion: guard%u mutation%u count%u offset%u budget%u iterations%u\n",t->guard,t->mutation,t->count,t->offset,t->budget,board_native_iterations[CN_NATIVE_OBJECT_SORT]);
  CHECK("unsafe ordering pass remains interpreted",board_native_iterations[CN_NATIVE_OBJECT_SORT]==0);
 }
 return !failures;
}
static void hand_checked(void)
{
 SortCase t={.mode=PRIMARY_ASC,.count=2,.budget=752};
 setup(&t,1);
 wb(0x184e35,2);wb(0x184eb5,1);wb(0x184f35,3);
 cpu.d_regs[1].l=0xaabbccdd;board_execute_cycles(752);
 CHECK("both comparisons including terminal are counted",board_native_iterations[CN_NATIVE_OBJECT_SORT]==2);
 CHECK("one pass preserves the expected adjacent order",rb(0x18749a)==1 && rb(0x18749b)==0 && rb(0x18749c)==2);
 CHECK("D0 preserves its upper bytes",cpu.d_regs[0].l==0x0340ff00u);
 CHECK("D1 preserves live byte lanes through swaps",cpu.d_regs[1].l==0xcc00aa02u);
 CHECK("loop exit flags include zero",cpu.sr==0x2704);
 CHECK("RTS returns to the caller and retains debt",cpu.pc==0x200 && cpu.cycles_remaining==-4);
}
static void differential(void)
{
 const unsigned counts[]={2,3,76};
 for(unsigned mode=0;mode<5;mode++)for(unsigned c=0;c<3;c++)for(unsigned flags=0;flags<32;flags++)
 for(unsigned budget=0;budget<=752;budget++){
  SortCase t={.mode=mode,.count=counts[c],.flags=flags,.budget=budget,
    .seed=0x71bd5e3du+mode*100003u+c*54321u+flags*1009u+budget};
  if(!compare(&t,0,0))return;
 }
 const unsigned entries[]={0x25d2e,0x25d48,0x25d6c,0x25d72,0x25d74,0x25d76};
 for(unsigned e=0;e<6;e++)for(unsigned budget=0;budget<=752;budget+=7){
  SortCase t={.mode=SECONDARY_ASC,.count=1,.flags=0x1f,.budget=budget,.entry=entries[e]};
  if(!compare(&t,0,0))return;
 }
 const unsigned tail_counts[]={0,1,2,3,76,77,128,255};
 const unsigned offsets[]={0,1,73,74,75,76};
 const int debts[]={-752,-260,-17,-1,0};
 for(unsigned c=0;c<8;c++)for(unsigned o=0;o<6;o++)for(unsigned d=0;d<5;d++){
  SortCase t={.mode=PRIMARY_DESC,.count=tail_counts[c],.flags=0x1f,.budget=752,.offset=offsets[o],.debt=debts[d]};
  if(!compare(&t,0,0))return;
 }
 CHECK("differential cases actually accelerate",accelerated_cases>100000u);
}
static void guards_and_later_fallback(void)
{
 for(unsigned g=1;g<=16;g++){
  SortCase t={.mode=EQUAL_KEYS,.count=76,.flags=0x1f,.budget=752,.guard=g};
  if(!compare(&t,0,1))return;
 }
 for(unsigned m=1;m<=13;m++){
  SortCase t={.mode=PRIMARY_ASC,.count=76,.flags=0x1f,.budget=752,.mutation=m};
  /* A bad first pair can leave a valid terminal pair, accelerated in R12.
   * Isolate the invalid entry with a budget too short for the next pair. */
  if(m>=9)t.count=2;
  /* First pair stays valid for 3..8. Next lookup must re-check the changed
   * table or invalid ID after at least one real accelerated iteration. */
  if(!compare(&t,(m>=3 && m<=9)||m==12,m==1 || m==2 || m==10 || m==11 || m==13))return;
  if(m==9 || m==12){SortCase first=t;first.budget=260;if(!compare(&first,0,1))return;}
  if(m==3)CHECK("later bad pointer reaches address error after fusion",cpu.pc==0x200 && cpu.a_regs[7].l==0x187fe2);
  if(m==4){BoardDevices state;board_get_devices(&state);CHECK("later MMIO read consumes original latch",!state.latch_valid);}
 }
}
int main(void)
{
 prepare_rom();hand_checked();
 if(!failures)differential();
 if(!failures)guards_and_later_fallback();
 printf("native sort: %u checks, %u failures, %u accelerated comparisons\n",checks,failures,accelerated_cases);
 return failures?1:0;
}
