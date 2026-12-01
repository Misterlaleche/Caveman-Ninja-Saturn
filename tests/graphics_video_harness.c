/* Host-only renderer test: fake registers/VRAM, actual production video.c. */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <jo/jo.h>
#include "board.h"

unsigned char test_vdp1[0x80000], test_vdp2[0x80000];
unsigned short test_cram[2048], test_registers[128];
static unsigned int test_tag, test_changed, test_memory_errors;
static bool test_fail_vblank_allocation;
static jo_vdp1_command test_commands[JO_VDP1_MAX_COMMANDS];
static unsigned short test_keys[JO_VDP1_MAX_COMMANDS];
static unsigned int test_clock;
unsigned int jo_get_ticks(void) {return test_clock++;}

void jo_dma_copy(const void *source, void *destination, unsigned int bytes)
{
    uintptr_t first = (uintptr_t)destination, last = first + bytes;
    bool valid = (first >= (uintptr_t)test_vdp1 && last <= (uintptr_t)test_vdp1 + sizeof(test_vdp1)) ||
                 (first >= (uintptr_t)test_vdp2 && last <= (uintptr_t)test_vdp2 + sizeof(test_vdp2)) ||
                 (first >= (uintptr_t)test_cram && last <= (uintptr_t)test_cram + sizeof(test_cram));
    if (!valid || last < first) {
        ++test_memory_errors;
        return;
    }
    memcpy(destination, source, bytes);
}
void jo_memset(void *destination, int byte, unsigned int bytes) {memset(destination, byte, bytes);}
int jo_core_add_vblank_callback(void (*callback)(void))
{(void)callback; return test_fail_vblank_allocation ? 0 : 1;}
void jo_core_remove_vblank_callback(int id) {(void)id;}
unsigned int __jo_vdp1_frame_tag(void) {return test_tag;}
bool __jo_vdp1_displayed_frame_changed(unsigned int *tag)
{
    if (!test_changed) return false;
    test_changed = 0;
    *tag = test_tag;
    return true;
}
jo_vdp1_command *__jo_vdp1_reserve_commands(unsigned int wanted, unsigned short **keys, unsigned int *room)
{
    *keys = test_keys;
    *room = wanted < JO_VDP1_MAX_COMMANDS ? wanted : JO_VDP1_MAX_COMMANDS;
    return test_commands;
}
void __jo_vdp1_commit_commands(unsigned int used) {(void)used;}

#include "../src/video.c"

static const unsigned char *test_source;
static unsigned int test_source_bytes;
static unsigned int test_fail_offset = ~0u;
static bool test_read(void *context, unsigned int offset, void *output, unsigned int bytes)
{
    (void)context;
    if (offset == test_fail_offset) return false;
    if (offset > test_source_bytes || bytes > test_source_bytes - offset) return false;
    memcpy(output, test_source + offset, bytes);
    return true;
}

int graphics_video_startup_failure_test(const unsigned char *source, unsigned int bytes)
{
#define CHECK(condition) do {if (!(condition)) return __LINE__;} while (0)
    test_source = source;
    test_source_bytes = bytes;
    CHECK(assets_stream_init(bytes, test_read, 0));
    for (unsigned int i = 0; i < 128; ++i)
        test_registers[i] = (unsigned short)(0x5a00u + i);
    unsigned short before[128];
    memcpy(before, test_registers, sizeof(before));
    test_fail_offset = 4096; /* Fail after some glyph data was already uploaded. */
    CHECK(!video_init());
    CHECK(video_stats()->ready == 0);
    CHECK(cn_video_init_failure == CN_VIDEO_INIT_STREAM);
    CHECK(assets_stats()->error == CN_ASSET_READ_ERROR);
    CHECK(memcmp(before, test_registers, sizeof(before)) == 0);
    test_fail_offset = ~0u;
    CHECK(video_init());
    CHECK(video_stats()->ready == 1);
    CHECK(cn_video_init_failure == CN_VIDEO_INIT_NONE);
    CHECK(JO_VDP2_BGON == 0);
    return 0;
#undef CHECK
}

int graphics_video_callback_failure_test(const unsigned char *source, unsigned int bytes)
{
#define CHECK(condition) do {if (!(condition)) return __LINE__;} while (0)
    test_source = source;
    test_source_bytes = bytes;
    CHECK(assets_stream_init(bytes, test_read, 0));
    for (unsigned int i = 0; i < 128; ++i)
        test_registers[i] = (unsigned short)(0x6a00u + i);
    unsigned short before[128];
    memcpy(before, test_registers, sizeof(before));
    test_fail_vblank_allocation = true;
    CHECK(!video_init());
    CHECK(cn_video_init_failure == CN_VIDEO_INIT_CALLBACK);
    CHECK(video_stats()->ready == 0);
    CHECK(assets_stats()->error == CN_ASSET_OK);
    CHECK(assets_stream_stats()->tiles_uploaded == 0);
    CHECK(memcmp(before, test_registers, sizeof(before)) == 0);
    test_fail_vblank_allocation = false;
    CHECK(video_init());
    CHECK(cn_video_init_failure == CN_VIDEO_INIT_NONE);
    CHECK(video_stats()->ready == 1);
    return 0;
#undef CHECK
}

static void test_map_write(unsigned int plane, unsigned int cell, unsigned short word)
{
    unsigned int diff = board.map[plane][cell] ^ word;
    board.map[plane][cell] = word;
    board_map_notify(plane, diff);
}

static void present_frame(unsigned int tag)
{
    test_tag = board.ticks = tag;
    video_draw();
    test_changed = 1;
    video_blank();
}

static void test_frame(unsigned int tag, bool enable, unsigned int code, bool fill)
{
    board.ctrl[0][5] = enable ? 0x8000 : 0;
    for (unsigned int i = 0; i < 2048; ++i)
        test_map_write(1, i, (unsigned short)(fill ? i % 2047 : code));
    present_frame(tag);
}

int graphics_video_test(const unsigned char *source, unsigned int bytes)
{
#define CHECK(condition) do {if (!(condition)) return __LINE__;} while (0)
    test_source = source;
    test_source_bytes = bytes;
    CHECK(assets_stream_init(bytes, test_read, 0));
    CHECK(video_init());
    test_frame(0, true, 0, false);
    unsigned int original_pattern = *(unsigned int *)(test_vdp2 + 2 * 8192) & 0x7fff;
    CHECK(original_pattern == (0x40000 + 128) / 32);
    test_frame(1, true, 0, true); /* Fill all BG slots while preserving frame 0. */
    test_frame(2, false, 0, false);
    test_frame(3, true, 2047, false); /* Reuse old code 0's now-unpinned slot. */
    CHECK(assets_slot(CN_ASSET_TILES1, 2047) == 0);
    test_frame(4, false, 0, false);
    test_frame(5, true, 0, false); /* Restore code 0 in a different physical slot. */
    int replacement_slot = assets_slot(CN_ASSET_TILES1, 0);
    CHECK(replacement_slot > 0);
    for (unsigned int tag = 6; tag < 12; ++tag)
        test_frame(tag, false, 0, false);
    test_frame(12, true, 0, false);
    /* View slot 0 still has identical tile words from frame 0. The disabled
       draws at 4/8 must not hide its stale physical-slot mapping. */
    unsigned int actual_pattern = *(unsigned int *)(test_vdp2 + 2 * 8192) & 0x7fff;
    CHECK(actual_pattern == (0x40000u + 128u + (unsigned int)replacement_slot * 128u) / 32u);
    CHECK(actual_pattern != original_pattern);
    CHECK(test_memory_errors == 0);
    CHECK(video_stats()->stale_views == 0);
    CHECK(video_stats()->missing_resources == 0);
    CHECK(video_stats()->frames_presented == 13);
    CHECK(assets_stream_stats()->lifetime_errors == 0);
    CHECK(assets_stream_stats()->capacity_failures == 0);
    CHECK(assets_stream_stats()->peak_active_views <= 3);
    CHECK(cn_video_map_stats.dependency_invalidations > 0);
    return 0;
#undef CHECK
}

int graphics_video_demand_test(const unsigned char *source, unsigned int bytes)
{
#define CHECK(condition) do {if (!(condition)) return __LINE__;} while (0)
    test_source = source;
    test_source_bytes = bytes;
    CHECK(assets_stream_init(bytes, test_read, 0));
    CHECK(video_init());
    board.ctrl[0][5] = 0x8000;
    board.ctrl[1][5] = 0x8080;
    board.ctrl[1][7] = 0x1111;
    for (unsigned int i = 0; i < 1024; i += 4)
        board.display[i] = 0x100; /* Outside the viewport: isolate map work. */
    for (unsigned int plane = 1; plane <= 3; ++plane)
        for (unsigned int cell = 0; cell < 2048; ++cell)
            test_map_write(plane, cell, (unsigned short)(plane * 20 + cell % (plane + 2)));
    for (unsigned int tag = 0; tag < 8; ++tag) {
        if (tag == 2) /* Palette-only edits must not rebuild the ID set. */
            for (unsigned int cell = 0; cell < 2048; ++cell)
                test_map_write(1, cell, board.map[1][cell] | 0xf000u);
        if (tag == 3) /* Identical low IDs must acquire the new original bank. */
            board.ctrl[1][7] = 0x1100;
        if (tag == 4) {
            board.ctrl[0][5] = 0;
            test_map_write(1, 2047, 1234);
        }
        if (tag == 5)
            board.ctrl[0][5] = 0x8000;
        unsigned int before = assets_stats()->requests;
        test_tag = board.ticks = tag;
        video_draw();
        test_changed = 1;
        video_blank();
        CHECK(video_work_stats()->demand_rebuilds == (tag < 5 ? 3u : 4u));
        CHECK(assets_slot(CN_ASSET_TILES2, (tag >= 3 ? 4096u : 0u) + 40) >= 0);
        if (tag >= 5)
            CHECK(assets_slot(CN_ASSET_TILES1, 1234) >= 0);
        if (tag == 1 || tag == 7) {
            /* A cold view resolves all maps. Later unrelated slot uploads
               leave this established view intact; only its changed last
               cell needs a new resolution at tag7. Full-map demand remains
               the exact 12/13 distinct-ID set on every view. */
            unsigned int unique = tag == 1 ? 12u : 13u;
            unsigned int resolved = tag == 1 ? 6144u : 1u;
            CHECK(assets_stats()->requests - before == resolved + unique + 1u + (tag == 7));
        }
        unsigned int *bg = (unsigned int *)(test_vdp2 + (tag & 3u) * MAP_BYTES);
        int bank_slot = assets_slot(CN_ASSET_TILES2, (tag >= 3 ? 4096u : 0u) + 40);
        CHECK((bg[2048] & 0x7fffu) == (0x40000u + 128u + (unsigned int)bank_slot * 128u) / 32u);
        if (tag == 2)
            CHECK(((bg[4096 + 2047] >> 16) & 0x7fu) == 31u);
        if (tag >= 5) {
            int last = assets_slot(CN_ASSET_TILES1, 1234);
            CHECK((bg[4096 + 2047] & 0x7fffu) == (0x40000u + 128u + (unsigned int)last * 128u) / 32u);
        }
    }
    CHECK(video_stats()->missing_resources == 0);
    CHECK(assets_stream_stats()->lifetime_errors == 0);
    CHECK(assets_stream_stats()->capacity_failures == 0);
    CHECK(test_memory_errors == 0);
    /* Exhaustive low IDs fit the temporary dedup/list bounds, independent
       of the deliberately smaller physical BG cache capacity. */
    for (unsigned int cell = 0; cell < 2048; ++cell)
        test_map_write(3, cell, (unsigned short)cell);
    const MapDemand *all = background_ids(3);
    CHECK(all->count == 2048);
    for (unsigned int i = 0; i < all->count; ++i)
        CHECK(all->ids[i] == i);
    return 0;
#undef CHECK
}

/* Reuse all four rendered views without changing a word of the live map. */
int graphics_video_steady_test(const unsigned char *source, unsigned int bytes)
{
#define CHECK(condition) do {if (!(condition)) return __LINE__;} while (0)
    static unsigned char rom[CN_PROGRAM_BYTES];
    board_reset(rom, CN_DEFAULT_DIP);
    test_clock = ~3u; /* The first frame straddles a millisecond counter wrap. */
    test_source = source;
    test_source_bytes = bytes;
    CHECK(assets_stream_init(bytes, test_read, 0));
    CHECK(video_init());
    board.ctrl[0][5] = 0x8000;
    /* Keep tile 0 resident throughout, with tile 7 only in the last cell. */
    cpu.write16_cb(&cpu, 0x146ffe, 7);
    for (unsigned int tag = 0; tag < 4; ++tag)
        present_frame(tag);
    unsigned int compared = video_work_stats()->demand_cells_compared;
    unsigned int demand = video_work_stats()->demand_cells_scanned;
    unsigned int scanned = video_work_stats()->map_cells_scanned;
    unsigned int written = video_work_stats()->map_cells_written;
    CHECK(demand == 2048 && scanned == 8192 && written == 8192);
    for (unsigned int tag = 4; tag < 8; ++tag)
        present_frame(tag);
    CHECK(video_work_stats()->demand_cells_compared == compared);
    CHECK(assets_slot(CN_ASSET_TILES1, 7) >= 0);
    CHECK(video_work_stats()->demand_cells_scanned == demand);
    CHECK(video_work_stats()->map_cells_scanned == scanned);
    CHECK(video_work_stats()->map_cells_written == written);
    CHECK(video_stats()->frames_presented == 8);
    /* Disabled view 0 must catch up with a palette-only last-cell edit when
       reused, although other views have already consumed the same version. */
    board.ctrl[0][5] = 0;
    cpu.write8_cb(&cpu, 0x146ffe, 0xb0);
    present_frame(8);
    board.ctrl[0][5] = 0x8000;
    for (unsigned int tag = 9; tag < 13; ++tag) {
        present_frame(tag);
        unsigned int *map = (unsigned int *)(test_vdp2 + (tag & 3u) * MAP_BYTES + 2 * 8192);
        CHECK(((map[2047] >> 16) & 0x7fu) == 27u);
        CHECK(((map[2046] >> 16) & 0x7fu) == 16u);
    }
    CHECK(video_work_stats()->demand_cells_scanned == demand);
    CHECK(video_work_stats()->map_cells_scanned == scanned + 8192);
    CHECK(video_work_stats()->map_cells_written == written + 4);
    CHECK(cn_video_phase_stats.select_ms == 13 && cn_video_phase_stats.demand_ms == 13 &&
          cn_video_phase_stats.resolve_ms == 13 && cn_video_phase_stats.maps_ms == 13 &&
          cn_video_phase_stats.view_ms == 13 && cn_video_phase_stats.sprites_ms == 13 &&
          cn_video_phase_stats.hud_ms == 13);
    unsigned int *reset_map = (unsigned int *)(test_vdp2 + MAP_BYTES + 2 * 8192);
    int zero_slot = assets_slot(CN_ASSET_TILES1, 0);
    int seven_slot = assets_slot(CN_ASSET_TILES1, 7);
    CHECK(zero_slot >= 0 && seven_slot >= 0 && zero_slot != seven_slot);
    CHECK((reset_map[2047] & 0x7fffu) == (0x40000u + 128u + (unsigned int)seven_slot * 128u) / 32u);
    unsigned int epoch_before_reset = assets_background_epoch();
    board_reset(rom, CN_DEFAULT_DIP);
    board.ctrl[0][5] = 0x8000;
    present_frame(13);
    CHECK(assets_background_epoch() == epoch_before_reset);
    CHECK((reset_map[2047] & 0x7fffu) == (0x40000u + 128u + (unsigned int)zero_slot * 128u) / 32u);
    CHECK(((reset_map[2047] >> 16) & 0x7fu) == 16u);
    return 0;
#undef CHECK
}

int graphics_video_failed_page_test(const unsigned char *source, unsigned int bytes)
{
#define CHECK(condition) do {if (!(condition)) return __LINE__;} while (0)
    test_source = source;
    test_source_bytes = bytes;
    CHECK(assets_stream_init(bytes, test_read, 0));
    CHECK(video_init());
    /* The first tiles1 sector follows the header and 4096 32-byte glyphs. */
    test_fail_offset = 2048u + 4096u * 32u;
    test_frame(0, true, 7, false);
    unsigned int *map = (unsigned int *)(test_vdp2 + 2 * 8192);
    CHECK((map[2047] & 0x7fffu) == 0x40000u / 32u);
    CHECK(assets_stream_stats()->read_failures != 0);
    test_fail_offset = ~0u;
    for (unsigned int tag = 1; tag <= 4; ++tag)
        present_frame(tag);
    int slot = assets_slot(CN_ASSET_TILES1, 7);
    CHECK(slot >= 0);
    CHECK((map[2047] & 0x7fffu) == (0x40000u + 128u + (unsigned int)slot * 128u) / 32u);
    CHECK(cn_video_map_stats.fallback_invalidations > 0);
    return 0;
#undef CHECK
}

/* Expose actual prepared registers/tables for independent coordinate tests. */
void graphics_prepare_columns(const unsigned short *ctrl, const unsigned short *rows,
                              unsigned int tag, unsigned int output[16])
{
    memcpy(board.ctrl, ctrl, sizeof(board.ctrl));
    memcpy(board.row, rows, sizeof(board.row));
    bool mirror = (board.ctrl[0][0] & 0x80u) != 0;
    unsigned int limits = 0, planes[3], index = tag & 3u;
    choose_planes(planes, mirror, &limits);
    prepare_view(&views[index], index, planes, mirror, &limits);
    views[index].valid = 1;
    views[index].tag = tag;
    cn_video_stats.ready = 1;
    test_tag = tag;
    test_changed = 1;
    video_blank();
    output[0] = limits;
    for (unsigned int slot = 0; slot < 3; ++slot) {
        output[1 + slot] = planes[slot];
        output[4 + slot] = views[index].sy[slot];
        output[7 + slot] = views[index].sx[slot];
    }
    output[10] = views[index].scrctl;
    output[11] = JO_VDP2_CYCA1L;
    output[12] = JO_VDP2_VCSTAU;
    output[13] = JO_VDP2_VCSTAL;
    output[14] = JO_VDP2_LSTA0L;
    output[15] = JO_VDP2_LSTA1L;
}

int graphics_hud_init(const unsigned char *source, unsigned int bytes)
{
    test_source = source;
    test_source_bytes = bytes;
    return assets_stream_init(bytes, test_read, 0) && video_init();
}

void graphics_hud_draw(const unsigned short *ctrl, const unsigned short *rows,
                       const unsigned short *map, unsigned int output[3], void *commands)
{
    memcpy(board.ctrl, ctrl, sizeof(board.ctrl));
    memcpy(board.row, rows, sizeof(board.row));
    unsigned int changed = 0;
    for (unsigned int i = 0; i < 2048; ++i)
        changed |= board.map[0][i] ^ map[i];
    memcpy(board.map[0], map, sizeof(board.map[0]));
    board_map_notify(0, changed);
    unsigned int limits = 0;
    emit.commands = __jo_vdp1_reserve_commands(JO_VDP1_MAX_COMMANDS, &emit.keys, &emit.room);
    emit.used = 0;
    cn_video_stats.command_drops = 0;
    draw_hud((board.ctrl[0][0] & 0x80u) != 0, &limits);
    output[0] = limits;
    output[1] = emit.used;
    output[2] = cn_video_stats.command_drops;
    memcpy(commands, emit.commands, emit.used * sizeof(*emit.commands));
}
