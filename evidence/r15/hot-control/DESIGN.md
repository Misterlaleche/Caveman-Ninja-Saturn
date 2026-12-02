# R15 checked control-instruction runner

This stage is a candidate for native measurement. The original cadence goal
remains `375000/6439` completed game updates per second. Host instruction
coverage does not establish a Saturn speed improvement, and this stage does
not authorize a BIN/CUE delivery.

## Observed opportunity

The original 1,200-update play-v1 input route was run with all native flags
enabled and without an instruction callback. A private core probe observed
only the ordinary instructions left after existing native dispatch. In the
gameplay window `600 <= board.ticks < 1200`, 423,670 of 816,844 remaining
instructions (51.8667%) are the control classes below. All of those observed
instances satisfy the proposed address guards. There are 1,652 distinct PCs;
the distribution does not support a single-PC loop translation.

| Class | Observed instructions |
| --- | ---: |
| Conditional branch | 139,604 |
| JSR | 76,442 |
| RTS | 75,463 |
| NOP | 53,740 |
| LEA | 37,511 |
| MOVEQ | 23,783 |
| BRA | 6,779 |
| DBcc | 4,488 |
| BSR | 3,600 |
| JMP | 2,260 |

Breaking a burst before each existing native entry gives 219,074 bursts,
an average of 1.934 instructions and a maximum of 11 on this route. Of the
eligible instructions, 4,492 begin at a known native entry after that native
routine declines. Those instructions remain eligible only after the original
dispatcher has had its turn. Coverage is recorded in `coverage-before.json`.

## Execution boundary

`native_hot_control.inc` is compiled only with both `CN_NATIVE_ROUTINES` and
`CN_SLICE_EXEC`. A small opcode selector is offered after the unchanged native
priority chain, including when a matching native declines. The runner is
enabled only inside a trusted board slice and when the native routine,
function and body runtime toggles are enabled. The established slice scope
already proves the six memory callback identities, interrupt acknowledge
identity and absence of observer/reset/TAS/illegal callbacks. The runner
checks live model, trace, STOP, IRQ, NMI and transient operand/fault guards at
entry. It does not cache caller-owned state across slices.

Only this closed whitelist runs in the burst. It cannot change interrupt
masks, trace or STOP state, invoke a callback, or access device registers.
Instructions that can change those properties return to the interpreter;
eligibility is checked again when a later burst is considered. The board
continues to own all scanline/IRQ boundaries. Each positive residual budget
executes its final instruction in full, including the original negative
overshoot. No guest cycles, clock, update or IRQ boundaries are omitted.

Instruction words and taken control targets must be aligned canonical
original ROM addresses. Any extension words must fit completely in that ROM.
JSR/BSR pushes and RTS reads require a complete aligned longword within
canonical work RAM `0x184000..0x187fff`. High aliases, odd or boundary-crossing
addresses, MMIO, unsupported opcodes and unsafe targets fall back before the
current instruction mutates anything. A false conditional branch may retain
an odd target because no target access occurs. LEA may produce arbitrary
32-bit addresses because it performs no memory access.

All seven legal 68000 control EA forms are implemented: `(An)`, `d16(An)`,
`d8(An,Xn)`, absolute word/long, `d16(PC)` and `d8(PC,Xn)`. Index word/long
selection and sign extension follow the frozen core; no later CPU's indexed
format is inferred. The code reads the current ROM bytes at execution time.
There is no decoded-ROM table, a per-PC translated-code cache or a retained
return continuation.

## State and faults

`native_hot_run` keeps local `pc`, remaining cycles, last instruction address,
IR, fault-PC value and its valid bit. Each handler computes/preflights its
next state before the first register or RAM mutation. Registers, CCR and
physical stack words remain live and authoritative. In particular, a callee
may replace its caller's return slot; RTS reads that changed RAM value.

After each completed opcode, the local instruction metadata advances. The
burst ends on budget exhaustion, an existing native entry, unsupported opcode
or unsafe instruction. `native_kernel_finish` publishes exactly the last
completed instruction's metadata and normal successful-instruction state.
If no instruction completed, the runner returns without changing state.
Rejected faulting instructions execute in the original interpreter with its
original stack-write, fault, exception and cycle ordering. No fault path is
reimplemented here.

## Test-first evidence

`tests/test_native_hot_control.c` links a separately compiled, symbol-renamed
core frozen at R14 revision `3ee4502f5f01e6c414231c8548fe4e6e8e5e9c6e`.
`oracle_m68k_execute` is independent of the current core and board dispatcher.
The fixture compares complete CPU state (excluding only opaque `jmp_buf`
storage), board, device, map-generation state and callback event order.

Before implementation the mixed control-chain fixture matched every state
byte but retired zero hot instructions, failing its minimum activity check.
That meaningful RED result is retained in `red.log`. The implementation now
passes 85,181 complete-state cases, with 19,174 active cases and 67,842 hot
instructions retired (`green.log`). Coverage includes:

- Every one of the 65,536 opcodes, and explicit activity checks for each
  admitted family.
- All branch conditions/CCRs, short and word displacements, counter wrap,
  all control EA/index forms and A7 operand/stack overlap.
- Budgets 0–752, positive/negative prior debt, self-calls and unsupported
  SR/trace/STOP instructions between bursts.
- Canonical RAM edges, high aliases, odd addresses, ROM-end extension words,
  invalid fetch PCs, MMIO and unsafe targets, including fault fallbacks.
- Physical return-slot replacement by an ordinary guest memory instruction.
- Twenty-four callback/CPU guards, caller callback/ROM replacement between
  slices, observer end-timeslice behavior and nested observed execution.
- Explicit handoff to an existing sprite RTS native, and checked fallback
  after that same native declines an unexpected return target.

All 651,459 existing native/slice cases pass with the four production flags.
The dispatch activity test adds 5,274 passing checks, and all 16 combinations
of native/routine/poll/slice compile gates build with warnings as errors.
Exact commands and results are retained alongside this document.

## Replay and actual execution coverage

Native-on play-v1 from reset matches the independent observed interpreter:
all 1,200 event rows, usage and 21 snapshots. Only observer accounting is
excluded from snapshot comparison. The event stream itself is byte-identical.

| Completed update | Full-state digest |
| --- | --- |
| 300 | `8dbd1df5` |
| 360 | `9c541f1d` |
| 600 | `f04ead09` |
| 1200 | `5f56553d` |

The implemented runner's private no-observer profile retires exactly 423,670
hot instructions over updates 600–1200, leaving 393,174 generic instructions.
The existing native counters are unchanged. This confirms the predicted
execution coverage and priority; it is not a performance measurement.

An independent static review found no blocker and separately checked all 256
condition-table entries. Its source hashes and qualified scope are recorded
in `independent-core-review.json`. Final SH-2 text growth must be at most
8 KiB, and adoption requires root's identical full-audio native benchmark.
Those size and timing gates are pending in this implementation commit.

## Reproduce the focused test

The ignored `data/regions/maincpu.bin` alias must already refer to the original
program. Original program/audio assets are not part of this change. The
frozen oracle objects are created from the revision and symbol-renaming
procedure recorded in `oracle-provenance.json` and the core stage's
`tests/run_core_differential.py`. With those independently compiled objects:

```sh
cc -std=c11 -O2 -Wall -Wextra -Werror \
  -DCN_NATIVE_ROUTINES=1 -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 \
  -DCN_SLICE_EXEC=1 -I src tests/test_native_hot_control.c \
  src/core/src/m68k/*.c /path/to/frozen-differential/oracle_*.o \
  -o /tmp/cninja_hot_control
/tmp/cninja_hot_control
```

The fixture includes `board.c` and must not separately link it a second time.
`--red` runs just the required-activity fixture used before implementation.
