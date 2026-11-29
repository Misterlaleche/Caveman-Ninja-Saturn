/* Host-only renderer test: fake registers/VRAM, actual production video.c. */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <jo/jo.h>
#include "board.h"

unsigned char test_vdp1[0x80000], test_vdp2[0x80000];
unsigned short test_cram[2048], test_registers[128];
static unsigned int test_tag, test_changed, test_memory_errors;
static jo_vdp1_command test_commands[JO_VDP1_MAX_COMMANDS];
static unsigned short test_keys[JO_VDP1_MAX_COMMANDS];
#ifndef CN_GRAPHICS_REPLAY
Board board;
#endif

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
int jo_core_add_vblank_callback(void (*callback)(void)) {(void)callback; return 1;}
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
    CHECK(assets_stats()->error == CN_ASSET_READ_ERROR);
    CHECK(memcmp(before, test_registers, sizeof(before)) == 0);
    test_fail_offset = ~0u;
    CHECK(video_init());
    CHECK(video_stats()->ready == 1);
    CHECK(JO_VDP2_BGON == 0);
    return 0;
#undef CHECK
}
static void test_frame(unsigned int tag, bool enable, unsigned int code, bool fill)
{
    test_tag = tag;
    board.ticks = tag;
    board.ctrl[0][5] = enable ? 0x8000 : 0;
    for (unsigned int i = 0; i < 2048; ++i)
        board.map[1][i] = (unsigned short)(fill ? i % 2047 : code);
    video_draw();
    test_changed = 1;
    video_blank();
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
            board.map[plane][cell] = (unsigned short)(plane * 20 + cell % (plane + 2));
    for (unsigned int tag = 0; tag < 8; ++tag) {
        if (tag == 2) /* Palette-only edits must not rebuild the ID set. */
            for (unsigned int cell = 0; cell < 2048; ++cell)
                board.map[1][cell] |= 0xf000u;
        if (tag == 3) /* Identical low IDs must acquire the new original bank. */
            board.ctrl[1][7] = 0x1100;
        if (tag == 4) {
            board.ctrl[0][5] = 0;
            board.map[1][2047] = 1234;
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
            /* First use of each view still rebuilds its maps, but full-map
               demand adds only 12/13 distinct-ID requests, never 6144. */
            unsigned int unique = tag == 1 ? 12u : 13u;
            CHECK(assets_stats()->requests - before == 6144u + unique + 1u + (tag == 7));
        }
    }
    CHECK(video_stats()->missing_resources == 0);
    CHECK(assets_stream_stats()->lifetime_errors == 0);
    CHECK(assets_stream_stats()->capacity_failures == 0);
    CHECK(test_memory_errors == 0);
    /* Exhaustive low IDs fit the temporary dedup/list bounds, independent
       of the deliberately smaller physical BG cache capacity. */
    for (unsigned int cell = 0; cell < 2048; ++cell)
        board.map[3][cell] = (unsigned short)cell;
    const MapDemand *all = background_ids(3);
    CHECK(all->count == 2048);
    for (unsigned int i = 0; i < all->count; ++i)
        CHECK(all->ids[i] == i);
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
    memcpy(board.map[0], map, sizeof(board.map[0]));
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
