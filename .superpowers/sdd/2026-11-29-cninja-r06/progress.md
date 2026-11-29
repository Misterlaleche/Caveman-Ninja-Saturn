# SDD ledger — plan: docs/superpowers/plans/2026-11-29-cninja-r06.md

Base: 031ddb488b03074e54d605021ba081696216123e. Branch improve-phases-effects-r06. Spec docs/superpowers/specs/2026-11-29-cninja-r06-design.md.

## Preflight conflict scan

| Tasks | Shared file/interface or internal agreement | Finding / ruling |
|---|---|---|
| 1 | Ghidra driver, tests and actual installed profile | Superset requires explicit acknowledgement and descriptor/SLA provenance; inferred C is not MC68000 authority. |
| 2 | Cache design, tests and native SDK | Tighten cap to include aligned payload and8-byte allocator headers; static metadata separately bounded. |
| 3 | Sprite fusion, tests, cycle proof | Keep Board/CPU layout; append two IDs, preserve generic last iteration. |
| 4 | Integration, tests, packaging and acceptance | Root owns shared build/reader/native tools and launches Mednafen sequentially. |
| 1/3 | Candidate instruction ranges | Ghidra aids discovery; generic MC68000 independent full-state oracle is authoritative. |
| 1/4 | Ghidra receipt and pinned SDK | Retain2026.3;2026.7 comparison does not silently migrate release. |
| 2/3 | Board sound producer to sound_consume | Existing ordered command contract remains unchanged; disjoint source ownership. |
| 2/4 | Separate cache telemetry and build/probe | Agent specifies exact struct before root ELF parser; soundstats layout unchanged. |
| 3/4 | Seven native counters and test target | Append sprite_pack/sprite_pack_flip,28-byte array; reader supports older exact extents. |

Ruling: proceed autonomously under repeated user authorization — reversible local continuation of R05 — any mistaken routine choice can be reviewed and changed.
Ruling: explicit disjoint agent ownership permits concurrent implementation — higher-priority proactive delegation and no overlapping edits — root integrates shared tools.
Ruling: cap cache at131072 bytes including pinned8-byte allocator headers — preflight used this stricter cap — costs a few additional evictions compared with payload-only interpretation.
Ruling: no per-agent commits during concurrent edits — root stages only reviewed selected paths — avoids mixed ownership commits.

## Work

- Task1 agent /root/r06_sdk_ghidra: implementation and fresh acknowledged Ghidra run underway. Four focused tests including actual66ff mismatch pass per report; root review pending.
- Task2 agent /root/r06_audio:22 captures and budget preflight complete; implementation authorized next. No production changes yet.
- Task3 agent /root/r06_phases: sprite routines implemented;8190-case independent generic/native oracle matched444291120 bytes. Final42k replay and review pending.
- Task4 root: baseline94Python+107Board passed; integration pending. Existing R05 records read-only.

Ruling: remove only the known R05 temporary source extraction and rebuilt output after retaining its successful comparison receipt/script/log; delivered R05 ZIPs and all historical evidence remain unchanged. This recovers bounded temporary capacity for R06 verification.

Task1: complete in working tree; independent root spec/quality review clean. Final Ghidra runner SHA256 25c7de360d4fad1dfa431c6a872d4d6f853a33f8699b1eb916b5ad97006c480e. No task commit until coordinated source freeze.

Ruling: retain80-byte cache telemetry and account possible8-byte unsplittable allocator tail per live block in admission/current-budget gates. Requested peak and allocator peak may occur at different times, so do not present their sum as an observed heap peak. SDK public allocator reuse policy remains required.
Task3: fix round1/5 dispatched for effective slice-budget gap in tests; production review otherwise clean, no CPU-source change requested.

Task3: fix round1/5 complete(1addressed,0open), independent re-review approved.8582fixtures/3354accelerated;465556336Bmatchingoracle. Production unchanged; native integration still Task4.

Task4 nativeintegration review:1Important(cachealignment+roundedlargestassetbound) and2Minor(exactextentfallback/headercheckorder). Dispatchfixround1forguard+focusedtests; include thetwoadjacentminorreaderfixes in same scopedpatch.

Task4nativeintegration:fixround1/5complete(3addressed,0open), independentreviewapproved21focusedtests. IntegratednativePASS17checks+4benchmarkchecks,digestsf04ead09/5f56553d;logic335.4183ms,cadence2.600611updates/s(effectivelyunchangedvsR05).
Task4packaging:reviewImportant2checkcompleteness(fullcheckpointwords/timing;frozenreferencepixelsreconstruction). Fixround1dispatch.

Task4packaging:fixround1/5(benchmarkaddressed,frozenreferenceaddressed,residualalphaequivalence1open). Dispatchround2scoped to rejecting transparency lostbyRGBconversion; genuinefrozenimage isopaqueandmatches.
Native Scene10 PASS6probechecks+4checkpointchecks; frozen40000PASS0of76800differingpixels.

Task4 packaging: round2/5 complete; independent reviewer approves RGBA equivalence fix, all12 focused cases and real frozen image pass. No open packaging review findings.
Root has begun the all22-effects native clean probe; a separate missing-F22 diagnostic is prepared to verify failure preserves current F38 and music. Runtime, catalog and payload hashes remain frozen.

Task2 native clean probe failed with5load failures in large-effect/music churn despite zero underruns. Independent reviewer reproduced all5 from checkpoint010 using pinned allocator and32KiB file-read buffer: shared-heap fragmentation, not corrupt assets. Runtime fix authorized only after this root-cause proof; preserve failed run at its original path. New clean evidence will use a distinct directory. Existing integrated/scene/frozen source receipts are pre-fix and must be updated by new builds/runs where hash gates require.

Root invocation mistake: integrated_fixed did not pass native_blocks/slice_exec to fixed_input, whose default only includes fast_polls. Receipt shows false flags and counters0; this run is explicitly invalid for release/comparison. Runtime is unchanged. Repeat integrated_final with all required flags; existing package build gate rejects incorrect configuration.
