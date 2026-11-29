#!/usr/bin/env python3
"""Measure isolated original-driver R06 FX without changing production assets."""
from __future__ import annotations
import hashlib
import json
import math
from pathlib import Path
import wave
import numpy as np
from scipy.signal import resample_poly

ROOT=Path(__file__).resolve().parents[3]
CAPTURES=Path('/tmp/cninja_r06_audio_captures/masters')
TARGETS=(0x17,0x21,0x22,0x27,0x2a,0x2e,0x37,0x3f,0x46,0x3b,0x4c,0x51,0x58,
         0x23,0x34,0x36,0x38,0x3a,0x3e,0x4a,0x4e,0x56)
RATES=(8000,11025,16000,22050,32000,36000,40000,44100)

def sha(path):
    with Path(path).open('rb') as f:
        return hashlib.file_digest(f,'sha256').hexdigest()

def convert(samples, rate):
    d=math.gcd(rate,44100)
    return np.clip(np.rint(resample_poly(samples.astype(np.float64),rate//d,44100//d)),-32768,32767).astype(np.int16)

def ratio(signal,error):
    noise=float(np.dot(error,error))
    return None if noise==0 else 10*math.log10(float(np.dot(signal,signal))/noise)

def main():
    manifest=json.loads((ROOT/'data/audio/manifest.json').read_text())
    descriptors={d['command']:d for d in manifest['descriptors']}
    rows=[]
    for code in TARGETS:
        p=CAPTURES/f'cmd{code:02X}'
        receipt=json.loads((p/'receipt.json').read_text())
        assert receipt['exit_code']==0
        assert receipt['audio_cpu_modified'] is False
        assert receipt['guessed_noop_replacement'] is False
        assert receipt['mame_sha256']=='b2dc14200a8318a5e123ad58491e68a4473fd14cfafd2e075c40600ad38cdf86'
        assert receipt['rom_sha256']=='cf1a2fcab1351351f0d1813800f6759f0282d6514905c607b2c4fc7340e6c5e5'
        assert sha(p/'source.lua')==receipt['script_sha256']==sha(ROOT/'tools/audio/trace.lua')
        assert sha(p/'out.wav')==receipt['wav_sha256']
        events=[]
        for line in (p/'commands.tsv').read_text().splitlines()[1:]:
            frame,time,original,delivered,pc=line.split('\t')
            events.append(dict(frame=int(frame),time=float(time),original=int(original,16),delivered=int(delivered,16),main_pc=pc))
        assert len(events)==2 and events[0]['delivered']==1
        assert events[-1]['original']==0x1e and events[-1]['delivered']==code
        assert (p/'status.tsv').read_text().count('main_parked')==1
        with wave.open(str(p/'out.wav'),'rb') as w:
            assert (w.getframerate(),w.getsampwidth(),w.getnchannels())==(44100,2,2)
            stereo=np.frombuffer(w.readframes(w.getnframes()),'<i2').reshape(-1,2)
        assert np.array_equal(stereo[:,0],stereo[:,1])
        start=math.floor(events[-1]['time']*44100)
        samples=stereo[start:,0]
        nonzero=np.flatnonzero(samples)
        assert len(nonzero)
        last=int(nonzero[-1])+1
        end=last+882
        assert end<len(samples) and not np.any(samples[last:])
        finite=samples[:end]
        signal=finite.astype(np.float64)
        spectrum=np.abs(np.fft.rfft(signal))**2
        frequency=np.fft.rfftfreq(len(signal),1/44100)
        formats=[]
        for rate in RATES:
            out=convert(finite,rate)
            alias_percent=float(100*spectrum[frequency>rate/2].sum()/spectrum.sum())
            for bits in (16,8):
                if bits==8:
                    packed=np.clip(np.rint(out.astype(np.float64)/256),-128,127).astype(np.int8)
                    quantized=packed.astype(np.float64)*256
                    payload=packed.tobytes()
                else:
                    quantized=out.astype(np.float64)
                    payload=out.astype('>i2').tobytes()
                d=math.gcd(rate,44100)
                restored=resample_poly(quantized,44100//d,rate//d)[:len(signal)]
                formats.append(dict(rate=rate,bits=bits,frames=len(out),bytes=len(payload),
                    reserved32=(len(payload)+31)&~31,duration_seconds=len(out)/rate,
                    per_slot_65535_valid=len(out)<=65535,
                    source_spectral_energy_above_nyquist_percent=alias_percent,
                    quantization_snr_db=ratio(out.astype(np.float64),out.astype(np.float64)-quantized),
                    resample_roundtrip_snr_db=ratio(signal,signal-restored),
                    payload_sha256=hashlib.sha256(payload).hexdigest()))
        rows.append(dict(**descriptors[code],capture=str(p),
            capture_sha256=receipt['wav_sha256'],receipt_sha256=sha(p/'receipt.json'),
            commands_sha256=sha(p/'commands.tsv'),command_event=events[-1],
            post_target_commands=0,stereo_identical=True,
            captured_frames=len(stereo),capture_start_sample=start,
            first_nonzero_sample_after_command=int(nonzero[0]),last_nonzero_exclusive=last,
            master_end_sample=start+end,master_effect_samples=end,
            source_peak=int(np.max(np.abs(signal))),
            retained_tail_samples=882,observed_silent_tail_seconds=(len(samples)-last)/44100,
            formats=formats))
    report=dict(format_version=1,targets=[f'{c:02X}' for c in TARGETS],
        baseline_resident_fx_bytes=manifest['resident_fx_bytes'],
        driver_bytes=4096,mandatory_copied_room=32768,music_ring_reserved32=65568,
        baseline_available_copied_area=524288-4096-65568-manifest['resident_fx_bytes'],
        method='44,100 Hz original-driver mono-equivalent stereo master; crop starts at floor(command time*44100), retains every nonzero sample plus 20ms observed silence. Resampling is scipy resample_poly FIR with nearest rounding. Spectral energy is full-effect rectangular DFT; roundtrip SNR includes resampling and quantization, and is not a listening test.',
        production_unchanged={str(p.relative_to(ROOT)):sha(p) for p in (ROOT/'src/sound.c',ROOT/'src/sound.h',ROOT/'data/audio/catalog.inc',ROOT/'data/audio/manifest.json',ROOT/'tools/audio/capture.py',ROOT/'tools/audio/trace.lua',ROOT/'tools/audio/build_assets.py')},
        effects=rows)
    out=Path(__file__).with_name('preflight_measurements.json')
    out.write_text(json.dumps(report,indent=2)+'\n')
    for row in rows:
        print(f"{row['hex']} mask={row['voice_mask']:04X} source={row['master_effect_samples']/44100:.6f}s tail={row['observed_silent_tail_seconds']:.6f}s")
        for fmt in row['formats']:
            if fmt['bits']==16:
                print('  %5d Hz %6d B loss=%8.4f%% roundtrip=%6.2f dB frames=%d'%(fmt['rate'],fmt['reserved32'],fmt['source_spectral_energy_above_nyquist_percent'],fmt['resample_roundtrip_snr_db'] or 999,fmt['frames']))
    print(out)

if __name__=='__main__':main()
