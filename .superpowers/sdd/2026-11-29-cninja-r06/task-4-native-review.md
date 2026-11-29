# Task 4 native integration review

**Spec compliance — Needs fixes. Quality — Needs fixes.** The R06 acceptance function admits two impossible cache-accounting records. The reader also has two smaller discrepancies with the specified telemetry contract.

## Important — aligned allocation sizes can exceed the accepted budget

At `tools/run_mednafen.py:105` the gate checks addition but does not validate the required PCM alignment. At `tools/run_mednafen.py:116` it applies the single-asset cap to the raw asset length. The loader rounds PCM requests up to 32 bytes (`src/sound.c:57`). I called the existing acceptance function against the otherwise-valid sample from `tests/test_fx_cache_diagnostics.py:25`. Both variants passed, including all clean-audio checks:

| Sample modification | Reason to reject |
|---|---|
| Set payload to 32,769 and current to 32,777 | The arithmetic includes one eight-byte header, but no sum of 32-byte-aligned payloads can be 32,769. |
| Set maximum raw asset length to 131,056 | The payload rounds up to 131,072. Its header and possible tail bring the single-allocation reservation to 131,088, which exceeds the 131,072-byte capacity. |

Require current and peak payload bytes to be multiples of 32. Apply the single-asset budget to the rounded payload plus the existing 16-byte header/tail allowance. Add a coordinated payload/current mutation and raw asset lengths on each side of the largest fitting aligned allocation. The current negative test mutates the payload in isolation, which only tests the sum. This correction can preserve the independent treatment of historical peaks.

## Minor — absent native-counter size is treated as a proven 12-byte extent

`tools/native_state.py:93` silently supplies 12 if the array address exists but its size does not. An incomplete symbol table can consequently expose adjacent words as historical counters. The regular nm reader supplies a size for every returned address, so normal ELF inspection avoids this case. Reject missing sizes just as the FX reader does. Historical arrays with explicit 12- and 20-byte extents stay supported.

## Minor — FX diagnostic identity is checked after decoding all twenty words

`tools/native_state.py:124` reads the entire 80-byte record before the magic/version check at line 126. Wrong identities already fail before returning a result. Validating the first two words after the extent check and before reading the other eighteen satisfies the requested order and prevents interpreting an unknown version's payload.

## Other requirements and limits

The seven working-tree file hashes match the review package. The counter names and explicit extent whitelist match the three known layouts. The FX wire field order and size match the brief. The optional gate also runs the old clean-audio checks, and legacy clean-audio acceptance still works without cache telemetry. The R06 fixed-input audio benchmark selects the new flag from the actual build receipt. The R06 IP version/date, linker map inclusion in build hashes, and Makefile C test entry agree with their requirements.

There are no Critical findings. Existing focused logs record four counter tests and five FX diagnostic tests passing. This review added two in-memory checks for the concrete accounting issue and did not repeat the suite. Actual SH-2 symbol layout, native execution, audio implementation and packaging remain outside these seven files' host verification.
