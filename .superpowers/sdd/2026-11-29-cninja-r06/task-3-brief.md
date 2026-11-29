### Task 3: Original sprite packet routines and later phase coverage

**Files:** Create `src/native_sprite.inc`, `tests/test_native_sprite.c`; modify only native include/prepare/dispatch/reset sites in `src/board.c` and append counterIDs in `src/board.h`. Evidence/harnesses under `evidence/r06/phases`.
**Interface:** Guarded internal prepare/fuse helpers for PC3294/32f0; exact272/286/300/314-cycle normal/override paths with the final original iteration retained. Append telemetry, do not change Board/M68kCpu layouts.

- [x] Freeze42k input tape, prove original round3 transition and renderer bounds; retain alternative08 route separately.
- [ ] Record red differential tests for actual acceleration, full state/metadata, count/budget boundaries, overrides, coordinates, source/destination ends, aliases and rejection guards.
- [ ] Implement both original packet loops and compare with the separate genericR05 executable.
- [ ] Repeat full42k state and renderer checks on the final candidate; prepare native phase3 moving and frozen-render diagnostics with scope/bindings.

