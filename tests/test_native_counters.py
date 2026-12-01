"""Native state inspection must respect the counter extent in the exact ELF."""
from pathlib import Path
import struct
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import native_state


class NativeCounterTests(unittest.TestCase):
    def inspect_count(self, size, *, omit_size=False, plain_mapping=False,
                      routine_size=None, kernel_size=None, video_size=None,
                      phase_size=None, function_size=None, entry_size=None,
                      rom_size=None, hud_size=None, map_size=None, sprite_size=None,
                      omit_function_size=False, full_result=False):
        ram = bytearray(1048576)
        struct.pack_into(">II", ram, 32, 0x434e5231, 1)
        struct.pack_into(">9I", ram, 512, 11, 22, 33, 44, 55, 66, 77, 88, 0xdeadbeef)
        struct.pack_into(">II", ram, 768, 1242710, 0xdeadbeef)
        struct.pack_into(">4I", ram, 1024, 101, 202, 303, 0xdeadbeef)
        struct.pack_into(">8I", ram, 1280, 1, 2, 3, 4, 5, 6, 7, 0xdeadbeef)
        struct.pack_into(">8I", ram, 1536, 11, 22, 33, 44, 55, 66, 77, 0xdeadbeef)
        struct.pack_into(">3I", ram, 1792, 1234567, 2345678, 0xdeadbeef)
        struct.pack_into(">3I", ram, 2048, 34567, 45678, 0xdeadbeef)
        struct.pack_into(">2I", ram, 2304, 1274766, 0xdeadbeef)
        struct.pack_into(">5I", ram, 2560, 10, 20, 30, 40, 0xdeadbeef)
        struct.pack_into(">5I", ram, 2816, 50, 60, 70, 80, 0xdeadbeef)
        struct.pack_into(">5I", ram, 3072, 90, 100, 110, 120, 0xdeadbeef)
        ram[0::2], ram[1::2] = ram[1::2], ram[0::2]
        key = b"WorkRAMH"
        section = bytes([len(key)]) + key + struct.pack("<I", len(ram)) + ram
        header = b"MDFNSVST" + bytes(24)
        state = header + b"HIGH_RAM".ljust(32, b"\0") + struct.pack("<I", len(section)) + section
        # Real nm -S -n schema; only the process boundary is substituted.
        listing = "06000020 00000050 D _cn_stats\n06000200 %08x B _board_native_iterations\n" % size
        if routine_size is not None:
            listing += "06000300 %08x B _board_native_routine_instructions\n" % routine_size
        for address, extent, name in (("06000400", kernel_size, "board_native_kernel_instructions"),
                                      ("06000500", video_size, "cn_video_work_stats"),
                                      ("06000600", phase_size, "cn_video_phase_stats"),
                                      ("06000700", function_size, "board_native_function_instructions"),
                                      ("06000800", entry_size, "board_native_function_entries"),
                                      ("06000900", rom_size, "board_rom_bus_fetches"),
                                      ("06000a00", hud_size, "cn_video_hud_stats"),
                                      ("06000b00", map_size, "cn_video_map_stats"),
                                      ("06000c00", sprite_size, "cn_video_sprite_stats")):
            if extent is not None:
                listing += f"{address} {extent:08x} B _{name}\n"
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / "checkpoint.mc0"
            path.write_bytes(state)
            with patch.object(native_state.subprocess, "check_output", return_value=listing):
                symbols = native_state.symbols(Path(temp) / "exact.elf")
            if omit_size:
                del symbols.sizes["board_native_iterations"]
            if omit_function_size:
                del symbols.sizes["board_native_function_instructions"]
            if plain_mapping:
                symbols = dict(symbols)
            result = native_state.inspect(path, symbols)
            return result if full_result else result["native_fused_iterations"]

    def test_native_routine_counter_is_optional_and_reads_one_word(self):
        self.assertNotIn("native_routine_instructions", self.inspect_count(32, full_result=True))
        self.assertEqual(self.inspect_count(32, routine_size=4, full_result=True)
                         ["native_routine_instructions"], 1242710)

    def test_native_routine_counter_rejects_wrong_extent(self):
        with self.assertRaisesRegex(ValueError, "native routine counter extent"):
            self.inspect_count(32, routine_size=8, full_result=True)

    def test_kernel_counters_are_optional_and_read_only_three_words(self):
        self.assertNotIn("native_kernel_instructions", self.inspect_count(32, full_result=True))
        self.assertEqual(self.inspect_count(32, kernel_size=12, full_result=True)
                         ["native_kernel_instructions"],
                         {"poll": 101, "object_walk": 202, "tile_query": 303})

    def test_kernel_counters_reject_unknown_extent(self):
        for extent in (0, 4, 8, 16):
            with self.subTest(extent=extent), self.assertRaisesRegex(ValueError, "native kernel counter extent"):
                self.inspect_count(32, kernel_size=extent, full_result=True)

    def test_function_counters_are_optional_and_read_exactly_two_words(self):
        original = self.inspect_count(32, full_result=True)
        self.assertNotIn("native_function_instructions", original)
        self.assertNotIn("native_function_entries", original)
        result = self.inspect_count(32, function_size=8, entry_size=8, full_result=True)
        self.assertEqual(result["native_function_instructions"],
                         {"movement": 1234567, "collision": 2345678})
        self.assertEqual(result["native_function_entries"],
                         {"movement": 34567, "collision": 45678})

    def test_function_counters_reject_each_wrong_extent(self):
        for argument in ("function_size", "entry_size"):
            for extent in (0, 4, 7, 12, 16):
                with self.subTest(argument=argument, extent=extent), \
                     self.assertRaisesRegex(ValueError, "native function counter extent"):
                    self.inspect_count(32, **{argument: extent}, full_result=True)

    def test_function_counters_require_elf_extents(self):
        with self.assertRaisesRegex(ValueError, "native function counter extent"):
            self.inspect_count(32, function_size=8, omit_function_size=True)

    def test_video_work_reads_exact_r09_or_r10_extent(self):
        original = {"demand_rebuilds": 1, "demand_cells_compared": 2,
                    "background_cells_covered": 3, "background_ids_required": 4}
        self.assertEqual(self.inspect_count(32, video_size=16, full_result=True)["video_work"], original)
        self.assertEqual(self.inspect_count(32, video_size=28, full_result=True)["video_work"],
                         {**original, "demand_cells_scanned": 5, "map_cells_scanned": 6, "map_cells_written": 7})
        with self.assertRaisesRegex(ValueError, "video work counter extent"):
            self.inspect_count(32, video_size=32, full_result=True)

    def test_video_phase_reads_seven_elapsed_time_words(self):
        self.assertEqual(self.inspect_count(32, phase_size=28, full_result=True)["video_phases_ms"],
                         {"select": 11, "demand": 22, "resolve": 33, "maps": 44,
                          "view": 55, "sprites": 66, "hud": 77})
        with self.assertRaisesRegex(ValueError, "video phase counter extent"):
            self.inspect_count(32, phase_size=24, full_result=True)

    def test_original_three_counters_do_not_consume_adjacent_memory(self):
        self.assertEqual(self.inspect_count(12),
                         {"sprite_clear": 11, "strided_clear": 22, "object_sort": 33})

    def test_r12_counters_are_optional_and_bounded(self):
        base = self.inspect_count(32, full_result=True)
        for key in ("rom_bus_fetches", "video_hud", "video_map", "video_sprite"):
            self.assertNotIn(key, base)
        found = self.inspect_count(32, rom_size=4, hud_size=16, map_size=16, sprite_size=16, full_result=True)
        self.assertEqual(found["rom_bus_fetches"], 1274766)
        self.assertEqual(found["video_hud"], {"rebuilds": 10, "cells_scanned": 20,
                         "candidates": 30, "empty_strips": 40})
        self.assertEqual(found["video_map"], {"slot_uploads": 50, "dependency_invalidations": 60,
                         "fallback_invalidations": 70, "full_maps": 80})
        self.assertEqual(found["video_sprite"], {"decoded_pieces": 90, "reused_frames": 100,
                         "overflow_frames": 110, "emitted_pieces": 120})

    def test_r12_counters_reject_wrong_symbol_extents(self):
        for field, correct in (("rom_size", 4), ("hud_size", 16), ("map_size", 16), ("sprite_size", 16)):
            for extent in (0, correct-1, correct+4):
                with self.subTest(field=field, extent=extent), self.assertRaisesRegex(ValueError, "counter extent"):
                    self.inspect_count(32, **{field: extent}, full_result=True)

    def test_extended_stage_counters_are_read_from_exact_extent(self):
        self.assertEqual(self.inspect_count(20),
                         {"sprite_clear": 11, "strided_clear": 22, "object_sort": 33,
                          "stage_fill": 44, "stage_copy": 55})

    def test_sprite_packet_counters_are_read_without_adjacent_memory(self):
        self.assertEqual(self.inspect_count(28),
                         {"sprite_clear": 11, "strided_clear": 22, "object_sort": 33,
                          "stage_fill": 44, "stage_copy": 55,
                          "sprite_pack": 66, "sprite_pack_flip": 77})

    def test_unknown_or_misaligned_extent_is_rejected(self):
        for size in (0, 4, 13, 16, 24, 36):
            with self.subTest(size=size), self.assertRaises(ValueError):
                self.inspect_count(size)

    def test_object_scan_counter_respects_eight_counter_extent(self):
        self.assertEqual(self.inspect_count(32),
                         {"sprite_clear": 11, "strided_clear": 22, "object_sort": 33,
                          "stage_fill": 44, "stage_copy": 55, "sprite_pack": 66,
                          "sprite_pack_flip": 77, "object_scan": 88})

    def test_address_without_explicit_extent_is_rejected(self):
        for incomplete in ({"omit_size": True}, {"plain_mapping": True}):
            with self.subTest(incomplete=incomplete), self.assertRaisesRegex(ValueError, "native counter array extent"):
                self.inspect_count(12, **incomplete)


if __name__ == "__main__":
    unittest.main()
