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
    def inspect_count(self, size, *, omit_size=False, plain_mapping=False):
        ram = bytearray(1048576)
        struct.pack_into(">II", ram, 32, 0x434e5231, 1)
        struct.pack_into(">9I", ram, 512, 11, 22, 33, 44, 55, 66, 77, 88, 0xdeadbeef)
        ram[0::2], ram[1::2] = ram[1::2], ram[0::2]
        key = b"WorkRAMH"
        section = bytes([len(key)]) + key + struct.pack("<I", len(ram)) + ram
        header = b"MDFNSVST" + bytes(24)
        state = header + b"HIGH_RAM".ljust(32, b"\0") + struct.pack("<I", len(section)) + section
        # Real nm -S -n schema; only the process boundary is substituted.
        listing = "06000020 00000050 D _cn_stats\n06000200 %08x B _board_native_iterations\n" % size
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / "checkpoint.mc0"
            path.write_bytes(state)
            with patch.object(native_state.subprocess, "check_output", return_value=listing):
                symbols = native_state.symbols(Path(temp) / "exact.elf")
            if omit_size:
                del symbols.sizes["board_native_iterations"]
            if plain_mapping:
                symbols = dict(symbols)
            return native_state.inspect(path, symbols)["native_fused_iterations"]

    def test_original_three_counters_do_not_consume_adjacent_memory(self):
        self.assertEqual(self.inspect_count(12),
                         {"sprite_clear": 11, "strided_clear": 22, "object_sort": 33})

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
