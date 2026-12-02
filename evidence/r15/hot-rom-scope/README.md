# Stage A: one host-ROM alignment proof per hot burst

This source candidate is based on frozen combined baseline
`0ec4a7e3737d38773a3ca2909affbdda1f439bc5`. Only the hot runner's private word
loads and its entry alignment guard change. The cheap wrapper still uses the
safe generic first fetch. Odd host buffers decline before guest state or
retirement counters change, then execute through the unchanged interpreter.
The GNU big-endian checked loads use the original `u16`/`may_alias` semantics;
other targets assemble the word from bytes. Guest span/evenness checks,
whitelist, native priority, cycles and fault publication remain unchanged.

## Validation

The new scope fixture was first run against the unchanged baseline. All 2,018
complete-state comparisons matched the independent frozen R14 interpreter,
but 119 direct odd-buffer no-mutation checks and 824 native-activity checks
failed as required. The new source passes the same fixture: 272 direct
no-mutation checks, 41 aligned positive controls, and zero failures.

The existing 609,561 data and 85,181 control frozen-state cases also pass,
for 696,760 complete-state cases across the three fixtures. `oracle-provenance.json`
and each test receipt bind the independent oracle objects. Canonical baseline
and candidate runs start from reset, use play-v1 input, install no guest
observers, and each match all 23 canonical files. Every existing native counter
matches at updates 0, 300, 360, 600 and 1,200. Gameplay hot retirements remain
651,116.

The control fixture's first invocation failed because it uses a hardcoded
relative ROM path. Its failed log/receipt is retained. The corrected invocation
runs in the worktree with the existing original-ROM alias; no fixture or
production behavior was changed to resolve that invocation error.

## Exact SH-2 emission

`assembly/commands.json` recompiles only the changed board translation unit and
relinks all other objects from the exact executed full-audio combined baseline.
Its original build receipt is
`host_tools/r15-windows-sprite-pins-integrated/build/build_receipt.json`.
The candidate ELF remains privately at
`host_tools/r15-hot-rom-scope/assembly/scope.elf`; its SHA-256 is
`09219f9c85f4f3f88361474a1531edc4ad4fcf10aa350c049340d41fac5229ee`.

| Emitted property | Baseline | Candidate |
| --- | ---: | ---: |
| Hot runner | 3,908 B | 3,552 B |
| Local stack frame | 48 B | 48 B |
| Total text | 268,612 B | 268,260 B |
| Rodata | 25,408 B | 25,408 B |
| Board selector | 1,068 B | 1,068 B |
| Allocated BSS symbols | 274,318 B | 274,318 B |

The saved-register set remains R8–R14 plus PR. BSS section padding decreases by
32 bytes; all allocated BSS names and sizes match. JO_WORK remains
`0x06090000..0x06099dcc`, preserving the main heap. The emitted runner has one
program-pointer load/alignment-test sequence and no repeated generic helper
alignment branches. Existing guest-address checks remain.

The initial audit counted source comments, which GCC emitted at both the
shared return label and the actual alignment test. That detector reported two
guards and failed. `shape-comment-detector-failure.json` preserves the result.
The corrected audit counts actual emitted program-load/test sequences and
records the five-instruction sequence in `shape.json`; no production change
was made to resolve this detector error.

## Reproduction and limits

The retained scratch drivers are copied here without changing their recorded
workspace layout. Restore them to `host_tools/r15-hot-rom-scope/` under the
workspace to rerun them; command receipts also contain the complete compiler,
oracle object, source and ROM paths. `run_test.py` runs one scoped test;
`run_replay.py` builds the two private counter-printing host runners;
`build_assembly.py` relinks the exact SH-2 objects (`--analyze-only` rechecks an
existing link). No SDK source, audio allocation, graphics buffer or guest ROM
is modified. This package contains no disc image.

Independent performance_trace and root reviews found no static blocker. These
reviews did not independently rerun the tests. Native full-audio timing is
owned by root and remains required for adoption. Smaller emitted code and
unchanged host state do not establish a Saturn speedup.
