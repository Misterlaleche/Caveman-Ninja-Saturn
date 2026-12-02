# Bounded sprite-path chaining

The candidate keeps consecutive existing sprite helpers inside the same guest CPU slice. It changes routing only: the original driver, bulk scan/packet helpers and generated routine retain their own guards, real guest stack operations, cycles, metadata and native-family counters. The rejected coordinate-block experiment is not included.

The base is `2f1e6b377479ac601d1cbddf447ee55d2efc4466`. Production changes are a small include and ten added/two removed board-routing lines. `validation.json` binds the exact source hashes. Root and the core agent independently reviewed the production changes without finding a blocker; those receipts describe static review, not independent test or native execution.

## Observed gates

| Gate | Observed result |
| --- | --- |
| Meaningful RED | 116,870 complete-state triples and all old family counters equal;20 activity checks fail because no outer crossings are removed |
| GREEN B1/R1 | 116,880 triples pass;103,626 fixture crossings removed; no activity failures |
| GREEN B0/R1 | 116,880 triples pass;105,178 fixture crossings removed |
| GREEN B1/R0 | 116,880 triples pass; zero crossings removed, as required when the new path is absent |
| Existing sprite-driver gate | 18,423 complete-state cases pass |
| Existing native-routines gate | 84,912 complete-state cases pass |
| Exact dispatch bitmap | Three tests pass, including all PCs, high aliases and all eight build-gate combinations |
| Canonical play-v1 | All 23 files match byte for byte:1,200-event CSV, usage and21 full snapshots |

The triple gate compares the candidate to both the separately linked frozen R14 interpreter and the frozen original native selector/executor. Complete CPU state excludes only host jump-buffer bytes. Board, devices, map/palette generations and ordered observer events are compared. A linker wrapper counts actual outer slice-callback calls without installing a guest observer. This distinguishes routing activity from guest correctness and checks that the old native families still receive identical credit.

Coverage includes all 141 exact entry/resume PCs, budgets 0–752, inherited debt, flags, operand layouts and boundaries, wrapper-stack aliases including SP=0, unexpected returns, signature mutations, runtime gates, IRQ/trace/STOP/model and callback refusal, nested observers, shortened slices and next-scanline IRQs. The ten additional SP=0 cases explain the 116,870→116,880 fixture-count change after RED; all 20 original activity checks are unchanged.

## Normal gameplay activity

The private no-observer replay reports exactly the projected direct crossing reduction over updates 600–1200:

| Quantity | Frozen base | Candidate |
| --- | ---: | ---: |
| `board_fuse_step` calls |592,962|460,352|
| Successful outer native calls |424,834|292,224|
| Outer refusals |168,128|168,128|
| Completed sprite chunks exposed to outer selector |153,000|20,390|
| Generic instructions |165,728|165,728|
| Hot control/data instructions |651,116|651,116|
| Generated routine instructions |534,155|534,155|
| Sprite-driver instructions |51,760|51,760|

This removes 132,610 outer crossings, 22.36% of all outer calls. All 25 captured native-family, slice and ROM-fetch counters are identical. The new chain does not receive instruction credit and does not transfer generic instructions to another implementation. `play-v1-parity.json` retains commands, source/probe hashes, trace hashes, complete file parity and counter deltas.

These host counts establish what work changes. They do not establish a Saturn speedup.

## Exact emitted SH-2 shape

The candidate relinks the exact executed palette-integrated receipt, recompiling only `board.c` and retaining every other object, library and link order. The private ELF is `18cb17a81fda9a60155a3d1817d32ebe3a88291f16f36242ba401eb6309dc03b`; the executed baseline ELF is `9c76c07d059d46846c5287541fe7440eec1253dd560d5282d7ed9ab1a00e96a0`.

| Property | Result |
| --- | --- |
| Total text growth |328 bytes, within the 1 KiB target |
| Read-only data/data/BSS growth |0/0/0 bytes |
| Outer selector |1,076→1,068 bytes; R8+PR saved, no local frame |
| New chain |336 bytes; R8–R14+PR saved, no local frame |
| Original generated routine |36,088 bytes, unchanged |
| Original sprite driver |760 bytes, unchanged |
| JO_WORK extent |`0x06090000..0x06099dcc`, unchanged |

The new chain still calls the original helpers and retains their frames and metadata publication. The R09 generated routine still performs its internal per-instruction budget/flags/local-metadata work. Existing R11 movement/object code already uses semantic basic blocks and is not changed. These costs are explicit limits on what this narrow experiment can improve.

`shape.json`, the exact link commands in `assembly-identity.json`'s referenced directory, and the two retained assembly excerpts (trailing whitespace normalized; raw sidecars retained privately) bind the structural observations. The unchanged non-sprite save set avoids the earlier standalone hot-control selector regression pattern; native timing remains the adoption gate.

## Reproduction and status

The focused harness accepts the six verified frozen R14 oracle objects and the original ROM:

```sh
python tests/run_native_sprite_chain.py \
  --output /path/to/results \
  --oracle-objects /path/to/frozen-r14-objects \
  --rom /path/to/MAIN.BIN
```

The original frozen core is revision `3ee4502f5f01e6c414231c8548fe4e6e8e5e9c6e`; `tests/run_native_sort_resume.py` already provides the repository's extraction, compilation and symbol-renaming machinery for those same six oracle objects. Add `--blocks 0` or `--routines 0` for the observed alternative builds. Logs and exact commands for every executed gate are included here.

Production is frozen for root's private full-audio native A/B. No native timing or release-speed claim is made by these host and emitted-code gates. Root owns adoption and any timing receipt; there is no BIN/CUE delivery.
