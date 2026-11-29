#!/usr/bin/env python3
"""Build bounded Saturn PCM assets from the pinned original-driver captures.

No synthesizer, external game recordings, or Edward Randy command IDs are used.
The 44.1 kHz stereo masters remain in evidence/r04/audio/*/out.wav.
"""
from __future__ import annotations
import argparse
import os
import hashlib
import json
import math
from pathlib import Path
import struct
import wave
import numpy as np
from scipy.signal import resample_poly
from ima import encode_wav, decode_blocks

ROOT=Path(__file__).resolve().parents[2]
EVIDENCE=ROOT/"evidence/r04/audio"
OUTPUT=ROOT/"data/audio"
FX={0x1e:"coin_isolated",**{c:f"fx{c:02X}" for c in (0x14,0x18,0x1c,0x1d,0x20,0x2c,0x40,0x44,0x48,0x61)},
    **{c:f"cmd{c:02X}" for c in (0x12,0x13,0x19,0x1a,0x1b,0x24,0x2d,0x45,0x49)}}
MUSIC={0x04:"cmd04",0x05:"music05",**{c:f"cmd{c:02X}" for c in (0x06,0x07,0x09,0x0a,0x0b,0x0c,0x0d,0x0e,0x0f,0x10)}}

def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()

def descriptors():
    rom=(ROOT/"data/regions/audiocpu.bin").read_bytes()
    records=[]
    for command in range(1,rom[0x2000]+1):
        pointer=int.from_bytes(rom[0x2005+command*2:0x2007+command*2],"little")
        off=pointer-0x2000
        block=rom[off:off+100]
        mask=block[0]|block[1]<<8
        name=block[5+2*mask.bit_count():].split(b"\xff")[0]
        label=name.decode("ascii").strip() if all(32<=x<127 for x in name) else ""
        records.append({"command":command,"hex":f"{command:02X}","pointer":pointer,
                        "voice_mask":mask,"label":label,
                        "priority_pointer":int.from_bytes(block[3:5],"little")})
    return records

def read_capture(captures,directory,command):
    p=captures/directory
    receipt=json.loads((p/"receipt.json").read_text())
    assert receipt["exit_code"]==0 and not receipt["audio_cpu_modified"]
    events=[]
    for line in (p/"commands.tsv").read_text().splitlines()[1:]:
        f,t,original,delivered,pc=line.split("\t")
        events.append({"frame":int(f),"time":float(t),"original":int(original,16),"delivered":int(delivered,16)})
    selected=[i for i,e in enumerate(events) if e["delivered"]==command][-1]
    assert selected==len(events)-1,"Commands continue after capture target"
    event=events[selected]
    with wave.open(str(p/"out.wav")) as w:
        assert (w.getframerate(),w.getsampwidth(),w.getnchannels())==(44100,2,2)
        stereo=np.frombuffer(w.readframes(w.getnframes()),"<i2").reshape(-1,2)
    assert np.array_equal(stereo[:,0],stereo[:,1]),"Expected original mono-speaker mix"
    # Floor the timestamp to retain the entire first sample, including driver latency.
    start=int(math.floor(event["time"]*44100))
    return stereo[start:,0],{"source":os.path.relpath(p/"out.wav",ROOT),"source_sha256":sha(p/"out.wav"),
        "receipt":os.path.relpath(p/"receipt.json",ROOT),"command_event":event,
        "capture_start_sample":start,"post_target_commands":0}

def convert(samples,rate):
    divisor=math.gcd(rate,44100)
    return np.clip(np.rint(resample_poly(samples.astype(np.float64),rate//divisor,44100//divisor)), -32768,32767).astype(np.int16)

def build(captures,output):
    (output/"disc").mkdir(parents=True,exist_ok=True)
    desc=descriptors();by_id={r["command"]:r for r in desc}
    assets=[];resident=0
    for code,name in sorted(FX.items()):
        samples,meta=read_capture(captures,name,code)
        nonzero=np.flatnonzero(samples)
        assert len(nonzero)>0
        last=int(nonzero[-1])+1
        # Retain every non-zero master sample, followed by 20 ms of observed silence.
        end=last+882
        assert end<len(samples),"No proven silent tail; this is not a finite effect"
        assert not np.any(samples[last:]),"Unexpected later sound"
        samples=samples[:end]
        rate=11025 if code in (0x18,0x1a,0x1c,0x1d,0x24,0x2d,0x44,0x45,0x49,0x61) else 16000 if code in (0x13,0x40) else 8000 if code==0x19 else 22050
        bits=8 if code==0x19 else 16
        out=convert(samples,rate)
        assert 0<len(out)<=65535,"SCSP per-slot sample counter limit"
        if bits==8:
            quantized=np.clip(np.rint(out.astype(float)/256),-128,127).astype(np.int8)
            payload=quantized.tobytes()
            error=out.astype(float)-quantized.astype(float)*256
            snr=10*math.log10(float(np.sum(out.astype(float)**2))/max(1.,float(np.sum(error**2))))
        else:payload=out.astype(">i2").tobytes();snr=None
        path=output/"disc"/f"F{code:02X}.PCM";path.write_bytes(payload)
        reserved=(len(payload)+31)&~31;resident+=reserved
        asset={**by_id[code],**meta,"kind":"fx","filename":path.name,"rate":rate,"bits":bits,
            "frames":len(out),"bytes":len(payload),"resident_bytes":reserved,"loop":False,
            "master_end_sample":meta["capture_start_sample"]+end,"duration":len(out)/rate,
            "sha256":sha(path),"quantization_snr_db":snr}
        assets.append(asset)
    # SDK simple driver copied room + fixed streaming ring + resident alignment.
    assert resident+65568+4096+32768<=524288,(resident,"SCSP budget exceeded")
    for code,name in sorted(MUSIC.items()):
        samples,meta=read_capture(captures,name,code)
        nonzero=np.flatnonzero(samples)
        assert len(nonzero)>0
        last=int(nonzero[-1])+1
        finite=len(samples)-last>44100
        if finite:samples=samples[:last+4410]
        out=convert(samples,22050)
        path=output/"disc"/f"M{code:02X}.WAV"
        encoded,align,padding=encode_wav(out,22050)
        if padding>2:
            raise ValueError(f"Too many padding samples for music {code:02X}")
        rendered=decode_blocks(encoded[60:],align)
        error=out.astype(float)-rendered[:len(out)].astype(float)
        snr=10*math.log10(float(np.sum(out.astype(float)**2))/float(np.sum(error**2)))
        path.write_bytes(encoded)
        assets.append({**by_id[code],**meta,"kind":"music","filename":path.name,"rate":22050,"bits":4,
            "codec":"ima_adpcm_wav","block_align":align,"padding_frames":padding,"decoded_frames":len(rendered),
            "decoded_pcm16le_sha256":hashlib.sha256(rendered.tobytes()).hexdigest(),
            "source_pcm16le_sha256":hashlib.sha256(out.astype("<i2").tobytes()).hexdigest(),
            "snr_db":snr,"peak_error":int(np.max(np.abs(error))),
            "frames":len(out),"bytes":path.stat().st_size,"duration":len(out)/22050,
            "loop":not finite,"loop_policy":"one_shot_proven_silent_tail" if finite else "whole_capture_excerpt_repeat",
            "loop_caveat":None if finite else "Jo repeats the whole rendered excerpt; introduction and endpoint may recur. No seamless intro-separated loop is claimed.",
            "sha256":sha(path)})
    lines=["/* Generated by tools/audio/build_assets.py; all samples derive from cninja ROMs. */",
           "static const CnSoundAsset sound_assets[] = {"]
    for a in sorted(assets,key=lambda x:x["command"]):
        lines.append('    {0x%02x, %s, 0x%04x, %u, %u, %u, %uu, %uu, "%s", %u},' %
            (a["command"],"SOUND_FX" if a["kind"]=="fx" else "SOUND_MUSIC",a["voice_mask"],int(a["loop"]),
             a["bits"],a["rate"],a["frames"],a["bytes"],a["filename"],a.get("block_align",0)))
    lines+=['};',f'#define SOUND_ASSET_COUNT {len(assets)}u',f'#define SOUND_RESIDENT_BYTES {resident}u','']
    (output/"catalog.inc").write_text("\n".join(lines))
    report={"format_version":2,"source_game":"cninja World ver 4","audio_rom_sha256":sha(ROOT/"data/regions/audiocpu.bin"),
        "descriptors":desc,"assets":assets,"fx_count":len(FX),"music_count":sum(a["kind"]=="music" for a in assets),
        "resident_fx_bytes":resident,"stream_sound_ram_bytes_with_alignment":65568,
        "sdk_driver_and_copied_pcm_bytes":36864,"sound_ram_remaining":524288-resident-65568-36864,
        "recommended_work_buffer_bytes":262144,"min_stream_buffer_seconds":min(262144*(2*a["block_align"]-7)/(a["rate"]*a["block_align"]) for a in assets if a["kind"]=="music"),
        "total_disc_payload_bytes":sum(a["bytes"] for a in assets),
        "conversion":"Original mono mix; scipy.signal.resample_poly FIR anti-aliasing; round to nearest and clip. All FX16 except long 19 at signed8; FX PCM is SCSP big endian. Music uses mono IMA WAV at 22050 Hz.",
        "cadence_policy":"Music and effects play at original recorded tempo; command changes occur after each completed arcade tick. Arcade and Saturn elapsed time are not claimed synchronized.",
        "known_missing_effects":[r["hex"] for r in desc if r["command"]>=0x12 and r["command"] not in FX and r["label"]!="SE OFF"]}
    (output/"manifest.json").write_text(json.dumps(report,indent=2)+"\n")
    print(json.dumps({k:v for k,v in report.items() if k not in ("assets","descriptors","conversion")},indent=2))

if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--captures",type=Path,default=EVIDENCE)
    parser.add_argument("--output",type=Path,default=OUTPUT)
    args=parser.parse_args()
    build(args.captures,args.output)
