# Caveman Ninja Saturn R06 design

## Intent and authority

The user requests continued phases, effects and actual use of Ghidra after R05. Preserve the original 68000 game, 320×240 Saturn output, compact IMA music and honest separation of host, emulated Saturn and physical hardware. Continue implementation without a new approval interruption: the user's repeated continuation instruction and the session's autonomy rule authorize these reversible local changes. No remote publication is included.

R05 commit `031ddb488b03074e54d605021ba081696216123e` is the reference. The already-isolated worktree stays at `cninja_r05`, on branch `improve-phases-effects-r06`; a separately extracted R05 reference is at `/tmp/cninja_r06_baseline_r05`. Historical R03/R04/R05 evidence is read-only. New evidence lives under `evidence/r06`.

## Chosen approach

1. Keep original game control flow and resources; accelerate reproduced routines with exact guards and differential state proof. Recreating level scripts or enemies would weaken fidelity. Extending diagnostic coverage alone would not provide the requested implementation, so this revision also adds sprite assembly and missing audio behavior.
2. Replace the all-resident FX catalogue with a bounded main-RAM LRU cache and the SDK's public copied-PCM playback. SCSP already copies and protects active sound data. A custom resident arena would duplicate that allocator and rely on more hardware details; static scene banks could remove previously available effects or interrupt unrelated voices.
3. Keep the pinned Jo Engine 2026.3 for this release. The supplied 2026.7 archive is inspected separately, including its ABI and CD/audio changes; adopting its simultaneous core/video/linker changes would obscure this revision's comparisons. Do not modify either SDK. The new ROM and BIOS attachments have exactly the accepted hashes.
4. Ghidra 12.2 does not provide an exact MC68000 language in its installed descriptor. Its nominal `68000:BE:32:default` is actually a Motorola 68040 superset. Run that real profile only with an explicit acknowledgement, record descriptor/SLA hashes and the demonstrated 66ff length mismatch, and validate candidate instruction blocks against original MC68000 execution. Never rename a superset or treat inferred C as authoritative source.

## Phases and sprites

The fixed 42,000-tick two-player input recording reaches selector04/round2 at tick9149, selector0c later, and selector10/round3 at tick39454. No state, PC or selector writes occur in the replay. The old generic, old observed and pre-change production streams match at SHA-256 `b26175801cad8ad639cae5977eded8ff1fe48097a511a37c915a6e7c87fb7500` for 2,278,248,000 bytes each. The alternative selector08 branch has separate input-only video coverage. Preserve the tapes and repeat the original-vs-candidate comparison after implementation.

Implement normal sprite packet assembly at 0x3294 and flipped assembly at0x32f0. Observed iteration costs are272/286 cycles for normal descriptors without/with override, and300/314 for flipped descriptors. Guard complete original signatures, CPU model/trace/interrupt/observer conditions, loop counts, original object RAM, source ROM and destination sprite RAM. Retain a final original iteration so architectural flags and bus metadata are restored. No invented sprite packets or modified original program.

## Audio

Add all22 missing finite effects requested by the accepted42k route and the alternative08 route:17,21,22,23,27,2A,2E,34,36,37,38,3A,3B,3E,3F,46,4A,4C,4E,51,56,58 (hex). Each master comes from the unchanged original sound CPU and clocks in the pinned MAME capture workflow; preserve the delivered command and absence of later commands. Keep all32 R05 payloads byte-identical:20FX and12IMA music cues. New formats must fit the65535-sample SCSP slot limit and retain measured complete tails. Prefer44.1kHz/16bit, with documented resampling only where sample count/cache/fragmentation bounds require it.

Use at most131072 bytes in the main-RAM FX cache including aligned payloads and the pinned allocator's8-byte headers. Report payload, allocator headers and combined usage separately; static cache metadata is separately bounded by the catalogue. Budget an additional8 bytes per live allocation for an unsplittable tail in the public Jo allocator; enforce requested total plus this bound within131072. Telemetry reports requested bytes, not exact physical heap block sizes. Public `jo_audio_free_pcm` invalidates SDK cache keys before buffers can be reused; it does not stop already-copied SCSP sound. Preserve the original four voice masks and replacement order. Validate a conservative no-overwrite bound for every incoming effect and every disjoint active-mask combination against the454624-byte copied area after the music ring is reserved. The original music+GRAPH+FX handle lifetime must stay within the configured two simultaneous file slots; inspect the actual SDK rather than assuming a persistent music handle.

Reserve the music ring before the first FX through public APIs: validate/start M04 muted, stop it, restore volume. This priming is not an original game command or a counted music start. It must be silent and clean up on failure. Music playback and sound service remain on the master thread; no file access or allocation from interrupts.

Keep CnSoundStats layout unchanged, with resident_bytes correctly zero for copied FX. Add separate bounded cache telemetry with its own magic/version. All existing high-byte unsupported controls remain explicitly reported; do not reinterpret9D as an effect.

## Acceptance

- Baseline and final host suites pass; red fixtures demonstrate the newly implemented behavior.
- Original complete state streams, renderer/resource bounds and native fixed-input checkpoint digests remain exact.
- New phase visuals receive a native frozen-state pixel comparison, plus a moving native diagnostic identified as diagnostic rather than natural campaign travel.
- Native sound exercises all22 new effects, repeated cache hits, evictions, concurrent voice replacement, music refill/wrap and failed-file cleanup. Compare actual captured sound with the source references and bind it to the launched ELF/disc/checkpoint.
- Measure integrated native timing against R05's2.599608325679 updates/s at fixed ticks600–1200; investigate any regression. Do not claim physical console testing or full campaign completion.
- Commit selected source/tests/docs/catalog and deliver compact playable/source archives with verified members and reproducible current assets. Preserve new masters/receipts without bundling SDKs, BIOS or redundant native recordings.
