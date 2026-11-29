"""Reproduce original controller inputs; reject damaged accepted prefixes."""
import hashlib
import importlib.util
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / 'tools/stages/campaign_tape.py'
PREFIX = ROOT / 'evidence/r06/phases/campaign_round3_pads.bin'


class CampaignTapeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if not SCRIPT.is_file():
            return
        spec = importlib.util.spec_from_file_location('campaign_tape', SCRIPT)
        cls.module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(cls.module)

    def extender(self):
        self.assertTrue(SCRIPT.is_file(), 'Missing deterministic campaign input extender')
        return self.module.extend

    def test_complete_route_matches_independently_observed_tape(self):
        prefix = PREFIX.read_bytes()
        tape = self.extender()(prefix, 130000)
        self.assertEqual(len(tape), 520000)
        self.assertEqual(tape[:168000], prefix)
        self.assertEqual(hashlib.sha256(tape).hexdigest(),
                         '365f96a4e61761c0630e2ca95cd639703aa3fc9415907a954f3b22ce4439d2cc')

    def test_button_edges_use_global_tick_and_big_endian_system_word(self):
        tape = self.extender()(PREFIX.read_bytes(), 42061)
        for tick, expected in ((42000, '6767fff7'), (42003, '7777fff7'),
                               (42004, 'f7f7fff7'), (42005, 'd7d7fff7'),
                               (42060, '7777fff4')):
            self.assertEqual(tape[tick*4:tick*4+4].hex(), expected, tick)

    def test_damaged_partial_and_wrong_prefix_are_rejected(self):
        extend = self.extender()
        prefix = PREFIX.read_bytes()
        for bad in (b'', prefix[:-1], prefix + b'\0', b'\0' * len(prefix),
                    bytes([prefix[0] ^ 1]) + prefix[1:]):
            with self.assertRaises(ValueError):
                extend(bad, 130000)

    def test_invalid_tick_count_is_rejected_and_unchanged_prefix_is_allowed(self):
        extend = self.extender()
        prefix = PREFIX.read_bytes()
        self.assertEqual(extend(prefix, 42000), prefix)
        for ticks in (41999, -1, 0, 1000001, 42000.5, True):
            with self.assertRaises(ValueError):
                extend(prefix, ticks)

    def test_cli_preserves_existing_inputs_and_outputs(self):
        self.extender()
        before = PREFIX.read_bytes()
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / 'pads.bin'
            args = [sys.executable, str(SCRIPT), '--prefix', str(PREFIX),
                    '--ticks', '42061', '--output', str(out)]
            result = subprocess.run(args, capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            expected = out.read_bytes()
            result = subprocess.run(args, capture_output=True, text=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(out.read_bytes(), expected)
            self.assertEqual(PREFIX.read_bytes(), before)


if __name__ == '__main__':
    unittest.main()
