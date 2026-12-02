#ifndef CNINJA_BOARD_H
#define CNINJA_BOARD_H
#include "core/include/m68k.h"

enum { CN_PROGRAM_BYTES = 0xc0000, CN_LINES = 274,
       CN_CYCLES_PER_LINE = 752, CN_CYCLES_PER_FRAME = 206048,
       CN_DEFAULT_DIP = 0x7fff };

/* Word arrays are native-endian. The immutable program remains big-endian. */
typedef struct {
    unsigned short ctrl[2][8],map[4][2048],row[4][1024],pal[4096];
    unsigned short ram[8192],sprites[1024],display[1024];
    unsigned short pad,dip,system;
    unsigned int ticks,dmas,wait_pc;
    unsigned char sounds[32],sound_count;
} Board;
extern Board board;
/* Renderer metadata, outside the guest-state/replay ABI. Only board and
 * direct map writers mutate these counters. Notify once per word or batch,
 * with the OR of (old word XOR new word) for that plane. */
typedef struct {
    unsigned epoch, id[4], word[4];
} BoardMapGenerations;
extern BoardMapGenerations board_map_generations;
void board_map_notify(unsigned plane,unsigned changed_bits);
/* Converted-palette dependencies, outside Board and the guest/replay ABI.
 * Bus writes notify only after an effective change. A future direct writer
 * or partial Board restore must notify with the OR of changed palette bits.
 * Reset changes the epoch; epoch zero permanently disables renderer reuse. */
typedef struct { unsigned epoch, word; } BoardPaletteGenerations;
extern BoardPaletteGenerations board_palette_generations;
void board_palette_notify(unsigned changed_bits);
extern M68kCpu cpu;
/* Read-only device state for deterministic replay and protection audits.
 * This is separate from the renderer-facing Board ABI. */
typedef struct {
    unsigned short ram[2][128],xor_value,nand_value,latch_address,latch_data;
    unsigned char bank,latch_valid,raster_line,irq_control;
    unsigned char raster_pending; /* Bit 0: asserted IRQ3; bit 1: IRQ4. */
    unsigned char vblank_pending,in_vblank,line_active;
    int line_start_cycles;
} BoardDevices;
void board_get_devices(BoardDevices *state);
void board_reset(unsigned char *program,unsigned short dip);
void board_step(unsigned short pad,unsigned short system);
/* Advance device levels to a physical scanline before executing its slice. */
void board_begin_scanline(unsigned line);
/* Board CPU slice entry, also used by the differential timing harness. */
void board_execute_cycles(int cycles);
/* Optional original-CNinja poll fusion; compiled out unless CN_FAST_POLLS=1.
 * The default executable retains the generic instruction interpreter. */
void board_set_fast_polls(int enabled);
extern unsigned board_poll_skipped_iterations;
enum { CN_NATIVE_SPRITE_CLEAR, CN_NATIVE_STRIDED_CLEAR,
       CN_NATIVE_OBJECT_SORT, CN_NATIVE_STAGE_FILL, CN_NATIVE_STAGE_COPY,
       CN_NATIVE_SPRITE_PACK, CN_NATIVE_SPRITE_PACK_FLIP,
       CN_NATIVE_OBJECT_SCAN,
       CN_NATIVE_BLOCK_COUNT };
void board_set_native_blocks(int enabled);
extern unsigned board_native_iterations[CN_NATIVE_BLOCK_COUNT];
/* Profiled display/object routines translated offline to direct C. The
 * counter is diagnostic only and is not part of guest or Board state. */
#define CN_NATIVE_ROUTINES_API 1
void board_set_native_routines(int enabled);
extern unsigned board_native_routine_instructions;
/* Exact sprite-driver MOVEM/JSR/RTS instructions; excludes all callee bodies. */
extern unsigned board_native_sprite_driver_instructions;
/* Compact R10 operations share the native-routines build gate but retain an
 * independent runtime control for exact R09 comparisons. */
#define CN_NATIVE_KERNELS_API 1
enum { CN_KERNEL_POLL, CN_KERNEL_OBJECT_WALK, CN_KERNEL_TILE_QUERY,
       CN_KERNEL_COUNT };
void board_set_native_kernels(int enabled);
extern unsigned board_native_kernel_instructions[CN_KERNEL_COUNT];
/* R11 complete active-object function bodies. These counters are outside the
 * guest-state ABI. Entries count named guest entry instructions retired by
 * the native path, including nested calls; instructions count guest opcodes. */
#define CN_NATIVE_FUNCTIONS_API 1
enum { CN_FUNCTION_MOVEMENT, CN_FUNCTION_COLLISION, CN_FUNCTION_COUNT };
void board_set_native_functions(int enabled);
extern unsigned board_native_function_instructions[CN_FUNCTION_COUNT];
extern unsigned board_native_function_entries[CN_FUNCTION_COUNT];
/* R13 full behavior and map traversals. Counters remain outside the guest
 * state ABI and existing R11 arrays keep their exact extent. */
#define CN_NATIVE_BODIES_API 1
#define CN_NATIVE_MAPS_API 1
#define CN_NATIVE_VELOCITY_API 1
void board_set_native_bodies(int enabled);
extern unsigned board_native_objects_instructions,board_native_objects_entries,board_native_objects_dispatches;
extern unsigned board_native_maps_instructions,board_native_maps_entries,board_native_maps_dispatches;
extern unsigned board_native_velocity_instructions,board_native_velocity_entries,board_native_velocity_dispatches;
extern unsigned board_native_body_chains,board_native_body_links;
/* Opt-in interpreter scheduling optimization; does not alter guest timing or
 * the instruction body. External observers retain the original step entry. */
void board_set_slice_exec(int enabled);
extern unsigned board_slice_executions,board_slice_fallbacks;
/* R12 instruction-stream ROM bus, independent of native function selection.
 * Only trusted, unobserved board slices may enable extension-word bypass. */
#define CN_ROM_BUS_API 1
void board_set_rom_bus(int enabled);
extern unsigned board_rom_bus_fetches;
#endif
