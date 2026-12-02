"""Full-ID stream format, bounded cache and display-lifetime contracts."""
import ctypes
import importlib.util
from pathlib import Path
import re
import struct
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
REGIONS = ((4096, 32), (4096, 128), (8192, 128), (16384, 128))
READ = ctypes.CFUNCTYPE(ctypes.c_bool, ctypes.c_void_p, ctypes.c_uint,
                       ctypes.c_void_p, ctypes.c_uint)
UPLOAD = ctypes.CFUNCTYPE(ctypes.c_bool, ctypes.c_void_p, ctypes.c_uint,
                         ctypes.c_uint, ctypes.c_void_p, ctypes.c_uint)


class Stats(ctypes.Structure):
    _fields_ = [(name, ctypes.c_uint) for name in
               ("bank_bytes", "requests", "misses", "last_kind", "last_code", "error", "ready")]


class StreamStats(ctypes.Structure):
    _fields_ = [(name, ctypes.c_uint) for name in
               ("streaming", "source_bytes", "page_reads", "tiles_uploaded", "evictions",
                "capacity_failures", "read_failures", "lifetime_errors", "active_views",
                "peak_active_views", "background_epoch", "resident_sprites",
                "resident_backgrounds", "peak_sprite_pins", "peak_background_pins")]


def fixture():
    result = bytearray(2048)
    offset = 2048
    for kind, (count, size) in enumerate(REGIONS):
        struct.pack_into(">6I", result, 32 + kind * 24, count, size, count, 0, offset, count * size)
        for code in range(count):
            # Includes both ID bytes so aliases at 0xff/0x100 are detectable.
            result.extend(bytes((kind + 1, code >> 8, code & 255, 0x5a)) * (size // 4))
        offset += count * size
    struct.pack_into(">8s6I", result, 0, b"CNJGS01\0", 1, len(result), 2048, 4, 1, 2048)
    return bytes(result)


class GraphicsStreamTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.directory = tempfile.TemporaryDirectory()
        cls.addClassCleanup(cls.directory.cleanup)
        work = Path(cls.directory.name)
        path = work / "graphics.so"
        # Count source-level clear stores in a generated host-only copy. The
        # separate final-link audit verifies the actual Saturn store width.
        source = (ROOT / "src/assets.c").read_text()
        clear = re.compile(r"(?m)^(\s*)(demand(?:\.\w+)?\[i\]) = 0;$")
        source, count = clear.subn(lambda match:
            f"{match[1]}{{ {match[2]} = 0; ++r15_demand_clear_stores; "
            f"r15_demand_clear_bytes += sizeof({match[2]}); }}", source)
        if not count:
            raise AssertionError("demand clear instrumentation found no assignments")
        pin_search = "static unsigned int first_pin(uint32_t bits)\n{"
        if source.count(pin_search) != 1:
            raise AssertionError("pin-search instrumentation requires one exact function")
        source = source.replace(pin_search, pin_search + "\n    ++r15_pin_searches;")
        generated = work / "counted_assets.c"
        generated.write_text("static unsigned r15_demand_clear_stores, r15_demand_clear_bytes, r15_pin_searches;\n" + source)
        harness = work / "counted_pin_harness.c"
        harness.write_text((ROOT / "tests/assets_pin_harness.c").read_text().replace(
            '#include "../src/assets.c"', f'#include "{generated}"'))
        built = subprocess.run(["cc", "-std=c11", "-O2", "-Wall", "-Wextra", "-Werror",
                                "-DCN_R15_DEMAND_PROFILE=1", "-DCN_R15_PIN_PROFILE=1",
                                "-shared", "-fPIC", "-I", str(ROOT / "src"),
                                str(harness), "-o", str(path)],
                               capture_output=True, text=True)
        if built.returncode:
            raise AssertionError(built.stderr)
        cls.native = ctypes.CDLL(str(path))
        cls.source = fixture()
        cls.native.assets_stream_init.argtypes = (ctypes.c_uint, READ, ctypes.c_void_p)
        cls.native.assets_stream_init.restype = ctypes.c_bool
        cls.native.assets_stream_upload.argtypes = (UPLOAD, ctypes.c_void_p)
        cls.native.assets_stream_upload.restype = ctypes.c_bool
        for name in ("assets_view_begin", "assets_view_presented"):
            getattr(cls.native, name).argtypes = (ctypes.c_uint,)
            getattr(cls.native, name).restype = ctypes.c_bool
        cls.native.assets_require.argtypes = (ctypes.c_uint, ctypes.c_uint)
        cls.native.assets_require.restype = ctypes.c_bool
        cls.native.assets_view_resolve.restype = ctypes.c_bool
        cls.native.assets_slot.argtypes = (ctypes.c_uint, ctypes.c_uint)
        cls.native.assets_slot.restype = ctypes.c_int
        cls.native.assets_tile.argtypes = (ctypes.c_uint, ctypes.c_uint)
        cls.native.assets_tile.restype = ctypes.c_void_p
        cls.native.assets_stats.restype = ctypes.POINTER(Stats)
        cls.native.assets_stream_stats.restype = ctypes.POINTER(StreamStats)
        cls.native.cn_asset_test_demand_data.restype = ctypes.c_void_p
        cls.native.cn_asset_test_page_data.restype = ctypes.c_void_p
        cls.native.cn_asset_test_cache_data.restype = ctypes.c_void_p
        cls.native.cn_asset_test_active_pins_data.restype = ctypes.c_void_p
        cls.native.cn_asset_test_background_data.argtypes = (ctypes.c_uint,)
        cls.native.cn_asset_test_background_data.restype = ctypes.c_void_p
        cls.native.cn_asset_test_set_last_background_word.argtypes = (ctypes.c_uint, ctypes.c_uint32)

    def setUp(self):
        self.native.cn_asset_test_reset_checks()
        self.reads, self.uploads = [], {}
        self.fail_read = None
        self.fail_upload = None
        self.image = self.source

        def read(_context, offset, destination, size):
            self.assertEqual((offset % 2048, size), (0, 2048))
            self.assertLessEqual(offset + size, len(self.image))
            self.reads.append(offset)
            if self.fail_read == offset:
                return False
            ctypes.memmove(destination, self.image[offset:offset + size], size)
            return True

        def upload(_context, kind, slot, pixels, size):
            self.assertEqual(size, REGIONS[kind][1])
            self.assertLess(slot, (4096, 2047, 2047, 1472)[kind])
            # BG kinds share physical storage, just as the Saturn adapter does.
            key = (1 if kind in (1, 2) else kind, slot)
            self.uploads[key] = ctypes.string_at(pixels, size)
            return self.fail_upload != (kind, slot)

        self.reader, self.uploader = READ(read), UPLOAD(upload)
        self.assertTrue(self.native.assets_stream_init(len(self.image), self.reader, None))
        self.assertTrue(self.native.assets_stream_upload(self.uploader, None))

    def tearDown(self):
        self.assertEqual(self.native.cn_asset_test_pin_failures(), 0,
                         "live bitmap must equal nonzero pins after every operation")

    def begin(self, tag, demands):
        self.assertTrue(self.native.assets_view_begin(tag))
        for kind, code in demands:
            self.assertTrue(self.native.assets_require(kind, code), (kind, code))
        return self.native.assets_view_resolve()

    def reuse_backgrounds(self, tag):
        reuse = getattr(self.native, "assets_view_reuse_backgrounds", None)
        self.assertIsNotNone(reuse, "asset views need a checked live-background reuse operation")
        reuse.argtypes = (ctypes.c_uint,)
        reuse.restype = ctypes.c_bool
        return reuse(tag)

    def pin_state(self, view):
        return (ctypes.string_at(self.native.cn_asset_test_cache_data(), 3519 * 4),
                ctypes.string_at(self.native.cn_asset_test_active_pins_data(), 110 * 4),
                ctypes.string_at(self.native.cn_asset_test_background_data(view), 64 * 4),
                self.native.cn_asset_test_pin_count())

    def test_full_background_word_reuses_pins_without_bit_searches(self):
        self.assertTrue(self.begin(0, [(1, code) for code in range(32)]))
        self.assertTrue(self.native.assets_view_begin(1))
        before = self.pin_state(1)
        reads, uploads = len(self.reads), dict(self.uploads)
        stats = bytes(self.native.assets_stream_stats().contents)
        self.native.cn_asset_test_reset_pin_searches()
        self.assertTrue(self.reuse_backgrounds(0))
        after = self.pin_state(1)
        expected = bytearray(before[0])
        for slot in range(32):
            expected[slot * 4 + 3] |= 2
        self.assertEqual(after[0], expected)
        self.assertEqual(after[1], before[1])
        self.assertEqual(after[2], struct.pack("=64I", 0xffffffff, *([0] * 63)))
        self.assertEqual(after[3], before[3])
        self.assertEqual(bytes(self.native.assets_stream_stats().contents), stats)
        self.assertEqual((len(self.reads), self.uploads), (reads, uploads))
        # Work RED: the original loop searches all 32 bits despite exact pins.
        self.assertEqual(self.native.cn_asset_test_pin_searches(), 0)

    def test_mixed_full_partial_and_highest_full_words_preserve_union_and_membership(self):
        self.assertTrue(self.begin(0, [(1, code) for code in range(2047)]))
        chosen = [1, 5, 31, *range(32, 64), *range(1984, 2016), 2016, 2032, 2046]
        self.assertTrue(self.begin(1, [(1, code) for code in chosen] + [(3, 0)]))
        self.assertTrue(self.native.assets_view_presented(1))
        self.assertTrue(self.native.assets_view_begin(2))
        self.assertTrue(self.native.assets_require(1, 80))  # Existing destination bit survives.
        before = self.pin_state(2)
        source = ctypes.string_at(self.native.cn_asset_test_background_data(1), 256)
        demand = ctypes.string_at(self.native.cn_asset_test_demand_data(), 4096)
        stats = bytes(self.native.assets_stream_stats().contents)
        reads, uploads = len(self.reads), dict(self.uploads)
        self.native.cn_asset_test_reset_pin_searches()
        self.assertTrue(self.reuse_backgrounds(1))
        after = self.pin_state(2)
        expected = bytearray(before[0])
        for slot in chosen:
            self.assertEqual(self.native.assets_slot(1, slot), slot)
            expected[slot * 4 + 3] |= 4
        self.assertEqual(after[0], expected)
        self.assertEqual(after[1], before[1])
        self.assertEqual(after[2], bytes(a | b for a, b in zip(before[2], source)))
        self.assertEqual(after[3], before[3])
        self.assertEqual(self.native.cn_asset_test_pin_at(2047), 2)  # Sprite pin is not inherited.
        self.assertEqual(ctypes.string_at(self.native.cn_asset_test_demand_data(), 4096), demand)
        self.assertEqual(bytes(self.native.assets_stream_stats().contents), stats)
        self.assertEqual((len(self.reads), self.uploads), (reads, uploads))
        self.assertEqual(self.native.cn_asset_test_pin_searches(), 6)  # Two three-bit partial words.

    def test_last_background_word_always_uses_original_sparse_path(self):
        self.assertTrue(self.begin(0, [(1, code) for code in range(2047)] + [(3, 0)]))
        self.assertTrue(self.native.assets_view_begin(1))
        self.native.cn_asset_test_reset_pin_searches()
        self.assertTrue(self.reuse_backgrounds(0))
        self.assertEqual(self.native.cn_asset_test_pin_searches(), 31)
        self.assertEqual([self.native.cn_asset_test_pin_at(i) for i in range(2047)], [3] * 2047)
        self.assertEqual(self.native.cn_asset_test_pin_at(2047), 1)
        before = self.pin_state(1)
        # Deliberately malformed source metadata: preserve the old final-word
        # behavior, rather than silently introducing a new sanitizer policy.
        # The first sprite was already pinned, so active membership is valid.
        self.native.cn_asset_test_set_last_background_word(0, 0xffffffff)
        self.native.cn_asset_test_reset_pin_searches()
        self.assertTrue(self.reuse_backgrounds(0))
        self.assertEqual(self.native.cn_asset_test_pin_searches(), 32)
        after = self.pin_state(1)
        expected = bytearray(before[0]); expected[2047 * 4 + 3] |= 2
        self.assertEqual(after[0], expected)
        self.assertEqual(after[1], before[1])
        self.assertEqual(after[2], before[2][:-4] + struct.pack("=I", 0xffffffff))
        self.assertEqual(after[3], before[3])

    def test_reused_background_pins_survive_retirement_and_cache_pressure(self):
        self.assertTrue(self.begin(0, [(1, code) for code in range(2047)]))
        self.assertTrue(self.native.assets_view_begin(1))
        reads, uploads = len(self.reads), dict(self.uploads)
        self.assertTrue(self.reuse_backgrounds(0))
        self.assertTrue(self.native.assets_view_resolve())
        self.assertEqual(len(self.reads), reads)
        self.assertEqual(self.uploads, uploads)
        self.assertEqual(self.native.cn_asset_test_pin_at(0), 3)
        self.assertEqual(self.native.cn_asset_test_pin_at(2046), 3)
        self.assertTrue(self.native.assets_view_presented(1))
        self.assertEqual(self.native.cn_asset_test_pin_at(0), 2)
        self.assertEqual(self.native.cn_asset_test_pin_at(2046), 2)
        self.assertFalse(self.begin(2, [(1, 2047)]))
        self.assertEqual(self.native.assets_stream_stats().contents.capacity_failures, 1)
        self.assertEqual(self.native.cn_asset_test_pin_at(0), 2)
        self.assertTrue(self.native.assets_view_begin(3))
        before = self.native.cn_asset_test_pin_count()
        state = self.pin_state(3)
        self.native.cn_asset_test_reset_pin_searches()
        self.assertFalse(self.reuse_backgrounds(0))  # Retired source.
        self.assertFalse(self.reuse_backgrounds(2))  # Incomplete source.
        self.assertFalse(self.reuse_backgrounds(3))  # Cannot copy the building view to itself.
        self.assertEqual(self.native.cn_asset_test_pin_searches(), 0)
        self.assertEqual(self.pin_state(3), state)
        self.assertEqual(self.native.cn_asset_test_pin_count(), before)
        self.assertEqual(self.native.assets_stream_stats().contents.lifetime_errors, 0)
        self.assertTrue(self.native.assets_require(1, 9))
        self.assertTrue(self.native.assets_view_resolve())
        self.assertTrue(self.native.assets_view_presented(3))
        self.assertTrue(self.begin(4, [(1, 9), (1, 2047)]))
        self.assertEqual(self.assert_pixels(1, 9), 9)
        self.assertEqual(self.assert_pixels(1, 2047), 0)
        self.assertFalse(self.reuse_backgrounds(0))  # Retired tag aliases current index.

    def test_incomplete_background_resolution_falls_back_and_can_recover(self):
        self.fail_read = 2048 + 4096 * 32
        self.assertFalse(self.begin(0, [(1, 5)]))
        self.assertTrue(self.native.assets_view_begin(1))
        state = self.pin_state(1)
        self.native.cn_asset_test_reset_pin_searches()
        self.assertFalse(self.reuse_backgrounds(0))
        self.assertEqual(self.native.cn_asset_test_pin_searches(), 0)
        self.assertEqual(self.pin_state(1), state)
        self.assertEqual(self.native.cn_asset_test_pin_count(), 0)
        self.fail_read = None
        self.assertTrue(self.native.assets_require(1, 5))
        self.assertTrue(self.native.assets_view_resolve())
        slot = self.assert_pixels(1, 5)
        self.assertTrue(self.native.assets_view_begin(2))
        self.assertTrue(self.reuse_backgrounds(1))
        self.assertTrue(self.native.assets_view_resolve())
        self.assertEqual(self.native.cn_asset_test_pin_at(slot), 6)
        self.assertTrue(self.native.assets_view_presented(2))
        self.assertEqual(self.native.cn_asset_test_pin_at(slot), 4)

    def test_rejected_declaration_cannot_become_a_reusable_complete_view(self):
        self.assertTrue(self.begin(0, [(1, 5)]))
        slot = self.assert_pixels(1, 5)
        self.assertFalse(self.native.assets_require(1, 4096))
        # Preserve the existing resolve result: all valid pending IDs are
        # resident, but the rejected declaration still forbids inheritance.
        self.assertTrue(self.native.assets_view_resolve())
        self.assertTrue(self.native.assets_view_begin(1))
        self.assertFalse(self.reuse_backgrounds(0))
        self.assertEqual(self.native.cn_asset_test_pin_at(slot), 1)
        self.assertTrue(self.native.assets_require(1, 5))
        self.assertTrue(self.native.assets_view_resolve())
        self.assertTrue(self.native.assets_view_begin(2))
        self.assertTrue(self.reuse_backgrounds(1))
        self.assertTrue(self.native.assets_view_resolve())
        self.assertEqual(self.native.cn_asset_test_pin_at(slot), 7)

    def test_new_view_clears_4096_demand_bytes_in_at_most_1024_stores(self):
        self.assertEqual(self.native.cn_asset_test_demand_bytes(), 4096)
        self.native.cn_asset_test_poison_demand()
        self.native.cn_asset_test_reset_demand_work()
        self.assertTrue(self.native.assets_view_begin(0))
        self.assertEqual(self.native.cn_asset_test_demand_clear_bytes(), 4096)
        self.assertEqual(ctypes.string_at(self.native.cn_asset_test_demand_data(), 4096), bytes(4096))
        self.assertLessEqual(self.native.cn_asset_test_demand_clear_stores(), 1024)

    def test_demand_bitmap_exact_bytes_preserve_old_view_pins_and_other_buffers(self):
        data = self.native.cn_asset_test_demand_data()
        self.assertEqual(self.native.cn_asset_test_demand_bytes(), 4096)
        self.assertEqual(data % ctypes.alignment(ctypes.c_uint32), 0)
        self.assertEqual(ctypes.string_at(data, 4096), bytes(4096))
        demands = [(kind, code) for kind in range(4)
                   for code in (0, 1, 7, 8, 31, 32, REGIONS[kind][0] - 1)]
        self.assertTrue(self.begin(0, demands + demands))
        expected = bytearray(4096)
        bases = (0, 4096, 8192, 16384)
        for kind, code in demands:
            if kind:  # Immutable chars never enter the streamed-demand map.
                bit = bases[kind] + code
                expected[bit >> 3] |= 1 << (bit & 7)
        self.assertEqual(ctypes.string_at(data, 4096), bytes(expected))
        pins = [self.native.cn_asset_test_pin_at(i) for i in range(3519)]
        page = ctypes.string_at(self.native.cn_asset_test_page_data(), 2048)
        missing = (ctypes.c_ubyte * 4096).in_dll(self.native, "cn_asset_missing_ids")
        missing[:] = bytes((i * 13 + 7) & 255 for i in range(4096))
        diagnostics = bytes(missing)
        self.native.cn_asset_test_poison_demand()
        self.assertTrue(self.native.assets_view_begin(1))
        self.assertEqual(ctypes.string_at(data, 4096), bytes(4096))
        self.assertEqual([self.native.cn_asset_test_pin_at(i) for i in range(3519)], pins)
        self.assertEqual(ctypes.string_at(self.native.cn_asset_test_page_data(), 2048), page)
        self.assertEqual(bytes(missing), diagnostics)
        self.assertTrue(self.native.assets_require(3, 16383))
        expected[:] = bytes(4096)
        expected[-1] = 0x80
        self.assertEqual(ctypes.string_at(data, 4096), bytes(expected))
        self.native.cn_asset_test_reset_demand_work()
        self.assertFalse(self.native.assets_view_begin(1))  # Live-tag rejection must not clear.
        self.assertEqual(ctypes.string_at(data, 4096), bytes(expected))
        self.assertEqual(self.native.cn_asset_test_demand_clear_stores(), 0)
        self.assertEqual(bytes(missing), diagnostics)
        self.assertEqual(ctypes.string_at(self.native.cn_asset_test_page_data(), 2048), page)
        self.assertTrue(self.native.assets_view_resolve())
        self.assertTrue(self.native.assets_view_presented(1))
        self.assertEqual(self.native.cn_asset_test_pin_count(), 1)

    def test_reset_clears_the_full_demand_extent_and_pin_state(self):
        self.assertTrue(self.begin(0, [(1, 4095), (2, 8191), (3, 16383)]))
        self.native.cn_asset_test_poison_demand()
        self.assertTrue(self.native.assets_stream_init(len(self.image), self.reader, None))
        self.assertEqual(self.native.cn_asset_test_demand_bytes(), 4096)
        self.assertEqual(ctypes.string_at(self.native.cn_asset_test_demand_data(), 4096), bytes(4096))
        self.assertEqual(self.native.cn_asset_test_pin_count(), 0)
        missing = (ctypes.c_ubyte * 4096).in_dll(self.native, "cn_asset_missing_ids")
        self.assertEqual(bytes(missing), bytes(4096))

    def assert_pixels(self, kind, code):
        slot = self.native.assets_slot(kind, code)
        self.assertGreaterEqual(slot, 0)
        key = (1 if kind in (1, 2) else kind, slot)
        expected = bytes((kind + 1, code >> 8, code & 255, 0x5a)) * (REGIONS[kind][1] // 4)
        self.assertEqual(self.uploads[key], expected)
        return slot

    def test_original_ids_include_every_region_boundary_and_sector_reads_are_coalesced(self):
        self.assertEqual(self.reads, list(range(0, 2048 + 131072, 2048)))
        for code in (0, 255, 256, 4095):
            self.assert_pixels(0, code)
        self.reads.clear()
        demands = [(1, 4095), (2, 0), (2, 8191), (3, 0), (3, 16383)]
        demands += [(3, code) for code in range(16)]
        self.assertTrue(self.begin(7, demands))
        for kind, code in demands:
            self.assert_pixels(kind, code)
        self.assertEqual(len(self.reads), 5)
        self.assertEqual(self.reads, sorted(set(self.reads)))
        self.assertEqual(self.native.assets_stats().contents.misses, 0)
        # No pointer is exposed to transient sector data.
        self.assertIsNone(self.native.assets_tile(3, 0))

    def test_invalid_ids_are_observable_and_never_alias_an_original(self):
        self.assertTrue(self.native.assets_view_begin(0))
        for kind, code in ((0, 4096), (1, 4096), (2, 8192), (3, 16384), (4, 0)):
            self.assertFalse(self.native.assets_require(kind, code))
            self.assertEqual(self.native.assets_slot(kind, code), -1)
        self.assertEqual(self.native.assets_stats().contents.misses, 10)
        self.assertTrue(self.native.assets_require(3, 16383))
        self.assertTrue(self.native.assets_view_resolve())
        self.assert_pixels(3, 16383)

    def test_pinned_old_view_is_preserved_and_rebinding_invalidates_map_epoch(self):
        self.assertTrue(self.begin(0, [(1, code) for code in range(2047)]))
        old_slot = self.assert_pixels(1, 0)
        old_pixels = self.uploads[(1, old_slot)]
        self.assertTrue(self.begin(1, [(1, 0)]))
        self.assertTrue(self.native.assets_view_presented(1))
        epoch = self.native.assets_stream_stats().contents.background_epoch
        self.assertTrue(self.begin(2, [(2, 8191)]))
        self.assertEqual(self.uploads[(1, old_slot)], old_pixels)
        self.assertEqual(self.assert_pixels(1, 0), old_slot)
        self.assertNotEqual(self.assert_pixels(2, 8191), old_slot)
        self.assertGreater(self.native.assets_stream_stats().contents.background_epoch, epoch)
        self.assertEqual(self.native.assets_slot(1, 1), -1)

    def test_full_live_pool_fails_without_overwriting_existing_views(self):
        self.assertTrue(self.begin(0, [(1, code) for code in range(2047)]))
        old = dict(self.uploads)
        self.assertFalse(self.begin(1, [(2, 1)]))
        self.assertEqual(self.uploads, old)
        stats = self.native.assets_stream_stats().contents
        self.assertEqual((stats.capacity_failures, stats.resident_backgrounds), (1, 2047))
        self.assertEqual(self.native.assets_slot(2, 1), -1)
        missing = (ctypes.c_ubyte * 4096).in_dll(self.native, "cn_asset_missing_ids")
        self.assertTrue(missing[1024] & 2)

    def test_sprite_pool_is_bounded_independently_of_background_pool(self):
        self.assertTrue(self.begin(0, [(3, code) for code in range(1472)]))
        old = dict(self.uploads)
        self.assertFalse(self.begin(1, [(3, 1472)]))
        self.assertEqual(self.uploads, old)
        self.assertTrue(self.native.assets_require(1, 4095))
        self.assertFalse(self.native.assets_view_resolve())
        self.assert_pixels(1, 4095)
        stats = self.native.assets_stream_stats().contents
        self.assertEqual((stats.resident_sprites, stats.resident_backgrounds), (1472, 1))

    def test_four_view_tags_reject_unsafe_reuse_and_retire_only_older_views(self):
        for tag in range(4):
            self.assertTrue(self.begin(tag, [(3, tag)]))
        self.assertFalse(self.native.assets_view_begin(4))
        self.assertFalse(self.native.assets_view_begin(1))
        self.assertTrue(self.native.assets_view_presented(1))
        self.assertTrue(self.begin(4, [(3, 16383)]))
        self.assertFalse(self.native.assets_view_begin(5))  # Displayed tag 1 is still live.
        self.assertFalse(self.native.assets_view_presented(0))
        self.assertEqual(self.native.assets_stream_stats().contents.active_views, 4)
        for code in (1, 2, 3, 16383):
            self.assert_pixels(3, code)

    def test_tag_wrap_uses_relative_order(self):
        for tag in (0xfffffffe, 0xffffffff, 0, 1):
            self.assertTrue(self.begin(tag, [(3, tag & 31)]))
        self.assertTrue(self.native.assets_view_presented(0))
        self.assertEqual(self.native.assets_stream_stats().contents.active_views, 2)
        self.assertTrue(self.begin(2, [(3, 32)]))
        self.assertFalse(self.native.assets_view_presented(0xffffffff))

    def test_bitmap_last_entries_retire_correctly_across_tag_wrap(self):
        demands = [(1, code) for code in range(2047)]
        demands += [(3, code) for code in range(1472)]
        self.assertTrue(self.begin(0xfffffffe, demands))
        self.assertEqual(self.native.cn_asset_test_bitmap_bytes(), 440)
        self.assertEqual(self.native.cn_asset_test_pin_count(), 3519)
        self.assertTrue(self.begin(0xffffffff, [(1, 2046), (3, 1471)]))
        self.assertTrue(self.native.assets_view_presented(0xffffffff))
        self.assertEqual(self.native.cn_asset_test_pin_count(), 2)
        self.assertEqual(self.native.cn_asset_test_pin_at(2046), 8)
        self.assertEqual(self.native.cn_asset_test_pin_at(3518), 8)
        self.assertTrue(self.begin(0, [(2, 8191), (3, 16383)]))
        self.assertTrue(self.native.assets_view_presented(0))
        self.assertEqual(self.native.cn_asset_test_pin_count(), 2)
        self.assertEqual(self.native.cn_asset_test_pin_at(2046), 0)
        self.assertEqual(self.native.cn_asset_test_pin_at(3518), 0)

    def test_failed_upload_to_last_sprite_slot_does_not_pin_it_until_retry(self):
        self.assertTrue(self.begin(0, [(3, code) for code in range(1472)]))
        self.assertTrue(self.begin(1, [(3, code) for code in range(1471)]))
        self.assertTrue(self.native.assets_view_presented(1))
        self.fail_upload = (3, 1471)
        self.assertFalse(self.begin(2, [(3, 1472)]))
        self.assertEqual(self.native.assets_slot(3, 1471), -1)
        self.assertEqual(self.native.assets_slot(3, 1472), -1)
        self.assertEqual(self.native.cn_asset_test_pin_at(3518), 0)
        self.assertEqual(self.native.cn_asset_test_pin_count(), 1471)
        self.fail_upload = None
        self.assertTrue(self.native.assets_view_resolve())
        self.assertEqual(self.native.cn_asset_test_pin_at(3518), 4)
        self.assertEqual(self.native.cn_asset_test_pin_count(), 1472)
        self.assertEqual(self.assert_pixels(3, 1472), 1471)

    def test_out_of_order_view_creation_keeps_shared_live_entry_pinned(self):
        for tag, codes in ((3, [9]), (0, [0, 9]), (2, [2]), (1, [1, 9])):
            self.assertTrue(self.begin(tag, [(3, code) for code in codes]))
        self.assertTrue(self.native.assets_view_presented(2))
        self.assertEqual(self.native.cn_asset_test_pin_count(), 2)
        self.assertFalse(self.native.assets_view_presented(1))
        self.assertTrue(self.begin(4, [(3, 9)]))
        self.assertTrue(self.native.assets_view_presented(3))
        self.assertEqual(self.native.cn_asset_test_pin_count(), 1)
        self.assertTrue(self.native.assets_view_presented(4))
        self.assertEqual(self.native.cn_asset_test_pin_count(), 1)
        self.assert_pixels(3, 9)

    def test_requiring_an_unpinned_resident_restores_live_membership_without_upload(self):
        self.assertTrue(self.begin(0, [(3, 42)]))
        slot = self.assert_pixels(3, 42)
        self.assertTrue(self.begin(1, []))
        self.assertTrue(self.native.assets_view_presented(1))
        self.assertEqual(self.native.cn_asset_test_pin_count(), 0)
        before = self.native.assets_stream_stats().contents.tiles_uploaded
        self.assertTrue(self.begin(2, [(3, 42)]))
        self.assertEqual(self.native.assets_stream_stats().contents.tiles_uploaded, before)
        self.assertEqual(self.assert_pixels(3, 42), slot)
        self.assertEqual(self.native.cn_asset_test_pin_count(), 1)
        self.assertTrue(self.native.assets_view_presented(2))
        self.assertTrue(self.begin(3, [(3, 43)]))
        self.assertTrue(self.native.assets_view_presented(3))
        self.assertEqual(self.native.cn_asset_test_pin_count(), 1)
        self.assertEqual(self.native.cn_asset_test_pin_at(2047 + slot), 0)

    def test_failed_sector_read_cannot_publish_or_corrupt_a_slot_and_can_retry(self):
        self.fail_read = 2048 + 131072 + 524288 + 1048576
        self.assertFalse(self.begin(0, [(3, 0)]))
        self.assertEqual(self.native.assets_slot(3, 0), -1)
        self.assertEqual(self.native.assets_stream_stats().contents.read_failures, 1)
        self.fail_read = None
        self.assertTrue(self.native.assets_view_resolve())
        self.assert_pixels(3, 0)

    def test_damaged_header_revokes_all_previous_lookups(self):
        self.assertTrue(self.begin(0, [(3, 0)]))
        damaged = bytearray(self.image)
        struct.pack_into(">I", damaged, 32 + 3 * 24 + 16, 0xfffff800)
        self.image = bytes(damaged)
        self.assertFalse(self.native.assets_stream_init(len(self.image), self.reader, None))
        self.assertEqual(self.native.assets_stats().contents.ready, 0)
        self.assertEqual(self.native.assets_slot(0, 0), -1)
        self.assertEqual(self.native.assets_slot(3, 0), -1)

    def test_all_original_ids_survive_bounded_eviction_across_view_generations(self):
        tag = 0
        for kind in (1, 2, 3):
            for first in range(0, REGIONS[kind][0], 128):
                if tag:
                    self.assertTrue(self.native.assets_view_presented(tag - 1))
                ids = range(first, min(first + 128, REGIONS[kind][0]))
                self.assertTrue(self.begin(tag, [(kind, code) for code in ids]))
                for code in ids:
                    self.assert_pixels(kind, code)
                tag += 1
        self.assertGreater(self.native.assets_stream_stats().contents.evictions, 24000)
        self.assertEqual(self.native.assets_stats().contents.misses, 0)
        self.assertEqual(self.native.assets_stream_stats().contents.capacity_failures, 0)

    def test_failed_upload_revokes_its_former_mapping_after_physical_write(self):
        self.assertTrue(self.begin(0, [(1, code) for code in range(2047)]))
        self.assertTrue(self.begin(1, [(1, 0)]))
        self.assertTrue(self.native.assets_view_presented(1))
        self.fail_upload = (2, 1)
        self.assertFalse(self.begin(2, [(2, 8191)]))
        self.assertEqual(self.native.assets_slot(1, 1), -1)
        self.assertEqual(self.native.assets_slot(2, 8191), -1)
        self.assert_pixels(1, 0)

    def test_stream_packer_preserves_every_input_byte_and_full_id_directory(self):
        spec = importlib.util.spec_from_file_location("cn_pack_stream", ROOT / "tools/graphics/pack_stream.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        with tempfile.TemporaryDirectory() as directory:
            decoded = Path(directory)
            offset = 2048
            for name, count, size in module.REGIONS:
                (decoded / (name + ".4bpp")).write_bytes(self.source[offset:offset + count * size])
                offset += count * size
            packed, report = module.build_stream(decoded)
            self.assertEqual(packed, self.source)
            self.assertEqual(report["file_bytes"], 3803136)
            self.assertEqual(sum(region["count"] for region in report["regions"].values()), 32768)
            (decoded / "tiles2.4bpp").write_bytes(b"damaged")
            with self.assertRaisesRegex(ValueError, "tiles2"):
                module.build_stream(decoded)


if __name__ == "__main__":
    unittest.main()
