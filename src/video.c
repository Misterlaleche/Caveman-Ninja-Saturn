/* CNinja video adapter: MAME cninja/deco16/decospr register semantics;
   Sega VDP2 manual 4.6 (patterns), 5.3 (line scroll), 11.1/11.2 (priority).
   The 256x240 arcade coordinates are centered in a 320x240 Saturn output;
   the same maps extend into the additional 32 pixels on each side.
   This backend deliberately reports unimplemented modes instead of claiming
   full DECO16 compatibility. Streaming caches retain every live frame's
   patterns until a newer matching VDP1 image is confirmed displayed. */
#include <jo/jo.h>
#include <internal/vdp1_command_pipeline.h>
#include "assets.h"
#include "board.h"
#include "video.h"

volatile unsigned int cn_video_init_failure;
volatile unsigned int cn_video_palette_rebuilds;

#define VIEW_COUNT CN_ASSETS_VIEW_COUNT
#define MAP_BYTES 0x6000u
#define LINE_BYTES 0x800u
#define COLUMN_OFFSET 0x4000u
#define COLUMN_BYTES 0x200u
#define COLUMN_CELLS 64u
#define BG_TEXTURE_OFFSET 0x40000u
#define VDP1_TEXTURE_OFFSET 0x10000u
#define STATUS_YELLOW 2046u
#define STATUS_RED 2047u

typedef struct {
    unsigned short colors[2048];
    unsigned short sy[3], sx[3], scrctl, bgon, sfprmd, priority_a, priority_b;
    unsigned int tag, tick;
    unsigned int palette_epoch, palette_word;
    volatile unsigned int valid;
} View;

typedef struct {
    jo_vdp1_command *commands;
    unsigned short *keys;
    unsigned int room, used, prepared, overflow;
} Emit;

typedef struct {
    unsigned short ids[2048];
    unsigned int count, board_epoch, id_generation;
} MapDemand;

typedef struct {
    unsigned char slots[(CN_ASSETS_BG_SLOTS + 7u) / 8u], missing;
} MapResidency;

static View views[VIEW_COUNT];
static unsigned short map_shadow[VIEW_COUNT][3][2048];
static unsigned int map_config[VIEW_COUNT][3];
static unsigned int map_word_generation[VIEW_COUNT][3], last_board_epoch;
static MapResidency map_residency[VIEW_COUNT][3];
static unsigned char char_nonempty[4096 / 8], sprite_nonempty[16384 / 8];
static unsigned int vdp1_base[4], vdp2_base[4];
static CnVideoStats cn_video_stats;
static volatile CnVideoWorkStats cn_video_work_stats;
volatile CnVideoPhaseStats cn_video_phase_stats;
volatile CnVideoHudStats cn_video_hud_stats;
volatile CnVideoMapStats cn_video_map_stats;
volatile CnVideoSpriteStats cn_video_sprite_stats;
static MapDemand map_demand[3];
static struct {
    unsigned int epoch, generation[3], config, tag, valid;
} previous_backgrounds;
/* Full streaming glyphs are immutable and use their original ID as the
   physical slot. Two words cover one complete 64-cell HUD row; scrolling
   rotates this occupancy mask instead of visiting transparent cells. */
static struct {
    unsigned int bits[32][2], board_epoch, id_generation;
} hud_rows;
static Emit emit;
/* Only the VBlank callback writes these. Cache metadata is main-thread only:
   an interrupt never races a pin-mask read/modify/write or a slot upload. */
static volatile unsigned int displayed_tag, displayed_valid;

_Static_assert(VIEW_COUNT * MAP_BYTES <= 0x20000u, "VDP2 A0 map overflow");
_Static_assert(VIEW_COUNT * LINE_BYTES <= 0x20000u, "VDP2 A1 line table overflow");
_Static_assert(COLUMN_OFFSET >= VIEW_COUNT * LINE_BYTES && COLUMN_OFFSET > 0x3001u,
               "VDP2 column tables overlap line tables/back color");
_Static_assert(COLUMN_OFFSET + VIEW_COUNT * COLUMN_BYTES <= 0x20000u,
               "VDP2 A1 column table overflow");

static unsigned int control(unsigned int plane, unsigned int index)
{
    return (board.ctrl[plane >> 1][index] >> (8 * (plane & 1))) & 255u;
}

static bool enabled(unsigned int plane)
{
    return (control(plane, 5) & 0x80u) != 0;
}

static unsigned short original_color(unsigned int index)
{
    unsigned int a = board.pal[index * 2], b = board.pal[index * 2 + 1];
    return (unsigned short)(((b >> 3) & 31u) | ((b >> 6) & 0x3e0u) | ((a << 7) & 0x7c00u));
}

static bool varying_columns(unsigned int plane)
{
    if (!enabled(plane) || !(control(plane, 6) & 0x20u))
        return false;
    unsigned int shift = control(plane, 5) & 7u;
    unsigned int count = 64u >> shift;
    if (!count)
        count = 1;
    unsigned int first = board.row[plane][512];
    for (unsigned int i = 1; i < count; ++i)
        if (board.row[plane][512 + i] != first)
            return true;
    return false;
}

/* A constant table remains an ordinary Y offset on any Saturn plane. The
   fallback for an unrepresentable varying table stays explicitly flagged. */
static unsigned int column_offset(unsigned int plane, unsigned int *limits)
{
    if (!enabled(plane) || !(control(plane, 6) & 0x20u))
        return 0;
    if (varying_columns(plane))
        *limits |= CN_VIDEO_COLUMN_SCROLL;
    return board.row[plane][512];
}

static unsigned int row_offset(unsigned int plane, unsigned int line, bool mirror)
{
    if (!(control(plane, 6) & 0x40u))
        return 0;
    unsigned int start = 1 + 2 * (plane & 1u);
    unsigned int y = board.ctrl[plane >> 1][start + 1] + (mirror ? 247u - line : line + 8u);
    unsigned int height_mask = (control(plane, 6) & 0x80u) ? 255u : 511u;
    unsigned int shift = (control(plane, 5) >> 3) & 15u;
    return board.row[plane][(y & height_mask) >> shift];
}

static bool varying_rows(unsigned int plane, bool mirror)
{
    if (!enabled(plane) || !(control(plane, 6) & 0x40u))
        return false;
    unsigned int first = row_offset(plane, 0, mirror);
    for (unsigned int line = 1; line < 240; ++line)
        if (row_offset(plane, line, mirror) != first)
            return true;
    return false;
}

/* VDP2 table entry zero applies to the partially visible 8-pixel source cell
   at the left edge. Entries then follow screen order, not original ID order.
   The original DECO column table wraps every 512 source pixels and each entry
   spans 8 << control_low_3 pixels. Mirror reverses the cell traversal. */
static unsigned int column_cell_value(unsigned int plane, unsigned int cell,
                                       unsigned int line, bool mirror)
{
    unsigned int start = 1 + 2 * (plane & 1u);
    unsigned int x = board.ctrl[plane >> 1][start] + row_offset(plane, line, mirror);
    x = mirror ? ((x + 287u) & ~7u) - cell * 8u : ((x - 32u) & ~7u) + cell * 8u;
    unsigned int index = (x & 511u) >> (3u + (control(plane, 5) & 7u));
    return board.row[plane][512u + index];
}

static bool columns_fit_rows(unsigned int plane, bool mirror)
{
    /* The original simultaneous-scroll mirrored raster path is still a
       separate unsupported mode. Do not turn its flag off incidentally. */
    if (mirror && (control(plane, 6) & 0x40u))
        return false;
    if (!varying_rows(plane, mirror))
        return true;
    /* One Saturn column table is reused on every visible line. Row-scroll
       values may differ only when their required sequence remains identical.
       Fractional source-cell alignment follows the horizontal line scroll. */
    for (unsigned int line = 1; line < 240; ++line)
        for (unsigned int cell = 0; cell < 41; ++cell)
            if (column_cell_value(plane, cell, line, mirror) !=
                column_cell_value(plane, cell, 0, mirror))
                return false;
    return true;
}

static void choose_planes(unsigned int planes[3], bool mirror, unsigned int *limits)
{
    /* NBG2 has neither line nor vertical-cell scroll. Reserve NBG0/NBG1 for
       whichever original planes actually need either per-line/per-cell data. */
    unsigned int fixed = 0;
    for (unsigned int plane = 1; plane <= 3; ++plane)
        if (!varying_rows(plane, mirror) && !varying_columns(plane)) {
            fixed = plane;
            break;
        }
    if (!fixed) {
        /* If only column demand overflows the two capable planes, let the
           ordinary column fallback report flag4 for that particular plane. */
        for (unsigned int plane = 1; plane <= 3; ++plane)
            if (!varying_rows(plane, mirror)) {
                fixed = plane;
                break;
            }
        if (!fixed) {
            fixed = 1;
            *limits |= CN_VIDEO_THREE_ROW_PLANES;
        }
    }
    planes[2] = fixed;
    unsigned int slot = 0;
    for (unsigned int plane = 3; plane > 0; --plane)
        if (plane != fixed)
            planes[slot++] = plane;
}

static unsigned int background_pattern(unsigned int plane, unsigned int code,
                                        MapResidency *residency, bool streaming)
{
    unsigned int kind = plane == 1 ? CN_ASSET_TILES1 : CN_ASSET_TILES2;
    int slot = assets_slot(kind, code);
    if (slot < 0) {
        residency->missing = 1;
        return BG_TEXTURE_OFFSET / 32; /* Clear pattern; miss is observable. */
    }
    if (streaming)
        residency->slots[(unsigned int)slot >> 3] |= (unsigned char)(1u << (slot & 7));
    return (vdp2_base[kind] + (unsigned int)slot * 128) / 32;
}

static void invalidate_background_slot(unsigned int physical_slot)
{
    unsigned int byte = physical_slot >> 3, bit = 1u << (physical_slot & 7u);
    ++cn_video_map_stats.slot_uploads;
    for (unsigned int view = 0; view < VIEW_COUNT; ++view)
        for (unsigned int slot = 0; slot < 3; ++slot) {
            if (map_config[view][slot] == ~0u)
                continue;
            const MapResidency *residency = &map_residency[view][slot];
            bool dependent = (residency->slots[byte] & bit) != 0;
            if (dependent || residency->missing) {
                map_config[view][slot] = ~0u;
                cn_video_map_stats.dependency_invalidations += dependent;
                cn_video_map_stats.fallback_invalidations += residency->missing != 0;
            }
        }
}

static void prepare_maps(unsigned int view_index, const unsigned int planes[3], bool mirror,
                         unsigned int *limits)
{
    static const unsigned int palette_base[4] = {0, 16, 32, 80};
    bool streaming = assets_streaming();
    /* Board resets/wraps invalidate every cached word. Physical background
       rebindings invalidate their exact dependent maps in the uploader. */
    if (last_board_epoch != board_map_generations.epoch || !board_map_generations.epoch)
        jo_memset(map_config, 0xff, sizeof(map_config));
    last_board_epoch = board_map_generations.epoch;
    for (unsigned int slot = 0; slot < 3; ++slot) {
        unsigned int plane = planes[slot];
        if (!enabled(plane))
            continue;
        unsigned int flags = control(plane, 6);
        if (flags & 0x80u) {
            *limits |= CN_VIDEO_BG_8X8;
            continue;
        }
        unsigned int upper = plane >= 2 && !(control(plane, 7) & 0xf0u);
        unsigned int config = plane | (upper << 3) | ((flags & 3u) << 4) | ((unsigned)mirror << 6);
        bool all = map_config[view_index][slot] != config;
        unsigned int generation = board_map_generations.word[plane];
        if (!all && map_word_generation[view_index][slot] == generation)
            continue;
        MapResidency *residency = &map_residency[view_index][slot];
        if (all) {
            jo_memset(residency, 0, sizeof(*residency));
            ++cn_video_map_stats.full_maps;
        }
        /* Partial edits only add dependencies. Keeping a removed cell's old
           slot is conservative: it can cause a later full refresh, never a
           stale reference. A full map refresh rebuilds the exact set. */
        unsigned int written = 0;
        cn_video_work_stats.map_cells_scanned += 2048;
        volatile unsigned int *destination = (volatile unsigned int *)(JO_VDP2_VRAM_A0 +
            view_index * MAP_BYTES + slot * 8192);
        for (unsigned int index = 0; index < 2048; ++index) {
            unsigned int word = board.map[plane][index];
            if (!all && map_shadow[view_index][slot][index] == word)
                continue;
            map_shadow[view_index][slot][index] = (unsigned short)word;
            unsigned int flip = 0, palette = word >> 12;
            if ((word & 0x8000u) && (flags & 3u)) {
                flip = flags & 3u;
                palette &= 7u;
            }
            if (mirror)
                flip ^= 3u;
            unsigned int pattern = background_pattern(plane, (word & 4095u) + upper * 4096u,
                                                       residency, streaming);
            unsigned int value = ((palette + palette_base[plane]) << 16) | pattern | (flip << 30);
            if (plane == 1)
                value |= 1u << 29; /* PF2: enable dot-specific priority. */
            destination[mirror ? 2047 - index : index] = value;
            ++written;
        }
        cn_video_work_stats.map_cells_written += written;
        map_config[view_index][slot] = config;
        map_word_generation[view_index][slot] = generation;
    }
}

static void prepare_view(View *view, unsigned int view_index, const unsigned int planes[3],
                         bool mirror, unsigned int *limits)
{
    static const unsigned int priorities[4] = {7, 4, 3, 1};
    view->bgon = view->sfprmd = view->priority_a = view->priority_b = view->scrctl = 0;
    for (unsigned int slot = 0; slot < 3; ++slot) {
        unsigned int plane = planes[slot];
        unsigned int start = 1 + 2 * (plane & 1u);
        const unsigned short *c = board.ctrl[plane >> 1];
        bool show = enabled(plane) && !(control(plane, 6) & 0x80u);
        if (show) {
            view->bgon |= 1u << slot;
            if (plane == 3)
                view->bgon |= 1u << (8 + slot); /* PF4 pen zero is opaque. */
        }
        if (plane == 1)
            view->sfprmd |= 2u << (slot * 2);
        if (slot < 2)
            view->priority_a |= priorities[plane] << (slot * 8);
        else
            view->priority_b = (unsigned short)priorities[plane];
        bool cell_scroll = show && slot < 2 && varying_columns(plane) &&
                           columns_fit_rows(plane, mirror);
        if (cell_scroll)
            view->scrctl |= 1u << (slot * 8);
        unsigned int y = c[start + 1] + (cell_scroll ? 0 : column_offset(plane, limits));
        view->sy[slot] = (unsigned short)((mirror ? 264u - y : y + 8u) & 511u);
        if (slot < 2 && varying_rows(plane, mirror)) {
            view->scrctl |= 2u << (slot * 8);
            view->sx[slot] = 0;
            volatile unsigned int *lines = (volatile unsigned int *)(JO_VDP2_VRAM_A1 +
                view_index * LINE_BYTES + slot * 0x400);
            for (unsigned int line = 0; line < 240; ++line) {
                unsigned int x = c[start] + row_offset(plane, line, mirror);
                lines[line] = ((mirror ? 736u - x : x - 32u) & 1023u) << 16;
            }
        } else {
            unsigned int x = c[start] + row_offset(plane, 0, mirror);
            view->sx[slot] = (unsigned short)((mirror ? 736u - x : x - 32u) & 1023u);
        }
    }
    unsigned int column_mask = view->scrctl & 0x101u;
    if (column_mask) {
        volatile unsigned int *columns = (volatile unsigned int *)(JO_VDP2_VRAM_A1 +
            COLUMN_OFFSET + view_index * COLUMN_BYTES);
        unsigned int entry = 0;
        /* Sega VDP2 manual5.3: when both are active, entries alternate
           NBG0/NBG1. Reserve64 pairs, including cells beyond the 320 viewport. */
        for (unsigned int cell = 0; cell < COLUMN_CELLS; ++cell)
            for (unsigned int slot = 0; slot < 2; ++slot)
                if (column_mask & (1u << (slot * 8))) {
                    unsigned int value = column_cell_value(planes[slot], cell, 0, mirror);
                    columns[entry++] = ((mirror ? 0u - value : value) & 511u) << 16;
                }
    }
    unsigned int epoch = board_palette_generations.epoch;
    unsigned int generation = board_palette_generations.word;
    if (!epoch || view->palette_epoch != epoch || view->palette_word != generation) {
        /* This view is available to build; displayed/pending palettes stay
           in their own views. The board changes only on the main thread.
           Sticky-zero epochs always take this original conversion path. */
        for (unsigned int index = 0; index < 2048; ++index)
            view->colors[index] = original_color(index);
        /* These CRAM entries are outside CNinja's referenced 0x000..0x5ff
           range. They are status UI only, never replacement ROM artwork. */
        view->colors[STATUS_YELLOW] = 0x03ff;
        view->colors[STATUS_RED] = 0x001f;
        view->palette_epoch = epoch;
        view->palette_word = generation;
        ++cn_video_palette_rebuilds;
    }
}

static jo_vdp1_command *command(int depth)
{
    if (emit.used >= emit.room) {
        ++cn_video_stats.command_drops;
        return 0;
    }
    unsigned int index = emit.used++;
    emit.keys[index] = __jo_vdp1_sort_key((jo_fixed)(depth * 65536));
    jo_vdp1_command *result = emit.commands + index;
    result->link = result->grda = 0;
    return result;
}

static int texture(unsigned int kind, unsigned int code)
{
    int slot = assets_slot(kind, code);
    if (slot < 0)
        return -1;
    const unsigned char *mask = kind == CN_ASSET_CHARS ? char_nonempty : sprite_nonempty;
    if (!(mask[(unsigned int)slot >> 3] & (1u << (slot & 7))))
        return -1;
    return (int)((vdp1_base[kind] + (unsigned int)slot * assets_tile_bytes(kind)) / 8);
}

static void sprite_rectangle(int x, int y, unsigned int width, unsigned int height,
                              int source, unsigned int palette, unsigned int flip, int depth)
{
    if (source < 0 || x >= 320 || x + (int)width <= 0 || y >= 240 || y + (int)height <= 0)
        return;
    jo_vdp1_command *c = command(depth);
    if (!c)
        return;
    c->ctrl = (unsigned short)(flip << 4);
    c->pmod = JO_VDP1_END_CODE_DISABLE | JO_VDP1_COLOR_MODE_16_BANK;
    c->colr = (unsigned short)palette;
    c->srca = (unsigned short)source;
    c->size = (unsigned short)(((width / 8) << 8) | height);
    c->xa = (short)x;
    c->ya = (short)y;
}

static void sprite_piece(int x, int y, unsigned int size, int source, unsigned int palette,
                         unsigned int flip, int depth)
{
    sprite_rectangle(x, y, size, size, source, palette, flip, depth);
}

static void prepare_sprite(int x, int y, unsigned int tile, unsigned int palette,
                            unsigned int flip, int depth)
{
    /* The reserved area belongs to the building frame until the main-thread
       __jo_vdp1_end_frame after this callback. VBlank never changes its
       pointer. Original IDs remain private until resolution and compaction;
       only the final emit.used commands are committed to Jo. */
    if (emit.prepared >= emit.room) {
        emit.overflow = 1;
        return;
    }
    unsigned int index = emit.prepared++;
    jo_vdp1_command *piece = emit.commands + index;
    piece->ctrl = (unsigned short)(flip << 4);
    piece->pmod = JO_VDP1_END_CODE_DISABLE | JO_VDP1_COLOR_MODE_16_BANK;
    piece->colr = (unsigned short)palette;
    piece->srca = (unsigned short)tile;
    piece->size = 0x0210u;
    piece->xa = (short)x;
    piece->ya = (short)y;
    emit.keys[index] = __jo_vdp1_sort_key((jo_fixed)(depth * 65536));
}

static void draw_prepared_sprites(void)
{
    for (unsigned int input = 0; input < emit.prepared; ++input) {
        const jo_vdp1_command *piece = emit.commands + input;
        int source = texture(CN_ASSET_SPRITES, piece->srca);
        if (source < 0)
            continue;
        unsigned int output = emit.used++;
        jo_vdp1_command *destination = emit.commands + output;
        /* Output never overtakes input. Copy only fields consumed by a normal
           sprite, preserving the same unused bytes as the original emitter. */
        destination->ctrl = piece->ctrl;
        destination->pmod = piece->pmod;
        destination->colr = piece->colr;
        destination->size = piece->size;
        destination->xa = piece->xa;
        destination->ya = piece->ya;
        destination->srca = (unsigned short)source;
        destination->link = destination->grda = 0;
        emit.keys[output] = emit.keys[input];
    }
}

static void draw_sprites(bool mirror, bool demand_only)
{
    unsigned int decoded = 0;
    /* Priority bitmap rendering in MAME visits 255..0 and blocks later
       opaque sprite pixels. Painter-order VDP1 must therefore visit 0..255;
       each winning sprite's own priority then participates in VDP2 mixing. */
    for (unsigned int index = 0; index < 1024; index += 4) {
        unsigned int yw = board.display[index], code = board.display[index + 1];
        unsigned int xw = board.display[index + 2];
        if ((yw & 0x1000u) && (board.ticks & 1u))
            continue;
        /* Even an eight-high, two-wide chain cannot intersect 320x240 in
           these raw-coordinate intervals. Global mirror reflects the same
           rectangles, so visibility is unchanged. Reject before decoding;
           survivors keep the original exact per-piece clipping below. */
        if (((yw & 511u) - 248u) <= 144u || ((xw & 511u) - 256u) <= 192u)
            continue;
        unsigned int count = 1u << ((yw >> 9) & 3u);
        int multi = (int)count - 1;
        int x = xw & 511, y = yw & 511;
        if (x >= 256) x -= 512;
        if (y >= 256) y -= 512;
        x = 240 - x;
        y = 240 - y;
        unsigned int fx = (yw >> 13) & 1u, fy = (yw >> 14) & 1u;
        code &= ~(count - 1u);
        int increment = fy ? -1 : 1;
        if (!fy)
            code += (unsigned int)multi;
        int step = -16;
        if (mirror) {
            x = 240 - x;
            y = 240 - y;
            fx ^= 1u;
            fy ^= 1u;
            step = 16;
        }
        unsigned int priority = xw >> 14;
        if (priority > 2)
            priority = 2;
        unsigned int color = (priority << 14) | (0x300u + ((xw >> 9) & 31u) * 16u);
        for (; multi >= 0; --multi) {
            int py = y + step * multi - 8;
            for (unsigned int column = 0; column <= ((yw >> 11) & 1u); ++column) {
                int px = x + (mirror ? 16 : -16) * (int)column + 32;
                if (px >= 320 || px <= -16 || py >= 240 || py <= -16)
                    continue;
                unsigned int tile = (unsigned int)((int)code - multi * increment - (int)(column * count)) & 16383u;
                if (demand_only) {
                    assets_require(CN_ASSET_SPRITES, tile);
                    ++decoded;
                    prepare_sprite(px, py, tile, color, fx | (fy << 1), 1000 - (int)(index / 4));
                } else
                    sprite_piece(px, py, 16, texture(CN_ASSET_SPRITES, tile), color,
                                 fx | (fy << 1), 1000 - (int)(index / 4));
            }
        }
    }
    cn_video_sprite_stats.decoded_pieces += decoded;
}

static const MapDemand *background_ids(unsigned int plane)
{
    MapDemand *cached = &map_demand[plane - 1];
    if (!board_map_generations.epoch || cached->board_epoch != board_map_generations.epoch ||
        cached->id_generation != board_map_generations.id[plane]) {
        unsigned char seen[512];
        jo_memset(seen, 0, sizeof(seen));
        cached->count = 0;
        for (unsigned int cell = 0; cell < 2048; ++cell) {
            unsigned int code = board.map[plane][cell] & 4095u;
            unsigned int flag = 1u << (code & 7u);
            if (!(seen[code >> 3] & flag)) {
                seen[code >> 3] |= (unsigned char)flag;
                cached->ids[cached->count++] = (unsigned short)code;
            }
        }
        cached->board_epoch = board_map_generations.epoch;
        cached->id_generation = board_map_generations.id[plane];
        cn_video_work_stats.demand_cells_scanned += 2048;
        ++cn_video_work_stats.demand_rebuilds;
    }
    return cached;
}

static bool reuse_backgrounds(unsigned int tag)
{
    unsigned int config = 0, generation[3];
    for (unsigned int plane = 1; plane <= 3; ++plane) {
        bool active = enabled(plane) && !(control(plane, 6) & 0x80u);
        generation[plane - 1] = active ? board_map_generations.id[plane] : 0;
        if (active) {
            config |= 1u << plane;
            if (plane >= 2 && !(control(plane, 7) & 0xf0u))
                config |= 1u << (plane + 4);
        }
    }
    bool same = board_map_generations.epoch && previous_backgrounds.valid &&
                previous_backgrounds.epoch == board_map_generations.epoch &&
                previous_backgrounds.config == config;
    for (unsigned int i = 0; i < 3; ++i)
        if (previous_backgrounds.generation[i] != generation[i])
            same = false;
    bool reused = same && assets_view_reuse_backgrounds(previous_backgrounds.tag);
    previous_backgrounds.epoch = board_map_generations.epoch;
    previous_backgrounds.config = config;
    previous_backgrounds.tag = tag;
    previous_backgrounds.valid = 1;
    for (unsigned int i = 0; i < 3; ++i)
        previous_backgrounds.generation[i] = generation[i];
    return reused;
}

static void require_view(const unsigned int planes[3], bool mirror, unsigned int tag)
{
    /* prepare_maps may resolve any of the 2048 cells, including unchanged
       words. The cached list covers every unique ID in that complete map.
       Pin the complete set on EVERY new view. An unchanged set can inherit
       those exact physical pins from the last fully resolved live view;
       changed IDs/banks/enables/epoch and any failed resolution use the list.
       Palette, flip, scroll and plane assignment do not change this union. */
    bool reused = reuse_backgrounds(tag);
    for (unsigned int slot = 0; slot < 3; ++slot) {
        unsigned int plane = planes[slot];
        if (!enabled(plane) || (control(plane, 6) & 0x80u))
            continue;
        unsigned int kind = plane == 1 ? CN_ASSET_TILES1 : CN_ASSET_TILES2;
        unsigned int bank = plane >= 2 && !(control(plane, 7) & 0xf0u) ? 4096u : 0;
        const MapDemand *cached = background_ids(plane);
        cn_video_work_stats.background_cells_covered += 2048;
        cn_video_work_stats.background_ids_required += cached->count;
        /* Palette/flip edits do not change IDs. A bank change still takes
           effect immediately because this offset is never cached. */
        if (!reused)
            for (unsigned int i = 0; i < cached->count; ++i)
                assets_require(kind, cached->ids[i] + bank);
    }
    /* Uses the exact same chain, flash, wrap and clipping decisions as draw.
       All 4096 HUD chars are immutable, so they need no per-view pin. */
    draw_sprites(mirror, true);
}

static bool hud_rows_aligned(unsigned int sy)
{
    /* VDP1 source addresses are multiples of8 bytes. For an8-pixel4bpp
       glyph that means every second source row. Each pair must have one
       horizontal offset; larger runs can then share an8x2/4/6/8 command. */
    for (unsigned int row = 0; row < 31; ++row)
        for (unsigned int line = 0; line < 8; line += 2) {
            unsigned int y = row * 8u - (sy & 7u) + line;
            if (row_offset(0, y, false) != row_offset(0, y + 1u, false))
                return false;
        }
    return true;
}

static void prepare_hud_rows(void)
{
    if (board_map_generations.epoch &&
        hud_rows.board_epoch == board_map_generations.epoch &&
        hud_rows.id_generation == board_map_generations.id[0])
        return;
    for (unsigned int row = 0; row < 32; ++row)
        for (unsigned int half = 0; half < 2; ++half) {
            unsigned int bits = 0;
            for (unsigned int column = 0; column < 32; ++column) {
                unsigned int code = board.map[0][row * 64 + half * 32 + column] & 4095u;
                if (char_nonempty[code >> 3] & (1u << (code & 7u)))
                    bits |= 1u << column;
            }
            hud_rows.bits[row][half] = bits;
        }
    hud_rows.board_epoch = board_map_generations.epoch;
    hud_rows.id_generation = board_map_generations.id[0];
    ++cn_video_hud_stats.rebuilds;
    cn_video_hud_stats.cells_scanned += 2048;
}

/* SH2 has no count-trailing-zero instruction. A bounded word/byte/nibble
   search avoids a compiler runtime helper and skips whole empty row spans. */
static unsigned int hud_first_bit(unsigned int bits)
{
    static const unsigned char nibble[16] = {0, 0, 1, 0, 2, 0, 1, 0, 3, 0, 1, 0, 2, 0, 1, 0};
    unsigned int offset = 0;
    if (!(bits & 0xffffu)) { bits >>= 16; offset = 16; }
    if (!(bits & 0xffu)) { bits >>= 8; offset += 8; }
    if (!(bits & 0xfu)) { bits >>= 4; offset += 4; }
    return offset + nibble[bits & 15u];
}

static void draw_hud(bool mirror, unsigned int *limits)
{
    if (!enabled(0))
        return;
    unsigned int flags = control(0, 6);
    if (!(flags & 0x80u)) {
        *limits |= CN_VIDEO_HUD_16X16;
        return;
    }
    unsigned int sy = board.ctrl[0][2] + 8u + column_offset(0, limits);
    bool variable = varying_rows(0, mirror);
    bool odd_rows = assets_streaming();
    if (odd_rows)
        prepare_hud_rows();
    bool strips = variable && (odd_rows || hud_rows_aligned(sy)) &&
                  !(mirror && (flags & 0x60u) == 0x60u);
    if (variable && !strips)
        *limits |= CN_VIDEO_HUD_ROW_SCROLL;
    unsigned int candidates = 0, empty_strips = 0;
    for (unsigned int row = 0; row < 31; ++row) {
        int y = (int)(row * 8) - (int)(sy & 7u);
        unsigned int cy = ((sy >> 3) + row) & 31u;
        for (unsigned int top = 0; top < 8;) {
            unsigned int granularity = odd_rows ? 1u : 2u;
            unsigned int height = strips ? granularity : 8u;
            unsigned int offset = row_offset(0, strips ? (unsigned int)(y + (int)top) : 0, strips ? false : mirror);
            while (strips && top + height < 8 &&
                   row_offset(0, (unsigned int)(y + (int)(top + height)), false) == offset)
                height += granularity;
            unsigned int sx = board.ctrl[0][1] + offset - 32u;
            unsigned int visible[2] = {~0u, 0x1ffu};
            if (odd_rows) {
                unsigned int first = (sx >> 3) & 63u, shift = first & 31u;
                unsigned int low = hud_rows.bits[cy][first >> 5];
                unsigned int high = hud_rows.bits[cy][(first >> 5) ^ 1u];
                visible[0] = low >> shift;
                visible[1] = high >> shift;
                if (shift) {
                    visible[0] |= high << (32u - shift);
                    visible[1] |= low << (32u - shift);
                }
                visible[1] &= 0x1ffu; /* Exactly columns 32..40 of the view. */
            }
            if (!(visible[0] | visible[1]))
                ++empty_strips;
            for (unsigned int half = 0; half < 2; ++half) {
                unsigned int bits = visible[half];
                while (bits) {
                    unsigned int column = half * 32u + hud_first_bit(bits);
                    bits &= bits - 1u;
                    ++candidates;
                    unsigned int cx = ((sx >> 3) + column) & 63u;
                    unsigned int word = board.map[0][cy * 64 + cx];
                    int x = (int)(column * 8) - (int)(sx & 7u);
                    int py = y + (int)top;
                    if (x >= 320 || x + 8 <= 0 || py >= 240 || py + (int)height <= 0)
                        continue;
                    unsigned int flip = 0, palette = word >> 12;
                    if ((word & 0x8000u) && (flags & 3u)) {
                        flip = flags & 3u;
                        palette &= 7u;
                    }
                    /* The mask proved this full-stream glyph is nonempty. The
                       legacy partial bank still uses its checked ID mapping. */
                    int source = odd_rows ? (int)(vdp1_base[CN_ASSET_CHARS] / 8u +
                                                  (word & 4095u) * 4u) :
                                            texture(CN_ASSET_CHARS, word & 4095u);
                    if (source >= 0) {
                        unsigned int first = flip & 2u ? 8u - top - height : top;
                        if (first & 1u)
                            source += CN_ASSETS_CHAR_BYTES / 8u;
                        source += (int)(first / 2u);
                    }
                    if (mirror) {
                        x = 320 - x - 8;
                        py = 240 - py - (int)height;
                        flip ^= 3u;
                    }
                    sprite_rectangle(x, py, 8, height, source, 0xc000u | palette * 16, flip, 0);
                }
            }
            top += height;
        }
    }
    cn_video_hud_stats.candidates += candidates;
    cn_video_hud_stats.empty_strips += empty_strips;
}

static void rectangle(int x0, int y0, int x1, int y1, unsigned int color, int depth)
{
    jo_vdp1_command *c = command(depth);
    if (!c)
        return;
    c->ctrl = JO_VDP1_CMD_POLYGON;
    c->pmod = JO_VDP1_END_CODE_DISABLE | JO_VDP1_TRANSPARENT_PIXEL_DISABLE;
    c->colr = (unsigned short)(0xc000u | color);
    /* These fields are unused by polygons. Clear private prepared tile IDs
       when a resource/command warning occupies a discarded sprite slot. */
    c->srca = c->size = 0;
    c->xa = c->xd = (short)x0;
    c->xb = c->xc = (short)x1;
    c->ya = c->yb = (short)y0;
    c->yc = c->yd = (short)y1;
}

static void hardware_layout(void)
{
    JO_VDP2_RAMCTL = 0x1300;
    /* Three pattern-name fetches in A0; three character fetches in B0/B1.
       Both halves reserve matching CPU-access slots for uploads. */
    JO_VDP2_CYCA0L = 0x012f;
    JO_VDP2_CYCA0U = 0xfeee;
    JO_VDP2_CYCA1L = 0xffff;
    JO_VDP2_CYCA1U = 0xfeee;
    JO_VDP2_CYCB0L = JO_VDP2_CYCB1L = 0xfeee;
    JO_VDP2_CYCB0U = JO_VDP2_CYCB1U = 0x456f;
    JO_VDP2_CHCTLA = 0x0101;
    JO_VDP2_CHCTLB = 0x0001;
    JO_VDP2_PNCN0 = JO_VDP2_PNCN1 = JO_VDP2_PNCN2 = 0;
    JO_VDP2_PLSZ = JO_VDP2_MPOFN = 0;
    JO_VDP2_ZMXIN0 = JO_VDP2_ZMYIN0 = JO_VDP2_ZMXIN1 = JO_VDP2_ZMYIN1 = 1;
    JO_VDP2_ZMXDN0 = JO_VDP2_ZMYDN0 = JO_VDP2_ZMXDN1 = JO_VDP2_ZMYDN1 = 0;
    JO_VDP2_ZMCTL = JO_VDP2_MZCTL = 0;
    JO_VDP2_SCXIN0 = JO_VDP2_SCXIN1 = JO_VDP2_SCXDN0 = JO_VDP2_SCXDN1 = 0;
    JO_VDP2_SCYDN0 = JO_VDP2_SCYDN1 = 0;
    JO_VDP2_SPCTL = 0;
    JO_VDP2_CRAOFA = JO_VDP2_CRAOFB = 0;
    JO_VDP2_PRISA = 0x0406; /* sprite0=6, sprite1=4 */
    JO_VDP2_PRISB = 0x0702; /* sprite2=2, HUD=7 */
    JO_VDP2_SFSEL = 0;
    JO_VDP2_SFCODE = 0x00f0; /* pens8..15 select PF2 priority5, others4. */
    JO_VDP2_SFCCMD = JO_VDP2_CCCTL = JO_VDP2_SDCTL = 0;
    JO_VDP2_SCRCTL = 0;
    JO_VDP2_WPSX0 = 64;
    JO_VDP2_WPEX0 = 574;
    JO_VDP2_WPSY0 = 0;
    JO_VDP2_WPEY0 = 239;
    JO_VDP2_WCTLA = 0;
    JO_VDP2_WCTLB = 0;
    JO_VDP2_WCTLC = 0;
}

static void video_blank(void)
{
    unsigned int tag;
    if (!cn_video_stats.ready || !__jo_vdp1_displayed_frame_changed(&tag))
        return;
    unsigned int index = tag & (VIEW_COUNT - 1);
    const View *view = &views[index];
    if (!view->valid || view->tag != tag) {
        ++cn_video_stats.stale_views;
        return;
    }
    hardware_layout();
    for (unsigned int slot = 0; slot < 3; ++slot) {
        unsigned int page = (index * MAP_BYTES + slot * 8192) / 4096;
        unsigned int pair = page | ((page + 1) << 8);
        if (slot == 0)
            JO_VDP2_MPABN0 = JO_VDP2_MPCDN0 = (unsigned short)pair;
        else if (slot == 1)
            JO_VDP2_MPABN1 = JO_VDP2_MPCDN1 = (unsigned short)pair;
        else
            JO_VDP2_MPABN2 = JO_VDP2_MPCDN2 = (unsigned short)pair;
    }
    unsigned int lines = (0x20000u + index * LINE_BYTES) / 2;
    JO_VDP2_LSTA0U = (unsigned short)(lines >> 16);
    JO_VDP2_LSTA0L = (unsigned short)lines;
    JO_VDP2_LSTA1U = (unsigned short)((lines + 0x200) >> 16);
    JO_VDP2_LSTA1L = (unsigned short)(lines + 0x200);
    unsigned int column_mask = view->scrctl & 0x101u;
    unsigned int column_address = (0x20000u + COLUMN_OFFSET + index * COLUMN_BYTES) / 2;
    JO_VDP2_VCSTAU = (unsigned short)(column_address >> 16);
    JO_VDP2_VCSTAL = (unsigned short)column_address;
    /* VDP2 manual3.3: NBG0 atT0/T1, NBG1 atT0..T2, same bank and NBG0 first.
       A0 keeps its three pattern-name reads; both A halves retain matching
       idle/CPU slots atT4..T7 for safe main-thread uploads. */
    JO_VDP2_CYCA1L = column_mask == 0x101u ? 0xcdffu :
                    column_mask == 1u ? 0xcfffu : column_mask ? 0xdfffu : 0xffffu;
    JO_VDP2_SCYIN0 = view->sy[0];
    JO_VDP2_SCYIN1 = view->sy[1];
    JO_VDP2_SCYN2 = view->sy[2];
    JO_VDP2_SCXIN0 = view->sx[0];
    JO_VDP2_SCXIN1 = view->sx[1];
    JO_VDP2_SCXN2 = view->sx[2];
    JO_VDP2_SCRCTL = view->scrctl;
    JO_VDP2_PRINA = view->priority_a;
    JO_VDP2_PRINB = view->priority_b;
    JO_VDP2_SFPRMD = view->sfprmd;
    jo_dma_copy(view->colors, (void *)JO_VDP2_CRAM, sizeof(view->colors));
    /* MAME clears the viewport to palette512 before its opaque PF4. */
    *(volatile unsigned short *)(JO_VDP2_VRAM_A1 + 0x3000) = view->colors[512];
    JO_VDP2_BKTAU = 1;
    JO_VDP2_BKTAL = 0x1800;
    JO_VDP2_BGON = view->bgon;
    displayed_tag = tag;
    __asm__ volatile("" ::: "memory");
    displayed_valid = 1;
    ++cn_video_stats.frames_presented;
    cn_video_stats.last_tick = view->tick;
}

static bool upload_stream_tile(void *context, unsigned int kind, unsigned int slot,
                                const unsigned char *pixels, unsigned int bytes)
{
    (void)context;
    if (kind == CN_ASSET_CHARS || kind == CN_ASSET_SPRITES) {
        unsigned int capacity = kind == CN_ASSET_CHARS ? 4096u : CN_ASSETS_SPRITE_SLOTS;
        unsigned int length = kind == CN_ASSET_CHARS ? 32u : 128u;
        if (slot >= capacity || bytes != length)
            return false;
        unsigned char *mask = kind == CN_ASSET_CHARS ? char_nonempty : sprite_nonempty;
        mask[slot >> 3] &= (unsigned char)~(1u << (slot & 7));
        for (unsigned int i = 0; i < bytes; ++i)
            if (pixels[i]) {
                mask[slot >> 3] |= (unsigned char)(1u << (slot & 7));
                break;
            }
        jo_dma_copy(pixels, (void *)(JO_VDP1_VRAM + vdp1_base[kind] + slot * length), length);
        if (kind == CN_ASSET_CHARS) {
            unsigned char shifted[32] __attribute__((aligned(4)));
            for (unsigned int i = 0; i < 32; ++i)
                shifted[i] = pixels[(i + 4u) & 31u];
            jo_dma_copy(shifted, (void *)(JO_VDP1_VRAM + vdp1_base[kind] +
                                        CN_ASSETS_CHAR_BYTES + slot * length), length);
        }
        return true;
    }
    if ((kind != CN_ASSET_TILES1 && kind != CN_ASSET_TILES2) ||
        slot >= CN_ASSETS_BG_SLOTS || bytes != 128)
        return false;
    unsigned char cells[128] __attribute__((aligned(4)));
    for (unsigned int cell = 0; cell < 4; ++cell) {
        unsigned int offset = (cell >> 1) * 64 + (cell & 1) * 4;
        for (unsigned int row = 0; row < 8; ++row)
            for (unsigned int column = 0; column < 4; ++column)
                cells[cell * 32 + row * 4 + column] = pixels[offset + row * 8 + column];
    }
    invalidate_background_slot(slot);
    jo_dma_copy(cells, (void *)(JO_VDP2_VRAM + BG_TEXTURE_OFFSET + 128u + slot * 128u), 128u);
    return true;
}

bool video_init(void)
{
    cn_video_init_failure = CN_VIDEO_INIT_NONE;
    if (!assets_stats()->ready) {
        cn_video_init_failure = CN_VIDEO_INIT_ASSETS;
        return false;
    }
    if (cn_video_stats.ready) {
        cn_video_init_failure = CN_VIDEO_INIT_ALREADY_READY;
        return false;
    }
    jo_memset(&cn_video_stats, 0, sizeof(cn_video_stats));
    cn_video_work_stats = (CnVideoWorkStats){0};
    cn_video_phase_stats = (CnVideoPhaseStats){0};
    cn_video_hud_stats = (CnVideoHudStats){0};
    cn_video_map_stats = (CnVideoMapStats){0};
    cn_video_sprite_stats = (CnVideoSpriteStats){0};
    cn_video_palette_rebuilds = 0;
    jo_memset(&hud_rows, 0, sizeof(hud_rows));
    jo_memset(map_demand, 0, sizeof(map_demand));
    jo_memset(&previous_backgrounds, 0, sizeof(previous_backgrounds));
    jo_memset(views, 0, sizeof(views));
    jo_memset(map_config, 0xff, sizeof(map_config));
    jo_memset(char_nonempty, 0, sizeof(char_nonempty));
    jo_memset(sprite_nonempty, 0, sizeof(sprite_nonempty));
    jo_memset(map_residency, 0, sizeof(map_residency));
    jo_memset(map_word_generation, 0, sizeof(map_word_generation));
    last_board_epoch = 0;
    displayed_valid = 0;
    /* Jo returns zero on allocation failure. Reserve the callback before
       taking over VDP2, while the ordinary loading/error screen still works. */
    int vblank_id = jo_core_add_vblank_callback(video_blank);
    if (!vblank_id) {
        cn_video_init_failure = CN_VIDEO_INIT_CALLBACK;
        return false;
    }
    if (assets_streaming()) {
        vdp1_base[CN_ASSET_CHARS] = VDP1_TEXTURE_OFFSET;
        vdp1_base[CN_ASSET_SPRITES] = VDP1_TEXTURE_OFFSET + CN_ASSETS_CHAR_VRAM_BYTES;
        vdp2_base[CN_ASSET_TILES1] = vdp2_base[CN_ASSET_TILES2] = BG_TEXTURE_OFFSET + 128u;
        unsigned int clear[32] = {0};
        jo_dma_copy(clear, (void *)(JO_VDP2_VRAM + BG_TEXTURE_OFFSET), sizeof(clear));
        if (!assets_stream_upload(upload_stream_tile, 0)) {
            jo_core_remove_vblank_callback(vblank_id);
            cn_video_init_failure = CN_VIDEO_INIT_STREAM;
            return false;
        }
        cn_video_stats.vdp1_bytes = CN_ASSETS_VDP1_BYTES;
        cn_video_stats.vdp2_bytes = CN_ASSETS_VDP2_BYTES;
        /* Keep Jo's loading/error text registers intact until every fallible
           startup upload has completed. ready stays false during this work. */
        JO_VDP2_BGON = 0;
        hardware_layout();
        cn_video_stats.ready = 1;
        return true;
    }
    unsigned int address = VDP1_TEXTURE_OFFSET;
    for (unsigned int which = 0; which < 2; ++which) {
        unsigned int kind = which ? CN_ASSET_SPRITES : CN_ASSET_CHARS;
        unsigned int length = assets_tile_bytes(kind);
        unsigned char *mask = which ? sprite_nonempty : char_nonempty;
        vdp1_base[kind] = address;
        for (unsigned int slot = 0; slot < assets_count(kind); ++slot) {
            const unsigned char *pixels = assets_tile(kind, slot);
            for (unsigned int i = 0; i < length; ++i)
                if (pixels[i]) {
                    mask[slot >> 3] |= 1u << (slot & 7);
                    break;
                }
            jo_dma_copy(pixels, (void *)(JO_VDP1_VRAM + address), length);
            address += length;
        }
    }
    cn_video_stats.vdp1_bytes = address - VDP1_TEXTURE_OFFSET;
    unsigned char cells[128] __attribute__((aligned(4)));
    jo_memset(cells, 0, sizeof(cells));
    jo_dma_copy(cells, (void *)(JO_VDP2_VRAM + BG_TEXTURE_OFFSET), sizeof(cells));
    address = BG_TEXTURE_OFFSET + sizeof(cells);
    for (unsigned int kind = CN_ASSET_TILES1; kind <= CN_ASSET_TILES2; ++kind) {
        vdp2_base[kind] = address;
        for (unsigned int slot = 0; slot < assets_count(kind); ++slot) {
            if (!assets_copy_cells(kind, slot, cells)) {
                jo_core_remove_vblank_callback(vblank_id);
                cn_video_init_failure = CN_VIDEO_INIT_CELLS;
                return false;
            }
            jo_dma_copy(cells, (void *)(JO_VDP2_VRAM + address), sizeof(cells));
            address += sizeof(cells);
        }
    }
    cn_video_stats.vdp2_bytes = address - BG_TEXTURE_OFFSET;
    JO_VDP2_BGON = 0;
    hardware_layout();
    cn_video_stats.ready = 1;
    return true;
}

static inline unsigned int phase_end(unsigned int start, volatile unsigned int *total)
{
    unsigned int end = jo_get_ticks();
    *total += end - start;
    return end;
}

void video_draw(void)
{
    if (!cn_video_stats.ready)
        return;
    unsigned int start = jo_get_ticks();
    unsigned int tag = __jo_vdp1_frame_tag();
    unsigned int index = tag & (VIEW_COUNT - 1);
    if (assets_streaming()) {
        if (displayed_valid && !assets_view_presented(displayed_tag)) {
            ++cn_video_stats.stale_views;
            return;
        }
        if (!assets_view_begin(tag)) {
            ++cn_video_stats.stale_views;
            return;
        }
    }
    View *view = &views[index];
    view->valid = 0;
    bool mirror = (board.ctrl[0][0] & 0x80u) != 0;
    unsigned int limits = 0, planes[3];
    /* MAME's simultaneous row/column custom raster path has different
       global-flip coordinates, even when its tables happen to be constant.
       Keep that unsupported combination observable instead of claiming
       equivalence to the ordinary flipped tilemap path used below. */
    if (mirror)
        for (unsigned int plane = 0; plane < 4; ++plane)
            if (enabled(plane) && (control(plane, 6) & 0x60u) == 0x60u)
                limits |= CN_VIDEO_MIRROR_ROW_COLUMN;
    choose_planes(planes, mirror, &limits);
    start = phase_end(start, &cn_video_phase_stats.select_ms);
    emit.commands = __jo_vdp1_reserve_commands(JO_VDP1_MAX_COMMANDS, &emit.keys, &emit.room);
    emit.used = emit.prepared = emit.overflow = 0;
    unsigned int complete_room = emit.room;
    emit.room = emit.room > 2 ? emit.room - 2 : 0;
    if (assets_streaming())
        require_view(planes, mirror, tag);
    start = phase_end(start, &cn_video_phase_stats.demand_ms);
    if (assets_streaming()) {
        /* Missing resources remain explicit fallbacks with diagnostic bits.
           Only unpinned slots can be written, including on an incomplete view. */
        assets_view_resolve();
    }
    start = phase_end(start, &cn_video_phase_stats.resolve_ms);
    prepare_maps(index, planes, mirror, &limits);
    start = phase_end(start, &cn_video_phase_stats.maps_ms);
    prepare_view(view, index, planes, mirror, &limits);
    start = phase_end(start, &cn_video_phase_stats.view_ms);
    if (assets_streaming() && !emit.overflow) {
        draw_prepared_sprites();
        ++cn_video_sprite_stats.reused_frames;
    } else {
        draw_sprites(mirror, false);
        cn_video_sprite_stats.overflow_frames += emit.overflow != 0;
    }
    cn_video_sprite_stats.emitted_pieces += emit.used;
    start = phase_end(start, &cn_video_phase_stats.sprites_ms);
    draw_hud(mirror, &limits);
    emit.room = complete_room;
    cn_video_stats.missing_resources = assets_stats()->misses;
    cn_video_stats.unsupported_flags = limits;
    cn_video_stats.unsupported_seen |= limits;
    if (cn_video_stats.missing_resources || cn_video_stats.command_drops)
        rectangle(8, 8, 15, 15, STATUS_RED, -2);
    if (limits)
        rectangle(8, 24, 15, 31, STATUS_YELLOW, -2);
    cn_video_stats.commands = emit.used;
    if (emit.used > cn_video_stats.max_commands)
        cn_video_stats.max_commands = emit.used;
    __jo_vdp1_commit_commands(emit.used);
    view->tag = tag;
    view->tick = board.ticks;
    __asm__ volatile("" ::: "memory");
    view->valid = 1;
    ++cn_video_stats.frames_built;
    phase_end(start, &cn_video_phase_stats.hud_ms);
}

const CnVideoStats *video_stats(void)
{
    return &cn_video_stats;
}

const volatile CnVideoWorkStats *video_work_stats(void)
{
    return &cn_video_work_stats;
}
