"""Failure cases that must not be accepted as a working Saturn deliverable."""
from pathlib import Path
import struct
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from verify_elf import verify_elf
from run_mednafen import acceptance


class BuildChecks(unittest.TestCase):
    def test_raw_must_match_elf(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            header = bytearray(0x100)
            header[:7] = b"\x7fELF\x01\x02\x01"
            struct.pack_into(">HHI", header, 16, 2, 42, 1)
            struct.pack_into(">II", header, 24, 0x06004000, 52)
            struct.pack_into(">HHH", header, 40, 52, 32, 1)
            code = bytes.fromhex("d002e0102100e0012100000b0009")
            struct.pack_into(">8I", header, 52, 1, 0x100, 0x06004000,
                             0x06004000, len(code), len(code) + 32, 5, 4)
            elf, raw = root / "a.elf", root / "a.raw"
            elf.write_bytes(header + code)
            raw.write_bytes(code)
            self.assertTrue(verify_elf(elf, raw)["raw_matches_elf"])
            for invalid in (b"", code[:-1], bytes([code[0] ^ 1]) + code[1:], code + b"\0"):
                raw.write_bytes(invalid)
                with self.assertRaises(ValueError):
                    verify_elf(elf, raw)

    def test_native_run_requires_clean_exit_and_target(self):
        sample = {"application_loaded": True,
                  "runtime": {"status": 4, "error": 0, "ticks": 1200}}
        self.assertTrue(acceptance([sample], 0, 1200)["passed"])
        self.assertFalse(acceptance([sample], -11, 1200)["passed"])
        self.assertFalse(acceptance([sample], 0, 1201)["passed"])
        self.assertFalse(acceptance([], 0, 1200)["passed"])
        failure = {"application_loaded": True,
                   "runtime": {"status": 255, "error": 8, "ticks": 1200}}
        self.assertFalse(acceptance([sample, failure], 0, 1200)["passed"])

    def test_strict_native_video_gate_requires_measured_evidence(self):
        sample = {"application_loaded": True,
                  "runtime": {"status": 4, "error": 0, "ticks": 1200},
                  "video": {"ready": 1, "command_drops": 0, "missing_resources": 0,
                            "unsupported_seen": 0, "stale_views": 0},
                  "assets": {"ready": 1, "error": 0, "misses": 0},
                  "hardware_video": {"active_width": 320, "active_height": 240, "InterlaceMode": 0}}
        self.assertTrue(acceptance([sample], 0, 1200, True)["passed"])
        sample["video"]["missing_resources"] = 1
        self.assertFalse(acceptance([sample], 0, 1200, True)["passed"])
        sample["video"]["missing_resources"] = 0
        del sample["hardware_video"]
        self.assertFalse(acceptance([sample], 0, 1200, True)["passed"])


if __name__ == "__main__":
    unittest.main()
