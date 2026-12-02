# Shared fallback layout after rejected control-runner timing

Root rejected the standalone hot-control candidate. On the identical
full-audio native benchmark, its title/transition/gameplay windows took
2,503/36,989/75,529 ms versus the integrated baseline's
2,462/34,697/74,468 ms. All digests and correctness checks passed. These
measurements motivated an emitted-code investigation, not adoption.

The exact final LTO assembly contained four copies of hot eligibility,
instruction fetch and classification in `board_fuse_step`. Separate
`return existing_native() || fuse_native_hot_control()` exits prevented a
single shared tail. The selector grew from the baseline's 644 bytes to
1,428 bytes and saved R9 on every entry, in addition to the original R8/PR.
The known average control burst is only 1.934 instructions; neither this
observation nor the duplicate work by itself attributes the measured timing
regression to a single cause.

This change sends bitmap misses and the same native-family declines to one
`hot_fallback` label. Every successful native return, original family order,
special poll route and declined-family behavior is retained. The checked
instruction runner and all its guards, state writes and cycles are unchanged.

## Structural RED/GREEN

`tests/check_native_hot_selector_shape.py` reads the final ELF's actual
function size and its matching final LTO assembly. The fixed-SDK stage gate
requires a selector no larger than 1,024 bytes and the original unconditional
entry save set `[R8, PR]`.

Before the change, the rejected benchmark ELF failed both assertions:
1,428 bytes and `[R8, R9, PR]` (`red.log`). After the change, the exact final
probe link yields **944 bytes and `[R8, PR]`** (`green.log`). This is a
structural code-cost improvement, not a speed measurement.

The probe substitutes only the new `board_fuse_step` body into a private copy
of the rejected benchmark's integrated board source. It recompiles only that
object with the exact receipt flags and retains every other linked object.
There is no compiler flag experiment or modification of the frozen reference.
`final-link-commands.json`, both selector assembly extracts and
`validation.json` retain the exact source, command and artifact identities.

## Semantic gates

The separately linked frozen R14 oracle still passes all 85,181 complete
CPU/board/device-state cases, including old-native priority and decline
handoffs. The dispatch/trust suite passes 5,274 checks. Canonical play-v1
matches all 1,200 event rows, usage and 21 full snapshots after excluding only
observer accounting. Instruction semantics did not change, so unrelated
native family suites were not repeated.

The second full-audio native A/B is pending. Root must use it to decide whether
this layout is adoptable. The original-speed goal remains unmet; no BIN/CUE
delivery follows from the structural or host results.
