# R06 phase and sprite-loop integration

## Delivered production change

`src/native_sprite.inc` accelerates complete interior iterations of the original World ver.4 sprite-packet loops at **0x003294** and **0x0032f0**. It reads the original object's coordinates and attributes and the original ROM's eight-byte descriptors, then writes the same three words in each eight-byte sprite-RAM record. It preserves the fourth word and the live lanes in D0/D1. The flipped path applies the original `-dx-16` coordinate calculation and sprite flip bit.

The include, preparation and two entry-point checks are the only changes to `src/board.c`. `src/board.h` appends `CN_NATIVE_SPRITE_PACK` (5) and `CN_NATIVE_SPRITE_PACK_FLIP` (6). Board and BoardDevices layouts are unchanged. The native counter symbol now has seven words / 28 bytes; its inspection and Makefile integration belong to root.

Each entry verifies its exact original instruction bytes. The common exit bytes are also checked. Object reads must remain even and within ordinary board RAM, descriptor reads must remain even and within the immutable program, and writes must remain even and within sprite RAM. High address aliases are rejected before any 24-bit masking. At least one full next descriptor and sprite record remain in bounds. The existing `execution_is_unobserved()` guard excludes instrumentation, changed memory callbacks, pending eligible interrupts, trace, NMI, stopped CPUs and other CPU models.

Interior cycle charges are **272 / 286** for normal packets and **300 / 314** for flipped packets, depending on whether descriptor byte 1 overrides the object's attribute byte. The helper reserves **290 / 318** cycles for a complete next interpreted iteration, including the terminal DBF's extra four cycles. That original iteration reconstructs CCR, instruction and bus/fault metadata before a scanline slice may return. CPU timing and original game logic remain unchanged.

## Red / green and independent oracle

`tests/test_native_sprite.c` first failed with the expected missing-fusion result, while the generic and accelerated-disabled state still matched:

`sprite fusion expectation failed case=1 flip=0 count=7 budget=752 expected=1 got=0`

After the review correction it passes **8,582** differential and guard cases; **3,354** cases exercise native iterations. The expected state comes from executing the original instruction bytes in the actual generic 68000 core. Cases cover both attribute branches, alternating descriptors, counts 0/1/2/3/7/255/65535, negative and wrapped coordinates, every effective slice budget from 0 to 1,100 with zero debt, independent debt cases, explicit adjacent no-fuse/fuse thresholds 562/563, 576/577, 618/619 and 632/633, RAM/ROM/sprite boundaries, odd and high alias addresses, all instruction-byte signature mutations, mid-loop resumed entries, callbacks, trace, IRQ/NMI, stopped state and CPU-model fallback.

`sprite_oracle.py` independently builds the extracted R05 sources and the new sources against the same fixture. The reviewed fixture emits **465,556,336** CPU/Board/device/callback-count bytes per executable with SHA256:

`3d64824543756fdfdd0306a50114ab56c6f8d9bb67ecc245000464a1fc5eaf8e`

See `sprite_oracle_review1/verified.json` and `sprite_review1.log`. The original `sprite_oracle/`, `sprite_red.log` and `sprite_green.log` remain unchanged as historical evidence. Review identified that the first fixture coupled debt to budget modulo 19, so its nominal sweep covered only 58 effective budgets. The corrected sweep uses zero debt, then tests debt independently; each adjacent threshold asserts the exact zero/one native-iteration count and compares the complete architectural, Board and device result. This review correction changed only the test; the production hashes and existing campaign/renderer results remain applicable.

## Natural campaign and alternate branch

The fixed 42,000-tick ordinary-input tape reaches original round 3 at completed tick **39,454**. The separate 23,000-tick ordinary-input tape selects the alternative 08 route in round 2. Neither replay applies saved states, scene setup, PC changes or emulated-memory changes. The observer identifies the main route's original proximity exit and regular loader; it does not infer a specific boss kill instruction.

| Replay after sprite integration | Independently compiled streams | Bytes per stream | Common SHA256 |
|---|---:|---:|---|
| Main route, 42,000 ticks | R05 generic / R05 observed / R06 native | 2,278,248,000 | `b26175801cad8ad639cae5977eded8ff1fe48097a511a37c915a6e7c87fb7500` |
| Alternative 08 route, 23,000 ticks | R05 generic / R05 observed / R06 native | 1,247,612,000 | `d3db5db028ff3483415fb1a966433ab12e916251770fab4184a81e34f4fbe97e` |

The full current production renderer was replayed after integration for all 42,000 ticks. It reports zero missing resources, unsupported flags, stale views, command drops, capacity/read/lifetime failures or VRAM-bounds errors. It reaches four active views, 684 pinned background slots, 291 sprite slots, 451 commands, 3,284 page reads and a maximum of 24 page reads in one frame.

The route exercised **312,362 normal** and **115,063 flipped** new native iterations. Snapshots at ticks 15,800, 23,000, 40,000 and 42,000 match the independent generic R05 snapshots byte-for-byte. Bindings are in `renderer_round3_native/renderer.json` and `snapshot_match.json`. The images are original-asset host reconstructions; native Saturn timing and display acceptance remain root's integration gates.

The initial branch-08 renderer run covers every one of its 23,000 ticks with the same zero-error result. Its post-integration board stream is independently exact as shown above. Root owns any further native display acceptance.

## Explicit moving round-3 diagnostic

`native_scene10.py`, `scene10_host.py` and `scene10_hook.inc` prepare a separate moving selector-0x10 diagnostic. The hook is armed at tick 500 and executes at original PC0x16b0 in instruction tick505. It writes only selector0x10 to device0x1bc000 and the original ROM word at0x33c56 (round3) to device0x1bc006, then removes itself. This is explicit setup, separate from the natural 42k campaign and frozen tick40000 image.

Independent generic R05 and native R06 host executions agree for every one of the 1,200 completed ticks: 65,092,800 bytes, SHA256 `181ee5cb6b0aa437ee45af7e2b4b09e460431b10bc27ca0eddee3f254152f695`. The canonical native checkpoints are tick600 FNV `79e7c95a` and tick1200 FNV `9c522427`. The prepared generated main and provenance passed the static preparation check; no native build or emulator run was launched. The wrapper requires exact seven-counter ELF extents, the exact two-write loader probe, both host checkpoints, and positive pack/flip/copy activity after the hook. `scene10.md` documents the setup, reproduction, source bindings and pending native acceptance.

## General regression commands already completed

`make test` passed 98 Python tests (one skipped), cadence and 107 board checks. `make test-fast test-native test-r05` completed with:

- Poll tests: 1,877,223 checks, zero failures.
- Existing native blocks: 224,450 checks, zero failures.
- Existing native sort: 363,691 checks, zero failures; 128,102 accelerated comparisons.
- ROM-fetch contract: zero failures.
- Existing stage loops: 2,048 differential/guard cases passed.
- Sort prefix: 1,900 checks, zero failures.

Logs are `project_test.log` and `cpu_regression.log`. No further general suites or exploration were started after root's final handoff instruction.

## Source bindings and remaining integration work

`implementation_identity.json` binds the three production files, the new test, both tapes, original ROM, graphics, independent oracle reports and renderer report. The stable production hashes are:

| File | SHA256 |
|---|---|
| `src/board.c` | `838fbdd01d7029801828b7f8cb2f183cf93078bc467f29abd6e8fec56989646c` |
| `src/board.h` | `d31b0a2f94aa260c909b48785434453a97969a93aa0f3768ddf1768b826b1ea3` |
| `src/native_sprite.inc` | `788e313d3276a51f729a887ff832de6cd1369a704ab7526151c10ddb0c028bb2` |
| `tests/test_native_sprite.c` | `43522074d3f82da0b67cb4b4b89fb05749884ece9ffd31bc489c8cb2722ac1e9` |

Root coordinates formal review, Makefile/native-counter-reader integration, Saturn A/B measurements and release packaging. No SH-2 speedup, full-game completion or physical Saturn acceptance is claimed here. No commits, Mednafen sessions or historical-evidence changes were made by this task.

### Meaning of “round 3”

“Round 3” is the original game's numeric table result: selector `0x10` indexes the 16-bit word at ROM `0x033c56`, whose exact value is `0x0003`. The checked original ROM hash is `b5653f72c96fab80e44f6b2c12eb93bed63b9a1386c32a4f7d732fbbaac578a1`. The natural tape observes this selector and value at tick39,454 and then continues original execution through tick42,000. The water/waterfall appearance at tick40,000 is not used to infer global level boundaries. These results do not establish that a global level has been completed, that this is “3 of 5” complete levels, or that the remainder of the numeric round has been covered. The moving scene10 harness enters the same selector by the separately disclosed two-write diagnostic setup.
