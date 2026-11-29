# Caveman Ninja native-loop implementation plan

> **For agentic workers:** Use superpowers:executing-plans for the parent
> implementation; independent agents prepare Ghidra analysis, profile evidence
> and the isolated native baseline. Review the final change independently.

**Goal:** Execute three frequent original-ROM loops as bounded native C operations.

**Architecture:** Board-owned, signature-checked interior iteration fusion;
unchanged generic Rocket68 interpreter for all other instructions and final
iterations. Reuse existing scanline scheduling and poll optimizations.

**Tech Stack:** C11, Python3, Jo Engine2026.3, SH-2 GCC8.2, Ghidra12.2, Mednafen1.32.1.

**Spec:** `docs/superpowers/specs/2026-11-28-cninja-native-r03-design.md`

## Global constraints

320x240 NTSC. Preserve original game states and all guest cycles. No ROM patches,
state loads or emulated-memory edits in native acceptance. No shared SDK edits.

## Review focus

- Scanline debt and partial instruction entry must match the interpreter.
- Signedness, partial-register writes and 2-byte longword alignment must match.
- Invalid signatures, observers and pending IRQ/trace must fall back.
- Out-of-range pointers and loop counters must not create host memory access.
- Native counters must demonstrate actual use; host timing is not target speed.

## Task 1: Bounded native loops

Files: `src/board.c`, `src/board.h`, `tests/test_native_blocks.c`, `Makefile`.
Interface: `board_set_native_blocks(int enabled)`,
`board_native_iterations[CN_NATIVE_BLOCK_COUNT]`; `CN_NATIVE_BLOCKS` defaults off.

- [x] Write hand-derived and whole-state differential tests and run against a
  disabled stub, expecting the accelerated-use assertion to fail.
- [x] Implement signatures, conservative guards, bounded writes and counts.
- [x] Run all 0..752 cycle budgets, CCRs, counters, pointer boundaries and guards.
- [x] Run `make test test-fast test-native` and full-ROM base/native replay.
- [x] Include the profile-driven adjacent-object pass in `src/native_sort.inc`
  with independent real-interpreter tests in `tests/test_native_sort.c`.

## Task 2: Target integration and measurement

Files: `tools/build_saturn.py`, `tools/native_state.py`, `tools/host_runner.c`,
`evidence/r03`, `STATUS.md`, `README.md`.

- [x] Add `--native-blocks`; preserve old build behavior when absent.
- [x] Compare 1200-update deterministic traces with base and existing polls.
- [x] Build, verify ELF/disc and cold-run target image with the same native
  harness. Require requested ticks, 320x240 and zero reported resource losses.
- [x] Compare emulated-clock windows and identify sampled-frame limitations.
- [x] Use a separate fixed-input diagnostic overlay to record exact completed
  ticks 600/1200 for a deterministic A/B cost comparison. Retail input remains
  unchanged; disclose diagnostic input injection and checkpoint overhead.
- [x] Independently review and fix concrete findings.
- [x] Prepare full source and selected evidence with clearly named new BIN/CUE.
  The release packager requires accepted measurements, rechecks source/artifact
  identity and validates every archive member. The final delivery link records
  successful release export.
