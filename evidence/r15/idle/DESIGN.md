# Coalesce proven idle spans between board events

## Evidence and scope

R15 still enters the trusted CPU slice once for every one of the 274 emulated
scanlines, including long periods inside the already verified RAM/title and
VBlank polling kernels. The integrated SH-2 sample still attributes substantial
time to the slice owner, selector and polling functions. This experiment targets
that scheduling overhead; native timing will decide whether to retain it.

The original scheduler remains the reference. Only the thirteen resumable PCs
of the three existing waiting kernels can request a longer slice. Their exact
ROM signatures, enabled runtime gates, CPU state and all board callbacks must
be trusted. IRQ, trace, STOP, observer and transient operand/fault guards remain
authoritative. An uncertainty returns one scanline without mutation.

## Invariants

- The loop condition must stay true for the complete admitted span. The RAM
  poll requires its signal bit clear; the VBlank poll requires the blank level
  and no protection latch. Branch-tail entries must also have the waiting CCR.
- The counted title wait requires both input bits clear. Its D7 low count and
  entry phase bound the cycles before a terminating DBF can execute. A span
  cannot consume beyond the last proved taken iteration.
- No span crosses line8, line248, an enabled future raster IRQ line, or the end
  of the frame. The first line's ordinary board_begin_scanline runs normally;
  every subsequent skipped boundary has no different guest-visible event.
- These admitted paths cannot inspect horizontal position or write IRQ/control
  registers. Restore line_start_cycles to the nominal start of the final line
  before returning, preserving the public device snapshot.
- Add exactly the original number of requested cycles. Preserve signed
  instruction debt, all actual emulated instructions, RAM counter wraps, final
  flags and fault metadata. The existing native kernels execute the full span;
  no game update or guest cycle is discarded.

## Validation and adoption

First add a full-state differential harness comparing board_step with an exact
copy of its original per-line scheduling loop. Require fewer actual slice calls
for eligible waits, and unchanged behavior for event boundaries, short title
counts, mismatched CCR, latches, signature failures, observers and extreme debt.
Then compare the canonical 1200-update replay and all snapshots. Run the existing
IRQ/poll/title gates where affected. Native full-audio title/transition/gameplay
windows must improve before integration. No BIN/CUE delivery is authorized by
this diagnostic work.
