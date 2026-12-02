# Native SH-2 sampling diagnosis — private R13A experiment

Both runs are diagnostic-only, use a copied immutable R13A source tree and normal cold boot, and disable audio. No production source, SDK source, ROM, or emulator state was modified. Do not treat these measurements as physical Saturn cadence or full-audio percentages.

## Sampling cost and scope

The unmodified public SDK sampler rearms its compare interrupt 48 FRT ticks (nominally 1,536 SH-2 clocks) after reading FRC in its handler. VBlank has the same interrupt priority and is excluded. Lower-priority interrupt code can be sampled. The sampler cannot sample its own handler. The API exposes no interval setting; no SDK change or extra lower-frequency experiment was made.

The two executables have identical text and layout; their complete raw images differ at exactly one nonzero diagnostic mode byte (0x06043cf3). The measured timing difference includes the full public-sampler activation, interrupt, cache and scheduling effects. Both builds contain the profiler module and reserved buffers.

| Completed ticks | PC samples | Samples / emulated second | Control elapsed ms | Sampling elapsed ms | Added elapsed | Added logic | Added video |
|---|---:|---:|---:|---:|---:|---:|---:|
| 300–360 | 695,477 | 16,793.28 | 37,347 | 41,414 | 10.89% | 11.05% | 5.16% |
| 360–600 | 713,515 | 16,797.28 | 38,553 | 42,478 | 10.18% | 11.33% | 3.07% |
| 600–1200 | 1,582,637 | 16,806.17 | 85,741 | 94,170 | 9.83% | 10.68% | 4.66% |

## Gameplay 600–1200: conservative exact-symbol grouping

Each histogram bin covers 16 bytes. The table assigns a bin only when its whole address range is inside one exact ELF symbol. It leaves function-boundary/uncovered bins separate and does not redistribute them. Percentages use all 1,582,637 counted PCs as the denominator. The outside-code bin is zero in every interval.

| Group | Samples | Share of counted PCs |
|---|---:|---:|
| MC68000 interpreter and direct helpers | 671,304 | 42.417% |
| Native function family (includes dispatch within these functions) | 297,058 | 18.770% |
| Native dispatch and eligibility guards | 163,283 | 10.317% |
| [function boundary or uncovered bin] | 122,137 | 7.717% |
| Frame function with inlined board/video work | 100,367 | 6.342% |
| Other exactly contained functions | 89,480 | 5.654% |
| Board memory bus and protection | 74,684 | 4.719% |
| CD and filesystem functions | 59,380 | 3.752% |
| Known lower-priority interrupt functions | 4,944 | 0.312% |

Known interrupt functions account for 4,944 samples (0.312%): SMPC handler/port parsing, VBlank-out handler, and the profiler sprite-end handler. This is a lower bound for identifiable lower-priority interrupt execution, not a measure of total interrupt cost. The excluded VBlank/audio IRQ cost cannot be inferred.

## What the actual PCs indicate

The largest exact individual symbols are m68k_execute_sliced_rom (14.993%), fuse_native_routines (6.982%), m68k_fetch (6.631%), frame (6.342%), board_fuse_step (5.990%), m68k_calc_ea_ex (5.253%), m68k_exec_move (3.379%), jo_cd_command (3.284%) and execution_is_unobserved (2.897%). `frame` includes inlined board and video work, so it is not labeled wholly as renderer cost.

A debug sidecar was linked from the exact sampled objects with final-link debug information. Its complete raw image is byte-identical to the executed image. DWARF locations at each bin midpoint give approximate inline attribution: m68k_step_body 7.913%, m68k_fetch 6.494%, m68k_calc_ea_ex 4.312%, m68k_prepare_step 2.712%, and m68k_rom_word 2.334%. Native rejection/dispatch is also visible: execution_is_unobserved 3.163%, board_fuse_step 3.047%, fuse_native_functions 2.076%. These midpoint estimates may cross source/inline boundaries; the exact-symbol table remains the conservative primary result.

For next work, this supports examining the per-instruction interpreter dispatch/fetch/EA path and repeated native eligibility/rejection work before selecting another narrow translated wrapper by instruction counts alone. A full-PC native entry selector and a review of repeated observation guards are concrete candidate areas for differential testing, not fixes established by this profile. Large translated routines are also meaningful (the native-family group includes their own selectors and guards); direct source-level timings would be needed to separate useful translated work from rejection within them.

This is R13A: the title-loop and sprite-clear improvements now integrated in the candidate are absent. Do not attribute the full baseline native-iteration share to a remaining candidate bottleneck. The fixed high sampling rate adds about 10% elapsed cost and can perturb cache behavior; use the ranking as qualified hotspot evidence, not exact uninstrumented CPU percentages.

## Memory and validation

The three histograms and guards occupy linker-reserved high-RAM BSS at 0x06043ed0–0x06073f30 (196,704 bytes). BSS ends at 0x060b2d94; engine work ends at 0x060bddcc; the master stack begins at 0x060fbc00. The runtime allocator has 253,488 unused bytes above engine work, and no histogram overlaps an allocator zone. Every histogram guard and the original low-RAM graphics guard passed. No buffer uses the unsafe default 0x002e0000.

Both runs reached all four exact completed checkpoints and matched independent host digests: 300, 360, 600, 1200. Both passed native acceptance, original disc-input checks and source immutability. Cache CCR is 0x01 in both. Final sampler output-compare interrupt enable is clear. The public API leaves FRT.TIER 0x01 after stop, while the never-started control retains 0x81; no dual-CPU support is compiled. Setup takes 2–3 ms per interval and is recorded separately; stop rounds to 0 ms. Benchmark digest computation is outside sampled windows.

## Retained evidence

- `run_profile.py`: complete private source-copy/build/run wrapper.
- `analyze_profile.py`: read-only F5/ELF histogram analysis and checks.
- `fixed_input_frozen.py`: exact frozen multiwindow benchmark, SHA-256 ebc22accc82049e4c0b86c2e355e52b4365f97be9023b735bccaf555ec72167c.
- `profile_report.json`: counts, groups, exact symbol and inline rankings, 100 hottest bins per window, paired timing, hashes, memory and limitations.
- `setup_provenance.json`, `control/`, `sample/`, `source_snapshot/`: exact source hashes, generated source, complete builds, original SDK input verification, native states/screenshots and benchmark reports.
- `sample/build/debug_link_receipt.json`: debug-sidecar command and byte-identity proof.

| Input/result | SHA-256 |
|---|---|
| Sample disc | 73e5e89950b76a939576b4bd2a87009fd29108da00b6046df90cb70270df5ae0 |
| Sample exact executed ELF | 11a83b7b6f4b82865fdc3c849f4c1f613c65abef380264f04cfffeaefdff8810 |
| Sample raw image | f19f9e566be3d8d1a65886210fc79f8ab5539892ddaaa3e1b33bc421a6de4760 |
| Control disc | 9b3380c9a5ffef184d34173d82ef923e8a99a30beb310103005de5382ff089e7 |
| Control exact executed ELF | 80316136dee319c65d9e7bb810ca2439af1b898197263cb2c73fac5f200e96fd |
