# R08: later campaign phases and missing effects

## Intent and chosen approach

Continue Ale's phase implementation request on the existing Saturn port. The
original program already executes the later stage loaders. Ordinary two-player
inputs now reach selectors18/1c/20/28/2c/34/38 and the original ending. Rewriting
stage logic would duplicate working behavior; forcing wins would change it.
The chosen approach retains that logic, extends reproducible campaign evidence
and supplies eighteen absent original effects demanded by the new route:
1F 26 29 30 3C 3D 43 52 53 54 5A 5B 5D 5E 5F 60 63 64.

## Constraints

- 320x240 progressive NTSC, Jo Engine2026.3, no RAM expansion.
- Original program SHA256 b5653f72c96fab80e44f6b2c12eb93bed63b9a1386c32a4f7d732fbbaac578a1 remains unchanged.
- All54 current prepared audio payloads remain byte-identical.
- Music buffer262144 and FX WRAM cache131072 remain unchanged.
- New PCM16 big-endian samples retain complete original-driver tails, at most
  65535 frames each; document measured resampling and prove fragmented SCSP
  allocation for the entire catalogue. Do not replace absent effects by silence.
- Natural traversal consumes fixed pad/coin records from reset only; no ROM,
  PC, RAM, device, selector or saved-state intervention.
- Native shortened tests disclose diagnostic setup and bind reference, source,
  executable and state hashes. Private ROM/audio/disc/state bytes stay off GitHub.

## Deliverable and acceptance

Implement a strict input-tape extender and verify130000 ticks, including original
ending calls. Expected tape SHA256:
365f96a4e61761c0630e2ca95cd639703aa3fc9415907a954f3b22ce4439d2cc.
Preserve the accepted42000-tick prefix. Independent R05 generic, observed
generic and current native state streams must agree. Exercise the actual
renderer every tick with zero missing, capacity, lifetime, command, VRAM or
unsupported-mode failures. Preserve representative later-phase snapshots.

Capture new effects from the original sound CPU/driver, validate command order
and complete silent tails, generate catalogue and memory proof deterministically.
Tests must first fail for the missing effects, then verify actual content,
provenance and prior payload preservation. Native audio diagnostics exercise
all new effects with graphics I/O, music and cache churn; verify full waveform
tails and clean transport. Compare a representative late-phase native frozen
image against an independent original-asset reference.

## Limits and implementation choices

This scope is one natural route, not all alternate branches. Host ending
completion is not an end-to-end Saturn campaign or physical-hardware acceptance.
Performance is unchanged in scope. Control9D stays explicitly pending. Frozen
native diagnostics do not measure gameplay speed. Recovery of MAME and measured
sample sizes must be resolved before claiming audio completion. User's ongoing
implementation authorization covers these routine choices without another
approval pause.
