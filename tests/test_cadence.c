#include <assert.h>
#include <stdint.h>
#include "cadence.h"

int main(void)
{
    CnCadence clock = {0};
    unsigned updates = 0;
    for (unsigned ms = 0; ms < 6439; ++ms)
        updates += cn_cadence_advance(&clock, 1);
    assert(updates == 375);
    assert(clock.phase == 0);
    assert(clock.missed == 0);

    clock = (CnCadence){0};
    assert(cn_cadence_advance(&clock, 16) == 0);
    assert(cn_cadence_advance(&clock, 2) == 1);
    assert(clock.phase == 311);
    assert(cn_cadence_advance(&clock, 0) == 0);

    clock = (CnCadence){0};
    assert(cn_cadence_advance(&clock, 100) == 1);
    assert(clock.missed == 4);
    assert(clock.phase == 5305);

    /* A very long blocked interval must not wrap the rational accumulator. */
    clock = (CnCadence){0};
    assert(cn_cadence_advance(&clock, UINT32_MAX) == 1);
    assert(clock.phase < 6439);
    assert(clock.missed == (uint32_t)(((uint64_t)UINT32_MAX * 375) / 6439) - 1);
    return 0;
}
