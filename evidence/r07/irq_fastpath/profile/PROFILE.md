# R07 interrupt preparation profile

The benchmark’s ordinary `play-v1` input schedule spends 91.32% of interpreter prepare calls with IRQ level zero. Two windows of the original campaign tape show a similar distribution. Probes count entries without installing CPU observers or disabling R07’s accelerators.

| Input and completed ticks | Prepare calls | IRQ zero | Nonzero, masked | Taken |
|---|---:|---:|---:|---:|
| Play-v1, 600–1,200 | 3,907,517 | 3,568,246 | 336,871 | 2,400 |
| Campaign, 600–1,200 | 3,996,352 | 3,657,032 | 336,920 | 2,400 |
| Campaign, 40,000–42,000 | 13,878,176 | 12,785,840 | 1,085,338 | 6,998 |

Apply only the two clauses in `m68k_irq_zero.diff`. The guard takes the existing pure early-return condition before entering the out-of-line helper. The helper still handles every nonzero level, including the latched level-7 edge. The guard is after resetting fault and exception guards and before trace sampling and the instruction observer. STOP retains its four-cycle idle cost or 44-cycle wake-up. Eligible IRQs retain FC, acknowledge, exception, SR updates and line clearing in their existing sequence.

The SDK emitted the following instruction counts for the sliced, unstopped path. The span begins just after the native selector declines an entry and ends before the instruction observer setup. It includes fault resets, the IRQ check and SH-2 delay slots.

| Compiled SH-2 path | IRQ zero | Nonzero, masked |
|---|---:|---:|
| R07 baseline | 38 | 48 |
| Zero-only prototype | 18 | 54 |
| Deferred inline-mask prototype | 19 | 27 |

The baseline helper alone costs 17 emitted instructions for IRQ zero, including five register/PR save and restore pairs. It costs 27 for a masked nonzero level. The zero-only prototype still recompiles the nonzero branch layout. Its weighted reduction from the measured play-v1 profile is about 17.75 instructions per prepare across the two non-taken cases. The inline mask trial adds one instruction to the dominant zero case and removes 27 from the masked path relative to zero-only. The corresponding weighted incremental reduction is about 1.41 instructions per prepare. These are static instruction counts from emitted assembly before linker relaxation. A matched Saturn emulator run is needed to measure time or cadence.

A useful independent test compiles the original and modified cores with the same harness. Compare resulting CPU, RAM, event order and cycle counts over all levels and SR masks, with and without a latched NMI, STOP, trace, exception checking and acknowledge callbacks. Include IRQ zero with a stale latched NMI, level 7 with the latch clear or set, both masked and eligible levels 1–6, and an IRQ raised by the instruction observer for the next boundary. The helper must continue sampling the serviced level before callbacks that can alter the asserted line or acknowledge behavior.

## Residual instruction concentrations

The three opcode PCs in the already-accelerated poll at `0x1148` account for 415,857 interpreted instructions in play-v1 and 1,155,714 late in the campaign. Sort suffix `0x25d6c..0x25d74` contributes 158,705 and 524,585. The original unaccelerated branches at `0x11e44` and `0x3366c` still get 19,540 and 18,600 checks in play-v1, then 75,640 and 62,000 in the round-3 interval. The generic extension fetch helper is another broad future target. It receives 3,970,950 play-v1 calls and 13,753,837 late, all even and within the original ROM under the tested settings. Its public-hook, non-ROM and fault semantics constrain any fast route. The ISR guard has much smaller scope.

## Reproduction

`profiling_summary.json` records the source hashes, exact R07 tree and raw tables. Capture the baseline board and core from the recorded commit into an evidence directory, apply `m68k_profile.diff` to a temporary copy, and build the instrumented host replay.

```sh
project=/absolute/path/to/r07-work
evidence="$PWD"
build="$(mktemp -d)"
git -C "$project" show bedc3c7e21856e8b3f6f6d43becad36cde574381:src/board.c > "$build/board.c"
git -C "$project" show bedc3c7e21856e8b3f6f6d43becad36cde574381:src/core/src/m68k/m68k.c > "$build/m68k_baseline.c"
patch -s "$build/m68k_baseline.c" -o "$build/m68k.c" < m68k_profile.diff
cc -std=c11 -O2 -Wall -Wextra -Werror \
  -DCN_SLICE_EXEC=1 -DCN_FAST_POLLS=1 -DCN_NATIVE_BLOCKS=1 \
  -I "$project/src" -I "$project/src/core/src/m68k" \
  "$evidence/profile_driver.c" "$build/m68k.c" "$build/board.c" \
  "$project"/src/core/src/m68k/ops_*.c -o "$build/profile"
rom="$project/data/regions/maincpu.bin"
tape="$project/evidence/r06/phases/campaign_round3_pads.bin"
"$build/profile" "$rom" play-v1 600 1200 > "$build/play-v1_600_1200.tsv"
"$build/profile" "$rom" "$tape" 600 1200 > "$build/campaign_600_1200.tsv"
"$build/profile" "$rom" "$tape" 40000 42000 > "$build/campaign_40000_42000.tsv"
```

`relink.py` reads the preserved `bench-r07-scan/build/build_receipt.json`. It uses the exact original baseline SH-2 link and compile commands, replacing the temporary paths, with `-save-temps=obj` to retain the assembly. The board and core inputs in that native benchmark match the R07 tree. The zero-only trial recompiles its single copied translation unit and reuses the other linked objects. The baseline and trial assembly excerpts show both stop and non-stop branches as well as the IRQ helper.
