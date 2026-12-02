# Native prefixes bounded by board events

Status: implemented; independent state/renderer/edge gates and full-audio native measurement pass. Original cadence and representative extended gameplay remain pending.
Base: `403861845c3fd69d345e1203ebffc0304c3af2b6` (Stage B).
No user-facing disc is permitted while the original cadence is unmet.

## Problem and hypothesis

The active scheduler supplies 752 guest cycles per line, 274 lines per frame.
It already coalesces three proved waiting loops. Other active code returns at
each line even when all its instructions are handled by native bodies that
cannot observe horizontal timing. This both repeats the slice wrapper and
forces existing packet/sort/clear bodies to execute short scalar remainders.
The proposal changes scheduling of eligible native work, never the guest
clock, guest instruction sequence, device events, graphics or audio.

The current measured Stage B gameplay window takes 60,496 ms for 600 updates.
This proposal has no measured speed estimate. Its benefit must be demonstrated
in an independent paired native run, including all audio.

## Scope and safety argument

Only `board_step` may use the new path, and only when sliced execution is
enabled, callback identities are trusted, the native CPU-state guard passes,
the previous debt lies in [-752,0], and the current PC is an exact existing
native entry. Public `board_execute_cycles` semantics remain unchanged.

At a line boundary, the scheduler may grant a budget ending at the earliest
future line 8, line 248, enabled visible raster edge, or frame end. Its inner
loop calls only the existing `board_fuse_step`. It never invokes the generic
interpreter in that enlarged budget. A refused native suffix stops the loop
before its first unsupported instruction can mutate anything.

This requires an explicit audit of every accepted native family:

- Ordinary ROM, WRAM, sprite RAM, maps and palette operations have no beam
  timing or interrupt-controller effect.
- Native protection reads are allowed only through the existing trusted
  callbacks. They preserve latch/bank effects. Their possible vblank source
  is constant inside the span; protection has no HBlank source.
- Polls may read/consume protection state, but use the same constant vblank
  level, and must remain bounded by the next edge.
- No admitted instruction changes the guest interrupt mask, STOP/trace state
  or raster target/control. Every IRQ/MMIO/exception instruction that lacks
  that proof remains a refusal, and is executed by the ordinary line scheduler.
- A Saturn VBlank interrupt services host video/audio; it does not mutate the
  guest CPU or board scheduling state during this single-threaded prefix.

The existing family enable flags, signatures, admission order, operand
preflight, complete fallback semantics and live CPU guards remain authoritative.
The callback-trust flag has a local save/restore scope, including first refusal.
There are no cached decoded PCs or assumptions about benchmark-specific RAM.

Independent review found one exclusion: stage map fill/copy at 0x446/0x44e
aggregates map-generation notifications per invocation. Reject both PCs at
entry and before every outer native call, retaining their existing line-sized
budget. The hot runner yields at those exact native entries and other native
chains cannot enter stage internally. Native map writes and palette copy
notify per effective word/byte respectively and are not budget aggregators.

## Budget and return protocol

Let T be 752, L the current line, B the previous nominal target, D the signed
debt, and E the next event line. `board_begin_scanline(L)` has already run.
Temporarily add `(E-L)*T` to both target and remaining, then run native bodies
until they exhaust the budget or decline. Every accepted body consumes cycles.

If the first body declines, restore target and remaining exactly and execute
the unchanged ordinary line. No accepted prefix and no guest mutation occurred.

If the extended budget is exhausted, the next outer line is E. Preserve the
real negative debt and set the public last physical line origin to target-T.
The event at E runs next, exactly after the original instruction that reached
or crossed its boundary. Native bodies already retain their last-instruction
overshoot; no instruction is cut short or lost.

If a native prefix declines with positive remaining, let S=target-remaining,
the absolute guest cycles already executed. Let q=floor((S-B)/T), with
0<=q<E-L. Rebase target to B+q*T and remaining to target-S (zero or negative).
The containing line is L+q. If q>0, begin that event-free line with its correct
origin. Then execute exactly T through unchanged `board_execute_cycles`, which
completes this one ordinary line. Its MMIO can change raster configuration;
the next outer iteration recomputes the next edge from the updated state.
For q==0, do not repeat the already processed line-start event.

When S is exactly a line boundary, q selects the next line with zero debt,
matching the original scheduler before its next instruction. Every final frame
must retain the original target, residual debt, line_start_cycles and devices.

## Verification before native measurement

1. A frozen per-line scheduler using the independent R14 core is the complete
   state oracle. Normalize only opaque host jump-buffer bytes and established
   instrumentation-only fields. Compare CPU, all RAM/device state, map and
   palette generations, IRQ transitions and actual bus side effects.
2. Meaningful RED: a repeated original sprite-clear body with no observers
   matches the oracle but fails the reduced-slice activity requirement before
   implementation. No activity counter enters production.
3. Boundary cases cover every initial debt 0..752, exact line/event boundaries,
   final-instruction overshoot, prefix first refusal, suffix refusal, rejected
   addresses/faults, modified signatures and each native/runtime enable gate.
4. Synthetic code must exercise HBlank reads after native exit, vblank reads
   through protection, raster target/control writes after native exit, masked
   and eligible IRQs, RTE/STOP/trace, and callbacks/observers that force the old
   scheduler. Include latch/bank effects and memory aliases.
5. The original 1,200-update input-only replay must match all 23 canonical files
   and four state digests. Native family activity may legitimately redistribute
   because longer budgets allow existing bulk bodies to cover old tails; report
   these changes explicitly and verify that every guest instruction/cycle still
   matches the independent oracle. Do not demand equal dispatch counts and then
   hide the differences.
6. Inspect the actual SH-2 link: total allocated sections, stack frames and
   JO_WORK/heap boundary. Prefer no production BSS. The minimum active heap of
   400,248 bytes remains a hard gate, not a reviewable performance tradeoff.
7. Freeze source and run the standard full-audio private benchmark against
   Stage B. Bind the executed ELF to the inspected layout and keep regressions
   visible. Then run a representative extended route before any release claim.

## Open review points

Confirm every native callback side effect is horizontal-time independent;
confirm the current native bodies support the larger bounded budget without
overflow; inspect restoration with pending faults and native trust nesting;
and check whether rebase arithmetic belongs in a separate cold return helper
to keep the normal frame stack and selector unchanged. No compiler-policy
change, hidden clock change or weakening of the oracle is part of this scope.
