# Event-span scheduler stack review

The exact assembly prelink adds at most **128 bytes of known scheduler-owned live stack** before a shared core/native subtree. The increase occurs when a partially completed native span calls the ordinary executor before returning. The direct native loop uses 20 fewer bytes than the baseline sliced route before entering the same selector.

| Path, including outer `_frame` | Stage B bytes | Candidate bytes | Delta |
|---|---:|---:|---:|
| Ordinary execution, before shared core | 296 | 280 + 100 = 380 | +84 |
| Partial span suffix, before shared core | 296 | 280 + 44 + 100 = 424 | +128 |
| Direct native loop, before shared selector | 296 + 48 = 344 | 280 + 44 = 324 | −20 |
| Partial suffix, before shared selector | 296 + 48 = 344 | 280 + 44 + 100 + 48 = 472 | +128 |

The outer frame changes from 264 local + 32 saved bytes to 248 + 32. The helper is 12 + 32; the newly outlined executor is 68 + 32; the sliced core is unchanged at 16 + 32. The selector adds the same 8-byte frame on call paths; its existing hot-run tail transfer is unchanged. All 25 inspected common core/native functions retain their local frame, saved registers, and static call/jump counts. The new wrappers have no dynamic allocation or additional outgoing stack arguments. The outer frame's single temporary 4-byte far-branch spill is balanced before a subsequent call, so it does not enlarge these call chains.

The +128 is an exact added scheduler-stack bound for these paths, not a full-program high-water measurement. Shared native/core callees, earlier callers and hardware interrupt stack remain additional. The heap remains 400,944 usable bytes against a 400,248-byte active requirement. No new allocated object or other unreviewed structural change was found beyond the recorded helper/scanline/executor outlining and partial-suffix nesting. Stage-map entry PCs 0x446/0x44e remain excluded from the native span loop.

`stack-review.json` records exact source and ELF hashes and binds baseline assembly to the executed Stage B image. No disc build or emulator was launched by this audit.
