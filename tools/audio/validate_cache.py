#!/usr/bin/env python3
"""Bind a native run and verify full FX tails, silent priming and music wrap.

All comparisons stay on the recording's 44.1 kHz sample grid. No fitted time
stretch is allowed. The one nonstandard new rate (32 kHz) uses the fixed SCSP
pitch quantization defined by the pinned SDK, never a rate fitted to the WAV.
An explicit --payload-music-only run verifies preserved music and the coin
clock anchor against their pinned shipping payloads. Every selected isolated
effect still requires its original-driver master as well as its shipping PCM.
"""
from __future__ import annotations
import argparse
from collections import Counter
import hashlib
import io
import json
import math
from pathlib import Path
import sys
import tempfile
import wave
import zipfile
import numpy as np
from scipy.signal import correlate,find_peaks

import probe_cache
from probe_cache import schedule,packed,sha,dump,NEW_FX,ROOT
from extend_assets import convert,ARCHIVE_HASH
from ima import decode_blocks
from validate_native import RATE,LIMITS,LOWPASS,band,score_window,silence,locate,bind_run

def verify_fixture(fixture,source):
    """Regenerate the complete fixture from the chosen normal application tree."""
    with tempfile.TemporaryDirectory(prefix='cn_cache_fixture_check_') as temp:
        expected=probe_cache.prepare(Path(source),Path(temp)/'source',
                                     effects=fixture.get('effects',NEW_FX))
    if fixture!=expected:
        raise ValueError('Fixture differs from independently regenerated source and schedule')
    return expected

def verify_evidence(run,wav,state,fixture,source):
    """Bind descriptions to current sources and telemetry to actual native bytes."""
    expected=verify_fixture(fixture,source)
    identity=bind_run(run,wav,state)
    elf=Path(identity['elf_path'])
    receipt=json.loads((elf.parent/'build_receipt.json').read_text())
    # Match the builder's complete application inventory, including its three
    # copied build tools. The noncompiled core LICENSE remains fixture-bound.
    compiled={name:digest for name,digest in expected['original_inputs'].items()
              if Path(name).suffix in ('.c','.h','.inc','.py') or
              name=='data/audio/manifest.json'}
    compiled['src/main.c']=expected['diagnostic_main_sha256']
    if (receipt['application_inputs_sha256']!=compiled or
            receipt.get('application_inputs_unchanged') is not True):
        raise ValueError('Native build application sources differ from regenerated fixture')
    with tempfile.TemporaryDirectory(prefix='cn_cache_state_check_') as temp:
        extracted=probe_cache.inspect(elf,Path(identity['checkpoint_path']),Path(temp)/'state.json')
    if extracted!=state:
        raise ValueError('Supplied state telemetry differs from native checkpoint extraction')
    return dict(**identity,fixture_regenerated=True,application_inputs_verified=True,
                native_state_reextracted=True,source_path=str(Path(source).resolve()))

def read_native(path,chunk_frames=4*RATE):
    """The same symmetric 65-tap FIR, with only a bounded input/FFT workspace."""
    if chunk_frames<1 or len(LOWPASS)%2!=1:raise ValueError('Invalid FIR chunk configuration')
    halo=(len(LOWPASS)-1)//2
    with wave.open(str(path),'rb') as w:
        if (w.getnchannels(),w.getsampwidth(),w.getframerate())!=(2,2,RATE):
            raise ValueError('Expected 44.1 kHz stereo PCM16')
        total=w.getnframes();result=np.empty(total,np.float32)
        for pos in range(0,total,chunk_frames):
            count=min(chunk_frames,total-pos);first=max(0,pos-halo);last=min(total,pos+count+halo)
            w.setpos(first);stereo=np.frombuffer(w.readframes(last-first),'<i2').reshape(-1,2)
            if len(stereo)!=last-first:raise ValueError('Incomplete native WAV')
            filtered=band(stereo.mean(axis=1).astype(np.float32))
            result[pos:pos+count]=filtered[pos-first:pos-first+count]
    return result

def transport(state,fixture,manifest,assets):
    rows=state['rows'];sound=state.get('sound') or {};cache=state.get('fx_cache') or {};disc=state.get('disc') or {}
    effects=probe_cache.effect_targets(manifest,fixture.get('effects',NEW_FX))
    actions=schedule(manifest,effects);commands=[c for a in actions for c in a['commands']]
    counts=Counter(commands);command_hash=2166136261
    for c in commands:command_hash=((command_hash^c)*16777619)&0xffffffff
    profile='r06_pcm_cache' if effects==NEW_FX else 'pcm_cache_targets_v1'
    gates=dict(complete=state['complete'],fixture_profile=fixture.get('profile')==profile,
        fixture_binding=state['binding']==fixture['binding'],
        fixture_main=state['diagnostic_main_sha256']==fixture['diagnostic_main_sha256'],
        fixture_generator=fixture['generator_sha256']==sha(probe_cache.__file__),
        fixture_template=fixture['template_sha256']==sha(Path(probe_cache.__file__).with_name('probe_cache_fixture.inc')),
        fixture_schedule=fixture['schedule']==actions,
        manifest=state['manifest_sha256']==sha(assets/'manifest.json'),
        all_disc_assets=all(state['disc_inputs'].get(a['filename'])==a['sha256'] for a in manifest['assets']),
        music_buffer=state['music_buffer']==262144,
        native_runtime=state['runtime']['status']==4 and state['runtime']['error']==0,
        no_transport_losses=all(sound.get(k)==0 for k in ('error','load_failures','unknown','underruns_total','duplicate_batches','unsupported_controls')),
        sound_ready=sound.get('enabled')==sound.get('ready')==1,
        copied_fx=sound.get('resident_bytes')==0,
        cache_identity=cache.get('magic')==0x43465843 and cache.get('version')==1,
        cache_capacity=cache.get('capacity_bytes')==131072,
        cache_primed=cache.get('music_ring_primed')==1 and cache.get('prime_failures')==0,
        cache_no_failures=cache.get('failures')==0,
        cache_reuse=cache.get('hits',0)>0 and cache.get('evictions',0)>0 and cache.get('loads',0)>=len(effects),
        graph_ok=disc.get('reads',0)>0 and disc.get('io_errors')==disc.get('bad_requests')==0,
        command_counts=sound.get('command_counts')=={'%02x'%c:n for c,n in sorted(counts.items())},
        command_hash=sound.get('command_hash')==command_hash,
        dispatch_counts=sound.get('commands')==len(commands) and sound.get('music_starts')==1 and
            sound.get('effects')==sum(0x12<=c<0x7c for c in commands) and sound.get('controls')==2,
        prime_window=state['prime_window']['after_ms']>=state['prime_window']['before_ms'])
    gates['cache_accounting']=(cache.get('current_bytes',-1)==cache.get('payload_bytes',-2)+cache.get('allocator_bytes',-2) and
        cache.get('allocator_bytes',-1)==8*cache.get('cached_assets',-2) and
        0<=cache.get('current_bytes',-1)<=cache.get('peak_bytes',-1)<=131072 and
        cache.get('current_bytes',131073)+cache.get('allocator_bytes',0)<=131072)
    gates['ordered_rows']=len(rows)==len(actions) and all(
        r['step']==i and r['command_count']==len(a['commands']) and r['command_word']==packed(a['commands'])
        for i,(r,a) in enumerate(zip(rows,actions)))
    if gates['ordered_rows']:
        by={a['label']:r for a,r in zip(actions,rows)}
        gates['monotonic']=all(b['tick']>a['tick'] and b['before_ms']>=a['after_ms']+step['delay_ms'] and b['after_ms']>=b['before_ms']
            for a,b,step in zip(rows,rows[1:],actions[1:]))
        gates['rows_clean']=all(r['underruns']==r['failures']==r['cache_failures']==0 and
            r['after_fx']<=4 and r['cache_bytes']<=r['cache_peak']<=131072 for r in rows)
        gates['initial_quiet']=all(by[label]['after_music']==by[label]['after_fx']==0 for label in ('quiet_begin','quiet_end'))
        gates['pre_music_fx']=by['pre_music_fx']['before_music']==by['pre_music_fx']['after_music']==0 and by['pre_music_fx']['after_fx']==1
        gates['all_22_isolated' if effects==NEW_FX else 'all_targets_isolated']=all(
            by['isolated_%02X'%c]['after_music']==0 and by['isolated_%02X'%c]['after_fx']==1 for c in effects)
        gates['warm_hits']=by['hit_repeat_again']['cache_hits']>=by['hit_first']['cache_hits']+2
        gates['overlap_transport']=by['overlap']['after_music']==15 and by['overlap']['after_fx']==3
        if effects!=NEW_FX:
            row=by['churn_catalogue_boundary']
            gates['catalogue_boundary']=row['after_music']==15 and row['after_fx']==3
        gates['music_wrap_elapsed']=by['music_wrap_observe']['after_ms']-by['music_start']['after_ms']>=65000
        gates['music_survives_churn']=all(by[label]['after_music']==15 for label in
            ('music_start','overlap','churn_a','churn_b','churn_slack_boundary','churn_c','music_wrap_observe'))
        gates['graph_and_music']=by['music_wrap_observe']['graph_reads']>by['music_start']['graph_reads'] and by['music_wrap_observe']['graph_sectors']>by['music_start']['graph_sectors']
        gates['final_off']=by['done']['after_music']==by['done']['after_fx']==0
    return gates

def master(asset):
    if 'source_archive' in asset:
        archive=ROOT/asset['source_archive']
        allowed={"evidence/r06/audio/original_driver_captures.zip":ARCHIVE_HASH}
        if asset['source_archive']=='evidence/r08/audio/original_driver_captures.zip':
            from phase_assets import INDEX_PATH
            allowed[asset['source_archive']]=json.loads(INDEX_PATH.read_text())['archive_sha256']
        if sha(archive)!=asset['source_archive_sha256'] or asset['source_archive_sha256']!=allowed.get(asset['source_archive']):
            raise ValueError('Original-driver capture archive differs')
        with zipfile.ZipFile(archive) as z:raw=z.read(asset['source_member'])
    else:raw=(ROOT/asset['source']).read_bytes()
    if hashlib.sha256(raw).hexdigest()!=asset['source_sha256']:raise ValueError('Original master hash differs')
    with wave.open(io.BytesIO(raw),'rb') as w:
        if (w.getframerate(),w.getnchannels(),w.getsampwidth())!=(44100,2,2):raise ValueError('Original master format differs')
        stereo=np.frombuffer(w.readframes(w.getnframes()),'<i2').reshape(-1,2)
    if not np.array_equal(stereo[:,0],stereo[:,1]):raise ValueError('Original mono mix differs')
    return stereo[asset['capture_start_sample']:asset.get('master_end_sample'),0]

def scsp_rate(rate):
    # Independent arithmetic evaluation of the pinned SDK's integer pitch
    # calculation (octave/FNS), not a rate estimated from recorded samples.
    base=44100;octave=0
    while rate<base and octave>-8:base>>=1;octave-=1
    while rate>=base*2 and octave<7:base<<=1;octave+=1
    fns=min(1023,(rate-base)*1024//base)
    return 44100*(2.0**octave)*(1+fns/1024),dict(octave=octave,fns=fns)

def render(pcm,effective_rate):
    length=math.ceil(len(pcm)*RATE/effective_rate)
    positions=np.arange(length,dtype=np.float64)*effective_rate/RATE
    return band(np.interp(positions,np.arange(len(pcm)),pcm).astype(np.float32))

def fx_references(asset,assets,payload_only=False):
    path=assets/'disc'/asset['filename']
    if sha(path)!=asset['sha256']:raise ValueError('Shipping FX hash differs')
    raw=path.read_bytes()
    if (type(asset['bits']) is not int or asset['bits'] not in (8,16) or
            type(asset['frames']) is not int or asset['frames']<=0 or
            type(asset['rate']) is not int or asset['rate']<=0 or
            len(raw)!=asset['bytes'] or len(raw)*8!=asset['frames']*asset['bits']):
        raise ValueError('Shipping FX byte length/frame metadata differs')
    if not math.isclose(asset['duration'],asset['frames']/asset['rate'],rel_tol=1e-12,abs_tol=1e-12):
        raise ValueError('Shipping FX duration differs from its complete frame count')
    decoded=np.frombuffer(raw,np.int8 if asset['bits']==8 else '>i2').astype(np.float32)
    if asset['bits']==8:decoded*=256
    effective,pitch=scsp_rate(asset['rate'])
    refs=dict(decoded=render(decoded,effective));source=None
    if not payload_only:
        source=master(asset)
        expected_frames=(len(source)*asset['rate']+RATE-1)//RATE
        if len(decoded)!=expected_frames:
            raise ValueError('Shipping FX frame count differs from complete original duration')
        refs['source']=render(source,RATE*effective/asset['rate'])
    return refs,dict(source_sha256=None if source is None else asset['source_sha256'],
        references_verified=list(refs),payload_sha256=asset['sha256'],
        declared_rate=asset['rate'],effective_scsp_rate=effective,pitch=pitch,
        source_frames=None if source is None else len(source),
        payload_frames=len(decoded),complete_native_frames=max(map(len,refs.values())),
        reference_native_frames={kind:len(ref) for kind,ref in refs.items()})

def music_pcm(asset,assets,payload_only=False):
    """Return only references actually verified; never silently drop a master."""
    path=assets/'disc'/asset['filename'];raw=path.read_bytes()
    if sha(path)!=asset['sha256']:raise ValueError('Music payload hash differs')
    decoded=decode_blocks(raw[60:],asset['block_align'])
    if hashlib.sha256(decoded.tobytes()).hexdigest()!=asset['decoded_pcm16le_sha256']:
        raise ValueError('IMA decoded hash differs')
    refs=dict(decoded=decoded)
    if not payload_only:
        original=convert(master(asset),22050)
        if hashlib.sha256(original.astype('<i2').tobytes()).hexdigest()!=asset['source_pcm16le_sha256']:
            raise ValueError('Independent original music PCM differs')
        refs['source']=np.pad(original,(0,len(decoded)-len(original)),mode='edge')
    return refs,dict(references_verified=list(refs),payload_sha256=asset['sha256'],
        decoded_pcm16le_sha256=asset['decoded_pcm16le_sha256'],
        source_pcm16le_sha256=None if payload_only else asset['source_pcm16le_sha256'])

def locate_fx(native,reference,lo,hi,earliest=False,chunk_samples=4*RATE):
    n=len(reference);lo=max(0,int(lo));hi=min(len(native)-n,int(hi))
    if hi<lo:raise ValueError('No complete FX window in recording')
    if chunk_samples<1:raise ValueError('Expected a positive correlation chunk size')
    target=reference.astype(np.float64);target-=target.mean();target_energy=float(target@target)
    # Keep one scalar score per candidate, so global argmax and SciPy's peak
    # distance/tie handling remain unchanged. Only the much larger FFT and
    # cumulative-sum workspaces are windowed, with n-1 input overlap.
    scores=np.empty(hi-lo+1,np.float64)
    for pos in range(0,len(scores),chunk_samples):
        count=min(chunk_samples,len(scores)-pos)
        series=native[lo+pos:lo+pos+count+n-1].astype(np.float64)
        sums=np.r_[0,np.cumsum(series)];squares=np.r_[0,np.cumsum(series*series)]
        energy=squares[n:]-squares[:-n]-(sums[n:]-sums[:-n])**2/n
        scores[pos:pos+count]=correlate(series,target,mode='valid',method='fft')/np.sqrt(np.maximum(energy,1)*target_energy)
    index=int(np.argmax(scores))
    if earliest:
        peaks,_=find_peaks(scores,height=LIMITS['decoded'],distance=max(1,RATE//10))
        if len(peaks):index=int(peaks[0])
    return lo+index,float(scores[index])

def score(native,start,ref,threshold):
    out=score_window(native,start,ref,threshold)
    if 'correlation' in out:
        r=out['correlation'];out['residual_snr_db']=-10*math.log10(max(1e-15,1-r*r))
    return out

def quiet(native,start,end):
    start=int(start);end=int(end)
    if start<0 or end>len(native) or end-start<RATE//10:
        return dict(passed=False,start=start,end=end,reason='Incomplete silence interval')
    data=native[start:end].astype(float);bins=[]
    for pos in range(0,len(data),RATE//10):
        part=data[pos:pos+RATE//10]
        if len(part):bins.append(float(np.sqrt(np.mean(part*part))))
    peak=float(np.max(np.abs(data)));maximum=max(bins)
    return dict(passed=maximum<=3 and peak<=16,start=start,end=end,
        maximum_100ms_rms=maximum,maximum_peak=peak,rms_ceiling=3,peak_ceiling=16)

def check_effect(native,asset,refs,meta,predicted):
    effective,pitch=scsp_rate(asset['rate'])
    source_frames=asset['master_end_sample']-asset['capture_start_sample']
    expected_frames=(source_frames*asset['rate']+RATE-1)//RATE
    extents=dict(decoded=math.ceil(asset['frames']*RATE/effective),
                 source=math.ceil(source_frames*RATE/(RATE*effective/asset['rate'])))
    if (asset['frames']!=expected_frames or meta['payload_frames']!=expected_frames or
            meta['source_frames']!=source_frames or meta['declared_rate']!=asset['rate'] or
            meta['effective_scsp_rate']!=effective or meta['pitch']!=pitch or
            set(refs)!=set(extents) or meta.get('reference_native_frames')!=extents or
            any(len(refs[k])!=n for k,n in extents.items()) or
            meta['complete_native_frames']!=max(extents.values())):
        raise ValueError('Full reference lengths/extents differ from original and PCM frame counts')
    start,anchor=locate_fx(native,refs['decoded'],predicted-RATE//2,predicted+RATE//2)
    total=max(extents.values())
    full={kind:score(native,start,ref,LIMITS[kind]) for kind,ref in refs.items()}
    bins=[]
    for pos in range(max(0,min(extents.values())-RATE//3),total,RATE//20):
        entry=dict(source_offset=pos,samples=min(RATE//20,total-pos))
        for kind,reference in refs.items():
            n=min(RATE//20,len(reference)-pos)
            if n<=0:raise ValueError('Reference has an incomplete decay extent')
            record=native[start+pos:start+pos+n].astype(float)
            expected=reference[pos:pos+n]*full[kind].get('fitted_gain',0)
            rms=float(np.sqrt(np.mean(expected**2)));limit=max(3.,.12*rms)
            error=float(np.sqrt(np.mean((record-expected)**2))) if len(record)==len(expected) else None
            entry[kind]=dict(samples=n,reference_rms=rms,residual_rms=error,limit=limit,passed=error is not None and error<=limit)
        bins.append(entry)
    tail_silence=quiet(native,start+total+RATE//10,start+total+RATE//4)
    passed=all(v['passed'] for v in full.values()) and all(b[k]['passed'] for b in bins for k in LIMITS) and tail_silence['passed']
    return dict(command='%02X'%asset['command'],**meta,anchor_native_sample=start,anchor_correlation=anchor,
        predicted_native_sample=predicted,search_radius_samples=RATE//2,full_waveform=full,
        final_decay_bins=bins,following_silence=tail_silence,passed=passed)

def analyze(args):
    state=json.loads(args.state_json.read_text());fixture=json.loads(args.fixture.read_text())
    manifest=json.loads((args.assets/'manifest.json').read_text());by_asset={a['command']:a for a in manifest['assets']}
    identity=verify_evidence(args.run,args.wav,state,fixture,getattr(args,'source',ROOT))
    plan=json.loads((args.run/'plan.json').read_text())
    if not plan.get('require_fx_cache'):raise ValueError('Native run did not require the copied-FX cache gate')
    gates=transport(state,fixture,manifest,args.assets)
    if not gates.get('ordered_rows'):raise ValueError('Cannot score a recording with a different/incomplete schedule')
    actions=fixture['schedule'];rows={a['label']:r for a,r in zip(actions,state['rows'])}
    native=read_native(args.wav)
    payload_music_only=getattr(args,'payload_music_only',False)
    coin,coin_meta=fx_references(by_asset[0x1e],args.assets,payload_only=payload_music_only)
    first,first_correlation=locate_fx(native,coin['decoded'],0,len(native),earliest=True)
    origin=first-rows['pre_music_fx']['after_ms']*RATE/1000
    at=lambda ms:round(origin+ms*RATE/1000)
    prime=state['prime_window']
    silences=dict(priming=quiet(native,at(prime['before_ms'])-RATE//20,at(prime['after_ms'])+RATE//10),
        initial_quiet=quiet(native,at(rows['quiet_begin']['after_ms'])+RATE//10,at(rows['quiet_end']['before_ms'])-RATE//10))
    checks=[]
    for code in probe_cache.effect_targets(manifest,fixture.get('effects',NEW_FX)):
        asset=by_asset[code];event=rows['isolated_%02X'%code]
        refs,meta=fx_references(asset,args.assets);predicted=at(event['after_ms'])
        checks.append(check_effect(native,asset,refs,meta,predicted))

    # M0F is unchanged R05 IMA. Check its complete quiet stretch and one real
    # excerpt boundary using one initial anchor, with no per-window time fit.
    music=by_asset[15]
    pcm_refs,music_meta=music_pcm(music,args.assets,payload_only=payload_music_only)
    refs={kind:render(np.r_[pcm,pcm[:4*22050]],22050) for kind,pcm in pcm_refs.items()}
    predicted=at(rows['music_start']['after_ms'])
    anchor,phases=locate(native,refs['decoded'],predicted-RATE,predicted+RATE)
    total=len(pcm_refs['decoded'])*2
    materials=[('prefix',round(.12*RATE),round(1.75*RATE))]
    quiet_second=math.ceil((rows['churn_c']['after_ms']-rows['music_start']['after_ms'])/1000)+3
    for second in range(quiet_second,total//RATE):materials.append(('elapsed-%ds'%second,second*RATE,RATE))
    materials += [('cross-excerpt-wrap',total-RATE,2*RATE),('post-wrap',total+2*RATE,RATE)]
    windows=[]
    for label,pos,n in materials:
        windows.append(dict(label=label,source_offset=pos,**{k:score(native,anchor+pos,x[pos:pos+n],LIMITS[k]) for k,x in refs.items()}))
    stop_sample=anchor+round((rows['music_stop']['after_ms']-rows['music_start']['after_ms'])*RATE/1000)
    stopped=quiet(native,stop_sample+RATE//5,stop_sample+3*RATE//5)
    music_result=dict(command='0F',anchor_native_sample=anchor,phase_candidates=phases,
        **music_meta,
        excerpt_native_frames=total,quiet_start_second=quiet_second,windows=windows,after_stop=stopped,
        passed=all(w[k]['passed'] for w in windows for k in refs) and stopped['passed'])
    passed=all(gates.values()) and all(q['passed'] for q in silences.values()) and all(c['passed'] for c in checks) and music_result['passed']
    if sha(args.wav)!=identity['wav_sha256']:raise ValueError('WAV changed during validation')
    report=dict(passed=passed,scope='Selected isolated full FX tails, cache/overlap transport and fixed-clock music wrap',
        payload_music_only=payload_music_only,
        reference_scope='All selected FX: original-driver master and decoded PCM. Music/coin anchor: '+
            ('pinned shipping payload only; original music master not revalidated.' if payload_music_only
             else 'original-driver master and decoded payload.'),
        run_identity=identity,validator_sha256=sha(__file__),generator_sha256=sha(probe_cache.__file__),
        fixture_sha256=sha(args.fixture),state_json_sha256=sha(args.state_json),manifest_sha256=sha(args.assets/'manifest.json'),
        sample_rate=RATE,bandlimit_hz=3500,limits=LIMITS,time_stretch_fitted=False,
        first_fx_reference=coin_meta,first_fx_native_sample=first,first_fx_correlation=first_correlation,
        native_minus_jo_clock_samples=origin,transport=gates,priming_and_initial_silence=silences,
        effects=checks,music=music_result,
        overlap_scope='Three active public FX channels and original mask replacement are checked in the bound transport record; no sample-exact mixed-waveform claim is made.')
    dump(args.output,report)
    print(json.dumps(dict(passed=passed,failed_transport=[k for k,v in gates.items() if not v],
        failed_silence=[k for k,v in silences.items() if not v['passed']],
        failed_effects=[c['command'] for c in checks if not c['passed']],music_passed=music_result['passed'])))
    return passed

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    for key in ('run','state-json','fixture','assets','wav','output'):p.add_argument('--'+key,type=Path,required=True)
    p.add_argument('--source',type=Path,default=ROOT,
        help='Normal application source tree to independently regenerate the recorded diagnostic')
    p.add_argument('--payload-music-only',action='store_true',
        help='Verify preserved music and coin anchor against pinned shipping payloads; selected FX still require original masters')
    sys.exit(0 if analyze(p.parse_args()) else 1)
