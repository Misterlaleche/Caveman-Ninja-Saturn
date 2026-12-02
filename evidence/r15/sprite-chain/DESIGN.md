# Bounded chaining of the existing sprite path

Status: design for review, **no production implementation**. The first experiment changes only ownership of repeated native calls. It does not restore the rejected coordinate block or introduce new instruction translations.

## Source and observed workload

The source is frozen `2f1e6b377479ac601d1cbddf447ee55d2efc4466` in `caveman-r15-palette-integrated`. The comparison source is `c092bf1b217a02d9d76cf89316d42d7b5070eb31`. Private C accounting installed no guest observer. Both 1,200-update play-v1 runs match all 23 canonical files byte for byte. Exact source/probe hashes, commands and trace hashes are in `palette-sort/provenance.json` and `c092/provenance.json`.

The gameplay window is completed updates 600–1200. These are execution counts, not SH-2 time estimates.

| Measured quantity | Count |
| --- | ---: |
| Outer `board_fuse_step` calls | 592,962 |
| Successful outer native calls | 424,834 |
| Successful calls returning with positive remaining budget | 346,526 |
| Generic instructions after native refusal | 165,728 |
| Other outer refusals, accounted for by IRQ preparation | 2,400 |
| Sprite-path successful outer chunks | 153,000 |
| Sprite generated-routine chunks | 85,468 |
| Sprite driver chunks, each one original MOVEM/JSR/RTS | 51,760 |
| Sprite scan/packet bulk chunks | 15,772 |
| Contiguous sprite-native spans within one unchanged slice | 20,390 |
| Mean chunks per such span | 7.503678 |
| Maximum observed chunks in one span | 27 |
| Outer crossings between those chunks | **132,610** |

The observed upper bound is removal of 132,610 outer crossings: 22.36% of all outer calls, and 86.67% of the sprite path's crossings. It would leave approximately 460,352 outer calls in this workload. A chain that declines after completing a prefix may conservatively cause an additional zero-progress retry; the activity test must report the actual result rather than promise this exact upper bound.

Each of the ten wrapper entry sites succeeds exactly 5,176 times. A representative eight-chunk sequence occurs 3,600 times without a slice boundary: RTS at `0x3380`, generated NOP at `0x317e`, JSR at `0x3180`, generated callee at `0x3206`, RTS at `0x3268`, generated NOP at `0x3184`, JSR at `0x3186`, and generated callee at `0x326a`.

The remaining R09 generated instruction total is 534,155. Of that, 531,755 is the sprite path and 2,400 is sort setup. Sprite components are 171,122 packet instructions, 151,455 object-scan instructions, 132,734 active setup instructions, 41,408 coordinate instructions, 32,636 sprite-tail instructions and 2,400 driver setup instructions. These totals are unchanged from c092; sort transferred a separate 407,155 instructions to its compact tail executor.

## Important scope distinction

R11 movement and object code already has semantic basic blocks, whole-block preflight and CCR liveness lowering. This proposal does not describe or replace that work. R09 sprite code still performs per-instruction budget tests, local metadata assignments and flags work inside its direct-goto routine. Chaining removes outer loop/selector crossings; it deliberately leaves each existing helper's metadata publication and internal arithmetic intact.

Consequently, chaining alone cannot be credited with eliminating the whole sprite execution cost. A later basic-block transformation of R09 would be a separate experiment, with separate frozen-oracle gates and native measurement. The rejected coordinate experiment `40a9b05` stays rejected in the first chaining A/B.

## Proposed ownership and dispatch

Use a small dedicated `src/native_sprite_chain.inc` plus the narrow sprite-range hook in `src/board.c`. Do not edit the generated routine bodies, driver, scan or packet helpers in the first experiment. Add a focused differential/activity test and source-bound evidence only after this design is approved for implementation.

The outer full-PC bitmap remains the first rejection. Only its accepted sprite-range PCs can enter the chain. Derive the eligible set from the existing source definitions: 131 R09 sprite entry/resume PCs plus the ten driver entries, with bulk entries `0x315a`, `0x3294` and `0x32f0` already overlapping the generated set. There is no decoded-ROM table, inferred alias or low-byte-only acceptance. The range discriminator is merely a cheap routing condition, not an admission proof.

Within the chain, one native step has the same sprite-relevant priority as the current outer selector:

1. The original sprite driver gets its current first refusal at its ten exact entry sites. A matching driver decline must continue to the original lower-priority possibilities.
2. With native blocks compiled and enabled, the original inactive scan or normal/flipped packet bulk helper gets its current first refusal at its three entry sites.
3. The unchanged generated routine receives its original entry/resume PC.
4. If these possibilities decline, stop chaining. The existing hot-control/generic fallback remains the owner of the next instruction.

The ordinary R10 poll/object-walk/tile entries and title-wait entries do not overlap the sprite set. A source-derived completeness/disjointness test must prove this, so this extraction cannot silently change another family's priority. Retain equivalent cheap entry gating for unmatched sprite-driver calls; do not introduce a broad costly guard on every non-sprite instruction.

After a successful native step, continue only while `cycles_remaining > 0` and the next PC is an admitted sprite entry. The bound is the real remaining guest budget, not the observed maximum of 27 chunks. Each successful helper retires positive guest cycles. No fixed workload-dependent iteration cap or frame-level shortcut is permitted.

## State and fault contract

Every helper continues to operate on the real global guest CPU and board memory. Keep its existing full signature, callback and dynamic CPU guards. There is no new cached callback trust, no cross-call CPU copy, and no skipped guard that was previously required.

Each accepted helper already produces the exact state that the next outer callback would have received: registers and lanes, CCR including X, PC/PPC/IR, numeric and valid fault latches, callback-state metadata, and signed cycle debt. Keep those stores in this experiment. The original sliced core returns directly to `before_step` after native success; it does not run `m68k_prepare_step` in between. Repeating the same native steps therefore removes only the outer routing path.

At every helper boundary, the original checks still reject pending eligible IRQ/NMI, STOP, trace, wrong model, observer callbacks or invalid operand/fault-word state as applicable. A chain stops before crossing a scanline budget endpoint; board device scheduling remains outside it. Arbitrary public slice budgets and inherited debt retain the same last-instruction overshoot.

No handler may replace guest JSR/RTS/MOVEM with a host continuation. The existing driver keeps all actual stack writes and reads. Its expected RTS targets remain checked; an aliased or unexpected return goes to the existing fallback. This also preserves partial MOVEM and odd-target faults through the interpreter whenever the old native helper would decline.

All original aliases remain possible and must remain ordered: A3's list may share WRAM with object fields or the saved frame; A7 may overlap coordinates, the scan list, saved A3/D4 or object state; packet operands can point at their permitted memory regions. No field/return value may be retained across a helper call instead of rereading the original memory. Chaining calls the already-validated helpers and does not widen any admitted memory range.

On a zero-progress first attempt, return zero and run the original fallback immediately. After a completed prefix followed by a decline, publish the prefix (already done by the helpers), return success and let the outer loop own the declined PC. A conservative redundant zero-progress retry is acceptable initially and must be measured explicitly. Never skip to hot-control solely because a matching higher-priority helper declined on an earlier call.

## Build and runtime gates

Compile the chain only with `CN_NATIVE_ROUTINES=1`; R0 retains its existing board selector and B-only fusions. In R1, preserve independent native-block, kernel, routine, function and body runtime switches. Do not add an unconditional new gate that disables an old B1 bulk path or requires functions/bodies for an existing R09 sprite path.

When B0/R1 is selected, the generated routines and wrapper still receive the original work. When kernels are disabled, wrapper refusal still reaches generated/hot/generic handling as before. Existing native retirement and iteration counters must be identical to the frozen baseline for every tested runtime configuration. The chain itself earns no guest-retirement credit. Any chain-activity diagnostic belongs under the focused test/probe build, not new production BSS.

## RED and focused verification

First build the activity harness against the frozen unchained implementation. Full guest/device state and original counters should match; only the assertion that a native span remains in one chain must fail. Use actual resume PCs, with a positive multi-callee path, rather than a missing-symbol or compile-failure RED.

The production experiment must then pass:

- All 141 exact entries with every budget from 0 through 752 and representative negative starting debt, compared to the independent frozen R14 interpreter for complete CPU (excluding host jump-buffer bytes), board/device state and memory generations. Include real ROM descriptor/object fixtures and a path that reaches every wrapper/callee boundary.
- A frozen old-native-selector comparison for the existing retirement/iteration counters and exact native priority, including B1/R1, B0/R1 and applicable runtime switches. This is necessary because the interpreter oracle cannot check which native family receives credit.
- Stack and field aliases, WRAM/sprite/ROM boundaries, odd/high addresses, signature mutations in each contributing helper, and unexpected legal/odd RTS targets. A declined first operation must mutate nothing; a declined suffix must preserve exactly the accepted prefix.
- Observer/callback replacements, reset/TAS/illegal/interrupt-ack contracts, IRQ/NMI/trace/STOP and explicit next-scanline IRQ cases. No observer may see a skipped instruction boundary.
- The existing focused sprite driver and native-routine gates, and one canonical 1,200-update/23-file play-v1 replay. Broad unrelated tests are not requested.
- The same no-observer trace on the candidate: all old native retirement/iteration counters unchanged; actual outer-call reduction measured; no generic instruction silently transferred to a new implementation.

## Structural and native decision gates

Read the exact final SH-2 link. The executed palette+sort ELF currently has a 1,076-byte outer selector whose entry saves R8 and PR. Preserve that non-sprite path's save set and avoid adding a helper call on bitmap misses. Aim for at most 1 KiB extra text and no new production data/BSS. Report actual size, chain frame and calls instead of assuming that source-level inlining occurs.

The same executed ELF contains the unchanged 36,088-byte R09 routine (R8–R14/PR saves, 12 local bytes) and 760-byte sprite driver (R8–R12/PR saves). Those frames and metadata remain per helper in the first experiment. Chaining does not promise their elimination.

Root's current SH-2 sampler will establish how much time is in these paths. Root owns the exact full-audio native A/B against the adopted palette+sort source, including the four native digests and graphics/audio acceptance. Adoption requires an actual total-gameplay improvement and explicit title/transition tradeoffs. No BIN/CUE delivery follows from passing host or structural gates.
