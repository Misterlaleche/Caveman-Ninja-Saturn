# Bounded native tails for the adjacent-object ordering pass

## Measured scope

The private no-observer trace of rejected coordinate revision `40a9b05` is
identical to the independent interpreter's 1,200 event rows, usage and 21
snapshots. It counts actual generated-native execution after higher-priority
fusions, not the historical R07 instruction profile.

During gameplay updates 600–1200, the existing sort fast helper receives
45,600 calls (76 comparisons per update). It completes 30,647 comparisons,
advances 1,462 prefixes and declines 13,491 solely because the current slice
has insufficient budget: 8,387 at 138 cycles or fewer and 5,104 at 139–226.
No address, object-index or pointer-table rejection occurs on this route.

The ordering family then occupies 30,538 generated-routine entries and
409,555 instructions, 43.51% of the generated-native workload. Excluding its
four setup instructions leaves **29,938 entries and 407,155 instructions**
inside the 30 resumable PCs from `0x25d24` through `0x25d74`. Equal primary
keys take the longer secondary-key route in 12,950 of the 13,491 generated
comparisons. These are the target; the small setup prefix is unchanged.

The final baseline SH-2 generated routine occupies 36,088 bytes and saves
R8–R14/PR plus 12 bytes of local stack space at entry. Its memory/flag helpers
are already inlined. The sort tail performs 163,252 source-level memory
preflights, 284,909 logical-flag evaluations and 41,394 arithmetic-flag
evaluations in this window. These counts are not SH-2 cycle estimates.

By comparison, the coordinate experiment executes only 4,604 blocks,
covering 36,832 instructions (3.91% of generated-native instructions), while
retaining that large routine's entry/exit. Its routine grows by 520 bytes and
keeps the same stack frame. Native timing rejected that experiment. Neither
coverage nor the code layout by itself establishes the cause of its small
timing regression.

## Production ownership and scope

Implement in isolated `perf/r15-sort-tail`, based on adopted root `7ac876d`.
Production ownership is `src/native_sort.inc` and a narrow `src/board.c`
selector hook. The core, hot-data runner, renderer, clocks, scanline scheduler
and generated routine source remain untouched. This stage is a **bounded
partial-sort executor**, not a replacement sorting algorithm or a complete
pass performed without yielding.

`fuse_native_object_sort()` retains first refusal at `0x25d24`. Only after it
declines does the new `fuse_native_sort_tail()` run. At other recognized sort
PCs it is offered before the generated routine. It returns at budget
exhaustion, at `0x25d76`, or **before the back edge re-enters `0x25d24`**.
That preserves the original bulk helper's next first refusal and its existing
iteration counter exactly.

The new path belongs to `CN_NATIVE_BLOCKS` and `native_blocks_enabled`.
Disabling blocks must disable it even when routines/kernels are enabled.
Disabling routines or kernels must not disable an independently enabled
block family. Thus R09 tests that disable blocks still exercise their
generated native instructions and counters. A private unsigned
`native_sort_tail_instructions` counter records only this path's actual
retired instructions; the old block/routine/kernel counters are not credited
with work they did not perform. Reset it in the existing sort preparation.

In production builds the existing routine bitmap already admits every target
PC. Only builds with blocks enabled and routines compiled out require the
early selector to additionally admit `native_sort_tail_entry(pc)`. This
predicate recognizes exactly the 30 original instruction starts, rejects
odd/high aliases, and excludes extension words. The narrow range hook is
after all existing higher-priority native routes and before generated routines.

## Guard and transaction contract

Entry requires the original full sort code signature, positive residual
budget, enabled blocks, 68000 model, no STOP/trace/NMI/eligible IRQ and the
existing trusted board callback contract. Require transient operand-program
and fault-word state to be clear. An observed/untrusted path must retain the
full callback checks; no caller-owned identity or memory validity survives
the function call. The admitted instructions cannot change interrupt masks,
invoke callbacks or access devices.

The executor owns local register values, SR/CCR, current PC, last PPC/IR,
numeric fault-PC/validity, remaining cycles and retired count. Original RAM
stores are committed in instruction order. Successful state is published once
on exit, including the normal successful-instruction transient resets. If the
next operation cannot be proved safe, publish only prior completed operations
and let the unchanged generated/interpreter path execute that operation. If
none retired, return zero with no CPU, memory or device mutation.

All pointer-table reads must be complete aligned longwords in canonical ROM;
all object key/list reads and writes must fit canonical work RAM. Actual
effective addresses include the original signed word index and unsigned
32-bit wrapping arithmetic. Odd/high aliases, ROM-end crossings, MMIO and
unmapped operands decline before the first mutation of the current operation
or grouped phase. The live table bytes are read again when the original code
would use them; no original 128-byte object layout or cached object pointer
is assumed. A safe pointer-table mutation remains executable with its new
values; an unsafe one falls back.

There is no guest stack or return instruction in the admitted range. The RTS
at `0x25d76` remains with its existing owner. No continuation is retained after
the executor returns.

## Aliases and live register lanes

Both list bytes are read before the comparison's first store. The A2 and A3
stores remain two ordered byte writes, preserving the other byte of each
word, including when both bytes share one word or pointers alias. Postincrement
occurs at the original MOVE.B instruction. Later stores/iterations see those
actual writes. Keys must not be cached across adjacent comparisons; a changed
table may point an object key into the list area.

D1's MOVE.B/SWAP sequence retains all untouched lanes. D2/D3 word writes and
SWAP retain the original intermediate lanes at partial exits, even when entry
state did not originate from the normal prefix. The final SUBQ modifies only
D0's low byte. CMP preserves X; shifts replace it as the original does; MOVE,
SWAP and logical operations retain X while updating their own N/Z/C/V. Every
partial boundary must expose the exact flags, not only the final ordering.

## Semantic phases and exact budgets

Use a compact switch over the 30 original PCs, with grouped semantic phases
only when the remaining budget proves every included instruction begins.
Otherwise execute the exact current original instruction and continue the
same bounded executor. Each operation is still allowed its original final
negative overshoot. The maximum group cost is constant; no cycle division or
cross-scanline scheduling is introduced.

The first group is the nine-instruction index/lane prefix `0x25d24..0x25d34`:
60 total cycles, with its last instruction beginning after 48. The lookup and
primary-compare group `0x25d36..0x25d46` totals 64 cycles; the final CMP begins
after 60. The equal-primary secondary-key group `0x25d50..0x25d64` totals
62 cycles; its final CMP begins after 56. Each group requires its own entire
memory preflight before mutation, exact retained register lanes and final
metadata. Branch decisions and their 10/12-cycle costs remain explicit.

The suffix `0x25d6c..0x25d74` performs MOVE.B, SWAP, MOVE.B, SUBQ.B and BNE.
Its taken total is 34 cycles, or 32 on termination; the last branch begins
after 24. Preserve the numeric fault-PC latch `0x25d74` from the second store
and final validity cleared by SUBQ/BNE. A partial entry cannot assume that
latch was already established; carry the incoming value until the original
memory instruction replaces it. Any further phase merging needs separate
complete-state evidence and is outside the first implementation.

## Test-first and adoption gates

1. Establish a meaningful RED on unmodified `7ac876d`: the same complete
   states match the separately linked frozen R14 core, but eligible real
   resume entries/budgets retire zero new-tail instructions. No missing-symbol
   or compile-error RED is sufficient.
2. Exercise all 30 real resume PCs, reached with the frozen original code,
   every budget 0–752 and debts around exact phase/instruction boundaries.
   Include all five key-order branches, equal keys, all CCRs, D0 byte wrap,
   D1/D2/D3 lane patterns, mutated valid tables, aliasing and RAM/ROM edges.
3. Compare complete CPU except opaque `jmp_buf`, board, devices, map
   generations and callback event order. Test each signature byte, all
   observers/callback replacements, IRQ/trace/STOP/NMI, next-scanline IRQ,
   transient fault/operand state and rejection after a successful prefix.
4. Assert runtime/build gates, native priority and old counters explicitly.
   Blocks off must produce zero new activity and retain generated-routine
   activity; routines/kernels off must not silently disable blocks. The old
   bulk sort gets identical full-iteration activity on the canonical route.
5. Run focused legacy sort/tail and generated-routine gates, then canonical
   1,200-update events/usage/21 snapshots. Profile actual new-tail retirement
   without observers. Inspect exact final SH-2 size, stack frame and selector
   entry cost before root's identical full-audio native A/B.

This target is much larger than the coordinate block within the generated
routine family, but it is not a claim that it can close the overall cadence
gap alone. Adopt only after the integrated native benchmark improves against
the adopted baseline. No BIN/CUE delivery is authorized by this stage.
