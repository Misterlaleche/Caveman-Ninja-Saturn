#!/usr/bin/env python3
"""Prove a conservative Jo copied-PCM bound and replay a bounded WRAM LRU."""
from __future__ import annotations
import argparse
from collections import OrderedDict,Counter
import hashlib
import itertools
import json
from pathlib import Path

ROOT=Path(__file__).resolve().parents[3]
HERE=Path(__file__).resolve().parent
POOL=524288-4096-65568
CAPACITY=131072

def sha(path):
    with Path(path).open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()

def subsummary(sub):
    return dict(commands=[a['hex'] for a in sub],bytes=sum(a['reserved32'] for a in sub),channels=len(sub))

def subset_lists(assets):
    out=[()]
    def walk(prefix,mask,start):
        if len(prefix)>=4:return
        for index in range(start,len(assets)):
            a=assets[index]
            if a['voice_mask']&mask:continue
            row=prefix+(a,)
            out.append(row)
            walk(row,mask|a['voice_mask'],index+1)
    walk((),0,0)
    return out

def simulate(path,assets):
    by={a['command']:a for a in assets}
    music={a['command'] for a in json.loads((HERE/'r05_manifest.json').read_text())['assets'] if a['kind']=='music'}
    cache=OrderedDict();used=peak=peak_bound=peak_assets=hits=misses=evictions=reads=0
    music_flushes=0
    missing=Counter();miss_by=Counter();events=0
    for line in path.read_text().splitlines():
        row=line.split(',')
        if len(row)!=4 or row[0]!='sound':continue
        code=int(row[-1],16)
        if code in music:
            evictions+=len(cache);cache.clear();used=0;music_flushes+=1
            continue
        if not 0x12<=code<0x7c or code in (0x15,0x39,0x4b):continue
        events+=1
        if code not in by:
            missing[f'{code:02X}']+=1
            continue
        a=by[code]
        if code in cache:
            hits+=1;cache.move_to_end(code);continue
        misses+=1;miss_by[a['hex']]+=1;reads+=a['bytes']
        cost=a['reserved32']+8 # Current Jo allocator's header; allocation is 4-byte aligned.
        assert cost+8<=CAPACITY,(a['hex'],cost)
        # Each reused Jo block can retain an unsplittable 8-byte remainder.
        # Reserve this conservative slack in addition to payload + headers.
        while used+cost+8*(len(cache)+1)>CAPACITY:
            _,old=cache.popitem(last=False);used-=old;evictions+=1
        cache[code]=cost;used+=cost;peak=max(peak,used)
        peak_bound=max(peak_bound,used+8*len(cache));peak_assets=max(peak_assets,len(cache))
    return dict(path=str(path.relative_to(ROOT)),sha256=sha(path),fx_events=events,
        hits=hits,misses=misses,hit_percent=100*hits/max(1,hits+misses),
        payload_read_bytes=reads,evictions=evictions,peak_requested_bytes_including_headers=peak,
        peak_per_instant_heap_upper_bytes=peak_bound,peak_cached_assets=peak_assets,
        music_boundary_flushes=music_flushes,shared_heap_allocation_retries_modelled=False,
        scope='Admission LRU plus mandatory music-boundary flushes; actual shared-heap fragmentation may evict additional entries. Native cache statistics and the real-SDK shared-heap regression cover that behavior.',
        uncataloged_events=dict(sorted(missing.items())),misses_by_command=dict(sorted(miss_by.items())))

def evaluate(assets):
    subs=subset_lists(assets)
    largest=max(subs,key=lambda s:sum(a['reserved32'] for a in s))
    bound=[]
    for new in assets:
        others=[s for s in subs if all(not a['voice_mask']&new['voice_mask'] for a in s)]
        worst=max(others,key=lambda s:sum(a['reserved32'] for a in s)+(len(s)+1)*new['reserved32'])
        required=sum(a['reserved32'] for a in worst)+(len(worst)+1)*new['reserved32']
        bound.append(dict(command=new['hex'],incoming_bytes=new['reserved32'],
            other_active=subsummary(worst),sufficient_copied_pool_bytes=required,
            copied_pool_headroom=POOL-required,passes=required<=POOL))
    return dict(copied_pool_bytes=POOL,subsets_enumerated=len(subs),
        maximum_simultaneous_channels=max(map(len,subs)),maximum_live_bytes=subsummary(largest),
        worst_fragmentation_bound=max(b['sufficient_copied_pool_bytes'] for b in bound),
        all_fragmentation_bounds_pass=all(b['passes'] for b in bound),per_asset=bound)

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--rates',type=Path)
    parser.add_argument('--output',type=Path,default=HERE/'budget.json')
    args=parser.parse_args()
    overrides={'4C':22050,'38':32000,'4A':22050}
    if args.rates:overrides.update(json.loads(args.rates.read_text()))
    base=json.loads((HERE/'r05_manifest.json').read_text())
    measured=json.loads((HERE/'preflight_measurements.json').read_text())
    assets=[]
    for a in base['assets']:
        if a['kind']!='fx':continue
        assets.append(dict(command=a['command'],hex=a['hex'],voice_mask=a['voice_mask'],
            rate=a['rate'],bits=a['bits'],frames=a['frames'],bytes=a['bytes'],
            reserved32=a['resident_bytes'],source='R05 byte-identical',sha256=a['sha256']))
    for a in measured['effects']:
        fmt=next(f for f in a['formats'] if f['rate']==overrides.get(a['hex'],44100) and f['bits']==16)
        assert fmt['per_slot_65535_valid'],(a['hex'],fmt['frames'])
        assets.append(dict(command=a['command'],hex=a['hex'],voice_mask=a['voice_mask'],
            source='isolated original driver R06',**fmt))
    assets.sort(key=lambda a:a['command'])
    report=dict(format_version=2,assets=assets,fx_count=len(assets),new_fx_count=len(measured['effects']),
        resident_bytes=0,main_cache_capacity_bytes_including_alloc_headers_and_slack=CAPACITY,
        allocator_header_bytes=8,allocator_unsplittable_slack_upper_bytes=8,
        cache_accounting='Telemetry reports requested aligned payload plus allocator headers; each live block can additionally retain <=8 bytes of unsplittable remainder. The eviction guard bounds current requested bytes plus 8*cached_assets. Independent peaks must not be added.',
        music_work_buffer_bytes=262144,music_scsp_ring_reserved32=65568,
        raw_disc_fx_payload_bytes=sum(a['bytes'] for a in assets),
        peak_single_read_bytes=max(a['bytes'] for a in assets),
        pcm_sample_limit=max(a['frames'] for a in assets),
        scsp=evaluate(assets),
        proof='After legitimate mask replacements stop, k still-active disjoint PCM intervals divide the copied pool into at most k+1 free gaps. Pool >= sum(active aligned sizes)+(k+1)*incoming aligned size guarantees at least one full incoming-sized gap, independent of positions, cache history or expiry. Sizes rounded up to 32 conservatively dominate Jo\'s 4-byte copy alignment. Every compatible subset of up to four source masks is enumerated. Jo\'s placement loop scans to the end of overlapping active intervals and wraps; 30 attempts exceed the number needed for at most three other FX intervals. Music ring is reserved before any FX upload.',
        lifetime='Each command retains its own static jo_sound. Main-RAM data buffers may be evicted after synchronous jo_audio_play_sound_on_channel returns; the PCM copy in SCSP continues. Evict via jo_audio_free_pcm, which forgets the data-address cache and releases WRAM but does not stop a channel. Never free or reuse the jo_sound record for another command. No make_resident/free_resident/SCSP register access is needed.',
        routes=[])
    for rel in ('evidence/r06/phases/renderer_round3/sound_events.csv','evidence/r06/phases/renderer_08/sound_events.csv'):
        path=ROOT/rel
        if path.exists():report['routes'].append(simulate(path,assets))
    args.output.write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps({k:report[k] for k in ('fx_count','new_fx_count','raw_disc_fx_payload_bytes','peak_single_read_bytes','pcm_sample_limit')},indent=2))
    print(json.dumps({k:v for k,v in report['scsp'].items() if k!='per_asset'},indent=2))
    for r in report['routes']:print(json.dumps(r,indent=2))

if __name__=='__main__':main()
