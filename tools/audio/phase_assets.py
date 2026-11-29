#!/usr/bin/env python3
"""Reproduce the eighteen original effects required by the extended campaign.

The prior54 payloads are validated against their frozen inventory before any
output is written. Capture identities and selected rates live in the checked-in
R08 capture index; WAV/PCM payloads are private external inputs.
"""
from __future__ import annotations
import argparse
import copy
import hashlib
import io
import json
import math
from pathlib import Path
import shutil
import wave
import zipfile

import numpy as np
from extend_assets import MAME_HASH, ROM_HASH, SCRIPT_HASH, convert, quality, catalog
from fx_budget import prove, aligned_bytes, ALLOCATOR_HEADER_BYTES, ALLOCATOR_SLACK_BYTES

ROOT = Path(__file__).resolve().parents[2]
BASE_HASH = '906052f1e264691ea437c01aca54234a48231905789add0ffa84e9f7f4ea6ed9'
PHASE_FX = (0x1f, 0x26, 0x29, 0x30, 0x3c, 0x3d, 0x43, 0x52, 0x53,
            0x54, 0x5a, 0x5b, 0x5d, 0x5e, 0x5f, 0x60, 0x63, 0x64)
ARCHIVE_PATH = 'evidence/r08/audio/original_driver_captures.zip'
INDEX_PATH = ROOT / 'evidence/r08/audio/captures.json'
RATES = (44100, 32000, 22050, 16000, 11025, 8000)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def read_capture(archive, code):
    """Read one real finite effect; reject changed driver or incomplete tails."""
    prefix = f'masters/cmd{code:02X}/'
    receipt_bytes = archive.read(prefix + 'receipt.json')
    receipt = json.loads(receipt_bytes)
    if (receipt['exit_code'] != 0 or receipt['audio_cpu_modified'] or
            receipt['guessed_noop_replacement'] or receipt['mame_sha256'] != MAME_HASH or
            receipt['rom_sha256'] != ROM_HASH or receipt['script_sha256'] != SCRIPT_HASH or
            sha(archive.read(prefix + 'source.lua')) != SCRIPT_HASH):
        raise ValueError(f'Untrusted original-driver receipt: {code:02X}')
    commands = archive.read(prefix + 'commands.tsv')
    events = []
    for row in commands.decode().splitlines()[1:]:
        frame, time, original, delivered, pc = row.split('\t')
        events.append(dict(frame=int(frame), time=float(time), original=int(original, 16),
                           delivered=int(delivered, 16), main_pc=pc))
    if (len(events) != 2 or events[0]['original'] != 1 or events[0]['delivered'] != 1 or
            events[-1]['original'] != 0x1e or events[-1]['delivered'] != code or
            not math.isfinite(events[-1]['time']) or events[-1]['time'] <= events[0]['time']):
        raise ValueError(f'Unexpected original command sequence: {code:02X}')
    raw = archive.read(prefix + 'out.wav')
    if sha(raw) != receipt['wav_sha256']:
        raise ValueError(f'Master hash differs: {code:02X}')
    with wave.open(io.BytesIO(raw), 'rb') as reader:
        if (reader.getframerate(), reader.getnchannels(), reader.getsampwidth()) != (44100, 2, 2):
            raise ValueError('Expected original44.1kHz stereo PCM16')
        count = reader.getnframes()
        pcm = reader.readframes(count)
        if len(pcm) != count * 4:
            raise ValueError('Master WAV is incomplete')
        stereo = np.frombuffer(pcm, '<i2').reshape(-1, 2)
    if not np.array_equal(stereo[:, 0], stereo[:, 1]):
        raise ValueError('Original master is not mono-equivalent')
    start = math.floor(events[-1]['time'] * 44100)
    if not 0 <= start < len(stereo):
        raise ValueError('Command time is outside the master')
    samples = stereo[start:, 0]
    nonzero = np.flatnonzero(samples)
    if not len(nonzero):
        raise ValueError('Original effect is silent')
    last = int(nonzero[-1]) + 1
    end = last + 882
    if end >= len(samples):
        raise ValueError('No complete observed silent tail')
    return samples[:end].copy(), dict(source_member=prefix + 'out.wav', source_sha256=sha(raw),
        receipt_member=prefix + 'receipt.json', receipt_sha256=sha(receipt_bytes),
        commands_sha256=sha(commands), command_event=events[-1], post_target_commands=0,
        capture_start_sample=start, master_end_sample=start + end,
        observed_silent_tail_seconds=(len(samples) - last) / 44100,
        retained_tail_samples=882)


def encode_pcm(samples,rate,bits):
    if type(bits) is not int or bits not in (8,16):
        raise ValueError('Expected signed PCM8 or PCM16')
    pcm=convert(samples,rate)
    if bits==16:
        return pcm,pcm.astype('>i2').tobytes(),None
    quantized=np.clip(np.rint(pcm.astype(np.float64)/256),-128,127).astype(np.int8)
    decoded=quantized.astype(np.int16)*256
    source=pcm.astype(np.float64);error=source-decoded.astype(np.float64)
    noise=float(error@error)
    snr=None if noise==0 else 10*math.log10(float(source@source)/noise)
    return decoded,quantized.tobytes(),snr


def preflight(captures):
    """Measure all conversion options without changing any shipping payload."""
    effects = []
    with zipfile.ZipFile(captures) as archive:
        for code in PHASE_FX:
            samples, meta = read_capture(archive, code)
            formats = []
            for rate in RATES:
                for bits in (16,8):
                    pcm,data,quantization=encode_pcm(samples,rate,bits)
                    discarded, snr = quality(samples, pcm, rate)
                    formats.append(dict(rate=rate, bits=bits, frames=len(pcm), bytes=len(data),
                        aligned_bytes=(len(data) + 31) & ~31,quantization_snr_db=quantization,
                        sha256=sha(data), source_spectral_energy_above_nyquist_percent=discarded,
                        resample_roundtrip_snr_db=snr))
            effects.append(dict(command=code, **meta, formats=formats))
    return dict(capture_archive_sha256=sha(captures.read_bytes()), effects=effects,
                method='Complete original finite tail plus20ms silence; PCM16 big endian or signed PCM8, polyphase FIR and nearest rounding')


def canonical_format(measured,pinned):
    """Verify exact PCM identity; serialize pinned measurements across BLAS hosts."""
    quality_fields={'quantization_snr_db','source_spectral_energy_above_nyquist_percent',
                    'resample_roundtrip_snr_db'}
    if set(measured)!=set(pinned):
        raise ValueError('Selected format measurement fields differ')
    for key,value in measured.items():
        expected=pinned[key]
        if key in quality_fields and value is not None and expected is not None:
            valid=(math.isfinite(value) and math.isfinite(expected) and
                   math.isclose(value,expected,rel_tol=1e-12,abs_tol=1e-12))
        else:
            valid=value==expected
        if not valid:
            raise ValueError('Selected format measurement differs: '+key)
    return copy.deepcopy(pinned)


def build(base: Path, captures: Path, output: Path) -> dict:
    frozen = (ROOT / 'evidence/r08/audio/r07_manifest.json').read_bytes()
    if sha(frozen) != BASE_HASH:
        raise ValueError('Pinned R07 manifest differs')
    report = json.loads(frozen)
    prior = copy.deepcopy(report['assets'])
    for asset in prior:
        raw = (base / 'disc' / asset['filename']).read_bytes()
        if len(raw) != asset['bytes'] or sha(raw) != asset['sha256']:
            raise ValueError('R07 payload differs: ' + asset['filename'])
    index_raw = INDEX_PATH.read_bytes()
    index = json.loads(index_raw)
    targets = [f'{code:02X}' for code in PHASE_FX]
    if index['targets'] != targets or set(index['rates']) != set(targets) or set(index['bits']) != set(targets):
        raise ValueError('Capture index must name exactly the18 observed phase effects')
    archive_raw = captures.read_bytes()
    archive_hash = sha(archive_raw)
    if archive_hash != index['archive_sha256']:
        raise ValueError('Phase capture archive differs')
    descriptors = {a['command']: a for a in report['descriptors']}
    assets = copy.deepcopy(prior)
    payloads = {}
    with zipfile.ZipFile(io.BytesIO(archive_raw)) as archive:
        for code in PHASE_FX:
            rate = index['rates'][f'{code:02X}']
            if type(rate) is not int or rate not in RATES:
                raise ValueError(f'Unsupported measured conversion rate: {code:02X}')
            samples, meta = read_capture(archive, code)
            bits=index['bits'][f'{code:02X}']
            pcm,data,quantization=encode_pcm(samples,rate,bits)
            discarded, snr = quality(samples, pcm, rate)
            measured=dict(rate=rate,bits=bits,frames=len(pcm),bytes=len(data),
                aligned_bytes=(len(data)+31)&~31,quantization_snr_db=quantization,
                sha256=sha(data),source_spectral_energy_above_nyquist_percent=discarded,
                resample_roundtrip_snr_db=snr)
            canonical=canonical_format(measured,index['selected_formats'][f'{code:02X}'])
            name = f'F{code:02X}.PCM'
            payloads[name] = data
            asset = dict(**descriptors[code], **meta, kind='fx', filename=name,
                source=ARCHIVE_PATH + '!' + meta['source_member'], source_archive=ARCHIVE_PATH,
                source_archive_sha256=archive_hash, capture_index_sha256=sha(index_raw),
                rate=rate, bits=bits, frames=len(pcm), bytes=len(data), loop=False, block_align=0,
                duration=len(pcm) / rate, sha256=sha(data), quantization_snr_db=canonical['quantization_snr_db'],
                source_spectral_energy_above_nyquist_percent=canonical['source_spectral_energy_above_nyquist_percent'],
                resample_roundtrip_snr_db=canonical['resample_roundtrip_snr_db'], resident_bytes=0)
            asset['aligned_bytes'] = aligned_bytes(asset)
            asset['cache_allocation_bytes'] = asset['aligned_bytes'] + ALLOCATOR_HEADER_BYTES
            asset['cache_heap_upper_bytes'] = asset['cache_allocation_bytes'] + ALLOCATOR_SLACK_BYTES
            assets.append(asset)
    assets.sort(key=lambda asset: asset['command'])
    proof = prove(assets)  # All old and new compatible voice combinations.
    report.update(format_version=4, assets=assets, fx_count=60, music_count=12,
        fragmented_scsp_proof=proof, copied_pcm_pool_bytes=proof['copied_pool_bytes'],
        sound_ram_remaining=proof['copied_pool_bytes'],
        preserved_r07_manifest_sha256=BASE_HASH,
        preserved_r07_payloads=[dict(filename=a['filename'], bytes=a['bytes'], sha256=a['sha256']) for a in prior],
        r06_new_effects=report['new_effects'], new_effects=targets, phase_effects=targets,
        total_disc_payload_bytes=sum(a['bytes'] for a in assets),
        known_missing_effects=[d['hex'] for d in report['descriptors']
            if d['command'] >= 0x12 and d['label'] != 'SE OFF' and
            d['command'] not in {a['command'] for a in assets}],
        conversion='R07 payloads byte-identical. All18 phase FX use original-driver mono PCM16 big endian:12 at44100Hz,3 at32000Hz,2 at22050Hz and5A at16000Hz. A PCM8 candidate for5A was rejected by native original-decay checks. Complete finite tails plus20ms silence, measured polyphase FIR where required. Existing IMA music unchanged.')
    generated = catalog(assets, proof).replace('tools/audio/extend_assets.py', 'tools/audio/phase_assets.py')
    # Validate the complete result before touching any output.
    output.mkdir(parents=True, exist_ok=True)
    (output / 'disc').mkdir(exist_ok=True)
    for asset in prior:
        source, dest = base / 'disc' / asset['filename'], output / 'disc' / asset['filename']
        if source.resolve() != dest.resolve():
            shutil.copyfile(source, dest)
    for name, raw in payloads.items():
        (output / 'disc' / name).write_bytes(raw)
    (output / 'catalog.inc').write_text(generated)
    (output / 'manifest.json').write_text(json.dumps(report, indent=2) + '\n')
    return report


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--base', type=Path, default=ROOT / 'data/audio')
    parser.add_argument('--captures', type=Path, default=ROOT / ARCHIVE_PATH)
    parser.add_argument('--output', type=Path, default=ROOT / 'data/audio')
    parser.add_argument('--measure', type=Path, help='Write conversion measurements only')
    args = parser.parse_args()
    if args.measure:
        result = preflight(args.captures)
        args.measure.write_text(json.dumps(result, indent=2) + '\n')
    else:
        result = build(args.base, args.captures, args.output)
        print(json.dumps({key: result[key] for key in
              ('fx_count', 'music_count', 'new_effects', 'total_disc_payload_bytes', 'known_missing_effects')}, indent=2))
