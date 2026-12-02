# Palette preparation reduction

## Evidence and scope

The current 1,200-update original `play-v1` host route has no effective palette
writes during either 300–360 or 600–1200. A generated, diagnostic-only copy of
`board.c` counted actual changed palette words. Its renderer/disc counters and
current demanded IDs match the uninstrumented route on every update. The
four-view simulation consequently avoids all 60 title and 600 gameplay palette
conversions. During 360–600, 128 updates change the palette and 146 view rebuilds
remain necessary. Evidence is in `host_tools/r15-graphics-demand-trace/`.

The native `view_ms` counter covers scroll preparation and palette conversion
together; its approximately 2.4 ms/update is not an exclusive palette timing.
Native total elapsed time and identical output decide adoption. O2 is unchanged.

## Design

Add a palette epoch and word generation outside `Board` and all guest/replay
state. All effective palette writes through the existing byte, word, long, and
24-bit-alias bus paths notify once per changed word. Reset advances the epoch.
There is no production direct palette writer or partial board restore path;
future direct writers must notify with changed bits. The existing test-only
guest fixtures do not render restored states.

Each of the four existing renderer views keeps the epoch/generation for its
own converted palette. When it is available to build again, a matching nonzero
epoch and generation permit retaining its colors. All other cases execute the
original complete conversion and status-color overrides. No palette pixels are
copied between views. Pending/displayed views stay immutable, and the VBlank
CRAM upload remains unchanged.

A word-generation wrap advances the epoch. An epoch wrap becomes sticky zero,
which always takes the original conversion path, including after reset. This
prevents an arbitrarily old view from matching a wrapped key. Metadata is about
44 bytes: eight board bytes, eight per existing view, and one rebuild counter.
There is no raw-palette shadow, extra pixel cache, allocation, or SDK change.

## Validation order

1. Add board notification tests and renderer output/lifetime/work tests before
   implementation. Record the missing-interface RED result.
2. Add board metadata and the conversion counter without enabling reuse. Board
   tests must pass; the stable-view renderer test must then fail because the
   counter still increases. This establishes the intended behavioral RED.
3. Enable per-view palette reuse. Verify byte/word/long/aliases, unchanged and
   unrelated writes, reset, word wrap, sticky epoch wrap, all four views,
   disabled/re-enabled planes, late palette changes, and delayed presentation.
4. Run focused graphics/board gates and the original 1,200-update command,
   VRAM, CRAM, register, board, and asset-state comparison with both variants'
   board notification code active. The guest CPU implementation stays common.
5. Freeze source for root's full-audio exact-window native comparison. No image
   is a user deliverable; the cadence release gate remains unchanged.

## Host validation outcome

The behavioral RED is recorded at harness line167: after warming all four
views, the original conversion path rebuilds a fifth time on the first stable
reuse. The implemented candidate passes that test, including delayed old-palette
presentation, all four views, an aliased late byte edit, plane enable changes,
reset, generation wrap, epoch wrap, and the sticky-zero fallback.

All49 focused graphics tests,184 plain board checks,1,877,300 fast-board checks,
the native smoke check, and84,912 native-routine complete-state differential
cases pass. The1,200-update renderer comparison passes1,331,191,440 bytes across
commands, keys, VRAM, CRAM, registers, guest Board and asset state. Both variants
use the same CPU/board implementation with the notification-only metadata;
the baseline renderer/assets are unchanged R14 copies. The immutable R14
worktree was not edited. `palette-reference-provenance.json` records this setup.

Actual optimized renderer rebuild counts are12 at updates300 and360, then158
at600 and1200. Thus no color conversion occurs in either measured title or
gameplay window. This is removed CPU work, not a claim of native elapsed savings.

The aggregate `make test-r09` gate is **incomplete**: its translator check cannot
read the missing `evidence/r09/native_routines/translation.json`. The identical
failure is reproduced in the immutable R14 worktree. Its two C checks were then
compiled and run directly and pass. Logs and exact commands are retained in
`palette-validation.json`; this is not an all-suite-pass claim.

Production audit found no direct palette writer outside the bus/reset paths,
no partial Board restore API, and no renderer consumer that assumes the private
View size. Guest Board/device/CPU serialization structures are unchanged.
