# Conservative sprite-chain rejection

## Measured opportunity

The original `play-v1` route still visits all 256 sprite descriptors per update.
The existing per-piece clipping preserves the image, but it happens after chain
height decoding, signed-coordinate conversion, mirror/flip preparation, and the
piece loops. The actual optimized SH-2 code calls a variable-shift helper while
decoding the chain height, before any piece can be clipped.

An independent geometry counter replayed the original 1,200 updates. Its
visible-piece counts match the real renderer's `decoded_pieces` delta on every
update. The conservative whole-chain rejection can skip geometry preparation
for 13,002 of 15,360 non-flashing descriptors in the title window (84.65%), and
132,818 of 153,370 in gameplay (86.60%). This is work removal, not an estimate of
native elapsed savings. `sprite-cull-work-counts.json` retains the window totals.

## Design and bounds

Add two raw-coordinate interval tests immediately after the existing flash
skip, before chain-height decoding. A chain is rejected when raw Y is in
[248,392] or raw X is in [256,448]. The values refer to the low nine coordinate
bits, independently of palette, flash, shape, and flip bits.

For signed raw Y `r`, height `h <= 8`, and piece index `0 <= m < h`, the original
unmirrored piece origin is `232 - r - 16*m`; the mirrored origin is
`r - 8 + 16*m`. Every piece is outside the open intersection interval
`(-16,240)` when `r >= 248` or `r <= -120`. These signed ranges are exactly raw
Y [248,392]. For signed raw X `r` and column `0 <= c < 2`, the corresponding
origins are `272 - r - 16*c` and `r + 32 + 16*c`. Both are outside `(-16,320)`
for `r <= -64`, exactly raw X [256,448]. The maximum chain extent determines
these conservative bounds; smaller chains can still survive and be rejected
by the existing exact per-piece test.

All surviving descriptors execute the unchanged path, preserving flash parity,
piece clipping, command and demand order, tile IDs, depth, texture assignment,
and the command-capacity overflow fallback. No extra RAM, production counter,
allocation, SDK change, compiler-option change, or presentation change is used.

## Test sequence and outcome

The activity test was added first. A generated test-only copy of `video.c`
counts entries to the existing geometry setup. With 255 invisible chains and
one visible neighbor, the baseline emits the correct single command but fails
the activity assertion: it performs 256 setups. The candidate performs one.
This counter is absent from production. The recorded RED and GREEN logs are
`sprite-cull-red.log` and `sprite-cull-green.log`.

The immutable R11 renderer oracle passes both before and after implementation
for 3,072 combinations of all heights, both widths, global mirror, local flips,
flash/parity, the requested boundary and adjacent coordinates, and six command
capacities including zero. Visible neighbors check order and priority; the
reference demand pass uploads no additional tile; prepared and overflow paths
both run. Commands, keys, drops, and asset-lifetime error counters agree.

All 51 focused graphics tests pass. The original 1,200-update renderer comparison
also passes 1,331,191,440 bytes across VDP1/VDP2 VRAM, CRAM, registers, commands,
keys, guest Board, and asset state with two-frame presentation lag. Both variants
use the same immutable CPU; the renderer baseline is commit `12abeed`, including
palette and pin reuse. Exact inputs and outputs are recorded in
`sprite-cull-renderer-parity.json` and `sprite-cull-reference-provenance.json`.

## Actual SH-2 code

The final link was repeated with the actual retained palette-run objects and
`-save-temps -fverbose-asm`. The control ELF is byte-identical to the executed
palette ELF (SHA-256
`1344af7c712d4c796ec5513984bac0544fc4e42b0da82999aefb08775e11ce09`). A private
copy of the candidate `video.c` was then compiled with the unchanged O2 receipt
flags and substituted as the sole changed object. Neither the retained objects
nor any SDK or production source was modified by the audit.

Both emitted interval branches precede the chain-height shift helper in the
candidate. `draw_sprites` grows from 800 to 816 text bytes; its local stack frame
stays 96 bytes. Whole-ELF text grows by the same 16 bytes. Data remains 1,628
bytes and BSS remains 314,792 bytes. The 4,096-byte demand map and 16,560-byte
view array retain their exact addresses and sizes in the paired links.
`sprite-cull-assembly-provenance.json` records inputs and complete commands;
the two small `sprite-cull-*-prefix.s` excerpts show the emitted prefix.

## Adoption gate

The root agent reviewed the bounds statically before implementation. That was
a static review, not independent execution. Native full-audio title,
transition, and gameplay comparisons remain the adoption gate. No native
speedup is claimed here, and this change does not establish the original
cadence or authorize delivery of a BIN/CUE.
