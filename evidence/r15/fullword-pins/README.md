# Full-word pin reuse candidate

This isolated candidate starts at adopted `2f1e6b3`. It does not include the
pending 16 KiB disc-cache experiment. Only `src/assets.c` changes in production:
an initially full background word whose 32 entries all lie inside the BG pool
uses 32 ascending typed byte pin ORs. The original sparse loop handles every
partial word and the final word, including its unusual top-bit form.

All source-view validation, destination bitmap union, pin masks, active
membership, counts, IO, and resource ownership remain as before. No static
storage or heap allocation is added. **Native performance remains pending.**

## Measured work and actual SH-2 shape

The exact host replay on `2f1e6b3` finds 551 reused background views during
600–1200. Their old loop performs 251,776 pin iterations. Of these, 239,904
(95.28%) belong to 7,497 full words, averaging 399.84 pins per update.
`work_report.json` binds the replay library and data; the original analysis
driver and frame records are in `host_tools/r15-render-remainder`.

The byte-identical final LTO of the executed control shows the old next-bit
search and its `@(60,r15)` offset spills. Its 32 successive pin paths execute
1,232 instructions per full word. The private candidate link emits a six
instruction dense loop:

```asm
mov.b @r1,r2
dt    r3
or    r7,r2
mov.b r2,@r1
bf.s  .L3812
add   #4,r1
```

That loop performs the same 32 ordered byte writes in 192 instructions, with
no helper call or stack access. These counts exclude per-word guards/setup
and are **not cycle counts or a speed prediction**. The final LTO can change
layout and register allocation elsewhere, which the native test must assess.

The private link preserves data at 1,628 bytes and the `_frame` local stack at
264 bytes. Cache, views, active pins, counts and demand objects retain their
exact extents. Text grows by 104 bytes; whole-ELF BSS shrinks by 32 bytes from
alignment padding. No new named static object is present.

The control sidecar is byte-identical to executed ELF SHA-256
`9c76c07d059d46846c5287541fe7440eec1253dd560d5282d7ed9ab1a00e96a0`.
The private candidate ELF SHA-256 is
`a29d4486cd131e9c30693cccbdd5ccc8602ca0d145a171af7cb6a8eb765d6951`;
it has not been executed as a Saturn image. `assembly-provenance.json` and
`layout.json` retain exact flags, input hashes, symbol extents and link identity.

## RED, GREEN and output parity

The new activity test first ran against unchanged production. Pins, bitmap,
counts and IO were correct; the sole failure was the intended **32 searches
versus zero** expectation. `activity-red.json` preserves the source hash and
test result before the production edit.

All **56 focused graphics tests pass**: 53 existing tests and three additions.
The added cases cover a full word, mixed full/sparse words including word62,
an existing destination bit, untouched sprite pins, the final 31-slot word,
and deliberately malformed final-word metadata. Retired, incomplete and
same-view source rejection checks now also require zero searches and exact
unchanged pin state.

Activity is exactly zero searches for a valid full word; six searches for two
full words plus two three-bit partial words; 31 searches for the last valid
word; and 32 for its deliberately malformed full-word form. The host-only
instrumentation and mutator are never linked into the Saturn executable.
Existing per-operation checks independently reconcile every active bitmap bit
and pinned count with actual nonzero entry pins.

The original 1,200-update play-v1 comparison with two-frame delayed display
passes for **1,331,191,440 identical bytes**, including commands, keys, both
VRAMs, CRAM, registers, Board and stream state. Both variants report identical
168,019 asset requests, 593,920 scanned map cells and 40,776 written map cells.
The proof streams are processed in memory; `renderer-parity.json` retains the
per-area hashes, exact input hashes and compiler commands.

Root reviewed the exact 11-line production diff and the design and found no
static blocker. That review is recorded as static, not as independent repeated
test execution. The focused gates passed; unrelated whole-suite fixture
failures were not rerun or represented as passing.

## Reproduction and remaining gate

```sh
python3 -m unittest discover -s tests -p 'test_graphics_*.py' -v
python3 tools/graphics/compare_renderers.py \
  --baseline /workspace/scratch/2e50c771c446/caveman-r15-palette-integrated \
  --candidate /workspace/scratch/2e50c771c446/caveman-r15-fullword-pins \
  --program /workspace/scratch/2e50c771c446/recovered/r13-inputs/MAIN.BIN \
  --graph /workspace/scratch/2e50c771c446/recovered/r13-inputs/GRAPH.BIN \
  --out /path/to/new-output-directory --ticks 1200
```

Root owns the subsequent isolated full-audio native A/B at checkpoints
300/360/600/1200. Total elapsed time, exact digests, full graphics/audio and
resource-lifetime checks decide adoption. No BIN/CUE delivery is authorized.
