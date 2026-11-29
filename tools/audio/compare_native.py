#!/usr/bin/env python3
"""Locate original-source audio in a finalized Saturn emulator WAV capture.

Normalized waveform comparison tolerates the SCSP/Mednafen gain and interpolation;
it is stronger evidence than nonzero output or a successful play call. No claim
of bit-identical 44.1 kHz chip emulation is made by this sampled backend.
"""
from __future__ import annotations
import argparse
import hashlib
import json
import math
import struct
import sys
from pathlib import Path
import wave
import numpy as np
from scipy.signal import correlate, find_peaks, resample_poly

ROOT=Path(__file__).resolve().parents[2]
COMPARE_RATE=11025

def sha(path):
    with Path(path).open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()

def read_wav(path):
    with Path(path).open('rb') as src:
        header=src.read(60)
        if len(header)==60 and header[:4]==b'RIFF' and header[20:22]==b'\x11\x00':
            # This module is also loaded by path by standalone analysis scripts.
            sys.path.insert(0,str(Path(__file__).resolve().parent))
            try:
                from ima import decode_blocks
            finally:
                sys.path.pop(0)
            rate=struct.unpack_from('<I',header,24)[0]
            align=struct.unpack_from('<H',header,32)[0]
            raw=decode_blocks(src.read(),align).astype(np.float32).reshape(-1,1)
            return raw,{'rate':rate,'channels':1,'width':2,'frames':len(raw),'seconds':len(raw)/rate}
    with wave.open(str(path),'rb') as w:
        rate=w.getframerate();channels=w.getnchannels();width=w.getsampwidth();frames=w.getnframes()
        if width!=2:raise ValueError('Expected PCM16')
        data=np.frombuffer(w.readframes(frames),'<i2').reshape(-1,channels).astype(np.float32)
    return data,{'rate':rate,'channels':channels,'width':width,'frames':frames,'seconds':frames/rate}

def resample(samples,rate):
    d=math.gcd(rate,COMPARE_RATE)
    return resample_poly(samples,COMPARE_RATE//d,rate//d).astype(np.float32)

def match(native,template):
    template=template-template.mean()
    n=len(template)
    if n>=len(native):raise ValueError('Reference longer than native recording')
    cross=correlate(native,template,mode='valid',method='fft')
    sums=np.concatenate(([0.],np.cumsum(native,dtype=np.float64)))
    squares=np.concatenate(([0.],np.cumsum(native.astype(np.float64)**2)))
    energy=(squares[n:]-squares[:-n])-(sums[n:]-sums[:-n])**2/n
    template_energy=float(np.dot(template,template))
    scores=cross/np.sqrt(np.maximum(energy,1)*template_energy)
    position=int(np.argmax(scores));window=native[position:position+n]
    window=window-window.mean()
    gain=float(np.dot(window,template)/template_energy)
    error=window-gain*template
    snr=10*math.log10(max(1.,float(np.dot(window,window)))/max(1.,float(np.dot(error,error))))
    peaks,_=find_peaks(scores,height=max(0.90,float(scores[position])-0.03),distance=COMPARE_RATE)
    strongest=sorted((int(i) for i in peaks),key=lambda i:float(scores[i]),reverse=True)[:8]
    repeated=[{'start_seconds':i/COMPARE_RATE,'correlation':float(scores[i])} for i in sorted(strongest)]
    return {'matched_start_seconds':position/COMPARE_RATE,'compared_seconds':n/COMPARE_RATE,
            'normalized_correlation':float(scores[position]),'fitted_gain':gain,'residual_snr_db':snr,
            'native_peak_in_match':float(np.max(np.abs(window))),'strong_occurrences':repeated}

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--wav',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True)
    p.add_argument('--commands',default='1E,04,05')
    args=p.parse_args()
    stereo,info=read_wav(args.wav)
    # A mono source is routed to both channels by the Saturn backend. Average
    # native L/R for comparison, while retaining channel peak evidence below.
    native=resample(stereo.mean(axis=1),info['rate'])
    manifest=json.loads((ROOT/'data/audio/manifest.json').read_text())
    assets={a['command']:a for a in manifest['assets']}
    comparisons=[]
    for command in (int(c,16) for c in args.commands.split(',')):
        asset=assets[command];path=ROOT/'data/audio/disc'/asset['filename']
        if asset['kind']=='music':
            raw,meta=read_wav(path);template=raw[:min(len(raw),3*meta['rate']),0];rate=meta['rate']
        else:
            template=np.frombuffer(path.read_bytes(),np.int8 if asset['bits']==8 else '>i2').astype(np.float32)
            if asset['bits']==8:template*=256
            rate=asset['rate']
        comparisons.append({'command':f'{command:02X}','label':asset['label'],
            'reference_payload':str(path.relative_to(ROOT)),'reference_sha256':sha(path),
            'master_source':asset['source'],'master_sha256':asset['source_sha256'],
            **match(native,resample(template,rate))})
    report={'native_wav':str(args.wav.resolve()),'native_sha256':sha(args.wav),'wave':info,
            'comparison_rate':COMPARE_RATE,'native_channel_peaks':[int(v) for v in np.max(np.abs(stereo),axis=0)],
            'native_nonzero_frames':int(np.count_nonzero(np.any(stereo!=0,axis=1))),
            'comparisons':comparisons,
            'scope':'Source waveform correspondence with fitted gain after common 11.025 kHz low-pass resampling; not original-chip bit-exact synthesis or a physical Saturn recording.'}
    args.output.parent.mkdir(exist_ok=True,parents=True)
    args.output.write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report,indent=2))

if __name__=='__main__':main()
