# Task 3 review

**Spec compliance — Needs fixes.** Both sprite packet loops satisfy the implementation requirements on inspection. The required differential coverage of exact cycle-budget boundaries is incomplete.

**Quality — Needs fixes.** One Important test finding. No Critical or Minor findings.

## Important — the cycle sweep visits only 58 effective budgets

At `tests/test_native_sprite.c:124`, each case starts with minus its debt. The interpreter adds the requested budget (`src/core/src/m68k/m68k.c:1801`). At `tests/test_native_sprite.c:169`, debt equals the requested budget modulo 19. The 1,101 nominal budgets from 0 through 1,100 therefore exercise only 0, 19, 38, …, 1,083 for each variant. The call also passes an expected-fusion value of −1, disabling the assertion at `tests/test_native_sprite.c:143`. A regression that moves admission by one cycle can pass this sweep.

The single-interior-iteration thresholds follow from `src/native_sprite.inc:49` and `src/native_sprite.inc:54`. With one interior iteration available (D0.W = 1), the current strict inequality gives these counter expectations.

| Entry and first descriptor | Interior charge | Reserve | Last rejected effective budget | First accepted effective budget |
|---|---:|---:|---:|---:|
| Normal, default attribute | 272 | 290 | 562 | 563 |
| Normal, override | 286 | 290 | 576 | 577 |
| Flipped, default attribute | 300 | 318 | 618 | 619 |
| Flipped, override | 314 | 318 | 632 | 633 |

Exercise every effective cut from 0 through 1,100, with debt varied independently or added back to the requested budget. Assert zero/one native iterations on the two adjacent cuts in each row and compare CPU, Board and device state at both cuts. Refresh the fixture oracle and the test-source binding after changing the fixture. The production fingerprints and campaign evidence remain applicable if only the fixture changes.

## Implementation and evidence checked

- The original entry/exit signatures at `src/native_sprite.inc:25` and the opt-in, unobserved entry dispatch at `src/board.c:251` restrict the replacement to the two requested routines. Even absolute address checks and the space reserved for a second record at `src/native_sprite.inc:41` keep all accelerated reads and writes in their intended regions.
- The count guard at `src/native_sprite.inc:47` retains the terminal DBF iteration. The 290/318-cycle reserves cover the worst next attribute branch plus the four extra terminal DBF cycles. The instruction interpreter reconstructs CCR, access and instruction metadata before the slice ends. The three word writes at `src/native_sprite.inc:61` preserve the fourth word. The D0/D1 assignments preserve unaffected register lanes.
- The two appended IDs at `src/board.h:41` leave existing counter IDs stable and bring the array to seven entries. The four-file patch preserves the ROM and Board/M68kCpu layouts. It contains no edits to display dimensions, audio or SDK code.
- The current four file hashes, five report hashes and two input tape hashes match `evidence/r06/phases/implementation_identity.json`. The R05 oracle board-source hashes also match commit `031ddb488b03074e54d605021ba081696216123e`. The fixture records 8,190 comparisons, 3,151 exercising native execution. The two independent fixture streams agree across 444,291,120 bytes. The three streams for the 42,000-tick ordinary-input route agree across 2,278,248,000 bytes. The separate 23,000-tick branch also matches. These results describe the current fixture, including the effective-budget gap above.
- The source-bound host renderer reports 312,362 normal and 115,063 flipped native iterations, four matching snapshots and zero reported resource, capacity, stale-view, command-drop or VRAM errors across 42,000 built frames.

## Cannot verify in this review

The review covers the specified four files and existing host evidence. The SH-2 build and telemetry reader, native moving/frozen display harnesses, hardware timing and release acceptance are separate integration work. No full suite or emulator session was repeated. The only separately consulted CPU implementation lines addressed callback eligibility, exception-state serialization and the cycle-debt calculation.
