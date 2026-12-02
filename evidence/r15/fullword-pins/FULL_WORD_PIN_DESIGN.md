# Full-word background pin reuse

Status: **root reviewed and approved this narrow design before implementation**.
Base: frozen `2f1e6b377479ac601d1cbddf447ee55d2efc4466`.
The separate 16 KiB disc-cache candidate remains frozen and is not adopted or
combined with this experiment.

## Evidence and choice

The full-audio phase probe on the earlier, renderer-identical `a76ccd1` measured
2.992 ms/update in gameplay demand preparation. That is the upper bound for
this whole phase in that run, not a measurement of pin enumeration alone.
The read-only host replay on `2f1e6b3` distinguishes the remaining work:

| Window | Reused views | Reused BG pins | Pins in complete words | Complete words |
|---|---:|---:|---:|---:|
| 300–360 | 57 / 60 | 5,155 | 3,584 | 112 |
| 360–600 | 230 / 240 | 52,469 | 44,288 | 1,384 |
| 600–1200 | 551 / 600 | 251,776 | 239,904 | 7,497 |

Thus **95.28%** of gameplay reused-pin iterations come from initially
`0xffffffff` words, averaging 399.84 such pins/update. The existing loop still
finds each next bit separately. The exact final LTO of executed ELF SHA-256
`9c76c07d059d46846c5287541fe7440eec1253dd560d5282d7ed9ab1a00e96a0`
spills/reloads the `first_pin` offset at `@(60,r15)` and executes its word,
byte, and nibble search for every one of those pins.

Walking the actual emitted paths for all 32 bits of a full word counts 1,232
instructions, excluding per-word setup; `lto_shape.json` records the path
counts and assembly identity. These are instruction counts, not cycles or
timing estimates. Native total elapsed time will decide whether the new loop
is worthwhile after compiler/layout/audio effects.

The HUD has a separate opportunity, deferred from this candidate: 307 commands
per title update and 54.4 per gameplay update call the generic
`sprite_rectangle` then `command`, retaining repeated clipping and stack
arguments. This route does not enable HUD row-scroll, so optimising its
240-line variation search would remove no work here. No HUD mutation is part
of the full-word experiment.

## Exact production boundary

Modify only the word loop in `src/assets.c::assets_view_reuse_backgrounds`.
Keep `destination->backgrounds[word] |= bits` in its current position. Before
the existing `while (bits)`, use a contiguous loop only when:

```c
bits == UINT32_MAX && word < CN_ASSETS_BG_SLOTS / 32u
```

That path applies the same `(unsigned char)pin` OR through 32 ordinary typed
`CacheEntry *` entries, in ascending order, then continues to the next word.
Every other word uses the unchanged `first_pin` loop.

There are 2,047 BG slots. Integer division gives 63 fully valid words:
word 0 covers slots 0..31 and word 62 covers 1984..2015. The final word 63
contains slots 2016..2046 and an extra bit. It always takes the original path,
including unusual/corrupt bitmap values; this experiment neither sanitizes
nor changes that existing behavior.

No new static state, allocation, union, cast to wider storage, packed pin
write, or public API is added. The source/destination structs and byte pin
representation remain identical.

## Lifetime and ordering proof

All current streaming/current-view/source-tag/source-valid/source-complete
guards remain before any mutation. The source's valid pins keep its entries
active throughout the main-thread operation. VBlank does not retire views or
mutate asset metadata. Therefore each target already has a nonzero source pin;
OR-ing the destination pin cannot create an active-membership transition.
`active_pins`, `pinned_counts`, cache clocks, uploads, demand, and counters stay
unchanged, exactly as in the existing reuse function.

The order also stays identical: union the destination word, then OR pins in
ascending slot order. The old `first_pin`/clear-lowest-bit sequence visits
0..31 for a full word. The new linear traversal performs those same 32 byte
writes without calculating the next bit index.

## Focused RED / GREEN and parity

Instrument `first_pin` entry only in the existing generated host test copy;
production gets no counter. Before implementation, a valid full 32-slot word
must show 32 searches and fail the new zero-search expectation while its pins
and pixels remain correct.

Add cases for multiple full words including word 62, mixed sparse/full words,
the last 31-slot word, its deliberately unusual top-bit form, and rejected
source states. Verify exact pin bytes, destination bitmap, active membership,
counts, no new IO, and the skipped search activity. Preserve the existing
retirement/cache-pressure/rejected-declaration tests. Do not change the
last-word behavior to manufacture success.

Run the existing 53 focused graphics tests plus these cases, then the original
1,200-update full renderer output comparison with two-frame delayed display.
Review the actual SH-2 emitted dense loop and unchanged static storage before
freezing. Use one isolated full-audio native candidate comparison against the
existing adopted control; no simultaneous disc-cache change.

## Evidence

`analyze_work.py`, `work_report.json`, and `work_frames.json.gz` bind the exact
existing host library and original data. Reuse is inferred through a checked
identity accounting for both `assets_require` and `assets_slot`: subtract two
requests per decoded prepared sprite and one per written BG map cell. The
remaining count is asserted to be either zero or the complete BG ID demand.
There are no command-overflow fallbacks or resource errors on the replay.

`lto_pin_loop.s`, `lto_hud_emitter.s`, and `lto_shape.json` retain the relevant
actual final code and identity. The newer full-audio sampler is useful only
as broad gameplay ranking: its level-15 samples omit masked/equal-or-higher
interrupt work, use coarse 256-byte bins, and its diagnostic has a different
audio-cache history from production. It supplies no title attribution or
exclusive pin-loop percentage.
