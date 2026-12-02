# Cadence recovery and delivery constraint

Ale confirms that R13A is slow from the title and instructs: **no BIN/CUE delivery until speed is fixed**. R14 remains a development checkpoint, not a successful speed fix.

The original clock in `src/cadence.h` is `375000/6439` updates/s (about 58.24), or `6439/375` ms per completed game update. Recover this cadence with graphics, music and effects enabled. Preserve the original program, all guest states and device semantics, 320 × 240 output, Jo Engine 2026.3 and no expansion cartridge. Do not change clocks, drop simulation steps, remove audio, conceal missed slots or report host fast-forward as console speed.

Use published R14 `3ee4502f5f01e6c414231c8548fe4e6e8e5e9c6e` as the immutable comparison source. Its exact full-audio rates are 17.543860 (title), 5.592841 (transition), and 6.606838 (gameplay) updates/s. Its gameplay logic/video wall means are 126.453333/20.410000 ms. Old R13A sampling evidence identifies candidate areas, not exact R14 cost percentages.

No new user-facing BIN/CUE packages or links while the speed goal is unmet. Private builds required for benchmarking remain allowed. Source, plans and measured evidence may be retained and published under the prior authorization. There is no need for another permission checkpoint for reversible development.

Success requires original cadence within timer/presentation tolerance in title and active-gameplay windows, plus a representative extended route with no sustained accumulation of missed slots, matching independent guest state, full audio and rendering checks. A small average gain does not satisfy this requirement. Physical-hardware acceptance remains separate and must never be invented.
