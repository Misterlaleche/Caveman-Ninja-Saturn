# Task 3 re-review, round 1

**Original Important finding — ADDRESSED. Spec compliance — Approved for the four-file implementation and host evidence. Quality — Approved.** The fixture change introduces no new findings.

The zero-debt sweep in `tests/test_native_sprite.c:169` now compares all 1,101 distinct effective cuts from 0 through 1,100 for both loop entries and all three descriptor patterns. The four single-interior-iteration cases explicitly expect zero native iterations at 562, 576, 618 and 632 cycles, respectively, and exactly one at 563, 577, 619 and 633. The debt cases independently select six initial debts and sixteen effective budgets and use their sum as the requested budget. Each invocation compares CPU state, Board, devices and observer counts against the generic interpreter before checking the native count.

The focused log records 8,582 passing cases, including 3,354 with native execution. The working-tree test SHA256 is `43522074d3f82da0b67cb4b4b89fb05749884ece9ffd31bc489c8cb2722ac1e9`. I verified that the new oracle report and implementation manifest bind this test and the three previously reviewed production sources. Independent R05 generic and R06 native streams each record 465,556,336 bytes with SHA256 `3d64824543756fdfdd0306a50114ab56c6f8d9bb67ecc245000464a1fc5eaf8e`.

The correction changes the fixture only. The prior 42,000-tick campaign evidence still applies to the reviewed sprite code. Native target and release acceptance remain separate integration work. I checked the fix diff, focused log and hashes without repeating the full suite.
