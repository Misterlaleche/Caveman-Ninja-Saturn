# Caveman Ninja R03: native original-ROM loops

The user has authorized continued port improvements, using WrestleFest as the
primary Saturn reference, and asked whether Ghidra can run in this environment.
Keep the existing 320x240 NTSC board/video implementation and improve original
68000 execution without changing the game's rules or skipping game updates.

## Approaches and decision

- A whole-ROM external recompiler needs additional bus, exception, timing and
  memory-budget adaptation. Keep the R02 experiment as research.
- Reconstruct bounded hot original routines in C, using the existing interpreter
  as a differential oracle. This follows the previously proposed and now
  authorized incremental native approach. Start with two measured loops.
- Changing the renderer or adding audio simultaneously would obscure the CPU
  measurement. Those remain separate future implementation steps.

## Contract

- Match CPU architectural and interpreter-visible state (excluding jmp_buf),
  Board memory, private DECO104 state, IRQ levels and cycle remainder.
- Never fuse across a scanline budget or consume an interrupt/trace/observer.
- Retain one complete interpreted iteration after each group, recreating all
  flags and access/fault metadata. Keep existing poll fusions independent.
- ROM signatures select only World ver4's 0x484 sprite clear (60 cycles for an
  interior iteration) and 0x11e14 strided RAM clear (30 cycles interior).
- Sprite writes affect the first four bytes of each eight-byte entry only.
  Strided writes use two 16-bit words, preserving 68000 alignment at addresses
  congruent to 2 modulo 4 and preserving D7's high word.
- A compile option plus runtime toggle permits direct base/native comparison.
- Ghidra outputs are inferred pseudocode, not original C or a speed result.
- Report emulated Saturn time separately from host elapsed time; no claim of
  physical Saturn testing. No sound completion claim in this change.

## Profile-driven extension: adjacent-object pass

The independent instruction profile and Ghidra recovered the same one-pass
ordering loop at 0x25d24. A prototype passed 361,440 whole-state differential
cases and a 1,200-tick real-ROM replay. Include the guarded production version:
unsigned primary byte and unsigned packed-word secondary key, stable equality,
one left-to-right pass only, interior path costs 172/180/254/260 guest cycles.
Reserve the worst-case 260-cycle interpreted iteration and reject unsupported
index, table, pointer, count or callback state. A full sort is not equivalent.
