# Native execution bounded by board events

Validated native improvement, not a completed speed fix. Base: Stage B `403861845c3fd69d345e1203ebffc0304c3af2b6`.

The scheduler executes only admitted native bodies up to the next vertical/raster event. A refused suffix returns to the original containing scanline before ordinary interpretation. It preserves the guest clock, residual instruction debt, all device state and callback guards. Stage fill/copy entries stay under the original scheduler because their generation notifications are grouped per invocation. See the design plan for the complete argument.

## Evidence available

- RED: all 3,736 complete-state triples agreed, but 753 required activity cases failed with unchanged production code.
- GREEN: 3,736 triples agree with both the frozen independent R14 core and the prior line scheduler; 3,648 cases reduce ordinary slices, from 1,009,416 to 51,122 in aggregate. All 753 activity assertions pass.
- Existing idle-span regression: 5,837 complete-state cases pass, including 4,289 reductions and all 13 entry paths.
- Input-only play-v1: all 23 canonical files are byte-identical across 1,200 updates. Gameplay ordinary slices fall from 83,740 to 23,992. Native family counters redistribute because larger budgets allow existing bulk bodies to consume old scalar tails; those counters are not asserted equal or hidden.
- Renderer comparison: each variant executes its own board/core. All 1,331,882,640 compared bytes match across 1,200 updates, including VDP memory, commands, registers, board, devices, streaming state, and map/palette generations. Each builds 1,200 frames.
- SH-2 prelink: .text +336 bytes, unchanged allocated object sizes, .bss -36 bytes of alignment, unchanged JO_WORK. Usable heap 400,944 bytes exceeds the hard 400,248-byte requirement by 696. Actual native-build identity is exact in every allocated section and in the complete RAW image.

No original-cadence, physical-Saturn or completed-fix claim is made. The additional boundary/fault/protection gate and full-audio native measurement pass. Representative extended gameplay and the original cadence remain unproved. No user-facing BIN/CUE is delivered.

## Additional edge gate

906 targeted cases pass: 902 complete frozen/current/candidate triples and four explicitly qualified stage-generation pairs against current per-line native behavior. These include 120 accepted native protection cases, seven explicit HBlank boundaries and 27 full-clear prefixes forced across line 8, raster 121 or line 248 followed by the first event line. Both banks and matching/unrelated latch states are covered. Bank toggling itself is an unsupported generic suffix, not an invented native route.

## Full-audio native result

| Window | Stage B | Event spans | Elapsed difference |
|---|---:|---:|---:|
| Title 300–360 | 2,013 ms | 1,977 ms | -36 ms |
| Transition 360–600 | 24,360 ms | 20,419 ms | -3,941 ms |
| Gameplay 600–1200 | 60,496 ms | 50,036 ms | -10,460 ms |
| Aggregate 300–1200 | 86,869 ms | 72,432 ms | -14,437 ms |

Gameplay is 11.991366 updates per emulated second, still well short of 58.24. Gameplay logic is 38,770 ms and video is 8,036 ms. All four state digests, graphics and audio gates pass with the source unchanged. Transition video increases by 20 ms (4,491 to 4,511); capture costs and all window details remain visible in native-decision.json. No isolated sprite-block gain is added to these figures.

The exact executed ELF is fc7a3b596c12dd7cad9bc13a355b89aa8b3a481cba46568b1a73dadbbb279854 and RAW is 49dae089e7140c555e044d6057f3c98ceb4648dab34853758508584ce0b7c5ca. The full allocated image and six key function bodies match inspected preflight. The partial-suffix wrapper adds 128 known stack bytes before unchanged callees; this bounded nonrecursive tradeoff was reviewed against the retained 16 KiB stack reservation. It is not a measurement of whole-program stack peak. Hard JO_WORK and heap gates pass unchanged.
