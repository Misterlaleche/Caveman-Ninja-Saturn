#ifndef CNINJA_ASSETS_H
#define CNINJA_ASSETS_H

#include <stdbool.h>

enum CnAssetKind {
    CN_ASSET_CHARS = 0,
    CN_ASSET_TILES1 = 1,
    CN_ASSET_TILES2 = 2,
    CN_ASSET_SPRITES = 3,
    CN_ASSET_KIND_COUNT = 4
};

enum CnAssetError {
    CN_ASSET_OK = 0,
    CN_ASSET_BAD_HEADER = 1,
    CN_ASSET_BAD_DIRECTORY = 2,
    CN_ASSET_BAD_INDEX = 3,
    CN_ASSET_VRAM_BUDGET = 4,
    CN_ASSET_READ_ERROR = 5,
    CN_ASSET_CACHE_FULL = 6,
    CN_ASSET_VIEW_LIFETIME = 7,
    CN_ASSET_UPLOAD_ERROR = 8
};

#define CN_ASSETS_MAX_BANK_BYTES (640u * 1024u)
#define CN_ASSETS_VDP1_BYTES (0x7e000u - 0x10000u)
#define CN_ASSETS_VDP2_BYTES 0x40000u
#define CN_ASSET_MISSING_BYTES 4096u
#define CN_ASSETS_PAGE_BYTES 2048u
#define CN_ASSETS_VIEW_COUNT 4u
#define CN_ASSETS_CHAR_BYTES (4096u * 32u)
/* Original glyphs plus a one-row-shifted immutable view. The second copy
   makes every possible glyph strip start address divisible by8 bytes. */
#define CN_ASSETS_CHAR_VRAM_BYTES (2u * CN_ASSETS_CHAR_BYTES)
#define CN_ASSETS_SPRITE_SLOTS ((CN_ASSETS_VDP1_BYTES - CN_ASSETS_CHAR_VRAM_BYTES) / 128u)
#define CN_ASSETS_BG_SLOTS ((CN_ASSETS_VDP2_BYTES - 128u) / 128u)

/* Diagnostic bits concatenate chars[4096], tiles1[4096], tiles2[8192] and
   sprites[16384]. Within each byte, bit (original_id & 7) is least-significant
   first. Valid-ID misses set bits; every assets_init() resets the full set. */
extern volatile unsigned char cn_asset_missing_ids[CN_ASSET_MISSING_BYTES];

typedef struct {
    unsigned int bank_bytes;
    unsigned int requests;
    unsigned int misses;
    unsigned int last_kind;
    unsigned int last_code;
    unsigned int error;
    unsigned int ready;
} CnAssetsStats;

/* Kept separate from the R01 diagnostic ABI. All offsets/counts are bytes or
   original IDs; a cache miss serviced from disc is not a missing resource. */
typedef struct {
    unsigned int streaming, source_bytes, page_reads, tiles_uploaded;
    unsigned int evictions, capacity_failures, read_failures, lifetime_errors;
    unsigned int active_views, peak_active_views, background_epoch;
    unsigned int resident_sprites, resident_backgrounds;
    unsigned int peak_sprite_pins, peak_background_pins;
} CnAssetStreamStats;

/* Synchronous exact-sector reader. No callbacks run from VBlank. The source
   must remain immutable and openable for the renderer's lifetime. Calls have
   2048-aligned offsets and exactly 2048 bytes, including the format header. */
typedef bool (*CnAssetRead)(void *context, unsigned int offset,
                            void *destination, unsigned int bytes);
/* Upload a single exact linear tile. The pixel pointer lasts only until this
   callback returns. BG slots share one pool; sprite and char slots are local. */
typedef bool (*CnAssetUpload)(void *context, unsigned int kind, unsigned int slot,
                              const unsigned char *pixels, unsigned int bytes);

bool assets_stream_init(unsigned int file_bytes, CnAssetRead read, void *context);
bool assets_streaming(void);
/* Installs the renderer's uploader and fills all immutable char slots. */
bool assets_stream_upload(CnAssetUpload upload, void *context);
/* Main-thread only. Retire strictly older tags after the display callback has
   confirmed this tag; the displayed view itself remains pinned. */
bool assets_view_presented(unsigned int tag);
bool assets_view_begin(unsigned int tag);
/* Optional main-thread declaration: inherit the complete background set of
   a still-live, fully resolved view with no rejected declarations. Adds
   current-view pins, never releases
   source pins or copies pixels. False changes no pins and is not an error:
   declare the backgrounds normally instead. Sprite demand is always separate.
   The caller must prove its current original-ID set/banks are unchanged. */
bool assets_view_reuse_backgrounds(unsigned int tag);
/* Declare the complete view before resolve, including unchanged map cells.
   This pins existing slots before any eviction can take place. */
bool assets_require(unsigned int kind, unsigned int code);
bool assets_view_resolve(void);
unsigned int assets_background_epoch(void);
const volatile CnAssetStreamStats *assets_stream_stats(void);

/* The caller retains the unmodified bank for the lifetime of the renderer.
   Failure revokes all previous pointers. No allocation or CD access occurs. */
bool assets_init(const void *bank, unsigned int size);
unsigned int assets_count(unsigned int kind);
unsigned int assets_tile_bytes(unsigned int kind);
/* Original ROM ID -> resident slot, or -1 with an observable miss counter. */
int assets_slot(unsigned int kind, unsigned int code);
/* Only a validated resident slot can produce a pixel-data pointer. */
const unsigned char *assets_tile(unsigned int kind, unsigned int slot);
/* Convert one linear 16x16 tile to VDP2's TL, TR, BL, BR 8x8 cell order. */
bool assets_copy_cells(unsigned int kind, unsigned int slot, unsigned char output[128]);
const CnAssetsStats *assets_stats(void);

#endif
