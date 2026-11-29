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
} CnVideoWorkStats;

/* Call after jo_core_init() and assets_init(), before jo_core_run().
   Takes exclusive ownership of VDP2; registers its own VBlank callback. */
bool video_init(void);
/* Reads the completed Board, emits VDP1 commands and a matching VDP2 view.
   The caller must not advance Board concurrently. Does not call board_step. */
void video_draw(void);
const CnVideoStats *video_stats(void);
const volatile CnVideoWorkStats *video_work_stats(void);

#endif
