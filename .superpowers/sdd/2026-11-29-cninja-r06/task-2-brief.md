### Task 2: New original effects and bounded PCM cache

**Files:** `src/sound.c`, `src/sound.h`, `data/audio/catalog.inc`, `data/audio/manifest.json`; audio asset conversion/verification/probe tools; `tests/test_sound.c`, `tests/test_sound_native.c`, audio stub, relevant Python audio tests. No Board edits.
**Interface:** Same ordered `sound_consume`/`sound_service` contract. Public copied-PCM playback; at most131072 bytes for aligned payloads plus pinned8-byte allocator headers in main-RAM cache. Separate `CnFxCacheStats` global with magic/version, capacity, current/peak usage, hits, misses, evictions, loads/failures and max asset bytes; root will bind its exact final layout in the native reader.

- [x] Capture the initial13 missing effects through the unchanged original sound CPU; extend to the remaining9 observed on the fixed42k route.
- [ ] Freeze22 finite masters/receipts, choose measured valid formats, prove per-slot and fragmented-SCSP bounds, and preserve32R05 payload hashes.
- [ ] Record red behavior tests for lazyload/cache reuse/eviction/alias invalidation, pre-music FX, failure cleanup and command ordering.
- [ ] Implement the minimal public-API cache and silent ring priming, generate catalogue and incremental reproducible asset builder.
- [ ] Run real-payload native-stub and command tests plus conversion/quality checks. Prepare bound native diagnostic for all new effects/cache churn and music transport.

