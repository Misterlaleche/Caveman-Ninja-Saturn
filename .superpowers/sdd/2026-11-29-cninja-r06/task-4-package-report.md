# R06 packaging implementation

`tools/package_r06.py` builds two verified archives from the committed application tree, prepared resources, and native evidence. It reuses the R05 streaming archive inventory, ZIP recheck, committed-tree validation, and native launch inputs. It checks the proposed output names before consuming any native inputs, then publishes through exclusive hard links after rechecking committed source, the application input map, and every prepared disc input.

The package gates compare the 54-entry catalogue and actual payload bytes with the exact 32-entry R05 manifest and the required 22 additions. They bind phase, sprite, renderer, Ghidra, and original capture evidence to the files and fingerprints in their receipts. The native gates check each R06 header, build flags, actual boot data, SDK provenance, ELF/RAW correspondence, observed state, final checkpoint, and launcher predicates. Integrated and Scene10 checkpoints are decoded from the saved native state using the exact ELF. The frozen comparison rechecks the retained Board fields and viewport pixels. Retail RAM identity is recomputed against the exact final checkpoint and full MAIN. The audio gate replays the probe inspector and waveform validator against the exact retained checkpoint and finalized run recording.

## Verification

- The initial R06 packaging tests failed because there was no packager module. The four focused tests pass for current and stale CPU dependencies, exact catalogue preservation, mandatory launch and FX checks, and the acknowledged Ghidra superset and instruction mismatch.
- `python -m unittest discover -s tests -p 'test_package_r0[56].py' -v` passed 9 tests, including the reusable R05 ZIP regression tests.
- The first `make test BUILD=/tmp/cninja_r06_package_tests` ran 117 Python tests with one optional real-Ghidra test skipped. Cadence and all 107 Board checks passed. A later run during concurrent reader development ran 124 Python tests and stopped with 9 failing subtests across `test_payload_alignment_cannot_be_hidden_by_matching_sums`, `test_single_asset_cap_uses_rounded_payload_and_header_tail`, `test_unknown_header_is_rejected_before_reading_payload`, and `test_address_without_explicit_extent_is_rejected`. The packaging tests passed in both runs. The root agent is updating those reader and launcher checks.
- `python -m py_compile tools/package_r06.py`, `--help`, and `--list` succeeded. A temporary CLI test showed that the existing playable ZIP and its directory inventory were preserved. A read-only check on the real current workspace validated both the catalogue and the host evidence. The selected host/source evidence contained 253 members totaling 4,923,002 bytes at the time of the check.
- The initial completed integrated build receipt passed the R06 source/catalogue and SDK flag checks. The actual CUE named `CNINJA_R06.bin` in MODE1/2352, the Sega header contained `CN-SAT-R06V0.06020261129`, the RAW matched the ELF load bytes, and the benchmark symbol was exactly 88 bytes.

## Integration paths

`python tools/package_r06.py --list` prints the configured directories. `--integrated`, `--scene10`, `--frozen`, `--audio-probe`, `--retail`, `--release-acceptance`, and `--output-dir` accept overrides. Redirect packaging logs outside the collected evidence tree.

The retained native directories and the root aggregate acceptance receipt are required for publication. The audio path expects `state.json`, `waveform.json`, and `source/fixture.json` alongside `build/` and `native_run/`. The audio agent confirmed the versioned fixture schema and deterministic output paths. End-to-end validation depends on the finalized native recordings and their reports. The audio gate validates the original WAV and preserves the waveform report, fixture, and final state in the source ZIP.

If the exact integrated measurements fall below 2.599608325678931 updates per emulated second, publication requires `--cadence-ruling FILE`. The ruling includes `decision` equal to `accept_measured_regression`, the measured `r05_updates_per_second` and `r06_updates_per_second`, the exact `benchmark_sha256`, and the documented `reason`.

## Independent review round 1

The benchmark gate now matches every checkpoint word in both published records in tick order, including the numeric digest, PC, pad/system inputs, cycle debt, and all cumulative timings. It recalculates the elapsed, logic and video deltas, both means, update cadence and first-checkpoint digest overhead from the retained native state.

The frozen gate now loads the original decoded graphics and checks their actual sizes and SHA-256 digests against the committed import manifest. It renders the bound Board independently with `tools/reference_video.py`, applies exact RGB555 quantization, and checks the actual 341×240 screenshot's fixed 320×240 crop. The reference, viewport and difference PNGs must match their independently verified pixel data. The source packaging scope still uses the prepared disc assets for rebuilds. Regenerating the frozen analysis uses the original decoded graphics from the ROM import.

- `python -m unittest discover -s tests -p test_package_r06.py -v` recorded seven red assertions while the new benchmark and image verification entry points were absent. Log `/tmp/cninja_r06_package_review_red.log`.
- `python -m unittest discover -s tests -p 'test_package_r0[56].py' -v` passed all 12 tests. The new cases mutate each published field individually, alter the timing breakdown at fixed cadence, and substitute the reconstructed and derived PNGs. Log `/tmp/cninja_r06_package_review_green.log`.
- `python -m py_compile tools/package_r06.py` passed.
- A read-only Python check invoked `package_r06.benchmark` against the retained integrated run. It accepted 15 evidence members at 2.6006111436187505 updates per emulated second. Four in-memory report mutations of PC, numeric digest, logic duration and mean video duration were rejected. A second read-only check invoked `package_r06.frozen` against the retained native run. It accepted 21 evidence members at tick 40,000 with zero differing pixels across the 320×240 viewport. Log `/tmp/cninja_r06_package_review_real.log`.
- `task-4-package-round1-fix.diff` contains the two-file changes relative to `task-4-package-reviewed/`.

## Independent review round 2

The frozen image gate now compares effective RGBA samples against opaque expected pixels throughout the verified native crop and all three derived PNGs. It accepts equivalent RGB and opaque RGBA encodings. Pixels outside the native viewport remain outside the comparison.

- `python -m unittest discover -s tests -p test_package_r06.py -v` isolated eight expected failures before the fix. The raw screenshot crop, reference, viewport and difference PNG each accepted a pixel with unchanged RGB and alpha 0 or 128. Log `/tmp/cninja_r06_package_review2_red.log`.
- `python -m unittest discover -s tests -p 'test_package_r0[56].py' -v` passed all 12 tests, covering valid RGB and RGBA images, transparent padding outside the crop and all eight transparency substitutions. Log `/tmp/cninja_r06_package_review2_green.log`.
- `python -m py_compile tools/package_r06.py` passed. A read-only Python check invoked `package_r06.frozen` against the retained native run and accepted 21 members at tick 40,000 with a 320×240 viewport and zero differing pixels. Log `/tmp/cninja_r06_package_review2_real.log`.
- `task-4-package-round2-fix.diff` contains the two-file alpha fix relative to `task-4-package-reviewed1/`.
