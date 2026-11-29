# R07: bounded object scanning and cheaper native dispatch

## Intent
Continue the already authorized Caveman Ninja Saturn performance work from the exact public R06 revision ea0f98120016080a019f9383ae3a76be61432c84. Preserve the original game behavior, 320 x 240 NTSC, Jo Engine 2026.3, prepared R06 audio, and operation without a RAM expansion cartridge.

## Evidence and approach
Ordinary-input profiling shows 41,014 inactive entries of the 0x315a object-list scan in updates 600..1200, and 133,168 in updates 40000..42000. A continuing inactive iteration executes nine original MC68000 instructions and costs 86 guest cycles; a terminal iteration costs 90. The existing fusion hook also rejects most instructions after several exact-PC comparisons.

Implement two board-local changes: fuse consecutive inactive iterations while preserving a full 90-cycle reserve, and reject impossible low PC bytes before the unchanged exact-PC dispatch. Keep active objects, uncertain addresses, unsupported CPU modes, observations, pending exceptions/interrupts, and insufficient cycle budgets in the interpreter.

Alternatives considered: accelerating an entire active-object routine would cover more logic but needs much broader proof; changing core interrupt dispatch is independent and deferred. A single-instruction reserve may skip more iterations but has a more delicate metadata argument. The conservative 90-cycle reserve is the implementation choice for this checkpoint.

## Contract
- Exact original ROM signatures at 0x315a..0x3171 and 0x3190..0x3193, checked at reset.
- Read real object IDs from ordinary work RAM and real big-endian pointers from ROM table 0x36fe. Read both byte lanes correctly; do not hardcode object ordering.
- Skip only inactive objects in ordinary work RAM and only taken DBF iterations. Preserve D4 upper word, all unrelated registers, memory, devices and guest cycle debt.
- Set the flags written by the skipped instructions, including X cleared by LSL; leave original execution to restore instruction/bus metadata before a slice can return.
- Append a named native counter; inspect it only using the exact ELF extent, retaining support for 3/5/7-counter historical binaries.
- No ROM, gameplay RAM, PC or saved-state edits to advance integration runs.
- Source-only fixtures can construct synthetic CPU states to exercise boundaries; they are not campaign evidence.

## Acceptance for this checkpoint
New differential cases and all existing C native-loop/slice tests pass. Both preserved ordinary-input tapes remain byte-identical to independently restored R05 generic execution. Compare identically instrumented native R06/candidate runs using real emulated Saturn timing and matching independent tick600/1200 state digests. Report measured scope; do not label a full campaign or retail R07 as accepted.
