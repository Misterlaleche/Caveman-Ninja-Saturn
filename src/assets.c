#include "assets.h"
#include <stdint.h>

typedef struct {
    const unsigned char *ids;
    const unsigned char *pixels;
    unsigned int count;
    unsigned int tile_bytes;
} Region;

static Region regions[CN_ASSET_KIND_COUNT];
static CnAssetsStats cn_asset_stats;
/* Volatile preserves this diagnostic in LTO builds for savestate inspection,
   even when the application itself never reads the bitmap. */
volatile unsigned char cn_asset_missing_ids[CN_ASSET_MISSING_BYTES];
static const unsigned int universes[CN_ASSET_KIND_COUNT] = {4096, 4096, 8192, 16384};
static const unsigned int tile_sizes[CN_ASSET_KIND_COUNT] = {32, 128, 128, 128};
/* A full original-ID index costs 64 KiB of work RAM and removes the binary
   search from every HUD cell, sprite tile and changed background pattern.
   Zero is absent; resident slots are stored plus one. The bank stays intact. */
static unsigned short slots[4096 + 4096 + 8192 + 16384];
static const unsigned int slot_base[CN_ASSET_KIND_COUNT] = {0, 4096, 8192, 16384};

typedef struct {
    unsigned short code;
    unsigned char kind, pins;
} CacheEntry;
typedef struct {
    unsigned int tag, valid, complete;
    /* Derived membership only. CacheEntry.pins remains the lifetime
       authority; a valid source view cannot have any of these slots reused. */
    uint32_t backgrounds[(CN_ASSETS_BG_SLOTS + 31u) / 32u];
} CacheView;

static CacheEntry cache[CN_ASSETS_BG_SLOTS + CN_ASSETS_SPRITE_SLOTS];
/* Main-thread membership only; per-view pins remain the lifetime authority.
   Set on the first pin and clear when the final view releases the entry. */
static uint32_t active_pins[(CN_ASSETS_BG_SLOTS + CN_ASSETS_SPRITE_SLOTS + 31) / 32];
static CacheView cache_views[CN_ASSETS_VIEW_COUNT];
/* The byte view preserves original-ID bit numbering. The word view gives
   the complete clear aligned stores without adding storage or alias casts. */
static union {
    unsigned char bytes[CN_ASSET_MISSING_BYTES];
    uint32_t words[CN_ASSET_MISSING_BYTES / sizeof(uint32_t)];
} demand;
static unsigned char page[CN_ASSETS_PAGE_BYTES] __attribute__((aligned(4)));
static unsigned int source_offsets[CN_ASSET_KIND_COUNT];
static unsigned int cache_clock[2], current_view, current_valid, current_demands_valid;
static unsigned int pinned_counts[2];
static unsigned int pending_demands;
static unsigned int page_offset, page_valid, chars_uploaded;
static unsigned int presented_tag, presented_valid;
static CnAssetRead stream_read;
static void *stream_read_context;
static CnAssetUpload stream_upload;
static void *stream_upload_context;
/* Native-state evidence reads every counter even when retail game code does
   not. Volatile keeps those observations meaningful in the LTO build. */
static volatile CnAssetStreamStats cn_asset_stream_stats;

_Static_assert(CN_ASSETS_SPRITE_SLOTS == 1472u, "VDP1 cache layout changed");
_Static_assert(CN_ASSETS_BG_SLOTS == 2047u, "VDP2 cache layout changed");
_Static_assert(CN_ASSETS_VIEW_COUNT == 4u, "Cache pins need a four-bit view mask");
_Static_assert(sizeof(demand) == CN_ASSET_MISSING_BYTES, "Demand storage extent changed");
_Static_assert(sizeof(demand.words) == sizeof(demand.bytes), "Demand clear must cover every byte");

static void clear_demand(void)
{
    for (unsigned int i = 0; i < sizeof(demand.words) / sizeof(demand.words[0]); ++i)
        demand.words[i] = 0;
}

static void reset_assets(void)
{
    cn_asset_stats = (CnAssetsStats){0};
    cn_asset_stream_stats = (CnAssetStreamStats){0};
    stream_read = 0;
    stream_read_context = 0;
    stream_upload = 0;
    stream_upload_context = 0;
    current_valid = current_demands_valid = page_valid = chars_uploaded = presented_valid = pending_demands = 0;
    cache_clock[0] = cache_clock[1] = 0;
    pinned_counts[0] = pinned_counts[1] = 0;
    for (unsigned int i = 0; i < sizeof(active_pins) / sizeof(active_pins[0]); ++i)
        active_pins[i] = 0;
    for (unsigned int i = 0; i < CN_ASSET_MISSING_BYTES; ++i)
        cn_asset_missing_ids[i] = 0;
    clear_demand();
    for (unsigned int i = 0; i < CN_ASSET_KIND_COUNT; ++i) {
        regions[i] = (Region){0};
        source_offsets[i] = 0;
    }
    for (unsigned int i = 0; i < sizeof(slots) / sizeof(slots[0]); ++i)
        slots[i] = 0;
    for (unsigned int i = 0; i < sizeof(cache) / sizeof(cache[0]); ++i)
        cache[i] = (CacheEntry){0, 255, 0};
    for (unsigned int i = 0; i < CN_ASSETS_VIEW_COUNT; ++i)
        cache_views[i] = (CacheView){0};
}

static unsigned int be16(const unsigned char *p)
{
    return ((unsigned int)p[0] << 8) | p[1];
}

static unsigned int be32(const unsigned char *p)
{
    return ((unsigned int)p[0] << 24) | ((unsigned int)p[1] << 16) |
           ((unsigned int)p[2] << 8) | p[3];
}

static bool fail(unsigned int error)
{
    cn_asset_stats.error = error;
    return false;
}

static void missing(unsigned int kind, unsigned int code)
{
    ++cn_asset_stats.misses;
    cn_asset_stats.last_kind = kind;
    cn_asset_stats.last_code = code;
    if (kind < CN_ASSET_KIND_COUNT && code < universes[kind]) {
        unsigned int bit = slot_base[kind] + code;
        cn_asset_missing_ids[bit >> 3] |= (unsigned char)(1u << (bit & 7));
    }
}

bool assets_init(const void *source, unsigned int size)
{
    static const unsigned char magic[8] = {'C', 'N', 'J', 'A', 'S', '0', '1', 0};
    const unsigned char *bank = source;
    Region candidate[CN_ASSET_KIND_COUNT];
    unsigned int last = 128;
    reset_assets();
    if (!bank || size < 128 || size > CN_ASSETS_MAX_BANK_BYTES)
        return fail(CN_ASSET_BAD_HEADER);
    for (unsigned int i = 0; i < sizeof(magic); ++i)
        if (bank[i] != magic[i])
            return fail(CN_ASSET_BAD_HEADER);
    if (be32(bank + 8) != 1 || be32(bank + 12) != size ||
        be32(bank + 16) != 128 || be32(bank + 20) != 4 ||
        be32(bank + 24) != 1 || be32(bank + 28) != 0)
        return fail(CN_ASSET_BAD_HEADER);
    for (unsigned int kind = 0; kind < CN_ASSET_KIND_COUNT; ++kind) {
        const unsigned char *entry = bank + 32 + kind * 24;
        unsigned int count = be32(entry + 8);
        unsigned int ids = be32(entry + 12);
        unsigned int pixels = be32(entry + 16);
        unsigned int bytes = be32(entry + 20);
        if (be32(entry) != universes[kind] || be32(entry + 4) != tile_sizes[kind] ||
            count > universes[kind] || ids < last || ids > size || (ids & 1) ||
            count * 2 > size - ids || pixels < ids + count * 2 || pixels > size ||
            (pixels & 31) || bytes != count * tile_sizes[kind] || bytes > size - pixels)
            return fail(CN_ASSET_BAD_DIRECTORY);
        unsigned int previous = 0;
        for (unsigned int slot = 0; slot < count; ++slot) {
            unsigned int code = be16(bank + ids + slot * 2);
            if (code >= universes[kind] || (slot && code <= previous))
                return fail(CN_ASSET_BAD_INDEX);
            previous = code;
        }
        candidate[kind] = (Region){bank + ids, bank + pixels, count, tile_sizes[kind]};
        last = pixels + bytes;
    }
    if (last != size)
        return fail(CN_ASSET_BAD_DIRECTORY);
    if (candidate[0].count * 32 + candidate[3].count * 128 > CN_ASSETS_VDP1_BYTES ||
        128 + (candidate[1].count + candidate[2].count) * 128 > CN_ASSETS_VDP2_BYTES)
        return fail(CN_ASSET_VRAM_BUDGET);
    for (unsigned int kind = 0; kind < CN_ASSET_KIND_COUNT; ++kind) {
        regions[kind] = candidate[kind];
        for (unsigned int slot = 0; slot < candidate[kind].count; ++slot)
            slots[slot_base[kind] + be16(candidate[kind].ids + slot * 2)] =
                (unsigned short)(slot + 1);
    }
    cn_asset_stats.bank_bytes = size;
    cn_asset_stats.ready = 1;
    return true;
}

unsigned int assets_count(unsigned int kind)
{
    return kind < CN_ASSET_KIND_COUNT ? regions[kind].count : 0;
}

unsigned int assets_tile_bytes(unsigned int kind)
{
    return kind < CN_ASSET_KIND_COUNT ? regions[kind].tile_bytes : 0;
}

int assets_slot(unsigned int kind, unsigned int code)
{
    ++cn_asset_stats.requests;
    if (cn_asset_stats.ready && kind < CN_ASSET_KIND_COUNT && code < universes[kind]) {
        unsigned int value = slots[slot_base[kind] + code];
        if (value)
            return (int)value - 1;
    }
    missing(kind, code);
    return -1;
}

const unsigned char *assets_tile(unsigned int kind, unsigned int slot)
{
    if (!cn_asset_stats.ready || cn_asset_stream_stats.streaming ||
        kind >= CN_ASSET_KIND_COUNT || slot >= regions[kind].count)
        return 0;
    return regions[kind].pixels + slot * regions[kind].tile_bytes;
}

const CnAssetsStats *assets_stats(void)
{
    return &cn_asset_stats;
}

bool assets_copy_cells(unsigned int kind, unsigned int slot, unsigned char output[128])
{
    const unsigned char *source = assets_tile(kind, slot);
    if (!source || !output || assets_tile_bytes(kind) != 128)
        return false;
    for (unsigned int cell = 0; cell < 4; ++cell) {
        unsigned int offset = (cell >> 1) * 64 + (cell & 1) * 4;
        for (unsigned int row = 0; row < 8; ++row)
            for (unsigned int column = 0; column < 4; ++column)
                output[cell * 32 + row * 4 + column] = source[offset + row * 8 + column];
    }
    return true;
}

static bool read_page(unsigned int offset)
{
    if (page_valid && page_offset == offset)
        return true;
    page_valid = 0;
    ++cn_asset_stream_stats.page_reads;
    if (!stream_read || (offset & (CN_ASSETS_PAGE_BYTES - 1)) ||
        offset > cn_asset_stream_stats.source_bytes ||
        CN_ASSETS_PAGE_BYTES > cn_asset_stream_stats.source_bytes - offset ||
        !stream_read(stream_read_context, offset, page, sizeof(page))) {
        ++cn_asset_stream_stats.read_failures;
        return fail(CN_ASSET_READ_ERROR);
    }
    page_offset = offset;
    page_valid = 1;
    return true;
}

bool assets_stream_init(unsigned int file_bytes, CnAssetRead read, void *context)
{
    static const unsigned char magic[8] = {'C', 'N', 'J', 'G', 'S', '0', '1', 0};
    reset_assets();
    cn_asset_stream_stats.source_bytes = file_bytes;
    stream_read = read;
    stream_read_context = context;
    if (!read || file_bytes < CN_ASSETS_PAGE_BYTES ||
        (file_bytes & (CN_ASSETS_PAGE_BYTES - 1)))
        return fail(CN_ASSET_BAD_HEADER);
    if (!read_page(0))
        return false;
    for (unsigned int i = 0; i < sizeof(magic); ++i)
        if (page[i] != magic[i])
            return fail(CN_ASSET_BAD_HEADER);
    if (be32(page + 8) != 1 || be32(page + 12) != file_bytes ||
        be32(page + 16) != CN_ASSETS_PAGE_BYTES || be32(page + 20) != 4 ||
        be32(page + 24) != 1 || be32(page + 28) != CN_ASSETS_PAGE_BYTES)
        return fail(CN_ASSET_BAD_HEADER);
    unsigned int end = CN_ASSETS_PAGE_BYTES;
    for (unsigned int kind = 0; kind < CN_ASSET_KIND_COUNT; ++kind) {
        const unsigned char *entry = page + 32 + kind * 24;
        unsigned int bytes = universes[kind] * tile_sizes[kind];
        if (be32(entry) != universes[kind] || be32(entry + 4) != tile_sizes[kind] ||
            be32(entry + 8) != universes[kind] || be32(entry + 12) != 0 ||
            be32(entry + 16) != end || be32(entry + 20) != bytes ||
            end > file_bytes || bytes > file_bytes - end)
            return fail(CN_ASSET_BAD_DIRECTORY);
        source_offsets[kind] = end;
        end += bytes;
    }
    if (end != file_bytes)
        return fail(CN_ASSET_BAD_DIRECTORY);
    for (unsigned int i = 128; i < CN_ASSETS_PAGE_BYTES; ++i)
        if (page[i])
            return fail(CN_ASSET_BAD_HEADER);
    for (unsigned int kind = 0; kind < CN_ASSET_KIND_COUNT; ++kind)
        regions[kind].tile_bytes = tile_sizes[kind];
    regions[CN_ASSET_CHARS].count = universes[CN_ASSET_CHARS];
    regions[CN_ASSET_TILES1].count = regions[CN_ASSET_TILES2].count = CN_ASSETS_BG_SLOTS;
    regions[CN_ASSET_SPRITES].count = CN_ASSETS_SPRITE_SLOTS;
    cn_asset_stream_stats.streaming = 1;
    cn_asset_stream_stats.background_epoch = 1;
    cn_asset_stats.ready = 1;
    return true;
}

bool assets_streaming(void)
{
    return cn_asset_stream_stats.streaming != 0 && cn_asset_stats.ready != 0;
}

bool assets_stream_upload(CnAssetUpload upload, void *context)
{
    if (!assets_streaming() || !upload || chars_uploaded)
        return false;
    stream_upload = upload;
    stream_upload_context = context;
    for (unsigned int code = 0; code < universes[CN_ASSET_CHARS]; ++code) {
        unsigned int offset = source_offsets[CN_ASSET_CHARS] + code * 32u;
        if (!read_page(offset & ~(CN_ASSETS_PAGE_BYTES - 1)))
            return false;
        if (!upload(context, CN_ASSET_CHARS, code,
                    page + (offset & (CN_ASSETS_PAGE_BYTES - 1)), 32))
            return fail(CN_ASSET_UPLOAD_ERROR);
        slots[code] = (unsigned short)(code + 1);
        ++cn_asset_stream_stats.tiles_uploaded;
    }
    chars_uploaded = 1;
    return true;
}

static bool tag_before(unsigned int a, unsigned int b)
{
    unsigned int distance = b - a;
    return distance != 0 && distance < 0x80000000u;
}

static bool lifetime_error(void)
{
    ++cn_asset_stream_stats.lifetime_errors;
    return fail(CN_ASSET_VIEW_LIFETIME);
}

bool assets_view_presented(unsigned int tag)
{
    if (!assets_streaming())
        return false;
    const CacheView *shown = &cache_views[tag & (CN_ASSETS_VIEW_COUNT - 1)];
    if (!shown->valid || shown->tag != tag ||
        (presented_valid && tag != presented_tag && !tag_before(presented_tag, tag)))
        return lifetime_error();
    unsigned int clear = 0;
    for (unsigned int i = 0; i < CN_ASSETS_VIEW_COUNT; ++i)
        if (cache_views[i].valid && tag_before(cache_views[i].tag, tag)) {
            cache_views[i].valid = 0;
            clear |= 1u << i;
            --cn_asset_stream_stats.active_views;
        }
    if (clear)
        for (unsigned int word = 0; word < sizeof(active_pins) / sizeof(active_pins[0]); ++word) {
            uint32_t live = active_pins[word], mask = 1;
            unsigned int i = word * 32;
            while (live) {
                if (live & 1u) {
                    unsigned int previous = cache[i].pins;
                    cache[i].pins &= (unsigned char)~clear;
                    if (previous && !cache[i].pins) {
                        --pinned_counts[i >= CN_ASSETS_BG_SLOTS];
                        active_pins[word] &= ~mask;
                    }
                }
                live >>= 1;
                mask <<= 1;
                ++i;
            }
        }
    presented_tag = tag;
    presented_valid = 1;
    return true;
}

bool assets_view_begin(unsigned int tag)
{
    if (!assets_streaming() || !chars_uploaded)
        return false;
    unsigned int index = tag & (CN_ASSETS_VIEW_COUNT - 1);
    if (cache_views[index].valid || (presented_valid && !tag_before(presented_tag, tag)))
        return lifetime_error();
    cache_views[index] = (CacheView){.tag = tag, .valid = 1};
    current_view = index;
    current_valid = 1;
    current_demands_valid = 1;
    pending_demands = 0;
    clear_demand();
    ++cn_asset_stream_stats.active_views;
    if (cn_asset_stream_stats.active_views > cn_asset_stream_stats.peak_active_views)
        cn_asset_stream_stats.peak_active_views = cn_asset_stream_stats.active_views;
    return true;
}

/* SH-2 has no count-trailing-zero instruction. Skip empty words, then locate
   each occupied slot without visiting all 2047 entries or original IDs. */
static unsigned int first_pin(uint32_t bits)
{
    static const unsigned char nibble[16] = {0, 0, 1, 0, 2, 0, 1, 0, 3, 0, 1, 0, 2, 0, 1, 0};
    unsigned int offset = 0;
    if (!(bits & 0xffffu)) { bits >>= 16; offset = 16; }
    if (!(bits & 0xffu)) { bits >>= 8; offset += 8; }
    if (!(bits & 0xfu)) { bits >>= 4; offset += 4; }
    return offset + nibble[bits & 15u];
}

bool assets_view_reuse_backgrounds(unsigned int tag)
{
    unsigned int index = tag & (CN_ASSETS_VIEW_COUNT - 1);
    const CacheView *source = &cache_views[index];
    if (!assets_streaming() || !current_valid || index == current_view ||
        !source->valid || source->tag != tag || !source->complete)
        return false;
    /* Main-thread only: presentation retires views only in
       assets_view_presented(), never in the display interrupt. Source pins
       are therefore still held for this whole operation. Eviction/upload
       can touch only zero-pin slots, so no source slot can be reassigned.
       Validate the whole view before changing any destination pin. */
    CacheView *destination = &cache_views[current_view];
    unsigned int pin = 1u << current_view;
    destination->complete = 0;
    for (unsigned int word = 0; word < sizeof(source->backgrounds) / sizeof(source->backgrounds[0]); ++word) {
        uint32_t bits = source->backgrounds[word];
        destination->backgrounds[word] |= bits;
        /* Full valid words visit the same 32 pins in ascending order without
           repeatedly finding their next bit. Keep the final partial word on
           the original path, including any unusual top-bit metadata. */
        if (bits == UINT32_MAX && word < CN_ASSETS_BG_SLOTS / 32u) {
            CacheEntry *entry = &cache[word * 32u], *end = entry + 32;
            do {
                entry->pins |= (unsigned char)pin;
                ++entry;
            } while (entry != end);
            continue;
        }
        while (bits) {
            unsigned int slot = word * 32u + first_pin(bits);
            cache[slot].pins |= (unsigned char)pin;
            bits &= bits - 1u;
        }
    }
    /* Every inherited slot was already pinned. Union membership and peak
       counts stay unchanged; no demand is missing or needs a sector read. */
    return true;
}

static unsigned int entry_index(unsigned int kind, unsigned int slot)
{
    return slot + (kind == CN_ASSET_SPRITES ? CN_ASSETS_BG_SLOTS : 0);
}

bool assets_require(unsigned int kind, unsigned int code)
{
    ++cn_asset_stats.requests;
    if (!assets_streaming() || !current_valid || kind >= CN_ASSET_KIND_COUNT ||
        code >= universes[kind]) {
        if (current_valid) {
            cache_views[current_view].complete = 0;
            current_demands_valid = 0;
        }
        missing(kind, code);
        return false;
    }
    if (kind == CN_ASSET_CHARS)
        return true; /* Immutable and complete after assets_stream_upload(). */
    unsigned int bit = slot_base[kind] + code;
    unsigned int flag = 1u << (bit & 7);
    if (demand.bytes[bit >> 3] & flag)
        return true; /* Most full-map cells repeat a previously pinned ID. */
    cache_views[current_view].complete = 0;
    demand.bytes[bit >> 3] |= (unsigned char)flag;
    unsigned int value = slots[bit];
    if (value) {
        unsigned int index = entry_index(kind, value - 1);
        CacheEntry *entry = &cache[index];
        if (!entry->pins) {
            ++pinned_counts[kind == CN_ASSET_SPRITES];
            active_pins[index >> 5] |= UINT32_C(1) << (index & 31);
        }
        entry->pins |= (unsigned char)(1u << current_view);
        if (kind != CN_ASSET_SPRITES)
            cache_views[current_view].backgrounds[index >> 5] |= UINT32_C(1) << (index & 31);
    } else
        ++pending_demands;
    return true;
}

static int available_slot(unsigned int kind)
{
    unsigned int pool = kind == CN_ASSET_SPRITES;
    unsigned int capacity = pool ? CN_ASSETS_SPRITE_SLOTS : CN_ASSETS_BG_SLOTS;
    for (unsigned int tried = 0; tried < capacity; ++tried) {
        unsigned int slot = cache_clock[pool];
        if (++cache_clock[pool] == capacity)
            cache_clock[pool] = 0;
        if (!cache[entry_index(kind, slot)].pins)
            return (int)slot;
    }
    ++cn_asset_stream_stats.capacity_failures;
    fail(CN_ASSET_CACHE_FULL);
    return -1;
}

bool assets_view_resolve(void)
{
    if (!assets_streaming() || !chars_uploaded || !current_valid || !stream_upload)
        return false;
    bool complete = true;
    unsigned int failed_page = ~0u;
    /* Original-ID order is also physical-sector order. All requested tiles in
       a sector share one read, even when map/command order is unrelated. */
    for (unsigned int kind = CN_ASSET_TILES1; pending_demands && kind < CN_ASSET_KIND_COUNT; ++kind) {
        for (unsigned int byte = 0; byte < universes[kind] / 8; ++byte) {
            unsigned int wanted = demand.bytes[(slot_base[kind] >> 3) + byte];
            if (!wanted)
                continue;
            for (unsigned int bit = 0; bit < 8; ++bit) {
                if (!(wanted & (1u << bit)))
                    continue;
                unsigned int code = byte * 8 + bit;
                if (slots[slot_base[kind] + code])
                    continue;
                unsigned int offset = source_offsets[kind] + code * tile_sizes[kind];
                unsigned int sector = offset & ~(CN_ASSETS_PAGE_BYTES - 1);
                if (sector == failed_page || !read_page(sector)) {
                    failed_page = sector;
                    missing(kind, code);
                    complete = false;
                    continue;
                }
                int slot = available_slot(kind);
                if (slot < 0) {
                    missing(kind, code);
                    complete = false;
                    continue;
                }
                unsigned int index = entry_index(kind, (unsigned int)slot);
                CacheEntry *entry = &cache[index];
                if (!stream_upload(stream_upload_context, kind, (unsigned int)slot,
                                   page + (offset & (CN_ASSETS_PAGE_BYTES - 1)), tile_sizes[kind])) {
                    /* A failed uploader may already have touched the free
                       physical slot. Revoke its former mapping, too. */
                    if (entry->kind != 255) {
                        slots[slot_base[entry->kind] + entry->code] = 0;
                        if (kind == CN_ASSET_SPRITES)
                            --cn_asset_stream_stats.resident_sprites;
                        else {
                            --cn_asset_stream_stats.resident_backgrounds;
                            ++cn_asset_stream_stats.background_epoch;
                        }
                        *entry = (CacheEntry){0, 255, 0};
                    }
                    fail(CN_ASSET_UPLOAD_ERROR);
                    missing(kind, code);
                    complete = false;
                    continue;
                }
                if (entry->kind != 255) {
                    slots[slot_base[entry->kind] + entry->code] = 0;
                    ++cn_asset_stream_stats.evictions;
                } else if (kind == CN_ASSET_SPRITES) {
                    ++cn_asset_stream_stats.resident_sprites;
                } else {
                    ++cn_asset_stream_stats.resident_backgrounds;
                }
                *entry = (CacheEntry){(unsigned short)code, (unsigned char)kind,
                                     (unsigned char)(1u << current_view)};
                active_pins[index >> 5] |= UINT32_C(1) << (index & 31);
                if (kind != CN_ASSET_SPRITES)
                    cache_views[current_view].backgrounds[index >> 5] |= UINT32_C(1) << (index & 31);
                ++pinned_counts[kind == CN_ASSET_SPRITES];
                slots[slot_base[kind] + code] = (unsigned short)(slot + 1);
                --pending_demands;
                ++cn_asset_stream_stats.tiles_uploaded;
                /* New/rebound slots also replace a previously clear fallback
                   in an unchanged map. Every successful BG load invalidates
                   saved map resolutions, not only explicit evictions. */
                if (kind != CN_ASSET_SPRITES)
                    ++cn_asset_stream_stats.background_epoch;
            }
        }
    }
    if (pinned_counts[1] > cn_asset_stream_stats.peak_sprite_pins)
        cn_asset_stream_stats.peak_sprite_pins = pinned_counts[1];
    if (pinned_counts[0] > cn_asset_stream_stats.peak_background_pins)
        cn_asset_stream_stats.peak_background_pins = pinned_counts[0];
    /* A rejected declaration is not pending (it has no valid original ID),
       so an otherwise successful retry cannot make this view inheritable.
       Preserve resolve's existing result for its valid pending requests. */
    cache_views[current_view].complete = complete && current_demands_valid;
    return complete;
}

unsigned int assets_background_epoch(void)
{
    return cn_asset_stream_stats.background_epoch;
}

const volatile CnAssetStreamStats *assets_stream_stats(void)
{
    return &cn_asset_stream_stats;
}
