# Rejected forced native helper inlining

The R15 sampler identified native routine execution and its memory helpers as
material costs. This isolated experiment, based on `801c654`, forced the five
existing helpers in `native_routines.inc` inline without changing their bodies.
The exact patch and source hashes are retained here.

The existing complete-state gates passed: 84,912 routine cases, 43,143 movement
comparisons, and 51,847 collision checks. The full-audio Saturn execution also
passed ordinary native acceptance and all four independent guest digests.

Nevertheless, elapsed gameplay time increased from 79,925 to 80,067 ms for the
same 600 completed updates. Title and transition also became slightly slower.
The experiment is rejected: correctness alone does not establish a speed gain.
Production retains the compiler's existing inlining policy.

`native-timing.json` records emulated Saturn time, not host throughput. The
private diagnostic disc is not a user deliverable.
