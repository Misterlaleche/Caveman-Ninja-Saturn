#!/usr/bin/env python3
"""Validate the bound native F22-missing experiment; one precise failure is required."""
from __future__ import annotations
import argparse
from collections import Counter
import hashlib
import json
import math
from pathlib import Path
import sys
import numpy as np

import probe_failure as probe
from probe_failure import SCHEDULE,ROOT,sha,dump,packed
from validate_cache import master,convert,render,fx_references,locate_fx,score,quiet,read_native
from validate_native import RATE,LIMITS,locate,bind_run
from ima import decode_blocks

def transport(state,fixture,manifest,assets):
    sound=state.get('sound') or {};cache=state.get('fx_cache') or {};disc=state.get('disc') or {};rows=state['rows']
    commands=[c for a in SCHEDULE for c in a['commands']];counts=Counter(commands);command_hash=2166136261
    for c in commands:command_hash=((command_hash^c)*16777619)&0xffffffff
    required={a['filename']:a['sha256'] for a in manifest['assets'] if a['command'] in (4,15,0x38)}
    actual_audio={k:v for k,v in state['disc_inputs'].items() if k.endswith(('.PCM','.WAV'))}
    gates=dict(complete=state['complete'],fixture_profile=fixture.get('profile')=='r06_missing_fx',
        fixture_binding=state['binding']==fixture['binding'],fixture_main=state['diagnostic_main_sha256']==fixture['diagnostic_main_sha256'],
        fixture_generator=fixture['generator_sha256']==sha(probe.__file__),
        fixture_template=fixture['template_sha256']==sha(Path(probe.__file__).with_name('probe_failure_fixture.inc')),
        fixture_schedule=fixture['schedule']==SCHEDULE,expected_omission=fixture['expected_missing_filename']=='F22.PCM',
        manifest=state['manifest_sha256']==sha(assets/'manifest.json'),disc_exactly_three_audio_files=actual_audio==required,
        music_buffer=state['music_buffer']==262144,native_runtime=state['runtime']['status']==4 and state['runtime']['error']==0,
        sound_ready=sound.get('enabled')==sound.get('ready')==1,copied_fx=sound.get('resident_bytes')==0,
        exactly_expected_failure=sound.get('error')==0x10022 and sound.get('load_failures')==1 and cache.get('failures')==1,
        no_other_losses=all(sound.get(k)==0 for k in ('unknown','underruns_total','duplicate_batches','unsupported_controls')),
        cache_identity=cache.get('magic')==0x43465843 and cache.get('version')==1 and cache.get('capacity_bytes')==131072,
        cache_primed=cache.get('music_ring_primed')==1 and cache.get('prime_failures')==0,
        cache_failed_load_rolled_back=all(cache.get(k)==0 for k in ('current_bytes','payload_bytes','allocator_bytes','cached_assets')),
        cache_attempts=cache.get('misses')==2 and cache.get('loads')==1 and cache.get('evictions')==1 and cache.get('hits')==0,
        graph_ok=disc.get('reads',0)>0 and disc.get('io_errors')==disc.get('bad_requests')==0,
        dispatch_counts=sound.get('commands')==5 and sound.get('music_starts')==1 and sound.get('effects')==1 and sound.get('controls')==2,
        ordered_commands=sound.get('command_counts')=={'%02x'%c:n for c,n in sorted(counts.items())} and sound.get('command_hash')==command_hash,
        prime_window=state['prime_window']['after_ms']>=state['prime_window']['before_ms'])
    gates['ordered_rows']=len(rows)==len(SCHEDULE) and all(r['step']==i and r['command_count']==len(a['commands']) and r['command_word']==packed(a['commands']) for i,(a,r) in enumerate(zip(SCHEDULE,rows)))
    if gates['ordered_rows']:
        by={a['label']:r for a,r in zip(SCHEDULE,rows)};failed_index=next(i for i,a in enumerate(SCHEDULE) if a['label']=='missing_fx')
        gates['monotonic']=all(b['tick']>a['tick'] and b['before_ms']>=a['after_ms']+action['delay_ms'] and b['after_ms']>=b['before_ms'] for a,b,action in zip(rows,rows[1:],SCHEDULE[1:]))
        gates['rows_expected_failure']=all(r['underruns']==0 and r['failures']==r['cache_failures']==int(i>=failed_index) and r['error']==(0x10022 if i>=failed_index else 0) for i,r in enumerate(rows))
        gates['rows_heap_bound']=all(r['cache_bytes']==r['payload_bytes']+r['allocator_bytes'] and r['cache_bytes']+r['allocator_bytes']<=131072 and r['cache_bytes']<=r['cache_peak']<=131072 for r in rows)
        gates['initial_quiet']=all(by[label]['after_music']==by[label]['after_fx']==0 for label in ('quiet_begin','quiet_end'))
        gates['live_effect_survives_missing_same_mask']=by['missing_fx']['before_fx']==0 and by['missing_fx']['after_fx']==1
        gates['effect_expires_naturally']=by['fx_expired']['after_fx']==0 and by['fx_expired']['after_ms']>=by['missing_fx']['after_ms']+2200
        gates['music_survives_failure']=all(by[label]['after_music']==15 for label in ('music_start','missing_fx','fx_expired','music_alive'))
        gates['graph_continues']=by['music_alive']['graph_reads']>by['missing_fx']['graph_reads'] and by['music_alive']['graph_sectors']>by['missing_fx']['graph_sectors']
        gates['final_off']=by['done']['after_music']==by['done']['after_fx']==0
    return gates

def analyze(args):
    state=json.loads(args.state_json.read_text());fixture=json.loads(args.fixture.read_text())
    manifest=json.loads((args.assets/'manifest.json').read_text());assets={a['command']:a for a in manifest['assets']}
    identity=bind_run(args.run,args.wav,state);plan=json.loads((args.run/'plan.json').read_text())
    if plan.get('require_fx_cache') or plan.get('require_clean_audio'):raise ValueError('Expected-failure run must use its own audio gate')
    gates=transport(state,fixture,manifest,args.assets)
    if not gates['ordered_rows']:raise ValueError('Incomplete or different failure schedule')
    rows={a['label']:r for a,r in zip(SCHEDULE,state['rows'])};native=read_native(args.wav)
    music=assets[15];path=args.assets/'disc'/music['filename'];raw=path.read_bytes()
    if sha(path)!=music['sha256']:raise ValueError('Music payload differs')
    decoded=decode_blocks(raw[60:],music['block_align']);original=convert(master(music),22050)
    if hashlib.sha256(decoded.tobytes()).hexdigest()!=music['decoded_pcm16le_sha256'] or hashlib.sha256(original.astype('<i2').tobytes()).hexdigest()!=music['source_pcm16le_sha256']:raise ValueError('Music reference differs')
    original=np.pad(original,(0,len(decoded)-len(original)),mode='edge')
    refs={k:render(x,22050) for k,x in (('source',original),('decoded',decoded))}
    anchor,phases=locate(native,refs['decoded'],0,len(native)-RATE)
    origin=anchor-rows['music_start']['after_ms']*RATE/1000;at=lambda ms:round(origin+ms*RATE/1000)
    begin=round(.12*RATE);length=round(1.75*RATE)
    prefix={k:score(native,anchor+begin,x[begin:begin+length],LIMITS[k]) for k,x in refs.items()}
    gain=prefix['decoded'].get('fitted_gain',0)
    # The music gain and one clock anchor are fixed before the failing batch.
    # Subtract that independently decoded stream to observe the complete live FX.
    residual=native.copy();end=min(len(native),anchor+len(refs['decoded']))
    if anchor>=0:residual[anchor:end]-=refs['decoded'][:end-anchor]*gain
    fx,meta=fx_references(assets[0x38],args.assets);predicted=at(rows['missing_fx']['after_ms'])
    fx_start,fx_anchor=locate_fx(residual,fx['decoded'],predicted-RATE//2,predicted+RATE//2)
    total=meta['complete_native_frames']
    effect=dict(**meta,anchor_native_sample=fx_start,anchor_correlation=fx_anchor,
        predicted_native_sample=predicted,music_subtraction_gain=gain,
        full_waveform={k:score(residual,fx_start,x[:total],LIMITS[k]) for k,x in fx.items()})
    windows=[]
    first=math.ceil((rows['fx_expired']['after_ms']-rows['music_start']['after_ms'])/1000)+1
    last=math.floor((rows['music_alive']['before_ms']-rows['music_start']['after_ms'])/1000)
    for second in range(first,last):
        pos=second*RATE;windows.append(dict(second=second,**{k:score(native,anchor+pos,x[pos:pos+RATE],LIMITS[k]) for k,x in refs.items()}))
    prime=state['prime_window']
    silence=dict(priming=quiet(native,at(prime['before_ms'])-RATE//20,at(prime['after_ms'])+RATE//10),
        initial_quiet=quiet(native,at(rows['quiet_begin']['after_ms'])+RATE//10,at(rows['quiet_end']['before_ms'])-RATE//10),
        after_stop=quiet(native,at(rows['music_stop']['after_ms'])+RATE//5,at(rows['music_stop']['after_ms'])+3*RATE//5))
    passed=all(gates.values()) and all(x['passed'] for x in prefix.values()) and len(windows)>=2 and all(w[k]['passed'] for w in windows for k in LIMITS) and all(x['passed'] for x in effect['full_waveform'].values()) and all(x['passed'] for x in silence.values())
    if sha(args.wav)!=identity['wav_sha256']:raise ValueError('WAV changed during validation')
    report=dict(passed=passed,scope='Intentional F22 CD absence; F38 survives and M0F/GRAPH continue',
        run_identity=identity,validator_sha256=sha(__file__),generator_sha256=sha(probe.__file__),
        fixture_sha256=sha(args.fixture),state_json_sha256=sha(args.state_json),manifest_sha256=sha(args.assets/'manifest.json'),
        sample_rate=RATE,bandlimit_hz=3500,limits=LIMITS,time_stretch_fitted=False,transport=gates,
        music_anchor_native_sample=anchor,music_phase_candidates=phases,music_prefix=prefix,
        music_after_failure=windows,effect=effect,silence=silence)
    dump(args.output,report);print(json.dumps(dict(passed=passed,failed_transport=[k for k,v in gates.items() if not v])))
    return passed

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    for key in ('run','state-json','fixture','assets','wav','output'):parser.add_argument('--'+key,type=Path,required=True)
    sys.exit(0 if analyze(parser.parse_args()) else 1)
