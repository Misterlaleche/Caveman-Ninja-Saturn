#!/usr/bin/env python3
"""Prepare/inspect an isolated native disc with one deliberately absent FX file."""
from __future__ import annotations
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import struct

from probe_cache import ROOT,symbols,high_memory,inspect_runtime,packed,sha,dump

MAGIC=0x43464636
FIELDS=('step tick before_ms after_ms command_count command_word before_music after_music '
        'before_fx after_fx underruns failures error graph_reads graph_sectors cache_bytes '
        'cache_peak cache_hits cache_misses cache_evictions cache_loads cache_failures '
        'payload_bytes allocator_bytes').split()
SCHEDULE=[dict(label=label,commands=commands,delay_ms=delay) for label,commands,delay in (
    ('quiet_begin',[],0),('quiet_end',[],2000),('music_start',[15],0),
    ('missing_fx',[0x38,0x22],2500),('fx_expired',[],2200),('music_alive',[],30000),
    ('music_stop',[3],0),('stop_quiet',[],800),('all_off',[1],0),('done',[],600))]

def prepare(source,out):
    if source.resolve()==out.resolve():raise ValueError('Diagnostic tree must be separate')
    if out.exists() and any(out.iterdir()):raise ValueError('Expected empty diagnostic destination')
    out.mkdir(parents=True,exist_ok=True)
    shutil.copytree(source/'src',out/'src');(out/'tools').mkdir()
    for name in ('build_saturn.py','verify_disc.py','verify_elf.py'):
        shutil.copy2(source/'tools'/name,out/'tools'/name)
    audio=out/'data/audio';(audio/'disc').mkdir(parents=True)
    for name in ('catalog.inc','manifest.json'):shutil.copy2(source/'data/audio'/name,audio/name)
    manifest=json.loads((audio/'manifest.json').read_text())
    for asset in manifest['assets']:
        if asset['command'] not in (4,15,0x38):continue
        path=source/'data/audio/disc'/asset['filename']
        if sha(path)!=asset['sha256']:raise ValueError('Diagnostic payload differs: '+asset['filename'])
        shutil.copy2(path,audio/'disc'/asset['filename'])
    files={str(p.relative_to(out)):sha(p) for p in sorted(out.rglob('*')) if p.is_file()}
    template_path=Path(__file__).with_name('probe_failure_fixture.inc')
    binding=hashlib.sha256(json.dumps([files,SCHEDULE,sha(__file__),sha(template_path)],sort_keys=True).encode()).hexdigest()
    rows=[]
    for action in SCHEDULE:
        commands=action['commands']+[0]*(4-len(action['commands']))
        rows.append('    {%du,%du,{%s}}'%(action['delay_ms'],len(action['commands']),','.join('0x%02x'%c for c in commands)))
    fixture=template_path.read_text().replace('PROBE_SCHEDULE',',\n'.join(rows)).replace('PROBE_BINDING',binding)
    main=out/'src/main.c';text=main.read_text()
    entry='static void frame(void)';batch='sound_consume(board.sounds, board.sound_count, board.ticks);';prime='if (!sound_init())'
    if any(text.count(token)!=1 for token in (entry,batch,prime)):raise ValueError('Expected unique audio initialization/batch')
    main.write_text(text.replace(entry,fixture+'\n'+entry).replace(batch,'cn_failure_probe_step(board.ticks);').replace(prime,'if (!cn_failure_probe_init())'))
    report=dict(format_version=1,profile='r06_missing_fx',binding=binding,original_inputs=files,
        diagnostic_main_sha256=sha(main),template_sha256=sha(template_path),generator_sha256=sha(__file__),
        schedule=SCHEDULE,probe_symbol='cn_audio_failure_probe',probe_magic=MAGIC,probe_row_fields=FIELDS,
        probe_symbol_bytes=80+96*len(SCHEDULE),prime_symbol='cn_audio_prime_window',prime_symbol_bytes=8,
        expected_missing_filename='F22.PCM',expected_error=0x10022,required_launcher_args=['--record-audio'],
        forbidden_launcher_args=['--require-clean-audio','--require-fx-cache'],
        minimum_schedule_ms=sum(a['delay_ms'] for a in SCHEDULE),suggested_native_seconds=75,
        purpose='Unmodified runtime/catalogue. Only the disc omits F22.PCM; F38 must finish naturally while M0F and GRAPH continue.')
    dump(out/'fixture.json',report);return report

def inspect(elf,state,out):
    receipt=json.loads((elf.parent/'build_receipt.json').read_text())
    if receipt['artifacts'][elf.name]['sha256']!=sha(elf):raise ValueError('ELF differs from build receipt')
    syms=symbols(elf);ram=high_memory(state);name='cn_audio_failure_probe'
    size=syms.sizes.get(name,0);off=syms[name]-0x06000000
    if size!=80+96*len(SCHEDULE) or not 0<=off<=len(ram)-size:raise ValueError('Unexpected failure probe symbol extent')
    magic,count,done=struct.unpack_from('>III',ram,off)
    if magic!=MAGIC or count>len(SCHEDULE):raise ValueError('Invalid failure probe magic/count')
    binding=bytes(ram[off+12:off+76]).decode('ascii')
    if len(bytes.fromhex(binding))!=32:raise ValueError('Invalid source binding')
    rows=[dict(zip(FIELDS,struct.unpack_from('>24I',ram,off+80+i*96))) for i in range(count)]
    prime_name='cn_audio_prime_window';prime_off=syms[prime_name]-0x06000000
    if syms.sizes.get(prime_name)!=8 or not 0<=prime_off<=len(ram)-8:raise ValueError('Unexpected prime-window symbol extent')
    before,after=struct.unpack_from('>II',ram,prime_off);runtime=inspect_runtime(state,syms)
    report=dict(elf_sha256=sha(elf),state_sha256=sha(state),binding=binding,
        complete=done==MAGIC and count==len(SCHEDULE),probe_symbol_bytes=size,
        manifest_sha256=receipt['application_inputs_sha256']['data/audio/manifest.json'],
        diagnostic_main_sha256=receipt['application_inputs_sha256']['src/main.c'],
        music_buffer=receipt['music_work_buffer_bytes'],rows=rows,prime_window=dict(before_ms=before,after_ms=after),
        sound=runtime.get('sound'),fx_cache=runtime.get('fx_cache'),disc=runtime.get('disc'),runtime=runtime.get('runtime'),
        disc_inputs=receipt['disc_inputs_sha256'])
    dump(out,report);return report

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__);sub=parser.add_subparsers(dest='command',required=True)
    prep=sub.add_parser('prepare')
    for key in ('source','output'):prep.add_argument('--'+key,type=Path,required=True)
    check=sub.add_parser('inspect')
    for key in ('elf','state','output'):check.add_argument('--'+key,type=Path,required=True)
    args=parser.parse_args()
    if args.command=='prepare':
        result=prepare(args.source,args.output)
        print(json.dumps({k:result[k] for k in ('binding','probe_symbol_bytes','minimum_schedule_ms','suggested_native_seconds')}))
    else:print(json.dumps({'complete':inspect(args.elf,args.state,args.output)['complete']}))
