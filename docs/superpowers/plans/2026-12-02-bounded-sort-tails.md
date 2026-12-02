# Bounded Sort Tails Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** Retire the measured partial adjacent-ordering comparisons in a compact native executor while preserving every original budget and state boundary.

**Architecture:** Keep the existing bulk sort first, then offer a blocks-gated executor at its 30 real resume PCs. Use proved semantic phases with exact single-instruction tails and return before the next bulk entry. Preserve the generated interpreter path for any unproved operand or observation state.

**Tech Stack:** C11, frozen symbol-renamed R14 68000 oracle, host differential fixtures, exact SH-2 GCC8.2 LTO, Mednafen full-audio benchmark owned by root.

**Spec:** `evidence/r15/sort-tail/DESIGN.md`

## Global Constraints

- Base `7ac876d`; isolated branch `perf/r15-sort-tail`.
- Production edits only `src/native_sort.inc` and the narrow `src/board.c` hook.
- `CN_NATIVE_BLOCKS` and `native_blocks_enabled` own the new path; routines/kernels toggles keep their existing independent meaning.
- No guest-cycle, IRQ, scanline, algorithm, stack or asset changes.
- Stop before the back edge enters `0x25d24`; retain old native priority and counters.
- Full-audio native timing decides adoption; no BIN/CUE delivery.

## Review Focus

- Adjacent/list/key aliases retain byte-store and subsequent read order.
- Partial exits expose exact register lanes, X/N/Z/C/V and numeric fault-PC latch.
- Every last-instruction overshoot and prior signed cycle debt matches the frozen core.
- Blocks-off tests retain generated-routine activity; alternate compile gates admit only true instruction starts.
- A guard rejection after successful progress publishes exactly that prefix and leaves the rejected operation untouched.

---

### Task 1: Frozen-oracle activity RED and partial executor

**Files:** Create `tests/test_native_sort_resume.c`; modify `src/native_sort.inc`, `src/board.c`; record evidence under `evidence/r15/sort-tail/`.

**Interfaces:** `native_sort_tail_entry(u32 pc)` returns exact-entry membership; `fuse_native_sort_tail(void)` returns whether any instruction retired; private `native_sort_tail_instructions` counts only this executor's work.

- [x] Write fixture using real code, original resume PCs and separately linked `oracle_m68k_execute`/`oracle_m68k_step_ex`; compare complete state and require activity at every admitted resume.
- [x] Run on the unchanged production baseline; retain zero-activity RED with matching states.
- [x] Implement the spec's eligibility, exact one-instruction state transitions and grouped phases in `native_sort.inc`; add the narrow hook after original native priorities.
- [x] Run all budgets0–752, branch/flag/lane cases, aliases, signature/observer/IRQ rejection, successful-prefix fallback and runtime/build-gate assertions; require zero state mismatch and explicit activity.
- [x] Run affected legacy sort/tail and generated-routine tests; resolve only concrete failures.
- [x] Commit the implementation and focused evidence after independent review.

### Task 2: Canonical route, emitted cost and native decision

**Files:** Evidence only under `evidence/r15/sort-tail/` and private `host_tools/r15-sort-tail/`.

**Interfaces:** Consume the frozen Task1 revision; root owns integrated benchmark and adoption.

- [x] Run native-on play-v1 from reset; compare all1,200 event rows, usage and21 snapshots with the independent observed oracle.
- [x] Count actual new-tail retirements and verify the pre-existing bulk-sort iteration counter remains30,647 in gameplay600–1200 on the unchanged input route.
- [x] Inspect exact final SH-2 link for helper size, frame, selector saves and ROM/RAM boundary behavior; preserve source/ELF hashes.
- [x] Hand frozen revision to root for identical full-audio timing against the adopted baseline; record the result without inferring speed from host counts.

## Outcome

All focused gates and the private native comparison passed. The isolated gameplay improvement is 0.716% elapsed time; root integration remains a separate decision. The 60-byte helper frame remains a measured limitation. No cadence-complete or delivery claim is made.
