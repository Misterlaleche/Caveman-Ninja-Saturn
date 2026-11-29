"""Reject PCM catalogues that can fit live bytes but overwrite active gaps."""
import copy
import json
from pathlib import Path
import sys
import tempfile
import unittest

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools/audio'))
from fx_budget import prove
import extend_assets

class FxBudget(unittest.TestCase):
    @staticmethod
    def asset(code,mask,frames=50000):
        return dict(command=code,kind='fx',voice_mask=mask,rate=22050,bits=16,frames=frames,bytes=frames*2)

    def test_live_total_alone_cannot_prove_fragmented_placement(self):
        assets=[self.asset(i+1,1<<(12+i)) for i in range(4)]
        self.assertLess(sum(a['bytes'] for a in assets),454624)
        with self.assertRaisesRegex(ValueError,'Unsafe fragmented'):prove(assets)

    def test_overlapping_masks_never_count_as_other_active_intervals(self):
        assets=[self.asset(1,0x1000),self.asset(2,0x1000),self.asset(3,0x2000)]
        proof=prove(assets)
        self.assertEqual(proof['max_simultaneous_channels'],2)
        self.assertEqual(proof['worst_required_bytes'],300000)

    def test_sample_counter_and_unrepresentable_mask_rejected(self):
        for bad in (self.asset(1,0x1000,65536),self.asset(1,0x1001)):
            with self.assertRaisesRegex(ValueError,'Invalid PCM'):prove([bad])

    def test_actual_catalogue_has_a_bound_for_every_arrival(self):
        manifest=json.loads((ROOT/'data/audio/manifest.json').read_text())
        actual=prove(manifest['assets'])
        self.assertEqual(actual,manifest['fragmented_scsp_proof'])
        self.assertEqual(len(actual['per_asset']),42)
        self.assertEqual(actual['worst_required_bytes'],447872)
        self.assertEqual(actual['headroom_bytes'],6752)

    def test_incremental_builder_reproduces_all_payloads_and_metadata(self):
        with tempfile.TemporaryDirectory(prefix='cninja_r06_audio_rebuild_') as tmp:
            out=Path(tmp)
            extend_assets.build(ROOT/'data/audio',ROOT/'evidence/r06/audio/original_driver_captures.zip',out)
            for name in ('catalog.inc','manifest.json'):
                self.assertEqual((out/name).read_bytes(),(ROOT/'data/audio'/name).read_bytes())
            for path in (ROOT/'data/audio/disc').iterdir():
                self.assertEqual((out/'disc'/path.name).read_bytes(),path.read_bytes(),path.name)

    def test_untrusted_capture_input_cannot_partially_replace_output(self):
        with tempfile.TemporaryDirectory(prefix='cninja_r06_audio_bad_archive_') as tmp:
            path=Path(tmp);bad=path/'bad.zip';bad.write_bytes(b'not the captured archive')
            out=path/'out'
            with self.assertRaisesRegex(ValueError,'Capture archive differs'):
                extend_assets.build(ROOT/'data/audio',bad,out)
            self.assertFalse(out.exists())

if __name__=='__main__':unittest.main()
