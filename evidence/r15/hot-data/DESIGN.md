# Bounded data operations in the existing hot runner

Status: **approved design implemented; host correctness and linked SH-2 size gates pass; native full-audio timing pending.**
The original proposal below was approved before production. The shared fallback was resolved at `37f255a`, imported as `02f1114` on this isolated worktree. Control-v2 still regressed in native timing; this combined candidate is not adopted. Its mandatory absolute speed baseline is integrated `93c0700` (74,468 ms for ticks 600–1200), in addition to the control-v2 comparison.

The mapped-memory stage remains unchanged. The only production modification is `src/native_hot_control.inc`; board routing, core, palette and video files are unchanged.

## Decision and size limit

Extend the existing `native_hot_run` transaction loop with MOVE/MOVEA, BTST and
CMPI. Reuse its local PC, remaining cycles, numeric fault-PC latch, last-valid bit,
PPC/IR tracking and final `native_kernel_finish`. Keep original native priority at
every subsequent instruction. Do not add a second executor, per-PC generated
bodies, decoded-code cache, persistent continuation or changed callback contract.

The incremental gate is **at most 4,096 additional text bytes and 256 read-only
data bytes**, measured against the corrected control-only ELF. No new BSS, heap
allocation or address table is permitted; reuse the existing runner counter. Use scalar operand value/address
locals; do not introduce the generic 20-byte EA aggregate. Inspect the runner's
actual local frame and per-iteration spills after linking. Its current control
frame saves eight words and reserves 52 bytes; do not hide increased register
pressure behind total text size. Any additional frame/spill growth requires a
concrete native benefit and remains visible in the comparison receipt.

Only start production after the selector fix is isolated. The present control
candidate duplicated four eligibility/fetch/decode tails in `board_fuse_step`,
growing the selector from 644 to 1,428 bytes and introducing an unconditional R9
save. Performance_trace is resolving that shared-tail layout. This data extension
must use the corrected single fallback entry, with cheap opcode classification
before entering the large runner; unsupported opcodes must not acquire a new
unconditional data-handler call or full EA preflight.

## Coverage, measured without guest changes

A private core copy records opcode-boundary registers and counters without
installing observers or invoking extra guest bus operations. It reproduces every
one of the retained 3,614 PC counts and all 23 canonical play-v1 files: 1,200 event
rows, usage and 21 snapshots. Every observed dynamic-guard rejection bit was zero.
The 600–1200 window contains 816,844 generic instructions before hot control.

| Family | Observed | Admitted by this bounded proposal | Remaining |
|---|---:|---:|---:|
| MOVE | 145,083 | 121,042 | 24,041 |
| MOVEA | 17,625 | 17,505 | 120 |
| BTST | 70,680 | 67,666 | 3,014 |
| CMPI | 28,710 | 21,233 | 7,477 |
| **Total** | **262,098** | **227,446** | **34,652** |

The extension covers 27.84% of the original residual trace and 57.85% of generic
instructions left after the control whitelist. Including control, 651,116 of
816,844 instructions are eligible (79.71%). These are coverage counts, not speed.

| Priority-preserving trace model | Control only | Control plus bounded data |
|---|---:|---:|
| Eligible opcodes | 423,670 | 651,116 |
| Runner entries / bursts | 219,074 | 157,712 |
| Mean opcodes per burst | 1.934 | 4.129 |
| Maximum observed burst | 11 | 36 |
| Between-opcode dispatches removed | 204,596 | 493,404 |
| Predicted next-PC / cycle mismatches | 0 | 0 |

The original native entry table, observed intervening native progress, slice
boundaries and signed cycle residue all break chaining in this model. It does
not assume that adjacent whitelisted PCs can bypass a native body.

The trace precedes the separate idle-wait coalescing change. The actual control
candidate profile independently retires exactly the predicted 423,670 control
instructions and preserves original native counters. Final integrated cadence
must still be measured on the same full-audio windows.

## Operand boundary

Admit only canonical, completely bounded ROM reads and work-RAM reads/writes
(`0x184000..0x187fff`). Word/long addresses must be even; byte lanes remain guest
big-endian. Exclude high aliases for this narrow board-owned tranche. No video,
palette, sprite, protection or other device accesses are included. ROM writes
always decline. These constraints are checked before any architectural mutation.

Supported source/value forms are Dn, An where valid for the family, `(An)`,
`d16(An)`, brief `d8(An,Xn)`, absolute long and immediate. MOVE destinations are Dn,
An for MOVEA.W/L, `(An)`, `d16(An)` and absolute long; supporting indexed
destinations is unnecessary for observed coverage and can remain rejected.
BTST/CMPI destinations are Dn or the corresponding supported read-only memory
forms. Reject postincrement/predecrement, absolute word and PC-relative operands
in this first tranche, as well as reserved/illegal encodings.

The omitted auto-update forms add only 1,454 otherwise eligible instructions
(0.178% of the original residual trace). Their source/destination alias and
partial-fault commit complexity is therefore deliberately outside this stage.
Indexed reads are worthwhile: including them adds 17,071 eligible instructions
and raises combined coverage from 77.62% to 79.71%; 11,411 are MOVEA.L table reads.

Dominant addressing forms:

- MOVE sources: abs.L 60,647; Dn 30,257; d16(An) 29,562; immediate 12,115;
  (An) 5,514; brief indexed 4,496. Destinations: Dn 79,753; abs.L 45,898;
  d16(An) 12,806; (An) 4,372.
- MOVEA sources: indexed 11,411; abs.L 1,800; immediate 1,212; An 1,191;
  (An) 1,074; d16(An) 733. All observed MOVEA operations are long.
- BTST destinations: abs.L 45,501; d16(An) 9,275; (An) 8,582; Dn 7,322.
  The bit number is immediate in 70,080 cases and a data register in 600.
- CMPI destinations: Dn 10,568; abs.L 9,211; d16(An) 3,818; (An) 3,705;
  brief indexed 1,356; postincrement 52 (excluded).

Ordinary-memory exclusions total 33,198 instructions: 12,026 MOVE device reads,
3,645 MOVE device writes, 7,088 MOVE video writes, 7,425 CMPI device reads and
3,014 BTST device reads. No memory uncertainty is converted into eligibility.

## Transaction and metadata

Extend only the frozen runner's operation-kind switch and its small classifier.
MOVE occupies major nibbles 1/2/3; BTST must distinguish static/dynamic encodings
from MOVEP and modifying bit operations; CMPI must reject size code 3 and illegal
addressing forms. The all-opcode frozen test is the first guard against accidental
whitelist expansion.

For each candidate, preflight complete instruction extensions from immutable ROM,
decode the scalar source value, then preflight destination storage. Reading a
preflighted ordinary source is side-effect free; no CPU field or destination word
changes before all required checks succeed. No source form in this tranche
changes an address register while decoding. Keep only scalar value/address and
size information rather than a general EA object. Reuse the existing plain-read,
plain-write and flag helpers where their emitted shape remains compact; the
narrow canonical guard must precede their broader address dispatch.

The handler updates live architectural registers, CCR and work RAM, then gives
`next`, `next_fault`, `valid` and `cost` to the existing common commit. A rejected
candidate breaks before mutation; if earlier instructions retired, the common
finish publishes only that prefix. The interpreter then owns the rejected
instruction, including partial faults, observers and all device effects.

- MOVE.B/W preserve the untouched high bits of a data-register destination.
  MOVEA.W sign-extends to 32 bits; MOVEA preserves all flags. Ordinary MOVE updates
  N/Z, clears V/C and preserves X and SR upper bits.
- MOVE's successful fault-PC latch must match the core even when no fault can
  occur here: source memory sets its resolver latch; a memory destination
  overrides it with `pc_after_source + 2`, plus another 2 for an abs.L destination
  with Dn/An source. Register destinations retain the source latch/valid state.
- CMPI fetches one immediate word or two long words before destination EA
  resolution. Its destination-memory latch starts at that advanced cursor.
  Preserve X; update N/Z/V/C from masked subtraction, including signed overflow.
- BTST changes only Z. Capture the dynamic bit number before any update; use
  modulo 32 for Dn and modulo 8 for memory. A 32-entry 128-byte bit-mask table is
  an optional explicit way to avoid a variable-shift helper on SH-2, subject to
  the same size and native gates.
- For admitted MOVE forms, charge exactly `4 + source_EA + destination_EA`.
  CMPI adds immediate cost (4 or 8), destination EA cost, and base 4 (6 for long
  Dn). BTST costs 10/6 for immediate/dynamic Dn, or 8/4 plus byte EA for memory.
  Use the existing numeric fault latch rules, not merely architectural registers.
- The whitelist cannot change SR interrupt masks, trace/STOP state or devices.
  A data operation may change A7; every following control instruction continues
  to inspect the live real stack and its target. Preserve original native first
  refusal and one-instruction budget overshoot exactly as in the frozen loop.

## Actual SH-2 cost being removed

The assembly was recovered from an ELF byte-identical to the executed mapped
candidate (`a0a7ce3183e34c0582053c91452614cc641fd813b382ed5f9a65175336a5f5e5`).
This establishes emitted structure, not host-time or per-opcode cycle estimates.

| Generic function | Saved words per call | Extra local bytes |
|---|---:|---:|
| MOVE/MOVEA handler | 8 | 68 |
| Scalar value EA | 7 | 0 |
| Destination address EA wrapper | 2 | 0 |
| Aggregate EA resolver | 7 | 20 |
| BTST handler | 4 | 0 |
| CMPI handler | 5 | 0 |
| Compare flag helper | 2 | 0 |
| Checked ROM fetch | 0 | 0 |

A valid MOVE with a non-auto-update destination enters all four MOVE/EA functions,
even for Dn-to-Dn. Their prologues save 24 words and epilogues restore 24 words:
192 bytes of stack traffic per opcode before extension/data accesses and the
shared sliced owner are counted. It also builds a destination EA aggregate and
walks generic size/mode/fault logic. The new mapped bus has already shortened
individual data accesses; it does not remove this handler/EA/dispatch cost.

The proposed runner uses one frame per measured burst, keeps PC/cycles/fault
metadata locally and computes only admitted operand forms. Longer bursts also
amortize the existing 84-byte control-runner entry frame. Actual code shape and
native total time, rather than theoretical coverage, decide whether that saves
work after the fallback-wrapper correction.

## Concrete RED then GREEN plan

1. Add a separate focused test using the independent R14 oracle objects already
   used by hot control. Before implementation, require real data-family retirement
   for one admitted case of every family, width and mode; complete-state parity
   must already pass, and activity must fail RED. Use a one-cycle positive budget
   with a single data opcode and the existing runner counter: the opcode consumes
   the budget, so a later control instruction cannot satisfy the activity check.
   Require exactly one genuinely retired data opcode, with no new persistent counter.
2. Compare every 16-bit opcode against the frozen interpreter with representative
   register, indexed, boundary, invalid-mode and observed/unobserved fixtures.
   Compare complete CPU except jmp_buf, RAM/devices/generations, event sequence,
   signed cycles and exact last metadata. Sweep all Dn/An selections, byte/word/
   long sizes, both index banks and word/long signed indexes.
3. Exercise both ROM/WRAM ends, odd and high addresses, cross-boundary longwords,
   source/destination overlap and same-register combinations. Unsupported auto-
   update forms and MMIO must perform no speculative CPU/RAM mutation and must
   preserve original partial-fault callback ordering through fallback.
4. Use MOVE→CMPI→Bcc and BTST→Bcc chains; MOVEA to A7 followed by JSR/RTS; data
   writes to a real return slot; and compound memory-to-memory moves. Sweep every
   budget through each sequence, including zero and negative debt, exact final
   cost and one-op overshoot. Test every observer/callback guard, IRQ/NMI/trace/
   STOP/model rejection and native entry/decline boundary.
5. Run the existing affected C gates and canonical quiet play-v1. All 1,200 event
   rows, usage and 21 snapshots must remain exact; original native counters must
   retain their priority. Validate predicted new data retirement against actual
   fallback counts, so universal fallback cannot pass.
6. Link the corrected control baseline and data candidate with exact native flags.
   Check the +4 KiB/+256-byte bounds, frame/spill shape, heap layout and absence of
   newly duplicated selector tails. Parent runs the same four full-audio windows
   and audio/video checks. Adopt only with improved total native interval timing;
   no compiler flag, host timing or coverage count substitutes for this gate.

Evidence: `coverage.json`, `provenance.json`, `sh2-shape.json`,
`assembly-mapped-integrated/identity.json`, `profile_data.py` and `analyze_data.py`
in this directory. The compressed observation stream is reproducible and remains
private diagnostic evidence. No BIN/CUE or publication is included.
