# Cadence Recovery Implementation Plan

> **For agentic workers:** Use systematic debugging and test-driven implementation in isolated worktrees. Root coordinates integration and native measurement; independent specialists own separate components.

**Goal:** Recover original game cadence with full graphics/audio before any further BIN/CUE delivery.

**Architecture:** Remove measured interpreter, native-selector and renderer overhead while retaining the existing guest model and fallback. Measure each candidate against frozen R14 before integrating, then re-profile the remaining budget and continue until the cadence criterion is met.

**Tech Stack:** C11, MC68000 semantics, SH-2 GCC 8.2.0, Jo Engine 2026.3, Python, Mednafen 1.32.1.

**Spec:** `docs/superpowers/specs/2026-12-02-cadence-release-gate.md`.

## Global Constraints

- No BIN/CUE delivery until speed is fixed; private timing builds are diagnostic inputs only.
- Original cadence `375000/6439` updates/s; no clock changes or skipped logic states.
- Full graphics, music and effects; 320 × 240; no expansion cartridge; pinned SDK unchanged.
- Guest cycles, fault metadata, observer callbacks, IRQ ordering and real memory/stack semantics remain exact.
- Each production change needs differential or rendered-output proof and native total-time evidence.
- Preserve the 20 documented historical Python failures; do not broaden unrelated testing to repair fixtures.

## Review Focus

- Trace, STOP, NMI and IRQ-mask changes at any guest instruction boundary retain existing behavior.
- Callback replacement, reentrant public-core use and diagnostic observers cannot inherit stale trust.
- Odd or aliased addresses, MMIO and partial faults retain original ordering and fallback.
- Displayed/in-flight texture pins, map generations and VBlank ownership prevent stale graphics.
- Music/FX allocation, cache placement and code growth cannot exhaust internal RAM or hide underruns.

## Execution and evidence ledger

Ruling: continue immediately using the standing development authorization and parallel tools. The plan skill's optional review handoff must not stop already-authorized debugging. Each specialist records its concrete design and RED/GREEN tests before implementation; this plan owns subsystem boundaries and adoption criteria.

### Task 1: precise native entry selection and eligibility

**Files:** `src/board.c`, dedicated native selector helper if needed, native guard includes only as justified; focused `tests/test_native_dispatch.c`; evidence under `evidence/r15/dispatch/`.

**Interfaces:** Preserve `board_execute_cycles(int)` and the existing before-step callback contract. Do not change the core API or guest-state ABI. Specialist owns its separate `perf/r15-dispatch` worktree.

- [ ] Inspect emitted SH-2 and actual selectors; record the avoidable cost and a concrete safe design.
- [ ] Add failing semantic/activity tests for precise entries, callback replacement, dynamic IRQ/SR/STOP and slice boundaries.
- [ ] Implement the minimal selector/trust optimization with fallback before mutation.
- [ ] Run focused full-state tests and canonical 1200-frame/21-snapshot parity; commit owned files.
- [ ] Root compares exact full-audio windows and adopts only a total-time improvement.

### Task 2: interpreter execution cost

**Files:** `src/core/include/m68k.h`, `src/core/src/m68k/*.c`, focused core tests and `evidence/r15/core/`.

**Interfaces:** Retain existing public single-step and sliced-execution semantics. Any new private optimization API is documented before integration; board changes remain root-owned after Task 1. Specialist owns `perf/r15-core`.

- [ ] Use actual SH-2 disassembly to select the dominant avoidable per-instruction cost; existing aligned ROM-word loading is already present.
- [ ] Record design and failing tests covering ordinary execution, observers, all relevant fault paths and alias/budget edges.
- [ ] Implement the checked fast path without changing instruction/cycle semantics.
- [ ] Run focused existing regressions plus canonical replay parity and commit.
- [ ] Root measures against frozen R14 and rejects regressions or unsupported speed claims.

### Task 3: renderer work

**Files:** `src/video.c`, `src/assets.c` only if required; renderer/graphics tests and `evidence/r15/video/`.

**Interfaces:** Preserve `video_draw()` and asset demand/view lifetime contracts, identical display commands and map contents. No board/core edits. Specialist owns `perf/r15-video`.

- [ ] Locate repeated traversals or invalidation work in measured R14 frames.
- [ ] Record design and reproduce the unnecessary work with tests that also compare output and pin lifetime.
- [ ] Implement the smallest safe reduction.
- [ ] Run renderer command equivalence and affected graphics gates, then commit.
- [ ] Root measures total full-audio time and checks native graphics/heap behavior.

### Task 4: integrate, measure remaining budget and continue

**Files:** root worktree `perf/r15-cadence`; `Makefile`, benchmark evidence, design ledger and only required integration code.

**Interfaces:** Existing `fixed_input.py --checkpoints 300,360,600,1200`; same script, SDK, original inputs and audio configuration on both sides. Retain four independent digests and ordinary cold-boot checks.

- [ ] Review each component, merge without losing other guards, run the focused integration gate.
- [ ] Measure title, transition and active gameplay separately; report completed updates using emulated clock.
- [ ] Re-profile only to resolve a concrete remaining cost; use larger translated units if remaining interpreter work dominates and internal RAM permits.
- [ ] Extend the representative route once cadence is close enough for a meaningful acceptance run.
- [ ] Perform independent whole-branch review and preserve source/evidence.
- [ ] Permit a new BIN/CUE deliverable only after the spec's speed and correctness criteria pass.

## Recorded progress

The first iteration of Tasks 1–3 is implemented, reviewed and measured.
Production now contains exact native-entry filtering, scoped callback trust,
the outlined generic fetch fallback, scalar effective-address returns, and
reuse of still-live background texture declarations. Each has complete-state
or rendered-output parity evidence and an isolated full-audio measurement.
The combined `801c654` gate passes and reaches 7.507 gameplay updates/s, compared
with frozen R14's 6.607. Evidence is under `evidence/r15/`.

The next adopted scheduler change coalesces only proven idle waits between
observable board events. Its 5,837 full-state cases and 1,200-update replay
pass. In isolation on the first integrated baseline it reaches 23.068 title
and 7.598 gameplay updates/s. Its independent static review and timing are in
`evidence/r15/idle/`. A sticky rejected-asset guard also preserves the texture
view contract; its renderer parity is independently checked.

The remaining-cost sampler confirms substantial interpreter and native CPU
work. Mapped plain ROM/RAM data accesses and a bounded common control-opcode
runner are in progress with frozen-core differential tests. Generic graphics
working-set analysis and a local palette reduction remain under investigation.
Cache mode, global/partial O3, Os, and forced native-helper inlining have been
measured and rejected when their total time regressed.

The checked ordinary-memory mapping is now adopted after a full-audio gain in
all three windows. Combined with idle waits it reaches 24.370 title and 8.057
gameplay updates/s (`93c0700`), with 5,837 scheduler/mapping cases passing.
Per-view palette reuse then reaches 25.608 and 8.199 respectively; its complete
300–1200 interval improves while transition alone regresses 0.57%, recorded in
the timing receipt. Source remains below the release-speed criterion.

The coordinate semantic-block experiment is fully validated but rejected for
slower total time. Standalone hot-control variants also regress and remain
isolated; a bounded data-operation extension is an experiment requiring an
absolute win over the original integrated baseline. The latest adopted state
and limitations are documented in `docs/R15_RENDIMIENTO.md`.

Task 4 remains active: measure each new candidate, integrate winners, recheck
combined timing, extend the route when cadence is close, and preserve source
and evidence. Original-speed goal **NOT_MET**. No new BIN/CUE is permitted as a
user deliverable while that result remains unchanged.

### Adopted early invisible-sprite rejection

Measured candidate `7526cd6` against the adopted palette source: title2,241ms, transition34,336ms, gameplay71,909ms (26.774 / 8.344 updates/s). All four independent state digests and full-audio native acceptance pass. Production change is six lines before geometry setup, with 3,072 oracle geometry cases and 1,200-update full renderer parity. Original cadence remains NOT_MET; no disc delivery. See `evidence/r15/timing/sprite-cull.json`.

### Adopted aligned demand clear

Measured `20a89d6` adds only the aligned word clear to adopted sprite-cull. Title2,197ms, transition34,198ms, gameplay71,515ms (27.310 / 8.390 updates/s); all checkpoint digests and full-audio native acceptance pass. Same4096-byte buffer, no extraRAM;1,024 word stores replace4,096 byte stores. Root static review found no alias/extent/lifetime blocker. Original cadence remains NOT_MET; no disc delivery. See `evidence/r15/timing/word-clear.json`.

### Adopted bounded hot data with static MOVE prefilter

Measured combinedsource `c092bf1`, byte-matching root `624b216` src/tools: title2141ms, transition34632ms, gameplay63624ms (28.024 / 9.430 updates/s). Allnativechecks/digests/fullaudio pass. Compared with adopted20a89d6, overall300–1200 improves107910→100397ms; transition remains+1.27%, preserved explicitly. Historical selector-size check FAIL1036>1024 has a bounded technicalexception, with text/frame reductions and unchanged allocationextent; see timing/prefilter-integrated.json. OriginalcadenceNOT_MET; no discdelivery.

### Adopted bounded sort resumptions

Integrated source `6e7cad5` on the adopted hot-data/prefilter: title 2147 ms, transition 34292 ms, gameplay 62237 ms (27.946 / 9.641 updates/s). Relative to c092bf1, gameplay improves 1387 ms, transition 340 ms, while title regresses 6 ms (+0.28%), explicitly retained. Overall 300–1200 improves 100397→98676 ms. Four digests and all native acceptance checks pass with full audio. The resolved exact-entry integration passes 100561 full-state cases in both B1/R1 and B1/R0 modes. Original cadence NOT_MET; no disc delivery. See evidence/r15/timing/sort-integrated.json.

### Adopted bounded original palette copy

Integrated source `2f1e6b3`: title2039 ms, transition25021 ms, gameplay62981 ms (29.426 / 9.527 updates/s). Transition improves27.04% and overall300–1200 improves98676→90041 ms (−8.75%). Gameplay regresses744 ms (+1.20%), explicitly accepted as a total-time tradeoff; the new kernel is inactive there, and no causal attribution is claimed. All29230 integrated full-state cases, four independent native digests and complete audio/graphics acceptance pass. Last memory sample86%/11 fragments, not a peak assertion. Original cadence remains NOT_MET; no disc delivery. See evidence/r15/timing/palette-copy-integrated.json.
