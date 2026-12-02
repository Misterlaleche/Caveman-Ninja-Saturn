# R15 core work — checked ROM fetch, scalar EA and mapped data bus

Baseline: published R14 `3ee4502`. Own only core files and focused tests.
Parent plan: `docs/superpowers/plans/2026-12-02-cadence-recovery.md` in the
integration worktree. No BIN/CUE deliverables; all native builds are private
measurements until original cadence is restored.

## Assembly evidence and timing hypothesis

The exact R14 final LTO objects were relinked with `-save-temps -fverbose-asm`.
The resulting ELF is byte identical to the executed benchmark ELF, SHA-256
`68fe7ce0ddfea1ead06d302b686b1413e456690c8e4c8fac15ecefbd0644aef2`.
The sidecar and command are under `host_tools/r15-core/assembly-baseline`.

`m68k_fetch` saves six SH-2 callee-saved registers plus PR on entry even when
all direct-ROM guards pass. Its common path inherits the register pressure
and prologue of the full callback/fault body. Stage 1 outlines the unchanged
bus body as a non-inlined fallback. The public fetch retains each original
scope/reader/observer/address/bounds check in the same order. No trust is
cached, no observer is skipped, no guest state or cycle charge is changed.

The qualified R13A native profile attributes 6.63% of sampled gameplay PCs
to this symbol. The new R14 residual trace reports 816,844 interpreted
instructions in 600 updates. Reducing the per-word fixed cost is a broad
interpreter improvement hypothesis; native full-audio total time decides
adoption. This cannot by itself establish the original cadence target.

`m68k_calc_ea_ex` also initializes and returns a 20-byte aggregate even when
callers need only one scalar. Stage 2 will derive scalar value/address APIs
from the same resolver, retaining all fault metadata, memory ordering and
cycle effects. It will be a separate commit and native measurement.

## Verification ledger

Stage 1 RED: `tests/check_sh2_rom_fetch.py` on exact baseline LTO assembly
requires no more than one unconditional callee-saved register spill before
the common-path branch; baseline has six. This is a static performance gate,
not a cycle or native-speed claim. Existing ROM bus, ROM fetch, sliced
execution and IRQ tests are semantic gates and must remain green.

Stage 1 GREEN: exact SH-2 final LTO now has zero unconditional callee-saved
register spills in the direct-ROM fetch path. ROM bus 11,097 checks, sliced
execution 99,833 checks, IRQ 49,347 checks/5,205 checkpoints and ROM fetch
contract all pass. All 23 canonical replay files (1,200 event rows, usage,
21 snapshots) are byte identical to frozen R14. See `fetch-validation.json`.
Stage 2 RED: 16,128 aggregate/scalar complete-state fixtures were identical,
but the baseline failed the required scalar-API activity check (zero calls).
Stage 2 GREEN: all 16,128 scalar calls passed against both the retained
aggregate API and independently linked frozen R14 aggregate functions.
The frozen-core complete-opcode differential passed 1,572,864 cases (every
16-bit opcode, twelve fixtures, single-step and sliced-ROM execution).
Fixtures include every EA mode/register, invalid encodings, aliases, odd and
out-of-range accesses, failed callbacks, observer sequences, trace/IRQ and
68000/68010 profiles. CPU state excludes only the host recovery jmp_buf;
memory, cycle residue, event ordering and direct-ROM counts also compare.

The resolver body is unchanged and remains the one source of addressing-mode
side effects. Scalar value consumers include MOVE, source-to-register ALU,
ADDA/SUBA, CMP/CMPI, MUL/DIV, TST, BTST, CHK and moves to SR/CCR. Scalar address
consumers include LEA/PEA/JSR/JMP and MOVEM. Read/modify/write destinations keep
the aggregate API. The full public CPU context layout and execution APIs do
not change.

Stage 2 existing ROM-bus/sliced/IRQ/native-routine gates and the canonical
1200-update/23-file replay all pass. The exact final SH-2 LTO link uses 1,304
more text bytes than fetch-only, 28 fewer BSS bytes, and the same JO_WORK start
and end (no allocator boundary movement in this diagnostic link). New scalar
helper returns use the normal scalar ABI instead of hidden aggregate result
storage. Checked ROM fetch remains the zero-spill leaf. See
`ea-validation.json`; native timing remains a separate adoption gate.
Stage 1 canonical 1200-update every-frame/snapshot parity: passed.
Fetch native full-audio gate: parent reported all exact digests and native
checks pass. Gameplay 600–1200 elapsed 90,815 → 88,597 ms, logic 126.453 →
122.477 ms/update, 6.6068 → 6.7722 updates/s; root adopted fetch as `e471572`.
This is a roughly 2.5% interval gain, not original cadence. Source report:
`host_tools/r15-windows-fetch/benchmark_report.json`.

EA native full-audio acceptance: all exact digests and native checks passed.
Gameplay 600–1200 elapsed 88,597 → 87,438 ms, 6.77224 → 6.86201 updates/s;
root adopted scalar EA as `f712f85`. Source report:
`host_tools/r15-windows-ea/benchmark_report.json`.

## Stage 3: opt-in ordinary data mapping

The unchanged public data helpers preserve the old callback/fault bodies as
non-inlined fallbacks. A new execution entry,
`m68k_execute_sliced_mapped_bus`, extends the existing immutable-ROM promise
to ordinary data reads and takes one explicit host-native-u16 RAM descriptor.
It validates guest range, host alignment, non-wrapping storage and exclusion
of CPU/descriptor/ROM aliases once per call. Invalid descriptors take the
original `m68k_execute_sliced_rom_bus` entry. The caller must promise that its
current data callbacks implement these exact ordinary mappings without bus
effects inside complete aligned accesses; this is an opt-in API, not a claim
that arbitrary callbacks are pure. CPU context layout stays unchanged.

An admitted data access checks the current relevant width callback identity,
FC/wait/instruction/PC observers, alignment and complete range. Nothing caches
observer eligibility. A callback that installs an observer or changes a data
callback partway through an instruction forces the next affected access down
the old path. Byte lanes keep guest big-endian order over host-native words.
Long reads/writes access the high word then the low word; the existing
predecrement instruction code retains its separate low-word-first stores.
Odd, crossing, MMIO, unmapped and ROM-write accesses enter the old body before
any mapped access mutates state, so partial faults keep their original order.
High guest-address aliases are admitted after the same 24-bit mask used by
the original helpers before invoking callbacks; callback semantics therefore
see the same address. Rejected accesses still carry their original raw
address into the fault path. Focused and frozen-opcode fixtures compare high
aliases explicitly. Successful mapped accesses reproduce the callback-completion state without
changing architectural metadata, cycles or direct instruction-word counters.
The private descriptor lives outside CPU context for one call and is restored
on every ordinary return, including guest-fault recovery inside the slice.
The existing same-CPU non-reentrancy contract remains in force; a distinct CPU
can execute recursively with an independent scope.

Private host instrumentation over the exact 600–1200 play-v1 interval counts
536,659 eligible ordinary data accesses out of 570,457 total (94.08%): 34,951
ROM reads, 297,580 RAM reads and 204,128 RAM writes. The profile reproduces all
23 frozen-R14 replay files. The newer integrated SH-2 profile ranks interpreter
helpers at 38.54% and board bus functions at 5.30%; it is a no-audio rank sample
with 8.69% sampling overhead, not a speed measurement. These establish the
optimization opportunity. Native full-audio total elapsed time remains the
adoption gate. Source evidence: `host_tools/r15-core/data-bus-profile` and
`host_tools/r15-sh2-profile/profile_report.json`.

Stage 3 RED: the old API matched all 14,433 complete-state fixtures but failed
the required data-bypass activity assertions (zero mapped entries). Stage 3
GREEN: 18,223 focused checks pass with 18,573 mapped invocations. An additional
frozen-R14 sweep covers every 16-bit opcode across eight mapped, odd, boundary,
alias, observer and IRQ fixtures, producing 542,511 mapped checks in total.
The independent old-API complete-opcode gate still passes 1,572,864 cases and
the scalar-EA gate passes 16,128. Comparison includes the complete CPU except
jmp_buf, whole board/device memory, map generations, cycle residue, event
order and direct instruction-word counters. The focused fixtures additionally
cover per-width callback replacement, observer installation from MMIO and IRQ
callbacks, nested distinct CPUs, invalid host/guest aliases, context lifetime,
null ROM/descriptors, and partial longword faults with pre/post address updates.

A private board copy applies only `mapped-board-integration.patch`; production
board.c remains unchanged in this commit. The patched copy passes ROM bus
11,097, sliced execution 99,833, IRQ 49,347 (5,205 checkpoints), and native
routines 84,912 complete-state cases. Its canonical 1,200-update play-v1
replay matches all 23 frozen-R14 files exactly. Frozen-oracle and replay
receipts are under `host_tools/r15-core/mapped-frozen-differential` and
`host_tools/r15-core/mapped-integration`. Exact SH-2 assembly/code size and
parent-owned native timing are separate final gates.

Root static review found no blocker in ranges, complete accesses before
mutation, per-access callback/observer guards, byte/long ordering, scoped
lifetime or fallback. This review inspected the source and tests; it was not
an independent execution of the test suite or a native timing result.

Stage 3 exact SH-2 LTO output: all six checked data wrappers are leaf functions
with no stack pushes or subroutine calls; failed guards tail-jump into the old
bus body. Each of the six generic body symbol sizes equals its pre-mapping
size. The isolated link adds 1,256 text bytes and 32 BSS bytes relative to
fetch+EA, while JO_WORK remains at the same start and extent. This is an
assembly/space result, not a speed claim or a prediction of the final
integrated allocation boundary. The source/ELF/replay hashes and full checks
are recorded in `mapped-validation.json`. Native full-audio adoption remains
parent-owned and pending.
