# Task 4 R06 package review

**Spec compliance — Needs fixes. Quality — Needs fixes.** Two Important findings affect the integrity of evidence included with a release. No Critical or Minor findings.

## Important — the archived benchmark report can disagree with its own checkpoint

`tools/package_r06.py:285` decodes all eleven words at each of ticks 600 and 1200 from the exact ELF and state, but line 289 compares just the report's tick and hexadecimal digest. The performance gate at line 293 verifies elapsed time and updates per emulated second. The checkpoint PC, input words, numeric digest, cycle debt, cumulative times and capture cost, plus the published timing breakdown, can all disagree with the retained state.

I ran the integrated gate directly against the completed local 1,200-update benchmark. The original passed with checkpoint hashes f04ead09 and 5f56553d, an elapsed 230,715 emulated milliseconds and 2.6006111436187505 updates/s. I then supplied an in-memory view of the same report with the first PC, pad and numeric FNV digest set to zero, both logic/video duration fields set to one and both means set to zero. The gate still passed against the genuine checkpoint. No files or recordings were changed.

Compare every published raw checkpoint field, in order, with its decoded record and retain the hexadecimal/host-reference checks. Recompute the elapsed, logic and video deltas, means and checkpoint overhead using the same definitions as `tools/benchmark/fixed_input.py:238`. Add a focused case exercising a changed numeric digest or PC and a changed timing breakdown. The measured cadence decision for the unmodified integrated run is unaffected.

## Important — the frozen image comparison trusts a derived reference image

`tools/package_r06.py:389` binds the Board files, native screenshot, reference-renderer script and ELF. At line 396, however, the expected pixels are read from the supplied reference PNG. No step connects that PNG to the bound Board contents and original graphics. A copy of the screenshot crop supplied as the reference would satisfy the pixel test even if the native renderer drew the wrong pixels. At line 403, native_viewport.png and difference.png are added without checking that they represent the verified crop and difference.

Build the expected RGB555 pixels independently from the bound tick-40,000 Board and original graphics using the real reference renderer. Compare the original screenshot crop and the archived reference/viewport/difference pixel data against those results. The existing `tools/graphics/compare_frozen.py:34` illustrates the reference computation. Include a focused swapped-image case to ensure a substituted reference or derived image fails while a genuine comparison passes.

## Other checks and limits

The packager verifies the R05 manifest from the base commit, exact R06 additions, prepared disc payload hashes, the pinned original capture archive, current guest sources, two fixed-input campaign oracles, the fixture oracle, the Ghidra profile and its measured branch discrepancy. Native launch identity and current clean transport/cache gates are checked again against a decoded state. Source/retail packaging uses the existing member hashing and ZIP readback helpers, rechecks build and disc inputs before publication, and creates final outputs exclusively.

I inspected the package diff, the named shared functions and the frozen/benchmark producers relevant to these findings. The real integrated path accepted all 15 collected members without creating archives or launching an emulator. Scene10, frozen, audio-probe and retail artifacts were not available at the specified native root for end-to-end verification during review. Final release ZIPs and native audio/display acceptance remain unverified here.
