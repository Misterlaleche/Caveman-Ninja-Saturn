"""Asset-bank contract tests using independent byte and bank-select fixtures."""

import ctypes
import json
from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
REGIONS = (("chars", 4096, 32), ("tiles1", 4096, 128),
           ("tiles2", 8192, 128), ("sprites1", 16384, 128))


class AssetPackTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.work = Path(self.temp.name)
        self.decoded = self.work / "decoded"
        self.decoded.mkdir()
        for name, count, size in REGIONS:
            data = bytearray(count * size)
            # These deliberately nonzero fixtures catch an incorrect source ID.
            for code, value in ((0, 0x12), (2, 0x34), (3, 0x56), (10, 0x78)):
                data[code * size:(code + 1) * size] = bytes([value]) * size
            if name == "tiles2":
                data[4096 * size:4097 * size] = bytes([0x9A]) * size
            (self.decoded / (name + ".4bpp")).write_bytes(data)

    def pack(self, usage=None, snapshot=None, extra=()):
        cmd = [sys.executable, str(ROOT / "tools/pack_assets.py"),
               "--decoded", str(self.decoded), "--out", str(self.work / "ASSET.BIN"),
               "--report", str(self.work / "report.json")]
        if usage is not None:
            source = self.work / "usage.json"
            source.write_text(json.dumps(usage))
            cmd += ["--usage", str(source)]
        if snapshot is not None:
            source = self.work / "frame.json"
            source.write_text(json.dumps(snapshot))
            cmd += ["--snapshot", str(source)]
        return subprocess.run(cmd + list(extra), capture_output=True, text=True)

    def test_selected_original_ids_keep_their_exact_linear_pixels(self):
        result = self.pack({"chars": [3, 0, 3], "tiles1": [2],
                            "tiles2": [4096], "sprites1": [10]})
        self.assertEqual(result.returncode, 0, result.stderr)
        bank = (self.work / "ASSET.BIN").read_bytes()
        self.assertEqual(bank[:8], b"CNJAS01\0")
        self.assertEqual(struct.unpack_from(">I", bank, 12)[0], len(bank))
        expected_ids = ((0, 3), (2,), (4096,), (10,))
        expected_pixels = ((0x12, 0x56), (0x34,), (0x9A,), (0x78,))
        for region, (_, universe, size) in enumerate(REGIONS):
            declared, tile_size, count, ids, payload, length = struct.unpack_from(
                ">6I", bank, 32 + 24 * region)
            self.assertEqual((declared, tile_size, count, length),
                             (universe, size, len(expected_ids[region]),
                              size * len(expected_ids[region])))
            self.assertEqual(struct.unpack_from(">" + "H" * count, bank, ids),
                             expected_ids[region])
            for slot, value in enumerate(expected_pixels[region]):
                self.assertEqual(bank[payload + slot * size:payload + (slot + 1) * size],
                                 bytes([value]) * size)

    def test_all_chars_keeps_the_full_region_and_other_explicit_selections(self):
        result = self.pack({"chars": [3], "tiles1": [2], "sprites1": [10]},
                           extra=("--all-chars",))
        self.assertEqual(result.returncode, 0, result.stderr)
        bank = (self.work / "ASSET.BIN").read_bytes()
        universe, tile_size, count, ids, payload, length = struct.unpack_from(
            ">6I", bank, 32)
        self.assertEqual((universe, tile_size, count, length), (4096, 32, 4096, 131072))
        self.assertEqual(struct.unpack_from(">4096H", bank, ids), tuple(range(4096)))
        self.assertEqual(bank[payload:payload + length],
                         (self.decoded / "chars.4bpp").read_bytes())
        report = json.loads((self.work / "report.json").read_text())
        self.assertTrue(report["all_chars"])
        self.assertEqual(report["regions"]["tiles1"]["ids"], [2])
        self.assertEqual(report["regions"]["tiles2"]["ids"], [])
        self.assertEqual(report["regions"]["sprites1"]["ids"], [10])
        self.assertEqual(report["budgets"]["bank_bytes"], 640 * 1024)
        self.assertEqual(report["usage_inputs"][0]["file"], str(self.work / "usage.json"))
        self.assertEqual(len(report["usage_inputs"][0]["sha256"]), 64)

    def test_snapshot_respects_disabled_planes_bank_select_and_sprite_chain(self):
        maps = [[0] * 2048 for _ in range(4)]
        maps[0][0] = 3
        maps[1][0] = 0xA002
        maps[2][0] = 0xB000
        maps[3][0] = 0xCABC  # Disabled: this ID must not consume the bank.
        sprites = [0] * 1024
        sprites[:4] = [0x0200, 10, 0x00F0, 0]  # Two codes: 10 and 11.
        result = self.pack(snapshot={
            "ctrl": [[0, 0, 0, 0, 0, 0x8080, 0x0080, 0],
                     [0, 0, 0, 0, 0, 0x0080, 0, 0]],
            "map": maps, "display": sprites, "ticks": 0})
        self.assertEqual(result.returncode, 0, result.stderr)
        report = json.loads((self.work / "report.json").read_text())
        self.assertEqual(report["regions"]["chars"]["ids"], [0, 3])
        self.assertEqual(report["regions"]["tiles1"]["ids"], [0, 2])
        self.assertEqual(report["regions"]["tiles2"]["ids"], [4096])
        self.assertEqual(report["regions"]["sprites1"]["ids"], [0, 10, 11])

    def test_memory_overflow_fails_without_silently_dropping_assets(self):
        result = self.pack({"chars": [0], "tiles1": [0], "tiles2": [], "sprites1": []},
                           extra=("--max-bytes", "128"))
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("budget", result.stderr.lower())
        self.assertFalse((self.work / "ASSET.BIN").exists())

    def test_vdp2_capacity_is_checked_separately_from_main_ram(self):
        result = self.pack({"chars": [], "tiles1": list(range(2048)),
                            "tiles2": [0], "sprites1": []})
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("vdp2", result.stderr.lower())
        self.assertFalse((self.work / "ASSET.BIN").exists())

    def test_wrong_decoded_length_is_rejected_before_output(self):
        (self.decoded / "chars.4bpp").write_bytes(b"\x12")
        result = self.pack({"chars": [0]})
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("chars.4bpp", result.stderr)
        self.assertFalse((self.work / "ASSET.BIN").exists())

    def test_out_of_range_id_is_not_wrapped_into_another_asset(self):
        result = self.pack({"tiles2": [8192]})
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("8192", result.stderr)

    def test_native_reader_preserves_lookup_and_rejects_damaged_bank(self):
        image = bytearray((self.decoded / "tiles1.4bpp").read_bytes())
        image[256:384] = bytes(range(128))
        (self.decoded / "tiles1.4bpp").write_bytes(image)
        result = self.pack({"chars": [0, 3, 4095], "tiles1": [2, 4095],
                            "tiles2": [8191], "sprites1": [16383]})
        self.assertEqual(result.returncode, 0, result.stderr)
        library = self.work / "assets.so"
        build = subprocess.run(["cc", "-std=c11", "-Wall", "-Wextra", "-Werror",
                                "-shared", "-fPIC", "-I", str(ROOT / "src"),
                                str(ROOT / "src/assets.c"), "-o", str(library)],
                               capture_output=True, text=True)
        self.assertEqual(build.returncode, 0, build.stderr)
        native = ctypes.CDLL(str(library))
        native.assets_init.argtypes = (ctypes.c_void_p, ctypes.c_uint)
        native.assets_init.restype = ctypes.c_bool
        native.assets_slot.argtypes = (ctypes.c_uint, ctypes.c_uint)
        native.assets_slot.restype = ctypes.c_int
        native.assets_tile.argtypes = (ctypes.c_uint, ctypes.c_uint)
        native.assets_tile.restype = ctypes.POINTER(ctypes.c_ubyte)
        native.assets_count.argtypes = (ctypes.c_uint,)
        native.assets_count.restype = ctypes.c_uint
        missing = (ctypes.c_ubyte * 4096).in_dll(native, "cn_asset_missing_ids")
        class Stats(ctypes.Structure):
            _fields_ = [(name, ctypes.c_uint) for name in
                        ("bank_bytes", "requests", "misses", "last_kind", "last_code", "error", "ready")]
        native.assets_stats.restype = ctypes.POINTER(Stats)
        self.assertTrue(hasattr(native, "assets_copy_cells"), "VDP2 cell conversion is absent")
        native.assets_copy_cells.argtypes = (ctypes.c_uint, ctypes.c_uint, ctypes.c_void_p)
        native.assets_copy_cells.restype = ctypes.c_bool
        original = (self.work / "ASSET.BIN").read_bytes()
        bank = ctypes.create_string_buffer(original)
        self.assertTrue(native.assets_init(bank, len(original)))
        self.assertEqual(bytes(missing), bytes(4096))
        self.assertEqual(native.assets_slot(0, 3), 1)
        self.assertEqual(bytes(native.assets_tile(0, 1)[:32]), bytes([0x56]) * 32)
        self.assertEqual(native.assets_slot(0, 2), -1)
        self.assertEqual(native.assets_slot(4, 0), -1)
        stats = native.assets_stats().contents
        self.assertEqual((stats.requests, stats.misses, stats.last_kind, stats.last_code),
                         (3, 2, 4, 0))
        self.assertEqual(bytes(missing), b"\x04" + bytes(4095))
        # Exercise every original ID, including each region's last ID, so a
        # dense native index cannot alias an absent graphic or another region.
        expected = ({0: 0, 3: 1, 4095: 2}, {2: 0, 4095: 1},
                    {8191: 0}, {16383: 0})
        for kind, (_, universe, _) in enumerate(REGIONS):
            for code in range(universe):
                self.assertEqual(native.assets_slot(kind, code),
                                 expected[kind].get(code, -1), (kind, code))
            self.assertEqual(native.assets_slot(kind, universe), -1)
        expected_missing = bytearray(b"\xff" * 4096)
        region_base = 0
        for kind, (_, universe, _) in enumerate(REGIONS):
            for code in expected[kind]:
                bit = region_base + code
                expected_missing[bit >> 3] &= ~(1 << (bit & 7))
            region_base += universe
        self.assertEqual(bytes(missing), bytes(expected_missing))
        cells = (ctypes.c_ubyte * 128)()
        self.assertTrue(native.assets_copy_cells(1, 0, cells))
        self.assertEqual(bytes(cells[:32]), bytes([
            0, 1, 2, 3, 8, 9, 10, 11, 16, 17, 18, 19, 24, 25, 26, 27,
            32, 33, 34, 35, 40, 41, 42, 43, 48, 49, 50, 51, 56, 57, 58, 59]))
        self.assertEqual(bytes(cells[32:40]), bytes([4, 5, 6, 7, 12, 13, 14, 15]))
        self.assertEqual(bytes(cells[64:72]), bytes([64, 65, 66, 67, 72, 73, 74, 75]))
        self.assertEqual(bytes(cells[96:104]), bytes([68, 69, 70, 71, 76, 77, 78, 79]))
        # A successful replacement must revoke the old ID as well as publish
        # the new one. The caller keeps both buffers alive during this test.
        replacement = bytearray(original)
        ids_offset = struct.unpack_from(">I", original, 32 + 12)[0]
        struct.pack_into(">H", replacement, ids_offset + 2, 4)
        other = ctypes.create_string_buffer(bytes(replacement))
        self.assertTrue(native.assets_init(other, len(replacement)))
        self.assertEqual(bytes(missing), bytes(4096))
        self.assertEqual(native.assets_slot(0, 3), -1)
        self.assertEqual(native.assets_slot(0, 4), 1)
        self.assertEqual(bytes(missing), b"\x08" + bytes(4095))
        # A payload outside the file must fail before a pointer is published.
        damaged = bytearray(original)
        struct.pack_into(">I", damaged, 32 + 16, 0xFFFFFFE0)
        invalid = ctypes.create_string_buffer(bytes(damaged))
        self.assertFalse(native.assets_init(invalid, len(damaged)))
        self.assertEqual(bytes(missing), bytes(4096))
        self.assertEqual(native.assets_count(0), 0)
        self.assertEqual(native.assets_slot(0, 3), -1)
        # Duplicate original IDs must not make resource lookup ambiguous.
        damaged = bytearray(original)
        ids_offset = struct.unpack_from(">I", damaged, 32 + 12)[0]
        struct.pack_into(">H", damaged, ids_offset + 2, 0)
        invalid = ctypes.create_string_buffer(bytes(damaged))
        self.assertFalse(native.assets_init(invalid, len(damaged)))


if __name__ == "__main__":
    unittest.main()
