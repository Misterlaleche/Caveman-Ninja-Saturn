# Display-coordinate semantic block experiment

The fresh SH-2 sample attributes 8.99% of contained instruction-pointer samples
to the existing native-routine entry, including its generated body. Forcing
all shared helpers inline did not improve full-audio total time and was
rejected. This experiment instead removes intermediate work within the exact
eight-instruction straight-line coordinate sequence at 0x3118 through 0x3138.

The existing ROM signatures and live native-execution guards remain the entry
authority. The block additionally requires an even A0 and all object bytes
through offset 0x33 inside ordinary work RAM. It requires remaining budget
greater than 84 cycles, so the eighth instruction begins under the original
per-instruction rule; its exact total is 96 cycles, including permitted final
instruction overshoot. Every shorter budget or rejected operand retains the
existing generated instruction path.

The block preserves operation order when object fields alias the global scroll
words: X is written before either Y operand is read. Only D1's final low word
changes; its upper word is retained. The final CCR keeps X from the Y
subtraction and N/Z from the final MOVE.W, with C/V clear. PC/PPC/IR, the last
fault-PC value/validity, retired instruction count and cycle residue are
published exactly as the existing path. No guest state or timing is skipped.

RED/GREEN full-state comparisons must cover every budget at the block boundary,
all eight resumable instruction PCs, all CCR values, carry/sign/zero cases,
ordinary RAM edges and aliased object/scroll fields. Existing guarded routine
tests and canonical replay remain required. Adopt only if the exact full-audio
Saturn windows improve; no BIN/CUE is a deliverable from this experiment.
