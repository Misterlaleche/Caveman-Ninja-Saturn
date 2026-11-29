# R06: fixed ordinary-input campaign through original round 3

## Verified scope

The fixed 42,000-tick tape `campaign_round3_pads.bin` starts at reset, reaches selector `0x04` / round 2 at completed tick **9,149**, follows the `0x0c` climbing route at tick **15,024**, and reaches selector `0x10` / round 3 at tick **39,454**. It continues playing that scene until tick 42,000. These are host executions of the original board. This file does not claim that round 3, the entire game, or a native Saturn campaign is complete.

Each tape record contains one big-endian active-low pad word and one big-endian system/coin word. The first 9,149 records are identical to the R05 tape. The remaining records include ordinary coin and start presses for both players. No emulated program, PC, RAM, selector, device state or saved state is changed by the replay.

The generator may read positions to choose buttons. The verifier and production-renderer replay consume only consecutive fixed words; they do not use positions to decide controls. The generator's preserved source is `campaign_generator.c`, with segment parameters in `campaign_round3_tape.json`.

| Completed tick | Selector / round | Player 1 X,Y | Player 2 X,Y | Serialized-state FNV32 |
|---:|---|---|---|---|
| 9,149 | 04 / 2 | 928,224 | 992,224 | 84579448 |
| 15,024 | 0c / 2 | 1388,201 | 1392,201 | 8718cb94 |
| 15,800 | 0c / 2 | 240,906 | 240,906 | 52cd73a8 |
| 23,000 | 0c / 2 | 240,208 | 240,208 | 2e22c7ae |
| 39,454 | 10 / 3 | 160,208 | 96,208 | 69aa540d |
| 40,000 | 10 / 3 | 304,140 | 304,192 | b4bc82cc |
| 42,000 | 10 / 3 | 473,192 | 475,192 | 72118727 |

The FNV values above cover the same serialized bytes as this oracle. They use the recorded host ABI and are not the different canonical FNV implementation used in older R05 reports.

## Exact independent replay

The independently extracted R05 tree was compiled with generic execution. A second execution used that same generic tree with a read-only instruction observer around the transitions. The current tree was compiled with `CN_NATIVE_BLOCKS`, `CN_SLICE_EXEC` and `CN_FAST_POLLS`. Sources were copied before compilation and every copied file was hashed into `oracle_round3/verified.json`.

All three streams contain **2,278,248,000** completed-state bytes and have the same SHA256:

`b26175801cad8ad639cae5977eded8ff1fe48097a511a37c915a6e7c87fb7500`

Each completed record contains the CPU state through `cycles_remaining`, the complete Board, and the complete BoardDevices. The nonsemantic `jmp_buf` bytes are zeroed; callbacks are outside the compared prefix. The bound flat-memory pointer is checked to be null. Stream bytes are hashed while passing through a pipe, without saving multi-gigabyte state files.

Input tape: **168,000 bytes**, SHA256:

`e700957c06c9f5f3f3ae64175ed8f436958cb6c029a9b8bc3842981815c28fd0`

Original World ver.4 program SHA256:

`b5653f72c96fab80e44f6b2c12eb93bed63b9a1386c32a4f7d732fbbaac578a1`

## Observed original transition

At instruction tick 39,453, the original proximity path reaches `0x033ada`, `0x033aec` and `0x033af4`. `D2` is `0xffffffff`; `D5` initially contains `0x00030010`, selecting scene `0x10` and round 3. The exit object is at `0x187216`, type `0xb2`, variant 4, position 128,128, with exit timer zero. The scene changes in the completed tick 39,454. The normal consumer at `0x0017cc` executes during tick 39,454; the round comparison at `0x001812` and regular loader at `0x00184c` execute during tick 39,475.

The `0x04` to `0x0c` transition similarly takes the original player-one proximity branch at instruction tick 15,023. It is not the exit object's timeout branch. Demo and attract words remain zero throughout the reported transitions. The evidence establishes the original exit and loader path; it does not infer a specific boss damage or kill instruction.

Fresh Ghidra results are under `../ghidra`. The original table at `0x033c4e` maps selectors 04/08/0c to round 2 and 10/14/18 to round 3. Exit records begin at `0x033b8c`. The new listing and exact bytes agree with the observed `0x033aac` exit and `0x033c74` proximity routines.

Ghidra's shipped `68000:BE:32:default` language uses a 68040 specification. Some original `66ff` bytes therefore produce inappropriate long-branch inference and incomplete decompilation. The object `0xca` pseudocode is not used as proof of a boss kill. Exact bytes, runtime observations and the narrowly inspected routines remain the basis of the claims above.

## Renderer coverage and original assets

`renderer_round3/renderer.json` covers every one of the **42,000** completed ticks on the actual production video/cache implementation with fake host VRAM and a two-frame display delay. It reports:

| Check | Result |
|---|---:|
| Missing resources / unsupported flags | 0 / 0 |
| Capacity / read / lifetime failures | 0 / 0 / 0 |
| Stale views / dropped commands / VRAM-bounds errors | 0 / 0 / 0 |
| Peak active views | 4 |
| Peak background / sprite slots pinned | 684 / 291 |
| Maximum VDP1 commands | 451 |
| Logical page reads | 3,284 |
| Maximum page reads in one frame | 24 |

Snapshots at ticks 15,800, 23,000, 40,000 and 42,000 are byte-for-byte equal between the independently extracted generic R05 execution and the production-renderer execution. `round3_reference/r05_generic_tick40000_board_320.png` shows the original river scene in round 3. `round3_reference/r05_generic_tick15800_board_320.png` shows the preceding climbing scene. These PNGs are host reconstructions from the original graphics and board state, not native Saturn captures.

The alternative ordinary-input tape `campaign_branch08_pads.bin` reaches selector 08 at tick 15,020. Its separate 23,000-tick production-renderer run also reports zero failures and unsupported flags. That tape has SHA256 `cc39d793106d8a5bfb249b1ea8e6c2784d6c041eb3da9e84a5b567e637e28d73`. After sprite-loop integration, its own independent R05 generic / R05 observed / R06 native streams each contain 1,247,612,000 equal bytes with SHA256 `d3db5db028ff3483415fb1a966433ab12e916251770fab4184a81e34f4fbe97e`; see `oracle_branch08_native/verified.json`.

## Audio events for the integration owner

`renderer_round3/sound_events.csv` preserves ordered sound requests for the entire verified tape; `sound_counts_round3.json` contains counts. Against the initial R05 catalog, the missing effect IDs emitted on this route were 17,21,22,23,27,2a,2e,34,36,37,38,3a,3b,3e,3f,46,4a,4e,51,56,58. The separately observed 08 route adds 4c. The 9d request is retained as an uncataloged driver/control case for audio analysis, not silently classified as a playable effect.

These are observations of the main board's requested commands. They do not by themselves establish audio playback, mixing or a particular audible effect identity.

## Native routine candidate

The read-only 11,000..23,000 instruction profile counted 429,710 entries at original `0x003294`, the unflipped sprite-packet construction loop. Ghidra's `directed/range_003100_003360.asm` and `function_00326a.c` show descriptor-driven construction from original object RAM and original ROM. The flipped path starts at `0x0032f0`.

An explicitly isolated diagnostic (`sprite_loop_cycles.c`) measures one continuing iteration on the generic R05 core with the original ROM unchanged:

| Entry | Descriptor attribute override | Instructions | Original CPU cycles |
|---|---:|---:|---:|
| 003294 | no | 19 | 272 |
| 003294 | yes | 20 | 286 |
| 0032f0 | no | 22 | 300 |
| 0032f0 | yes | 23 | 314 |

This candidate was subsequently implemented with exact ROM signatures, original object-RAM sources, even ROM descriptor sources, sprite-RAM destinations and count/budget guards. It leaves a full original iteration to restore instruction and bus metadata and falls back for observation, pending interrupt/trace, aliases or boundary cases. The post-integration 42,000-tick independent oracle remains identical to the hash above; the final renderer exercises 312,362 normal and 115,063 flipped native iterations. See `implementation.md`, `oracle_round3_native/verified.json` and `renderer_round3_native/renderer.json`. This is not a claimed Saturn speedup. `sprite_loop_cycles.log` records the four isolated timing cases.

## Reproduce the checked tape

From the repository root, with the independently extracted R05 sources available:

```sh
python evidence/r06/phases/verify_tape.py \
  --baseline /path/to/extracted_R05 \
  --tape evidence/r06/phases/campaign_round3_pads.bin \
  --out /tmp/cninja_round3_oracle

python evidence/r06/phases/render_tape.py \
  --tape evidence/r06/phases/campaign_round3_pads.bin \
  --out /tmp/cninja_round3_renderer \
  --snapshot-ticks 15800,23000,40000,42000
```

These checks were rerun after sprite-loop integration. They must be rerun again if the relevant board/native routines change during final integration. `implementation_identity.json` records the tested source hashes.
