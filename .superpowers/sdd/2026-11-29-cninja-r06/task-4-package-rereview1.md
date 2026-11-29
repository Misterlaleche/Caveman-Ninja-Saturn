# Task 4 package re-review, round 1

**Benchmark finding — ADDRESSED. Frozen image finding — PARTIALLY ADDRESSED. Spec compliance and quality — Needs fixes for the frozen image comparison.**

The benchmark verifier at `tools/package_r06.py:264` compares both ordered eleven-word records with the exact decoded state, checks the hexadecimal digest against the host oracle, and derives the complete performance record at line 280. The focused log records 12 passing tests. The real integrated gate accepted 2.6006111436187505 updates per emulated second and rejected the four recorded report substitutions.

The frozen verifier at `tools/package_r06.py:433` checks the original decoded graphics against the committed import manifest and uses the bound tick-40,000 Board to render an independent opaque RGB555 reference. The real frozen input matched all 76,800 viewport pixels. This resolves the original circular reliance on the supplied reference PNG.

## Important — transparent substitutions still pass the PNG comparisons

At `tools/package_r06.py:388`, converting an input PNG to RGB discards its alpha before the pixel comparison. I exercised the actual frozen gate against the retained native input, substituting only the in-memory decoded reference PNG. I kept every red, green and blue sample, set every alpha sample to zero, and supplied a valid PNG. The gate accepted all 21 members even though that reference image displays entirely transparent. The same conversion applies to all three derived PNGs, and line 381 also discards the raw screenshot's alpha before comparing the viewport.

Compare effective RGBA samples with the fully opaque expected pixels or require every consumed viewport/derived pixel to have alpha 255 before converting to RGB. A focused case should cover a transparent or partially transparent pixel with otherwise-identical RGB. An opaque image should continue to pass regardless of whether the PNG encodes a separate alpha channel. The retained native evidence itself showed no pixel mismatch.

This re-review covered the two fixes and their focused logs. No general suite, new emulator session or release publication was performed.
