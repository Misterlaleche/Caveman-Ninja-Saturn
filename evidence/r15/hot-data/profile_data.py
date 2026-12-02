import gzip,hashlib,json,os,subprocess
from pathlib import Path
root=Path('/workspace/scratch/2e50c771c446');repo=root/'caveman-r15-core';out=root/'host_tools/r15-hot-data'
source=(repo/'src/core/src/m68k/m68k.c').read_text()
needle='    cpu->ir = opcode;\n    int cycles = 4;'
assert source.count(needle)==1
source=source.replace(needle,'    cpu->ir = opcode;\n    extern void observe_data_opcode(u32 pc,u16 opcode);\n    observe_data_opcode(address,opcode);\n    int cycles = 4;')
(out/'m68k.profile.c').write_text(source)
host=(repo/'tools/host_runner.c').read_text()
extra=r"""
static FILE *data_trace;
void observe_data_opcode(u32 pc,u16 opcode)
{
    if(board.ticks<600u || board.ticks>=1200u)return;
    if(!data_trace){
        const char *v=getenv("CN_DATA_TRACE_FD");
        if(!v || !(data_trace=fdopen(atoi(v),"wb")))exit(4);
    }
    uint32_t r[24]={cpu.ppc,opcode,cpu.sr,(uint32_t)cpu.cycles_remaining,(uint32_t)cpu.target_cycles};
    for(unsigned i=0;i<8;i++){r[5+i]=cpu.a_regs[i].l;r[13+i]=cpu.d_regs[i].l;}
    r[21]=board_native_routine_instructions+board_native_sprite_driver_instructions+
        board_native_objects_instructions+board_native_maps_instructions+board_native_velocity_instructions+board_poll_skipped_iterations;
    for(unsigned i=0;i<CN_NATIVE_BLOCK_COUNT;i++)r[21]+=board_native_iterations[i];
    for(unsigned i=0;i<CN_KERNEL_COUNT;i++)r[21]+=board_native_kernel_instructions[i];
    for(unsigned i=0;i<CN_FUNCTION_COUNT;i++)r[21]+=board_native_function_instructions[i];
    if(!(cpu.a_regs[7].l&1u) && cpu.a_regs[7].l>=0x184000u && cpu.a_regs[7].l<=0x187ffcu){
        unsigned slot=(cpu.a_regs[7].l-0x184000u)/2u;r[22]=((uint32_t)board.ram[slot]<<16)|board.ram[slot+1];
    }
    r[23]=(cpu.model!=M68K_MODEL_68000) | (cpu.stopped?2u:0u) | (cpu.trace_pending?4u:0u) |
        ((cpu.sr&0x8000u)?8u:0u) | (cpu.nmi_pending?16u:0u) |
        ((cpu.irq_level>(int)((cpu.sr>>8)&7u))?32u:0u) |
        (cpu.operand_program_space?64u:0u) | (cpu.fault_bus_word_valid?128u:0u) |
        ((cpu.wait_bus || cpu.fc_cb || cpu.instr_hook_cb || cpu.pc_changed_cb)?256u:0u) |
        ((cpu.reset_cb || cpu.tas_cb || cpu.illg_cb)?512u:0u);
    if(fwrite(r,sizeof(r),1,data_trace)!=1)exit(5);
    (void)pc;
}
"""
assert host.count('int main(int argc,char **argv)')==1
host=host.replace('int main(int argc,char **argv)',extra+'\nint main(int argc,char **argv)')
(out/'host.profile.c').write_text(host)
cmd=['cc','-std=c11','-O2','-flto','-Wall','-Wextra','-Werror','-Wclobbered','-DCN_NATIVE_ROUTINES=1','-DCN_NATIVE_BLOCKS=1','-DCN_FAST_POLLS=1','-DCN_SLICE_EXEC=1','-I',str(repo/'src'),'-I',str(repo/'src/core/src/m68k'),str(out/'host.profile.c'),str(repo/'src/board.c'),str(out/'m68k.profile.c')]+[str(p) for p in sorted((repo/'src/core/src/m68k').glob('ops_*.c'))]+['-o',str(out/'profile')]
with (out/'build.log').open('w') as log:subprocess.run(cmd,stdout=log,stderr=subprocess.STDOUT,check=True)
read_fd,write_fd=os.pipe()
env=os.environ.copy();env['CN_DATA_TRACE_FD']=str(write_fd)
run=[str(out/'profile'),str(root/'recovered/r13-inputs/MAIN.BIN'),'1200',str(out/'play-v1'),'play','quiet']
with (out/'run.log').open('w') as log:
    p=subprocess.Popen(run,stdout=log,stderr=subprocess.STDOUT,env=env,pass_fds=[write_fd]);os.close(write_fd)
    with os.fdopen(read_fd,'rb') as stream,gzip.open(out/'data_trace.bin.gz','wb',compresslevel=3) as output:
        while block:=stream.read(1024*1024):output.write(block)
    if p.wait():raise SystemExit('profile failed')
base=root/'host_tools/r15-core/fetch-replay/r14';actual=out/'play-v1'
files=['events.csv','usage.json']+[str(p.relative_to(base)) for p in sorted((base/'snapshots').glob('*.json'))]
records=[{'file':f,'equal':(base/f).read_bytes()==(actual/f).read_bytes(),'sha256':hashlib.sha256((actual/f).read_bytes()).hexdigest()} for f in files]
result={'source_commit':subprocess.check_output(['git','rev-parse','HEAD'],cwd=repo,text=True).strip(),'read_only_instrumentation':True,'window':[600,1200],'observer_callbacks_added':False,'full_replay_files':records,'passed':all(r['equal'] for r in records),'commands':[cmd,run],'trace_record_format':'24 little-endian u32: PPC, opcode, SR, remaining, target, A[8], D[8], native stamp, stack long, guard-rejection bits'}
(out/'provenance.json').write_text(json.dumps(result,indent=2)+'\n')
assert result['passed']
print('profile complete; 23 files identical; compressed trace bytes', (out/'data_trace.bin.gz').stat().st_size,flush=True)
