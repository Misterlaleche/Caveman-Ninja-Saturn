# Aligned demand-map clearing

## Scope and measured reason

This candidate is isolated from sprite-chain culling: its parent is palette
commit `12abeed`. The actual full-audio palette link emits a 4,096-iteration
byte-store loop in `assets_view_begin` for the existing 4 KiB demand bitmap.
That is four loop instructions per byte before a new view can declare IDs.
The inherited background pins do not avoid this full clear.

Keep the same 4,096 bytes and replace the byte array with a union of byte and
`uint32_t` arrays. The union supplies alignment and a legal common storage view;
no pointer cast performs a wider write. Clear the word member using its exact
array extent. Continue all ID lookup/set/resolve operations through the byte
member with their original bit indices. Reset uses the same clear helper.
Static assertions bind the word extent and the whole union to the old capacity.
No guest state, allocation, texture assignment, pin lifetime, SDK, audio owner,
or compiler option changes.

## Validation sequence

1. Add a test-only generated source counter at each existing demand-clear
   assignment, leaving production untouched. Establish RED when beginning a
   view clears 4,096 bytes with 4,096 stores instead of at most 1,024.
2. Add exact-byte tests for the entire map, including all region/byte/word/end
   boundaries, duplicate demands, char IDs, clearing a poisoned former map,
   reset, and a rejected view. Check that missing-ID diagnostics, the sector
   page, and old-view pins are preserved by successful and rejected begins.
3. Implement the union/helper and run the focused stream/pin and renderer gates.
4. Inspect the actual final-link SH-2 code using unchanged O2 receipt flags.
   Require a 1,024-iteration `mov.l` loop, the same bitmap size and valid alignment,
   and no larger data/BSS allocation. Host work counts alone are insufficient.
5. Freeze this candidate for its own full-audio native comparison. Only total
   elapsed performance with unchanged output can establish adoption.

No disc is delivered and no speedup or original-cadence claim follows from the
host checks or emitted-code audit alone.

## Verified host outcome

The activity test first fails with `4096 not less than or equal to 1024`, while
both new semantic tests already pass on the baseline. The candidate then passes
all 22 stream/pin tests and all 52 focused graphics tests. Exact map inspection
covers every byte, all region endpoints, byte/word boundaries, duplicate IDs,
immutable char IDs, and a poisoned former demand map. Successful view creation
preserves old-view pins, the missing-ID diagnostic map, and the sector page.
Rejected live-tag creation leaves the current demand map and those buffers
untouched. Reset clears the full map and pin state.

The original 1,200-update `play-v1` comparison with two-frame presentation lag
passes all 1,331,191,440 bytes of commands, keys, VDP1/VDP2 VRAM, CRAM, registers,
guest Board, and asset state. Baseline and candidate both issue 168,019 asset
requests, scan 593,920 map cells, write 40,776 map cells, and build 1,200 views.
Both use the same CPU and the palette baseline; sprite culling is absent from
both. Reports and source hashes are retained beside this plan.

## Actual SH-2 outcome

The actual retained full-audio palette objects were linked with unchanged O2
flags and final LTO assembly output. The control ELF is byte-identical to the
executed palette ELF, SHA-256
`1344af7c712d4c796ec5513984bac0544fc4e42b0da82999aefb08775e11ce09`.
Only the private candidate `assets.c` object changes in the second link.

The `assets_view_begin` clear is inlined into the existing frame function.
Its literal is 1,024 instead of 4,096, its store is `mov.l` instead of `mov.b`,
and its pointer increment is four instead of one. Both loops contain four
instructions per iteration, so this removes 12,288 loop instructions from a
successful view begin while writing the same 4 KiB. This is not an exclusive
phase-time estimate. Reset also emits the aligned word loop.

The demand object remains exactly 4,096 bytes at address `0x0605dab0`. The
frame function keeps the same address and size. Data remains 1,628 bytes and
BSS remains 314,792 bytes; total text grows by 20 bytes in the reset path.
There is no separate clear-helper call in the linked executable. Native total
elapsed time remains unmeasured for this candidate.

Root independently reviewed the complete production diff and all demand uses,
finding no blocker in union alignment, byte access, size assertions, clearing
extent, or lifetime behavior. This review was static; root did not rerun the
host tests. The independent review and actual link audit supplement the tests;
they do not replace the pending full-audio native comparison.
