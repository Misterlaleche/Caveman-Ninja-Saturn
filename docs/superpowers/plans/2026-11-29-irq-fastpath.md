# R07 IRQ Fast Path Implementation Plan

> **For agentic workers:** Use superpowers:executing-plans inline; delegate independent fixture and measurement work. Track each step below.

**Goal:** Reduce empty interrupt-helper overhead while preserving all CPU and board results.
**Architecture:** Add a per-boundary zero-level guard; retain the existing nonzero IRQ service path. Compare against immutable source and the existing native baseline.
**Tech Stack:** C11, Python3, GCC SH-2 8.2/Jo Engine2026.3, Mednafen1.32.1.
**Spec:** docs/superpowers/specs/2026-11-29-irq-fastpath-design.md

## Global Constraints

- Base `bedc3c7e21856e8b3f6f6d43becad36cde574381`; Jo Engine2026.3, 320 x 240 NTSC, no expansion cartridge.
- Original instruction/device semantics; timings measured with the emulated Saturn clock.
- Source and public evidence in GitHub; private images and states remain separate.

## Review Focus

- STOP idle and accepted IRQ cycles, and `check_exceptions=false`.
- IRQ0 with an already latched NMI; level7 held/deasserted/reasserted.
- Interrupts raised by before-step, instruction, bus and acknowledgement callbacks.
- User/supervisor stack switching, trace/fault ordering and 68010 frames.
- Tiny split budgets and signed cycle debt; no sampling IRQ once per slice.

### Task 1: Guard and independent IRQ regression

**Files:** create tests/test_irq_execution.c and evidence/r07/irq_fastpath/verify_irq.py; modify src/core/src/m68k/m68k.c and Makefile.
**Interfaces:** Existing m68k execution APIs remain unchanged. The fixture supports default assertions and `--emit` deterministic full-state output.

- [x] Write the fixture, run it on immutable baseline and demonstrate failure with a temporary wrong positive-IRQ guard; record the original zero-line helper cost.
- [x] Add the zero-level guard at both prepare-step call sites, without changing interrupt service or callback order.
- [x] Compare baseline/candidate streams for each API and run the focused fixture plus existing C/Python suites.
- [x] Run both 42,000/23,000-tick independent state oracles and a matched native A/B against the saved scan baseline; retain only a measured improvement.
- [x] Commit source, tests, hashes, logs and measured evidence.

### Task 2: Review and preserve

**Files:** update docs/STATUS_R07.md and README; add evidence/r07/irq_fastpath documentation and identities.
**Interfaces:** Results describe this incremental gain separately from cumulative R06 gains.

- [x] Obtain fresh independent review; fix important findings with focused checks.
- [x] Preserve the measured native candidate and its exact state privately, referencing the existing baseline archive.
- [x] Publish a development branch based on the known R07 parent; verify its exact tree and record limitations.
