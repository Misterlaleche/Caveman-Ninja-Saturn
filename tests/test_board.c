/* Expectations are hand-derived from MAME 0.276 cninja_map/deco104/deco_irq.
 * Catch old Edward Randy addresses, wrong byte lanes, omitted latch/bank
 * side effects, wrong IRQ priority and PC-specific core shortcuts.
 */
#include "board.h"
#include <stdio.h>
#include <string.h>

static unsigned char rom[CN_PROGRAM_BYTES];
static unsigned checks,failures;
#define EQ(label,got,want) do { unsigned long a=(unsigned long)(got),b=(unsigned long)(want); \
 ++checks; if(a!=b){++failures;fprintf(stderr,"FAIL %s: got 0x%lx want 0x%lx\n",label,a,b);} }while(0)
static unsigned r16(unsigned a){return cpu.read16_cb(&cpu,a);}
static void w16(unsigned a,unsigned v){cpu.write16_cb(&cpu,a,(u16)v);}
static void w8(unsigned a,unsigned v){cpu.write8_cb(&cpu,a,(u8)v);}
static void reset(void)
{
 memset(rom,0,sizeof(rom));
 rom[1]=0x18;rom[2]=0x7f;rom[3]=0xfc;
 rom[6]=1;rom[0x100]=0x60;rom[0x101]=0xfe;
 board_reset(rom,CN_DEFAULT_DIP);
}
static void test_bus(void)
{
 reset();
 EQ("reset stack vector",cpu.a_regs[7].l,0x187ffc);
 EQ("reset PC vector",cpu.pc,0x100);
 rom[0x200]=0x12;rom[0x201]=0x34;rom[0x202]=0x56;rom[0x203]=0x78;
 EQ("ROM big endian long",cpu.read32_cb(&cpu,0x200),0x12345678);
 EQ("ROM byte even",cpu.read8_cb(&cpu,0x200),0x12);
 EQ("ROM byte odd",cpu.read8_cb(&cpu,0x201),0x34);
 w16(0x200,0xabcd);EQ("immutable program",r16(0x200),0x1234);
 EQ("ROM end does not alias",r16(0xc0000),0xffff);
 w16(0x184000,0xabcd);w8(0x184000,0x12);w8(0x184001,0x34);
 EQ("RAM byte masks",r16(0x184000),0x1234);
 cpu.write32_cb(&cpu,0x184002,0x89abcdef);
 EQ("RAM high word",board.ram[1],0x89ab);EQ("RAM low word",board.ram[2],0xcdef);
 w16(0x187ffe,0x5678);EQ("RAM last word",board.ram[8191],0x5678);
 w16(0x194000,0xbeef);EQ("ER RAM address unmapped",r16(0x194000),0xffff);
 EQ("ER RAM did not corrupt CN RAM",board.ram[0],0x1234);
 for(unsigned k=0;k<4;k++){
  unsigned base=0x140000+(k/2)*0x10000;
  w16(base+0x4000+(k%2)*0x2000,0x1234+k);
  EQ("tilemap bus",board.map[k][0],0x1234+k);
  w16(base+0xc000+(k%2)*0x2000+0x7fe,0x4567+k);
  EQ("row last word",board.row[k][1023],0x4567+k);
 }
 w16(0x140002,0x2468);EQ("control write",board.ctrl[0][1],0x2468);
 EQ("control is write-only",r16(0x140002),0xffff);
 EQ("PF1 row is write-only",r16(0x14c7fe),0xffff);
 EQ("other rows readable",r16(0x14e7fe),0x4568);
 w16(0x19c000,0x1122);w8(0x19c001,0x33);w16(0x19dffe,0x4455);
 EQ("palette partial word",board.pal[0],0x1133);EQ("palette extent",board.pal[4095],0x4455);
 w16(0x1a4000,0xaabb);w16(0x1a47fe,0xccdd);
 EQ("sprite buffer unchanged before DMA",board.display[0],0);
 w16(0x1b4000,0);EQ("DMA first",board.display[0],0xaabb);EQ("DMA last",board.display[1023],0xccdd);
 w16(0x1a4000,0x1234);EQ("DMA is latched copy",board.display[0],0xaabb);
 w8(0x1b4001,0);EQ("byte write triggers DMA",board.display[0],0x1234);EQ("DMA count",board.dmas,2);
}
static void test_map_generations(void)
{
 static const unsigned bases[4]={0x144000,0x146000,0x154000,0x156000};
 reset();
 for(unsigned plane=0;plane<4;++plane){
  unsigned last=bases[plane]+0xffe;
  BoardMapGenerations before=board_map_generations;
  w8(last,0xa0);
  EQ("high byte palette edit",board_map_generations.word[plane]!=before.word[plane],1);
  EQ("palette preserves ID generation",board_map_generations.id[plane],before.id[plane]);
  before=board_map_generations;
  w8(last+1,7);
  EQ("low byte changes ID",board_map_generations.id[plane]!=before.id[plane],1);
  EQ("low byte changes word",board_map_generations.word[plane]!=before.word[plane],1);
  before=board_map_generations;
  w16(last,0xa007);
  cpu.write32_cb(&cpu,last-2,0x0000a007);
  w8(last,0xa0);
  w16(last+2,0xffff); /* Unmapped. */
  w16(bases[plane]+0x8000,0xaaaa); /* Rowscroll. */
  EQ("unchanged and non-map writes preserve generations",memcmp(&before,&board_map_generations,sizeof(before)),0);
  cpu.write32_cb(&cpu,0x1000000+last-2,0x1000a107);
  EQ("aliased long high word",board.map[plane][2046],0x1000);
  EQ("aliased long low word",board.map[plane][2047],0xa107);
  EQ("long changes ID",board_map_generations.id[plane]!=before.id[plane],1);
  for(unsigned other=0;other<4;++other)if(other!=plane){
   EQ("isolated ID version",board_map_generations.id[other],before.id[other]);
   EQ("isolated word version",board_map_generations.word[other],before.word[other]);
  }
 }
 unsigned epoch=board_map_generations.epoch;
 reset();EQ("reset invalidates consumed generations",board_map_generations.epoch!=epoch,1);
 epoch=board_map_generations.epoch;
 board_map_generations.word[2]=~0u;
 w16(bases[2],0xa000);
 EQ("wrapped generation invalidates views",board_map_generations.epoch!=epoch,1);
}
static void test_palette_generations(void)
{
 reset();
 BoardPaletteGenerations before=board_palette_generations;
 w16(0x19c000,0);w8(0x19c000,0);w8(0x19c001,0);
 cpu.write32_cb(&cpu,0x19c000,0);
 w16(0x19bffe,0x1234);w16(0x19e000,0x1234);w16(0x184000,0x1234);
 EQ("unchanged and unrelated writes preserve palette key",
    memcmp(&before,&board_palette_generations,sizeof(before)),0);
 w8(0x119c000,0x12);w8(0x119c001,0x34);
 EQ("palette aliased byte lanes",r16(0x19c000),0x1234);
 EQ("each effective palette byte write notifies",board_palette_generations.word,before.word+2);
 before=board_palette_generations;
 w16(0x119dffe,0x5678);
 EQ("palette aliased last word",r16(0x19dffe),0x5678);
 cpu.write32_cb(&cpu,0x119c002,0x89abcdef);
 EQ("palette aliased long high word",r16(0x19c002),0x89ab);
 EQ("palette aliased long low word",r16(0x19c004),0xcdef);
 EQ("palette long notifies both changed words",board_palette_generations.word,before.word+3);
 before=board_palette_generations;
 cpu.write32_cb(&cpu,0x19dffe,0x5678aabb);
 EQ("palette end-crossing long leaves unmapped word unmapped",r16(0x19e000),0xffff);
 EQ("unchanged last word does not notify",board_palette_generations.word,before.word);
 Board unchanged=board;
 board_palette_notify(0);
 EQ("empty direct palette notification preserves key",
    memcmp(&before,&board_palette_generations,sizeof(before)),0);
 board_palette_notify(0x0100);
 EQ("direct changed batch notifies",board_palette_generations.word,before.word+1);
 EQ("palette metadata is outside guest state",memcmp(&unchanged,&board,sizeof(board)),0);
 unsigned epoch=board_palette_generations.epoch;
 board_palette_generations.word=~0u;
 w16(0x19c000,0x2345);
 EQ("palette word counter wraps",board_palette_generations.word,0);
 EQ("palette word wrap invalidates old views",board_palette_generations.epoch!=epoch,1);
 epoch=board_palette_generations.epoch;
 reset();
 EQ("palette reset invalidates old views",board_palette_generations.epoch!=epoch,1);
 EQ("palette reset word counter",board_palette_generations.word,0);
 EQ("palette reset guest contents",r16(0x19c000),0);
 board_palette_generations.epoch=~0u;
 board_palette_generations.word=~0u;
 w16(0x19c000,1);
 EQ("palette epoch wrap disables key reuse",board_palette_generations.epoch,0);
 board_palette_notify(1);reset();
 EQ("uncertain palette epoch remains sticky after writes and reset",board_palette_generations.epoch,0);
}
static void test_protection(void)
{
 reset();board.pad=0xa55a;board.system=0xfff6;board.dip=0x7bdf;
 EQ("DECO104 input A magic XOR",r16(0x1bc22c),0xa55a);
 EQ("DECO104 input C",r16(0x1bc036),0x7bdf);
 /* Board reset begins at line 0, in vertical blank: coin1 low + vblank high. */
 EQ("DECO104 system nibble",r16(0x1bc068),0x000e);
 EQ("DECO104 offset mirror",r16(0x1be22c),0xa55a);
 w16(0x1bc004,0xabcd);w8(0x1bc004,0x12);w8(0x1bc005,0xef);
 EQ("protection partial RAM write",r16(0x1bc0e6),0x12ef);
 w16(0x1bc0e6,0x5678);
 EQ("immediate read uses raw latch",r16(0x1bc0e6),0x5678);
 EQ("latch consumed once",r16(0x1bc0e6),0x12ef);
 w8(0x1bc0e6,0xab);EQ("latch is bus data not merged word",r16(0x1bc0e6),0xab00);
 w16(0x1bc004,0x1234);w16(0x1bc042,0x00ff);w16(0x1bc0ee,0x0f00);
 /* Table[0] maps low nibble to high: 1234 -> 4123, then XOR 00ff and NAND 0f00. */
 EQ("permutation then XOR then NAND",r16(0x1bc2a4),0x40dc);
 reset();
 w16(0x1bc066,0x1111);
 EQ("bank flip returns old bank",r16(0x1bc34c),0x1111);
 EQ("bank flip selects new bank",r16(0x1bc34c),0xffff);
 w16(0x1bc34c,0x9999);EQ("latch prevents bank flip",r16(0x1bc34c),0x9999);
 EQ("bank unchanged by latched read",r16(0x1bc34c),0x1111);
 EQ("next read sees other bank",r16(0x1bc34c),0xffff);
 w16(0x1bc0a8,0x0034);w8(0x1bc0a9,0x56);
 EQ("DECO104 sound register",board.sound_count,2);EQ("sound command0",board.sounds[0],0x34);EQ("sound command1",board.sounds[1],0x56);
}
static void test_irq(void)
{
 reset();w16(0x190000,0x10);w16(0x190002,16);board_step(0xffff,0xfff7);
 EQ("one tick",board.ticks,1);EQ("VBlank takes priority",cpu.irq_level,5);
 EQ("raster line register",r16(0x190002),0xff10);
 EQ("IRQ status flags",r16(0x190006)&0xfffe,0xffb2);
 w8(0x190004,0);EQ("IRQ high byte ignored",cpu.irq_level,5);
 w8(0x190005,0);EQ("IRQ3 revealed after VBlank ack",cpu.irq_level,3);
 EQ("IRQ unmapped high read returns ff",cpu.read8_cb(&cpu,0x190004),0xff);
 EQ("IRQ unmapped high read does not acknowledge",cpu.irq_level,3);
 EQ("raster ack returns ff",r16(0x190004),0xffff);EQ("raster ack clears line",cpu.irq_level,0);
 w16(0x190000,0);board_step(0xffff,0xfff7);w16(0x190004,0);
 EQ("clear bit4 selects IRQ4",cpu.irq_level,4);
 w16(0x190000,2);EQ("mask clears raster",cpu.irq_level,0);
}
static void test_hblank_with_instruction_debt(void)
{
 reset();
 /* 75 taken DBRAs at 10 cycles, then its 14-cycle expiry: the final
  * instruction crosses a 752-cycle line and naturally leaves 12 debt.
  * Execution then falls through to four-cycle NOPs, without forcing PC
  * or editing the scheduler's counters at the line boundary. */
 rom[0x100]=0x51;rom[0x101]=0xc8;rom[0x102]=0xff;rom[0x103]=0xfe;
 for(unsigned p=0x104;p<0x800;p+=2){rom[p]=0x4e;rom[p+1]=0x71;}
 cpu.d_regs[0].l=75;board_begin_scanline(8);
 board_execute_cycles(CN_CYCLES_PER_LINE);
 EQ("DBRA crosses line with real instruction debt",-cpu.cycles_remaining,12);
 EQ("expired DBRA falls through normally",cpu.pc,0x104);
 EQ("DBRA completed before next line",cpu.d_regs[0].l&0xffffu,0xffff);
 board_begin_scanline(9);
 EQ("HBlank clear at new line with debt",r16(0x190006)&1u,0);
 board_execute_cycles(508); /* 12 previous + 496 new = physical X 508. */
 EQ("HBlank clear before physical clock 512",r16(0x190006)&1u,0);
 board_execute_cycles(4);   /* Physical X 512, only 500 new CPU clocks. */
 EQ("HBlank starts at physical clock 512 including debt",r16(0x190006)&1u,1);
 EQ("IRQ low byte exposes corrected HBlank",cpu.read8_cb(&cpu,0x190007)&1u,1);
 board_execute_cycles(CN_CYCLES_PER_LINE-512);
 board_begin_scanline(10);
 EQ("HBlank resets at next physical line",r16(0x190006)&1u,0);
 board_execute_cycles(512);
 EQ("HBlank boundary also correct with no debt",r16(0x190006)&1u,1);
}
static void test_raster_irq_target_latches(void)
{
 /* MAME control_w changes only future raster targets. scanline_callback
  * asserts one output; only raster ack/mask clears both output lines. */
 for(unsigned first=3;first<=4;first++){
  reset();w16(0x190000,first==3?0x10:0);w16(0x190002,16);
  board_begin_scanline(16);EQ("selected raster output asserted",cpu.irq_level,first);
  w16(0x190000,first==3?0:0x10);
  EQ("changing target preserves asserted raster output",cpu.irq_level,first);
  w16(0x190002,17);board_begin_scanline(17);
  EQ("both raster outputs choose highest level",cpu.irq_level,4);
  BoardDevices devices;board_get_devices(&devices);
  EQ("both raster lines remain pending until ack",devices.raster_pending,3);
  w16(0x190000,0x10);
  EQ("retarget to IRQ3 cannot move pending IRQ4",cpu.irq_level,4);
  EQ("raster status is one boolean bit",r16(0x190006)&0x60u,0x20);
  board_begin_scanline(248);EQ("VBlank overrides both raster lines",cpu.irq_level,5);
  w16(0x190004,0);EQ("VBlank ack reveals highest latched raster",cpu.irq_level,4);
  board_begin_scanline(248);EQ("VBlank reasserts above raster",cpu.irq_level,5);
  (void)r16(0x190004);EQ("raster ack preserves VBlank",cpu.irq_level,5);
  board_get_devices(&devices);EQ("raster ack clears both outputs",devices.raster_pending,0);
  w16(0x190004,0);EQ("both sources acknowledged",cpu.irq_level,0);
  w16(0x190002,18);board_begin_scanline(18);
  w16(0x190000,0);w16(0x190002,19);board_begin_scanline(19);
  EQ("raster outputs can accumulate again",cpu.irq_level,4);
  w16(0x190000,2);EQ("raster mask clears both outputs",cpu.irq_level,0);
  board_get_devices(&devices);EQ("mask clears both pending bits",devices.raster_pending,0);
  EQ("mask clears raster status",r16(0x190006)&0x20u,0);
 }
}
static void test_no_foreign_pc_shortcuts(void)
{
 const unsigned locations[2]={0x4d66,0xb1c4},previous[2]={0x4d70,0xb1cc};
 for(unsigned i=0;i<2;i++){
  reset();rom[locations[i]]=0x70;rom[locations[i]+1]=7;
  cpu.pc=locations[i];cpu.ppc=previous[i];cpu.cycles_remaining=100;
  m68k_step(&cpu);EQ("generic MOVEQ at foreign PC",cpu.d_regs[0].l,7);
  EQ("foreign PC advances normally",cpu.pc,locations[i]+2);
 }
}
#if defined(CN_FAST_POLLS) && CN_FAST_POLLS
static void poll_setup(unsigned residue,unsigned counter,unsigned signal,unsigned flags,unsigned pc,int fast)
{
 board_reset(rom,CN_DEFAULT_DIP);board_set_fast_polls(fast);
 cpu.pc=pc;cpu.ppc=0x1140;cpu.sr=(unsigned short)(0x2700u|flags);
 for(unsigned i=0;i<8;i++){cpu.d_regs[i].l=0x11223344u+i;cpu.a_regs[i].l=0x184000u+i*32;}
 cpu.a_regs[7].l=0x187ff0;cpu.write32_cb(&cpu,0x187ff0,0x200);
 board.ram[0xd20/2]=(unsigned short)counter;
 board.ram[0xd1c/2]=(unsigned short)(0xa15au|(signal?0x400u:0));
 board_execute_cycles((int)residue);
}
static void test_poll_differential(void)
{
 static const unsigned char signature[]={0x06,0x79,0x00,0x01,0x00,0x18,0x4d,0x20,0x08,0xb9,0x00,0x02,0x00,0x18,0x4d,0x1c,0x67,0xee,0x4e,0x75};
 static const unsigned counters[]={0,0x7ffe,0x7fff,0xfffe,0xffff};
 static const unsigned entries[]={0x1148,0x1150,0x1158};
 unsigned cases=0,accelerated=0;
 reset();memcpy(rom+0x1148,signature,sizeof(signature));rom[0x200]=0x60;rom[0x201]=0xfe;
 for(unsigned entry=0;entry<3;entry++)for(unsigned residue=0;residue<752;residue++)for(unsigned j=0;j<5;j++)
 for(unsigned signal=0;signal<2;signal++)for(unsigned flags=0;flags<32;flags++){
  poll_setup(residue,counters[j],signal,flags,entries[entry],0);Board expected=board;M68kCpu reference=cpu;BoardDevices expected_devices;
  board_get_devices(&expected_devices);
  memset(reference.fault_trap,0,sizeof(reference.fault_trap));
  poll_setup(residue,counters[j],signal,flags,entries[entry],1);M68kCpu actual=cpu;BoardDevices actual_devices;
  board_get_devices(&actual_devices);
  memset(actual.fault_trap,0,sizeof(actual.fault_trap));
  if(memcmp(&expected,&board,sizeof(board)) || memcmp(&reference,&actual,sizeof(cpu)) || memcmp(&expected_devices,&actual_devices,sizeof(actual_devices))){
   ++failures;fprintf(stderr,"FAIL poll differential residue%u counter%04x signal%u flags%02x PC %x/%x SR %x/%x remain%d/%d\n",residue,counters[j],signal,flags,reference.pc,actual.pc,reference.sr,actual.sr,reference.cycles_remaining,actual.cycles_remaining);return;
  }
  if(board_poll_skipped_iterations)++accelerated;
  ++cases;
 }
 checks+=cases;EQ("poll differential case count",cases,721920);
 EQ("poll fusion exercised",accelerated>0,1);
 printf("poll differential: %u cases, %u actually accelerated\n",cases,accelerated);
}
static void poll2_setup(unsigned residue,unsigned counter,unsigned blank,unsigned flags,unsigned pc,unsigned latch,int fast)
{
 board_reset(rom,CN_DEFAULT_DIP);board_set_fast_polls(fast);
 cpu.pc=pc;cpu.ppc=0x1140;cpu.sr=(unsigned short)(0x2700u|flags);
 for(unsigned i=0;i<8;i++){cpu.d_regs[i].l=0x55667788u+i;cpu.a_regs[i].l=0x184000u+i*32;}
 cpu.a_regs[7].l=0x187ff0;cpu.write32_cb(&cpu,0x187ff0,0x200);
 board.ram[0xd22/2]=(unsigned short)counter;board.system=0xa555;
 /* Exercise both banks and nontrivial XOR/NAND even though port 036c must
  * ignore them. Sound and unrelated latch/RAM contents must remain exact. */
 w16(0x1bc004,0x1234);if(flags&1u)(void)r16(0x1bc34c);
 w16(0x1bc042,counter^0xf0f0);w16(0x1bc0ee,counter^0x0f0f);
 w16(0x1bc0a8,0x0056);(void)r16(0x1bc22c);
 if(latch==1)w16(0x1bc1c8,0x0008);
 else if(latch==2)w16(0x1bc1c8,0x0000);
 else if(latch==3)w16(0x1bc004,0xabcd);
 board_begin_scanline(blank?0u:8u);
 board_execute_cycles((int)residue);
}
static void test_poll2_differential(void)
{
 static const unsigned char signature[]={0x06,0x79,0x00,0x01,0x00,0x18,0x4d,0x22,0x08,0x39,0x00,0x03,0x00,0x1b,0xc1,0xc9,0x66,0xee,0x4e,0x75};
 static const unsigned counters[]={0,0x7ffe,0x7fff,0xfffe,0xffff};
 static const unsigned entries[]={0x115c,0x1164,0x116c};
 unsigned cases=0,accelerated=0;
 memcpy(rom+0x115c,signature,sizeof(signature));
 /* Exhaust all cycle residues, entry instructions, CCRs, overflow-adjacent
  * counters and blank states. Latch modes also cross all residues and CCRs. */
 for(unsigned latch=0;latch<4;latch++)for(unsigned entry=0;entry<3;entry++)
 for(unsigned residue=0;residue<752;residue++)for(unsigned j=0;j<(latch?1u:5u);j++)
 for(unsigned blank=0;blank<2;blank++)for(unsigned flags=0;flags<32;flags++){
  unsigned counter=latch?0xffffu:counters[j];
  poll2_setup(residue,counter,blank,flags,entries[entry],latch,0);Board expected=board;M68kCpu reference=cpu;BoardDevices expected_devices;
  board_get_devices(&expected_devices);memset(reference.fault_trap,0,sizeof(reference.fault_trap));
  poll2_setup(residue,counter,blank,flags,entries[entry],latch,1);M68kCpu actual=cpu;BoardDevices actual_devices;
  board_get_devices(&actual_devices);memset(actual.fault_trap,0,sizeof(actual.fault_trap));
  if(memcmp(&expected,&board,sizeof(board)) || memcmp(&reference,&actual,sizeof(cpu)) || memcmp(&expected_devices,&actual_devices,sizeof(actual_devices))){
   ++failures;fprintf(stderr,"FAIL poll2 differential residue%u counter%04x blank%u flags%02x entry%x latch%u PC %x/%x SR %x/%x remain%d/%d\n",residue,counter,blank,flags,entries[entry],latch,reference.pc,actual.pc,reference.sr,actual.sr,reference.cycles_remaining,actual.cycles_remaining);return;
  }
  if(board_poll_skipped_iterations)++accelerated;
  ++cases;
 }
 checks+=cases;EQ("poll2 differential case count",cases,1155072);
 EQ("poll2 fusion exercised",accelerated>0,1);
 printf("poll2 differential: %u cases, %u actually accelerated\n",cases,accelerated);
}
static unsigned observer_calls;
static M68kRead16Callback original_read;
static M68kWrite16Callback original_write;
static void observed_instruction(M68kCpu *c,u32 pc){(void)c;(void)pc;++observer_calls;}
static void observed_fc(M68kCpu *c,unsigned fc){(void)c;(void)fc;++observer_calls;}
static int observed_bus(M68kCpu *c,u32 a,M68kSize s,bool w){(void)c;(void)a;(void)s;(void)w;++observer_calls;return 0;}
static u16 observed_read(M68kCpu *c,u32 a){++observer_calls;return original_read(c,a);}
static void observed_write(M68kCpu *c,u32 a,u16 v){++observer_calls;original_write(c,a,v);}
static void poll_guard_setup(unsigned kind,unsigned loop,int fast)
{
 board_reset(rom,CN_DEFAULT_DIP);board_set_fast_polls(fast);observer_calls=0;
 cpu.pc=loop?0x115c:0x1148;cpu.ppc=0x1140;cpu.sr=0x2700;
 cpu.a_regs[7].l=0x187ff0;cpu.write32_cb(&cpu,0x187ff0,0x200);
 board.ram[0xd20/2]=board.ram[0xd22/2]=0xffff;board.ram[0xd1c/2]=0xa15a;
 switch(kind){
 case 0:cpu.sr|=0x8000;break;
 case 1:cpu.sr=0x2000;cpu.irq_level=5;break;
 case 2:cpu.instr_hook_cb=observed_instruction;break;
 case 3:cpu.pc_changed_cb=observed_instruction;break;
 case 4:cpu.wait_bus=observed_bus;break;
 case 5:cpu.fc_cb=observed_fc;break;
 case 6:original_read=cpu.read16_cb;cpu.read16_cb=observed_read;break;
 case 7:original_write=cpu.write16_cb;cpu.write16_cb=observed_write;break;
 case 8:cpu.model=M68K_MODEL_68010;break;
 case 9:cpu.stopped=true;break;
 case 10:cpu.nmi_pending=true;break;
 }
 board_execute_cycles(752);
}
static void test_poll_guards(void)
{
 /* Trace and IRQ5 vectors lead to a real non-polling BRA loop. */
 rom[9*4+2]=2;rom[29*4+2]=2;
 for(unsigned loop=0;loop<2;loop++)for(unsigned kind=0;kind<12;kind++){
  unsigned immediate=loop?0x115f:0x114b;
  if(kind==11)rom[immediate]=2; /* A valid ADDI #2 must not match ADDI #1. */
  poll_guard_setup(kind,loop,0);Board expected=board;M68kCpu reference=cpu;unsigned calls=observer_calls;BoardDevices expected_devices;
  board_get_devices(&expected_devices);
  memset(reference.fault_trap,0,sizeof(reference.fault_trap));
  poll_guard_setup(kind,loop,1);M68kCpu actual=cpu;BoardDevices actual_devices;
  board_get_devices(&actual_devices);memset(actual.fault_trap,0,sizeof(actual.fault_trap));
  EQ("unsafe poll is not fused",board_poll_skipped_iterations,0);
  EQ("poll guard preserves memory",memcmp(&expected,&board,sizeof(board)),0);
  EQ("poll guard preserves CPU",memcmp(&reference,&actual,sizeof(cpu)),0);
  EQ("poll guard preserves devices",memcmp(&expected_devices,&actual_devices,sizeof(actual_devices)),0);
  EQ("poll guard preserves observer calls",observer_calls,calls);
  if(kind==11)rom[immediate]=1;
 }
}
#endif
int main(void)
{
 test_bus();test_map_generations();test_protection();test_irq();test_hblank_with_instruction_debt();test_raster_irq_target_latches();test_no_foreign_pc_shortcuts();
#if defined(CN_FAST_POLLS) && CN_FAST_POLLS
 test_poll_differential();
 test_poll2_differential();
 test_poll_guards();
#endif
 test_palette_generations();
 printf("%u checks, %u failures\n",checks,failures);return failures?1:0;
}
