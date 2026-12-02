# R15 remaining-cost sample

This is an instruction-pointer sampling diagnostic of source `801c654`, not a
release-speed measurement. The control and sampled builds omit audio to make
space for three guarded 81,920-byte histograms. Production full-audio timing
remains in `../timing/integrated1.json`.

The unchanged SDK's public sampling interface was used at 48 FRT ticks.
20,480 bins cover the entire application text. All histogram guards, input
immutability, layout checks, native acceptance and four guest digests passed.
A debug sidecar was relinked from the exact objects; its raw executable bytes
match the sampled executable exactly. The receipt records that check.

Sampling overhead is 8.44% in the title window, 8.47% in transition and 8.69%
in active gameplay. It therefore ranks remaining costs; it cannot be read as
precise production CPU percentages. Higher-priority or same-priority IRQ work
that blocks the sampler, including VBlank audio processing, is not represented.

In the 600–1200 window, 1,301,250 samples place 38.54% in exact interpreter
symbols, 22.41% in native families, 5.33% in dispatch/guards and 5.30% in board
bus/protection symbols. A further 8.34% is inside the frame function containing
inlined board/video work; 7.94% cannot be assigned safely across symbol edges.
The report also retains qualified midpoint/inline source estimates.

These findings motivated mapped ordinary-memory access, a bounded common
instruction runner, and experiments in native helper inlining. Each still
requires independent full-state validation and full-audio total-time timing.
