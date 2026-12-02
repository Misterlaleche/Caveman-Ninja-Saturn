# Sprite driver wrapper implementation plan

> **For agentic workers:** Use superpowers:executing-plans for this isolated task. Steps use checkbox syntax.

**Goal:** Replace only the ten profiled sprite-driver stack/call/return instructions with exact guarded native operations, and retain the change only if native Saturn gameplay timing improves.

**Architecture:** Add one small ROM-signature-validated kernel beside the existing native kernels. Each invocation retires one real guest instruction, updates the actual guest stack and CPU metadata, and returns to the outer scheduler. Existing callee bodies remain unchanged. A dedicated counter reports only the replaced wrapper instructions.

**Tech stack:** C11, original MC68000 interpreter oracle, GCC host tests and Jo Engine 2026.3 SH-2 build.

**Spec:** Parent task of 2026-12-02: isolated branch `perf/r14-sprite-driver` at `15b189c`; exact sites `3172`, `3176`, `317a`, `3180`, `3186`, `318c`, `313c`, `3268`, `32ee`, `3380`; real guest stack; no callee/ROM/graphics/audio changes; complete-state and ordinary play-v1 parity; native gameplay A/B gate before adoption.

## Global constraints

- `0x3172`: MOVEM.L D4/A3,-(A7); `0x318c`: MOVEM.L (A7)+,D4/A3.
- JSR sites/targets/returns: `3176/3118/317a`, `317a/3350/317e`, `3180/3206/3184`, `3186/326a/318a`.
- RTS sites/expected stack return values: `313c/317a`, `3380/317e`, `3268/3184`, `32ee/318a`.
- Require the existing trusted-kernel guards and signature bytes. Reject odd/out-of-range work-RAM stack accesses and unexpected RTS targets before mutation.
- Preserve registers, CCR, actual stack contents, cycle debt and fault metadata. Do not count callee body work as wrapper work.

## Review focus

- End-of-slice execution with one remaining cycle must retire exactly one whole original instruction.
- Rejected stack ranges, odd addresses and unexpected return targets must have no partial native mutation.
- Callee/object aliases of the saved stack must remain observable through real guest RAM.
- IRQ/trace/callback observers must receive the original interpreter behavior.
- Every modified signature byte must disable the replacement.

## Task 1: Exact guarded wrapper operations

**Files:** create `src/native_sprite_driver.inc` and `tests/test_native_sprite_driver.c`; modify `src/board.c` selector/reset/include and `src/board.h` dedicated counter declaration; add a focused Makefile target.

**Interfaces:** `prepare_native_sprite_driver(void)`, `fuse_native_sprite_driver(void)` returning nonzero only after one retired wrapper instruction; `board_native_sprite_driver_instructions` counts those instructions.

- [x] Establish baseline: direct native-routines C gate passed 84,912 cases; `make test-r09` has a missing pre-existing translation manifest.
- [x] Write the complete-state differential harness; demonstrate RED on native activity while interpreter state comparison passes.
- [x] Implement the ten signature-checked cases with the real stack and exact per-instruction costs/metadata.
- [x] Verify all budgets 0–752 at every entry; stack edges/aliases; return targets; callback/IRQ guards; signature rejection; disabled modes.
- [x] Compare ordinary play-v1 state after every frame and key snapshots, and report actual eliminated wrapper instruction counts.
- [x] Run repository test command and affected focused gates; report any existing failures explicitly.
- [ ] Request independent review and root native A/B measurement; do not adopt without a full-interval gameplay improvement.

## Execution ruling

The parent explicitly selected the approach, isolated directory and execution/test method. Proceed without another approval round. The runtime evidence and scratch harness outputs live in `host_tools/r14-sprite-driver/` outside the worktree.

## Verification result

18,423 complete-state wrapper cases and 84,912 existing native-routine cases passed. Ordinary play-v1 matches all 1,200 event rows, usage and 21 snapshots. The candidate retired 51,760 wrapper instructions between ticks 600 and 1200. Independent semantic review found no production blocker; explicit zero-target and next-scanline IRQ cases were added. Root owns the native full-audio timing/adoption gate.

The broad Python command had already launched when root instructed against repeating its known baseline failures; it completed with 3 failures and 19 errors in audio/master/translation-fixture tests. These unrelated fixtures were not repaired or retested.
