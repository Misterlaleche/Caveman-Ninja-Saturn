# Rejected coordinate semantic block

The candidate at local commit `40a9b05` is not part of production. Its complete
source/test patch is retained in `candidate.patch`; the comparison base is
`93c0700`. The experiment removes intermediate bookkeeping inside the exact
eight-opcode coordinate sequence, preserving the original instruction tails.

The initial RED run compared 12,744 complete states successfully but failed the
required block-activity assertion. After implementation and independent static
review, the focused fixture was extended to cover every effective budget and
explicit final Z/borrow cases. The final 12,942 cases pass with 3,195 actual block
executions. The existing 84,912 routine cases and all 23 canonical replay files
also pass. Production source stayed unchanged after its static review.

All four native digests and native acceptance pass. Nevertheless, the title,
transition and active-gameplay total times all regress slightly. The 600-update
gameplay window increases from 74,468 to 74,628 ms. The change is rejected; no
claim of speed improvement follows from state parity or fewer internal steps.

`independent-review.json` distinguishes static inspection from execution and
records the test follow-up. The initial/final test counts differ intentionally.
The generated translation manifest identifies the exact offline inputs; it does
not replace the repository's historically absent R09 manifest.
