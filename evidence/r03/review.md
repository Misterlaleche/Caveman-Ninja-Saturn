# Independent R03 review and disposition

The independent review inspected the three native loops for cycle debt, partial entries, register lanes, alignment, bounds, interrupts and observer guards. It reported no concrete correctness defect in those loops. It explicitly declined to judge Saturn speed, physical hardware behavior and full-ROM replay parity; those measurements were separate parent integration gates, and physical hardware remains untested.

| Severity as reviewed | Finding | Resolution and evidence |
|---|---|---|
| Medium | Benchmark tool hardcoded R01 artifact names even when the builder emitted R03. | Reproduced the missing-R01-ELF failure. Derive the stem from the completed build receipt, preserving legacy R01 fallback. The final R03 benchmark completes and all checks pass. |
| Low | Ghidra reused an output directory and could attribute old pseudocode to a new run if decompilation failed. | Treated as material evidence-integrity risk and fixed. An actual rerun captured a deliberately planted stale file in its manifest; the corrected workflow requires a fresh output directory. Added a regression test and completed a fresh real-ROM analysis without stale content. |

See `review_fixes/verification.json`, its RED/GREEN evidence and the final A/B reports. No finding was deferred.

A final bounded artifact audit subsequently checked the normal build's loaded program, asset bank and immutable executable sections against their inputs and exact ELF. It also checked all release hashes, placement below the stack reservation and actual native-loop counters. Results are in `retail_identity.json`. This snapshot audit is not a hardware performance or complete-game correctness claim.
