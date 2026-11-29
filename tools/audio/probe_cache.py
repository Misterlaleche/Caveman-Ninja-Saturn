#!/usr/bin/env python3
"""Prepare/inspect a bound R06 PCM-cache, complete-tail and music-wrap diagnostic."""
from __future__ import annotations
import argparse
import hashlib
import json
import math
from pathlib import Path
import shutil
import struct
import sys

ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'tools'))
from native_state import symbols,high_memory,inspect as inspect_runtime
from extend_assets import NEW_FX
from probe_native import sha,dump

MAGIC=0x43465036
FIELDS=('step tick before_ms after_ms command_count command_word before_music after_music '
        'after_fx underruns failures graph_reads graph_sectors cache_bytes cache_peak cache_hits '
        'cache_misses cache_evictions cache_loads cache_failures').split()

def effect_targets(manifest,effects=NEW_FX):
    effects=tuple(effects)
    by={a['command']:a for a in manifest['assets']}
    if (not effects or any(type(code) is not int or code not in by or
            by[code]['kind']!='fx' for code in effects) or len(set(effects))!=len(effects)):
        raise ValueError('Require a nonempty, unique list of catalogued effect commands')
    return effects

def schedule(manifest,effects=NEW_FX):
    effects=effect_targets(manifest,effects)
    by={a['command']:a for a in manifest['assets']}
    out=[]
    def add(label,commands=(),delay=0):
        if len(commands)>4:raise ValueError('At most four commands per diagnostic batch')
        out.append(dict(label=label,commands=list(commands),delay_ms=delay))
    add('quiet_begin');add('quiet_end',delay=2000)
    add('pre_music_fx',[0x1e]);add('pre_music_fx_end',delay=900)
    previous=None
    for code in effects:
        delay=0 if previous is None else math.ceil(by[previous]['frames']*1000/by[previous]['rate'])+450
        add('isolated_%02X'%code,[code],delay);previous=code
    add('isolated_end',delay=math.ceil(by[previous]['frames']*1000/by[previous]['rate'])+450)
    add('hit_first',[0x14]);add('hit_repeat',[0x14],650);add('hit_repeat_again',[0x14],650)
    # Music starts with an empty WRAM cache so its large allocation cannot split
    # future PCM space. Warm these small payloads afterwards; the music prefix
    # remains quiet for 2.5 s and the overlap itself needs only one cold read.
    add('music_start',[0x0f],650)
    add('warm_overlap',[0x17,0x14,0x1e],2500);add('warm_overlap_end',delay=900)
    add('overlap',[0x19,0x1e,0x14,0x17])
    add('churn_a',[0x4a,0x4c,0x38],100)
    add('churn_b',[0x36,0x58,0x3f],100)
    add('churn_slack_boundary',[0x20,0x27,0x3f],100)
    if effects!=NEW_FX:
        # Exercise the actual catalogue's worst fragmented-allocation witness.
        # Retain the historical R06 schedule byte-for-byte for its default set.
        worst=max(manifest['fragmented_scsp_proof']['per_asset'],
                  key=lambda row:row['required_pool_bytes'])
        add('churn_catalogue_boundary',worst['other_commands']+[worst['command']],100)
    add('churn_c',[0x22,0x4a,0x4c,0x38],100)
    add('music_wrap_observe',delay=68000)
    add('music_stop',[3]);add('music_stop_quiet',delay=800)
    add('all_off',[1]);add('done',delay=600)
    return out

def packed(commands):
    return sum(c<<(24-8*i) for i,c in enumerate(commands))

def prepare(source,out,effects=NEW_FX):
    if source.resolve()==out.resolve():raise ValueError('Diagnostic tree must be separate')
    if out.exists() and any(out.iterdir()):raise ValueError('Expected empty diagnostic destination')
    out.mkdir(parents=True,exist_ok=True)
    shutil.copytree(source/'src',out/'src')
    (out/'tools').mkdir()
    for name in ('build_saturn.py','verify_disc.py','verify_elf.py'):
        shutil.copy2(source/'tools'/name,out/'tools'/name)
    (out/'data/audio').mkdir(parents=True)
    for name in ('catalog.inc','manifest.json'):
        shutil.copy2(source/'data/audio'/name,out/'data/audio'/name)
    manifest=json.loads((out/'data/audio/manifest.json').read_text())
    effects=effect_targets(manifest,effects);actions=schedule(manifest,effects)
    files={str(p.relative_to(out)):sha(p) for p in sorted(out.rglob('*')) if p.is_file()}
    template_path=Path(__file__).with_name('probe_cache_fixture.inc')
    template=template_path.read_text()
    binding=hashlib.sha256(json.dumps([files,actions,sha(__file__),sha(template_path)],sort_keys=True).encode()).hexdigest()
    rows=[]
    for a in actions:
        commands=a['commands']+[0]*(4-len(a['commands']))
        rows.append('    {%du,%du,{%s}}'%(a['delay_ms'],len(a['commands']),','.join('0x%02x'%c for c in commands)))
    fixture=template.replace('PROBE_SCHEDULE',',\n'.join(rows)).replace('PROBE_BINDING',binding)
    main=out/'src/main.c';text=main.read_text()
    entry='static void frame(void)';batch='sound_consume(board.sounds, board.sound_count, board.ticks);'
    prime='if (!sound_init())'
    if any(text.count(token)!=1 for token in (entry,batch,prime)):
        raise ValueError('Expected unique frame, post-board audio batch and sound initialization')
    text=text.replace(entry,fixture+'\n'+entry).replace(batch,'cn_cache_probe_step(board.ticks);')
    text=text.replace(prime,'if (!cn_cache_probe_init())')
    main.write_text(text)
    report=dict(format_version=1,profile='r06_pcm_cache' if effects==NEW_FX else 'pcm_cache_targets_v1',
        effects=list(effects),binding=binding,original_inputs=files,
        diagnostic_main_sha256=sha(main),template_sha256=sha(template_path),generator_sha256=sha(__file__),
        schedule=actions,probe_symbol='cn_audio_cache_probe',probe_magic=MAGIC,probe_row_fields=FIELDS,
        probe_symbol_bytes=80+len(actions)*80,prime_symbol='cn_audio_prime_window',prime_symbol_bytes=8,
        required_launcher_args=['--require-fx-cache','--record-audio'],
        minimum_schedule_ms=sum(a['delay_ms'] for a in actions),
        suggested_native_seconds=math.ceil(sum(a['delay_ms'] for a in actions)/1000)+90,
        purpose='Original board execution and graphics I/O continue. Only the post-board audio batch is replaced; the initialization wrapper records timestamps without changing sound_init behavior.')
    dump(out/'fixture.json',report)
    return report

def inspect(elf,state,out):
    receipt=json.loads((elf.parent/'build_receipt.json').read_text())
    if receipt['artifacts'][elf.name]['sha256']!=sha(elf):raise ValueError('ELF differs from build receipt')
    syms=symbols(elf);ram=high_memory(state)
    name='cn_audio_cache_probe';size=syms.sizes.get(name,0);off=syms[name]-0x06000000
    if size<80 or (size-80)%80 or not 0<=off<=len(ram)-size:raise ValueError('Unexpected cache probe symbol extent')
    capacity=(size-80)//80
    magic,count,done=struct.unpack_from('>III',ram,off)
    if magic!=MAGIC or count>capacity:raise ValueError('Invalid cache probe magic/count')
    binding=bytes(ram[off+12:off+76]).decode('ascii')
    if len(bytes.fromhex(binding))!=32:raise ValueError('Invalid source binding')
    rows=[dict(zip(FIELDS,struct.unpack_from('>20I',ram,off+80+i*80))) for i in range(count)]
    prime_name='cn_audio_prime_window';prime_off=syms[prime_name]-0x06000000
    if syms.sizes.get(prime_name)!=8 or not 0<=prime_off<=len(ram)-8:raise ValueError('Unexpected prime-window symbol extent')
    before,after=struct.unpack_from('>II',ram,prime_off)
    runtime=inspect_runtime(state,syms)
    report=dict(elf_sha256=sha(elf),state_sha256=sha(state),binding=binding,
        complete=done==MAGIC and count==capacity,probe_symbol_bytes=size,
        manifest_sha256=receipt['application_inputs_sha256']['data/audio/manifest.json'],
        diagnostic_main_sha256=receipt['application_inputs_sha256']['src/main.c'],
        music_buffer=receipt['music_work_buffer_bytes'],rows=rows,
        prime_window=dict(before_ms=before,after_ms=after),sound=runtime.get('sound'),fx_cache=runtime.get('fx_cache'),
        disc=runtime.get('disc'),runtime=runtime.get('runtime'),memory=runtime.get('memory'),
        disc_inputs=receipt['disc_inputs_sha256'])
    dump(out,report);return report

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);sub=p.add_subparsers(dest='command',required=True)
    prep=sub.add_parser('prepare')
    prep.add_argument('--source',type=Path,required=True);prep.add_argument('--output',type=Path,required=True)
    prep.add_argument('--effects',help='Comma-separated hexadecimal effect commands; default is the original R06 selection')
    check=sub.add_parser('inspect')
    for key in ('elf','state','output'):check.add_argument('--'+key,type=Path,required=True)
    a=p.parse_args()
    if a.command=='prepare':
        try:
            effects=NEW_FX if a.effects is None else tuple(int(code,16) for code in a.effects.split(','))
            result=prepare(a.source,a.output,effects)
        except ValueError as error:p.error(str(error))
        print(json.dumps({k:result[k] for k in ('binding','probe_symbol_bytes','minimum_schedule_ms','suggested_native_seconds')}))
    else:print(json.dumps({'complete':inspect(a.elf,a.state,a.output)['complete']}))
