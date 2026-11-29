# R06 Task 2 — I1 focused re-review

Date: 2026-11-29.

## Verdict

**I1 is resolved in the reviewed code and regression. No new Critical, Important or Minor finding in this focused change.** The root-owned replacement native run also reports complete transport with zero load/cache failures, supporting the allocator correction. Full acoustic acceptance and the separate expected-missing-file experiment remain root-owned gates; this re-review does not replace them.

This report supplements `task-2-independent-review.md` and preserves its failed v1 findings as historical evidence. Scope is limited to the I1 correction, the new actual-allocator regression, its verification integration, and the necessary probe scheduling adjustment.

## Reviewed identities

| File | SHA-256 |
|---|---|
| `src/sound.c` | `731a915dd0b2c571e60bc6d4c0e5528d8c80001dcda5bb1e92758647bde2ed5e` |
| `tests/test_sound_heap.c` | `73b0d0f2d15f3b0f887125c4d9b1215aaeeb3870de87dbd982a9b5d978b1b84d` |
| `tools/audio/probe_cache.py` | `65c92d4eaa4b3f17b5e9ec0bf9a68b4678e6dbba0d06d37817c6437726bb5391` |
| `tools/audio/verify.py` | `8aa50edb487be3f915ccb6d88c50a1dabeedee5de039b8298acdf49f80809a76` |
| Pinned SDK `jo_engine/malloc.c` | `8642d97aca73a37ce735eab92834d07f639f9779c8e7a903169e2c3e352aee68` |

The public header, catalogue, manifest, native ownership test and command test retain their previously reviewed hashes. The probe template and `validate_cache.py` also retain their v1 hashes; no transport or acoustic threshold was weakened.

## Correction assessment

### Music begins after releasing cached WRAM

`src/sound.c:373–378` evicts the cached WRAM buffers before the existing music-start path. This removes the previous placement of a large music allocation among retained PCM allocations. The unchanged `backend_play_music` stops the old music, performs its public-file preflight, closes that buffer, and then starts the new music. The public allocator can therefore reclaim the freed PCM/music region before allocating the new large work buffer.

The flush affects only cached WRAM ownership. It still uses `cache_evict` and public `jo_audio_free_pcm`, whose copied SCSP channels retain independent offsets, lengths, and stable sound-record identities. No voice mask is cleared by the flush, and no active FX channel is stopped. The original music command order and start counters remain unchanged.

### Only a failed PCM allocation triggers further eviction

`src/sound.c:62–68` retries `jo_malloc_with_behaviour` after evicting the oldest remaining cache entry. The file and its read buffer stay open throughout the retry. The loop is bounded by `cache_count`, which decreases on every retry, and never repeats an open or read operation. A missing file, bad size, or failed read retains the existing failure path rather than becoming a general retry that purges unrelated entries.

The in-flight PCM reservation is already included in cache telemetry before the backend call. Evicting an older entry removes only that entry's requested bytes/header from the counters; success retains the incoming reservation, while terminal failure rolls it back once. The fix does not bypass the 131072-byte admission cap, alter the public telemetry layout, or count an internally recovered allocator failure as a lost original FX command.

Together these changes address both parts of I1: the music allocation no longer divides the future cache area, and retained PCM entries can no longer cause a terminal allocation failure merely because the logical cap already fits. Allocation order alone, previously shown to leave one failure, was correctly rejected as insufficient.

## Independent regression verification

The new test at `tests/test_sound_heap.c:79–118` uses the native v1 heap sizes, three persistent 20-byte allocations, a real 32768-byte file buffer and a real 262144-byte music work buffer. It links the **unchanged SDK allocator**, rather than reproducing its fit policy in a permissive PCM-only stub. The wrapper observes failed allocations and delegates every actual operation to that allocator.

I independently compiled the SDK allocator and the test in `/tmp/cninja_r06_audio_independent_review`, then ran both runtime versions against the same current test source:

| Runtime | Result of saved native sequence | Further checks |
|---|---|---|
| Frozen v1, hash `8be09e38…` | Exactly 5 failures, 0 file-open failures, 35 loads, 35 evictions; expected assertion abort | Confirms the new regression detects the observed defect |
| Fixed v2, hash `731a915d…` | 0 failures, 0 file-open failures, 43 loads, 42 evictions | 4096 additional churn operations/music changes; 230 PCM allocation failures recovered; missing/read failures do not cause extra eviction |

The independent host allocator object and test binary have the same hashes recorded by the producer:

- Allocator object: `a353e9a458bcfd871b697220fc83c96406f8744e80afbed98a6370d99760d0f6`.
- Fixed test binary: `5ba7fd20e5bad1280f2787a80040850b328444d86b2174738dd4dc7563174e75`.

`tools/audio/verify.py:71–82` makes this a reproducible verification gate and records allocator/source/object/binary identities. The producer's `evidence/r06/audio/verification_fixed_v2/report.json` has no source-hash mismatches and all 17 recorded gates pass, including the original contracts and SH-2 ABI extraction. I did not rerun the broad suite or launch Mednafen.

## Probe scheduling adjustment

The clean probe still has 43 rows and the same total scheduled delay. Its first 30 rows—silence, pre-music FX, all 22 isolated additions, and repeated cache hits—are byte-for-byte equivalent as schedule data. The cold churn and final rows from index 34 onward are also unchanged.

`tools/audio/probe_cache.py:38–47` moves the three small warm-up effects after M0F starts, because the new music-boundary flush intentionally invalidates the earlier warm-up. There is a 2500 ms clean musical prefix before those effects; this exceeds the validator's prefix window ending at 1870 ms. A further 900 ms wait follows the warm-up. The four-command overlap still requires only its first FX to load cold, and every large churn batch remains cold. The fixed-clock music wrap and silence checks are unchanged. This is a necessary schedule adaptation to the new cache lifecycle, not removal of the failing workload.

## Native evidence observed, without launching it

I read `/tmp/cninja_r06_native_20261129/audio_probe_fixed/native_run/report.json` and `state.json`. The build receipt identifies the reviewed fixed `sound.c`; the ELF hash is `ef55379130df99ce55a71298ab7ff57a0c9aa912c4fad9ccbe0ebe2cbc2fc785`.

- Runner exit code: 0; acceptance: true; diagnostic complete: true.
- Original FX commands played: 46; load failures: 0; cache failures: 0; sound error: 0; music underruns: 0.
- Cache: 41 loads, 5 hits, 40 evictions; peak requested bytes 128496; final requested bytes 104552; music ring primed.

At this review snapshot `waveform.json` was not yet present. Consequently this report closes the allocator finding and records the successful new transport evidence, while leaving acoustic/native-final acceptance to the unchanged root-run gates.

## Findings

### Critical

None in the focused correction.

### Important

None remaining from I1. The original missing shared-heap regression is now present, detects v1, and passes v2.

### Minor

None in the focused correction.

## Declined to judge

- **Full native acoustic acceptance and expected missing-F22 outcome:** root is running those gates; they cannot be inferred from the host allocator test or transport counters.
- **Other R06 source, asset, CPU, renderer and packaging changes:** outside this requested I1 re-review; the original review's scope limits remain applicable.
- **Physical Saturn testing or a different SDK:** neither is part of this correction's evidence; no new hardware or cross-version claim is made.

## Spec and quality assessment

The correction preserves the public API, immutable SDK, catalogue, payloads, ABI, PCM cap, active-copy ownership and failed-file behavior. It adds the missing shared-heap behavior and a regression tied directly to the real failure. **Approve the I1 code correction for integration; require the remaining native acceptance results before final Task 2/release approval.**
