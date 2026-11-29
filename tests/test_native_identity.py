"""Bind native observations to the exact CUE target and ELF, including changes."""
import hashlib
import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from run_mednafen import disc_identity, launched_inputs_unchanged, verify_build_identity


class NativeIdentityTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.cue = self.root / "CNINJA_R04.cue"
        self.elf = self.root / "CNINJA_R04.elf"
        self.bin = self.root / "actual image.bin"
        self.cue.write_text('FILE "actual image.bin" BINARY\n  TRACK 01 MODE1/2352\n    INDEX 01 00:00:00\n')
        self.elf.write_bytes(b"exact linked executable")
        self.bin.write_bytes(b"launched image")
        (self.root / "CNINJA_R04.bin").write_bytes(b"stale same-stem image")
        self.identity = disc_identity(self.cue, self.elf)

    def test_follows_actual_cue_target_and_rejects_multiple_files(self):
        self.assertEqual(self.identity["bin_sha256"], hashlib.sha256(b"launched image").hexdigest())
        self.assertEqual(self.identity["bin_path"], str(self.bin))
        self.assertTrue(launched_inputs_unchanged(self.identity, self.cue, self.elf))
        self.cue.write_text(self.cue.read_text() + 'FILE "second.bin" BINARY\n')
        with self.assertRaises(ValueError):
            disc_identity(self.cue, self.elf)
        self.assertFalse(launched_inputs_unchanged(self.identity, self.cue, self.elf))

    def test_each_input_change_or_removal_invalidates_the_evidence(self):
        for path in (self.cue, self.bin, self.elf):
            original = path.read_bytes()
            path.write_bytes(original + b"\n")
            self.assertFalse(launched_inputs_unchanged(self.identity, self.cue, self.elf), path)
            path.write_bytes(original)
            path.unlink()
            self.assertFalse(launched_inputs_unchanged(self.identity, self.cue, self.elf), path)
            path.write_bytes(original)

    def test_build_receipt_rejects_a_compatible_but_stale_disc(self):
        self.assertFalse(verify_build_identity(self.identity, self.elf))
        artifacts = {"CNINJA_R04." + suffix: {"sha256": self.identity[suffix + "_sha256"]}
                     for suffix in ("cue", "bin", "elf")}
        receipt = self.root / "build_receipt.json"
        receipt.write_text(json.dumps({"artifacts": artifacts}))
        self.assertTrue(verify_build_identity(self.identity, self.elf))
        for suffix in ("cue", "bin", "elf"):
            stale = dict(self.identity)
            stale[suffix + "_sha256"] = "0" * 64
            with self.assertRaises(ValueError):
                verify_build_identity(stale, self.elf)


if __name__ == "__main__":
    unittest.main()
