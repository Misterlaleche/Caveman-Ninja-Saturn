#ifndef CN_CADENCE_H
#define CN_CADENCE_H
#include <stdint.h>

/* 375000/6439 Hz = 375/6439 updates per millisecond. Presentation may
   repeat a state; this clock never advances the game merely to count 60. */
typedef struct { uint32_t phase, missed; } CnCadence;

static inline unsigned cn_cadence_advance(CnCadence *clock, uint32_t elapsed_ms)
{
    uint64_t phase = clock->phase + (uint64_t)elapsed_ms * 375u;
    uint32_t due = (uint32_t)(phase / 6439u);
    clock->phase = (uint32_t)(phase % 6439u);
    if (due > 1u) {
        uint32_t lost = due - 1u;
        clock->missed = lost > UINT32_MAX - clock->missed
            ? UINT32_MAX : clock->missed + lost;
    }
    /* Do at most one real update per presented frame while the initial
       interpreter is over budget. Count every missed time slot explicitly;
       never skip game logic states or claim these are completed updates. */
    return due != 0;
}
#endif
