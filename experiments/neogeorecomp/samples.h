/* Synthetic fixtures, not bytes extracted from the game ROM. */
#ifndef SPIKE_SAMPLES_H
#define SPIKE_SAMPLES_H
#include <stdint.h>
#include <stddef.h>
typedef struct { const char *name; uint16_t words[3]; unsigned nwords; int base_cycles; } SpikeSample;
/* Test-only cycle whitelist, calibrated to the local Rocket 68 for these
 * exact encodings. It is not a general timing implementation. The upstream
 * emitter adjusts BNE (base 10) and DBRA (base 12) by the path actually taken.
 * Cycle agreement below is calibration, not independent timing validation. */
static const SpikeSample spike_samples[] = {
 {"moveq_negative", {0x70ff}, 1, 4},
 {"addq_word", {0x5240}, 1, 4},
 {"ram_read_postincrement", {0x3018}, 1, 8},
 {"ram_write_indirect", {0x3280}, 1, 8},
 {"mmio_read_word", {0x3039,0x001b,0xc000}, 3, 16},
 {"mmio_write_word", {0x33c0,0x001b,0xc0a8}, 3, 16},
 {"bne_short", {0x6602}, 1, 10},
 {"dbra", {0x51c8,0xfffe}, 2, 12}
};
#define SPIKE_COUNT (sizeof(spike_samples)/sizeof(spike_samples[0]))
#define SPIKE_PC 0x100u
#endif
