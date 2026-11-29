"""Later phases must dispatch their original effects from real catalogue data."""
import hashlib
import importlib.util
import io
import json
from pathlib import Path
import sys
import unittest
import wave
import zipfile
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
REQUIRED = {0x1f, 0x26, 0x29, 0x30, 0x3c, 0x3d, 0x43, 0x52, 0x53,
            0x54, 0x5a, 0x5b, 0x5d, 0x5e, 0x5f, 0x60, 0x63, 0x64}


class PhaseAudioTests(unittest.TestCase):
    def test_natural_later_phase_effects_have_real_payloads(self):
        manifest = json.loads((ROOT / 'data/audio/manifest.json').read_text())
        effects = {a['command']: a for a in manifest['assets'] if a['kind'] == 'fx'}
        missing = sorted(REQUIRED - effects.keys())
        self.assertEqual(missing, [], 'Missing phase effects: ' +
                         ' '.join(f'{code:02X}' for code in missing))
        for code in REQUIRED:
            self.assertEqual(effects[code]['bits'], 16)
            data = (ROOT / 'data/audio/disc' / effects[code]['filename']).read_bytes()
            self.assertTrue(any(data), f'Silent substitute for effect {code:02X}')
            self.assertEqual((len(data), hashlib.sha256(data).hexdigest()),
                             (effects[code]['bytes'], effects[code]['sha256']))

    def test_long_phase_effect_retains_pcm16_decay_within_full_catalogue_budget(self):
        manifest = json.loads((ROOT / 'data/audio/manifest.json').read_text())
        effect = next(a for a in manifest['assets'] if a['command'] == 0x5a)
        self.assertEqual((effect['rate'], effect['bits'], effect['frames']), (16000, 16, 28937))
        self.assertEqual(effect['sha256'],
                         '7d9a7fcfe2f9d1d1ffc00741bf1ebc6dab3ba71e0c298b68df715a7bb185ba8c')
        self.assertGreater(effect['resample_roundtrip_snr_db'], 13)
        self.assertLess(effect['source_spectral_energy_above_nyquist_percent'], 4.9)
        proof = manifest['fragmented_scsp_proof']
        self.assertEqual((proof['subsets_enumerated'], proof['max_simultaneous_channels']), (6090, 3))
        self.assertEqual((proof['worst_required_bytes'], proof['headroom_bytes']), (452544, 2080))

    def test_all_prepared_phase_effects_preserve_original_decay_bins(self):
        sys.path.insert(0, str(ROOT / 'tools/audio'))
        import validate_cache
        manifest = json.loads((ROOT / 'data/audio/manifest.json').read_text())
        for asset in manifest['assets']:
            if asset['command'] not in REQUIRED:
                continue
            refs, meta = validate_cache.fx_references(asset, ROOT / 'data/audio')
            start = validate_cache.RATE
            native = np.zeros(start + len(refs['decoded']) + start, np.float32)
            native[start:start + len(refs['decoded'])] = refs['decoded']
            result = validate_cache.check_effect(native, asset, refs, meta, start)
            self.assertTrue(result['passed'], f"Lost original decay in {asset['command']:02X}")

    def reader(self,name='read_capture'):
        path = ROOT / 'tools/audio/phase_assets.py'
        self.assertTrue(path.is_file(), 'Missing original-driver phase capture reader')
        sys.path.insert(0, str(path.parent))
        spec = importlib.util.spec_from_file_location('phase_assets', path)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        self.assertTrue(hasattr(module,name), 'Missing phase PCM encoder')
        return getattr(module,name)

    def test_signed_pcm_quantization_and_big_endian_encoding(self):
        samples=np.array([-32768,-1024,-256,-128,0,128,256,1024,32767],dtype=np.int16)
        encode=self.reader('encode_pcm')
        decoded,payload,snr=encode(samples,44100,8)
        self.assertEqual(payload,bytes.fromhex('80fcff00000001047f'))
        self.assertEqual(decoded.tolist(),[-32768,-1024,-256,0,0,0,256,1024,32512])
        self.assertGreater(snr,35)
        decoded,payload,snr=encode(samples,44100,16)
        self.assertEqual(payload,bytes.fromhex('8000fc00ff00ff8000000080010004007fff'))
        self.assertIsNone(snr)
        for bits in (4,24,True):
            with self.assertRaises(ValueError):encode(samples,44100,bits)

    def source_members(self):
        # Actual original-driver fixture, not a synthesized successful capture.
        with zipfile.ZipFile(ROOT / 'evidence/r06/audio/original_driver_captures.zip') as source:
            return {name: source.read('masters/cmd17/' + name)
                    for name in ('receipt.json', 'commands.tsv', 'source.lua', 'out.wav')}

    def read_members(self, members):
        stream = io.BytesIO()
        with zipfile.ZipFile(stream, 'w') as target:
            for name, data in members.items():
                target.writestr('masters/cmd17/' + name, data)
        with zipfile.ZipFile(stream) as archive:
            return self.reader()(archive, 0x17)

    def test_capture_preserves_independently_measured_complete_tail(self):
        samples, metadata = self.read_members(self.source_members())
        self.assertEqual(len(samples), 13733)
        self.assertEqual(metadata['capture_start_sample'], 68166)
        self.assertEqual(metadata['master_end_sample'], 81899)
        self.assertEqual(metadata['retained_tail_samples'], 882)
        self.assertFalse(any(samples[-882:]))

    def test_modified_audio_cpu_wrong_driver_and_wrong_command_are_rejected(self):
        for field, value in (('audio_cpu_modified', True), ('mame_sha256', '0' * 64),
                             ('script_sha256', '0' * 64), ('rom_sha256', '0' * 64)):
            members = self.source_members()
            receipt = json.loads(members['receipt.json'])
            receipt[field] = value
            members['receipt.json'] = json.dumps(receipt).encode()
            with self.assertRaises(ValueError, msg=field):
                self.read_members(members)
        members = self.source_members()
        members['commands.tsv'] = members['commands.tsv'].replace(b'\t17\t', b'\t26\t')
        with self.assertRaises(ValueError):
            self.read_members(members)

    def test_tampered_and_truncated_waveforms_are_rejected(self):
        members = self.source_members()
        members['out.wav'] = members['out.wav'][:-100]
        with self.assertRaises(ValueError):
            self.read_members(members)
        members = self.source_members()
        with wave.open(io.BytesIO(members['out.wav']), 'rb') as source:
            params = source.getparams()
            pcm = source.readframes(80000)  # Before the real effect tail ends.
        out = io.BytesIO()
        with wave.open(out, 'wb') as target:
            target.setparams(params)
            target.writeframes(pcm)
        members['out.wav'] = out.getvalue()
        receipt = json.loads(members['receipt.json'])
        receipt['wav_sha256'] = hashlib.sha256(members['out.wav']).hexdigest()
        members['receipt.json'] = json.dumps(receipt).encode()
        with self.assertRaisesRegex(ValueError, 'tail|incomplete'):
            self.read_members(members)

    def test_all_54_existing_payloads_are_preserved(self):
        frozen = ROOT / 'evidence/r08/audio/r07_manifest.json'
        self.assertTrue(frozen.is_file(), 'Missing independent R07 payload inventory')
        raw = frozen.read_bytes()
        self.assertEqual(hashlib.sha256(raw).hexdigest(),
                         '906052f1e264691ea437c01aca54234a48231905789add0ffa84e9f7f4ea6ed9')
        assets = json.loads(raw)['assets']
        self.assertEqual(len(assets), 54)
        current = {a['command']: a for a in
                   json.loads((ROOT / 'data/audio/manifest.json').read_text())['assets']}
        for asset in assets:
            self.assertEqual(current[asset['command']], asset)
            data = (ROOT / 'data/audio/disc' / asset['filename']).read_bytes()
            self.assertEqual((len(data), hashlib.sha256(data).hexdigest()),
                             (asset['bytes'], asset['sha256']), asset['filename'])


if __name__ == '__main__':
    unittest.main()
