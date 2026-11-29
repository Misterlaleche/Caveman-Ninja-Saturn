# Task 4 native integration re-review

**All three findings — ADDRESSED. Spec compliance — Approved. Quality — Approved.**

The FX budget gate checks that current and peak payloads are each 32-byte aligned and rounds the largest raw FX asset before reserving 16 bytes for its header and possible tail. The final fitting raw length is 131,040 and the first rejected length is 131,041. The changes keep independent historical maxima separate. The counter reader now rejects an address without an explicit 12-, 20- or 28-byte extent. The FX reader validates its 80-byte extent, then the two identity words, then the eighteen payload words.

The four changed file hashes and focused-log hash match the appended implementation report. The red/green log covers the prior false positives, adjacent capacity boundary, missing symbol extents and error ordering when only the identity words are readable. It records 21 directed tests passing, including legacy audio and build-acceptance coverage. I found no new issue in the correction. This re-review did not run the general suite or a native session.
