# R06 Task 2 — Independent audio review

Date: 2026-11-29. Base: `031ddb488b03074e54d605021ba081696216123e`.

## Verdict

**Not ready to accept or merge. One Important runtime finding remains open.**

The asset, command, ownership, cache-cap accounting, and SCSP placement work is sound within the reviewed configuration. The first real Mednafen cache diagnostic nevertheless loses five requested effects during music playback. The saved heap and an independent allocator replay reproduce those losses: the shared main-RAM heap lacks sufficiently large contiguous blocks even though the PCM cache is below its own 131072-byte cap. This is an implementation defect in an intended workload, not merely a pending native result.

Full native waveform acceptance is also still outstanding. The 22 isolated rows have successful transport, but the failed run is correctly rejected before acoustic validation. Neither those rows nor ideal-reference tests establish a native full-tail waveform pass. The separate missing-F22 diagnostic had no completed run/state/waveform report at this review snapshot.

## Scope and evidence

I reviewed the design and Task 2 plan, `src/sound.c/h`, the generated catalogue and manifest, all eight requested Python audio tools, both probe fixtures, the native and command tests, audio stub, asset/budget/probe tests, and the cache telemetry tests. I read the producer's Task 2 report, inventory and scoped change information. I also inspected the relevant pinned Jo Engine 2026.3 allocator, public file loader, music lifecycle, copied-PCM placement and pointer-cache code. The SDK was read only.

The reviewed runtime is frozen at these identities:

| File | SHA-256 |
|---|---|
| `src/sound.c` | `8be09e38ed1dc7ac5e6c18c39c87e30a516f8c667136bd62261e6496411b0ccc` |
| `src/sound.h` | `4da894c8e7b5a43f8407b3287cc1dc7d658d86f7504b4087199d344887864a69` |
| `data/audio/catalog.inc` | `0fa47eb0086c84076e113aff0285338ba8b8693559ba55fa544c1a212e716bfe` |
| `data/audio/manifest.json` | `906052f1e264691ea437c01aca54234a48231905789add0ffa84e9f7f4ea6ed9` |
| `evidence/r06/audio/implementation/task2_source.patch` | `e5ff94e9249a4cb502343556e2804d0069c8f13da37471d2f35a88d5011155bd` |

I independently checked all 54 payload sizes and hashes, the equality of the frozen R05 manifest to the base commit, unchanged original descriptor metadata, and the command logs and receipt flags for every new capture. The producer's verification report has no source-hash mismatch against this snapshot; its 14 recorded gates have exit code zero. These are producer-run tests, not new native executions by this reviewer.

For the native failure I read the root-owned run under `/tmp/cninja_r06_native_20261129/audio_probe`, inspected its ELF symbols and saved main RAM, and performed a focused, read-only allocator replay in memory. I did not launch Mednafen, rerun the broad suites, edit source, change branches, or commit. This report is the only file written by the review.

## Strengths

1. **The new assets preserve the original-source boundary.** `tools/audio/extend_assets.py:36–69,98–125` checks the pinned archive, original-driver receipt, script and WAV identities, exactly two delivered commands, and the absence of later commands. The finite trim retains every nonzero source sample and 20 ms of observed silence. All 32 previous payloads retain their bytes and hashes; the 22 additions match the requested command set. The three rate reductions are explicit and accompanied by source-spectrum/round-trip measurements rather than a claim of perceptual transparency.

2. **WRAM and SCSP ownership are separated correctly.** `src/sound.c:48,74–77,177–186` gives each command a stable `jo_sound` and calls the public `jo_audio_free_pcm` when its WRAM buffer is evicted. In the actual SDK, `audio.c:1213–1229` forgets every matching pointer-cache key before freeing memory and does not stop the active channel. The SDK channel record retains its own copied offset and length. The reused-address and active-eviction tests are relevant negative controls, not merely counter checks.

3. **The PCM allocation cap includes the subtle allocator remainder.** `src/sound.c:165–235,261–266` bounds rounded payload plus the actual 8-byte header and an additional 8-byte unsplittable remainder per allocation. Jo's split threshold is header plus a 4-byte integer, so a remainder below 12 bytes and divisible by four is at most eight. The reservation/rollback accounting and independent peak-part documentation are appropriate. The defect below concerns shared-heap availability; it does not invalidate this cap proof.

4. **SCSP fragmentation is treated conservatively.** `tools/audio/fx_budget.py:12–50` checks every permitted disjoint-mask subset for each arrival using `active_bytes + (k+1)*incoming_bytes`. The recorded worst case is 447872 bytes against a 454624-byte pool, leaving 6752 bytes. Incoming-mask replacements occur before upload; WRAM eviction does not alter the protected SCSP spans. The actual SDK placement loop has more iterations than the maximum needed by this catalogue's three simultaneously live descriptors.

5. **Failed cold loads do not preempt their replacement targets.** `src/sound.c:291–314` obtains the PCM before stopping overlapping channels. File-size, short-read, open and allocation failures clean up and leave existing playback alone. The separate missing-file probe is designed to check the important case where an evicted WRAM buffer's SCSP copy must finish while its replacement file is absent.

6. **Music reservation and evidence scopes are explicit.** `src/sound.c:274–287` performs muted M04 priming through public APIs and restores volume after stopping. It does not fabricate an original command or increment music-start counters. Probe rows are versioned, bound to generated inputs and exact ELF extents, and the validators retain a fixed recording clock. The clean validator deliberately rejects failed transport, checks full isolated effects and late decay bins, and states that mixed-waveform accuracy is not established by channel counts alone. The integration packager additionally checks current source hashes and repeats state/waveform validation, preventing a stale diagnostic from silently accepting a newer runtime.

## Issues

### Critical

None found in the reviewed scope.

### Important — I1: Valid FX loads fail during music because the PCM cap does not ensure a contiguous shared-heap allocation

**Locations:** `src/sound.c:53–59` and `src/sound.c:219–230`; the missing regression coverage is in `tests/test_sound_native.c:26–58,78–96,140–148`.

`backend_load` opens the public Jo file before allocating its PCM payload. In this application, `src/main.c:131` sets a 16-sector read buffer. The pinned SDK's `jo_fs_open_id` allocates that separate 32768-byte buffer, plus its allocator header, before `sound.c` requests the effect. Meanwhile music owns a separate 262144-byte allocation. `cache_ensure` evicts only until its requested-byte sum fits the PCM cap; it neither accounts for the shared allocation geometry nor recovers when a smaller retained cache entry prevents a sufficiently large contiguous allocation.

This is observable in the intended diagnostic, not a hypothetical low-memory condition:

- The root-owned `audio_probe/native_run/report.json` has `acceptance.passed=false`, while the explicit cache-size check passes.
- `audio_probe/state.json` is complete, with `load_failures=5`, cache failures 5, last error `0x10038`, peak requested PCM bytes 128496, and zero music underruns or GRAPH I/O errors.
- Every isolated new-effect row succeeds before music begins. Losses start during `churn_a`, with M0F active.

The saved ELF exposes `memory_zones`, the cache order and each stable sound record. Checkpoint `010.mc0` at tick 226 contains the following relevant zone:

| Region | Header address | Allocator bytes |
|---|---:|---:|
| Start of largest heap zone | `0x0608ddd0` | — |
| Music allocation | `0x060aee08` | 262152 |
| Tail after music | `0x060eee10` | 52720 free to `0x060fbc00` |

After churn (`011.mc0`), the cache is empty. The free block before music is 135224 bytes. Opening a file consumes 32776 of them and leaves a largest pre-music gap of 102448 bytes. F38 requires 104552 allocator bytes; F36 requires 102664. Neither can fit there, in the 52720-byte tail, or in the other zones' 16324/4304-byte free areas.

I replayed the actual checkpoint's LRU order and blocks through the pinned merge/split/4-byte-rounding policy, with the real public-loader temporary allocation. It reproduces all five failures and the final heap exactly:

| Batch | Failed FX | Largest gap at PCM allocation | Required allocator bytes |
|---|---:|---:|---:|
| `churn_a` | 4A | 74952 | 78728 |
| `churn_a` | 38 | 102448 | 104552 |
| `churn_b` | 36 | 102448 | 102664 |
| `churn_b` | 3F | 52720 | 70248 |
| `churn_c` | 38 | 102448 | 104552 |

Checkpoint identities: `010.mc0` is `b8c9ff88129cbee33fa228426b2adf8df3fd138466d9834443f8bbd44009db65`; `011.mc0` is `1f2486fc633e59fad5917db57e47ed66f13065116225ffcb3e755be4234f9ba3`. The launched ELF is `b11458920ea518d607a96945ac36e325861523830fa827649e5785c9bde0c665`.

**Why the existing tests miss this:** the native stub gives each PCM allocation an independent 131072-byte host backing block. It models worst-case per-block overhead but no contiguous shared heap. Its file opens and music starts do not allocate the SDK's actual read/music buffers. Therefore its all-effects-with-music case cannot expose this failure.

**Required correction:** make the public-API load/cache policy handle the real shared-heap geometry while retaining the PCM cap, active-copy safety, failed-file cleanup and unchanged SDK. Add a regression using the saved heap pattern or an equivalent bounded allocator model with the real file/music allocations. A change in allocation order alone is insufficient: a one-variable replay allocating PCM before the file buffer removes four failures but still loses the first 4A because retained F17 divides the free area into insufficient gaps. The correction must cover that retained-entry obstruction and the placement of music among already-live cache entries.

**Acceptance after correction:** rerun the same complete native schedule with clean transport, then run the unchanged bound waveform validator. Also complete the missing-F22 native diagnostic. Preserve this failed run as failed evidence. A successful ideal-reference test, a completed schedule, or the PCM-cap check alone cannot close I1.

### Minor

No separate minor finding. The old comment in `backend_play_music` about freeing a “music reader” is imprecise for this SDK's closed-handle FAD streaming, but the actual calls and the producer report use the correct two-slot lifetime. I do not treat that wording as a runtime defect.

## Native acceptance status, distinct from code findings

| Requirement | Status at review snapshot |
|---|---|
| 22 isolated native dispatches | Successful transport rows; no acoustic pass claimed |
| Native cache churn while music plays | **Failed; I1 above** |
| Native full-tail/priming/music-wrap waveform checks | Outstanding; the failed run is correctly blocked by `bind_run` |
| Native missing-F22 cleanup/surviving-F38 experiment | Prepared; no completed report present yet |
| Host contracts, asset reconstruction and SH-2 compilation | Producer evidence green and source hashes match; does not substitute for native acceptance |

## Declined to judge

- **Physical Saturn playback and CD behavior:** no physical-console test was requested as an acceptance prerequisite or performed; the evidence correctly makes no such claim.
- **Jo Engine 2026.7 runtime behavior:** this release explicitly pins 2026.3; the separate SDK comparison is another review task.
- **Complete game-wide sound coverage and high-byte control emulation:** the scope is the 22 observed missing finite effects. Other effects and unsupported controls, including 9D, remain explicitly reported rather than silently reinterpreted.
- **Perceptual transparency or full-band native waveform equivalence:** the retained source/conversion measurements and the 3500 Hz comparison are appropriately limited; I have not performed subjective listening or established full-band hardware equivalence.
- **Sprite/CPU equivalence, campaign completion, integrated timing and final archive acceptance:** owned by the separate implementation/review gates. I inspected the package binding only to assess whether this audio diagnostic could accept stale source.

## Spec and quality assessment

**Plan alignment:** the asset set, old-byte preservation, public copied-PCM ownership, fixed telemetry ABI, masks, silent ring reservation, two file slots and conservative SCSP proof match the design. Native concurrent loading currently fails a central acceptance requirement.

**Quality:** strong provenance, ownership boundaries and failure cleanup, with a specific blind spot in the shared main-RAM allocator model. The first native experiment exposes that blind spot honestly, and its gates remain intact. Resolve I1 with a meaningful shared-heap regression and fresh bound native evidence before approving Task 2.
