#!/usr/bin/env python3
"""Build two-layer music from verified, unchanged original-driver captures."""
from __future__ import annotations

import argparse
import copy
import datetime
import hashlib
import json
import math
from pathlib import Path
import shutil
import sys
import wave
import xml.etree.ElementTree as ET
import zipfile

import numpy as np
from scipy.signal import resample_poly

import ima
import ima_layers

ROOT = Path(__file__).resolve().parents[2]
BASE_HASH = '81d3809984d3b2074f45e5b42fe3a1b3149d56e03368d3781555184bbdb85150'
PREVIOUS_ZIP_HASH = '55be1961e7fb4af1d676d3e3599ecc7015c7fe9633e9ebd654844b1b6093f55a'
MAME_HASH = 'b2dc14200a8318a5e123ad58491e68a4473fd14cfafd2e075c40600ad38cdf86'
ROM_HASH = 'cf1a2fcab1351351f0d1813800f6759f0282d6514905c607b2c4fc7340e6c5e5'
SCRIPT_HASH = 'ea08e1a1c0ea93f11041dd6d18b0405a9b4baad95e4e4dcfb9874308bea63e23'
MUTED = {'fm': [0, 1, 2, 3, 4, 5, 6, 7, 10, 11], 'rest': [8, 9]}
CAPTURE_LABEL = 'evidence/r13/audio_9d/music_captures_02'


def sha(path):
    with Path(path).open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def digest(data):
    return hashlib.sha256(data).hexdigest()


def read_wave(path):
    with wave.open(str(path)) as reader:
        if (reader.getframerate(), reader.getnchannels(), reader.getsampwidth()) != (44100, 2, 2):
            raise ValueError('Expected original44100Hz stereo PCM16 capture')
        frames = reader.getnframes()
        data = reader.readframes(frames)
    if len(data) != frames*4:
        raise ValueError('Truncated original capture')
    samples = np.frombuffer(data, '<i2').reshape(-1, 2)
    if not np.array_equal(samples[:, 0], samples[:, 1]):
        raise ValueError('MAME speaker capture is not mono-equivalent')
    return samples[:, 0].copy()


def verify_sum(master, fm, rest, tolerance=2):
    """No fitted gain or alignment: device layers must reconstruct the master."""
    arrays = [np.asarray(v) for v in (master, fm, rest)]
    if (not len(arrays[0]) or any(a.ndim != 1 for a in arrays)
            or len({a.shape for a in arrays}) != 1):
        raise ValueError('Layer sum has unequal or empty sample dimensions')
    if any(not np.issubdtype(a.dtype, np.integer) or np.any(a < -32768) or np.any(a > 32767) for a in arrays):
        raise ValueError('Layer sum requires signed PCM16 input samples')
    reference, first, second = (a.astype(np.int64) for a in arrays)
    error = first + second - reference
    maximum = int(np.max(np.abs(error)))
    if maximum > tolerance:
        raise ValueError(f'Layer sum differs at fixed gain/alignment: {maximum} > {tolerance}')
    return dict(frames=len(reference), max_absolute_error=maximum,
                rms_error=float(np.sqrt(np.mean(error.astype(np.float64)**2))),
                mismatching_samples=int(np.count_nonzero(error)),
                tolerance_lsb=tolerance, gain=1.0, sample_shift=0,
                master_peak=int(np.max(np.abs(reference))),
                fm_peak=int(np.max(np.abs(first))), rest_peak=int(np.max(np.abs(second))))


def layer_quality(source, decoded, min_snr_db=20.0):
    """Gate each layer independently; correlation alone cannot accept bad gain."""
    source, decoded = np.asarray(source), np.asarray(decoded)
    if source.ndim != 2 or source.shape[1] != 2 or source.shape != decoded.shape or not len(source):
        raise ValueError('Expected two equal nonempty layer arrays')
    result = []
    for c in range(2):
        x, y = source[:, c].astype(np.float64), decoded[:, c].astype(np.float64)
        error = x-y
        energy, noise, actual_energy = float(x@x), float(error@error), float(y@y)
        if energy == 0:
            if np.any(y != 0):
                raise ValueError(f'Silent layer {c} contains codec output')
            snr, gain, correlation = None, None, None
        else:
            snr = None if noise == 0 else 10*math.log10(energy/noise)
            gain = float(x@y) / energy
            correlation = float(x@y) / math.sqrt(energy*actual_energy) if actual_energy else 0.0
            if ((snr is not None and snr < min_snr_db)
                    or not 0.95 <= gain <= 1.05 or correlation < .99):
                raise ValueError(f'Codec layer {c} failed quality: SNR={snr}, gain={gain}, corr={correlation}')
        result.append(dict(channel=c, snr_db=snr, fitted_gain=gain, correlation=correlation,
                           peak_error=int(np.max(np.abs(error))),
                           source_peak=int(np.max(np.abs(x))), decoded_peak=int(np.max(np.abs(y))),
                           minimum_snr_db=min_snr_db, gain_bounds=[0.95, 1.05],
                           minimum_correlation=.99))
    return result


def verified_layer(asset, mode, captures, masters):
    directory = captures/asset['hex']/mode
    original = (masters/asset['source']).parent
    receipt = json.loads((directory/'receipt.json').read_text())
    required = ('route_user_gain_only', 'commands_identical_to_master', 'chips_identical_to_master',
                'status_identical_to_master', 'input_config_unchanged', 'output_mixer_matches_requested_partition')
    if (receipt['exit_code'] != 0 or receipt['mode'] != mode or receipt['music'] != asset['hex']
            or receipt['mame_sha256'] != MAME_HASH or receipt['rom_sha256'] != ROM_HASH
            or receipt['script_sha256'] != SCRIPT_HASH or receipt['audio_cpu_modified']
            or receipt['chip_registers_modified'] or not all(receipt[k] for k in required)
            or receipt['master_sha256'] != asset['source_sha256']
            or receipt['muted_mixer_inputs'] != MUTED[mode]):
        raise ValueError('Untrusted original-driver layer receipt')
    for filename in ('commands.tsv', 'chips.bin', 'status.tsv', 'source.lua', 'out.wav'):
        if sha(directory/filename) != receipt['files'][filename]:
            raise ValueError('Layer capture file changed: '+filename)
        if filename != 'out.wav' and sha(directory/filename) != sha(original/filename):
            raise ValueError('Layer driver execution differs from the master')
    if sha(directory/'input_config.xml') != receipt['input_config_sha256']:
        raise ValueError('Layer mixer configuration changed')
    if sha(directory/'cfg/cninja.cfg') != receipt['output_config_sha256']:
        raise ValueError('MAME output mixer configuration changed')
    for name in ('input_config.xml', 'cfg/cninja.cfg'):
        root = ET.parse(directory/name).getroot()
        systems = root.findall('system')
        channels = root.findall('system/mixer/channel')
        if (root.tag != 'mameconfig' or root.attrib.get('version') != '10'
                or len(systems) != 1 or systems[0].attrib.get('name') != 'cninja'
                or sorted((int(c.attrib['index']), float(c.attrib['value'])) for c in channels) != [(n, 0.0) for n in MUTED[mode]]):
            raise ValueError('Layer mixer partition differs')
    logical = f'{CAPTURE_LABEL}/{asset["hex"]}/{mode}'
    return read_wave(directory/'out.wav'), dict(source=logical+'/out.wav',
        source_sha256=receipt['files']['out.wav'], receipt=logical+'/receipt.json',
        receipt_sha256=sha(directory/'receipt.json'), commands_sha256=receipt['files']['commands.tsv'],
        chips_sha256=receipt['files']['chips.bin'], input_config_sha256=receipt['input_config_sha256'],
        muted_mixer_input_indices=MUTED[mode], source_control_28=0,
        route_user_gain_only=True, audio_cpu_modified=False, chip_registers_modified=False)


def build_music(asset, masters, captures, sdk, sdk_check, output):
    """Derive one stereo asset; all timing and crop decisions come from R04/R05."""
    master_path = masters/asset['source']
    if sha(master_path) != asset['source_sha256']:
        raise ValueError('Historical master changed')
    historical = json.loads((masters/asset['receipt']).read_text())
    if historical['wav_sha256'] != asset['source_sha256'] or historical['mame_sha256'] != MAME_HASH:
        raise ValueError('Historical master receipt differs')
    master = read_wave(master_path)
    fm, fm_meta = verified_layer(asset, 'fm', captures, masters)
    rest, rest_meta = verified_layer(asset, 'rest', captures, masters)
    sum_proof = verify_sum(master, fm, rest)
    recorded_sum = json.loads((captures/asset['hex']/'sum_check.json').read_text())
    if (recorded_sum['max_absolute_error'] != sum_proof['max_absolute_error']
            or recorded_sum['fm_receipt_sha256'] != fm_meta['receipt_sha256']
            or recorded_sum['rest_receipt_sha256'] != rest_meta['receipt_sha256']):
        raise ValueError('Capture sum certificate changed')
    start = asset['capture_start_sample']
    selected = master[start:]
    nonzero = np.flatnonzero(selected)
    if not len(nonzero):
        raise ValueError('Historical music master is silent')
    last = int(nonzero[-1])+1
    finite = len(selected)-last > 44100
    end = start+(last+4410 if finite else len(selected))
    if asset['loop'] == finite:
        raise ValueError('Historical loop policy differs from observed tail')
    # Validate the old, independently pinned crop/conversion before replacing
    # its codec representation. There is no per-layer normalization or gain.
    old_pcm = np.clip(np.rint(resample_poly(master[start:end].astype(np.float64), 1, 2)), -32768, 32767).astype('<i2')
    if len(old_pcm) != asset['frames'] or digest(old_pcm.tobytes()) != asset['source_pcm16le_sha256']:
        raise ValueError('Historical music crop or22050Hz conversion differs')
    stems = np.column_stack((fm[start:end], rest[start:end])).astype(np.float64)
    source = np.clip(np.rint(resample_poly(stems, 1, 2, axis=0)), -32768, 32767).astype('<i2')
    converted_sum = verify_sum(old_pcm, source[:, 0], source[:, 1], tolerance=4)
    align = 2*asset['block_align']
    encoded, actual_align, padding = ima_layers.encode_wav(source, 22050, align=align)
    if actual_align != align or padding != asset['padding_frames'] or padding > 2:
        raise ValueError('Stereo conversion changed the original block timing')
    decoded = ima_layers.decode_blocks(encoded[60:], align)
    if len(decoded) != asset['decoded_frames']:
        raise ValueError('Stereo decoded duration differs from the previous cue')
    quality = layer_quality(source, decoded[:len(source)])
    actual_sdk = ima_layers.sdk_decode_blocks(encoded[60:], align, sdk, sdk_check)
    if not np.array_equal(actual_sdk, decoded):
        raise ValueError('Stereo decoder differs from actual pinned SDK samples')
    # Compare each channel against the independent, established mono encoder.
    # Stereo adds no codec degradation or hidden channel coupling.
    mono_proof = []
    for c in range(2):
        mono, mono_align, mono_padding = ima.encode_wav(source[:, c], 22050)
        independent = ima.decode_blocks(mono[60:], mono_align)
        if (mono_align*2 != align or mono_padding != padding
                or not np.array_equal(independent, decoded[:, c])):
            raise ValueError('Stereo layer differs from the established mono IMA codec')
        mono_proof.append(dict(channel=c, mono_block_align=mono_align,
            encoded_mono_sha256=digest(mono), decoded_pcm16le_sha256=digest(independent.astype('<i2').tobytes()),
            stereo_matches_independent_mono=True))
    mixed = decoded[:len(source)].astype(np.int32).sum(axis=1)
    error = old_pcm.astype(np.float64)-mixed
    noise = float(error@error)
    signal = old_pcm.astype(np.float64)
    mixed_snr = None if noise == 0 else 10*math.log10(float(signal@signal)/noise)
    if mixed_snr is not None and mixed_snr < 20:
        raise ValueError('Combined music codec quality fell below20dB')
    result = copy.deepcopy(asset)
    result.update(channels=2, block_align=align, bytes=len(encoded), sha256=digest(encoded),
        padding_frames=padding, decoded_frames=len(decoded),
        decoded_pcm16le_sha256=digest(decoded.tobytes()), source_pcm16le_sha256=digest(source.tobytes()),
        snr_db=mixed_snr, peak_error=int(np.max(np.abs(error))), mono_predecessor=copy.deepcopy(asset),
        channel_roles=['YM2151_FM', 'non_YM2151_including_OKI'],
        layer_sources=[fm_meta, rest_meta], layers_base_control_28=0,
        layer_quality=quality, original_mix_reconstruction=sum_proof,
        resampled_mix_reconstruction=converted_sum, independent_mono_codec=mono_proof,
        sdk_decoder_bit_exact=True, sdk_decoded_pcm16le_sha256=digest(actual_sdk.tobytes()))
    output.mkdir(parents=True, exist_ok=True)
    with (output/asset['filename']).open('xb') as target:
        target.write(encoded)
    return result


def catalog(assets, proof):
    lines = ['/* Generated by tools/audio/build_layers.py; FM/rest IMA stereo and unchanged original FX. */',
             'static const CnSoundAsset sound_assets[] = {']
    for a in assets:
        lines.append('    {0x%02x, %s, 0x%04x, %u, %u, %u, %uu, %uu, "%s", %u, %u},' %
            (a['command'], 'SOUND_FX' if a['kind'] == 'fx' else 'SOUND_MUSIC', a['voice_mask'],
             int(a['loop']), a['bits'], a['rate'], a['frames'], a['bytes'], a['filename'],
             a.get('block_align', 0), a['channels']))
    lines += ['};', '#define SOUND_ASSET_COUNT %du' % len(assets), '#define SOUND_RESIDENT_BYTES 0u',
              '#define SOUND_COPIED_POOL_BYTES %du' % proof['copied_pool_bytes'],
              '#define SOUND_COPIED_BOUND_BYTES %du' % proof['worst_required_bytes'], '']
    return '\n'.join(lines)


def build(args):
    if sha(args.baseline) != BASE_HASH:
        raise ValueError('Pinned pre-fix R13 manifest differs')
    baseline = json.loads(args.baseline.read_text())
    if (baseline['fx_count'], baseline['music_count']) != (60, 12):
        raise ValueError('Expected the exact60FX/12music baseline')
    analysis = json.loads(args.original_proof.read_text())
    if (analysis['status'] != 'PASS' or not analysis['boot']['field28_always_zero']
            or analysis['mame_sha256'] != MAME_HASH or analysis['rom_zip_sha256'] != ROM_HASH):
        raise ValueError('Original-driver base control level not proven')
    index = json.loads((args.captures/'index.json').read_text())
    codes = {a['hex'] for a in baseline['assets'] if a['kind'] == 'music'}
    if (index['manifest_sha256'] != BASE_HASH or set(index['music']) != codes
            or index['mame_sha256'] != MAME_HASH or index['rom_sha256'] != ROM_HASH
            or index['script_sha256'] != SCRIPT_HASH):
        raise ValueError('Complete original layer capture index differs')
    for asset in baseline['assets']:
        if asset['kind'] == 'fx' and sha(args.fx/asset['filename']) != asset['sha256']:
            raise ValueError('An unchanged FX input differs')
    if args.output.exists():
        raise ValueError('Expected a new asset output directory')
    args.output.mkdir(parents=True)
    assets = []
    for old in baseline['assets']:
        if old['kind'] == 'music':
            asset = build_music(old, args.masters, args.captures, args.sdk,
                                args.output/'sdk_decoder', args.output/'disc')
            print(json.dumps(dict(asset=asset['filename'], bytes=asset['bytes'],
                                  layer_snr_db=[q['snr_db'] for q in asset['layer_quality']],
                                  combined_snr_db=asset['snr_db'], sdk_exact=True)), flush=True)
        else:
            asset = copy.deepcopy(old)
            asset['channels'] = 1
            (args.output/'disc').mkdir(exist_ok=True)
            shutil.copy2(args.fx/asset['filename'], args.output/'disc'/asset['filename'])
        assets.append(asset)
    result = copy.deepcopy(baseline)
    # These lists describe current byte-preserved resources, so the changed
    # music is moved to the explicit predecessor record instead of mislabeled.
    preserved = {}
    for key in ('preserved_r05_payloads', 'preserved_r07_payloads'):
        preserved[key] = result[key]
        result[key] = [a for a in result[key] if a['filename'].startswith('F')]
    sdk_decoder = json.loads((args.output/'sdk_decoder/sdk_decode.json').read_text())
    result.update(format_version=5, assets=assets, total_disc_payload_bytes=sum(a['bytes'] for a in assets),
        min_stream_buffer_seconds=min(result['recommended_work_buffer_bytes']*(a['block_align']-7)
            /(a['rate']*a['block_align']) for a in assets if a['kind'] == 'music'),
        conversion='R13:60FX byte-identical. Twelve music cues are22050Hz stereo IMA: channel0 YM2151 FM, channel1 all other routes including OKI; both are centered by the Saturn backend. Original MAME0.276 driver/chip writes and fixed-gain master sums verified. Original cues, crops, frames, padding and loops preserved. No normalization or9d attenuation baked in.',
        r13_music_layers=dict(baseline_manifest='evidence/r13/audio_9d/baseline_manifest.json',
            baseline_manifest_sha256=BASE_HASH, previous_music_archive='evidence/r13/audio_9d/previous_music_payloads.zip',
            previous_music_archive_sha256=PREVIOUS_ZIP_HASH, historical_payload_lists=preserved,
            capture_index=CAPTURE_LABEL+'/index.json', capture_index_sha256=sha(args.captures/'index.json'),
            original_driver_proof='evidence/r13/audio_9d/original/analysis.json', original_driver_proof_sha256=sha(args.original_proof),
            sdk_audio_sha256=sha(args.sdk/'jo_engine/audio.c'),
            sdk_decoder_generated_source_sha256=sdk_decoder['generated_sha256'],
            sdk_decoder_extracted_source_sha256=sdk_decoder['extracted_sha256'],
            source_control_28=0, changed_music_files=sorted(a['filename'] for a in assets if a['kind'] == 'music'),
            preserved_fx_files=sorted(a['filename'] for a in assets if a['kind'] == 'fx'),
            builder_sha256=sha(__file__), stereo_codec_sha256=sha(Path(ima_layers.__file__)),
            mono_codec_sha256=sha(Path(ima.__file__))))
    (args.output/'catalog.inc').write_text(catalog(assets, result['fragmented_scsp_proof']))
    (args.output/'manifest.json').write_text(json.dumps(result, indent=2)+'\n')
    report = dict(utc=datetime.datetime.now(datetime.UTC).isoformat(), argv=sys.argv,
        baseline_manifest_sha256=BASE_HASH, manifest_sha256=sha(args.output/'manifest.json'),
        catalog_sha256=sha(args.output/'catalog.inc'), changed_music=12, unchanged_fx=60,
        payloads={a['filename']: {'bytes': a['bytes'], 'sha256': a['sha256']} for a in assets},
        sdk_decoder_receipt_sha256=sha(args.output/'sdk_decoder/sdk_decode.json'),
        original_proof_sha256=sha(args.original_proof), capture_index_sha256=sha(args.captures/'index.json'))
    (args.output/'build_layers_receipt.json').write_text(json.dumps(report, indent=2, sort_keys=True)+'\n')
    return result


def restore_base(audio, baseline, previous_music, output):
    """Restore the exact historical72 inputs before running the R06/R08 builders."""
    if sha(baseline) != BASE_HASH or sha(previous_music) != PREVIOUS_ZIP_HASH:
        raise ValueError('Pinned mono predecessor input differs')
    manifest = json.loads(baseline.read_text())
    payloads = {}
    with zipfile.ZipFile(previous_music) as archive:
        expected = {'disc/'+a['filename'] for a in manifest['assets'] if a['kind'] == 'music'}
        if set(archive.namelist()) != expected:
            raise ValueError('Mono predecessor archive contains unexpected members')
        for a in manifest['assets']:
            data = archive.read('disc/'+a['filename']) if a['kind'] == 'music' else (audio/'disc'/a['filename']).read_bytes()
            if len(data) != a['bytes'] or digest(data) != a['sha256']:
                raise ValueError('Historical payload differs: '+a['filename'])
            payloads[a['filename']] = data
    if output.exists():
        raise ValueError('Expected a new mono predecessor output directory')
    (output/'disc').mkdir(parents=True)
    for name, data in payloads.items():
        (output/'disc'/name).write_bytes(data)
    (output/'manifest.json').write_bytes(baseline.read_bytes())
    # The historical generator remains unchanged and owns the ten-field
    # catalogue. It is an intermediate input, never the final R13 catalogue.
    from extend_assets import catalog as historical_catalog
    generated = historical_catalog(manifest['assets'], manifest['fragmented_scsp_proof'])
    (output/'catalog.inc').write_text(generated.replace('tools/audio/extend_assets.py', 'tools/audio/phase_assets.py'))
    return manifest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest='command', required=True)
    render = commands.add_parser('build', help='Build the final eleven-field, two-layer R13 assets')
    for name in ('baseline', 'masters', 'captures', 'sdk', 'fx', 'original-proof', 'output'):
        render.add_argument('--'+name, type=Path, required=True)
    restore = commands.add_parser('restore-base', help='Restore mono predecessor inputs for the historical generators')
    restore.add_argument('--audio', type=Path, default=ROOT/'data/audio')
    restore.add_argument('--baseline', type=Path, default=ROOT/'evidence/r13/audio_9d/baseline_manifest.json')
    restore.add_argument('--previous-music', type=Path, default=ROOT/'evidence/r13/audio_9d/previous_music_payloads.zip')
    restore.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    if args.command == 'build':
        result = build(args)
    else:
        result = restore_base(args.audio, args.baseline, args.previous_music, args.output)
    print(json.dumps(dict(passed=True, music=result['music_count'], fx=result['fx_count'],
                          payload_bytes=result['total_disc_payload_bytes'])), flush=True)


if __name__ == '__main__':
    main()
