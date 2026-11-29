# Recovered R06 CPU profile

The profiling executable replays the 42,000-tick ordinary input tape from reset with R06's scanline slices, fast polls and native blocks enabled. Two small probes count the remaining Rocket68 instruction entries and board fusion callback calls. They do not install an instruction observer, which would disable fusion. The projected scan substitutions only read CPU, ROM and board RAM. The original worktree was not edited.

| Window, completed ticks | Guest instructions still interpreted | Fusion callback calls | Exact candidate-PC matches | Sprite scan inactive entries |
|---|---:|---:|---:|---:|
| 600–1,200 | 4,274,392 | 4,409,299 | 359,612 | 41,014 of 46,200 |
| 40,000–42,000 | 14,778,000 | 15,224,206 | 1,208,297 | 133,168 of 154,000 |

The unchanged inactive scan at `0x315a` executes nine instructions per entry. Rocket68 charges 86 cycles for a taken DBF and 90 for the terminal iteration. A read-only projection that retains more than 90 cycles for interpretation can replace 31,160 and 100,758 complete interior iterations across the two windows. Those are 6.56% and 6.14% of the respective remaining guest instruction counts. The replacement can stop before active entries, validate the exact original bytes at `0x315a..0x3171` and `0x3190..0x3193`, read the actual pointer table at `0x36fe`, and keep an interpreted tail for instruction and bus metadata. Rocket68 writes the numeric fault PC during the successful BTST effective-address calculation. MOVEQ clears its validity but retains the numeric value. The 90-cycle reserve reaches the next original BTST after 66 cycles even when that object is active, so the interpreter restores the numeric latch as well.

The recovered SH-2 LTO assembly uses 37 instructions in the selector's full rejection path, excluding the caller. The low-byte table prototype rejects in nine instructions, including the return. Adding the scan's low byte still allows that path on 85.53% and 86.16% of the remaining guest instructions in the two R06 windows. Collisions must continue to use the exact PC checks. The counts are guest instructions or static host instruction counts as labeled. They do not establish Saturn frame rate.

A separate core candidate remains available. Existing SH-2 assembly calls `check_interrupts` even when IRQ is zero and performs five register/PR saves and restores inside it. The IRQ level is zero for 92.07% and 92.61% of CPU prepare entries in the two windows. An early zero check preserves the helper's current fast-return behavior. The trial assembly was collected with that core check present, but it is independent of the selector and was not chosen for this change.

## Reproduction

From the evidence directory, pass the absolute path to the recovered R06 project as `project`. The two unified patches apply only to temporary copies.

```sh
project=/absolute/path/to/recovered/project
evidence="$PWD"
build="$(mktemp -d)"
patch -s "$project/src/board.c" -o "$build/board.c" < board.instrumentation.diff
patch -s "$project/src/core/src/m68k/m68k.c" -o "$build/m68k.c" < m68k.instrumentation.diff
cc -std=c11 -O2 -g -Wall -Wextra \
  -DCN_SLICE_EXEC=1 -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 \
  -I "$project/src" -I "$project/src/core/src/m68k" \
  "$evidence/driver.c" "$build/board.c" "$build/m68k.c" \
  "$project"/src/core/src/m68k/ops_*.c -o "$build/driver"
rom="$project/data/regions/maincpu.bin"
tape="$project/evidence/r06/phases/campaign_round3_pads.bin"
"$build/driver" "$rom" "$tape" 600 1200 1 > "$build/profile_600_1200.tsv"
"$build/driver" "$rom" "$tape" 40000 42000 1 > "$build/profile_40000_42000.tsv"
cc -std=c11 -O2 -I "$project/src" "$evidence/cycle_probe.c" \
  "$project/src/board.c" "$project"/src/core/src/m68k/*.c -o "$build/cycle_probe"
"$build/cycle_probe" "$rom" > "$build/cycle_probe.tsv"
```

The raw PC/opcode tables, instruction-by-instruction cycle probe, source hashes and selector assembly excerpts are kept with this report. The `seconds` field records an instrumented host run and varies with machine load.

The SH-2 excerpts come from the recovered SDK’s production link command in the native build receipt, rerun with `-save-temps=obj` and a temporary output path. The trial recompiled only the two copied translation units using the original compile commands and the preserved `sh2_trial_*.diff` patches before relinking.
