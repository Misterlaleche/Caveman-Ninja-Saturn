#ifndef CNINJA_VIDEO_H
#define CNINJA_VIDEO_H

#include <stdbool.h>

enum CnVideoLimit {
    CN_VIDEO_BG_8X8 = 1u,
    CN_VIDEO_HUD_16X16 = 2u,
    CN_VIDEO_COLUMN_SCROLL = 4u,
    CN_VIDEO_THREE_ROW_PLANES = 8u,
    CN_VIDEO_HUD_ROW_SCROLL = 16u,
    CN_VIDEO_MIRROR_ROW_COLUMN = 32u
};

typedef struct {
    unsigned int ready;
    unsigned int frames_built;
    unsigned int frames_presented;
    unsigned int last_tick;
    unsigned int commands;
    unsigned int max_commands;
    unsigned int command_drops;
    unsigned int missing_resources;
    unsigned int unsupported_flags;
    unsigned int unsupported_seen;
    unsigned int stale_views;
    unsigned int vdp1_bytes;
    unsigned int vdp2_bytes;
} CnVideoStats;

/* Separate from the existing native-state ABI. These counters distinguish
   complete-map coverage from the much smaller set of unique cache requests. */
typedef struct {
    unsigned int demand_rebuilds, demand_cells_compared;
    unsigned int background_cells_covered, background_ids_required;
    unsigned int demand_cells_scanned, map_cells_scanned, map_cells_written;
} CnVideoWorkStats;

/* Cumulative elapsed milliseconds from successful video_draw calls. The
   view phase includes line/column preparation and palette conversion. */
typedef struct {
    unsigned int select_ms, demand_ms, resolve_ms, maps_ms, view_ms, sprites_ms, hud_ms;
} CnVideoPhaseStats;
extern volatile CnVideoPhaseStats cn_video_phase_stats;
/* Complete 2048-color conversions; independent of the existing native ABI. */
extern volatile unsigned int cn_video_palette_rebuilds;

/* Sparse streaming-HUD work, kept separate from the existing native ABI.
   candidates counts visited visible-cell positions before final clipping. */
typedef struct {
    unsigned int rebuilds, cells_scanned, candidates, empty_strips;
} CnVideoHudStats;
extern volatile CnVideoHudStats cn_video_hud_stats;

/* Successful uploads and cached-map invalidations. A dependency and a
   fallback can both invalidate the same map; reason counts may overlap. */
typedef struct {
    unsigned int slot_uploads, dependency_invalidations, fallback_invalidations, full_maps;
} CnVideoMapStats;
extern volatile CnVideoMapStats cn_video_map_stats;

/* The demand pass decodes visible pieces once. Overflow falls back to the
   complete original drawing traversal after requiring every visible tile. */
typedef struct {
    unsigned int decoded_pieces, reused_frames, overflow_frames, emitted_pieces;
} CnVideoSpriteStats;
extern volatile CnVideoSpriteStats cn_video_sprite_stats;

enum CnVideoInitFailure {
    CN_VIDEO_INIT_NONE = 0,
    CN_VIDEO_INIT_ASSETS = 1,
    CN_VIDEO_INIT_ALREADY_READY = 2,
    CN_VIDEO_INIT_CALLBACK = 3,
    CN_VIDEO_INIT_STREAM = 4,
    CN_VIDEO_INIT_CELLS = 5
};
/* A startup failure is retained while the original text layer is still live. */
extern volatile unsigned int cn_video_init_failure;

/* Call after jo_core_init() and assets_init(), before jo_core_run().
   Takes exclusive ownership of VDP2; registers its own VBlank callback. */
bool video_init(void);
/* Reads the completed Board, emits VDP1 commands and a matching VDP2 view.
   The caller must not advance Board concurrently. Does not call board_step. */
void video_draw(void);
const CnVideoStats *video_stats(void);
const volatile CnVideoWorkStats *video_work_stats(void);

#endif
