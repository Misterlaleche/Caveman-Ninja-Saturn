# R03 implementation ledger

## Scope and restored baseline

Continue the authorized Caveman Ninja Saturn 320x240 port and use Ghidra in the available remote environment. Baseline R01 and R02 research were recovered from the user's saved archives, with overlapping files checked for equality. Local baseline commit `7a21b97` records the recovered snapshot; it is not the old repository's missing Git object history.

## Task 1 — native blocks: complete

Implemented board-owned guarded native sprite-tail clearing, strided field clearing and one stable adjacent object-order pass. The generic Rocket68 core is unchanged. Final interpreted iterations retain exact interpreter metadata and cycle debt. All target guards and fallback paths remain explicit. Expected RED accelerated-use failures preceded implementation; production differential tests pass, including real exceptional/MMIO fallback after fusion.

Verification: `make test test-fast test-native`; 30 Python tests, cadence, 107 board checks, 1,877,223 existing poll checks, 224,450 clearing checks and 363,691 sorting checks. Three-variant production ROM replay matches all 23 files across 1,200 ticks and exercises all three native blocks. See `tests.log` and `host_compare/comparison.json`.

## Decisions affecting implementation

- Include the profile-supported object-order loop, but preserve one adjacent pass rather than fully sorting the list.
- Measure exact completed ticks 600/1200 in separate fixed-input diagnostics. The normal disc keeps ordinary controller input.
- An initial diagnostic with the old R01 bank reported four missing sprite IDs after tick 1200. It retained a failed acceptance status. Expand the resident bank using observed usage through tick 1230, preserve all prior resources, then rerun both A/B variants with the same new bank. Both final runs pass. The historical failure is not relabeled as a pass.
- Add 29 sprite tiles and 3 background tiles; all 7,398 prior resources and pixels are retained. Longer explored routes require more than the remaining texture budget and are not claimed as covered.
- Fix both review findings: benchmark revision paths and stale Ghidra exports. Their failures were reproduced and the corrected tools verified. No review finding was deferred.

## Task 2 — integration and measurement: complete

Final normal image: `build/r03_final/CNINJA_R03.*`, native blocks and existing polls enabled. Build receipt verifies ELF, RAW, SDK inputs and disc readback. Cold run uses ordinary keyboard events, no state loads and no emulated-memory writes. Strict acceptance passes at 1,210 ticks, 320x240 progressive, with zero asset misses, dropped commands, stale views or unsupported flags in that route. Independent final-state audit confirms exact code/ROM/bank identity and memory placement.

Accepted A/B: identical bank and play-v1 inputs, ticks 600–1200, matching state digests. Mean logic 458.863333 to 403.981667 ms/update, reduction 11.960351%; cadence 2.086840 to 2.356175 updates per emulated second, increase 12.906342%. Physical Saturn speed remains unmeasured.

## Evidence and remaining limits

Ghidra real-ROM analysis succeeds with inferred functions/instructions and partial-decompilation caveats recorded. Full source, runnable normal BIN/CUE, scripts, selected evidence and saved Ghidra project are in the R03 package. `STATUS.md` gives exact accepted results and hashes; `PACKAGE_MANIFEST.json` defines included files and SHA-256 values. Audio, full-game coverage, additional raster modes and normal arcade speed remain open.
