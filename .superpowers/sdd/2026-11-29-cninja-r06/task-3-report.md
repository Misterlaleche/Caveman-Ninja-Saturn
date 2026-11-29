# Task 3 report — phases and original sprite-packet loops

## Status

Implemented and host-verified. Production files are stable for root's formal review, SH-2/native A/B and final integration. No commits or Mednafen runs. No edits to historical R03/R04/R05 evidence.

## Changed production / tests

- Added `src/native_sprite.inc`: exact original loops at 0x3294 and 0x32f0, guarded original object/descriptor/sprite ranges, normal/flip attributes and partial-register preservation, exact interior cycle charges 272/286/300/314, full final interpreted iteration reserved with terminal DBF cost.
- `src/board.c`: include / reset preparation / entry dispatch only.
- `src/board.h`: appended native counter IDs 5 and 6; Board layouts unchanged.
- Added `tests/test_native_sprite.c`: 8,582 differential/guard cases, 3,354 with native execution after review correction; independent real-interpreter expectations and `--emit` mode for separately compiled R05 comparison.

Root still owns Makefile, native counter-reader extent 28 / names, final build, native measurements and packaging.

## Verified campaign

Fixed ordinary-input tape reaches selector04/round2 at9149, selector0c at15024, selector10/round3 at39454, and continues to42000. The branch08 tape reaches08 at15020 and continues to23000. Inputs include ordinary coins/start; replay never modifies ROM/PC/RAM/devices or loads state. Original exit path33ada/33aec/33af4 and consumer17cc/loader184c are observed; no boss-kill instruction is inferred.

## Exact evidence

All paths below are relative to `evidence/r06/phases/`.

| Evidence | Result / digest |
|---|---|
| `sprite_oracle_review1/verified.json` | Current reviewed fixture: R05 generic vs R06 native, 465,556,336B each; SHA256 `3d64824543756fdfdd0306a50114ab56c6f8d9bb67ecc245000464a1fc5eaf8e` |
| `sprite_oracle/verified.json` | Preserved initial fixture: R05 generic vs R06 native, 444,291,120B each; SHA256 `00a61d44cccb607e5fbaa126f04be6478cb4617c4a05554aa1c0e4cf933ca2c9` |
| `oracle_round3_native/verified.json` | R05 generic / observed / R06 native, 42,000 ticks, 2,278,248,000B each; SHA256 `b26175801cad8ad639cae5977eded8ff1fe48097a511a37c915a6e7c87fb7500` |
| `oracle_branch08_native/verified.json` | Same three executables, 23,000 ticks, 1,247,612,000B each; SHA256 `d3db5db028ff3483415fb1a966433ab12e916251770fab4184a81e34f4fbe97e` |
| `renderer_round3_native/renderer.json` | All42k ticks, zero missing/unsupported/stale/drops/capacity/read/lifetime/VRAM errors; 312,362 new normal +115,063 new flip iterations |
| `renderer_round3_native/snapshot_match.json` | Independent generic and actual renderer snapshots15800/23000/40000/42000 exactly equal |
| `implementation_identity.json` | Hashes bind sources, tests, tapes, original ROM/GRAPH and reports |

Main tape SHA256 `e700957c06c9f5f3f3ae64175ed8f436958cb6c029a9b8bc3842981815c28fd0`; branch08 tape `cc39d793106d8a5bfb249b1ea8e6c2784d6c041eb3da9e84a5b567e637e28d73`.

Source hashes: board.c `838fbdd01d7029801828b7f8cb2f183cf93078bc467f29abd6e8fec56989646c`; board.h `d31b0a2f94aa260c909b48785434453a97969a93aa0f3768ddf1768b826b1ea3`; native_sprite.inc `788e313d3276a51f729a887ff832de6cd1369a704ab7526151c10ddb0c028bb2`; test_native_sprite.c `43522074d3f82da0b67cb4b4b89fb05749884ece9ffd31bc489c8cb2722ac1e9`.

## Existing suite status

`make test` passed98Python tests(1skip),cadence,107boardchecks. `make test-fast test-native test-r05` passed polls1,877,223; nativeblocks224,450; nativesort363,691; stage2048; sortprefix1900; ROMfetch0failures. Exact logs `project_test.log` and `cpu_regression.log`. Stopped general suites and further phase exploration at root's handoff request.

## Documentation / limits

Detailed behavior, guard contract, red/green evidence and reproduction: `implementation.md`, `campaign_round3.md`. Original-asset host views: `round3_reference/`. Ghidra directed listing and caveat about its68040superset decoding live under `../ghidra`; exact loop bytes and runtime oracle are authoritative for this implementation. These host results do not claim Saturn speed, complete round3/game completion or physical-hardware acceptance.

Audio owner received ordered events for42k and branch08 plus all missing command counts. Root/SDK formal code review and native acceptance remain integration work.


## Review round 1 — effective-cycle coverage correction

The Important review finding was confirmed: `budget - budget % 19` visited only 58 effective budgets despite 1,101 requested budgets. Before editing, the reviewed test was preserved as `task-3-reviewed-test.c` beside this report (SHA256 `b004c851529831bcea51359ac7ec2eb9cb44464951cb879526ce8ce6e175072c`). Only `tests/test_native_sprite.c` changed in this correction; the three production hashes above remain exact.

The corrected fixture independently visits every effective budget 0 through 1,100 with zero debt. It also asserts exact zero/one native iterations at the four adjacent rejection/admission pairs 562/563, 576/577, 618/619 and 632/633 for normal/flipped default/override descriptors. Independent debt cases use debts 1,17,18,19,20,752 with requested budget equal to the independently chosen effective budget plus debt. Every case retains the full CPU, Board and device comparison against execution of the original instructions.

Commands executed from the repository root:

```sh
cc -std=c11 -O2 -Wall -Wextra -Werror -DCN_NATIVE_BLOCKS=1 -DCN_SLICE_EXEC=1 -Isrc tests/test_native_sprite.c src/board.c src/core/src/m68k/*.c -o /tmp/cninja_r06_sprite_review1
/tmp/cninja_r06_sprite_review1 > evidence/r06/phases/sprite_review1.stdout 2> evidence/r06/phases/sprite_review1.log
python evidence/r06/phases/sprite_oracle.py --baseline /tmp/cninja_r06_baseline_r05 --out evidence/r06/phases/sprite_oracle_review1
```

Focused fixture output:

```text
sprite loops: 8582 differential/guard cases passed; 3354 accelerated
```

The independent R05 generic and R06 native binaries each emitted 465,556,336 bytes with SHA256 `3d64824543756fdfdd0306a50114ab56c6f8d9bb67ecc245000464a1fc5eaf8e`; `equal: true` is recorded in `evidence/r06/phases/sprite_oracle_review1/verified.json`. Current test SHA256 is `43522074d3f82da0b67cb4b4b89fb05749884ece9ffd31bc489c8cb2722ac1e9`. `implementation_identity.json` now binds that test and the new oracle while retaining the previous oracle binding. The old evidence was not overwritten. No production defect was exposed, so neither the 42k campaign nor any general suite was rerun for this correction.


## Moving scene10 diagnostic handoff

Prepared `evidence/r06/phases/native_scene10.py`, `scene10_hook.inc`, `scene10_host.py`, `scene10_events.csv`, `scene10_host.json` and the detailed `scene10.md`. The source of historical scene38 was read as the model; none of its files was changed.

The original-loader hook is armed at completed tick500 and fires at PC0x16b0 during instruction tick505. Its only two guest writes are write16(0x1bc000,0x10) and write16(0x1bc006,ROM[0x33c56]=3). It then removes itself. It stores probe [5808,505,3,2] plus seven before-counters outside guest state. This is explicit diagnostic scene setup, not natural traversal or a saved state. The ordinary 42k route and frozen tick40000 remain distinct evidence.

Commands completed:

```sh
python evidence/r06/phases/scene10_host.py --baseline /tmp/cninja_r06_baseline_r05 > evidence/r06/phases/scene10_host_generation.log 2>&1
python evidence/r06/phases/native_scene10.py --source . --output evidence/r06/phases/scene10_prepared --stream-assets data/graphics/GRAPH.BIN --prepare-only
```

Host checkpoints:

```text
frame,pad,system,pc,cycles_remaining,state_fnv32
600,fff7,fff7,00116c,-16,79e7c95a
1200,fff7,fff7,001164,-10,9c522427
```

Independent R05 generic and R06 native executions agree for all1200 ticks:65,092,800 bytes each, SHA256 `181ee5cb6b0aa437ee45af7e2b4b09e460431b10bc27ca0eddee3f254152f695`. Both probes are exact. Host activity after the hook includes 2,778 normal packets,719 flipped packets and97,137 stage-copy iterations. These counts are not native performance results.

Preparation validation passed and is recorded in `scene10_prepared/preparation_check.json`: generated main SHA256 `21fa32508bce102d5ae1d041597e0ab654990ffee39180b4d33dc289c00a185c`, original main unchanged, exactly one hook insertion and two guest write sites, and only the generated main copied/modified. The wrapper binds the host reference, requires exact ELF extents 16B for the probe and28B for each counter array, and will require the two host digests plus positive pack/flip/copy deltas after the hook. It automatically supplies native-blocks/slice-exec to fixed_input. Root may now run it in a fresh output directory with the normal SDK/runtime/BIOS/audio/revisionR06 options. No build or Mednafen run was started by this task.

### Meaning of “round 3”

“Round 3” is the original game's numeric table result: selector `0x10` indexes the 16-bit word at ROM `0x033c56`, whose exact value is `0x0003`. The checked original ROM hash is `b5653f72c96fab80e44f6b2c12eb93bed63b9a1386c32a4f7d732fbbaac578a1`. The natural tape observes this selector and value at tick39,454 and then continues original execution through tick42,000. The water/waterfall appearance at tick40,000 is not used to infer global level boundaries. These results do not establish that a global level has been completed, that this is “3 of 5” complete levels, or that the remainder of the numeric round has been covered. The moving scene10 harness enters the same selector by the separately disclosed two-write diagnostic setup.
