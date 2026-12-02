#!/usr/bin/env python3
"""Private host counters only; no observers or production/ROM/SDK mutation."""
from collections import Counter
from pathlib import Path
import hashlib
import json
import subprocess

WORK = Path('/workspace/scratch/2e50c771c446')
SOURCE = WORK / 'caveman-r15-data-prefilter'
OUT = WORK / 'host_tools/r15-hot-prefilter/rejections'
OUT.mkdir(exist_ok=True)

PRELUDE = r'''
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>
enum { HD_ENTRY,HD_GUARD,HD_MOVE_DEST_FORM,HD_READ_DEST_FORM,
       HD_EXTENSION,HD_SOURCE_FORM,HD_SOURCE_ODD,HD_SOURCE_HIGH,
       HD_SOURCE_ROM_EDGE,HD_SOURCE_WRAM_EDGE,HD_SOURCE_NONORDINARY,
       HD_DEST_ODD,HD_DEST_HIGH,HD_DEST_ROM,HD_DEST_WRAM_EDGE,HD_DEST_NONORDINARY,
       HD_STACK,HD_TARGET,HD_CONTROL_FORM,HD_BUDGET,HD_NATIVE_PRIORITY,
       HD_NEXT_ROM,HD_NEXT_KIND,HD_UNKNOWN,HD_COUNT };
static const char *hd_names[HD_COUNT]={
 "entry","dynamic_guard","move_destination_or_byte_an_form","read_destination_form",
 "extension_rom_bound","source_form","source_odd","source_high_alias",
 "source_rom_edge","source_wram_edge","source_nonordinary",
 "destination_odd","destination_high_alias","destination_rom_write","destination_wram_edge","destination_nonordinary",
 "stack_extent","control_target","control_ea_form","budget","native_priority",
 "next_pc_outside_canonical_rom","next_opcode_not_selected","unknown"};
typedef struct { unsigned used,pc,op,reason; uint64_t count,zero,retired; } HdRow;
static HdRow hd_rows[32768];
static uint64_t hd_entries,hd_zero,hd_retired,hd_hist[4097],hd_kind[16][3];
static unsigned hd_max;
static void hd_add(unsigned pc,unsigned op,unsigned reason,unsigned retired)
{
 unsigned hash=((pc>>1)*2654435761u+op*31u+reason*131u)&32767u;
 for(unsigned n=0;n<32768;n++,hash=(hash+1u)&32767u){
  HdRow *r=&hd_rows[hash];
  if(!r->used){r->used=1;r->pc=pc;r->op=op;r->reason=reason;}
  if(r->pc==pc && r->op==op && r->reason==reason){++r->count;r->zero+=!retired;r->retired+=retired;return;}
 }
 fputs("Diagnostic hash capacity exceeded\n",stderr);abort();
}
static void hd_finish(unsigned initial_pc,unsigned initial_op,unsigned initial_kind,
                      unsigned stop_pc,unsigned stop_op,unsigned reason,unsigned retired)
{
 ++hd_entries;hd_zero+=!retired;hd_retired+=retired;
 ++hd_hist[retired>4096u?4096u:retired];if(retired>hd_max)hd_max=retired;
 ++hd_kind[initial_kind][0];hd_kind[initial_kind][1]+=!retired;hd_kind[initial_kind][2]+=retired;
 hd_add(initial_pc,initial_op,HD_ENTRY,retired);hd_add(stop_pc,stop_op,reason,retired);
}
static unsigned hd_memory_reason(unsigned address,unsigned size,unsigned writing)
{
 if(size!=1u && (address&1u))return writing?HD_DEST_ODD:HD_SOURCE_ODD;
 if(address>0xffffffu)return writing?HD_DEST_HIGH:HD_SOURCE_HIGH;
 if(address<CN_PROGRAM_BYTES)return writing?HD_DEST_ROM:HD_SOURCE_ROM_EDGE;
 if(address>=0x184000u && address<0x188000u)return writing?HD_DEST_WRAM_EDGE:HD_SOURCE_WRAM_EDGE;
 return writing?HD_DEST_NONORDINARY:HD_SOURCE_NONORDINARY;
}
void cn_hot_diagnostic_dump(void)
{
 printf("HDSUM %u %" PRIu64 " %" PRIu64 " %" PRIu64 " %u %u\n",board.ticks,hd_entries,hd_zero,hd_retired,hd_max,board_native_hot_control_instructions);
 for(unsigned i=0;i<4097;i++)if(hd_hist[i])printf("HDHIST %u %u %" PRIu64 "\n",board.ticks,i,hd_hist[i]);
 for(unsigned i=0;i<16;i++)if(hd_kind[i][0])printf("HDKIND %u %u %" PRIu64 " %" PRIu64 " %" PRIu64 "\n",board.ticks,i,hd_kind[i][0],hd_kind[i][1],hd_kind[i][2]);
 for(unsigned i=0;i<32768;i++)if(hd_rows[i].used){HdRow *r=&hd_rows[i];printf("HDROW %u %06x %04x %s %" PRIu64 " %" PRIu64 " %" PRIu64 "\n",board.ticks,r->pc,r->op,hd_names[r->reason],r->count,r->zero,r->retired);}
 fflush(stdout);
}
'''

def replace(text, old, new, count=None):
    found = text.count(old)
    if not found or (count is not None and found != count):
        raise ValueError((old, found, count))
    return text.replace(old, new)

original = (SOURCE/'src/native_hot_control.inc').read_text()
assert hashlib.sha256(original.encode()).hexdigest() == '6c4042cb286a9fb4765d614531d1453f7ab7ba43f1bd8f2892da864b3fc92b9c'
text = replace(original,'unsigned board_native_hot_control_instructions;','unsigned board_native_hot_control_instructions;\n'+PRELUDE,1)
text = replace(text,'    if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved())return 0;',
'''    unsigned hd_initial_pc=cpu.pc,hd_initial_op=opcode,hd_initial_kind=kind,hd_reason=HD_UNKNOWN;
    if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved()){
        hd_finish(hd_initial_pc,hd_initial_op,hd_initial_kind,cpu.pc,opcode,HD_GUARD,0);return 0;
    }
#define HD_BREAK(why) do{hd_reason=(why);goto hd_exit;}while(0)''',1)
text = replace(text,'(size==1u && (dmode==1u || mode==1u)))break;','(size==1u && (dmode==1u || mode==1u)))HD_BREAK(HD_MOVE_DEST_FORM);',1)
text = replace(text,'if(mode==1u || (mode==7u && reg!=1u))break;','if(mode==1u || (mode==7u && reg!=1u))HD_BREAK(HD_READ_DEST_FORM);',1)
text = replace(text,'if(!native_hot_rom(next,2))break;','if(!native_hot_rom(next,2))HD_BREAK(HD_EXTENSION);',6)
text = replace(text,'if(!native_hot_rom(next,bytes))break;','if(!native_hot_rom(next,bytes))HD_BREAK(HD_EXTENSION);',2)
text = replace(text,'if(!native_hot_rom(next,4))break;','if(!native_hot_rom(next,4))HD_BREAK(HD_EXTENSION);',2)
text = replace(text,'}else break;\n                if(size==4u)cost+=4;','}else HD_BREAK(HD_SOURCE_FORM);\n                if(size==4u)cost+=4;',1)
text = replace(text,'if(!native_hot_data_ok(address,size,0))break;','if(!native_hot_data_ok(address,size,0))HD_BREAK(hd_memory_reason(address,size,0));',1)
text = replace(text,'if(!native_hot_data_ok(address,size,1))break;','if(!native_hot_data_ok(address,size,1))HD_BREAK(hd_memory_reason(address,size,1));',1)
text = replace(text,'if(!native_hot_stack(sp))break;','if(!native_hot_stack(sp))HD_BREAK(HD_STACK);',2)
# The RTS/DBcc next target checks remain; the extension replacements above are
# scoped by restoring these two now-classified checks to their correct reason.
text = replace(text,'next=((u32)word[0]<<16)|word[1];\n            if(!native_hot_rom(next,2))break;',
                  'next=((u32)word[0]<<16)|word[1];\n            if(!native_hot_rom(next,2))HD_BREAK(HD_TARGET);',1) if 'next=((u32)word[0]<<16)|word[1];\n            if(!native_hot_rom(next,2))break;' in text else text
text = text.replace('if(!native_hot_rom(next,2))HD_BREAK(HD_EXTENSION);\n            cpu.a_regs[7].l=sp+4u;', 'if(!native_hot_rom(next,2))HD_BREAK(HD_TARGET);\n            cpu.a_regs[7].l=sp+4u;')
text = text.replace('if(!native_hot_rom(next,2))HD_BREAK(HD_EXTENSION);\n                        cost=10;', 'if(!native_hot_rom(next,2))HD_BREAK(HD_TARGET);\n                        cost=10;')
text = text.replace('if(!native_hot_rom(next,2))HD_BREAK(HD_EXTENSION);\n                cost=10;', 'if(!native_hot_rom(next,2))HD_BREAK(HD_TARGET);\n                cost=10;')
text = replace(text,'if(!native_hot_rom(pc,4))break;','if(!native_hot_rom(pc,4))HD_BREAK(HD_EXTENSION);',1)
text = replace(text,'if(!native_hot_rom(target,2) || !native_hot_stack(sp))break;',
                  'if(!native_hot_rom(target,2) || !native_hot_stack(sp))HD_BREAK(!native_hot_rom(target,2)?HD_TARGET:HD_STACK);',1)
text = replace(text,'if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;',
                  'if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))HD_BREAK(HD_CONTROL_FORM);',1)
text = replace(text,'if(!native_hot_rom(pc,bytes))break;','if(!native_hot_rom(pc,bytes))HD_BREAK(HD_EXTENSION);',1)
text = replace(text,'if(!native_hot_rom(address,2))break;','if(!native_hot_rom(address,2))HD_BREAK(HD_TARGET);',1)
text = replace(text,'}else if(kind!=HOT_NOP)break;','}else if(kind!=HOT_NOP)HD_BREAK(HD_UNKNOWN);',1)
text = replace(text,'if(remaining<=0 || native_dispatch_entry(pc) || !native_hot_rom(pc,2))break;',
'''if(remaining<=0)HD_BREAK(HD_BUDGET);
        if(native_dispatch_entry(pc))HD_BREAK(HD_NATIVE_PRIORITY);
        if(!native_hot_rom(pc,2))HD_BREAK(HD_NEXT_ROM);''',1)
text = replace(text,'if(!kind)break;','if(!kind)HD_BREAK(HD_NEXT_KIND);',1)
text = replace(text,'    if(!retired)return 0;','''hd_exit:
    hd_finish(hd_initial_pc,hd_initial_op,hd_initial_kind,pc,opcode,hd_reason,retired);
#undef HD_BREAK
    if(!retired)return 0;''',1)
if 'break;' in text[text.index('static CN_FUSION_NOINLINE int native_hot_run'):text.index('static inline int fuse_native_hot_control')]:
    raise ValueError('Unclassified runner break remains')
(OUT/'native_hot_control.inc').write_text(text)
(OUT/'board.c').write_bytes((SOURCE/'src/board.c').read_bytes())
driver = (SOURCE/'tools/host_runner.c').read_text()
driver = replace(driver,'#include "board.h"','#include "board.h"\nextern void cn_hot_diagnostic_dump(void);',1)
driver = replace(driver,'board_step(pad,system);collect_usage();','board_step(pad,system);collect_usage();\n        if(board.ticks==300u || board.ticks==360u || board.ticks==600u || board.ticks==1200u)cn_hot_diagnostic_dump();',1)
(OUT/'driver.c').write_text(driver)
core=[str(p) for p in sorted((SOURCE/'src/core/src/m68k').glob('*.c'))]
command=['cc','-std=c11','-O2','-flto','-Wall','-Wextra','-Werror','-Wclobbered','-DCN_NATIVE_ROUTINES=1','-DCN_NATIVE_BLOCKS=1','-DCN_FAST_POLLS=1','-DCN_SLICE_EXEC=1','-I',str(SOURCE/'src'),str(OUT/'driver.c'),str(OUT/'board.c'),*core,'-o',str(OUT/'runner')]
with (OUT/'build.log').open('w') as log:subprocess.run(command,stdout=log,stderr=subprocess.STDOUT,check=True)
run=[str(OUT/'runner'),str(WORK/'recovered/r13-inputs/MAIN.BIN'),'1200',str(OUT/'play-v1'),'play','quiet']
with (OUT/'run.log').open('w') as log:subprocess.run(run,stdout=log,stderr=subprocess.STDOUT,check=True)
reference=WORK/'host_tools/r15-core/fetch-replay/r14';new=OUT/'play-v1'
files=['events.csv','usage.json']+[str(p.relative_to(reference)) for p in sorted((reference/'snapshots').glob('*.json'))]
parity=[{'file':f,'equal':(reference/f).read_bytes()==(new/f).read_bytes(),'sha256':hashlib.sha256((new/f).read_bytes()).hexdigest()} for f in files]
assert all(x['equal'] for x in parity)
snapshots={}
for line in (OUT/'run.log').read_text().splitlines():
    row=line.split()
    if not row or not row[0].startswith('HD'):continue
    tick=int(row[1]);d=snapshots.setdefault(tick,{'summary':{},'hist':{},'kinds':{},'rows':{}})
    if row[0]=='HDSUM':d['summary']=dict(zip(['entries','zero_retire','retired','max_burst','production_retired'],map(int,row[2:])))
    elif row[0]=='HDHIST':d['hist'][int(row[2])]=int(row[3])
    elif row[0]=='HDKIND':d['kinds'][int(row[2])]=list(map(int,row[3:]))
    elif row[0]=='HDROW':d['rows'][(row[2],row[3],row[4])]=list(map(int,row[5:]))
windows=[]
for begin,end in [(300,360),(360,600),(600,1200)]:
    a,b=snapshots[begin],snapshots[end]
    totals={k:b['summary'][k]-a['summary'][k] for k in ['entries','zero_retire','retired','production_retired']}
    assert totals['retired']==totals['production_retired']
    hist={n:v-a['hist'].get(n,0) for n,v in b['hist'].items() if v-a['hist'].get(n,0)}
    assert sum(hist.values())==totals['entries'] and hist.get(0,0)==totals['zero_retire']
    assert sum(n*v for n,v in hist.items())==totals['retired']
    rows=[]
    for key,value in b['rows'].items():
        values=[v-u for v,u in zip(value,a['rows'].get(key,[0,0,0]))]
        if values[0]:rows.append(dict(zip(['pc','opcode','reason','count','zero_retire','retired_before_stop'],[*key,*values])))
    rejection=Counter();zero=Counter()
    for row in rows:
        if row['reason']!='entry':rejection[row['reason']]+=row['count'];zero[row['reason']]+=row['zero_retire']
    kinds=[]
    for kind,values in b['kinds'].items():
        v=[x-y for x,y in zip(values,a['kinds'].get(kind,[0,0,0]))]
        if v[0]:kinds.append({'kind':kind,'entries':v[0],'zero_retire':v[1],'retired':v[2]})
    windows.append({'first_tick':begin,'last_tick':end,**totals,'successful_entries':totals['entries']-totals['zero_retire'],'mean_burst_all_entries':totals['retired']/totals['entries'],'mean_burst_successful_entries':totals['retired']/(totals['entries']-totals['zero_retire']),'burst_histogram':dict(sorted(hist.items())),'maximum_burst':max(hist),'kinds':kinds,'stop_reasons':dict(rejection.most_common()),'zero_retire_reasons':dict((k,v) for k,v in zero.most_common() if v),'entry_pcs':sorted((r for r in rows if r['reason']=='entry'),key=lambda r:-r['count']),'rejections':sorted((r for r in rows if r['reason']!='entry'),key=lambda r:-r['zero_retire'])})
result={'diagnostic_only':True,'source':str(SOURCE),'source_revision':subprocess.check_output(['git','rev-parse','HEAD'],cwd=SOURCE,text=True).strip(),'production_sha256':hashlib.sha256(original.encode()).hexdigest(),'private_include_sha256':hashlib.sha256(text.encode()).hexdigest(),'compile':command,'run':run,'parity':parity,'all_23_files_equal':True,'cpu_observers_installed':False,'production_modified':False,'rom_modified':False,'guest_state_loads':False,'tick_route_filters':False,'window_collection':'Counters accumulate from reset. The host driver prints read-only cumulative counters at300/360/600/1200; windows are host-side differences. These boundaries never alter native eligibility or guest execution.','qualification':'Counts are not SH-2 cycles or native timings. Entry records attribute the entire burst to its first kind. Budget/native-priority stop rows retain the last executed opcode while their PC is the next-PC boundary; true rejection rows identify the attempted instruction.','windows':windows}
(OUT/'report.json').write_text(json.dumps(result,indent=2)+'\n')
for window in windows:
    print(json.dumps({k:v for k,v in window.items() if k not in ['entry_pcs','rejections','burst_histogram','kinds']},indent=2))
    print('TOP ZERO',json.dumps([r for r in window['rejections'] if r['zero_retire']][:12],indent=2))
