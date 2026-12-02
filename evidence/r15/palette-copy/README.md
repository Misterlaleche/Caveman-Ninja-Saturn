# Bounded WRAM-to-palette copy candidate

## Scope and current status

This isolated candidate starts at `7a3c86bcf04ce8d3c02e47b1942a3f97ca665834`,
whose production matches the adopted word-clear baseline. It accelerates only
one complete original iteration at PC `0x59a`: eight MOVE.B operations and
DBF D0. The existing block dispatcher owns it; all partial entries, unsupported
operands, observers, exceptions and the RTS keep their current owner.

**Correctness, activity and emitted-size gates pass. Native timing is pending
root's combined full-audio comparison.** The recorded gameplay route never
enters this routine, so no gameplay speed claim follows from its coverage.
No BIN/CUE delivery or physical Saturn result is claimed.

The source bytes `[a,a,a+1,a+2,a+3,a+3,a+4,a+5]` produce eight ordered palette
byte writes. Each effective original byte write retains its own palette
notification, including same-word lanes and generation/epoch rollover. The
helper accepts odd byte addresses within the complete canonical WRAM/palette
extents; it never masks a high alias into the admitted range.

A budget greater than 96 proves that all eight 12-cycle MOVEs and the final
DBF begin. Total cost is 106 cycles taken or 110 on termination, preserving the
original final overshoot. A0 advances eight, A1 advances six, and only D0's low
word decrements. X is retained; NZVC comes from the last source byte. Final
PPC/IR is `0x5aa/0x51c8`, and numeric fault-PC remains `0x5ac` with validity
cleared. The signature covers the complete 22 bytes through the unchanged RTS.

## Focused verification

The meaningful baseline RED matched **15,060 complete states** against the
separately linked immutable R14 core, then failed 13,120 required-activity
assertions because no new native path existed.

The expanded GREEN has **29,230 complete-state cases**, 23,713 active cases,
46,555 completed native iterations and zero activity failures. CPU comparison
excludes only opaque `jmp_buf` bytes. Board, device, map-generation,
palette-generation and ordered observer-event state are all included.

Coverage includes every budget 0–752, debts around each admission/retirement
boundary, all CCRs and last-byte values, D0 word wrap, terminal DBF, equal and
changed palette lanes, word-generation/epoch wrap, odd and ending addresses,
source/destination aliases and MMIO, every signature byte, 26 callback/CPU
rejection states, and the next scanline's raster/vblank interrupt. Runtime
gates preserve independent block ownership.

Four alternative builds each pass the same 29,230 states: B1/R0/S0/P0,
B1/R0/S1/P1, B0/R1/S1/P1 and B0/R0/S0/P0. The source-derived dispatch test
passes every PC below `0x47000`, high aliases and all eight bitmap build gates.
The existing palette-generation subtest passes all 19 checks.

An initial broad historical board-test invocation used an unsuitable R1
configuration: its two legacy poll-activity assertions failed because the
higher-priority complete poll kernels owned that work; no state assertion
failed. The relevant palette-generation subtest was then run separately. No
production change or relaxed palette assertion was needed.

Root's independent static review found no blocker in the guards, ordered
writes, source increment pattern, flags or final metadata. The source-bound
receipt explicitly distinguishes static review from test/native execution.

## Canonical route and real activity

All 1,200 play-v1 event rows, usage and 21 full snapshots match the independent
observed oracle. No guest observer is installed in the native activity replay.
The event SHA-256 remains
`02e29db810ff9669863ec913208764a91fb70ed8ba20b82723ff6a63188b2ae6`.

| Window | Completed new native iterations |
|---|---:|
| 0–300 | 336 |
| 300–360 | 223 |
| 360–600 | 16,010 |
| 600–1200 | 0 |

These counts exactly match root's earlier dynamic operand/budget admission
probe. They are coverage measurements, not native cycle estimates.

## Exact SH-2 emitted costs

The candidate replaces only `board.o` using the executed word-clear receipt's
compiler flags, original remaining objects, libraries and final link order.
Its final LTO assembly is retained privately; baseline sizes come from the
exact previously executed ELF.

| Item | Baseline | Candidate |
|---|---:|---:|
| Total text | 258,960 B | 259,584 B |
| Rodata | 24,968 B | 25,008 B |
| Data | 1,628 B | 1,628 B |
| BSS | 274,364 B | 274,368 B |
| Per-instruction selector | 644 B | 656 B |
| Existing block dispatcher | 3,276 B | 3,284 B |
| New helper | — | 564 B |

The selector still saves only R8 and PR with no locals. The helper saves
R8–R14, uses 20 local stack bytes and has no calls; palette notifications are
inlined. The private activity counter survives this link as four BSS bytes.
JO_WORK remains at `0x06090000`, 40,396 bytes, with an unchanged end boundary.
The measured text addition is **624 bytes**, within the initial 1–2 KiB cap.

## Reproduce the focused oracle gate

The repository's frozen-core harness can create the independently renamed
R14 objects. An already verified frozen-object directory may also be reused.
After producing `build/frozen-r14/oracle_*.o`:

```sh
cc -std=c11 -O2 -flto -Wall -Wextra -Werror -Wclobbered \
  -DCN_NATIVE_ROUTINES=1 -DCN_NATIVE_BLOCKS=1 -DCN_FAST_POLLS=1 -DCN_SLICE_EXEC=1 \
  -I src tests/test_native_palette_copy.c src/core/src/m68k/*.c \
  build/frozen-r14/oracle_*.o -o build/test-native-palette-copy
build/test-native-palette-copy /path/to/MAIN.BIN
```

The ROM is caller-supplied and never committed. Full replay, exact assembly,
link commands and private counter driver remain in `host_tools/r15-palette-copy`.
Committed reports bind the source hashes, oracle revision, activity, parity,
review and emitted costs. Root owns native timing and integration.
