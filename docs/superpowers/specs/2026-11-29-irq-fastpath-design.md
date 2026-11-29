# R07: avoid empty interrupt checks

Continue the authorized Caveman Ninja performance and debugging work from
public commit `bedc3c7e21856e8b3f6f6d43becad36cde574381`. Keep Jo Engine
2026.3, 320 x 240 NTSC, no expansion cartridge, original instruction and device
semantics, and timings measured with the emulated Saturn clock.

## Evidence and chosen approach

The R07 play-v1 interval 600–1200 contains 3,907,517 preparation calls;
3,568,246 (91.32%) have IRQ level zero. Existing SH-2 code still calls
`check_interrupts`, saves/restores a stack frame, and immediately returns.

Use a short-circuit level-zero check immediately before the two existing
interrupt-helper calls in `m68k_prepare_step`. This choice is the implementer's
bounded continuation of the performance work. It leaves nonzero IRQs, the
helper body, STOP timing, exception-flag resets and callback order untouched.

Alternatives considered: inline the full mask/NMI predicate (avoids roughly
another 8% of helper calls but expands this change); accelerate more object
routines (larger independent semantic scope). Keep those separate until this
small measured change is established.

## Constraints and verification

Do not cache the line at timeslice entry or ahead of `before_step`: callbacks
can assert an IRQ at an instruction boundary. Preserve dormant NMI latches
when level is zero, and preserve `check_exceptions=false` single stepping.

Build a deterministic IRQ fixture before changing production code. Compare
the same execution entry points against the immutable R07 core (also byte
identical to the retained independent R05 core). Include all 64 level/mask
pairs, STOP, NMI edges, ACK responses, user/supervisor stacks, trace/fault
boundaries, callback changes and signed cycle debt. Compare complete CPU
prefix excluding process pointers/jump buffer, complete fixture memory and
ordered callback events. A temporary deliberately wrong guard must fail the
fixture before implementing the actual change. Record the original empty
helper-entry cost as the performance regression being removed; do not add
production instrumentation or a test that merely searches for source text.

Run existing CPU/board/slice/ROM-fetch/native regressions and the two retained
ordinary-input tapes. Accept the change only if native checkpoint digests
match and the identical play-v1 timing window improves against the saved R07
scan baseline. A passing benchmark is not full-campaign or retail acceptance.

Inspection also found a pre-existing level-7 edge-loss case during interrupt
acknowledge callbacks. The board uses levels 0, 3, 4 and 5. Characterize this
behavior and document it separately; this optimization does not redefine it.
