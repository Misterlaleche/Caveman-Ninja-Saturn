"""Acceptance must reject forged descriptions, cut tails and unsafe execution."""
import copy
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools/audio'))
import probe_cache
import validate_cache


class R08Acceptance(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.manifest = json.loads((ROOT / 'data/audio/manifest.json').read_text())
        cls.effect = next(a for a in cls.manifest['assets'] if a['command'] == 0x5a)

    def test_self_consistent_short_payload_cannot_replace_complete_original(self):
        asset = copy.deepcopy(self.effect)
        raw = (ROOT / 'data/audio/disc' / asset['filename']).read_bytes()
        cut = raw[:(asset['frames'] // 2) * 2]
        asset.update(frames=len(cut) // 2, bytes=len(cut),
                     duration=(len(cut) // 2) / asset['rate'],
                     sha256=hashlib.sha256(cut).hexdigest())
        with tempfile.TemporaryDirectory() as temp:
            assets = Path(temp)
            (assets / 'disc').mkdir()
            (assets / 'disc' / asset['filename']).write_bytes(cut)
            with self.assertRaisesRegex(ValueError, 'duration|frame|length'):
                validate_cache.fx_references(asset, assets)

    def test_short_reference_is_rejected_even_when_metadata_moves_its_end(self):
        refs, meta = validate_cache.fx_references(self.effect, ROOT / 'data/audio')
        refs['decoded'] = refs['decoded'][:len(refs['decoded']) // 2]
        meta['complete_native_frames'] = len(refs['decoded'])
        meta['reference_native_frames']['decoded'] = len(refs['decoded'])
        start = validate_cache.RATE
        native = np.zeros(start * 2 + len(refs['source']), np.float32)
        native[start:start + len(refs['decoded'])] = refs['decoded']
        with self.assertRaisesRegex(ValueError, 'reference|extent|length'):
            validate_cache.check_effect(native, self.effect, refs, meta, start)

    def test_resampling_rounding_keeps_both_complete_reference_extents(self):
        refs, meta = validate_cache.fx_references(self.effect, ROOT / 'data/audio')
        self.assertEqual((len(refs['source']), len(refs['decoded'])), (79760, 79762))
        start = validate_cache.RATE
        native = np.zeros(start * 2 + len(refs['decoded']), np.float32)
        native[start:start + len(refs['decoded'])] = refs['decoded']
        result = validate_cache.check_effect(native, self.effect, refs, meta, start)
        self.assertTrue(result['passed'])
        for kind, ref in refs.items():
            self.assertEqual(result['full_waveform'][kind]['samples'], len(ref))
        self.assertGreater(result['following_silence']['start'], start + max(map(len, refs.values())))

    def test_fixture_description_and_stale_application_source_are_rejected(self):
        self.assertTrue(hasattr(validate_cache, 'verify_fixture'),
                        'Missing independent fixture regeneration')
        with tempfile.TemporaryDirectory() as temp:
            source = Path(temp) / 'source'
            fixture = probe_cache.prepare(ROOT, source, effects=(0x1f, 0x5a))
            validate_cache.verify_fixture(fixture, ROOT)
            altered = copy.deepcopy(fixture)
            altered['original_inputs']['src/sound.c'] = '0' * 64
            with self.assertRaisesRegex(ValueError, 'fixture|Fixture|source'):
                validate_cache.verify_fixture(altered, ROOT)
            # Restore the copied normal main; introduce a real production edit.
            shutil.copyfile(ROOT / 'src/main.c', source / 'src/main.c')
            with (source / 'src/sound.c').open('a') as stream:
                stream.write('\n/* changed after the recorded native build */\n')
            with self.assertRaisesRegex(ValueError, 'fixture|Fixture|source'):
                validate_cache.verify_fixture(fixture, source)

    def test_native_telemetry_is_reextracted_from_the_retained_checkpoint(self):
        self.assertTrue(hasattr(validate_cache, 'verify_evidence'),
                        'Missing native checkpoint re-extraction')
        evidence = ROOT / 'evidence/r08/native/audio'
        prior = json.loads((evidence / 'validation.json').read_text())
        identity = prior['run_identity']
        if not Path(identity['checkpoint_path']).is_file():
            self.skipTest('Requires the retained private R08 native checkpoint/ELF/disc/WAV')
        run = Path(identity['wav_path']).parents[1]
        wav = Path(identity['wav_path'])
        state = json.loads((evidence / 'cache_state.json').read_text())
        fixture = json.loads((evidence / 'fixture.json').read_text())
        validate_cache.verify_evidence(run, wav, state, fixture, ROOT)
        altered = copy.deepcopy(state)
        altered['fx_cache']['evictions'] = 1
        with self.assertRaisesRegex(ValueError, 'checkpoint|telemetry|state'):
            validate_cache.verify_evidence(run, wav, altered, fixture, ROOT)
        altered = copy.deepcopy(state)
        altered['rows'][5]['cache_hits'] += 1
        with self.assertRaisesRegex(ValueError, 'checkpoint|telemetry|state'):
            validate_cache.verify_evidence(run, wav, altered, fixture, ROOT)

    def test_optimized_bound_renderer_stops_before_creating_output(self):
        script = ROOT / 'evidence/r08/phases/renderer_bound/verify_renderer_bound.py'
        with tempfile.TemporaryDirectory() as temp:
            temp = Path(temp)
            tape = temp / 'trailing.bin'
            # Deliberately wrong/trailing bytes; no input work should be done
            # when the interpreter has removed assertion guards.
            tape.write_bytes(bytes(520001))
            output = temp / 'result'
            result = subprocess.run([sys.executable, '-O', str(script), '--repo', str(ROOT),
                '--tape', str(tape), '--r05-reference', str(temp / 'no-reference'),
                '--previous-renderer', str(temp / 'no-previous'), '--out', str(output)],
                capture_output=True, text=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn('optimiz', result.stderr.lower())
            self.assertFalse(output.exists())

    def test_safe_campaign_oracle_rejects_damaged_tapes_under_optimized_python(self):
        script = ROOT / 'tools/stages/verify_campaign.py'
        self.assertTrue(script.is_file(), 'Missing protected campaign-oracle entry point')
        with tempfile.TemporaryDirectory() as temp:
            temp = Path(temp)
            for size in (519999, 520000, 520001, 520004):
                tape = temp / 'invalid.bin'
                tape.write_bytes(bytes(size))
                output = temp / 'result'
                result = subprocess.run([sys.executable, '-O', str(script),
                    '--baseline', str(temp / 'missing-baseline'), '--tape', str(tape),
                    '--out', str(output)], capture_output=True, text=True,
                    env=dict(os.environ, PYTHONOPTIMIZE='1'))
                self.assertNotEqual(result.returncode, 0)
                self.assertIn('canonical', result.stderr.lower())
                self.assertFalse(output.exists())

    def test_phase_manifest_and_payloads_are_identical_across_blas_threads(self):
        command = ('import sys; from pathlib import Path; '
                   'sys.path.insert(0,"tools/audio"); import phase_assets; '
                   'phase_assets.build(Path("data/audio"), '
                   'Path("evidence/r08/audio/original_driver_captures.zip"),Path(sys.argv[1]))')
        for threads in ('1', '4'):
            with tempfile.TemporaryDirectory() as temp:
                output = Path(temp) / 'audio'
                result = subprocess.run([sys.executable, '-c', command, str(output)], cwd=ROOT,
                    capture_output=True, text=True,
                    env=dict(os.environ, OPENBLAS_NUM_THREADS=threads, OMP_NUM_THREADS=threads))
                self.assertEqual(result.returncode, 0, result.stderr)
                for name in ('manifest.json', 'catalog.inc'):
                    self.assertEqual((output / name).read_bytes(),
                                     (ROOT / 'data/audio' / name).read_bytes(), (threads, name))
                for asset in self.manifest['assets']:
                    actual = (output / 'disc' / asset['filename']).read_bytes()
                    self.assertEqual(hashlib.sha256(actual).hexdigest(), asset['sha256'])


if __name__ == '__main__':
    unittest.main()
