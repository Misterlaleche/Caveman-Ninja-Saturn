/* Diagnostic host execution only: original board/ROM plus production renderer
   using fake VRAM and display tags. No production source/ROM/RAM patches. */
#include <stdlib.h>
#include <string.h>
#include <time.h>
#define CN_GRAPHICS_REPLAY 1
#include "../../tests/graphics_video_harness.c"

#ifdef CN_SCENE_PROBE
/* Explicit host-only diagnostic intervention. It is absent from the normal
   replay binary and every Saturn source. No program bytes or PC are changed:
   two device registers choose a scene before the original loader runs. */
static unsigned int probe_scene, probe_round, probe_tick, probe_writes;
static unsigned int probe_fault_vector, probe_fault_tick, probe_fault_pc;
static const unsigned char *probe_program;
#ifdef CN_TRANSITION_PROBE
static unsigned int transition_tick, transition_writes, transition_selector;
static unsigned int transition_dispatch_tick, ending_entered_tick, ending_returned_tick;
#endif
static void probe_instruction(M68kCpu *context, u32 pc)
{
    if (pc == 0x16b0u && !probe_writes) {
        probe_tick = board.ticks;
        context->write16_cb(context, 0x1bc000u, (u16)probe_scene);
        context->write16_cb(context, 0x1bc006u, (u16)probe_round);
        probe_writes = 2;
#ifndef CN_TRANSITION_PROBE
    context->instr_hook_cb = 0;
#endif
    }
#ifdef CN_TRANSITION_PROBE
    /* Explicitly skip the original completion condition, never its loader.
       This publishes only the four writes implemented at 0x33b52..0x33b84:
       flag, previous selector, next selector, ROM-table-derived round. The
       hook runs immediately before the original consumer at 0x17c0. */
    if (pc == 0x17c0u && board.ticks >= 1200 && !transition_writes) {
        unsigned int scene = context->read16_cb(context, 0x1bc080u);
        if (scene != 0x38u)
            return;
        unsigned int next = scene + 4u + 8u;
        unsigned int offset = 0x33c4eu + next / 2u;
        unsigned int round = ((unsigned int)probe_program[offset] << 8) | probe_program[offset + 1];
        context->write8_cb(context, 0x184d72u, (u8)(context->read8_cb(context, 0x184d72u) | 1u));
        context->write16_cb(context, 0x184d6cu, (u16)scene);
        context->write16_cb(context, 0x1bc000u, (u16)next);
        context->write16_cb(context, 0x1bc006u, (u16)round);
        transition_selector = next;
        transition_tick = board.ticks;
        transition_writes = 4;
    }
    if (transition_writes && pc == 0x1812u && !transition_dispatch_tick)
        transition_dispatch_tick = board.ticks;
    if (transition_writes && pc == 0x46732u && !ending_entered_tick)
        ending_entered_tick = board.ticks;
    if (ending_entered_tick && pc == 0x44552u && !ending_returned_tick) {
        ending_returned_tick = board.ticks;
        context->instr_hook_cb = 0;
    }
#endif
}
static void probe_exception(M68kCpu *context, u32 pc)
{
    unsigned int vector = (unsigned int)context->exception_thrown;
    if (context->exception_depth && !probe_fault_vector &&
        (vector == 2 || vector == 3 || vector == 4 || vector == 8 || vector == 10 || vector == 11)) {
        probe_fault_vector = vector;
        probe_fault_tick = board.ticks;
        probe_fault_pc = pc;
    }
}
#endif

static void snapshot_words(FILE *file, const unsigned short *words, unsigned int rows, unsigned int columns)
{
    fputc('[', file);
    for (unsigned int row = 0; row < rows; ++row) {
        if (row) fputc(',', file);
        if (rows > 1) fputc('[', file);
        for (unsigned int column = 0; column < columns; ++column)
            fprintf(file, "%s%u", column ? "," : "", words[row * columns + column]);
        if (rows > 1) fputc(']', file);
    }
    fputc(']', file);
}
static void save_snapshot(const char *report_name)
{
    char name[4096];
    if (snprintf(name, sizeof(name), "%s_board.json", report_name) >= (int)sizeof(name)) return;
    FILE *file = fopen(name, "w");
    if (!file) return;
    fprintf(file, "{\"ticks\":%u,\"ctrl\":", board.ticks);
    snapshot_words(file, &board.ctrl[0][0], 2, 8);
    fputs(",\"map\":", file); snapshot_words(file, &board.map[0][0], 4, 2048);
    fputs(",\"row\":", file); snapshot_words(file, &board.row[0][0], 4, 1024);
    fputs(",\"pal\":", file); snapshot_words(file, board.pal, 1, 4096);
    fputs(",\"display\":", file); snapshot_words(file, board.display, 1, 1024);
    fputs(",\"ram\":", file); snapshot_words(file, board.ram, 1, 8192);
    fputs("}\n", file); fclose(file);
}

static unsigned char *read_file(const char *name, unsigned int expected)
{
    FILE *file = fopen(name, "rb");
    unsigned char *bytes = malloc(expected);
    if (!file || !bytes || fread(bytes, 1, expected, file) != expected || fgetc(file) != EOF)
        return 0;
    fclose(file);
    return bytes;
}

int main(int argc, char **argv)
{
    if (argc !=
#ifdef CN_SCENE_PROBE
        9
#else
        8
#endif
        ) {
        fputs("Usage: replay maincpu.bin GRAPH.BIN ticks lag attract|play transitions.csv report.json\n", stderr);
        return 2;
    }
    unsigned int ticks = (unsigned int)strtoul(argv[3], 0, 10);
    unsigned int lag = (unsigned int)strtoul(argv[4], 0, 10);
    bool play = !strcmp(argv[5], "play");
    /* A complete ordinary-input campaign reaches its ending after124k ticks.
       Keep a finite diagnostic bound while allowing that route and its tail. */
    if (!ticks || ticks > 1000000 || lag > 2 || (!play && strcmp(argv[5], "attract")))
        return 2;
    unsigned char *program = read_file(argv[1], CN_PROGRAM_BYTES);
    test_source_bytes = 3803136;
    test_source = read_file(argv[2], test_source_bytes);
    FILE *transitions = fopen(argv[6], "w");
    FILE *report = fopen(argv[7], "w");
    if (!program || !test_source || !transitions || !report)
        return 2;
    if (!assets_stream_init(test_source_bytes, test_read, 0) || !video_init())
        return 3;
    fprintf(transitions, "tick,scene_selector,round_selector,demo_index,attract_word,background_pins_peak,sprite_pins_peak,page_reads,missing,unsupported_seen\n");
    board_reset(program, CN_DEFAULT_DIP);
#ifdef CN_SCENE_PROBE
    probe_scene = (unsigned int)strtoul(argv[8], 0, 0);
    if (probe_scene > 0x48 || (probe_scene & 3u) || !play)
        return 2;
    probe_program = program;
    unsigned int round_offset = 0x33c4eu + probe_scene / 2u;
    probe_round = ((unsigned int)probe_program[round_offset] << 8) | probe_program[round_offset + 1];
    cpu.instr_hook_cb = probe_instruction;
    cpu.pc_changed_cb = probe_exception;
#endif
    unsigned int previous_scene = ~0u, max_reads_per_frame = 0, cache_miss_frames = 0;
    unsigned int previous_demo = ~0u, previous_round = ~0u, previous_attract = ~0u;
    unsigned int first_missing = 0, first_unsupported = 0, first_capacity = 0;
    unsigned int begin_reads = assets_stream_stats()->page_reads;
    clock_t started = clock();
    for (unsigned int frame = 0; frame < ticks; ++frame) {
        unsigned short pad = 0xffff, system = 0xfff7;
        if (play) {
            if (frame >= 300 && frame < 305) system &= (unsigned short)~1u;
            if (frame >= 360 && frame < 365) pad &= (unsigned short)~128u;
            if (frame >= 480 && frame < 1500) {
                pad &= (unsigned short)~8u;
                if (frame % 20 < 10) pad &= (unsigned short)~16u;
                if (frame % 120 >= 80 && frame % 120 < 90) pad &= (unsigned short)~32u;
            }
        }
        board_step(pad, system);
        unsigned int before = assets_stream_stats()->page_reads;
        test_tag = frame;
        video_draw();
        unsigned int reads = assets_stream_stats()->page_reads - before;
        if (reads) ++cache_miss_frames;
        if (reads > max_reads_per_frame) max_reads_per_frame = reads;
        if (frame >= lag) {
            test_tag = frame - lag;
            test_changed = 1;
            video_blank();
        }
        if (!first_missing && assets_stats()->misses) first_missing = board.ticks;
        if (!first_unsupported && video_stats()->unsupported_seen) first_unsupported = board.ticks;
        if (!first_capacity && assets_stream_stats()->capacity_failures) first_capacity = board.ticks;
        BoardDevices state;
        board_get_devices(&state);
        unsigned int scene = state.ram[state.bank][0];
        unsigned int round = state.ram[state.bank][3];
        unsigned int demo = board.ram[0xd7c / 2], attract = board.ram[0xd7a / 2];
        if (scene != previous_scene || round != previous_round || demo != previous_demo || attract != previous_attract) {
            fprintf(transitions, "%u,%u,%u,%u,%u,%u,%u,%u,%u,%u\n", board.ticks, scene, round, demo, attract,
                    assets_stream_stats()->peak_background_pins, assets_stream_stats()->peak_sprite_pins,
                    assets_stream_stats()->page_reads, assets_stats()->misses, video_stats()->unsupported_seen);
            previous_scene = scene; previous_round = round; previous_demo = demo; previous_attract = attract;
        }
    }
    const volatile CnAssetStreamStats *stream = assets_stream_stats();
    const volatile CnVideoWorkStats *work = video_work_stats();
    const CnVideoStats *video = video_stats();
    double seconds = (double)(clock() - started) / CLOCKS_PER_SEC;
    fprintf(report,
        "{\n\"scope\":\"Every completed original board tick, actual renderer/cache, host fake VRAM; no native timing or visual correctness claim\",\n"
        "\"scenario\":\"%s-v1\",\"ticks\":%u,\"display_lag\":%u,\"host_cpu_seconds\":%.6f,\n"
        "\"page_reads_initial\":%u,\"page_reads\":%u,\"max_page_reads_per_frame\":%u,\"frames_requiring_pages\":%u,\n"
        "\"tiles_uploaded\":%u,\"evictions\":%u,\"capacity_failures\":%u,\"read_failures\":%u,\"lifetime_errors\":%u,\n"
        "\"peak_active_views\":%u,\"peak_background_pins\":%u,\"peak_sprite_pins\":%u,\n"
        "\"missing_resources\":%u,\"unsupported_seen\":%u,\"stale_views\":%u,\"command_drops\":%u,\"max_commands\":%u,\n"
        "\"frames_built\":%u,\"frames_presented\":%u,\"vram_bounds_errors\":%u,\n"
        "\"demand_rebuilds\":%u,\"demand_cells_compared\":%u,\"background_cells_covered\":%u,\"background_ids_required\":%u,\n"
        "\"first_missing_tick\":%u,\"first_unsupported_tick\":%u,\"first_capacity_tick\":%u",
        argv[5], board.ticks, lag, seconds, begin_reads, stream->page_reads, max_reads_per_frame, cache_miss_frames,
        stream->tiles_uploaded, stream->evictions, stream->capacity_failures, stream->read_failures, stream->lifetime_errors,
        stream->peak_active_views, stream->peak_background_pins, stream->peak_sprite_pins,
        assets_stats()->misses, video->unsupported_seen, video->stale_views, video->command_drops, video->max_commands,
        video->frames_built, video->frames_presented, test_memory_errors,
        work->demand_rebuilds, work->demand_cells_compared,
        work->background_cells_covered, work->background_ids_required,
        first_missing, first_unsupported, first_capacity);
#ifdef CN_SCENE_PROBE
    fprintf(report, ",\n\"diagnostic_only\":true,\"scene_probe\":%u,\"round_probe\":%u,"
            "\"probe_pc\":5808,\"probe_tick\":%u,\"device_writes\":%u,\"rom_bytes_changed\":0,"
            "\"fault_vector\":%u,\"fault_tick\":%u,\"fault_pc\":%u",
            probe_scene, probe_round, probe_tick, probe_writes, probe_fault_vector, probe_fault_tick, probe_fault_pc);
#ifdef CN_TRANSITION_PROBE
    fprintf(report, ",\n\"completion_condition_skipped\":true,\"transition_writes\":%u,\"transition_tick\":%u,"
            "\"transition_selector\":%u,\"transition_dispatch_tick\":%u,\"ending_entered_tick\":%u,\"ending_returned_tick\":%u",
            transition_writes, transition_tick, transition_selector, transition_dispatch_tick,
            ending_entered_tick, ending_returned_tick);
#endif
#endif
    fputs("\n}\n", report);
    save_snapshot(argv[7]);
    fclose(transitions); fclose(report);
    free(program); free((void *)test_source);
    return
#ifdef CN_SCENE_PROBE
           probe_writes != 2 || probe_fault_vector ||
#ifdef CN_TRANSITION_PROBE
           transition_writes != 4 || !ending_entered_tick ||
#endif
#endif
           assets_stats()->misses || stream->capacity_failures || stream->read_failures ||
           stream->lifetime_errors || video->stale_views || video->command_drops || test_memory_errors ? 1 : 0;
}
