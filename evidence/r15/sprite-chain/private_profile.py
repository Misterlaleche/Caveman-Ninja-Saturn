"""Private observational accounting; production files are never modified."""
from pathlib import Path
import gzip, hashlib, json, os, re, shutil, subprocess, sys

ROOT = Path('/workspace/scratch/2e50c771c446')
WORK = Path(__file__).resolve().parent
name = sys.argv[1]
repo = ROOT / {'c092': 'caveman-r15-prefilter-integrated',
               'palette-sort': 'caveman-r15-palette-integrated',
               'sprite-chain': 'caveman-r15-sprite-chain'}[name]
out = WORK / name
out.mkdir(exist_ok=True)
private = out / 'src'
private.mkdir(exist_ok=True)
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
source_files = [repo/'src/board.c', *sorted((repo/'src').glob('*.inc')),
                repo/'src/core/src/m68k/m68k.c', repo/'tools/host_runner.c']
original_hashes = {str(p.relative_to(repo)): sha(p) for p in source_files}
for p in source_files:
    if p.suffix == '.inc' or p.name == 'board.c':
        shutil.copyfile(p, private/p.name)

names = ['board_fuse_step']
for p in sorted(private.glob('*')):
    names.extend(re.findall(r'\bint\s+(fuse_native_\w+|fuse_poll_iterations)\(void\)\s*\{', p.read_text()))
names = sorted(set(names))
ids = {n: i + 1 for i, n in enumerate(names)}
retirement_groups = {'native_routines_generated.inc': 101, 'native_movement.inc': 102,
                     'native_objects.inc': 103, 'native_maps.inc': 104}
declarations = '''
static unsigned logic_probe_enter(unsigned);
static void logic_probe_exit(unsigned,unsigned,int);
static void logic_probe_retire(unsigned,unsigned,unsigned,unsigned);
'''
board = (private/'board.c').read_text()
needle = '#include "native_sort.inc"'
assert board.count(needle) == 1
board = board.replace(needle, declarations + '\n' + needle)
(private/'board.c').write_text(board)
for filename, group in retirement_groups.items():
    p = private/filename
    s = p.read_text()
    s = re.sub(r'\+\+retired;',
               f'++retired;logic_probe_retire({group},last_pc,last_ir,1);', s)
    s = re.sub(r'(?<!\.)\bretired\+=(\d+);',
               lambda m: m[0]+f'logic_probe_retire({group},last_pc,last_ir,{m[1]});', s)
    p.write_text(s)
p = private/'native_hot_control.inc'
s = p.read_text()
needle = 'pc=next;remaining-=cost;++retired;'
assert s.count(needle) == 1
s = s.replace(needle, needle+'logic_probe_retire(105,last,last_ir,1);')
p.write_text(s)

def closing_brace(s, start):
    tokens = re.compile(r'//[^\n]*|/\*.*?\*/|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|[{}]', re.S)
    depth = 0
    for m in tokens.finditer(s, start):
        if m[0] == '{': depth += 1
        elif m[0] == '}':
            depth -= 1
            if depth == 0: return m.end()
    raise ValueError('unclosed function')

wrapped = []
for p in sorted(private.glob('*')):
    s = p.read_text()
    pattern = re.compile(r'\bint\s+(fuse_native_\w+|fuse_poll_iterations|board_fuse_step)\((void|M68kCpu \*unused)\)\s*\{')
    for m in reversed(list(pattern.finditer(s))):
        fn, args = m[1], m[2]
        end = closing_brace(s, m.end()-1)
        call = 'unused' if args != 'void' else ''
        wrapper = f'''\nstatic inline int {fn}({args})
{{
    unsigned token=logic_probe_enter({ids[fn]});
    int result=logic_private_{fn}({call});
    logic_probe_exit({ids[fn]},token,result);
    return result;
}}\n'''
        s = s[:end]+wrapper+s[end:]
        s = s[:m.start(1)]+'logic_private_'+s[m.start(1):]
        wrapped.append(fn)
    p.write_text(s)
assert sorted(set(wrapped)) == names

probe = r'''
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
static FILE *logic_trace;
static uint32_t logic_depth, logic_serial;
static struct { unsigned id,serial,pc,remaining,count; } logic_frames[32];
static int logic_active(void){return board.ticks>=600u && board.ticks<1200u;}
static uint32_t logic_count(void)
{
    uint32_t n=board_native_routine_instructions+board_native_sprite_driver_instructions+
        board_native_objects_instructions+board_native_maps_instructions+
        board_native_velocity_instructions+board_native_hot_control_instructions;
    for(unsigned i=0;i<CN_KERNEL_COUNT;i++)n+=board_native_kernel_instructions[i];
    for(unsigned i=0;i<CN_FUNCTION_COUNT;i++)n+=board_native_function_instructions[i];
    /* Fixed-loop iteration counters are deliberately not opcode counts. */
    SORT_COUNT
    PALETTE_COUNT
    return n;
}
static void logic_record(uint32_t type,uint32_t id,uint32_t a,uint32_t b,
                         uint32_t c,uint32_t d,uint32_t e)
{
    if(!logic_trace){
        const char *fd=getenv("CN_LOGIC_TRACE_FD");
        if(!fd || !(logic_trace=fdopen(atoi(fd),"wb")))exit(31);
    }
    uint32_t record[8]={type,board.ticks,id,a,b,c,d,e};
    if(fwrite(record,sizeof(record),1,logic_trace)!=1)exit(32);
}
static unsigned logic_probe_enter(unsigned id)
{
    if(!logic_active())return 0;
    if(logic_depth>=32u)exit(33);
    unsigned token=++logic_depth;
    logic_frames[token-1].id=id;
    logic_frames[token-1].serial=++logic_serial;
    logic_frames[token-1].pc=cpu.pc;
    logic_frames[token-1].remaining=(uint32_t)cpu.cycles_remaining;
    logic_frames[token-1].count=logic_count();
    logic_record(1,id,logic_serial,cpu.pc,(uint32_t)cpu.cycles_remaining,token,0);
    return token;
}
static void logic_probe_exit(unsigned id,unsigned token,int result)
{
    if(!token)return;
    if(logic_depth!=token || logic_frames[token-1].id!=id)exit(34);
    logic_record(2,id,logic_frames[token-1].serial,cpu.pc,
                 (uint32_t)cpu.cycles_remaining,(uint32_t)result,
                 logic_count()-logic_frames[token-1].count);
    --logic_depth;
}
static void logic_probe_retire(unsigned group,unsigned pc,unsigned ir,unsigned count)
{
    if(logic_active())logic_record(3,group,pc,ir,count,logic_depth,0);
}
void logic_probe_core(unsigned pc,unsigned next,int before,int after,unsigned ir)
{
    if(logic_active())logic_record(4,0,pc,next,(uint32_t)before,(uint32_t)after,ir);
}
void logic_probe_counters(void)
{
    if(board.ticks!=600u && board.ticks!=1200u)return;
    printf("profile counter %u routines %u sprite_driver %u hot %u objects %u maps %u velocity %u chains %u links %u slices %u fetched %u\n",
        board.ticks,board_native_routine_instructions,board_native_sprite_driver_instructions,
        board_native_hot_control_instructions,board_native_objects_instructions,
        board_native_maps_instructions,board_native_velocity_instructions,
        board_native_body_chains,board_native_body_links,board_slice_executions,board_rom_bus_fetches);
    for(unsigned i=0;i<CN_KERNEL_COUNT;i++)printf("profile kernel %u %u %u\n",board.ticks,i,board_native_kernel_instructions[i]);
    for(unsigned i=0;i<CN_FUNCTION_COUNT;i++)printf("profile function %u %u %u\n",board.ticks,i,board_native_function_instructions[i]);
    for(unsigned i=0;i<CN_NATIVE_BLOCK_COUNT;i++)printf("profile block %u %u %u\n",board.ticks,i,board_native_iterations[i]);
    EXTRA_COUNTERS
}
void logic_probe_finish(void)
{
    if(logic_depth)exit(35);
    if(logic_trace && fclose(logic_trace))exit(36);
}
'''
has_sort = 'native_sort_tail_instructions' in (private/'native_sort.inc').read_text()
has_palette = (private/'native_palette_copy.inc').exists()
probe = probe.replace('SORT_COUNT', 'n+=native_sort_tail_instructions;' if has_sort else '')
probe = probe.replace('PALETTE_COUNT', 'n+=9u*native_palette_copy_iterations;' if has_palette else '')
extras = ''
if has_sort: extras += 'printf("profile extra %u sort_tail %u\\n",board.ticks,native_sort_tail_instructions);'
if has_palette: extras += 'printf("profile extra %u palette_copy %u\\n",board.ticks,native_palette_copy_iterations);'
probe = probe.replace('EXTRA_COUNTERS', extras)
with (private/'board.c').open('a') as f: f.write(probe)

s = (repo/'src/core/src/m68k/m68k.c').read_text()
needle = '    cpu->fault_trap_active = true;\n\n\n    cpu->ppc = cpu->pc;'
assert s.count(needle) == 1
s = s.replace(needle, '    const int logic_before=cpu->cycles_remaining;\n'+needle)
needle = '    cpu->cycles_remaining -= cycles;\n}\n\nstatic void finish_faulted_step'
assert s.count(needle) == 1
s = s.replace(needle, '''    cpu->cycles_remaining -= cycles;
    extern void logic_probe_core(unsigned,unsigned,int,int,unsigned);
    logic_probe_core(cpu->ppc,cpu->pc,logic_before,cpu->cycles_remaining,cpu->ir);
}

static void finish_faulted_step''')
(out/'m68k.profile.c').write_text(s)
host = (repo/'tools/host_runner.c').read_text()
needle = 'board_step('
# Exact main-loop call, never install an observer or change input scheduling.
calls = re.findall(r'board_step\([^;]+;', host)
assert len(calls) == 1, calls
host = host.replace(calls[0], calls[0]+'logic_probe_counters();')
host = 'extern void logic_probe_counters(void);\nextern void logic_probe_finish(void);\n'+host
assert host.count('int main(int argc,char **argv)') == 1
host = host.replace('int main(int argc,char **argv)', 'int original_main(int argc,char **argv)')
host += '\nint main(int argc,char **argv){int r=original_main(argc,argv);logic_probe_finish();return r;}\n'
(out/'host.profile.c').write_text(host)
cmd = ['cc','-std=c11','-D_POSIX_C_SOURCE=200809L','-O2','-flto','-Wall','-Wextra','-Werror','-Wclobbered',
       '-DCN_NATIVE_ROUTINES=1','-DCN_NATIVE_BLOCKS=1','-DCN_FAST_POLLS=1','-DCN_SLICE_EXEC=1',
       '-I',str(repo/'src'),'-I',str(repo/'src/core/src/m68k'),
       str(out/'host.profile.c'),str(private/'board.c'),str(out/'m68k.profile.c'),
       *[str(p) for p in sorted((repo/'src/core/src/m68k').glob('ops_*.c'))],'-o',str(out/'profile')]
with (out/'build.log').open('w') as f: subprocess.run(cmd,stdout=f,stderr=subprocess.STDOUT,check=True)
rd, wr = os.pipe()
env = os.environ.copy(); env['CN_LOGIC_TRACE_FD'] = str(wr)
run = [str(out/'profile'),str(ROOT/'recovered/r13-inputs/MAIN.BIN'),'1200',str(out/'play-v1'),'play','quiet']
with (out/'run.log').open('w') as log:
    p = subprocess.Popen(run,stdout=log,stderr=subprocess.STDOUT,env=env,pass_fds=[wr]);os.close(wr)
    with os.fdopen(rd,'rb') as source, gzip.open(out/'trace.bin.gz','wb',compresslevel=3) as dest:
        while data := source.read(1024*1024): dest.write(data)
    if p.wait(): raise SystemExit('Private replay failed')
base = ROOT/'host_tools/r15-core/fetch-replay/r14'
files = ['events.csv','usage.json']+[str(p.relative_to(base)) for p in sorted((base/'snapshots').glob('*.json'))]
results = [{'file':f,'equal':(base/f).read_bytes()==(out/'play-v1'/f).read_bytes(),
            'sha256':sha(out/'play-v1'/f)} for f in files]
assert original_hashes == {str(p.relative_to(repo)):sha(p) for p in source_files}, 'Production source changed'
result = {'revision':subprocess.check_output(['git','rev-parse','HEAD'],cwd=repo,text=True).strip(),
          'source_hashes':original_hashes,'guest_observers_installed':False,
          'window':[600,1200],'function_ids':ids,'retirement_groups':retirement_groups,
          'record_format':'8 little-endian u32. type,tick,id,a,b,c,d,e; see retained probe source.',
          'counter_limit':'Only explicit opcode counters contribute to function exit counted-retirement delta; block iterations are reported separately.',
          'probe_hashes':{str(p.relative_to(out)):sha(p) for p in [*sorted(private.glob('*')),out/'m68k.profile.c',out/'host.profile.c']},
          'trace_sha256':sha(out/'trace.bin.gz'),'canonical_files':results,
          'passed':all(r['equal'] for r in results),'commands':[cmd,run],'native_timing_claim':False}
(out/'provenance.json').write_text(json.dumps(result,indent=2)+'\n')
assert result['passed'], 'Canonical replay mismatch'
print(name, '23 canonical files identical; compressed trace', (out/'trace.bin.gz').stat().st_size, flush=True)
