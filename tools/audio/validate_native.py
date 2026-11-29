#!/usr/bin/env python3
"""Enforce fixed-clock waveform and transport gates on a finalized Saturn recording."""
import argparse
import hashlib
import json
import math
from pathlib import Path
import sys
import wave

import numpy as np
from scipy.signal import correlate, firwin, oaconvolve, resample_poly

from ima import decode_blocks
from probe_native import FX, MUSIC, SCHEDULE, dump, sha
from run_mednafen import disc_identity, verify_build_identity

RATE=44100
# A common 3.5 kHz low pass rejects SCSP interpolation differences. All timing
# comparisons retain the native 44.1 kHz sample grid; no time scaling is fitted.
LOWPASS=firwin(65,3500,fs=RATE).astype(np.float32)
LIMITS={'source':.990,'decoded':.995}


def band(samples):
    return oaconvolve(samples.astype(np.float32),LOWPASS,mode='same')


def score_window(native,at,reference,threshold):
    target=native[at:at+len(reference)]
    if at<0 or len(target)!=len(reference):
        return {'passed':False,'reason':'incomplete window','start':int(at)}
    # Float64 accumulation avoids loss for quiet tails and highly correlated segments.
    a=target.astype(float); b=reference.astype(float)
    a-=a.mean();b-=b.mean()
    aa=float(a@a);bb=float(b@b);ab=float(a@b)
    corr=ab/math.sqrt(aa*bb) if aa and bb else 0.
    return {'passed':corr>=threshold,'start':int(at),'samples':len(b),
            'correlation':corr,'threshold':threshold,'fitted_gain':ab/bb if bb else 0.,
            'reference_rms':math.sqrt(bb/len(b)),'native_rms':math.sqrt(aa/len(a))}


def locate(native,ref,lo,hi):
    """Locate the .24–1.04s decoded anchor, then lock one offset for both sources."""
    begin=round(.24*RATE)
    length=round(.80*RATE)
    template=ref[begin:begin+length]
    lo=max(0,int(lo));hi=min(len(native)-begin-length,int(hi))
    if hi<lo:raise ValueError('Recording ends before anchor interval')
    # The eight phases cover every integer output-sample alignment. Report all
    # eight best offsets. Only this initial anchor is allowed to fit time.
    scores=[]
    for phase in range(8):
        start=lo+begin+phase
        series=native[start:hi+begin+length:8].astype(np.float64)
        t=template[::8].astype(np.float64);t-=t.mean()
        if len(series)<len(t):continue
        cross=correlate(series,t,mode='valid',method='fft')
        c=np.r_[0,np.cumsum(series)];q=np.r_[0,np.cumsum(series*series)]
        n=len(t)
        energy=q[n:]-q[:-n]-(c[n:]-c[:-n])**2/n
        values=cross/np.sqrt(np.maximum(energy,1)*float(t@t))
        i=int(np.argmax(values));at=lo+phase+i*8
        # Use the full-rate score to choose between decimation phases.
        s=score_window(native,at+begin,template,LIMITS['decoded'])
        scores.append({'phase':phase,'cue_start':at,'anchor':s})
    if not scores:raise ValueError('No anchor fits the recording')
    best=max(scores,key=lambda p:p['anchor']['correlation'])
    return best['cue_start'],scores


def read_native(path):
    # Read one finalized stereo recording incrementally; retain a filtered mono array.
    with wave.open(str(path),'rb') as w:
        if (w.getnchannels(),w.getsampwidth(),w.getframerate())!=(2,2,RATE):
            raise ValueError('Expected 44.1 kHz stereo PCM16')
        data=np.empty(w.getnframes(),np.float32)
        for i in range(0,len(data),RATE*5):
            n=min(len(data)-i,RATE*5)
            block=np.frombuffer(w.readframes(n),'<i2').reshape(-1,2)
            if len(block)!=n:raise ValueError('Incomplete native WAV')
            data[i:i+n]=block.mean(axis=1)
    return band(data)


def references(asset,assets,r04,oracle):
    path=assets/'disc'/asset['filename']
    if sha(path)!=asset['sha256']:raise ValueError('Shipping asset hash differs')
    raw=path.read_bytes()
    decoded=decode_blocks(raw[60:],asset['block_align'])
    decoded_sha=hashlib.sha256(decoded.tobytes()).hexdigest()
    if decoded_sha!=oracle['decoded_sha256'] or decoded_sha!=asset['decoded_pcm16le_sha256']:
        raise ValueError('SDK-reviewed decoded hash differs')
    source_path=r04/'disc'/asset['filename']
    with wave.open(str(source_path),'rb') as w:
        if (w.getnchannels(),w.getsampwidth(),w.getframerate(),w.getnframes())!=(1,2,22050,asset['frames']):
            raise ValueError('Wrong independent R04 capture format')
        source_bytes=w.readframes(w.getnframes())
    source_sha=hashlib.sha256(source_bytes).hexdigest()
    if source_sha!=asset['source_pcm16le_sha256']:raise ValueError('R04 original-source hash differs')
    source=np.frombuffer(source_bytes,'<i2')
    # Pad the independent source by the exact number of represented endpoint
    # samples. Explicitly repeat the excerpt so filters span the real loop join.
    join=asset['command']==15
    def render(pcm):
        if join:pcm=np.r_[pcm,pcm[:4*22050]]
        return band(resample_poly(pcm.astype(np.float32),2,1))
    return {'source':render(np.pad(source,(0,len(decoded)-len(source)),mode='edge')),
            'decoded':render(decoded)},len(decoded)*2,{'r04_pcm_sha256':source_sha,'sdk_decoded_sha256':decoded_sha}


def window(ref,native,anchor,label,start,length):
    return {'label':label,'source_offset':int(start),
            **{k:score_window(native,anchor+start,x[start:start+length],LIMITS[k]) for k,x in ref.items()}}


def silence(native,start,length,ceiling=3):
    data=native[start:start+length].astype(float)
    rms=math.sqrt(float(data@data)/len(data)) if len(data)==length and start>=0 else None
    return {'start':int(start),'samples':length,'native_rms':rms,'ceiling':ceiling,
            'passed':rms is not None and rms<=ceiling}


def validate_transport(state,fixture,manifest,assets):
    rows=state['rows'];sound=state['sound'];disc=state['disc']
    gates={'complete':state['complete'],'fixture_binding':state['binding']==fixture['binding'],
        'fixture_main':state['diagnostic_main_sha256']==fixture['diagnostic_main_sha256'],
        'manifest':state['manifest_sha256']==sha(assets/'manifest.json'),
        'cue_files':all(state['disc_inputs'].get(a['filename'])==a['sha256'] for a in manifest['assets']),
        'buffer':state['music_buffer']==262144,'ordered_commands':[r['command'] for r in rows]==[c for c,_ in SCHEDULE],
        'manifest_schedule':fixture['schedule']==[list(s) for s in SCHEDULE],
        'native_runtime':state['runtime']['status']==4 and state['runtime']['error']==0,
        'lossless_transport':all(sound[k]==0 for k in ('error','load_failures','unknown','underruns_total','duplicate_batches','unsupported_controls')),
        'sound_ready':sound['enabled']==sound['ready']==1,
        'graph_ok':disc['reads']>0 and disc['io_errors']==disc['bad_requests']==0,
        'dispatch_counts':sound['music_starts']==len(MUSIC) and sound['effects']==len(FX) and sound['controls']==2}
    if gates['ordered_commands']:
        gates['all_records_clean']=all(r['underruns']==r['failures']==0 for r in rows)
        gates['monotonic']=all(b['tick']>a['tick'] and b['before_ms']>=a['after_ms']+delay and b['after_ms']>=b['before_ms']
            for a,b,(_,delay) in zip(rows,rows[1:],SCHEDULE[1:]))
        for i,c in enumerate(MUSIC):
            r=rows[i];prev=MUSIC[i-1] if i else 0
            gates[f'{c:02X}_start']=r['after_music']==c
            gates[f'{c:02X}_prior']=r['before_music']==(0 if prev in (10,11) else prev)
        off=rows[len(MUSIC)]
        gates['active_loop_stop']=off['command']==3 and off['before_music']==15 and off['after_music']==0
        gates['stream_and_graph_concurrent']=off['graph_reads']>rows[len(MUSIC)-1]['graph_reads'] and off['graph_sectors']>rows[len(MUSIC)-1]['graph_sectors']
        gates['all_fx_dispatch']=all(r['after_music']==0 and r['after_fx']>0 for r in rows[len(MUSIC)+1:-2])
        gates['final_all_off']=rows[-2]['after_music']==rows[-2]['after_fx']==rows[-1]['after_fx']==0
    return gates


def bind_run(run,wav,state):
    """Bind bytes, paths and finalized launcher status before scoring samples."""
    run=Path(run).resolve()
    plan_file=run/'plan.json'
    report_file=run/'report.json'
    plan=json.loads(plan_file.read_text())
    report=json.loads(report_file.read_text())
    if (report['exit_code']!=0 or report['acceptance']['passed'] is not True or
        report['disc_inputs_unchanged'] is not True or plan['build_receipt_identity_verified'] is not True):
        raise ValueError('Diagnostic run must finish cleanly with accepted, unchanged launch inputs')
    if Path(plan['audio_recording']).resolve()!=wav.resolve() or wav.resolve()!=(run/'native/output.wav').resolve():
        raise ValueError('WAV differs from this run recording path')
    latest=report['latest']
    checkpoint=Path(latest['file']).resolve()
    expected_checkpoint=run/'checkpoints'/f"{report['observations']-1:03d}.mc0"
    if checkpoint!=expected_checkpoint.resolve() or latest['native_state_retained'] is not True:
        raise ValueError('Final checkpoint path does not match this run')
    checkpoint_hash=sha(checkpoint)
    if checkpoint_hash!=latest['state_sha256'] or checkpoint_hash!=state['state_sha256']:
        raise ValueError('Final checkpoint differs from launcher or diagnostic state')
    elf=Path(plan['elf_path'])
    identity=disc_identity(plan['cue_path'],elf)
    for key,value in identity.items():
        if value!=plan[key]:raise ValueError('Launched '+key.upper()+' differs from actual file')
    if state['elf_sha256']!=identity['elf_sha256'] or not verify_build_identity(identity,elf):
        raise ValueError('Inspected ELF or its build receipt differs from launched ELF')
    receipt_path=elf.parent/'build_receipt.json'
    receipt=json.loads(receipt_path.read_text())
    inputs=receipt['application_inputs_sha256']
    if (receipt['status']!='compiled_and_disc_verified' or receipt['disc_inputs_sha256']!=state['disc_inputs'] or
        inputs['data/audio/manifest.json']!=state['manifest_sha256'] or
        inputs['src/main.c']!=state['diagnostic_main_sha256']):
        raise ValueError('Inspected input hashes differ from verified build receipt')
    return {**identity,'plan_sha256':sha(plan_file),'report_sha256':sha(report_file),
            'checkpoint_path':str(checkpoint),'checkpoint_sha256':checkpoint_hash,
            'build_receipt_sha256':sha(receipt_path),'wav_path':str(wav.resolve()),'wav_sha256':sha(wav)}


def analyze(args):
    diagnostic=args.state_json is not None
    if diagnostic and args.run is None:raise ValueError('--state-json requires --run')
    if diagnostic and args.fixture is None:raise ValueError('--state-json requires --fixture')
    if not diagnostic and (args.run or args.fixture):raise ValueError('--run and --fixture require --state-json')
    manifest=json.loads((args.assets/'manifest.json').read_text())
    assets={a['command']:a for a in manifest['assets']}
    oracle={int(a['cue'][1:],16):a for a in json.loads(args.oracle.read_text())}
    state=json.loads(args.state_json.read_text()) if args.state_json else None
    if diagnostic and not isinstance(state,dict):raise ValueError('Expected a diagnostic state object')
    binding=bind_run(args.run,args.wav,state) if state is not None else None
    native=read_native(args.wav)
    transport=validate_transport(state,json.loads(args.fixture.read_text()),manifest,args.assets) if state else {}
    cues=MUSIC if state else tuple(int(s,16) for s in args.prefix_commands.split(','))
    checks=[];previous=None;previous_time=None
    for i,code in enumerate(cues):
        asset=assets[code]
        ref,total,hashes=references(asset,args.assets,args.r04,oracle[code])
        if state and previous is not None:
            event=state['rows'][i]
            # The instant of key-on is near the preceding public play call's
            # return. Bound the search by Jo tick timestamps and two seconds
            # of slack, never by fitting offset at each waveform checkpoint.
            predicted=previous+(event['after_ms']-previous_time)*RATE/1000
            lo=predicted-2*RATE;hi=predicted+2*RATE
        else:lo=0;hi=len(native)-RATE
        start,phases=locate(native,ref['decoded'],lo,hi)
        item={'command':f'{code:02X}',**hashes,'anchor_native_sample':start,'anchor_search_samples':[int(lo),int(hi)],
              'phase_candidates':phases,'windows':[],'silences':[]}
        material=[('prefix',round(.12*RATE),round(1.75*RATE))]
        if state:
            material.append(('post-prefix',2*RATE,RATE))
            if code in (10,11):
                # The source ends in a 100ms retained silent tail. A dedicated
                # late window tests the final audible decay at its true position.
                material.append(('last-audible-second',total-round(1.1*RATE),RATE))
                # Last sustained quiet decay before original quantization noise:
                # measured RMS in these intervals is over 10 LSBs.
                tail_start=total-round((.75 if code==10 else .48)*RATE)
                material.append(('late-decay',tail_start,round(.20*RATE)))
                item['silences'].append(silence(native,start+total+round(.25*RATE),RATE))
            if code==15:
                for second in range(total//RATE):
                    material.append((f'elapsed-{second}s',second*RATE,RATE))
                material.extend([('cross-excerpt-wrap',total-RATE,2*RATE),('post-wrap',total+2*RATE,RATE)])
                stop=state['rows'][len(MUSIC)]
                stop_sample=start+round((stop['after_ms']-state['rows'][i]['after_ms'])*RATE/1000)
                item['silences'].append(silence(native,stop_sample+round(.4*RATE),round(.8*RATE)))
            previous=start;previous_time=state['rows'][i]['after_ms']
        for label,pos,n in material:item['windows'].append(window(ref,native,start,label,pos,n))
        if state and code in (10,11):
            # The very end reaches the mixer quantization floor. Check every
            # 100 ms of the final second at the already established gain,
            # without re-fitting position or gain to the quiet material.
            item['tail_bins']=[]
            for pos in range(total-RATE,total,RATE//10):
                rec=native[start+pos:start+pos+RATE//10].astype(float)
                entry={'source_offset':pos}
                for kind,pcm in ref.items():
                    predicted=pcm[pos:pos+RATE//10]*item['windows'][0][kind]['fitted_gain']
                    rms=float(np.sqrt(np.mean(predicted**2)))
                    limit=max(2.5,.12*rms)
                    error=float(np.sqrt(np.mean((rec-predicted)**2))) if len(rec)==len(predicted) else None
                    entry[kind]={'expected_rms':rms,'residual_rms':error,'limit':limit,
                                 'passed':error is not None and error<=limit}
                item['tail_bins'].append(entry)
        item['passed']=all(b[k]['passed'] for b in item.get('tail_bins',[]) for k in LIMITS) and all(w[k]['passed'] for w in item['windows'] for k in LIMITS) and all(s['passed'] for s in item['silences'])
        checks.append(item)
    passed=all(transport.values()) and all(c['passed'] for c in checks)
    wav_hash=sha(args.wav)
    if binding and wav_hash!=binding['wav_sha256']:raise ValueError('WAV changed during validation')
    dump(args.output,{'run_identity':binding,'passed':passed,'scope':'isolated command diagnostic' if state else 'prefix-only on finalized recording',
        'wav_sha256':wav_hash,'manifest_sha256':sha(args.assets/'manifest.json'),'oracle_sha256':sha(args.oracle),
        'validator_sha256':sha(__file__),'fixture_sha256':sha(args.fixture) if state else None,
        'state_json_sha256':sha(args.state_json) if state else None,'limits':LIMITS,'sample_rate':RATE,'bandlimit_hz':3500,
        'transport':transport,'cues':checks})
    print(json.dumps({'passed':passed,'failed_transport':[k for k,v in transport.items() if not v],
           'cues':{c['command']:c['passed'] for c in checks}}))
    return passed

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    for name in ('wav','assets','r04','oracle','output'):
        p.add_argument('--'+name,required=True,type=Path)
    p.add_argument('--run',type=Path,help='Finalized launcher directory; required for a diagnostic verdict')
    p.add_argument('--state-json',type=Path)
    p.add_argument('--fixture',type=Path)
    p.add_argument('--prefix-commands',default='04,05',help='Only for a separate, prefix-only gameplay recording')
    sys.exit(0 if analyze(p.parse_args()) else 1)
