# Stage B: dispatch hot continuation opcodes directly

This candidate starts from Stage A commit
`d8ebb80753c54b376a55ee90ee3434c55aadc6d7`. The source include SHA-256 is
`2f34402cfdf84c56dacddaaf5ec96e29ec44b27fe687709455a5e27b2675e5b3`.
The cheap wrapper prefilter remains. Inside the runner, one opcode-top-nibble
switch routes directly to the existing handlers. Only the shared data handler
retains a local kind discriminator; branch/DBcc uses a local boolean.
Arithmetic, memory-access ordering and commit logic are unchanged. Explicit
`hot_done` exits replace rejecting breaks so a switch cannot accidentally
commit rejected tentative state. This stage adds no opcode or memory range.

## Correctness and activity

The new fixture places each of the 65,536 opcode encodings after a committed
native NOP, plus six two-op positive controls. All 65,542 complete CPU/board
states agree with the independent frozen R14 interpreter on both old and new
source. The RED source fails all 65,542 internal-classifier assertions; the
candidate passes them with zero classifier calls from inside the heavy runner.
The wrapper still performs its cheap prefilter, and all positive controls
actually retire both instructions natively.

The old/new per-opcode retirement matrix is byte-identical, SHA-256
`4d19d2bf748c91e6c54fd8111af26bc2fd638185435802ee8875c01a802b1608`.
The retained gzip file contains those 65,536 one-byte counts. It is activity
evidence, not guest ROM data.

Existing data, control and odd-host-buffer suites pass another 696,760
complete-state cases, for 762,302 total. Both reset/input-only quiet replays
match all 23 canonical files. Every existing native counter is identical at
updates 0, 300, 360, 600 and 1,200; gameplay hot retirements remain 651,116.
No guest observer, state restore or ROM patch is used in replay.

## Exact emitted tradeoff

Only the board translation unit is recompiled. All other objects come from
root's actual executed Stage A image. Its RAW is byte-identical to Stage A's
earlier relink, so that baseline assembly is tied to the measured image.
`assembly/commands.json` contains the exact build and link invocation.

| Emitted property | Stage A | Stage B candidate |
| --- | ---: | ---: |
| Runner | 3,552 B | 3,512 B |
| Local frame | 48 B | 52 B |
| Total text | 268,260 B | 268,188 B |
| Rodata | 25,408 B | 25,408 B |
| Selector | 1,068 B | 1,036 B |

Saved registers, allocated BSS symbols and JO_WORK placement remain unchanged.
The candidate ELF SHA-256 is
`614360c01f6fad33634d033fdadfe1816d70baf69cf1153ebfdf38d875c1328c`.

The original **frame-no-growth gate fails**. Its result remains unchanged in
`assembly/shape.json`. The additional word at SP+48 holds MOVE destination mode
across destination preflight, write and final flag selection. It introduces
one store and five emitted load sites; it is not a new buffer, saved register
or recursive frame. Register allocation also moves cost and retired count to
stack slots and reloads the program base through its global-address register.

For the same canonical-even, non-native-entry NOP continuation, the exact
selected path executes 85 instructions on Stage A and 72 on Stage B, including
delay slots. Stack accesses on that path increase from three to six. The path
conditions and every selected instruction are retained in
`continuation-audit.json`. This is a static instruction count, not a cycle
estimate or a claim of native speed. Root accepted this exact +4-byte scalar-frame exception for the native A/B,
as recorded in `frame-exception.json`. The historical failing gate is not
changed. Native timing and adoption remain pending.

## Reviews and reproduction

Independent static review by performance_trace and root found no semantic
blocker. Their review does not substitute for native timing and does not erase
the frame gate failure. Root owns the sole full-audio A/B and adoption decision.
The source and emitted comparison remain isolated from later sprite/HUD work.

Scratch drivers are retained with their original workspace layout. Restore
them to `host_tools/r15-hot-dispatch/` to rerun; complete commands and input
hashes are also in each receipt. `rewrite_dispatch.py` records the one-time
body-moving transformation from Stage A, not a runtime dependency. No SDK,
audio/graphics allocation, core API or guest ROM changes are included, and this
package contains no disc images.

The two compiler assembly extracts retain their exact original bytes, including
four lines with trailing tabs. `generated-assembly-format.json` records the
formatting-only qualification; production, tests and other evidence pass the
whitespace check.
