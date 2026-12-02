# Private full-audio master SH-2 profile, ticks 600–1200

Status: **qualified full-audio control/sample PASS; see README.md and profile_report.json.**
Source selected by root: `caveman-r15-prefilter-integrated`, commit
`c092bf1b217a02d9d76cf89316d42d7b5070eb31`. Production and SDK remain unchanged.
The source is the adopted hot-data/prefilter plus existing video optimizations;
the separate sort candidate is outside this profile.

## Why the original sampler allocation is unsuitable

The SDK fixes `JO_PROFILE_SAMPLING_BIN_SIZE` at 16. Its configurable bin count
would require roughly 66 KB merely to cover the current text and an outside bin;
the prior 20,480-bin buffer uses 81,920 bytes plus guards. The largest real
allocator zone is 400,944 bytes. Music occupies a 262,152-byte allocator block,
and the largest observed effect needs a 105,320-byte aligned block with header.
An 81,952-byte reservation cannot accommodate even those two blocks together.
No SDK macro, music size, cache capacity or original asset will be changed to
make that configuration run.

`memory-study.json` records the exact executed ELF, retained read-only states,
allocator blocks and SDK input hashes. Investigation confirmed that `main.c`
configures a 32 KiB reader, and `backend_load` opens it before allocating the
aligned FX payload. Active music + largest FX + reader require **400,248 bytes**
including headers. The original main zone has only **696 bytes** beyond that
bound. Jo frees the music ring at stop; it is allocated during active music.
The priming comment in production describes allocator reuse, not a permanently
live allocation. Canonical play-v1 does not call the largest command 1f, but the
diagnostic must not reduce supported audio allocation capacity.

The first 16 KiB link was rejected before disc creation: `__bend=0x06092cf4`,
`JO_WORK=0x06094000..0x0609ddcc`, main heap **384,560 bytes**, a **15,688-byte
shortfall**. An 8 KiB reduction alone would still leave BSS above the next
alignment boundary and retain that shortfall. The revised **4 KiB histogram**
uses 2,048 halfword counters and a 512-tick period. It must fit the existing
pre-work alignment gap and retain the original 400,944-byte main zone. Actual
link placement and runtime audio/cache behavior remain hard gates. The rejected
shape, its source, checks and link evidence are preserved in `rejected_16k/`
and `link_16k_rejected/`.

## Application-owned sampler

Use one linker-reserved, 16-byte-aligned BSS buffer containing four head guards,
2,048 `uint16_t` counters, and four tail guards: **4,128 bytes**. Application
metadata, saved register configuration and exact-endpoint audio/cache counters
plus an explicit saturation latch total **4,444 bytes**, capped at **5 KiB**. There is
no allocation from the heap and no low-RAM, sound-RAM, VDP or slave-CPU buffer.

The application handler follows the inspected SDK `profile.c` interrupt ABI,
with a clearly named local 256-byte bucket scheme. It does not call or override
the SDK sampling API and does not redefine any `JO_PROFILE_*` macro. Both builds
use the standard, unchanged `JO_COMPILE_WITH_PROFILER_SUPPORT` module so the FRT
clock is CPU/32 in both. Its common counters and sprite-end measurement hooks
are part of both diagnostics and are explicitly outside the measured on/off
incremental sampling cost.

The private assembly handler saves R0, R1 and R2, then reads the interrupted PC
at `@(12,r15)`, as the hardware already stacked PC/SR. It subtracts `0x06004000`
and divides by 256 with `shlr8`. An unsigned range check clamps every index
above 2,047 into the last, outside-range bin. It increments one halfword counter;
an attempted increment above 65,535 keeps the counter saturated and sets a
separate overflow latch, which invalidates the entire profile. It schedules
OCRA at current FRC + 512 ticks, clears only OCFA, restores
R2/R1/R0 and uses `rte` with a `nop` delay slot. It performs no C calls and does
not change PR, GBR, VBR, MACH/MACL or any other general register. `rte` restores
the interrupted SR, including T. The original SDK license/attribution will be
retained with the small derived diagnostic handler.

The first 2,047 bins cover 524,032 bytes. The exact linked `__etext` must remain
below `0x06004000 + 2047 * 256`; otherwise the build is rejected. The final bin
does not silently absorb an uncovered tail of valid application text.

## Installation, stop and restoration

Start only after the exact tick-600 benchmark checksum is published. Stop before
the tick-1200 checksum. Both runs start from reset with canonical play-v1 input;
there is no saved-state load, state replay or ROM/RAM patch. Observational
snapshots are read only as the authorized transport for counters and validation.

With CPU interrupts masked through the existing SDK SR helpers, save the vector
base and vector 0x66 entry, TIER, VCRC, IPRB, TOCR and OCRA. Require that OCRA
interrupt enable was clear, that no dual-CPU support is compiled, and that the
vector table is inside the expected native high-RAM region. A failed precondition
sets an explicit diagnostic failure and performs no installation.

Both modes install the same application handler through
`__jo_core_set_interrupt_handler`, select vector 0x66 and FRT priority 15, select
OCRA and schedule FRC + 512. The control leaves OCIAE clear; only the sample enables
it. All other setup and buffer clearing is shared. There is no write to FRC or
TCR and no application change to SCSP, VDP or SCU masks. The timer keeps running.

At stop, mask CPU interrupts, disable OCIAE, clear the sampler's OCFA, restore
the saved OCRA/TOCR, vector entry, VCRC/IPRB and TIER, then restore the incoming
SR. Record restoration checks and guard checks. Configuration is restored;
historical FRC values or transient timer-status events are not written back.
The sampler must be inactive in the final snapshot and the saved/current vector
and configuration must agree.

## Identical control/sample layout and validity gates

Create a private copy of source/tools and instrument only its application main
and build driver. A `volatile` nonzero mode word is 2 for control and 1 for
sampling. Both modes contain all code, buffers and metadata. Require identical
`.text`, `.rodata`, section addresses and allocation extents, and exactly the
mode byte difference in RAW data. Record exact ELF/RAW hashes. Production and
effective SDK hashes must match before and after the experiment.

Before launching either disc, link and inspect the ELF. Verify high-RAM/stack
bounds, histogram guards and reserved extent, no allocator overlap, complete
text coverage, the 5 KiB application cap, and remaining contiguous capacity for
the unchanged music block plus the largest FX block and actual reader overhead.
Do not force a run if this fails. The control run must then pass every benchmark
digest, native video/graphics gate and full-audio gate, including zero sound load
failures, zero total underruns and zero cache prime failures. Extract heap blocks
and exact-endpoint cache/audio counters. Cache pressure may change eviction
behavior without changing the configured capacity; any such difference is
reported, and material distortion blocks interpreting this as the current
production ranking.

Only after control validity is established run sample. It must pass the same
gates, complete exactly one safe 600–1200 sampling record, and have nonzero counts
with intact guards and no saturation latch. Retain all four original benchmark digest checkpoints even
though only gameplay is sampled. Compare elapsed, logic and video timing over
600–1200, including separately recorded start/stop/checksum cost. Those paired
deltas measure instrumentation cost; no host wall-clock result is a Saturn
performance result. No BIN/CUE is delivered.

## Attribution and limitations

Use symbols from the exact executed ELF. A bin contributes to an exact function
total only when its entire 256-byte interval lies in that function. Boundary
bins remain explicitly unresolved. Optional DWARF midpoint/source attribution
is labeled a coarse estimate and uses an executable-identical debug sidecar.
Report the bounded hot runner separately from generic interpreter, existing
native families, dispatch, board bus, video, audio and filesystem work.

Audio is fully enabled, but priority-15 sampling cannot preempt VBlank, another
equal/higher-priority interrupt, or a section masking that level. Music decode
executed in VBlank is therefore absent; decode in observable main/lower-priority
contexts can be counted. The handler cannot sample itself. Counts are shares of
observed master-CPU PCs, not inclusive costs, total CPU time or SCSP/VDP usage.
Periodic sampling can have phase bias; the sample count alone provides no
confidence interval. All output is diagnostic ranking evidence until these
validity and overhead gates pass.

The nominal CPU/32/512 period is about 0.61 ms at 320-pixel mode, roughly
100,000 samples over the expected gameplay window before interrupt exclusions
and handler rearm cost. This is an order-of-magnitude expectation, not a timing
or coverage guarantee. The lower rate and wider bins reduce resolution; exact
symbol containment is intentionally conservative, with unresolved boundary
samples reported explicitly. The paired control measures common profiler
support overhead versus production separately from sampling-on overhead.
