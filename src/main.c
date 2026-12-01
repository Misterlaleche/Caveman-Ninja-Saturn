#include <jo/jo.h>
#include <stdint.h>
#include "board.h"
#include "assets.h"
#include "video.h"
#include "cadence.h"
#include "disc.h"
#include "sound.h"
#ifndef CN_STREAM_ASSETS
#define CN_STREAM_ASSETS 0
#endif
#ifndef CN_AUDIO
#define CN_AUDIO 0
#endif
#ifndef CN_BUILD_REVISION
#define CN_BUILD_REVISION "R01"
#endif

/* Read by the evidence tool from a native Mednafen F5 state. These are
   application counters, never the emulator host's frames-per-second. */
typedef struct {
    uint32_t magic, version, status, error;
    uint32_t ticks, callbacks, vblanks, elapsed_ms, missed_slots;
    uint32_t logic_last_ms, logic_max_ms, logic_total_ms;
    uint32_t video_last_ms, video_max_ms, video_total_ms;
    uint32_t pc, pad, system, assets_bytes, asset_address;
} CnRuntimeStats;
volatile CnRuntimeStats cn_stats = {0x434e5231u, 1};
static CnCadence cadence;
static uint32_t previous_ms, start_ms;
#if !CN_STREAM_ASSETS
static void *asset_bank;
#endif
/* Separate from the established runtime ABI; audio is outside CPU timing. */
volatile uint32_t cn_audio_timing[2]; /* Last and total main-thread milliseconds. */
volatile uint32_t cn_memory_stats[3]; /* Usage percent, allocator blocks, samples. */

static void sample_memory(void)
{
    cn_memory_stats[0] = (uint32_t)jo_memory_usage_percent();
    cn_memory_stats[1] = (uint32_t)jo_memory_fragmentation();
    ++cn_memory_stats[2];
}

static bool load_exact(const char *name, void *dst, uint32_t expected)
{
    jo_file file;
    if (!jo_fs_open(&file, name)) return false;
    bool valid = file.size >= 0 && (uint32_t)file.size == expected;
    if (valid)
        valid = jo_fs_read_next_bytes(&file, dst, expected) == (int)expected;
    jo_fs_close(&file);
    return valid;
}

static void error_screen(uint32_t code, const char *message)
{
    cn_stats.error = code;
    cn_stats.status = 0xffu;
    jo_clear_screen();
    jo_printf(2, 6, "CAVEMAN NINJA " CN_BUILD_REVISION);
    jo_printf(2, 8, "LOAD ERROR %u", code);
    jo_printf(2, 10, "%s", message);
    if (code == 7) {
        const char *detail = "VIDEO STARTUP STATE";
        if (cn_video_init_failure == CN_VIDEO_INIT_CALLBACK)
            detail = "VBLANK CALLBACK ALLOCATION";
        else if (cn_video_init_failure == CN_VIDEO_INIT_STREAM) {
            if (cn_disc_memory_stats.guard_failures)
                detail = "GRAPH LOW RAM GUARD";
            else if (assets_stats()->error == CN_ASSET_READ_ERROR)
                detail = "GRAPH.BIN READ";
            else
                detail = "GRAPH STARTUP UPLOAD";
        } else if (cn_video_init_failure == CN_VIDEO_INIT_CELLS)
            detail = "RESIDENT TILE COPY";
        jo_printf(2, 12, "%s", detail);
        jo_printf(2, 14, "V%u A%u D%u G%u", cn_video_init_failure,
                  assets_stats()->error, cn_disc_recovery_stats.terminal_error,
                  cn_disc_memory_stats.guard_failures);
        jo_printf(2, 16, "OFF %08X TILE %u", cn_disc_stats.last_offset,
                  assets_stream_stats()->tiles_uploaded);
        jo_printf(2, 18, "CD %u RETRY %u FAIL %u", cn_disc_stats.reads,
                  cn_disc_recovery_stats.retries, cn_disc_recovery_stats.failed_reads);
        jo_printf(2, 20, "READ %d/%u PAGE %u", cn_disc_recovery_stats.last_read_result,
                  cn_disc_recovery_stats.last_expected_bytes, assets_stream_stats()->page_reads);
        jo_printf(2, 22, "IO %u BAD %u HEAP %u%%", cn_disc_stats.io_errors,
                  cn_disc_stats.bad_requests, (unsigned)jo_memory_usage_percent());
        jo_printf(2, 25, "PHOTOGRAPH THIS SCREEN");
    }
    jo_core_run();
}

static uint16_t player_bits(int port)
{
    uint16_t value = 0xffu;
    if (port < 0 || !jo_is_input_available(port)) return value;
    if (jo_is_input_key_pressed(port, JO_KEY_UP)) value &= ~0x01u;
    if (jo_is_input_key_pressed(port, JO_KEY_DOWN)) value &= ~0x02u;
    if (jo_is_input_key_pressed(port, JO_KEY_LEFT)) value &= ~0x04u;
    if (jo_is_input_key_pressed(port, JO_KEY_RIGHT)) value &= ~0x08u;
    if (jo_is_input_key_pressed(port, JO_KEY_A)) value &= ~0x10u;
    if (jo_is_input_key_pressed(port, JO_KEY_B)) value &= ~0x20u;
    if (jo_is_input_key_pressed(port, JO_KEY_START)) value &= ~0x80u;
    return value;
}

static void frame(void)
{
    uint32_t now = jo_get_ticks();
    uint32_t elapsed = now - previous_ms;
    previous_ms = now;
    ++cn_stats.callbacks;
    if (cn_cadence_advance(&cadence, elapsed)) {
        int port1 = jo_get_player_input_port(0);
        int port2 = jo_get_player_input_port(1);
        uint16_t pad = player_bits(port1) | (uint16_t)(player_bits(port2) << 8);
        uint16_t system = 0xffffu;
        if (port1 >= 0 && jo_is_input_key_pressed(port1, JO_KEY_C)) system &= ~1u;
        if (port2 >= 0 && jo_is_input_key_pressed(port2, JO_KEY_C)) system &= ~2u;
        uint32_t before = jo_get_ticks();
        board_step(pad, system);
        uint32_t duration = jo_get_ticks() - before;
        cn_stats.logic_last_ms = duration;
        cn_stats.logic_total_ms += duration;
        if (duration > cn_stats.logic_max_ms) cn_stats.logic_max_ms = duration;
        cn_stats.pad = pad;
        cn_stats.system = system;
#if CN_AUDIO
        uint32_t audio_before = jo_get_ticks();
        sound_consume(board.sounds, board.sound_count, board.ticks);
        cn_audio_timing[0] = jo_get_ticks() - audio_before;
        cn_audio_timing[1] += cn_audio_timing[0];
#endif
    }
#if CN_AUDIO
    sound_service();
#endif
    uint32_t before = jo_get_ticks();
    video_draw();
    uint32_t duration = jo_get_ticks() - before;
    cn_stats.video_last_ms = duration;
    cn_stats.video_total_ms += duration;
    if (duration > cn_stats.video_max_ms) cn_stats.video_max_ms = duration;
    cn_stats.ticks = board.ticks;
    cn_stats.pc = cpu.pc;
    cn_stats.vblanks = jo_core_get_vblank_count();
    cn_stats.elapsed_ms = jo_get_ticks() - start_ms;
    cn_stats.missed_slots = cadence.missed;
    if ((cn_stats.callbacks & 255u) == 0) sample_memory();
}

void jo_main(void)
{
    jo_core_init(JO_COLOR_Black);
    cn_stats.status = 1;
    jo_printf(2, 4, "CAVEMAN NINJA - SATURN " CN_BUILD_REVISION);
    jo_printf(2, 6, "LOADING ORIGINAL PROGRAM...");
    jo_fs_set_read_sector_count(16);
    /* Low work RAM is not registered in Jo's allocator. Reserve 768 KiB
       explicitly for the unmodified main program, never a cartridge. */
    unsigned char *program = (unsigned char *)0x00200000u;
    if (!load_exact("MAIN.BIN", program, CN_PROGRAM_BYTES))
        error_screen(1, "MAIN.BIN SIZE OR READ");

    cn_stats.status = 2;
#if CN_STREAM_ASSETS
    unsigned size;
    if (!cn_disc_graphics_open(&size)) error_screen(9, "GRAPH.BIN SIZE OR OPEN");
    if (!assets_stream_init(size, cn_disc_graphics_read, 0))
        error_screen(10, "GRAPH.BIN FORMAT OR READ");
    cn_stats.assets_bytes = size;
    cn_stats.asset_address = 0; /* Disc source; no complete bank allocated in RAM. */
#else
    jo_file file;
    if (!jo_fs_open(&file, "ASSET.BIN")) error_screen(2, "ASSET.BIN NOT FOUND");
    if (file.size <= 0 || (unsigned)file.size > 640u * 1024u) {
        jo_fs_close(&file);
        error_screen(3, "ASSET.BIN SIZE");
    }
    unsigned size = (unsigned)file.size;
    asset_bank = jo_malloc(size);
    if (!asset_bank) {
        jo_fs_close(&file);
        error_screen(4, "INTERNAL RAM EXHAUSTED");
    }
    bool read_ok = jo_fs_read_next_bytes(&file, asset_bank, size) == (int)size;
    jo_fs_close(&file);
    if (!read_ok) error_screen(5, "ASSET.BIN READ");
    if (!assets_init(asset_bank, size)) error_screen(6, "ASSET.BIN FORMAT");
    cn_stats.assets_bytes = size;
    cn_stats.asset_address = (uintptr_t)asset_bank;
#endif
    cn_stats.status = 3;
    board_reset(program, CN_DEFAULT_DIP);
#if CN_AUDIO
    /* Keep Jo's text layer until fallible audio loads are complete. The game
       renderer takes ownership of NBG0 and cannot display jo_printf errors. */
    if (!sound_init()) error_screen(11, "AUDIO PCM LOAD OR SOUND RAM");
#endif
    int frame_id = jo_core_add_callback(frame);
    if (!frame_id) error_screen(8, "FRAME CALLBACK ALLOCATION");
    if (!video_init()) {
        jo_core_remove_callback(frame_id);
        error_screen(7, "VIDEO INITIALIZATION");
    }
    sample_memory();
    start_ms = previous_ms = jo_get_ticks();
    cn_stats.status = 4;
    jo_core_run();
}
