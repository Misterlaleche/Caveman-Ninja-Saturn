# Bounded Palette Copy Plan

> Implement inline under the existing root authorization using the established TDD and verification workflow.

**Spec:** `evidence/r15/palette-copy/DESIGN.md`

**Goal:** Reduce the measured transition-only WRAM-to-palette loop cost while preserving every guest and renderer-invalidation boundary.

**Base:** `7a3c86b`, isolated branch `perf/r15-palette-copy`.

## Global constraints

- Production ownership: new `native_palette_copy.inc`, narrow board wiring and generated dispatch bitmap only.
- Existing native blocks own the path; no core/video/asset/clock/RTS ownership changes.
- Exactly eight ordered byte writes and original per-byte palette notifications.
- Root owns private native timing, integration and the original cadence release gate. No BIN/CUE delivery.

### Task 1: Independent activity RED and bounded implementation

**Files:** `tests/test_native_palette_copy.c`, production files above, evidence.

**Interface:** one exact 0x59a entry, complete six-byte WRAM/eight-byte palette extent, residual budget > 96; private iteration activity.

- [x] Record complete-state RED against frozen R14 with zero required activity.
- [x] Implement the approved signature, live guards, one-iteration transaction, exact DBF boundary and bitmap wiring.
- [x] Pass budgets/debts, generation/epoch wrap, aliases/edges, flags/count wrap, observers/IRQs, signatures and runtime/build gates.
- [x] Obtain independent source-bound static review and freeze production.

### Task 2: Route, emitted costs and native decision

**Files:** Evidence only; root owns native benchmark.

**Interface:** frozen Task1 source.

- [x] Compare all 1,200 canonical events, usage and 21 full snapshots; count actual native activity.
- [x] Pass affected palette-board and dispatch tests.
- [x] Audit exact SH-2 code size, frame, selector saves and counter retention.
- [ ] Record root's identical full-audio A/B after the frozen candidate commit; root owns the combined measurement and integration decision.

## Freeze ruling

Root requested a frozen commit after the existing correctness, replay and emitted-size gates, before the combined native A/B. The candidate is committed with timing explicitly pending; no additional broad suite is required.
