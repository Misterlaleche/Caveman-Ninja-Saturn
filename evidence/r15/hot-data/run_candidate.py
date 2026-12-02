from pathlib import Path
import hashlib,json,subprocess
root=Path('/workspace/scratch/2e50c771c446');repo=root/'caveman-r15-data';out=root/'host_tools/r15-hot-data/candidate';out.mkdir(exist_ok=True)
core=[str(p) for p in sorted((repo/'src/core/src/m68k').glob('*.c'))]
common=['cc','-std=c11','-O2','-flto','-Wall','-Wextra','-Werror','-Wclobbered','-DCN_NATIVE_ROUTINES=1','-DCN_NATIVE_BLOCKS=1','-DCN_FAST_POLLS=1','-DCN_SLICE_EXEC=1','-I',str(repo/'src')]
cmd=common+[str(repo/'tools/host_runner.c'),str(repo/'src/board.c'),*core,'-o',str(out/'runner')]
with (out/'replay.log').open('w') as log:
 subprocess.run(cmd,cwd=repo,stdout=log,stderr=subprocess.STDOUT,check=True)
 subprocess.run([str(out/'runner'),str(root/'recovered/r13-inputs/MAIN.BIN'),'1200',str(out/'play-v1'),'play','quiet'],cwd=repo,stdout=log,stderr=subprocess.STDOUT,check=True)
base=root/'host_tools/r15-core/fetch-replay/r14';new=out/'play-v1';files=['events.csv','usage.json']+[str(p.relative_to(base)) for p in sorted((base/'snapshots').glob('*.json'))]
result=[{'file':f,'equal':(base/f).read_bytes()==(new/f).read_bytes(),'sha256':hashlib.sha256((new/f).read_bytes()).hexdigest()} for f in files]
(out/'replay.json').write_text(json.dumps({'passed':all(r['equal'] for r in result),'files':result,'compile':cmd},indent=2)+'\n');assert all(r['equal'] for r in result);print('23-file canonical replay passed',flush=True)
source=(repo/'src/core/src/m68k/m68k.c').read_text();needle='    cpu->ir = opcode;\n    int cycles = 4;';assert source.count(needle)==1
source=source.replace(needle,'    cpu->ir = opcode;\n    extern void observe_opcode(u32 pc,u16 opcode);observe_opcode(address,opcode);\n    int cycles = 4;')
for needle,call in [('M68K_STEP_INLINE bool m68k_prepare_step(M68kCpu* cpu, bool check_exceptions, bool *trace_active) {','    extern void observe_prepare(M68kCpu*);observe_prepare(cpu);'),('u16 m68k_fetch(M68kCpu* cpu) {','    extern void observe_fetch(M68kCpu*);observe_fetch(cpu);')]:
 assert source.count(needle)==1,needle;source=source.replace(needle,needle+'\n'+call)
(out/'m68k.profile.c').write_text(source)
host=(root/'host_tools/r13a_perf_trace/profile_driver.c').read_text()
host=host.replace('static unsigned major;','static unsigned major;\nextern unsigned board_native_hot_control_instructions;\nstatic unsigned hot_at_begin;')
host=host.replace('if(frame==begin){','if(frame==begin){\n            hot_at_begin=board_native_hot_control_instructions;')
host=host.replace('    printf("ticks %u','    printf("counter board_native_hot_control_instructions %u\\n",board_native_hot_control_instructions-hot_at_begin);\n    printf("ticks %u')
(out/'profile_driver.c').write_text(host)
base_dir=out/'control-v2';base_dir.mkdir(exist_ok=True)
(base_dir/'board.c').write_bytes((repo/'src/board.c').read_bytes())
(base_dir/'native_hot_control.inc').write_bytes(subprocess.check_output(['git','show','HEAD:src/native_hot_control.inc'],cwd=repo))
commands=[]
for name,board in [('control-v2',base_dir/'board.c'),('data',repo/'src/board.c')]:
 cmd=common+['-I',str(repo/'src/core/src/m68k'),str(out/'profile_driver.c'),str(board),str(out/'m68k.profile.c')]+[str(p) for p in sorted((repo/'src/core/src/m68k').glob('ops_*.c'))]+['-o',str(out/('profile-'+name))];commands.append(cmd)
 with (out/('profile-'+name+'.build.log')).open('w') as log:subprocess.run(cmd,cwd=repo,stdout=log,stderr=subprocess.STDOUT,check=True)
 with (out/('profile-'+name+'.log')).open('w') as log:subprocess.run([str(out/('profile-'+name)),str(root/'recovered/r13-inputs/MAIN.BIN'),'play-v1','600','1200'],cwd=repo,stdout=log,stderr=subprocess.STDOUT,check=True)
def parse(path):
 counters={};pcs={};checkpoints={}
 for line in path.read_text().splitlines():
  row=line.split()
  if row[0]=='counter':counters[row[1]]=int(row[2])
  if row[0]=='pc':pcs[int(row[1],16)]=int(row[3])
  if row[0]=='checkpoint':checkpoints[row[1]]=row[2]
 return counters,pcs,checkpoints
bc,bp,bs=parse(out/'profile-control-v2.log');ac,ap,as_=parse(out/'profile-data.log')
changes={k:[v,ac[k]] for k,v in bc.items() if ac[k]!=v};allowed={'board_rom_bus_fetches','board_native_hot_control_instructions'}
assert all(k in allowed for k in changes),changes;assert bs==as_
removed={pc:n-ap.get(pc,0) for pc,n in bp.items() if n!=ap.get(pc,0)}
decoded=json.loads((root/'host_tools/r15-trace/r14_decoded_profile.json').read_text());by_pc={i['pc']:i for i in decoded['instructions']};families={}
for pc,n in removed.items():families[by_pc[pc]['op']]=families.get(by_pc[pc]['op'],0)+n
assert set(families)<=set(['move','movea','btst','cmpi']),families
assert families=={'move':121042,'movea':17505,'btst':67666,'cmpi':21233},families
r={'generic_before':sum(bp.values()),'generic_after':sum(ap.values()),'additional_data_retired':sum(removed.values()),'families':families,'counter_changes':changes,'old_native_counters_identical':True,'checkpoints':bs,'commands':commands,'host_timing_claim':False}
(out/'profile-comparison.json').write_text(json.dumps(r,indent=2)+'\n');print('actual retired data',r['additional_data_retired'],'generic',r['generic_before'],'->',r['generic_after'],flush=True)
