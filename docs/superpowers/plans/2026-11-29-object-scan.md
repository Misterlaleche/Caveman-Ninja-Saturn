# R07 Object Scan Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** Reduce interpreter overhead without changing completed CPU, board or device states.
**Architecture:** Add one bounded board-native scan and a conservative dispatch prefilter; keep generic execution as the independent oracle.
**Tech Stack:** C11, Python3, GCC SH-2 8.2/Jo Engine2026.3, Mednafen1.32.1.
**Spec:** docs/superpowers/specs/2026-11-29-object-scan-design.md

## Global Constraints
- 320 x 240 NTSC, Jo Engine 2026.3, no RAM expansion requirement.
- Exact public R06 base ea0f98120016080a019f9383ae3a76be61432c84; ROM/audio remain external ignored inputs.
- Preserve original cycles and all observable CPU/board/device effects; native timings use emulated Saturn time.

## Review Focus
- Odd byte addresses and both byte lanes must read the same bytes as the original bus.
- D4 high word, zero/65535 low counters, terminal DBF and carried cycle debt.
- Stop before active, outside-RAM, aliased or boundary object/list addresses.
- Observation, pending IRQ/NMI/trace and modified ROM must retain generic behavior.
- Exact ELF counter extents must reject unknown sizes and avoid adjacent memory.

### Task 1: Scan acceleration with measured equivalence
**Files:** create src/native_object_scan.inc, tests/test_native_object_scan.c; modify src/board.c, src/board.h, Makefile, tools/native_state.py, tests/test_native_counters.py.
**Interfaces:** board_execute_cycles and existing native toggles remain unchanged; append CN_NATIVE_OBJECT_SCAN and native report field object_scan.
- [x] Write differential fixture with exact original inactive-loop bytes, full CPU/Board/BoardDevices comparison, callback counts, cycle/debt sweeps, active interruptions, pointer/list boundaries and all signature byte mutations.
- [x] Run before implementation; require a valid inactive case to fail because zero native iterations execute. Add an eight-counter parser case; require rejection before implementation.
- [x] Implement native scan with 86 cycles per skipped iteration, strictly more than 90 cycles left, exact signatures and ordinary RAM byte reads. Add 256-byte low-PC prefilter before unchanged exact dispatch and all existing safety guards.
- [x] Run new fixtures, existing C tests and Python counter diagnostics. Restore independent R05 source from the public history bundle and compare 42,000/23,000 ordinary-input tapes with streaming state hashes.
- [x] Build native candidate with identical R06 instrumentation and compare tick600..1200 timing and state digests against immutable R06. Keep feature only if native timing improves with clean counters.
- [x] Commit source, tests and concise evidence. Attempt full suite, report unavailable external historical dependencies explicitly; no invented full-suite pass.

### Task 2: Review and preserve the result
**Files:** docs/STATUS_R07.md; evidence/r07/object_scan/*.json and concise logs; update README links only if the checkpoint is verified.
- [x] Record implementation hashes, exact benchmark builds/state hashes, measured deltas and remaining acceptance limits.
- [x] Obtain fresh independent whole-change review, resolve important findings with focused regression checks.
- [x] Commit and preserve code/evidence on a GitHub development branch based on the known R06 parent; keep private media out of public Git.
