# R07: fast path for IRQ level zero

This checkpoint builds on public R07 commit
`bedc3c7e21856e8b3f6f6d43becad36cde574381`. The only changed application source
is `src/core/src/m68k/m68k.c`: each instruction boundary avoids calling the
IRQ helper when the asserted level is zero. The helper already returned
without side effects in that case. Nonzero IRQ service is unchanged.

See [the current status](../../../docs/STATUS_R07.md) for measured results and
scope. [native_comparison.json](native_comparison.json) distinguishes the
incremental 3.73% logic-time reduction from the 10.15% cumulative reduction
against original R06. The sample covers one fixed play-v1 run per build,
ticks 600–1200, using the emulated Saturn clock. It is not a campaign-wide
performance or physical-hardware acceptance result.

## Independent checks

`tests/test_irq_execution.c` uses a small artificial ROM and real core
execution. Literal assertions check IRQ acceptance, 44/4-cycle boundaries,
stack frames, vectors, NMI edges, STOP/RTE, callbacks, traces, address faults,
both 68000/68010 models and carried cycle debt. Its `--emit` stream contains
the CPU prefix through `cycles_remaining` with process-specific memory and
jump-buffer fields normalized, all 8 KiB of fixture memory, and ordered
callback events at 5,205 checkpoints.

The identical fixture compiled separately against the immutable reference and
the candidate passes 49,347 assertions per executable. Both emit 44,846,172
bytes with SHA-256 `3f6528407d41d4097700b961c596347f11995dd1ab14345d756a8cfe9597cf46`.
The fixture also rejects a deliberately wrong guard that suppresses asserted
interrupts. That negative control ran before the actual production change.

Use a clean checkout of the exact public reference commit for `--baseline`:

```sh
make test test-fast test-native test-r04 test-r05 test-r06 test-r07
python3 evidence/r07/irq_fastpath/verify_irq.py \
  --baseline /path/to/clean-r07-bedc3c7 \
  --candidate "$PWD" --out /path/to/output/irq --mutation-check
```

The verifier automatically authenticates the reference `m68k.c`; its report
records the other compiled core/header hashes. All eight input hashes per
side were independently checked against their Git trees for this run. Do not
substitute a locally edited baseline tree. The negative control's retained
diagnostic was also checked to identify the intended first asserted-IRQ
failure. [review.md](review.md) records these two future verifier-hardening
items and the deliberately preserved pre-existing level-7 callback behavior.

## Files

| Path | Purpose |
|---|---|
| `profile/` | Baseline instruction distribution, paired SH-2 assembly and reproduction. Wider IRQ predicate prototypes are explicitly deferred. |
| `before_equivalence.json` | Fixture comparison before modifying production source. |
| `irq_equivalence.json`, `negative_control.log` | Final independent IRQ comparison and failing mutation diagnostic. |
| `round3_equivalence.json`, `branch08_equivalence.json` | Fresh full-state comparisons for the retained 42,000/23,000-tick input tapes. |
| `source_checks.json`, `all_suite.log` | Source identities and fresh suite results, including the optional Ghidra skip. |
| `native_comparison.json` | Matched build inputs, exact timing deltas and sampled counters. |
| `native/` | Original candidate build receipt, instrumented-source identity, commands, native and benchmark reports. |
| `native_archive.json` | Identity of the separately preserved private native artifact archive. |

Reproduce the ordinary tapes using `evidence/r06/phases/verify_tape.py` and
the independent R05 checkout as in the [previous checkpoint](../object_scan/README.md).
Run the native benchmark with the same command and dependencies documented
there, changing only the candidate source/output paths. Keep `--revision R06`
for the matched diagnostic comparison. Expected exact native state digests
remain `f04ead09` and `5f56553d` at ticks 600 and 1200.

The original absolute paths in receipts identify the measurement workspace.
Private BIN/CUE images, ELF/RAW/MAP and exact states are preserved separately.
The new private archive stores only the new candidate and compact baseline
reports; the prior archive retains the reference images and states.

[Restore the original implementation commits](../../../docs/history/R07_IRQ_RESTORE.md).
