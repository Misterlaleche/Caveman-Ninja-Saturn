# R08 Campaign Phases Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Validate the later campaign and ending, and add18 missing phase effects.

**Architecture:** Keep original-program execution and renderer. Extend input replay tooling and the PCM catalogue, then bind host/native evidence to exact bytes.

**Tech Stack:** C11, Python3, Jo Engine2026.3, SH-2 GCC, original MAME sound driver, Mednafen.

**Spec:** docs/superpowers/specs/2026-11-29-campaign-phases-design.md

## Global Constraints

- 320x240 progressive NTSC; no RAM expansion; original program unchanged.
- Preserve54 audio payloads, music buffer262144 and FX cache131072.
- Disclose diagnostic setup; private payloads stay off public GitHub.

## Review Focus

- Damaged/short/wrong-prefix inputs must fail before accepted evidence is emitted.
- Ending selector alone is insufficient; require original ending calls.
- Tampered or incomplete captures must fail, without silent tail truncation.
- New compatible voices must obey fragmented SCSP and WRAM limits.
- Native evidence must cover all targets and bind current sources and artifacts.

### Task 1: Reproducible campaign route

**Files:** tools/stages/campaign_tape.py, tests/test_campaign_tape.py, tools/graphics/replay.c, evidence/r08/phases/.

**Interfaces:** extend(prefix: bytes, ticks: int) -> bytes validates the pinned42000-tick prefix and emits deterministic big-endian pad/system records; CLI --prefix --ticks --output writes tape and metadata.

- [x] Test known130k hash, literal boundary records, rejected partial/wrong prefix and invalid lengths; observe missing extender fail.
- [x] Implement the31/18/3 input policy using only the global tick, never emulator state.
- [x] Observe renderer rejection at130k, then extend its diagnostic duration bound.
- [x] Run independent full-state oracle, original-ending observer and every-tick renderer with late snapshots; preserve exact coverage and failures.
- [x] Run make test; commit route, generator and public evidence metadata.

### Task 2: Missing phase audio

**Files:** tools/audio/phase_assets.py, tests/test_phase_audio.py, evidence/r08/audio/r07_manifest.json, capture/budget metadata, data/audio/catalog.inc and manifest.json; ignored private payloads.

**Interfaces:** build(base: Path, captures: Path, output: Path) -> dict extends only the pinned54-asset manifest using an identity-checked original-driver capture archive.

- [x] Run a real catalogue regression for the18 observed effects; require missing-command failure first.
- [x] Capture each target with original sound CPU/clocks, validate command order and complete tails; retain receipts.
- [x] Measure PCM16 rates and choose documented conversions that pass the full memory proof without changing existing bytes.
- [x] Implement strict provenance/deterministic generation and rejection tests for altered receipts, wrong commands and incomplete captures.
- [x] Generate assets; verify54 prior hashes, all new payloads, route demand and memory proof.
- [x] Run audio/project regressions; commit public catalogue, code and provenance.

### Task 3: Native phase acceptance

**Files:** tools/audio/probe_cache.py, validate_cache.py and related tests; necessary frozen-render revision handling; docs/STATUS_R08.md and evidence/r08/native/.

**Interfaces:** schedule(manifest, effects=NEW_FX) and prepare(source, out, effects=NEW_FX) preserve existing22-target defaults and bind an explicit ordered selection; validator derives and verifies the same selection.

- [x] Write failing tests for explicit targets, invalid/duplicate/non-FX IDs and changed/missing native evidence.
- [x] Implement target selection and current capture-archive support while preserving strict source/transport checks.
- [x] Run isolated native all18-effect, music and cache diagnostic; compare complete tails and inspect clean transport.
- [x] Run representative late-phase frozen renderer and exact320x240 native/reference comparison.
- [x] Run full regression and fresh whole-branch review; fix consequential findings.
- [x] Preserve private native artifacts and publish an exact-tree development branch with recovery history and explicit limits.

## Execution decisions

Continue inline under the user's implementation authorization, with parallel
read-only investigation and independent verification. If MAME recovery blocks
audio, finish useful campaign/native work and record the concrete blocker.
