# R15 native dispatch and callback eligibility

This is an intermediate performance improvement. The original-speed goal is
**not met**, and no new BIN/CUE deliverable is authorized by this result.

## Change and reason

R13A's SH-2 sampling attributed 10.317% of its gameplay samples to native
dispatch/eligibility, including 5.990% in `board_fuse_step` and 2.897% in
`execution_is_unobserved`. Those older percentages motivated investigation;
they are not claimed as the exact cost of the R14 baseline.

The R14 selector entered native helpers for many ordinary PCs. A generated
two-level bitmap now rejects any PC outside the 801 real resumable entry
points. Its 47 populated pages, zero page, index and masks total 1,905 bytes.
`tools/native/generate_dispatch.py` reads the actual source selectors, ignores
nested guest-target switches, preserves the three compile-time native gates,
and checks the generated file with `--check`. This filter grants permission to
try the existing dispatcher. Runtime toggles, dispatch priority, ROM signatures
and operand/state guards retain their authority.

Callback identity is reused only while `board_execute_cycles` owns a trusted
slice. Trust is cleared on entry, established by the original exact callback
predicate, and restored on every return. Guest model, SR, IRQ, NMI, STOP,
pending trace, operand-program and fault-word state remain live checks. User
callbacks take the existing recovery path. No public core interface or guest
state layout changed.

## RED and semantic evidence

The new compiler-instrumented test first ran on unmodified R14 source. All
state comparisons matched, but nine unsupported PCs still called 1–5 family
helpers and a trusted slice repeated its full callback guard. These are the
10 expected activity failures in `red.log`. The same 5,274 checks pass after
the change in `green.log`.

The focused test covers complete CPU/board/device state, cycle debt and
budgets, native and interpreted execution, caller callback replacement between
slices, nested observer execution, IRQ unmasking, trace and STOP changes that
land immediately on a native entry, and the fallback route without slices.

The existing native/slice suites pass 651,459 additional checks. Their logs
and exact compile commands are retained here. The original aggregate
`make test-r09` command stops at the historical missing
`evidence/r09/native_routines/translation.json`; that fixture was left alone.
The affected C suites were then compiled and run directly with all four
production native/slice flags. No failures from those C runs are omitted.

The table test exhausts all PCs below `0x47000` and high aliases for all eight
native build-gate combinations. It also checks generator drift and exclusion
of nested switch cases.

Canonical native-on play-v1 matches the independent observed interpreter:
all 1,200 event rows, usage, and 21 snapshots are identical after excluding
only instruction-observer accounting. Checkpoint digests are:

| Completed update | Digest |
| --- | --- |
| 300 | `8dbd1df5` |
| 360 | `9c541f1d` |
| 600 | `f04ead09` |
| 1200 | `5f56553d` |

## Execution counts and emitted SH-2

Compiler probes retain native execution and do not install guest observers.
They measure the gameplay window `600 <= board.ticks < 1200`; these are call
counts, not a console-speed estimate.

| Call site | R14 | Candidate |
| --- | ---: | ---: |
| `board_fuse_step` | 1,167,026 | 1,167,026 |
| `fuse_native_functions` | 847,443 | 51,437 |
| `fuse_native_bodies` | 152,374 | 45,711 |
| `native_objects_entry` | 1,022,390 | 174,872 |
| Full `execution_is_unobserved` callback guard | 623,021 | 0 |
| Slice callback trust predicate | 164,400 | 164,400 |

The exact final benchmark LTO link was repeated with assembly sidecars and
produced a byte-identical ELF (`assembly-identity.json`). The selector still
saves only R8 and PR, as the baseline did. The new rejection occurs before
the broad native-family routing. Full function assembly is retained for both
versions; no SH-2 instruction-count estimate is substituted for timing.

## Native full-audio measurement

Root ran the same fixed-input native benchmark against frozen R14 and this
isolated candidate. These rates count completed game updates using the
emulated clock, with original graphics/music/effects. All four native digests
and the benchmark checks passed. This is not a physical-hardware result.

| Window | R14 elapsed ms | Candidate elapsed ms | R14 updates/s | Candidate updates/s |
| --- | ---: | ---: | ---: | ---: |
| Title, 300–360 | 3,420 | 3,403 | 17.5439 | 17.6315 |
| Transition, 360–600 | 42,912 | 41,190 | 5.5928 | 5.8267 |
| Gameplay, 600–1200 | 90,815 | 86,677 | 6.6068 | 6.9223 |

Gameplay logic mean fell from 126.453 to 119.312 ms/update. Video mean changed
from 20.410 to 20.693 ms/update. Total gameplay update rate improved about
4.77%, leaving a large gap to the original `375000/6439` updates/s.
`validation.json` binds these measurements to the exact source and ELF hashes.

## Focused reproduction

The original program must already be available through the ignored
`data/regions/maincpu.bin` alias. No original assets are included in this change.

```sh
python3 tools/native/generate_dispatch.py --check
python3 -m unittest discover -s tests -p test_native_dispatch_table.py -v
cc -std=c11 -O2 -Wall -Wextra -Werror -finstrument-functions \
  -DCN_NATIVE_ROUTINES=1 -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 \
  -DCN_SLICE_EXEC=1 -I src tests/test_native_dispatch.c \
  src/core/src/m68k/*.c -o /tmp/cninja_native_dispatch
/tmp/cninja_native_dispatch
```

The focused C test includes `board.c` to observe private functions, so it must
not also link a separate board object. The standard native C suites use their
existing include/link arrangements, recorded in `regression-results.json`.
