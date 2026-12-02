# R15 background pin reuse

## Measured reason to investigate

Published R14 (`3ee4502`) spends 20.410 ms per gameplay update in `video_draw`,
with full audio enabled. Its retail run records 309,768 background ID
declarations across 1,235 rendered views. The renderer already caches unique
map ID lists, map generations, and prepared sprite geometry. Repeating each
unchanged background ID through `assets_require` still incurs validation,
lookup, demand-bit and pin work on every view. Host work counts identify this
redundancy; only the root's paired native total-time measurement determines
whether the change is useful.

## Accepted design

Each asset view retains a 256-byte bitmap of its background physical slots.
The existing `CacheEntry.pins` remains the lifetime authority. The new
`assets_view_reuse_backgrounds(tag)` operation accepts only a different,
still-live, fully resolved source view, before changing destination pins.
A source pin cannot be evicted or reassigned while that view remains live.
The VBlank callback never mutates asset metadata; retirement remains on the
main thread. Failed, retired, aliased or incomplete sources return false
without setting an error or modifying pins, allowing the ordinary path.

The renderer can use that operation only when the board epoch, active
background planes/modes, original-ID generations and banks match the last
view. Scroll, palette and flip changes retain ordinary map/register work.
Changed metadata, epoch zero, or incomplete previous resolution falls back
to the existing complete-ID declaration loop. Sprites retain their existing
per-view demand and rendering path. No VRAM write or eviction ordering changes.

The bitmaps add 1,024 bytes across four views, plus small completion/key
metadata. They require no allocation or changes to original assets/SDK.

## RED evidence before acceptance

Three tests were introduced: stable delayed views with zero repeated
background requests, inheritance under a full cache followed by retirement,
and incomplete-page fallback/recovery. The two asset tests initially failed
because the checked reuse API was absent.

The renderer test's first failure was an incorrect test expectation of three
active views. With two-frame display lag, the just-announced display is retired
on the next main-thread call, so four views are temporarily live. After fixing
that expectation, the new harness was compiled against the unchanged R14
renderer/assets and failed at the intended assertion:
`assets_stats()->requests == requests`. The candidate passes the same test,
including unchanged VDP2 contents, zero uploads/scans, and lifetime checks.

The existing bank/plane-enable test's request-count expectation is updated to
exclude the eliminated unique-ID declarations; all map contents, late-cell,
bank, disabled-plane and generation checks remain. Asset invariant instrumentation
checks each valid view bitmap against the authoritative per-slot pin mask after
every operation, in addition to the pre-existing union/count checks.

## Validation and adoption

Run the graphics stream, renderer, R12 renderer, HUD-row and comparison-tool
tests. Compare all 1,200 original play-v1 frames with two-frame display lag,
including complete VDP1/VDP2 memory, CRAM, hardware registers, commands, sort
keys, board state and stream statistics. The comparison tool must compile and
hash each variant's own assets implementation while keeping the CPU immutable.

Root owns full-audio native A/B measurement, memory/graphics acceptance and
integration. No BIN/CUE delivery is authorized by this change or its host tests.
