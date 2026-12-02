"""Sparse HUD and map work reduction must retain the original output."""
import ctypes
from pathlib import Path
import subprocess
import struct
import tempfile
import unittest

from test_graphics_stream import fixture
from test_graphics_video import write_headers

ROOT = Path(__file__).resolve().parents[1]


class SparseHudTests(unittest.TestCase):
    def check_harness(self, function):
        with tempfile.TemporaryDirectory() as directory:
            work = Path(directory)
            write_headers(work)
            target = work / "r12_video.so"
            sources = [ROOT / "tests/graphics_r12_harness.c", ROOT / "src/assets.c",
                       ROOT / "src/board.c", *sorted((ROOT / "src/core/src/m68k").glob("*.c"))]
            if function == "graphics_r15_sprite_cull_work":
                # Count entry to the existing geometry setup in a generated
                # test-only copy. Production has no extra counter or hook.
                video = (ROOT / "src/video.c").read_text()
                needle = "        unsigned int count = 1u << ((yw >> 9) & 3u);"
                self.assertEqual(video.count(needle), 1)
                generated_video = work / "counted_video.c"
                generated_video.write_text("static unsigned int r15_geometry_setups;\n" +
                    video.replace(needle, "        ++r15_geometry_setups;\n" + needle))
                generated_harness = work / "counted_harness.c"
                generated_harness.write_text((ROOT / "tests/graphics_video_harness.c").read_text().replace(
                    '#include "../src/video.c"', f'#include "{generated_video}"'))
                sources[0] = work / "counted_r12.c"
                sources[0].write_text((ROOT / "tests/graphics_r12_harness.c").read_text().replace(
                    '#include "graphics_video_harness.c"', f'#include "{generated_harness}"'))
            command = ["cc", "-std=c11", "-O2", "-Wall", "-Wextra", "-Werror",
                       "-shared", "-fPIC", "-I", str(work), "-I", str(ROOT / "src"),
                       *map(str, sources), "-o", str(target)]
            if function == "graphics_r12_sprite_work":
                command[1:1] = ["-finstrument-functions", "-DCN_R12_SPRITE_PROFILE=1"]
            if function == "graphics_r15_sprite_cull_work":
                command[1:1] = ["-DCN_R15_CULL_PROFILE=1", "-I", str(ROOT / "tests")]
            built = subprocess.run(command, capture_output=True, text=True)
            self.assertEqual(built.returncode, 0, built.stderr)
            native = ctypes.CDLL(str(target))
            check = getattr(native, function)
            check.argtypes = (ctypes.c_void_p, ctypes.c_uint)
            check.restype = ctypes.c_int
            if function == "graphics_r12_hud_partial_bank":
                source = bytearray(224)
                struct.pack_into(">8s6I", source, 0, b"CNJAS01\0", 1, len(source), 128, 4, 1, 0)
                for kind, (universe, tile_bytes) in enumerate(((4096, 32), (4096, 128),
                                                             (8192, 128), (16384, 128))):
                    struct.pack_into(">6I", source, 32 + kind * 24, universe, tile_bytes,
                                     0 if kind else 2, 224 if kind else 128,
                                     224 if kind else 160, 0 if kind else 64)
                struct.pack_into(">2H", source, 128, 1, 4)
                source[160:192] = bytes([0x31] * 32)
            else:
                source = bytearray(fixture())
                for code in range(0, 4096, 4):
                    source[2048 + code * 32:2048 + (code + 1) * 32] = bytes(32)
                if function.startswith(("graphics_r12_sprite", "graphics_r15_sprite")):
                    sprites = 2048 + 4096 * 32 + (4096 + 8192) * 128
                    for code in range(0, 16384, 4):
                        source[sprites + code * 128:sprites + (code + 1) * 128] = bytes(128)
            payload = ctypes.create_string_buffer(bytes(source))
            line = check(payload, len(source))
            self.assertEqual(line, 0, f"R12 graphics C harness failed at line {line}")

    def test_sparse_hud_reuses_transparency_without_empty_cell_lookups(self):
        self.check_harness("graphics_r12_sparse_hud")

    def test_640_scroll_flip_palette_generation_and_pressure_cases_match_r11(self):
        self.check_harness("graphics_r12_hud_parity")

    def test_partial_legacy_bank_keeps_missing_glyph_checks_and_slot_mapping(self):
        self.check_harness("graphics_r12_hud_partial_bank")

    def test_unrelated_background_upload_keeps_existing_map_resolutions(self):
        self.check_harness("graphics_r12_unrelated_background")

    def test_all_map_cells_remain_correct_through_slot_rebindings_and_bank_changes(self):
        self.check_harness("graphics_r12_map_rebindings")

    def test_sprite_demand_and_drawing_share_one_geometry_traversal(self):
        self.check_harness("graphics_r12_sprite_work")

    def test_sprite_order_transparency_chains_and_overflow_match_r11(self):
        self.check_harness("graphics_r12_sprite_parity")

    def test_invisible_whole_chains_skip_geometry_setup(self):
        self.check_harness("graphics_r15_sprite_cull_work")

    def test_chain_cull_boundaries_shapes_mirrors_flash_and_overflow_match_r11(self):
        self.check_harness("graphics_r15_sprite_cull_boundaries")

    def test_failed_sprite_read_never_publishes_an_unresolved_source_address(self):
        self.check_harness("graphics_r12_sprite_failed_load")


if __name__ == "__main__":
    unittest.main()
