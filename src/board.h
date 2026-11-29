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
/* Opt-in interpreter scheduling optimization; does not alter guest timing or
 * the instruction body. External observers retain the original step entry. */
void board_set_slice_exec(int enabled);
extern unsigned board_slice_executions,board_slice_fallbacks;
#endif
