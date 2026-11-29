# Caveman Ninja Saturn R05 design

## Authorized goal and baseline

Continue the existing Saturn port at 320×240: reduce the 72,665,040-byte R04 disc, implement additional original phase/routine support, and debug the code. The user explicitly requested continuation; routine design, isolated work, tests and local commits are authorized. No new user approval is needed for these reversible steps. Remote publication is outside this change.

R04 commit `89d101f0791b680ec1848b91407fbb0b62d492cb` remains immutable in `../cninja_saturn`. Work in the sibling `cninja_r05` worktree. Never write through historical `evidence/r03` or `evidence/r04` links. New evidence belongs under `evidence/r05`. This ruling also applies to helper scripts with hardcoded output paths.

## Music size

The measured R04 audio consists of 57,768,878 bytes of twelve PCM music files and 416,437 bytes of twenty effects. Pinned Jo Engine 2026.3 already decodes mono IMA ADPCM WAV through `jo_audio_play_music`; no SDK modification, new streaming service or private filesystem handle cast is required.

Encode the same complete twelve cues at 22,050 Hz to deterministic 4-bit IMA WAV. Keep all twenty effects byte-identical. Preserve existing stop, replacement, one-shot and whole-excerpt repetition behavior. The existing captured excerpts do not establish seamless intro-separated loops, and compression does not change that limitation. Do not cut passages, lower sample rates, or claim lossless audio.

The preflight encoding predicts 14,610,572 music bytes and 15,027,009 total audio bytes, a 43,158,306-byte reduction before ISO alignment. Full-track SNR against the R04 resampled PCM is 28.216–42.710 dB; every source frame is represented, with at most two repeated final samples per file because the SDK ignores the WAV fact count. Use the SDK-compatible signed delta restriction measured in `evidence/r05/audio/decision.md`.

Validate the exact canonical 60-byte IMA header and catalog agreement before playback. Reject malformed or truncated replacement cues after stopping the previous cue; close each temporary handle. Preserve the two-slot filesystem discipline and unchanged resident sound-RAM budget. Keep the 262144-byte music work buffer initially to isolate decoder cost. A smaller buffer is a separate optional change requiring native evidence, not part of this first decision.

## CPU execution

The trusted board slice executes 4,693,999 aligned ROM opcodes during play-v1 ticks 600–1199. Specialize only those opcode fetches, retaining the existing instruction implementation and all generic extension/data accesses. Add `m68k_execute_sliced_rom(M68kCpu *, int, M68kSliceCallback, const u8 *, u32)` alongside the unchanged generic API. The caller guarantees an immutable flat mapping for the duration of the trusted slice. The Board call site already checks all callbacks; external observers retain their original fallback.

An even masked 24-bit address with two bytes inside the supplied ROM may read big-endian bytes directly, advance the raw PC by two with unsigned wrap, and leave callback state idle. Odd/out-of-range accesses, exception/trace/IRQ behavior, cycle debt, MMIO, callback failures and instruction ordering retain the original paths. Preserve Board, M68kCpu and CnRuntimeStats layouts. Avoid a second complete linked decoder or new production counters in the hot path.

Acceptance requires an independent immutable R04 executable oracle and exact state/event replay, including later diagnostic selectors. Native isolated mean logic time must improve at least 5% from 361.738333 ms/update, to at most 343.651417 ms/update, with the same selected bank, flags, inputs and checkpoint digests. Integrated audio/graphics cadence must not regress against R04's 2.344336084 updates/s under the same play-v1 window. Rejected candidates remain recorded.

### Measured first candidate and sort-prefix extension

The opcode-only candidate passed state/identity gates but measured 355.545 ms/update, a 1.712% gain, below the 5% acceptance target. Its frozen source and result remain under `evidence/r05/cpu/candidate_source` and `evidence/r05/ab_rom_fetch`. Do not overwrite this result or claim the target passed.

Extend the existing guarded object-sort helper in `src/native_sort.inc` for short scanline budgets. Its existing full-comparison optimization remains unchanged for sufficiently long budgets. The new path computes only the exact original prefix `[0x25d24,0x25d6c)`, charges 138/146/226/220 cycles according to the original key branch, and requires strictly more than that cost so the first actual `MOVE.B` at `0x25d6c` executes before the slice returns. That original infallible ordinary-RAM store reconstructs NZVC and internal instruction/access metadata; the prefix publishes the original D1/D2/D3/A4/A5, clear X, PC and debt. Subsequent stores, swap, count/pointer updates and branch remain interpreted. Keep all current signatures, pointer, CPU, observer and interrupt guards. Dirty internal latches require full-state differential proof or fallback, never a claim that they are irrelevant.

The complete-native-comparison diagnostic counter must remain unchanged on a prefix. Prove new-path coverage using test-only instruction instrumentation outside production. The scratch prototype removes 435,528 dispatched instructions in the play window (9.28%), but native timing remains the acceptance criterion. CPU owns only `native_sort.inc` and its tests for this extension; no overlap with stage code or changes to the opcode candidate.

## Phase and routine extension

The original phase loader and later animated maps use two measured loops. At `0x0446`, `MOVE.L D0,(A0)+; DBF D1` fills map/row RAM for 22 guest cycles per interior iteration. At `0x044e`, the original routine copies ROM longwords to a playfield map, advances the destination in 32-byte strips separated by 32 bytes, and costs 60 or 78 guest cycles depending on that boundary. Selector `0x38` exercised 100,608 copy iterations in ticks [520,1800); selector `0x1c` exercised 1,024, while `0x00` exercised none in that window. Each tested initial stage preparation exercised 12,288 fill iterations. Existing Ghidra exports and `evidence/r05/phases/cycles.txt` independently locate and time these paths.

Implement signature-guarded native interior iterations for both. Restrict fill destinations to ordinary map/row arrays, and copy sources to aligned in-bounds immutable ROM and destinations to ordinary map arrays. Preserve sequential word writes, exact cycle debt, 32-bit address/counter lanes, and final interpreter reconstruction of flags and access metadata. Leave the final original iteration and reserve room for the slowest next iteration. Fall back on changed signatures, unsupported windows, boundary crossing, odd/aliased pointers, observers, trace, pending interrupts and CPU model mismatch. Append two diagnostic IDs without changing existing IDs or the Board/M68kCpu/runtime structures. Root updates native-state tooling to read the extended counter array safely by ELF symbol size.

This implements original stage preparation and later background animation routines; it does not introduce invented game phases. Compare independent original interpreters on edge cases and longer scene replays. Ordinary controller traversal and injected diagnostic transition contracts are always reported separately; no claim of natural full-campaign completion follows from a scene snapshot. An input-only run reached the platform with a T-rex at scroll 832/X1072, but this alone does not establish boss defeat or a completed stage.

## Integration and delivery

Root alone controls Mednafen and integration/build files. Audio owns `src/sound.c`, its tests, `tools/audio`, and `data/audio`. CPU owns core/header/tests and only the approved trusted slice call in `board_execute_cycles`. Phase ownership is assigned after its investigation. Independent domains may proceed in parallel; root integrates and an independent reviewer checks the completed delta.

Keep code/assets and actual BIN/CUE/ELF identities bound in receipts. Test host behavior, then run isolated CPU and integrated/native audio paths. Measure rather than infer native improvements from host time. Deliver a compact playable package with exact byte counts, a useful source/evidence package without duplicating old large recordings, and an honest account of remaining gameplay, missing effects and physical-hardware limits.
