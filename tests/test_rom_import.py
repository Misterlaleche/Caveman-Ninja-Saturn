"""Independent byte/plane vectors for the original CNinja ROM path."""
import importlib
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))


class RomImportTests(unittest.TestCase):
    def importer(self):
        try:
            return importlib.import_module("tools.import_rom")
        except ModuleNotFoundError:
            self.fail("The verified ROM importer has not been implemented")

    def test_maincpu_interleaves_even_and_odd_roms_without_word_swap(self):
        # Catches lane reversal and incorrect bank destinations.
        m = self.importer()
        blobs = {"gn-02-3.1k": bytes([0x12]) * 0x20000,
                 "gn-05-2.3k": bytes([0x34]) * 0x20000,
                 "gn-01-2.1j": bytes([0x56]) * 0x20000,
                 "gn-04-2.3j": bytes([0x78]) * 0x20000,
                 "gn-00.1h": bytes([0x9A]) * 0x20000,
                 "gn-03.1k": bytes([0xBC]) * 0x20000}
        result = m.assemble_region("maincpu", blobs)
        self.assertEqual(len(result), 0xC0000)
        self.assertEqual(result[:4], b"\x12\x34\x12\x34")
        self.assertEqual(result[0x40000:0x40004], b"\x56\x78\x56\x78")
        self.assertEqual(result[-4:], b"\x9a\xbc\x9a\xbc")

    def test_tiles2_continues_each_rom_into_its_second_half(self):
        # A straight concatenation incorrectly yields 11,22,33,44.
        m = self.importer()
        blobs = {"mag-00.1y": b"\x11" * 0x40000 + b"\x22" * 0x40000,
                 "mag-01.1z": b"\x33" * 0x40000 + b"\x44" * 0x40000}
        result = m.assemble_region("tiles2", blobs)
        self.assertEqual(len(result), 0x100000)
        self.assertEqual([result[x] for x in (0, 0x40000, 0x80000, 0xC0000)],
                         [0x11, 0x33, 0x22, 0x44])
        self.assertEqual(result[0x7FFFF:0x80001], b"\x33\x22")

    def test_crc_and_sha1_and_size_are_all_enforced(self):
        # Published check vector; expected values do not use importer helpers.
        m = self.importer()
        spec = {"size": 9, "crc32": "cbf43926",
                "sha1": "f7c3bc1d808e04732adf679965ccc34ca7ae3441"}
        m.validate_blob("vector", b"123456789", spec)
        with self.assertRaisesRegex(ValueError, "size"):
            m.validate_blob("vector", b"12345678", spec)
        with self.assertRaisesRegex(ValueError, "CRC"):
            m.validate_blob("vector", b"123456780", spec)
        with self.assertRaisesRegex(ValueError, "SHA-1"):
            m.validate_blob("vector", b"123456789", dict(spec, sha1="0" * 40))

    def test_oki1_unused_half_is_zero_filled(self):
        m = self.importer()
        result = m.assemble_region("oki1", {"gl-06.13j": b"\x5a" * 0x20000})
        self.assertEqual(result[:2], b"\x5a\x5a")
        self.assertEqual(result[0x20000:], bytes(0x20000))

    def test_archive_bytes_are_checked_against_manifest_not_zip_crc(self):
        m = self.importer()
        expected = {"vector.bin": {"size": 9, "crc32": "cbf43926",
                    "sha1": "f7c3bc1d808e04732adf679965ccc34ca7ae3441"}}
        with tempfile.TemporaryDirectory() as temporary:
            path = Path(temporary) / "bad.zip"
            with zipfile.ZipFile(path, "w") as archive:
                archive.writestr("vector.bin", b"123456780")
            with self.assertRaisesRegex(ValueError, "CRC"):
                m.read_verified_archive(path, expected)
            with zipfile.ZipFile(path, "w") as archive:
                archive.writestr("vector.bin", b"123456789")
            self.assertEqual(m.read_verified_archive(path, expected),
                             {"vector.bin": b"123456789"})

    def test_archive_missing_required_member_is_rejected(self):
        m = self.importer()
        expected = {"vector.bin": {"size": 9, "crc32": "cbf43926",
                    "sha1": "f7c3bc1d808e04732adf679965ccc34ca7ae3441"}}
        with tempfile.TemporaryDirectory() as temporary:
            path = Path(temporary) / "missing.zip"
            with zipfile.ZipFile(path, "w"):
                pass
            with self.assertRaisesRegex(ValueError, "Missing"):
                m.read_verified_archive(path, expected)

    def test_character_planes_msb_first_and_saturn_high_nibble_first(self):
        # Bytes are hand placed at MAME bit offsets; four planes must yield 8,4,2,1.
        m = self.importer()
        self.assertTrue(hasattr(m, "decode_planar"), "Planar decoder is not implemented")
        planar = bytearray(32)
        planar[17], planar[16], planar[1], planar[0] = 0x80, 0x40, 0x20, 0x10
        for position in (2, 3, 18, 19):
            planar[position] = 0x80
        planar[14] = 1
        packed = m.decode_planar(bytes(planar), 8)
        self.assertEqual(len(packed), 32)
        self.assertEqual(packed[:8], b"\x84\x21\x00\x00\xf0\x00\x00\x00")
        self.assertEqual(packed[-1], 1)

    def test_16x16_tile_swapped_eight_pixel_halves(self):
        # Left half starts 32 bytes after right half in each ROM plane pair.
        m = self.importer()
        self.assertTrue(hasattr(m, "decode_planar"), "Planar decoder is not implemented")
        planar = bytearray(128)
        planar[32], planar[33], planar[96], planar[97] = 0x80, 0x40, 0x20, 0x10
        planar[0], planar[30] = 0x80, 1
        packed = m.decode_planar(bytes(planar), 16)
        self.assertEqual(len(packed), 128)
        self.assertEqual(packed[:8], b"\x12\x48\x00\x00\x10\x00\x00\x00")
        self.assertEqual(packed[-1], 1)

    def test_character_stride_uses_whole_region_half_for_planes(self):
        m = self.importer()
        self.assertTrue(hasattr(m, "decode_planar"), "Planar decoder is not implemented")
        planar = bytearray(64)
        planar[33], planar[16], planar[48] = 0x80, 0x80, 0x40
        packed = m.decode_planar(bytes(planar), 8)
        self.assertEqual(packed[0], 0x80)
        self.assertEqual(packed[32], 0x14)


class ReferenceVideoTests(unittest.TestCase):
    def renderer(self):
        try:
            return importlib.import_module("tools.reference_video")
        except ModuleNotFoundError:
            self.fail("The snapshot reference renderer has not been implemented")

    def fixture(self):
        snapshot = {"ctrl": [[0] * 8 for _ in range(2)],
                    "map": [[0] * 2048 for _ in range(4)],
                    "row": [[0] * 1024 for _ in range(4)],
                    "pal": [0] * 4096, "display": [0] * 1024, "ticks": 0}
        graphics = {"chars": bytes(32) + b"\x66" * 32,
                    "tiles1": bytes(128) + (b"\x11" * 4 + b"\x88" * 4) * 16,
                    "tiles2": bytes(128),
                    "sprites1": bytes(128) + b"\x33" * 128 + b"\x44" * 128}
        return snapshot, graphics

    def test_sprite_origin_keeps_256_transform_and_visible_y8(self):
        m = self.renderer()
        snapshot, graphics = self.fixture()
        snapshot["display"][:4] = [232, 1, 240, 0]
        native = m.render_indices(snapshot, graphics, 256)
        wide = m.render_indices(snapshot, graphics, 320)
        self.assertEqual(native[0], 0x303)
        self.assertEqual(native[15], 0x303)
        self.assertEqual(native[16], 0x200)
        self.assertEqual(wide[32], 0x303)
        self.assertEqual(wide[31], 0x200)
        for y in range(240):
            self.assertEqual(native[y * 256:(y + 1) * 256],
                             wide[y * 320 + 32:y * 320 + 288])
        # Raw X=256 must remain outside both views, not switch to the 320-chip formula.
        snapshot["display"][2] = 256
        self.assertNotIn(0x303, m.render_indices(snapshot, graphics, 320))

    def test_pf2_split_pens_and_all_sprite_priority_classes(self):
        m = self.renderer()
        snapshot, graphics = self.fixture()
        snapshot["ctrl"][0][5] = 0x8000
        snapshot["map"][1] = [1] * 2048
        snapshot["display"][:4] = [232, 1, 0x4000 | 240, 0]
        result = m.render_indices(snapshot, graphics)
        self.assertEqual((result[0], result[8]), (0x303, 0x108))
        snapshot["display"][2] = 240
        result = m.render_indices(snapshot, graphics)
        self.assertEqual((result[0], result[8]), (0x303, 0x303))
        for group in (0x8000, 0xC000):
            snapshot["display"][2] = group | 240
            result = m.render_indices(snapshot, graphics)
            self.assertEqual((result[0], result[8]), (0x101, 0x108))

    def test_hidden_higher_sprite_still_blocks_lower_sprite(self):
        # MAME marks opaque sprite pixels priority31 even when a playfield hides them.
        m = self.renderer()
        snapshot, graphics = self.fixture()
        snapshot["ctrl"][0][5] = 0x8000
        snapshot["map"][1] = [1] * 2048
        snapshot["display"][:8] = [232, 1, 240, 0, 232, 2, 0x8000 | 240, 0]
        result = m.render_indices(snapshot, graphics)
        self.assertEqual((result[0], result[8]), (0x101, 0x108))

    def test_pf4_zero_pen_is_opaque_and_hud_is_above_sprites(self):
        m = self.renderer()
        snapshot, graphics = self.fixture()
        snapshot["ctrl"][1][5] = 0x8000
        snapshot["map"][3] = [0x2000] * 2048
        result = m.render_indices(snapshot, graphics)
        self.assertEqual(result[0], 0x520)
        snapshot["ctrl"][0][5] = 0x0080
        snapshot["ctrl"][0][6] = 0x0080
        snapshot["map"][0][64] = 0x2001
        snapshot["display"][:4] = [232, 1, 240, 0]
        result = m.render_indices(snapshot, graphics)
        self.assertEqual(result[0], 0x26)
        self.assertEqual(result[8], 0x303)

    def test_row_and_column_scroll_address_the_unscrolled_line_then_scrolled_column(self):
        m = self.renderer()
        snapshot, graphics = self.fixture()
        snapshot["ctrl"][0][5] = 0x0080
        snapshot["ctrl"][0][6] = 0x00E0
        snapshot["row"][0][8] = 8
        snapshot["row"][0][513] = 8
        snapshot["map"][0][129] = 1
        result = m.render_indices(snapshot, graphics)
        self.assertEqual(result[0], 6)
        self.assertEqual(result[256], 0x200)

    def test_tile_code_bank_changes_the_pixel_source(self):
        m = self.renderer()
        snapshot, graphics = self.fixture()
        tiles = bytearray(8192 * 128)
        tiles[:128] = b"\x11" * 128
        tiles[4096 * 128:4097 * 128] = b"\x22" * 128
        graphics["tiles2"] = bytes(tiles)
        snapshot["ctrl"][1][5] = 0x0080
        self.assertEqual(m.render_indices(snapshot, graphics)[0], 0x202)
        snapshot["ctrl"][1][7] = 0x0010
        self.assertEqual(m.render_indices(snapshot, graphics)[0], 0x201)

    def test_palette_is_xbgr888_in_big_endian_words_without_contrast_filter(self):
        m = self.renderer()
        pal = [0] * 4096
        pal[:2] = [0x1234, 0x5678]
        self.assertEqual(m.palette_rgb(pal)[0], (0x78, 0x56, 0x34))

    def test_sprite_height_alignment_vertical_flip_and_flash(self):
        m = self.renderer()
        snapshot, graphics = self.fixture()
        graphics["sprites1"] += b"\x55" * 128
        # A two-tile chain ending at Y=24 uses codes2/3, aligned from code3.
        snapshot["display"][:4] = [0x0200 | 216, 3, 240, 0]
        result = m.render_indices(snapshot, graphics)
        self.assertEqual((result[0], result[16 * 256], result[32 * 256]),
                         (0x304, 0x305, 0x200))
        snapshot["display"][0] |= 0x4000
        result = m.render_indices(snapshot, graphics)
        self.assertEqual((result[0], result[16 * 256]), (0x305, 0x304))
        snapshot["display"][0] |= 0x1000
        snapshot["ticks"] = 1
        self.assertNotIn(0x304, m.render_indices(snapshot, graphics))

    def test_global_flip_keeps_native_center_in_wide_output(self):
        m = self.renderer()
        snapshot, graphics = self.fixture()
        snapshot["ctrl"][0][0] = 0x80
        snapshot["display"][:4] = [8, 1, 0, 0]
        native = m.render_indices(snapshot, graphics)
        wide = m.render_indices(snapshot, graphics, 320)
        self.assertEqual(native[0], 0x303)
        self.assertEqual(wide[32], 0x303)
        self.assertEqual(wide[48], 0x200)


if __name__ == "__main__":
    unittest.main()
