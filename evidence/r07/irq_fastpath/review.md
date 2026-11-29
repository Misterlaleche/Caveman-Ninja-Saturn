# Independent IRQ fast-path review

Base: `bedc3c7e21856e8b3f6f6d43becad36cde574381`.
Implementation: local commit `fea88da`.
Date: 2026-11-29. The reviewer was independent of the implementer and fixture
author, worked read-only and did not delegate its review.

No critical or important findings in the production change. Both guards
reproduce the interrupt helper's existing side-effect-free return at level
zero, after the per-step slice callback. STOP timing, exception checking,
callback order, stack switching, exception frames, trace/fault ordering and
signed cycle debt retain their original paths.

The reviewer checked all eight compiled core source/header hashes for each
executable against the stated Git trees and reran the saved fixture binaries.
Both emitted 44,846,172 bytes with SHA-256
`3f6528407d41d4097700b961c596347f11995dd1ab14345d756a8cfe9597cf46`.
The deliberately wrong guard failed the expected 44-cycle assertion on the
first asserted level, at checkpoint 1. The fixture also asserts an IRQ at a
later boundary within one sliced call; caching IRQ only at slice entry would
fail this case.

## Deferred minor verifier improvements

1. `verify_irq.py` automatically pins `m68k.c` but does not pin the other opcode
   files and headers before labeling the reference commit. Every input hash
   is recorded and was independently verified for this run. Future uses must
   supply the exact reference checkout and check the full input identity.
2. The negative control treats exit status 1 as detection. Checking the expected
   first diagnostic automatically would make that gate more specific. The
   retained log was checked manually for the intended failure in this run.

These limitations do not invalidate the recorded comparison. The reported
readiness is for a development checkpoint, conditional on the full suites,
ordinary-input oracles and native benchmark; all three subsequently passed.

## Behavior kept outside this change

The old helper clears a level-7 edge raised while acknowledging a lower-level
IRQ. The fixture explicitly characterizes that behavior. Caveman Ninja's
ordinary board IRQ levels are 0, 3, 4 and 5. Changing that core behavior remains
a separate semantic change; this optimization preserves the baseline.
