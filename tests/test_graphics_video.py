"""Exercise actual renderer cache/map integration against bounded fake VRAM."""
import ctypes
from pathlib import Path
import subprocess
import tempfile
import unittest
from test_graphics_stream import fixture

ROOT = Path(__file__).resolve().parents[1]
REGISTERS = """BGON BKTAL BKTAU CCCTL CHCTLA CHCTLB CRAOFA CRAOFB CYCA0L CYCA0U
CYCA1L CYCA1U CYCB0L CYCB0U CYCB1L CYCB1U LSTA0L LSTA0U LSTA1L LSTA1U MPABN0
MPABN1 MPABN2 MPCDN0 MPCDN1 MPCDN2 MPOFN PLSZ PNCN0 PNCN1 PNCN2 PRINA PRINB
PRISA PRISB RAMCTL MZCTL ZMCTL SCRCTL SCXDN0 SCXDN1 SCXIN0 SCXIN1 SCXN2 SCYDN0 SCYDN1
SCYIN0 SCYIN1 SCYN2 SDCTL SFCCMD SFCODE SFPRMD SFSEL SPCTL VCSTAU VCSTAL WCTLA WCTLB WCTLC
WPEX0 WPEY0 WPSX0 WPSY0 ZMXDN0 ZMXDN1 ZMXIN0 ZMXIN1 ZMYDN0 ZMYDN1 ZMYIN0 ZMYIN1""".split()
HEADER = """#ifndef TEST_JO_H
#define TEST_JO_H
#include <stdbool.h>
#include <stdint.h>
typedef int jo_fixed;
typedef struct {
    unsigned short ctrl, link, pmod, colr, srca, size;
    short xa, ya, xb, yb, xc, yc, xd, yd;
    unsigned short grda, reserved;
} jo_vdp1_command;
extern unsigned char test_vdp1[0x80000], test_vdp2[0x80000];
extern unsigned short test_cram[2048], test_registers[128];
#define JO_VDP1_VRAM ((uintptr_t)test_vdp1)
#define JO_VDP2_VRAM ((uintptr_t)test_vdp2)
#define JO_VDP2_VRAM_A0 JO_VDP2_VRAM
#define JO_VDP2_VRAM_A1 (JO_VDP2_VRAM + 0x20000u)
#define JO_VDP2_CRAM ((uintptr_t)test_cram)
#define JO_VDP1_MAX_COMMANDS 640u
#define JO_VDP1_CMD_POLYGON 4u
#define JO_VDP1_COLOR_MODE_16_BANK 0u
#define JO_VDP1_END_CODE_DISABLE 0x80u
#define JO_VDP1_TRANSPARENT_PIXEL_DISABLE 0x40u
unsigned int jo_get_ticks(void);
void jo_dma_copy(const void *, void *, unsigned int);
void jo_memset(void *, int, unsigned int);
int jo_core_add_vblank_callback(void (*)(void));
void jo_core_remove_vblank_callback(int);
unsigned int __jo_vdp1_frame_tag(void);
bool __jo_vdp1_displayed_frame_changed(unsigned int *);
jo_vdp1_command *__jo_vdp1_reserve_commands(unsigned int, unsigned short **, unsigned int *);
void __jo_vdp1_commit_commands(unsigned int);
static inline unsigned short __jo_vdp1_sort_key(jo_fixed depth) {return (unsigned short)(depth >> 16);}
"""


def write_headers(work):
    work = Path(work)
    (work / "jo").mkdir(parents=True, exist_ok=True)
    (work / "internal").mkdir(parents=True, exist_ok=True)
    header = HEADER + "\n".join(
        f"#define JO_VDP2_{name} test_registers[{index}]" for index, name in enumerate(REGISTERS)) + "\n#endif\n"
    (work / "jo/jo.h").write_text(header)
    (work / "internal/vdp1_command_pipeline.h").write_text("#include <jo/jo.h>\n")


def video_harness_sources():
    return [str(ROOT / "tests/graphics_video_harness.c"), str(ROOT / "src/assets.c"),
            str(ROOT / "src/board.c"), *map(str, sorted((ROOT / "src/core/src/m68k").glob("*.c")))]


class GraphicsVideoTests(unittest.TestCase):
    def check_harness(self, function):
        with tempfile.TemporaryDirectory() as directory:
            work = Path(directory)
            write_headers(work)
            library = work / "video.so"
            result = subprocess.run(["cc", "-std=c11", "-O2", "-Wall", "-Wextra", "-Werror",
                                     "-shared", "-fPIC", "-I", str(work), "-I", str(ROOT / "src"),
                                     *video_harness_sources(),
                                     "-o", str(library)], capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            native = ctypes.CDLL(str(library))
            check = getattr(native, function)
            check.argtypes = (ctypes.c_void_p, ctypes.c_uint)
            check.restype = ctypes.c_int
            original = fixture()
            source = ctypes.create_string_buffer(original)
            failure_line = check(source, len(original))
            self.assertEqual(failure_line, 0, f"renderer harness failed at C line {failure_line}")

    def test_actual_renderer_refreshes_unchanged_maps_after_disabled_slot_reuse(self):
        self.check_harness("graphics_video_test")

    def test_cached_unique_demand_pins_every_view_and_tracks_bank_and_late_cell_changes(self):
        self.check_harness("graphics_video_demand_test")

    def test_four_stable_views_skip_validation_scans(self):
        self.check_harness("graphics_video_steady_test")

    def test_failed_background_page_recovers_on_unchanged_view(self):
        self.check_harness("graphics_video_failed_page_test")

    def test_stable_background_views_reuse_pins_without_repeating_id_requests(self):
        self.check_harness("graphics_video_reused_backgrounds_test")

    def test_palette_reuse_preserves_delayed_views_bus_edits_reset_and_wrap(self):
        self.check_harness("graphics_video_palette_test")

    def test_failed_startup_upload_preserves_loading_and_error_screen_registers(self):
        self.check_harness("graphics_video_startup_failure_test")

    def test_callback_failure_is_distinct_from_stream_read_and_preserves_error_screen(self):
        self.check_harness("graphics_video_callback_failure_test")


class ColumnScrollTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.directory = tempfile.TemporaryDirectory()
        cls.addClassCleanup(cls.directory.cleanup)
        work = Path(cls.directory.name)
        write_headers(work)
        library = work / "columns.so"
        result = subprocess.run(["cc", "-std=c11", "-O2", "-Wall", "-Wextra", "-Werror", "-shared", "-fPIC",
                                 "-I", str(work), "-I", str(ROOT / "src"),
                                 *video_harness_sources(),
                                 "-o", str(library)], capture_output=True, text=True)
        if result.returncode:
            raise AssertionError(result.stderr)
        cls.native = ctypes.CDLL(str(library))
        cls.native.graphics_prepare_columns.argtypes = (ctypes.c_void_p, ctypes.c_void_p,
                                                        ctypes.c_uint, ctypes.c_void_p)
        cls.vram = (ctypes.c_ubyte * 0x80000).in_dll(cls.native, "test_vdp2")

    def setUp(self):
        self.ctrl = [[0x10, 0, 0, 1217, 64162, 0x8080, 0x2080, 0x81],
                     [0x53, 530, 0, 265, 0, 0x8081, 0x20, 0x1100]]
        self.rows = [[0] * 1024 for _ in range(4)]
        self.rows[1][512:576] = [(i * 37 + 11) & 65535 for i in range(64)]
        self.rows[2][512:544] = [(i * 53 - 129) & 65535 for i in range(32)]

    def prepare(self, tag=0):
        ctrl = (ctypes.c_ushort * 16)(*(word for chip in self.ctrl for word in chip))
        rows = (ctypes.c_ushort * 4096)(*(word for plane in self.rows for word in plane))
        output = (ctypes.c_uint * 16)()
        self.native.graphics_prepare_columns(ctrl, rows, tag, output)
        return list(output)

    def read_word(self, offset):
        return ctypes.c_uint.from_buffer(self.vram, offset).value

    def assert_coordinates(self, result, tag=0, every_line=False):
        """Compare hardware source coordinates to independent DECO formulas."""
        self.assertEqual(result[0], 0)
        mirror = bool(self.ctrl[0][0] & 0x80)
        active = [slot for slot in range(2) if result[10] & (1 << (slot * 8))]
        for slot, plane in enumerate(result[1:4]):
            chip, half = divmod(plane, 2)
            control = self.ctrl[chip]
            flags = (control[6] >> (half * 8)) & 255
            mode = (control[5] >> (half * 8)) & 255
            sx, sy = control[1 + 2 * half:3 + 2 * half]
            for y in (range(240) if every_line else (0, 1, 73, 239)):
                row_index = ((sy + (247 - y if mirror else y + 8)) & 511) >> ((mode >> 3) & 15)
                row = self.rows[plane][row_index] if flags & 0x40 else 0
                saturn_sx = result[7 + slot]
                if slot < 2 and result[10] & (2 << (slot * 8)):
                    saturn_sx += self.read_word(0x20000 + (tag & 3) * 0x800 + slot * 0x400 + y * 4) >> 16
                for x in range(320):
                    original_x = sx + row + (287 - x if mirror else x - 32)
                    original_y = sy + (247 - y if mirror else y + 8)
                    if flags & 0x20:
                        original_y += self.rows[plane][512 + ((original_x & 511) >> (3 + (mode & 7)))]
                    actual_x = (saturn_sx + x) & 1023
                    actual_y = result[4 + slot] + y
                    if slot in active:
                        cell = (x + (saturn_sx & 7)) >> 3
                        entry = cell * len(active) + active.index(slot)
                        actual_y += self.read_word(0x24000 + (tag & 3) * 0x200 + entry * 4) >> 16
                    if mirror:
                        actual_x, actual_y = 1023 - actual_x, 511 - actual_y
                    self.assertEqual((actual_x & 1023, actual_y & 511),
                                     (original_x & 1023, original_y & 511),
                                     (plane, x, y, result))

    def test_two_column_planes_are_interleaved_with_valid_cycle_slots(self):
        result = self.prepare()
        self.assertEqual(result[1:4], [2, 1, 3])
        self.assertEqual(result[10] & 0x101, 0x101)
        self.assertEqual(result[11], 0xcdff)
        self.assertEqual((result[12] << 17) | (result[13] << 1), 0x24000)
        self.assert_coordinates(result)

    def test_scroll_phases_wrap_and_all_column_widths_preserve_source_pixels(self):
        for shift in range(8):
            self.ctrl[0][5] = 0x8080 | (shift << 8)
            for x in (0, 1, 7, 8, 31, 511, 512, 1023, 65535):
                self.ctrl[0][3] = x
                self.assert_coordinates(self.prepare())

    def test_column_only_global_flip_preserves_exact_source_coordinates(self):
        self.ctrl[0][0] |= 0x80
        for x in range(8):
            self.ctrl[0][3] = x
            self.assert_coordinates(self.prepare())

    def test_another_planes_row_scroll_coexists_and_tables_keep_separate_views(self):
        self.ctrl[1][6] = 0x40
        self.rows[2][:512] = [i * 3 for i in range(512)]
        first = self.prepare(0)
        self.assertEqual(first[10] & 0x303, 0x102)
        self.assert_coordinates(first, every_line=True)
        saved = bytes(self.vram[0x24000:0x24200])
        self.ctrl[0][3] += 8
        second = self.prepare(1)
        self.assertEqual(bytes(self.vram[0x24000:0x24200]), saved)
        self.assertNotEqual(bytes(self.vram[0x24200:0x24400]), saved)
        self.assert_coordinates(second, tag=1, every_line=True)

    def test_same_plane_rows_require_an_identical_column_sequence(self):
        self.ctrl[0][6] |= 0x4000
        self.rows[1][:512] = [(i & 1) * 512 for i in range(512)]
        result = self.prepare()
        self.assertEqual(result[10] & 0x300, 0x300)
        self.assert_coordinates(result, every_line=True)
        self.rows[1][:512] = [(i & 1) * 8 for i in range(512)]
        result = self.prepare()
        self.assertEqual(result[0] & 4, 4)
        self.assertEqual(result[10] & 0x100, 0)

    def test_three_varying_column_planes_keep_unsupported_mode_observable(self):
        self.ctrl[1][6] |= 0x2000
        self.rows[3][512:576] = list(range(64))
        result = self.prepare()
        self.assertEqual(result[0] & 4, 4)


if __name__ == "__main__":
    unittest.main()
