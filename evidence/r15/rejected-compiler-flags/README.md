# Rejected compiler policy experiments

Each candidate used source `801c654`, unchanged original inputs, full graphics,
music and effects, the pinned Jo Engine 2026.3 SDK, and the frozen benchmark.
Only the private builder's application compilation policy changed. The SDK
itself was not edited. Exact receipts and the reproducible wrapper are retained.

| Policy | Title 300–360, ms | Transition 360–600, ms | Gameplay 600–1200, ms |
| --- | ---: | ---: | ---: |
| Original O2 | 3,196 | 38,306 | 79,925 |
| Os | 3,491 | 43,487 | 92,300 |
| O3 throughout application | 3,058 | 37,471 | 80,391 |
| O3 only video.c and assets.c | 3,144 | 38,771 | 80,453 |

All candidates passed native acceptance and the four guest digests. None
improved active-gameplay total time, so none is adopted. Faster individual
video timing does not override a slower total update. Source/code layout can
change cache behavior; the data do not establish that any isolated function
became intrinsically faster or slower.

Initial Os/O3 attempts ran out of scratch disk space before successful
completion. They were retained separately as failed diagnostics and are not
the measurements in this table. Both were rerun after removing reproducible
staging copies from completed runs; executed binaries and receipts were kept.
