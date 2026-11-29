"""Derive scene10 moving checkpoints with the same diagnostic hook and play-v1 timing."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess as sp
import tempfile

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[2]
PROBE=[0x16b0,505,3,2]
ROM_SHA='b5653f72c96fab80e44f6b2c12eb93bed63b9a1386c32a4f7d732fbbaac578a1'

def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()

def helpers(tree):
    text=(tree/'tools/host_runner.c').read_text()
    digest=re.search(r'^static unsigned digest\(void\)\n\{.*?^\}',text,re.M|re.S)
    inputs=re.search(r'^static void inputs\([^\n]+\)\n\{.*?^\}',text,re.M|re.S)
    if digest is None or inputs is None:raise ValueError('Expected original host digest and play-v1 inputs')
    return digest.group(),inputs.group()

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--baseline',type=Path,required=True)
    p.add_argument('--source',type=Path,default=ROOT)
    a=p.parse_args();a.baseline=a.baseline.resolve();a.source=a.source.resolve()
    program=a.source/'data/regions/maincpu.bin'
    if sha(program)!=ROM_SHA:raise ValueError('Unexpected original program')
    digest,inputs=helpers(a.baseline)
    if (digest,inputs)!=helpers(a.source):raise ValueError('Current benchmark digest/input schedule differs from R05')
    driver='''#include "board.h"
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include <string.h>
#include "scene10_hook.inc"
#include "snapshot.inc"
static unsigned char rom[CN_PROGRAM_BYTES];
'''+digest+'\n'+inputs+'''
int main(int argc,char **argv)
{
    if(argc!=4)return 2;
    FILE *f=fopen(argv[1],"rb"),*events=fopen(argv[2],"w");
    if(!f||!events||fread(rom,1,sizeof(rom),f)!=sizeof(rom))return 2;
    fclose(f);board_reset(rom,CN_DEFAULT_DIP);
    fputs("frame,pad,system,pc,cycles_remaining,state_fnv32\\n",events);
    for(unsigned i=0;i<1200;i++){
        unsigned short pad,system;inputs(i,1,&pad,&system);
        cn_stage10_arm();board_step(pad,system);
        if(board.ticks==600||board.ticks==1200){
            fprintf(events,"%u,%04x,%04x,%06x,%d,%08x\\n",board.ticks,pad,system,cpu.pc,cpu.cycles_remaining,digest());
            char name[4096];
            if(snprintf(name,sizeof(name),"%s_tick%u",argv[3],board.ticks)>=(int)sizeof(name))return 3;
            save_snapshot(name);
        }
        M68kCpu state=cpu;BoardDevices devices;board_get_devices(&devices);
        memset(state.fault_trap,0,sizeof(state.fault_trap));
        if(state.memory||fwrite(&state,1,offsetof(M68kCpu,wait_bus),stdout)!=offsetof(M68kCpu,wait_bus)||
           fwrite(&board,sizeof(board),1,stdout)!=1||fwrite(&devices,sizeof(devices),1,stdout)!=1)return 4;
    }
    fclose(events);
    fprintf(stderr,"probe,%u,%u,%u,%u\\n",cn_stage10_probe[0],cn_stage10_probe[1],cn_stage10_probe[2],cn_stage10_probe[3]);
    fputs("native_counts",stderr);for(unsigned i=0;i<CN_NATIVE_BLOCK_COUNT;i++)fprintf(stderr,",%u",board_native_iterations[i]);fputc('\\n',stderr);
    fputs("native_before",stderr);for(unsigned i=0;i<7;i++)fprintf(stderr,",%u",cn_stage10_before_native[i]);fputc('\\n',stderr);
    return cn_stage10_probe[0]!=0x16b0u||cn_stage10_probe[1]!=505u||cn_stage10_probe[2]!=3u||cn_stage10_probe[3]!=2u;
}
'''
    out=HERE/'scene10_host';out.mkdir(parents=True,exist_ok=True)
    report={'scope':'Explicit diagnostic scene10 ordinary-loader setup; not natural traversal or saved state',
            'rom_sha256':ROM_SHA,'probe_expected':PROBE,'hook_sha256':sha(HERE/'scene10_hook.inc'),
            'host_script_sha256':sha(__file__),'driver_sha256':hashlib.sha256(driver.encode()).hexdigest(),
            'extracted_digest_sha256':hashlib.sha256(digest.encode()).hexdigest(),
            'extracted_inputs_sha256':hashlib.sha256(inputs.encode()).hexdigest(),'sources':{},'streams':{}}
    with tempfile.TemporaryDirectory(prefix='cn_r06_scene10_') as work:
        work=Path(work);(work/'driver.c').write_text(driver)
        for label,tree in [('r05_generic',a.baseline),('r06_native',a.source)]:
            src=work/label/'src';shutil.copytree(tree/'src',src)
            report['sources'][label]={str(f.relative_to(src)):sha(f) for f in sorted(src.rglob('*')) if f.is_file()}
            exe=work/label/'host';flags=['-O2','-std=c11','-Wall','-Wextra','-Werror']
            if label=='r06_native':flags+=['-DCN_NATIVE_BLOCKS=1','-DCN_FAST_POLLS=1','-DCN_SLICE_EXEC=1']
            sp.run(['cc',*flags,'-I'+str(src),'-I'+str(HERE),str(work/'driver.c'),str(src/'board.c'),*map(str,sorted((src/'core/src/m68k').glob('*.c'))),'-o',str(exe)],check=True)
            with (out/(label+'.log')).open('w') as log:
                proc=sp.Popen([str(exe),str(program),str(out/(label+'_events.csv')),str(out/label)],stdout=sp.PIPE,stderr=log)
                h=hashlib.sha256();count=0
                for block in iter(lambda:proc.stdout.read(1<<20),b''):h.update(block);count+=len(block)
                if proc.wait()!=0:raise ValueError('Scene10 host/probe failed: '+label)
            log=(out/(label+'.log')).read_text().splitlines()
            probe=[int(x) for row in log if row.startswith('probe,') for x in row.split(',')[1:]]
            if probe!=PROBE:raise ValueError('Unexpected diagnostic loader timing/writes')
            report['streams'][label]={'bytes':count,'sha256':h.hexdigest(),'probe':probe}
            if report['streams'][label]!=report['streams']['r05_generic']:raise ValueError('Independent scene10 host states differ')
    generic=out/'r05_generic_events.csv';native=out/'r06_native_events.csv'
    if generic.read_bytes()!=native.read_bytes():raise ValueError('Scene10 host checkpoints differ')
    (HERE/'scene10_events.csv').write_bytes(generic.read_bytes())
    report['events_sha256']=sha(HERE/'scene10_events.csv');report['equal']=True
    (HERE/'scene10_host.json').write_text(json.dumps(report,indent=2)+'\n')
    print((HERE/'scene10_events.csv').read_text(),end='');print(json.dumps(report['streams'],indent=2))
    return 0

if __name__=='__main__':
    raise SystemExit(main())
