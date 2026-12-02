# Graphics page working-set evidence

## Conclusion

Do not replace the current cache with a sector cache or add a trace-based scene
preload on this evidence. The existing 8 KiB read-ahead already removes most
nearby future reads. Almost all remaining gameplay fills are first-use loads,
and grouping only demand known in the current update has little opportunity.
An authoritative scene/animation demand source is needed before preloading
future graphics. No such source is yet verified.

This analysis changes no production disc, asset, audio, or renderer behavior.
It makes no native-time estimate. Root retains the total-time adoption gate.

## Observed workload

The host wrapper uses the actual `video.c`, `assets.c`, and `disc.c` from renderer
commit `1d242f6`, with the immutable R14 CPU, original verified MAIN/GRAPH inputs,
and the existing original `play-v1` input sequence. A bounded fake SDK supplies
the actual disc adapter's backing bytes; it does not simulate latency or music.
There are 1,200 renderer calls and two-frame delayed presentation. Every update
has zero renderer/cache/lifetime/guard errors. No textures are evicted.

| Completed-update window | Page callbacks | Distinct 2 KiB pages | Distinct aligned 8 KiB blocks | Actual cache fills |
| --- | ---: | ---: | ---: | ---: |
| Initial immutable glyph upload | 65 | 65 | 17 | 17 |
| 0–300 | 29 | 20 | 11 | 10 |
| 300–360 | 8 | 8 | 3 | 3 |
| 360–600 | 86 | 59 | 28 | 26 |
| 600–1200 | 246 | 87 | 38 | 28 |

Overall: 434 callbacks, 350 disc-cache hits, 84 fills, and 336 sectors transferred
by the adapter. These are **adapter calls and sectors, not hardware seeks**.
The actual cache observes 82 distinct blocks; the only repeat misses are block21
at update875 and block226 at update1005. Thus 26 of 28 gameplay fills are first
loads of their block. A replacement/LRU improvement can address only two of
those observed fills without changing read-ahead or preload policy.

The observed route from after update500 through1200 needs 115 distinct 2 KiB
pages, but these occupy 48 aligned 8 KiB blocks. A packed sector cache could hold
those 230 KiB of bytes in the existing 248 KiB data budget. This is an observed
route footprint, not whole-stage coverage or an authorized preload schedule.
The current-view footprint peaks at 69 pages /35 aligned blocks in gameplay;
resident textures do not require their raw source pages to remain cached.

## Counterfactual cache replay

The model reproduces **every hit/miss decision** of the actual four-sector
adapter, not just its final totals. Focused LRU, EOF clipping, and grouping checks
pass. Cache data is capped at the existing 124-sector capacity. Larger entries
round down the number of entries; metadata placement is not implemented.

| Read-ahead entry | Entries | Whole-route fills | Whole-route sectors | Gameplay fills | Gameplay sectors | Ideal same-update contiguous gameplay groups |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 2 KiB | 124 | 223 | 223 | 72 | 72 | 60 |
| 4 KiB | 62 | 139 | 278 | 46 | 92 | 42 |
| **8 KiB, current** | **31** | **84** | **336** | **28** | **112** | **27** |
| 16 KiB | 15 | 60 | 480 | 20 | 160 | 17 |
| 32 KiB | 7 | 59 | 944 | 28 | 448 | 26 |
| 64 KiB | 3 | 75 | 2400 | 48 | 1536 | 48 |

The grouping column is an optimistic count assuming the relevant cache slots
can be placed contiguously for DMA. With the current policy, only one adjacent
pair of gameplay fills can be combined. Smaller entries save bytes but turn
nearby future requests into new cold reads on later updates. Larger entries
reduce some calls but increase transferred bytes and displace other blocks;
16 KiB entries are a measurable alternative, not an established improvement.
The SDK already continues adjacent reads, so combining adapter calls need not
save a drive seek even in the optimistic case.

## Safe generic batching design, if new evidence justifies it

The resolver already enumerates missing original IDs in physical-sector order.
An optional prepare operation could accept only those current, validated,
missing pages, group adjacent sectors, and fill the existing low-RAM cache.
It must not assign or upload any textures. The original resolve loop then keeps
its exact ID order, slot clock, pin mutations, upload order, and visible output.

The disc adapter would need bounded reservation of contiguous cache destinations,
protection for current required hits until consumed, EOF/count validation before
mutation, invalidation before DMA, and publication only after a complete read
and guard checks. Oversized or fragmented batches must fall back to the existing
reader. Additional metadata must fit within the already reserved memory budget.
These requirements add real complexity for an observed one-call gameplay bound;
implementation is deferred in favor of a measured CPU-work reduction.

All reads must continue through `__jo_fs_read_sectors`, retaining the SDK music
service callback and coherent DMA path. Its seek helper only changes a logical
file position. The SDK's sequential read-ahead and small-forward-gap handling
already run below this adapter.

Raw `__jo_fs_stream_read`/`take` are **not a safe asynchronous graphics API beside
music**: they expose one global stream-owner boolean, and the music refill code
assumes an active stream with its expected local cursor belongs to music. A
graphics stream can satisfy that boolean while containing graphics sectors.
Using it requires a verified ownership protocol; this analysis does not alter
the SDK or music ownership. The public background-file job also makes blocking
sector reads, so moving it to that job would not prove asynchronous progress.

## Presentation synchronization and limits

`__jo_vdp1_reserve_commands` only returns pointers/available capacity, and commit
sets command window IDs/counts. The SDK's command-table sort/DMA and VBlank/VDP1
synchronization occur in `__jo_core_synch` after the application callback; the
application's `video_total_ms` stops before that call. They do not explain a
fixed 16 ms wait inside the measured video function. New graphics reads, texture
DMA, and interrupt preemption can contribute there. The title window also loads
112 new sprite tiles, so it is not a purely static drawing measurement.

The host begins rendering after the first `board_step`; native startup can also
draw tick0. Native F5 observations are not necessarily completed-update markers.
The workload and cache analysis therefore support demand/call counts, not exact
native phase timings or startup ordering. Full audio and physical drive behavior
remain outside the host experiment.

## Reproducible retained artifacts

Under `/workspace/scratch/2e50c771c446/host_tools/r15-graphics-demand-trace/`:

- `trace.c`, `run_trace.py`: bounded host capture driver and compile command.
- `trace.json.gz` (about58 KiB): every page callback, per-update demand IDs and
  actual adapter counters; `provenance.json` binds all inputs by SHA256.
- `analyze_trace.py`, `analysis.json`: validated replay and all comparison counts.
- `palette_probe.py`, `palette_board.c`, `palette_analysis.json`: subsequent
  host-only measurement that finds zero effective palette writes in both exact
  title and gameplay windows, motivating the next renderer candidate.

The capture includes absolute source paths and hashes. Reproduction must use the
recorded renderer revision and immutable R14 CPU, rather than whichever source
later occupies those worktree paths. No ROM pixels are embedded in the reports.
