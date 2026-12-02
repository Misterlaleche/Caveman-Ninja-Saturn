# Fixed-input benchmark windows implementation plan

> **For agentic workers:** Execute this authorized diagnostic-only task inline using the executing-plans and test-driven-development skills. The coordinating agent owns integration.

**Goal:** Measure title and gameplay windows from immutable completed-tick records in one consistently instrumented run.

**Architecture:** Add validated checkpoint selection to the existing isolated source generator. Parse the exact ELF record extent, analyze consecutive windows and their overall span, and compare every requested checkpoint with independent host events. Keep the existing default 600/1200 fields.

**Tech stack:** Python standard library, unittest, a small host-compiled generated-C fixture.

**Spec:** Coordinating task instruction: `--checkpoints 300,360,600,1200`; default `600,1200`; positive sorted unique ticks; at least two with bounded count; no production edits; stop after last + 1; include actual tick deltas, elapsed/logic/video deltas and capture overhead; bind the benchmark script used even when `--source` is a different checkout.

## Global constraints

- Change only the diagnostic script, its tests and documentation in the candidate checkout.
- Preserve the selected source checkout and the original ROM/asset bytes.
- Do not substitute host elapsed time for Saturn time.
- Continue authorized implementation without an additional confirmation step.

## Review focus

- Malformed, duplicate, unsorted, excessive and overflowing checkpoints must fail before output creation.
- A zero or reversed elapsed delta must not produce an accepted rate.
- Unpublished records and wrong ELF extents must not become measurements.
- Digest checks must cover the title checkpoints as well as gameplay endpoints.
- Overall capture overhead must include intermediate checkpoints but exclude the final endpoint's capture.

## Task 1: Diagnostic windows

- [x] Write `tests/test_benchmark_windows.py` for argument validation, generated-C immutable capture, exact record parsing, default compatibility, window deltas, capture costs, and independent digest checks.
- [x] Run the focused unittest file and record its expected failures before implementation.
- [x] Implement `parse_checkpoints`, `read_records`, and `analyze_records` in `tools/benchmark/fixed_input.py`; thread checkpoints through generation, invocation and report.
- [x] Extend `tools/benchmark/README.md` with the multiwindow command and measurement limits.
- [x] Run the focused tests and repository Python test suite; report any unrelated failures.
- [x] Give the coordinating agent the exact files and results for independent review and integration.

## Implementation decisions

- At most 16 checkpoints; each tick is from 1 through 4294967294, leaving room for the uint32 stop tick.
- Report consecutive windows and an overall `performance` span. Retain the legacy tick-600 capture-overhead field for the default pair.
- Checkpoint costs are measured direct capture costs; other diagnostic layout/caching overhead remains a comparison limitation.

## Verification

- Focused tests: 10 tests, initially 14 expected assertion failures before the feature, then all passed.
- Full Python suite: 210 tests; 186 passed, 2 skipped, 3 failures and 19 errors outside the benchmark tests.
- Missing local audio payload aliases account for 12 errors and one subprocess failure; four errors require absent R06 original-driver captures; three concern absent R11 translation evidence.
- Two legacy mono-catalogue/manifest assertions fail identically in the untouched baseline: `test_generated_catalog_tracks_payload` and `test_all_54_existing_payloads_are_preserved`.
- `git diff --check` passes. The coordinating agent is running the native A/B and the R14 C/test gate independently.
- No production sources or original inputs were changed by this task. Branch integration remains with the coordinating agent.

## Audio input follow-up

- Installed Git-ignored `data/audio/disc` symlinks in baseline and candidate to the previously verified 60 PCM and 12 WAV inputs.
- Reran only the 13 tests previously blocked on that path: two passed, four failed and seven errored. Remaining causes were older mono/R07 assumptions and unavailable original-driver capture archives.
- Ran all 20 remaining failing tests against the untouched baseline. Every test name, failure/error status and final reason matched after normalizing only the checkout path: six failures and fourteen errors.
- Confirmed default generated `main.c` is byte-identical to the earlier 600/1200 native run, and the new analyzer preserves every value in that run's existing performance mapping.
