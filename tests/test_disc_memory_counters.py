"""Decode physical guard bytes, not merely the application's success counter."""
from pathlib import Path
import struct
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import native_state


class DiscMemoryCounterTests(unittest.TestCase):
    def inspect_memory(self, *, extent=40, corrupt=None, low=True, bad_layout=False):
        high = bytearray(1048576)
        ram_low = bytearray(1048576)
        base, capacity = 0x002c0000, 31*8192
        cache, tail = base+16, base+16+capacity
        values = [0x434e444d, 1, base, capacity+32, cache, capacity, base, tail, 999, 0]
        if bad_layout:
            values[2] = 0x002bfff0  # Forbidden overlap with the original program.
        struct.pack_into(">II", high, 32, 0x434e5231, 1)
        struct.pack_into(">10I", high, 512, *values)
        struct.pack_into(">2I", high, 768, 123, capacity)
        struct.pack_into(">4I", ram_low, base-0x00200000, *([0x434e4c30]*4))
        struct.pack_into(">4I", ram_low, tail-0x00200000, *([0x434e4c31]*4))
        if corrupt is not None:
            (address, index) = (base, corrupt) if corrupt < 4 else (tail, corrupt-4)
            struct.pack_into(">I", ram_low, address-0x00200000+index*4, 0)
        chunks = []
        for name, memory in [("WorkRAMH", high), *(([("WorkRAML", ram_low)]) if low else [])]:
            memory[0::2], memory[1::2] = memory[1::2], memory[0::2]
            key = name.encode()
            chunks.append(bytes([len(key)])+key+struct.pack("<I", len(memory))+memory)
        payload = b"".join(chunks)
        state = b"MDFNSVST"+bytes(24)+b"RAM".ljust(32,b"\0")+struct.pack("<I",len(payload))+payload
        listing = ("06000020 00000050 D _cn_stats\n"
                   f"06000200 {extent:08x} B _cn_disc_memory_stats\n"
                   "06000300 00000008 B _cn_disc_cache_stats\n")
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory)/"checkpoint.mc0"
            path.write_bytes(state)
            with patch.object(native_state.subprocess, "check_output", return_value=listing):
                symbols = native_state.symbols(Path(directory)/"exact.elf")
            return native_state.inspect(path, symbols)["disc_memory"]

    def test_exact_physical_low_ram_guards_and_layout(self):
        result = self.inspect_memory()
        self.assertTrue(result["layout_valid"])
        self.assertTrue(result["guards_intact"])
        self.assertEqual(result["guard_checks"], 999)
        self.assertEqual(result["cache_bytes"], 253952)
        self.assertEqual(result["guard_head_words"], [0x434e4c30]*4)
        self.assertEqual(result["guard_tail_words"], [0x434e4c31]*4)

    def test_any_physical_guard_corruption_fails_even_with_zero_reported_failures(self):
        for index in range(8):
            with self.subTest(index=index):
                result = self.inspect_memory(corrupt=index)
                self.assertEqual(result["guard_failures"], 0)
                self.assertFalse(result["guards_intact"])

    def test_rom_overlap_layout_is_rejected_without_reading_outside_view(self):
        result = self.inspect_memory(bad_layout=True)
        self.assertFalse(result["layout_valid"])
        self.assertFalse(result["guards_intact"])

    def test_low_ram_and_exact_symbol_extent_are_required(self):
        for extent in (0, 36, 44):
            with self.subTest(extent=extent), self.assertRaisesRegex(ValueError, "disc memory counter extent"):
                self.inspect_memory(extent=extent)
        with self.assertRaisesRegex(ValueError, "WorkRAML missing"):
            self.inspect_memory(low=False)


if __name__ == "__main__":
    unittest.main()
