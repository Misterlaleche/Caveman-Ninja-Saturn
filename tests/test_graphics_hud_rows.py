"""Compare actual VDP1 glyph strips to the independent DECO pixel sampler."""
from array import array
import ctypes
from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import unittest

from test_graphics_stream import fixture
from test_graphics_video import write_headers

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from reference_video import _draw_playfield


class HudRowScrollTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.directory = tempfile.TemporaryDirectory()
        cls.addClassCleanup(cls.directory.cleanup)
        work = Path(cls.directory.name)
        write_headers(work)
        library = work / "hud.so"
        result = subprocess.run(["cc", "-std=c11", "-O2", "-Wall", "-Wextra", "-Werror", "-shared", "-fPIC",
                                 "-I", str(work), "-I", str(ROOT / "src"),
                                 str(ROOT / "tests/graphics_video_harness.c"), str(ROOT / "src/assets.c"),
                                 "-o", str(library)], capture_output=True, text=True)
        if result.returncode:
            raise AssertionError(result.stderr)
        cls.native = ctypes.CDLL(str(library))
        cls.native.graphics_hud_init.argtypes = (ctypes.c_void_p, ctypes.c_uint)
        cls.native.graphics_hud_init.restype = ctypes.c_int
        cls.native.graphics_hud_draw.argtypes = (ctypes.c_void_p,) * 5
        source = bytearray(fixture())
        # Transparent glyph0; every other fixture glyph has asymmetric pixels.
        source[2048:2080] = bytes(32)
        for code in range(1, 4):
            for row in range(8):
                for pair in range(4):
                    left = (code * 3 + row * 5 + pair * 14) % 16
                    right = (code * 3 + row * 5 + pair * 14 + 7) % 16
                    source[2048 + code * 32 + row * 4 + pair] = (left << 4) | right
        cls.graphics = {"chars": bytes(source[2048:2048 + 4096 * 32])}
        cls.source = ctypes.create_string_buffer(bytes(source))
        if not cls.native.graphics_hud_init(cls.source, len(source)):
            raise AssertionError("Fixture initialization failed")
        cls.vram = (ctypes.c_ubyte * 0x80000).in_dll(cls.native, "test_vdp1")

    def setUp(self):
        self.ctrl = [[0x10, 128, 0, 0, 0, 0x80, 0xc0, 0x81], [0] * 8]
        self.rows = [[0] * 1024 for _ in range(4)]
        self.maps = [[0] * 2048 for _ in range(4)]
        for y in (4, 5, 10):
            for x in range(8, 30):
                self.maps[0][y * 64 + x] = (x % 3 + 1) | ((x % 7 + 1) << 12)
        for line in range(256):
            self.rows[0][line] = ((line // 2) % 3 * 13 - 26) & 65535

    def draw(self):
        ctrl = (ctypes.c_ushort * 16)(*(w for c in self.ctrl for w in c))
        rows = (ctypes.c_ushort * 4096)(*(w for r in self.rows for w in r))
        map_words = (ctypes.c_ushort * 2048)(*self.maps[0])
        stats = (ctypes.c_uint * 3)()
        commands = ctypes.create_string_buffer(640 * 32)
        self.native.graphics_hud_draw(ctrl, rows, map_words, stats, commands)
        return list(stats), commands.raw

    def assert_pixels(self):
        stats, raw = self.draw()
        self.assertEqual(stats[0], 0, "A representable HUD row band was rejected")
        self.assertEqual(stats[2], 0)
        actual = array("H", [512]) * (320 * 240)
        for index in range(stats[1]):
            ctrl, _, _, color, source, size, x, y = struct.unpack_from("<6H2h", raw, index * 32)
            width, height = ((size >> 8) & 63) * 8, size & 255
            self.assertEqual(width, 8)
            self.assertIn(height, range(1, 9))
            base = source * 8
            for dy in range(height):
                py = height - 1 - dy if ctrl & 0x20 else dy
                if not 0 <= y + dy < 240:
                    continue
                for dx in range(width):
                    px = width - 1 - dx if ctrl & 0x10 else dx
                    if not 0 <= x + dx < 320:
                        continue
                    packed = self.vram[base + py * 4 + px // 2]
                    pen = (packed >> 4) if not (px & 1) else packed & 15
                    if pen:
                        actual[(y + dy) * 320 + x + dx] = (color & 2047) + pen
        expected = array("H", [512]) * (320 * 240)
        snapshot = {"ctrl": self.ctrl, "row": self.rows, "map": self.maps}
        _draw_playfield(snapshot, self.graphics, 0, expected, bytearray(320 * 240), 320)
        self.assertEqual(actual, expected)

    def test_even_line_bands_match_every_pixel(self):
        self.assert_pixels()

    def test_all_vertical_scroll_phases_and_wrapping_match(self):
        for phase in (0, 1, 2, 3, 6, 7, 8, 247, 255, 256, 65535):
            self.ctrl[0][2] = phase
            self.assert_pixels()

    def test_character_flips_and_global_flip_preserve_strips(self):
        self.rows[0][:256] = [(line * 19 - 41) & 65535 for line in range(256)]
        for flip in (1, 2, 3):
            self.ctrl[0][6] = 0xc0 | flip
            self.maps[0] = [word | 0x8000 if word else 0 for word in self.maps[0]]
            self.assert_pixels()
            self.ctrl[0][0] |= 0x80
            self.assert_pixels()
            self.ctrl[0][0] &= ~0x80

    def test_larger_row_styles_merge_and_constant_columns_coexist(self):
        for style in (1, 2, 3, 4, 8):
            self.ctrl[0][5] = 0x80 | (style << 3)
            self.assert_pixels()
        self.ctrl[0][5] = 0x80
        self.ctrl[0][6] |= 0x20
        self.rows[0][512:576] = [16] * 64
        self.assert_pixels()

    def test_odd_line_boundaries_and_single_pixel_strips_match(self):
        self.rows[0][38] = 0
        self.rows[0][39] = 77
        self.assert_pixels()
        self.rows[0][:256] = [(line * 19 - 41) & 65535 for line in range(256)]
        self.assert_pixels()
        self.ctrl[0][6] |= 2
        self.maps[0] = [word | 0x8000 if word else 0 for word in self.maps[0]]
        self.assert_pixels()
        self.ctrl[0][0] |= 0x80
        self.assert_pixels()

    def test_unimplemented_mirrored_row_column_combination_remains_visible(self):
        self.ctrl[0][0] |= 0x80
        self.ctrl[0][6] |= 0x20
        stats, _ = self.draw()
        self.assertEqual(stats[0] & 16, 16)

    def test_command_pressure_is_reported(self):
        self.maps[0] = [1] * 2048
        stats, _ = self.draw()
        self.assertLessEqual(stats[1], 640)
        self.assertGreater(stats[2], 0)


if __name__ == "__main__":
    unittest.main()
