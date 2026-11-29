#!/usr/bin/env python3
"""Reproduce the measured rate-selection evidence for the finite SCSP budget."""
import argparse
import hashlib
import io
import json
from pathlib import Path
import wave
import zipfile
import numpy as np

ROOT=Path(__file__).resolve().parents[2]
def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output',type=Path,default=ROOT/'evidence/r06/audio/spectral_budget.json')
    args=parser.parse_args()
    m=json.loads((ROOT/'data/audio/manifest.json').read_text())
    rows=[]
    for a in m['assets']:
        if a['kind']!='fx':continue
        if 'source_archive' in a:
            path=ROOT/a['source_archive']
            if hashlib.sha256(path.read_bytes()).hexdigest()!=a['source_archive_sha256']:
                raise ValueError('Capture archive differs')
            with zipfile.ZipFile(path) as archive:raw=archive.read(a['source_member'])
        else:raw=(ROOT/a['source']).read_bytes()
        if hashlib.sha256(raw).hexdigest()!=a['source_sha256']:raise ValueError('Master differs')
        with wave.open(io.BytesIO(raw),'rb') as w:
            x=np.frombuffer(w.readframes(w.getnframes()),'<i2').reshape(-1,2)[:,0].astype(np.float64)
        x=x[a['capture_start_sample']:a['master_end_sample']]
        frequency=np.fft.rfftfreq(len(x),1/44100)
        energy=np.abs(np.fft.rfft(x))**2
        total=float(energy.sum())
        rows.append({'command':a['hex'],'label':a['label'],'master_sha256':a['source_sha256'],
            'selected_rate':a['rate'],'selected_bits':a['bits'],'resident_bytes':a['resident_bytes'],
            'copied_bytes_aligned32':a.get('aligned_bytes',(a['bytes']+31)&~31),
            'cache_heap_upper_bytes':a.get('cache_heap_upper_bytes'),
            'master_energy_percent_5512_to_11025_hz':float(100*energy[(frequency>5512.5)&(frequency<=11025)].sum()/total),
            'master_energy_percent_above_5512_hz':float(100*energy[frequency>5512.5].sum()/total),
            'master_energy_percent_8000_to_11025_hz':float(100*energy[(frequency>8000)&(frequency<=11025)].sum()/total),
            'master_energy_percent_above_8000_hz':float(100*energy[frequency>8000].sum()/total),
            'master_energy_percent_4000_to_5000_hz':float(100*energy[(frequency>4000)&(frequency<=5000)].sum()/total),
            'master_energy_percent_above_selected_nyquist':float(100*energy[frequency>a['rate']/2].sum()/total)})
    report={'method':'DFT energy of the full finite master effect including observed silent tail; rectangular window, no invented samples. A diagnostic for rate choice, not a perceptual transparency metric.',
            'preserved_r05_payloads':m.get('preserved_r05_payloads',[]),
            'new_effects':m.get('new_effects',[]),'effects':rows,
            'resident_bytes':m['resident_fx_bytes'],'copied_scsp_pool_bytes':m['sound_ram_remaining'],
            'cache_policy':m.get('fx_cache_policy')}
    out=args.output
    out.parent.mkdir(parents=True,exist_ok=True)
    out.write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report,indent=2))

if __name__=='__main__':main()
