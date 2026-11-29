# R06 scene10 moving diagnostic

## Scope and intervention

This harness prepares an isolated native moving scene for original selector **0x10 / round 3**. It is separate from the 42,000-tick ordinary-input campaign and from the frozen tick-40,000 renderer diagnostic. It does not establish natural traversal, a completed round, or a Saturn speed result. Native execution remains root's integration step.

`scene10_hook.inc` is inserted only in the generated copy of `src/main.c`. The unchanged host `play-v1` input schedule starts from reset. At completed tick 500 the harness installs an instruction observer. The observer waits for the original ordinary-loader entry at **PC 0x0016b0**, reached during instruction tick **505**. It reads the original round word at **ROM 0x033c56**, then performs precisely these writes:

| Order | Operation | Value |
|---:|---|---:|
| 1 | `write16(0x1bc000)` | selector `0x0010` |
| 2 | `write16(0x1bc006)` | original ROM round word `0x0003` |

The hook immediately clears itself; the original instructions continue from the same PC. It does not change PC, ROM, game RAM, completion flags or the ending conditions. The two writes are explicit emulated-device setup, not ordinary player input. The probe and before-counter arrays are diagnostic host/Saturn variables outside the emulated machine.

Expected probe words are **[0x16b0, 505, 3, 2]**. The final element is incremented after each of the two writes. The seven native counters are sampled at the hook before removing the observer so the later report can distinguish activity after this scene setup from activity during boot.

## Independent host reference

`scene10_host.py` copies and compiles the extracted R05 sources with generic execution and the current R06 sources with native blocks, fast polls and slice execution. Both use exactly the same hook, its tick-500 arming, and the input/digest helpers extracted from the unchanged R05 `tools/host_runner.c`. All 1,200 completed CPU/Board/device states agree:

- Bytes per stream: **65,092,800**.
- SHA256: `181ee5cb6b0aa437ee45af7e2b4b09e460431b10bc27ca0eddee3f254152f695`.
- Both probes: **[5808, 505, 3, 2]**.
- Detailed source bindings: `scene10_host.json`.

The canonical checkpoint file is `scene10_events.csv`:

| Completed tick | Pad / system | PC | Cycle debt | State FNV32 |
|---:|---|---|---:|---|
| 600 | `fff7` / `fff7` | `00116c` | -16 | `79e7c95a` |
| 1200 | `fff7` / `fff7` | `001164` | -10 | `9c522427` |

Its SHA256 is `7ab4cc15c59f362cf569959f95a0af0d1e72089fc441aef8ad456d6297a2d889`. The host log records 2,778 normal sprite-packet iterations, 719 flipped iterations and 97,137 stage-copy iterations after the scene hook. These are host execution counts, not native performance measurements. Before/after raw arrays are in `scene10_host/r06_native.log`; both generic and native board snapshots are retained at each checkpoint.

Reproduce the host reference from the repository root:

```sh
python evidence/r06/phases/scene10_host.py --baseline /tmp/cninja_r06_baseline_r05
```

## Native wrapper and acceptance

`native_scene10.py` wraps `tools/benchmark/fixed_input.py`. Before preparing any executable, it checks the original ROM and GRAPH identity, hook and host-generator hashes, canonical checkpoint file, input and digest helpers, and every guest-execution source compiled into the host reference. Changed guest sources require regenerating the host reference. Audio and display integration are checked by the underlying native runner; they do not enter the independent guest-source equality check.

The wrapper modifies only the generated `main.c`, records the intervention and reference bindings in `diagnostic_provenance.json`, and preserves a complete `source_main.diff`. It automatically enables native blocks and slice execution. After root's native run, it requires:

- The fixed-input benchmark and both host checkpoints to pass.
- A 16-byte probe with the exact expected PC, instruction tick, round and write count.
- Exact 28-byte extents in the ELF for both `board_native_iterations` and `cn_stage10_before_native`.
- Monotonic native counters, and positive normal-packet, flipped-packet and stage-copy deltas after the scene hook.

It writes `scene10_acceptance.json` with these checks, the seven named counters and deltas, both checkpoint hashes, the exact ELF/final-state hashes and host/provenance bindings. As in the underlying benchmark, native timing is measured between completed ticks 600 and 1200 using the Saturn clock. No host wall-clock speed is presented as Saturn throughput.

Preparation was executed successfully without a build or emulator:

```sh
python evidence/r06/phases/native_scene10.py --source . --output evidence/r06/phases/scene10_prepared --stream-assets data/graphics/GRAPH.BIN --prepare-only
```

The generated main is `scene10_prepared/generated_source/src/main.c`; `scene10_prepared/preparation_check.json` confirms exact probe metadata, two write sites, one hook insertion, unchanged retail main, and that `src/main.c` is the only source file copied and changed. Other source files are links to the selected source tree, as in the existing fixed-input harness.

For the actual native run, root should choose a fresh output directory, remove `--prepare-only`, and supply the normal fixed-input options `--sdk`, `--sdk-zip`, `--iso-tool`, `--runtime`, `--bios`, `--audio-dir` and `--build-arg=--revision=R06`. `--seconds`, `--fast-forward` and `--record-audio` remain available. This task has not launched that run.

## Stable identities

| Artifact | SHA256 |
|---|---|
| `scene10_hook.inc` | `5635e4f73edf781c77a37c8ba064fbb1f334a8073228433fef131b116e72163e` |
| `scene10_host.py` | `99c418a1d2748504de6df5c341f5abca3cc68a19b6a5dfce4355f47fed69808c` |
| `native_scene10.py` | `602bae5b3f89beb7062667e1b0ff345aef194dca3baa20477cff79a28943f807` |
| Prepared diagnostic `src/main.c` | `21fa32508bce102d5ae1d041597e0ab654990ffee39180b4d33dc289c00a185c` |
| Unchanged retail `src/main.c` | `6d13b42a9f6926b17df92aee549f4d0c9993f6c30a3a9ddaeb5406a20d5c482c` |

### Meaning of “round 3”

“Round 3” is the original game's numeric table result: selector `0x10` indexes the 16-bit word at ROM `0x033c56`, whose exact value is `0x0003`. The checked original ROM hash is `b5653f72c96fab80e44f6b2c12eb93bed63b9a1386c32a4f7d732fbbaac578a1`. The natural tape observes this selector and value at tick39,454 and then continues original execution through tick42,000. The water/waterfall appearance at tick40,000 is not used to infer global level boundaries. These results do not establish that a global level has been completed, that this is “3 of 5” complete levels, or that the remainder of the numeric round has been covered. The moving scene10 harness enters the same selector by the separately disclosed two-write diagnostic setup.
