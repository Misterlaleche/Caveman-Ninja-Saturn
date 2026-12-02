# One bounded WRAM-to-palette iteration at 0x59a

## Evidence and intended scope

Root's private no-observer trace is bound to unchanged production source and
matches all 23 canonical replay files. During updates 360–600, PC `0x59a`
executes18,304 times, always with complete source WRAM and destination palette
ranges. 16,010 entries have more than 96 cycles remaining. Updates 300–360 have
256 entries, 223 with the same budget eligibility; gameplay 600–1200 has none.
This work targets transition cost. It cannot establish a gameplay speed gain.

The isolated worktree starts at `7a3c86b`, whose production matches adopted
`a76ccd1`. Ownership is a small new `src/native_palette_copy.inc`, narrow
`src/board.c` wiring, regenerated `src/native_dispatch.inc`, and focused tests
and evidence. No core, video, asset, clock, scanline or media changes.

## Original operation and admission

The exact routine is eight MOVE.B instructions at 59a, 59c, 59e, 5a0, 5a2, 5a4, 5a6,
and 5a8, DBF D0 at 5aa with extension ffee, then RTS at 5ae. The first and fifth
MOVEs read `(A1)`; the other six read `(A1)+`. Every destination is `(A0)+`.
The source sequence is `[a,a,a+1,a+2,a+3,a+3,a+4,a+5]` and the destination is
eight consecutive bytes.

Admit only PC 0x59a and the original complete 22-byte signature through RTS.
The existing CN_NATIVE_BLOCKS/runtime block ownership and ordered dispatcher
remain authoritative. Its normal live CPU/observer checks run first; this
helper additionally requires the exact trusted callback contract, no transient
operand-program/fault-word state, and remaining budget greater than 96.

Require the entire six-byte source within canonical WRAM 184000–187fff and the
entire eight-byte destination within canonical palette 19c000–19dfff. These are
general real bus ranges, not the narrower addresses seen in the trace. Byte
addresses may be odd. Reject high 24-bit aliases, wraparound, MMIO, source/dest
crossings and source/destination aliases before any mutation. Source WRAM and
palette are disjoint under these guards.

Add only PC 0x59a to `fuse_native_iterations` and its existing outer dispatch
condition. Low byte 9a is already admitted by that outer selector. Regenerate
the exact full-PC bitmap from the real block selector; no broad per-instruction
range predicate or duplicate runner is introduced.

## Exact transaction and exit

Execute one complete original iteration per helper invocation. Each of eight
original byte writes preserves the other lane of its word, happens in the
original order and calls `board_palette_notify(previous ^ updated)` for that
write. Equal writes preserve the generation. Each effective changed byte
advances the same word-generation counter, including wrap and sticky-zero
epoch behavior. Combining notifications by word or by iteration is forbidden.

After the writes, publish A0+8 and A1+6; decrement only D0's low word. Last-byte
MOVE flags retain X, clear C/V, and compute N/Z from the sixth source byte.
DBF leaves these flags unchanged. It costs 10 cycles taken and 14 on the terminal
old-D0.W=0 case, for total 106 or 110 cycles. A positive residual after 96 proves
the final DBF begins, including its exact negative overshoot.

The successful final boundary is PPC 0x5aa, IR 0x51c8, PC 0x59a when taken or0x5ae
on termination. The last MOVE sets numeric fault_pc 0x5ac; DBF clears only its
validity. Use the existing successful-instruction metadata reset. Preserve
all other registers, CPU/device state, signed debt and target cycles. Do not
execute the RTS or own its stack/fault behavior. The outer scheduler may offer
the next iteration normally if the current slice still has budget.

A private activity counter counts completed iterations, without claiming old
native-family retirement counters. It is reset with signature preparation;
the exact LTO audit will state whether the counter is retained in production.
The initial size target is at most 1–2 KiB additional text, with an explicit
stack-frame/selector-save audit. No decoded-ROM table or continuation state.

## RED and acceptance gates

Before implementation, a focused fixture compares complete CPU except opaque
jmp_buf, board RAM/palette, device state, map generations, palette generations
and ordered callback events with separately linked frozen R14 core objects.
All states must match, then a positive eligible-activity assertion must fail.
The fixture uses actual original routine bytes and guest register/memory state.

Cover every budget 0–752 and debt around96/106/110, terminal/normal/wrapped D0,
all CCRs, zero/positive/negative last bytes, identical and changed byte lanes,
odd bytes and both RAM/palette edges, every signature byte, all observers and
replacement callbacks, IRQ/NMI/trace/STOP, dirty transient latches, next-line
raster/vblank edges, word-generation and epoch wrap, and independent block
runtime/build gates. Nonentry/partial PCs remain on the existing fallback.

After GREEN, compare the canonical 23 replay files and actual new activity
without guest observers. Run only affected board-palette and dispatch gates.
Inspect the exact SH-2 final link and hand a frozen candidate to root for
identical full-audio timing. Native time, not covered MOVE counts, determines
adoption. No BIN/CUE delivery is part of this stage.
