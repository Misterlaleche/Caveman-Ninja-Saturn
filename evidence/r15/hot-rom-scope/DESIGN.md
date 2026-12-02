# Reduce work inside the existing checked hot runner

Status: design for review; no production source has been changed.

## Decision proposed

Keep the current instruction whitelist and transaction boundaries. Measure two isolated changes to `src/native_hot_control.inc`: first, establish host ROM alignment once per burst and use checked word loads inside that scope; second, decode each continuation opcode directly to its existing handler instead of producing a numeric kind and dispatching that kind again.

The source baseline for the evidence is c092bf1b217a02d9d76cf89316d42d7b5070eb31. The hot include has SHA-256 `6c4042cb286a9fb4765d614531d1453f7ab7ba43f1bd8f2892da864b3fc92b9c`. Root may select frozen 2f1e6b3 for the experiment: its hot include is unchanged, and the retained no-observer replay reports the same hot and generic retirements. Later sprite, palette, cache or other winners can be integrated and measured separately.

Production ownership is limited to this include and focused test files. There are no core API, board selector, palette, video, audio, SDK, guest ROM or guest-state changes. There is no new persistent state, decoded-PC table, instruction cache or duplicated large runner.

## Why this is the next concrete target

The full-audio sample identifies bins contained entirely in `native_hot_run` accounting for 19.138% of observed samples. Including every intersecting bin gives 20.447%. These are bounds for observed PCs in the instrumented c092 configuration, not exact production or inclusive CPU shares. Equal/higher-priority IRQ code is excluded by the sampler, and the diagnostic configuration has a documented FX cache-history difference from production. The paired sampler overhead is 1.451% elapsed. Those limitations prevent a precise Amdahl prediction, but they still identify this function as a substantial repeated cost.

The exact executed SH-2 bytes have been relinked with debug assembly and verified byte-for-byte. The runner is 3,908 bytes, saves R8–R14 and PR, and reserves 48 local stack bytes. It does not call a generic interpreter for successful instructions, but it retains substantial dispatch and checking work around each one.

For a canonical even ROM PC with no native-entry bit, positive budget, aligned host ROM, and a following NOP, the emitted continuation path executes **90 SH-2 instructions** from the preceding commit through the NOP's commit. This is an explicit static path count, not a cycle estimate. `assembly-cost.json` retains the selected labels, conditions and instructions. About 26 instructions in that path implement the budget/native-entry checks; those checks remain required. The path then classifies the opcode into a kind and traverses a second kind-dispatch chain before doing the NOP's bookkeeping.

The existing `m68k_rom_word` already uses an aligned big-endian halfword load. This proposal does not rediscover or replace a bytewise native fetch. The emitted runner contains 34 copies of its host-pointer alignment branch plus the byte fallback. These branches remain even where the guest address has already passed its bounds and alignment check.

## Exact current workload

The retained no-observer run starts from reset, uses canonical play-v1, and matches all 23 canonical files. Counts below cover updates 600–1200. They are activity counts, not timing attribution.

| Quantity | Count |
| --- | ---: |
| Hot wrapper attempts | 325,840 |
| Cheap static rejections before the runner | 134,546 |
| Recognized-kind heavy entries | 191,294 |
| Successful bursts | 157,712 |
| Heavy entries that retire nothing | 33,582 |
| Hot instructions retired | 651,116 |
| Mean instructions per successful burst | 4.128513 |
| One-instruction successful bursts | 50,598 |
| Remaining generic instructions | 165,728 |

The heavy refusals comprise MOVE 22,224; CMPI 7,481; BTST 3,031; and control families 846. Static decoding finds only 1,208 additional MOVE refusals caused by an unsupported source form; the other 21,016 MOVE refusals have an admitted static shape and require mutable-state, bus or live-guard evaluation. A further static filter is therefore not the main proposal.

| Retired family | Instructions |
| --- | ---: |
| Branch | 149,983 |
| MOVE/MOVEA | 138,547 |
| JSR/JMP/LEA | 116,213 |
| RTS | 75,463 |
| BTST | 67,666 |
| NOP | 53,740 |
| MOVEQ | 23,783 |
| CMPI | 21,233 |
| DBcc | 4,488 |

These retired instructions read 651,116 opcode words and 696,450 extension words: **1,347,566 instruction-stream word reads**. The first opcode of each successful burst is fetched by the cheap wrapper, which this design leaves on the existing generic safe helper. Thus **1,189,854 retired instruction-stream word reads occur inside the runner** and can use the scoped checked helper. Ordinary ROM data loads and reads performed while rejecting an instruction are additional, uncounted work. This distinction avoids claiming that every stream read benefits from the proposed scope.

MOVE includes 55 observed width/source/destination forms. Its largest single form is word d16(An) to Dn, 17,266 occurrences; abs.L to abs.L word/long totals 18,600; indexed long to An contributes 11,411. BTST is predominantly static abs.L, 41,887 occurrences. This distribution favors removing common overhead across the existing handlers rather than adding another narrow form-specific duplicate body. `operand-forms.json` retains every form.

## Stage A: checked ROM word loads within one burst

### Scope and fallback

At entry to `native_hot_run`, retain the existing live execution guard and budget check. Before any guest mutation or checked word load, test the host `program` pointer's alignment. An odd host buffer returns zero with CPU, RAM and all retirement counters untouched. The caller then follows the existing ordinary interpreter fallback, whose `m68k_rom_word` still supports odd host buffers bytewise. This is an explicit narrowing of this private acceleration path on odd host buffers, not an alteration of public memory semantics.

On an aligned buffer, all instruction-stream and ordinary ROM word reads inside this runner use one private helper. For GNU big-endian builds, it uses the same `u16` type with `__attribute__((__may_alias__))` and a typed halfword load as the existing helper. For other byte orders/compilers, it constructs the big-endian result from bytes. It does not infer alignment on those platforms from a type cast.

Every call still requires the existing guest proof: even address and complete range inside `CN_PROGRAM_BYTES`; longwords still require both words in range before the first mutation. Ordinary ROM data reads still require `native_hot_data_ok`, including evenness for words/longwords. Byte reads are unchanged. Guest addresses are not silently masked or normalized.

The pointer and trust scope end when the runner returns. The board cannot replace `program` from a callback during this scope because the existing live guard excludes callbacks and observers, and the admitted instructions neither call devices nor modify ROM. No promise survives a caller-owned change between invocations. Opcode and extension bytes are fetched anew, so ROM mutation fixtures between invocations continue to exercise the new bytes.

The wrapper keeps the safe generic first-opcode fetch. It does not gain another unconditional alignment branch. A failed alignment check occurs in the heavy entry before any architectural change. No duplicate slow runner is introduced.

### Expected emitted difference

For valid native entries, the alignment test occurs once per burst instead of once at each internal word read. The same native halfword load remains. The byte-fallback islands inside the runner should disappear, reducing text and branch pressure. The hypothesis is supported by at least 1,189,854 internal reads over the measured window versus 191,294 recognized heavy entries; it is not a speed result. The exact final LTO must confirm that the guard is not reintroduced per access or converted to expensive helper calls.

## Stage B: dispatch continuation opcodes directly

Keep `native_hot_kind` as the cheap wrapper prefilter, including the MOVE destination auto-update rejection. Inside the heavy runner, replace the recurring `opcode -> kind -> handler` sequence with an opcode-top-nibble switch and the same exact family predicates, routing directly to handler labels or tightly scoped blocks. The first opcode can use the same direct dispatch; the wrapper still prevents unsupported families from paying the runner frame.

MOVE/BTST/CMPI may retain a small data-operation discriminator confined to their shared EA/flag body. Branch and DBcc may similarly share a local boolean. Neither discriminator needs to survive every family and every continuation. The intent is to remove the outer numeric kind chain and shorten live ranges, not to duplicate all handlers or specialize all 55 MOVE forms.

The current handler arithmetic, cycle formulas, real register/stack accesses, fault-PC latches and commit operation remain verbatim where practical. Rejections become an explicit shared exit; a `break` must not accidentally change meaning when moved beneath a C switch. Any completed prefix publishes exactly its last committed instruction and remaining budget. A zero-retirement rejection leaves all guest state and counters untouched.

The common continuation retains its order: subtract this instruction's exact cost and account for one retirement; stop on nonpositive budget; yield at any original native-entry PC; reject an invalid canonical ROM PC; fetch the current opcode; classify it directly. One final instruction can overshoot the budget exactly as before. IRQ preparation remains owned by the existing slice boundary. No additional opcode, mode, target, memory range or illegal encoding is admitted.

### Expected emitted difference

The post-fetch classifier should branch directly to the selected handler, eliminating the second kind-dispatch traversal and its join moves. The exact NOP path provides a small reproducible structural case for comparing emitted instructions. This is a source restructuring with a measured-cost hypothesis; the earlier shared-tail experiment demonstrated why fewer instructions or a smaller frame alone cannot establish a native speedup.

## Correctness and regression gates

The existing independent frozen-R14 oracle remains the semantic reference. Each stage is a separate commit so root can measure it independently and reject either one without reverting the other.

1. **Meaningful RED before Stage A.** Add a host-buffer eligibility fixture with identical guest bytes at even and odd host bases. On the old implementation, an odd-buffer case still enters and retires in the heavy runner, so the requested zero-mutation, zero-native-activity fallback assertion fails while guest-state comparison remains correct. On the new implementation, the odd-buffer attempt declines before mutation; the existing interpreter then matches the complete frozen state. Keep aligned positive controls and test opcode/extension/data boundaries, both words of longwords, and ROM changes between invocations.
2. **Stage A semantic GREEN.** Run the affected 609,561 data and 85,181 control full-state cases, plus focused new odd-buffer and successful-prefix fixtures. Preserve all internal CPU metadata, cycles, callbacks, fault state, RAM, guest stack and counters. On canonical aligned buffers the exact admitted retirement activity remains unchanged. On deliberately odd host buffers the changed acceleration activity is recorded explicitly and the full fallback state must remain identical.
3. **Meaningful RED before Stage B.** Instrument host function entry without installing guest observers. A multi-op burst on the current source invokes `native_hot_kind` after its first instruction. Assert no classifier calls from inside the heavy runner, retaining the expected one wrapper prefilter call. The old source must fail that activity assertion while its complete-state oracle checks pass. Retain positive controls proving the burst actually executed natively.
4. **Stage B semantic GREEN.** Reuse the full-state suites and add exhaustive 65,536-opcode agreement for the unchanged static whitelist, live operand/guard rejections after a successful prefix, illegal BTST/MOVEP and byte-An forms, ROM edits between invocations, exact native-priority handoffs, and every relevant budget boundary. No new generic decoding cache is present to bypass mutation tests.
5. **Canonical replay.** Match the same 1,200 input rows, usage and 21 snapshots; compare the exact per-family native counters and hot-retired count against the selected frozen source. Do not install guest observers for the native activity comparison. No broad unrelated Python or build-matrix suite is needed because macros and source ownership are unchanged.

For both stages, fallback before mutation remains mandatory for uncertain stack/target/data ranges. The full state includes the last committed PPC, IR, fault PC/value-valid latch, remaining cycles and partial-prefix publication. This work does not trade those requirements for batch size.

## Size, ABI and native acceptance

The reference runner is 3,908 bytes with 48 local bytes and saves R8–R14 plus PR. Stage A should reduce text. Stage B must not add a second large body or any persistent table/BSS. Use an explicit provisional gate of no increase in runner bytes, local frame, saved-register set or total text plus rodata versus its immediate predecessor. If GCC layout violates a gate, report the actual emitted difference and stop for review instead of rewriting the gate or blindly forcing inline/optimization flags.

The main heap and JO_WORK placement must remain unchanged. Verify exact final LTO, the unmodified generic helper, checked helper load semantics, first-opcode wrapper path and native-priority loop. Existing audio buffers, graphics caches and build flags remain fixed.

Root owns the decisive full-audio four-window A/B. Require all digests and native/video/audio acceptance checks, zero new load/prime/underrun failures, and a lower total gameplay elapsed time against the selected adopted baseline. Report title and transition time as well; a recovered regression against a slower intermediate does not count as adoption. Record exact source/ELF hashes, heap and counter differences. No BIN/CUE release or cadence claim follows from host counts, a smaller function or this design alone.

## Evidence and reproduction

All paths below are relative to `host_tools/r15-hot-run-cost/` unless stated otherwise.

- `build_assembly.py`, `debug-sidecar-identity.json`, `exact.elf.ltrans*.s`: same-byte debug link of the exact full-audio sample. RAW SHA-256 `fb651fd8f08ea855734df85f8e936926b7eb5c0333438f5cff48a657bd6b3d04`; executed ELF SHA-256 `cf95736f418252a14a38821c4b06554b0f00b08d184047914c6688b45649bd1b`.
- `native_hot_run.s`, `assembly-cost.json`: runner assembly, exact size/frame and the 90-instruction NOP continuation path. The counted path includes delay-slot instructions but is not a cycle model.
- `analyze_forms.py`: reproducibly derives `operand-forms.json`, `rom-word-counts.json` and `refusal-shapes.json` by reading retained PC counts, immutable ROM bytes and the compact rejection report. Run `python3 host_tools/r15-hot-run-cost/analyze_forms.py` from the workspace. It executes no guest code.
- `../r15-current-logic/c092/{provenance.json,coverage.json,hot-runner-detail.json,all-pcs.json,trace.bin.gz}`: original no-observer provenance and canonical parity. The analysis distinguishes the compressed trace hash from the derived PC-count JSON hash.
- `../r15-sh2-profile-audio/profile_report.json`: conservative containment bounds, all ambiguous symbol intersections, full-audio control/sample gates and the cache/IRQ limitations.

This proposal removes repeated work from an already large hotspot. Even a strong improvement here is only one part of the remaining gap to the original cadence; no numerical speedup is assumed before native measurement.
