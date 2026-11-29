# R06 audio preflight: 22 original-driver effects, no production changes

## Decision proposed to the root agent

Use all 42 effects through Jo 2026.3's public nonresident PCM path, with an application LRU bounded at 131,072 bytes of work RAM including allocator headers. Keep the 20 R05 FX files and all 12 music files byte-identical. Add the 22 finite original-driver renders listed below. All additions use mono signed PCM16 in SCSP big-endian order: 19 at 44,100 Hz, command 38 at 32,000 Hz, and 4A/4C at 22,050 Hz. Retain the current 262,144-byte music work buffer.

This document is a preflight proposal, not an implementation or an audible Saturn acceptance result. No source under src/, tools/audio/, or data/audio/ was modified during this task. Measurements, receipts and scripts are confined to evidence/r06/audio and the task's temporary capture directories. No Mednafen or Saturn run was performed.

## Source and exact capture evidence

All 22 runs use tools/audio/capture.py and trace.lua without modifications, MAME v0.276 executable SHA-256 b2dc14200a8318a5e123ad58491e68a4473fd14cfafd2e075c40600ad38cdf86, and original cninja ZIP SHA-256 cf1a2fcab1351351f0d1813800f6759f0282d6514905c607b2c4fc7340e6c5e5. The supplied runtime lacked its executable; initial attempts failed before emulation, then the executable was recovered from the already-present mame.deb into /tmp/cninja_r06_audio_runtime. Failure logs are retained.

Each successful run lasts 1,200 frames. The command trace contains exactly 01 at startup and one original coin command 1E whose delivered byte is replaced by the requested FX. At that selected read, the 68000 alone is parked at the verified existing ROM BRA-to-self, PC 036dd8/SR 2700. HuC6280, YM/OKI emulation and clocks continue. No command follows the target. All masters are 44,100 Hz, PCM16 stereo with the two channels byte-identical. Every prefix up to sample 68,166 matches the independent R04 coin-isolated master. Receipts record executable, ROM, Lua and WAV hashes and the complete command line.

Cropping begins at floor(command timestamp × 44,100), keeps every nonzero sample and adds 882 observed zero samples (20 ms). The shortest remaining observed silent tail among these masters is 17.2899 seconds. None is treated as a loop, and no unobserved silence substitutes for source signal. All files, chip writes, command/status traces, source Lua and receipts are archived in original_driver_captures.zip (4,798,249 bytes; SHA-256 2f438c2ba158cc49023255d89d75d6e1d86cbcf80582dffc513798c10b88078b). capture_index.json inventories every archived source and verifies the 32 R05 payload hashes against /tmp/cninja_r06_baseline_r05.

## Scope driven by ordinary input routes

The first nine additions cover the missing commands from phase 2: 17, 21, 22, 27, 2A, 2E, 37, 3F, 46. Investigation of later selectors added 3B, 4C, 51, 58. The independently checked 42,000-tick route then required 23, 34, 36, 38, 3A, 3E, 4A, 4E, 56. Its ordered events are evidence/r06/phases/renderer_round3/sound_events.csv, SHA-256 191b4dd8d7062abc500ee3d58062b838a028952a06cb78233423822b010f2120. The branch through selector 08 adds 4C, as recorded in renderer_08/sound_events.csv, SHA-256 57c4d583871e39af3e966ab5a55ca234c09d1acb8da70c64430832d68f3a7530.

The selected catalogue resolves every FX command in both supplied routes. This is 42 of the original 80 FX descriptors, leaving 38 unrendered effects outside the present routes. Command 9D remains an unsupported driver control; it is not mislabeled as an effect or a no-op.

| Command | ROM voice mask | Proposed Hz | Frames | PCM bytes | Duration s | Observed silent tail s |
|---|---|---:|---:|---:|---:|---:|
| 17 | 2000 | 44100 | 13733 | 27466 | 0.311 | 18.763 |
| 21 | 1000 | 44100 | 14309 | 28618 | 0.324 | 18.750 |
| 22 | 1000 | 44100 | 46873 | 93746 | 1.063 | 18.011 |
| 23 | 1000 | 44100 | 36726 | 73452 | 0.833 | 18.241 |
| 27 | 2000 | 44100 | 20298 | 40596 | 0.460 | 18.614 |
| 2A | 1000 | 44100 | 24670 | 49340 | 0.559 | 18.515 |
| 2E | 1000 | 44100 | 26052 | 52104 | 0.591 | 18.484 |
| 34 | 1000 | 44100 | 17269 | 34538 | 0.392 | 18.683 |
| 36 | 1000 | 44100 | 51314 | 102628 | 1.164 | 17.911 |
| 37 | 1000 | 44100 | 27630 | 55260 | 0.627 | 18.448 |
| 38 | 1000 | 32000 | 52272 | 104544 | 1.633 | 17.441 |
| 3A | 1000 | 44100 | 42710 | 85420 | 0.968 | 18.106 |
| 3B | 1000 | 44100 | 37159 | 74318 | 0.843 | 18.232 |
| 3E | 1000 | 44100 | 13516 | 27032 | 0.306 | 18.768 |
| 3F | 4000 | 44100 | 35119 | 70238 | 0.796 | 18.278 |
| 46 | 1000 | 44100 | 29111 | 58222 | 0.660 | 18.414 |
| 4A | 4000 | 22050 | 39345 | 78690 | 1.784 | 17.290 |
| 4C | 2000 | 22050 | 27747 | 55494 | 1.258 | 17.816 |
| 4E | 2000 | 44100 | 2706 | 5412 | 0.061 | 19.013 |
| 51 | 2000 | 44100 | 16661 | 33322 | 0.378 | 18.696 |
| 56 | 4000 | 44100 | 23758 | 47516 | 0.539 | 18.536 |
| 58 | 2000 | 44100 | 27446 | 54892 | 0.622 | 18.452 |

## Measured fidelity and rate decisions

The 19 additions kept at 44,100 Hz preserve the source mono samples exactly after crop and endian conversion. F38 originally needs 72,037 samples and F4A 78,690, above the SCSP per-slot 65,535 limit; preserving both at 44,100 Hz is not a valid one-slot implementation. F38 at 32,000 Hz uses 52,272 frames/104,544 bytes, discards 0.332498% of full-effect DFT energy above the new Nyquist frequency, and has 24.9993 dB full-source resample/roundtrip SNR. F4A at 22,050 Hz uses 39,345 frames/78,690 bytes, discards 0.00131965%, and yields 48.3474 dB. F4C at 22,050 Hz uses 27,747 frames/55,494 bytes, discards 0.03899%, and yields 33.92 dB. The lower rate for 4C also makes the copied-SCSP allocation bound and hot work-RAM set fit. These are measured lossy conversions; no perceptual-transparency claim is made.

Lowering all additions to 22,050 Hz would avoid storage but removes substantial energy from several noisy effects: for example 27 loses 6.0328% and 3F 9.4117%. Signed PCM8 versions of the first nine yield only 19.6–29.9 dB quantization SNR. Neither blanket rate reduction nor blanket 8-bit conversion is recommended. The complete 16/8-bit, 8–44.1 kHz measurements, hashes and full tails are in preflight_measurements.json. Existing R05 formats and PCM bytes are untouched.

The proposed 22 additions total 1,252,848 PCM bytes; all 42 FX total 1,669,285 bytes on disc. The largest single file is F38 at 104,544 bytes. The largest sample count is 52,272, safely below 65,535. Music remains the existing 14,610,572 bytes, for a combined audio payload of 16,279,857 bytes before filesystem alignment.

## SCSP allocation proof, including fragmentation

Keeping the original resident bank would leave only 37,856 bytes for copied PCM, and Jo silently clips nonresident sounds larger than that copied area. All 42 residents would require 1,669,285 payload bytes against a resident allowance of 421,856 bytes. Neither option meets the contract.

With no resident FX, the pinned SDK reserves 4,096 bytes for its simple driver and 65,568 bytes for the aligned streaming ring. The remaining copied PCM interval has 454,624 bytes. No DSP/full-driver module is enabled. All effects continue to use only channels 0–3, and the source voice masks govern legitimate replacement. For this particular 42-effect catalogue, at most three compatible descriptor masks can be active at once; the software limit stays four.

Let an incoming effect require N bytes and let k other, nonoverlapping source masks remain active after the original mask replacements have been stopped. Their active PCM intervals split the copied pool into at most k+1 free gaps. If

    copied_pool >= sum(other active intervals) + (k + 1) * N

then at least one gap can hold the incoming effect, independent of interval positions, cache history or expiration order. All interval lengths in budget.py are conservatively rounded to 32 bytes, exceeding Jo's required four-byte copy alignment. The script enumerates all 2,299 disjoint subsets of up to four masks and evaluates every incoming asset against every compatible subset. Jo's placement loop skips to the end of overlapping active intervals and wraps; its 30 attempts exceed what is needed for at most three other FX intervals. Thus the fallback that could overwrite active PCM is unreachable under this bound.

The largest simultaneous set is 38 + 4A + 4C, occupying 238,784 aligned bytes. The strongest contiguous-allocation requirement occurs when 38 is incoming and 4A/4C remain active:

    78,720 + 55,520 + 3 * 104,544 = 447,872 bytes
    454,624 - 447,872 = 6,752 bytes of conservative headroom

Every incoming-asset row passes, including combinations not observed on the route. budget.json retains each witness subset and per-asset margin. Any future asset or SDK/driver-memory change must rerun this proof; the live-byte sum alone is insufficient.

The streaming ring must be reserved before any FX upload. Otherwise Jo's first music start may reserve memory over previously copied active effects. A public-only deterministic initialization is: validate a known M04 asset, set music volume to zero, call jo_audio_play_music, stop that initialization music, and restore the normal volume before ready becomes true. Jo 2026.3 retains the ring reservation after stop_music. No game command or music-start statistic should be counted for this inaudible initialization. This initialization behavior needs an explicit contract test and native verification.

## Public API ownership and bounded work RAM

Keep a static jo_sound record per catalogue command for the entire run. Load a PCM cache miss through jo_fs_open/read_next_bytes/close into jo_malloc-owned, padded memory. Count each allocation as aligned payload plus the pinned eight-byte allocator header, and evict least-recently-used WRAM buffers until the total remains at or below 131,072 bytes. Perform loading and complete validation before stopping any effect that the incoming descriptor is entitled to replace. A short read, malformed size or allocation failure must preserve the current music and effects and record a failed request.

Playback is jo_audio_play_sound_on_channel on a free/legitimately replaced channel. That call synchronously copies nonresident PCM into SCSP. Once it returns, an evicted main-RAM buffer can be released with jo_audio_free_pcm even when its effect is still sounding: the SDK function calls forget_pcm and jo_free, does not stop the channel, and sound playback reads the separate SCSP copy. The jo_sound record itself must never be freed or reused for another command. Forgetting the pointer-keyed SDK cache before malloc can reuse the address prevents stale-sample aliases. No private SDK allocator, SCSP pointer arithmetic, custom register writes, resident arena or free_resident call is needed.

The R05 normal heap observation was 479,712 bytes with 262,212 used during music. A 131,072-byte cache leaves an estimated 86,428 bytes before additional code/BSS and diagnostic changes; the final linked image and native heap measurement must replace this estimate. The 262,144-byte music work buffer remains unchanged and represents at least 22.1768 seconds of the existing IMA streams. This is capacity, not a measured cold-load latency guarantee.

Both Jo 2026.3 and 2026.7 close their ordinary music handle immediately after obtaining FAD/size/header information; subsequent streaming uses the FAD service. With serialized main-thread reads, two ordinary filesystem slots suffice for persistent GRAPH + temporary FX/music-preflight access. No third slot is justified by the inspected SDK paths. No I/O or allocation should occur in sound_service or an interrupt.

Replay of the exact ordered command traces with this 128 KiB LRU gives:

| Route | FX requests | Hits | Misses | Hit rate | PCM read bytes | Peak cache incl. headers | Unmapped FX |
|---|---:|---:|---:|---:|---:|---:|---:|
| 42,000-tick round-3 route | 3,542 | 2,813 | 729 | 79.42% | 19,274,175 | 130,920 | 0 |
| 23,000-tick selector-08 route | 2,107 | 1,569 | 538 | 74.47% | 14,050,543 | 131,016 | 0 |

This is a deterministic policy simulation, not measured disc or Saturn performance. It shows repeated effects are usually cached but also identifies the remaining cold-read burden. Public DMA upload cost, cache-miss stalls and interaction with GRAPH reads must be measured before audible completion claims.

## Alternatives and SDK choice

A stage bank freed globally at ALL_OFF could be smaller, but Jo provides no individual resident free, and recycling a whole bank while FX are active would break ownership. The 2026.3 free_resident pointer also depends on where the already-reserved music ring lies. A custom resident arena could avoid the SDK cache but adds block management, active-span protection and direct writes to leased sound RAM. The public copied-PCM approach has fewer moving parts and a complete capacity proof for this catalogue.

Remain on Jo 2026.3 for R06. The separate SDK investigation found no per-sound resident freeing API in 2026.7; it changes jo_sound ABI (28 to 32 bytes, rate/offset layout) and makes music startup asynchronous. Those changes deserve a separate migration. The new SDK is not required for this proposal.

## Acceptance gates for implementation

1. Preserve all 32 old payload hashes. Generate 22 additions from identified captures; prove zero later commands, finite complete tails, the selected conversion hashes, mono/endian format, sample limits, aligned sizes, catalogue masks and remaining missing list.
2. Reproduce the per-incoming-asset/subset allocation proof from the actual built catalogue. Add rejection coverage for a deliberately oversized/fragmentation-unsafe catalogue; never rely solely on total live bytes.
3. Exercise public loader/ownership behavior with real PCM payloads: cache hit, LRU eviction while the old SCSP channel is active, reused malloc addresses after forget_pcm, bounded bytes including headers, short/missing/truncated files, allocation failure, balanced handles/frees, and unchanged active playback on load failure.
4. Prove the initially muted public music reservation precedes every FX; subsequent cache loads and evictions do not call stop_music or free_resident. Test every supported music/control command and original mask replacement, keeping maximum four physical FX channels and a separate music stream.
5. Append cache hit/miss/eviction/read-byte/peak diagnostics without moving existing statistic offsets. resident_bytes must mean zero actual resident FX. Update native probes/RAM identity for nonresident copied samples and bind observations to the same binary/checkpoint.
6. Compile against the real pinned SH-2 SDK and run the existing audio/IMA/command/loader suites plus the 42,000-tick and alternate-branch ordered-command replays. The actual game run must report no unknown FX, load failures or new underruns. Validate cold/warm PCM upload timing, peak heap, first-music bootstrap silence, tails and overlapping effects in a native run or on Saturn; no such run is part of this preflight.

## Reproduction

Run python evidence/r06/audio/preflight.py with the archived masters extracted under /tmp/cninja_r06_audio_captures/masters, then python evidence/r06/audio/budget.py. The capture helper receipts contain every original MAME command and environment-derived option. budget_13_new.json preserves the earlier 13-addition checkpoint; budget.json is the expanded 22-addition proposal.
