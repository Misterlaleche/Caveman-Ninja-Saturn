/* Renderer performance contract and differential command oracle. */
#ifdef CN_R12_SPRITE_PROFILE
static const void *r12_profile_target;
static unsigned int r12_sprite_passes;
void __attribute__((no_instrument_function, visibility("hidden")))
__cyg_profile_func_enter(void *function, void *caller)
{
    (void)caller;
    if (function == r12_profile_target) ++r12_sprite_passes;
}
void __attribute__((no_instrument_function, visibility("hidden")))
__cyg_profile_func_exit(void *function, void *caller)
{
    (void)function; (void)caller;
}
#endif
#include "graphics_video_harness.c"
#include "fixtures/r11_hud_reference.inc"
#include "fixtures/r11_sprites_reference.inc"

static unsigned char r12_program[CN_PROGRAM_BYTES];

static void r12_hud_begin(void)
{
    memset(test_commands, 0xa5, sizeof(test_commands));
    memset(test_keys, 0x5a, sizeof(test_keys));
    emit.commands = __jo_vdp1_reserve_commands(JO_VDP1_MAX_COMMANDS, &emit.keys, &emit.room);
    emit.used = 0;
    cn_video_stats.command_drops = 0;
}

static bool r12_init(const unsigned char *source, unsigned int bytes)
{
    board_reset(r12_program, CN_DEFAULT_DIP);
    test_source = source;
    test_source_bytes = bytes;
    return assets_stream_init(bytes, test_read, 0) && video_init();
}

int graphics_r12_sparse_hud(const unsigned char *source, unsigned int bytes)
{
#define CHECK(condition) do {if (!(condition)) return __LINE__;} while (0)
    CHECK(r12_init(source, bytes));
    board.ctrl[0][1] = 32;
    board.ctrl[0][5] = 0x80;
    board.ctrl[0][6] = 0x80;
    test_map_write(0, 64 + 4, 0x3001);
    unsigned int limits = 0;
    r12_hud_begin();
    draw_hud(false, &limits);
    CHECK(emit.used == 1 && !limits && !cn_video_stats.command_drops);
    unsigned int requests = assets_stats()->requests;
    r12_hud_begin();
    draw_hud(false, &limits);
    CHECK(emit.used == 1 && !limits && !cn_video_stats.command_drops);
    CHECK(assets_stats()->requests - requests <= 1);
    CHECK(test_commands[0].xa == 32 && test_commands[0].ya == 0);
    CHECK(test_commands[0].colr == (0xc000u | 0x30u));
    CHECK(cn_video_hud_stats.rebuilds == 1 && cn_video_hud_stats.cells_scanned == 2048);
    CHECK(cn_video_hud_stats.candidates == 2);
    test_map_write(0, 64 + 4, 0x5001);
    r12_hud_begin();
    draw_hud(false, &limits);
    CHECK(emit.used == 1 && test_commands[0].colr == (0xc000u | 0x50u));
    CHECK(cn_video_hud_stats.rebuilds == 1);
    test_map_write(0, 64 + 4, 4);
    r12_hud_begin();
    draw_hud(false, &limits);
    CHECK(emit.used == 0 && cn_video_hud_stats.rebuilds == 2);
    test_map_write(0, 64 + 63, 0x6001);
    board.ctrl[0][1] = 32u + 63u * 8u;
    r12_hud_begin();
    draw_hud(false, &limits);
    CHECK(emit.used == 1 && test_commands[0].xa == 0);
    CHECK(cn_video_hud_stats.rebuilds == 3);
    return 0;
#undef CHECK
}

static unsigned int r12_random_state = 0x902c78f1u;
static unsigned int r12_random(void)
{
    r12_random_state ^= r12_random_state << 13;
    r12_random_state ^= r12_random_state >> 17;
    r12_random_state ^= r12_random_state << 5;
    return r12_random_state;
}

static int r12_hud_parity(const unsigned char *source, unsigned int bytes, bool streaming)
{
#define CHECK(condition) do {if (!(condition)) return __LINE__;} while (0)
    static jo_vdp1_command reference[JO_VDP1_MAX_COMMANDS];
    static unsigned short reference_keys[JO_VDP1_MAX_COMMANDS];
    if (streaming) {
        CHECK(r12_init(source, bytes));
    } else {
        board_reset(r12_program, CN_DEFAULT_DIP);
        CHECK(assets_init(source, bytes) && video_init());
    }
    for (unsigned int sample = 0; sample < 640; ++sample) {
        if ((sample & 31u) == 0) board_reset(r12_program, CN_DEFAULT_DIP);
        bool mirror = (sample & 1u) != 0;
        board.ctrl[0][0] = mirror ? 0x80 : 0;
        board.ctrl[0][1] = (unsigned short)r12_random();
        board.ctrl[0][2] = (unsigned short)r12_random();
        board.ctrl[0][5] = (unsigned short)(0x80u | (((sample >> 2) & 15u) << 3));
        board.ctrl[0][6] = (unsigned short)(0x80u | (sample & 3u) |
                                (sample & 4u ? 0x40u : 0u) | (sample & 8u ? 0x20u : 0u));
        if (sample % 47u == 0) board.ctrl[0][5] &= 0x7fu;
        if (sample % 53u == 0) board.ctrl[0][6] &= 0x7fu;
        for (unsigned int i = 0; i < 1024; ++i)
            board.row[0][i] = (unsigned short)(sample & 16u ? r12_random() : 17u);
        unsigned int changed = 0;
        for (unsigned int cell = 0; cell < 2048; ++cell) {
            unsigned int old = board.map[0][cell], word;
            if (sample % 7u == 1) word = (old & 4095u) | ((r12_random() & 15u) << 12);
            else if (sample % 7u == 2) word = 1u | ((r12_random() & 15u) << 12);
            else if (sample % 7u == 3) word = 0;
            else {
                unsigned int value = r12_random();
                word = (value & 7u ? 0u : ((value >> 8) & 4095u)) | (value & 0xf000u);
            }
            changed |= old ^ word;
            board.map[0][cell] = (unsigned short)word;
        }
        if (sample && sample % 61u == 0) board_map_generations.id[0] = ~0u;
        if (sample == 620) board_map_generations.epoch = 0;
        board_map_notify(0, changed);
        unsigned int expected_limits = 0, actual_limits = 0;
        unsigned int misses = assets_stats()->misses;
        r12_hud_begin();
        r11_draw_hud(mirror, &expected_limits);
        unsigned int used = emit.used, drops = cn_video_stats.command_drops;
        unsigned int expected_misses = assets_stats()->misses - misses;
        memcpy(reference, test_commands, used * sizeof(reference[0]));
        memcpy(reference_keys, test_keys, used * sizeof(reference_keys[0]));
        misses = assets_stats()->misses;
        r12_hud_begin();
        draw_hud(mirror, &actual_limits);
        CHECK(expected_limits == actual_limits);
        CHECK(used == emit.used && drops == cn_video_stats.command_drops);
        CHECK(memcmp(reference, test_commands, used * sizeof(reference[0])) == 0);
        CHECK(memcmp(reference_keys, test_keys, used * sizeof(reference_keys[0])) == 0);
        CHECK(assets_stats()->misses - misses == expected_misses);
        CHECK(!test_memory_errors);
    }
    return 0;
#undef CHECK
}

int graphics_r12_hud_parity(const unsigned char *source, unsigned int bytes)
{
    return r12_hud_parity(source, bytes, true);
}

int graphics_r12_hud_partial_bank(const unsigned char *source, unsigned int bytes)
{
    return r12_hud_parity(source, bytes, false);
}

int graphics_r12_unrelated_background(const unsigned char *source, unsigned int bytes)
{
#define CHECK(condition) do {if (!(condition)) return __LINE__;} while (0)
    CHECK(r12_init(source, bytes));
    board.ctrl[0][5] = 0x8000;
    for (unsigned int tag = 0; tag < 4; ++tag) present_frame(tag);
    unsigned int scanned = video_work_stats()->map_cells_scanned;
    unsigned int written = video_work_stats()->map_cells_written;
    unsigned int epoch = assets_background_epoch();
    unsigned int saved = *(unsigned int *)(test_vdp2 + 2u * 8192u);
    board.ctrl[1][5] = 0x80;
    board.ctrl[1][7] = 0x11;
    for (unsigned int cell = 0; cell < 2048; ++cell) test_map_write(2, cell, 1);
    present_frame(4);
    CHECK(assets_background_epoch() == epoch + 1);
    CHECK(*(unsigned int *)(test_vdp2 + 2u * 8192u) == saved);
    CHECK(video_work_stats()->map_cells_scanned - scanned == 2048);
    CHECK(video_work_stats()->map_cells_written - written == 2048);
    int added = assets_slot(CN_ASSET_TILES2, 1);
    CHECK(added > 0);
    unsigned int actual = *(unsigned int *)(test_vdp2 + 8192u) & 0x7fffu;
    CHECK(actual == (0x40000u + 128u + (unsigned int)added * 128u) / 32u);
    CHECK(!assets_stats()->misses && !video_stats()->stale_views && !test_memory_errors);
    return 0;
#undef CHECK
}

int graphics_r12_map_rebindings(const unsigned char *source, unsigned int bytes)
{
#define CHECK(condition) do {if (!(condition)) return __LINE__;} while (0)
    static const unsigned int colors[4] = {0, 16, 32, 80};
    CHECK(r12_init(source, bytes));
    board.ctrl[0][5] = 0x8000;
    board.ctrl[1][5] = 0x8080;
    board.ctrl[1][7] = 0x1111;
    for (unsigned int tag = 0; tag < 160; ++tag) {
        unsigned int changed_plane = 1u + tag % 3u;
        for (unsigned int cell = 0; cell < 2048; ++cell) {
            unsigned int id = (tag * 67u + changed_plane * 1024u + cell % 64u) & 4095u;
            test_map_write(changed_plane, cell, (unsigned short)(id | ((cell & 15u) << 12)));
        }
        bool mirror = (tag / 11u) & 1u;
        board.ctrl[0][0] = mirror ? 0x80u : 0;
        board.ctrl[0][6] = (unsigned short)((tag & 3u) << 8);
        board.ctrl[1][6] = (unsigned short)(((tag >> 1) & 3u) | (((tag >> 2) & 3u) << 8));
        board.ctrl[0][5] = tag % 13u == 0 ? 0 : 0x8000u;
        board.ctrl[1][7] = tag & 16u ? 0x1100u : 0x1111u;
        present_frame(tag);
        unsigned int planes[3], limits = 0;
        choose_planes(planes, mirror, &limits);
        CHECK(!limits);
        for (unsigned int hardware = 0; hardware < 3; ++hardware) {
            unsigned int plane = planes[hardware];
            if (!enabled(plane)) continue;
            unsigned int flags = control(plane, 6);
            unsigned int kind = plane == 1 ? CN_ASSET_TILES1 : CN_ASSET_TILES2;
            unsigned int bank = plane >= 2 && !(control(plane, 7) & 0xf0u) ? 4096u : 0;
            const unsigned int *map = (const unsigned int *)(test_vdp2 +
                        (tag & 3u) * MAP_BYTES + hardware * 8192u);
            for (unsigned int cell = 0; cell < 2048; ++cell) {
                unsigned int word = board.map[plane][cell], flip = 0, color = word >> 12;
                if ((word & 0x8000u) && (flags & 3u)) {flip = flags & 3u; color &= 7u;}
                if (mirror) flip ^= 3u;
                int physical = assets_slot(kind, (word & 4095u) + bank);
                CHECK(physical >= 0);
                unsigned int pattern = (0x40000u + 128u + (unsigned int)physical * 128u) / 32u;
                unsigned int expected = ((color + colors[plane]) << 16) | pattern | (flip << 30);
                if (plane == 1) expected |= 1u << 29;
                CHECK(map[mirror ? 2047u - cell : cell] == expected);
            }
        }
        CHECK(!video_stats()->missing_resources && !video_stats()->stale_views);
        CHECK(!assets_stream_stats()->capacity_failures && !assets_stream_stats()->lifetime_errors);
        CHECK(!test_memory_errors);
    }
    CHECK(assets_stream_stats()->evictions > 0);
    return 0;
#undef CHECK
}

#ifdef CN_R12_SPRITE_PROFILE
int graphics_r12_sprite_work(const unsigned char *source, unsigned int bytes)
{
#define CHECK(condition) do {if (!(condition)) return __LINE__;} while (0)
    CHECK(r12_init(source, bytes));
    for (unsigned int object = 0; object < 256; ++object)
        board.display[object * 4] = 0x100;
    board.display[0] = 200;
    board.display[1] = 1;
    board.display[2] = 190;
    test_tag = 0;
    r12_sprite_passes = 0;
    r12_profile_target = (const void *)draw_sprites;
    video_draw();
    r12_profile_target = 0;
    CHECK(video_stats()->commands == 1 && !video_stats()->command_drops);
    CHECK(test_commands[0].xa == 82 && test_commands[0].ya == 32);
    CHECK(!video_stats()->missing_resources && !video_stats()->stale_views);
    /* Demand and drawing must share the complete geometry traversal. */
    CHECK(r12_sprite_passes == 1);
    return 0;
#undef CHECK
}
#endif

int graphics_r12_sprite_parity(const unsigned char *source, unsigned int bytes)
{
#define CHECK(condition) do {if (!(condition)) return __LINE__;} while (0)
    static jo_vdp1_command actual[JO_VDP1_MAX_COMMANDS];
    static unsigned short actual_keys[JO_VDP1_MAX_COMMANDS];
    static const unsigned int rooms[6] = {0, 1, 7, 31, 128, JO_VDP1_MAX_COMMANDS};
    unsigned int reused = 0, overflowed = 0;
    CHECK(r12_init(source, bytes));
    for (unsigned int sample = 0; sample < 320; ++sample) {
        bool dense = sample % 5u == 0, mirror = (sample & 1u) != 0;
        board.ticks = sample;
        for (unsigned int object = 0; object < 256; ++object) {
            unsigned int random = r12_random();
            unsigned int yw = dense ? (16u | 0x0e00u) :
                              (random & 511u) | ((object & 3u) << 9) | ((object & 4u) << 9);
            if (!dense && (object & 8u)) yw |= 0x1000u;
            if (!dense) yw |= (random >> 3) & 0x6000u;
            board.display[object * 4] = (unsigned short)yw;
            board.display[object * 4 + 1] = (unsigned short)(random & 511u);
            board.display[object * 4 + 2] = (unsigned short)((dense ? 128u : random >> 16) |
                                                       ((random >> 5) & 0xfe00u));
        }
        if (dense) board.display[1021] = 1023;
        if (sample) CHECK(assets_view_presented(sample - 1));
        CHECK(assets_view_begin(sample));
        r12_hud_begin();
        emit.room = rooms[sample % 6u];
        emit.prepared = emit.overflow = 0;
        draw_sprites(mirror, true);
        CHECK(assets_view_resolve());
        if (dense) CHECK(assets_slot(CN_ASSET_SPRITES, 1023) >= 0);
        unsigned int uploaded = assets_stream_stats()->tiles_uploaded;
        /* The original complete demand walk must discover no omitted tile,
           even when capacity zero prevented storing every prepared piece. */
        r11_draw_sprites(mirror, true);
        CHECK(assets_view_resolve());
        CHECK(assets_stream_stats()->tiles_uploaded == uploaded);
        if (emit.overflow) {draw_sprites(mirror, false); ++overflowed;}
        else {draw_prepared_sprites(); ++reused;}
        unsigned int used = emit.used, drops = cn_video_stats.command_drops;
        memcpy(actual, test_commands, used * sizeof(actual[0]));
        memcpy(actual_keys, test_keys, used * sizeof(actual_keys[0]));
        for (unsigned int i = 0; i < used; ++i)
            CHECK(test_commands[i].srca >= vdp1_base[CN_ASSET_SPRITES] / 8u);
        r12_hud_begin();
        emit.room = rooms[sample % 6u];
        r11_draw_sprites(mirror, false);
        CHECK(emit.used == used && cn_video_stats.command_drops == drops);
        CHECK(memcmp(actual, test_commands, used * sizeof(actual[0])) == 0);
        CHECK(memcmp(actual_keys, test_keys, used * sizeof(actual_keys[0])) == 0);
        CHECK(!assets_stream_stats()->lifetime_errors && !assets_stream_stats()->capacity_failures);
        CHECK(!test_memory_errors);
    }
    CHECK(reused && overflowed);
    return 0;
#undef CHECK
}

#ifdef CN_R15_CULL_PROFILE
int graphics_r15_sprite_cull_work(const unsigned char *source, unsigned int bytes)
{
#define CHECK(condition) do {if (!(condition)) return __LINE__;} while (0)
    CHECK(r12_init(source, bytes));
    for (unsigned int object = 0; object < 256; ++object) {
        /* Alternate the two independently invisible axes, including all
           chain heights/widths. The visible object remains in its order. */
        board.display[object * 4] = (unsigned short)((object & 7u) << 9);
        board.display[object * 4 + 1] = 1;
        board.display[object * 4 + 2] = 256;
        if (object & 1u) {
            board.display[object * 4] |= 256;
            board.display[object * 4 + 2] = 0;
        }
    }
    board.display[128 * 4] = 200;
    board.display[128 * 4 + 1] = 1;
    board.display[128 * 4 + 2] = 190;
    r15_geometry_setups = 0;
    test_tag = 0;
    video_draw();
    CHECK(video_stats()->commands == 1 && !video_stats()->command_drops);
    CHECK(test_commands[0].xa == 82 && test_commands[0].ya == 32);
    CHECK(cn_video_sprite_stats.decoded_pieces == 1);
    CHECK(r15_geometry_setups == 1); /* Work RED: baseline reaches all256. */
    CHECK(!video_stats()->missing_resources && !video_stats()->stale_views);
    return 0;
#undef CHECK
}
#endif

int graphics_r15_sprite_cull_boundaries(const unsigned char *source, unsigned int bytes)
{
#define CHECK(condition) do {if (!(condition)) return __LINE__;} while (0)
    static const unsigned short coordinates[2][6] = {
        {247, 248, 249, 391, 392, 393}, {255, 256, 257, 447, 448, 449}
    };
    static const unsigned int rooms[6] = {0, 1, 7, 31, 128, JO_VDP1_MAX_COMMANDS};
    static jo_vdp1_command actual[JO_VDP1_MAX_COMMANDS];
    static unsigned short actual_keys[JO_VDP1_MAX_COMMANDS];
    unsigned int sample = 0, reused = 0, overflowed = 0;
    CHECK(r12_init(source, bytes));
    for (unsigned int object = 0; object < 256; ++object)
        board.display[object * 4] = 256;
    /* Surviving neighbors check that culling never renumbers priority or
       changes the relative command order of the boundary chain. */
    board.display[4] = 200; board.display[5] = 65; board.display[6] = 190;
    board.display[1020] = 190; board.display[1021] = 97; board.display[1022] = 180;
    for (unsigned int mirror = 0; mirror < 2; ++mirror)
    for (unsigned int shape = 0; shape < 8; ++shape)
    for (unsigned int flip = 0; flip < 4; ++flip)
    for (unsigned int flash = 0; flash < 4; ++flash)
    for (unsigned int axis = 0; axis < 2; ++axis)
    for (unsigned int coordinate = 0; coordinate < 6; ++coordinate, ++sample) {
        board.ticks = flash & 1u;
        board.display[0] = (unsigned short)((shape << 9) | (flip << 13) |
                            ((flash & 2u) ? 0x1000u : 0u) |
                            (axis ? 16u : coordinates[axis][coordinate]));
        board.display[1] = 31;
        board.display[2] = (unsigned short)(0xa600u | (axis ? coordinates[axis][coordinate] : 128u));
        if (sample) CHECK(assets_view_presented(sample - 1));
        CHECK(assets_view_begin(sample));
        r12_hud_begin();
        emit.room = rooms[sample % 6u];
        emit.prepared = emit.overflow = 0;
        draw_sprites(mirror != 0, true);
        CHECK(assets_view_resolve());
        unsigned int uploaded = assets_stream_stats()->tiles_uploaded;
        r11_draw_sprites(mirror != 0, true);
        CHECK(assets_view_resolve());
        CHECK(assets_stream_stats()->tiles_uploaded == uploaded);
        if (emit.overflow) {draw_sprites(mirror != 0, false); ++overflowed;}
        else {draw_prepared_sprites(); ++reused;}
        unsigned int used = emit.used, drops = cn_video_stats.command_drops;
        memcpy(actual, test_commands, used * sizeof(actual[0]));
        memcpy(actual_keys, test_keys, used * sizeof(actual_keys[0]));
        r12_hud_begin(); emit.room = rooms[sample % 6u];
        r11_draw_sprites(mirror != 0, false);
        CHECK(emit.used == used && cn_video_stats.command_drops == drops);
        CHECK(memcmp(actual, test_commands, used * sizeof(actual[0])) == 0);
        CHECK(memcmp(actual_keys, test_keys, used * sizeof(actual_keys[0])) == 0);
        CHECK(!assets_stats()->misses && !test_memory_errors);
        CHECK(!assets_stream_stats()->capacity_failures && !assets_stream_stats()->lifetime_errors);
    }
    CHECK(sample == 3072 && reused && overflowed);
    return 0;
#undef CHECK
}

int graphics_r12_sprite_failed_load(const unsigned char *source, unsigned int bytes)
{
#define CHECK(condition) do {if (!(condition)) return __LINE__;} while (0)
    CHECK(r12_init(source, bytes));
    for (unsigned int object = 0; object < 256; ++object)
        board.display[object * 4] = 0x100;
    board.display[0] = 200;
    board.display[1] = 8193;
    board.display[2] = 190;
    /* Fail the page containing this never-loaded sprite, after reservation. */
    test_fail_offset = 2048u + 4096u * 32u + (4096u + 8192u + 8192u) * 128u;
    present_frame(0);
    CHECK(video_stats()->missing_resources > 0);
    CHECK(video_stats()->commands == 1 && test_commands[0].ctrl == JO_VDP1_CMD_POLYGON);
    CHECK(test_commands[0].srca == 0 && test_commands[0].size == 0);
    test_fail_offset = ~0u;
    present_frame(1);
    CHECK(video_stats()->commands == 2);
    CHECK(test_commands[0].ctrl == 0);
    CHECK(test_commands[0].srca >= vdp1_base[CN_ASSET_SPRITES] / 8u);
    CHECK(test_commands[1].ctrl == JO_VDP1_CMD_POLYGON && test_commands[1].srca == 0);
    CHECK(!video_stats()->stale_views && !test_memory_errors);
    return 0;
#undef CHECK
}
