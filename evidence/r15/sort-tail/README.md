# Bounded adjacent-sort tails

## Result and scope

This isolated candidate is based on `7ac876d7448277229de918514d61638804241f08`.
It replaces the measured budget-limited portions of the original adjacent-object
ordering routine at its 30 instruction starts, `0x25d24` through `0x25d74`.
The original bulk comparison retains first refusal and its original completed
iteration counter. The new helper returns before the next comparison or RTS.

The full-audio native comparison passed all four canonical digests and native
acceptance checks. Gameplay elapsed time fell by **524 ms over 600 updates
(0.716%)**. This is a small isolated improvement and remains a candidate for
root integration. It does not meet the original game-update cadence target.
No BIN/CUE delivery or physical Saturn result is claimed.

| Window | Adopted palette baseline | Sort candidate | Elapsed change |
|---|---:|---:|---:|
| 300–360 | 2,343 ms | 2,364 ms | +21 ms |
| 360–600 | 34,894 ms | 34,877 ms | −17 ms |
| 600–1200 | 73,179 ms | 72,655 ms | −524 ms |
| 300–1200 | 110,416 ms | 109,896 ms | −520 ms |

Gameplay logic changes from 99.743 to 98.593 ms per update; completed updates
change from 8.1991 to 8.2582 per emulated Saturn second. The native measurement,
including capture overhead qualification and exact executed ELF hash, is in
`native-timing.json`. Host throughput is not used as a speed result.

## Correctness and activity evidence

- Meaningful RED: 22,590 complete states already matched the separately linked
  frozen R14 core, but every one of the 30 required entries had zero new-tail
  activity. The missing-activity assertion failed on unchanged production code.
- GREEN: 100,561 complete CPU/board/device cases, including map generations and
  ordered callback events, with all 30 entries active and 1,927,373 fixture
  retirements. The oracle was independently rebuilt from immutable git revision
  `3ee4502f5f01e6c414231c8548fe4e6e8e5e9c6e`; only opaque `jmp_buf` bytes are
  excluded from CPU comparison.
- Cases include every real resume PC and budget 0–752, all five key-order paths,
  signed debt boundaries, all CCRs, D-register lane patterns and D0 byte wrap,
  list/key/longword aliases, canonical memory edges, changed pointer tables,
  each signature byte, 26 observer/fault guards, and next-scanline raster/vblank
  IRQ edges.
- All 16 combinations of blocks/routines/sliced execution/fast-poll compilation
  pass 240 runtime ownership cases each. Blocks off retains generated routine
  activity; disabling other native families does not disable blocks.
- Existing sort checks: 363,695; R12 tail checks: 10,240; generated-routine
  complete-state cases: 84,912. All pass.
- The legacy prefix probe's 140 obsolete interpretation-count assertions first
  failed: clean partial loads and the first store are now native. Its activity
  expectations were updated while retaining complete-state equality, dirty
  fallback counts, exact first-store PC/IR/debt, and zero completed-bulk counts.
  All 1,900 checks now pass. This is recorded separately from the initial RED.
- The ordinary no-observer play-v1 route matches all 1,200 event rows, usage,
  and all 21 full snapshots. The exact event SHA-256 remains
  `02e29db810ff9669863ec913208764a91fb70ed8ba20b82723ff6a63188b2ae6`.

In gameplay 600–1200 the new path retires **407,155** instructions. Generated
routine retirement falls from **941,310 to 534,155**, and the original bulk-sort
counter remains exactly **30,647**. Those are coverage observations, not a
conversion to SH-2 cycles. The modest native result demonstrates why those
counts alone cannot justify a speed claim.

## Emitted code costs

The exact original-object final link reproduces the executed palette baseline
ELF byte-for-byte. The candidate replaces only `board.o` with unchanged receipt
flags and retains all remaining original objects, libraries and link order.
The exact subsequently executed ELF has the same relevant function sizes.

| Item | Baseline | Candidate |
|---|---:|---:|
| Total text | 258,924 B | 263,220 B |
| Per-instruction selector | 644 B | 700 B |
| Generated routine | 36,088 B | 36,088 B |
| New sort helper | — | 4,148 B |
| Selector saves / locals | R8 + PR / 0 B | R8 + PR / 0 B |
| Generated routine saves / locals | R8–R14 + PR / 12 B | unchanged |
| New helper saves / locals | — | R8–R14 + PR / **60 B** |

The helper has one cold untrusted-guard call site and two shared comparison
helper call sites. Its larger 60-byte local frame is retained as a measured
cost, not concealed by retirement coverage. The private activity counter
survives this exact LTO build as four BSS bytes. Rodata and data are unchanged;
JO_WORK remains at `0x06090000`, size 40,396 bytes, with the same end boundary.
No decoder table, continuation cache, game RAM patch, altered guest-cycle
accounting or stack/RTS ownership is introduced.

`independent-review.json` records root's source-bound **static** review, which
reported no blocker. It does not claim that the reviewer reran the C tests or
native benchmark. Source hashes and focused gate results are in `validation.json`.

## Reproduce the focused frozen-oracle test

```sh
python3 tests/run_native_sort_resume.py --output build/sort-resume --rom /path/to/MAIN.BIN
```

This extracts the immutable core from git, compiles separate oracle objects,
renames their exports, and links both cores into the focused fixture. The
original ROM is supplied by the caller and is never added to git. An existing
verified oracle directory can be reused with `--oracle-objects`.

Large private assembly sidecars, exact links, build commands, replay files and
no-observer activity driver are retained under `host_tools/r15-sort-tail` in the
shared workspace. Committed evidence includes the source/ELF hashes, reduced
emitted-code report, canonical parity and measured native decision.
