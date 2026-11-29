#!/usr/bin/env python3
"""Prepare an isolated audio diagnostic source tree or inspect its completed F5 state."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import struct
import sys

sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from native_state import symbols, high_memory, inspect as inspect_runtime

MUSIC=(4,5,6,7,9,12,13,14,16,10,11,15)
FX=(0x12,0x13,0x14,0x18,0x19,0x1a,0x1b,0x1c,0x1d,0x1e,0x20,0x24,0x2c,0x2d,0x40,0x44,0x45,0x48,0x49,0x61)
# Delay is from the prior action's return. A value of 256 marks an observation only.
SCHEDULE=[(c,0 if i==0 else 9000 if MUSIC[i-1] in (10,11) else 4000) for i,c in enumerate(MUSIC)]
SCHEDULE += [(3,66500)] + [(c,1800 if i else 2400) for i,c in enumerate(FX)] + [(1,2000),(256,1500)]
FIELDS='command tick before_ms after_ms before_music after_music after_fx underruns failures graph_reads graph_sectors'.split()
MAGIC=0x434e5035

def sha(path):
    with Path(path).open('rb') as f:
        return hashlib.file_digest(f,'sha256').hexdigest()

def dump(path,value):
    path.parent.mkdir(parents=True,exist_ok=True)
    path.write_text(json.dumps(value,indent=2,sort_keys=True)+'\n')

def prepare(source,out):
    if out.exists() and any(out.iterdir()):raise ValueError('Expected empty diagnostic destination')
    if source.resolve()==out.resolve():raise ValueError('Diagnostic tree must be separate')
    out.mkdir(parents=True,exist_ok=True)
    shutil.copytree(source/'src',out/'src')
    (out/'tools').mkdir()
    for name in ('build_saturn.py','verify_disc.py','verify_elf.py'):
        shutil.copy2(source/'tools'/name,out/'tools'/name)
    (out/'data/audio').mkdir(parents=True)
    for name in ('catalog.inc','manifest.json'):
        shutil.copy2(source/'data/audio'/name,out/'data/audio'/name)
    files={str(p.relative_to(out)):sha(p) for p in sorted(out.rglob('*')) if p.is_file()}
    binding=hashlib.sha256(json.dumps([files,SCHEDULE,sha(__file__)],sort_keys=True).encode()).hexdigest()
    src=out/'src/main.c'
    baseline=src.read_text()
    token='sound_consume(board.sounds, board.sound_count, board.ticks);'
    if baseline.count(token)!=1:raise ValueError('Missing unique retail sound call')
    template=Path(__file__).with_name('probe_fixture.inc').read_text()
    rows=',\n'.join('    {%du, %du}'%(c,ms) for c,ms in SCHEDULE)
    fixture=template.replace('PROBE_SCHEDULE',rows).replace('PROBE_BINDING',binding)
    marker='static void frame(void)'
    if baseline.count(marker)!=1:raise ValueError('Missing unique frame entry')
    src.write_text(baseline.replace(marker,fixture+'\n'+marker).replace(token,'cn_probe_step(board.ticks);'))
    dump(out/'fixture.json',{'binding':binding,'original_inputs':files,'diagnostic_main_sha256':sha(src),
         'template_sha256':sha(Path(__file__).with_name('probe_fixture.inc')),'schedule':SCHEDULE,
         'purpose':'Only the post-board-step audio batch is replaced. Actual board execution and graphics I/O continue.'})

def inspect(elf,state,out):
    receipt=json.loads((elf.parent/'build_receipt.json').read_text())
    if receipt['artifacts'][elf.name]['sha256']!=sha(elf):raise ValueError('ELF differs from build receipt')
    syms=symbols(elf)
    ram=high_memory(state)
    off=syms['cn_audio_probe']-0x06000000
    size=12+68+len(SCHEDULE)*4*len(FIELDS)
    if syms.sizes['cn_audio_probe']!=size or not 0<=off<=len(ram)-size:raise ValueError('Unexpected diagnostic symbol extent')
    magic,count,done=struct.unpack_from('>III',ram,off)
    if magic!=MAGIC or count>len(SCHEDULE):raise ValueError('Invalid probe magic/count')
    binding=bytes(ram[off+12:off+76]).decode('ascii')
    if len(bytes.fromhex(binding))!=32:raise ValueError('Invalid source binding')
    rows=[]
    for i in range(count):
        row=dict(zip(FIELDS,struct.unpack_from('>'+len(FIELDS)*'I',ram,off+80+i*4*len(FIELDS))))
        rows.append(row)
    runtime=inspect_runtime(state,syms)
    result={'elf_sha256':sha(elf),'state_sha256':sha(state),'binding':binding,'complete':done==MAGIC and count==len(SCHEDULE),
            'manifest_sha256':receipt['application_inputs_sha256']['data/audio/manifest.json'],
            'diagnostic_main_sha256':receipt['application_inputs_sha256']['src/main.c'],
            'music_buffer':receipt['music_work_buffer_bytes'],'rows':rows,'sound':runtime.get('sound'),
            'disc':runtime.get('disc'),'runtime':runtime.get('runtime'),'disc_inputs':receipt['disc_inputs_sha256']}
    dump(out,result)
    return result

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    commands=p.add_subparsers(dest='command',required=True)
    prep=commands.add_parser('prepare')
    prep.add_argument('--source',required=True,type=Path)
    prep.add_argument('--output',required=True,type=Path)
    check=commands.add_parser('inspect')
    for arg in ('elf','state','output'):check.add_argument('--'+arg,required=True,type=Path)
    a=p.parse_args()
    if a.command=='prepare':prepare(a.source,a.output)
    else:print(json.dumps({'complete':inspect(a.elf,a.state,a.output)['complete']}))
