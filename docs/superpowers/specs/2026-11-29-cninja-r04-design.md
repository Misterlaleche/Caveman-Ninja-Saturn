# Caveman Ninja Saturn R04 design

## User intent and scope

Continue the authorized 320x240 Jo Engine port in three areas: support further phases, add original music and effects, and reduce CPU cost. R03 is the preserved baseline. This design records implementation choices made under that ongoing authorization; it does not claim the user selected these technical details.

## Existing behavior

The original 68000 program already contains the game's phase/enemy/boss logic. The resident graphics bank covers only the opening tested route. There is no audio consumer. R03 executes about2.36 updates/sec in its matched gameplay benchmark, with403.98ms mean logic cost. Completing new assets or detecting a phase is not proof of a fully correct phase.

## Graphics and phase support

Put every decoded original graphic ID on disc in a validated sector-aligned GRAPH.BIN. Keep 4096 chars in VDP1 and use demand-filled VRAM caches for sprites and backgrounds. Pin slots to all active frame tags and retire only when a newer displayed tag makes the older images unreachable. Validate IO and expose capacity/IO/missing-ID failures. Replace the large selected-bank allocation with metadata and page buffers, freeing high RAM for sound.

Alternatives considered: growing the resident opening bank cannot fit all original graphics; phase-specific hardcoded banks require a verified phase/resource map and risk animation gaps at transitions. Runtime demand resolves all original IDs without changing game logic, at the cost of disc reads and possible stalls that must be measured.

Reader interface: bool CnAssetRead(void *context,unsigned offset,void *destination,unsigned bytes). Requests are2048-byte aligned pages. assets_stream_init(unsigned file_bytes,CnAssetRead,void*) validates the source. Existing assets_init is retained for baseline builds. Renderer owns cache lifetime and visible-demand correctness. Root owns exact Jo FS reads and normal-disc integration.

## Original audio

Render authentic CNinja sound with a verified MAME executable and the user's original ROM. Capture all consumed latch commands, not guessed mappings from another game. Isolated diagnostic sound captures must preserve ongoing HuC6280/chip execution and prove their prefix against the normal game. Do not use FF as a fake neutral command.

Use resident SCSP PCM for effects and WAV music streaming. CDDA would contend with GRAPH.BIN data seeks; full live emulation of all original sound chips is not justified at the current CPU cost. Preserve master captures and document resampling, loops, unsupported controls and voice policy. Music plays at original real-time tempo; game-event changes follow completed original-game ticks. Exact arcade audio synchronization remains dependent on the game's slow cadence.

Proposed module boundary: sound_init(), sound_consume(commands,count,tick), sound_vblank(), sound_get_stats(). Consume each Board sound batch once, in order, immediately after board_step. Expose unknown commands, read failures, music underruns and playback counters. Keep audio work outside CPU logic timing.

## CPU execution

Opt-in CN_SLICE_EXEC with board_set_slice_exec(int). Reuse the original per-instruction execution body while moving setjmp recovery setup to one board slice. Keep original m68k_step_ex as differential oracle. Preserve guest cycles, debt, fault recovery, IRQ, trace, STOP and callbacks; conservative board guards fall back for foreign observers. Counters remain separate; do not change Board or runtime-stat ABI.

Alternative: more small ROM-specific loops would remove limited remaining dispatch. The slice entry attacks a per-instruction cost, with more demanding exception tests. Target A/B decides whether this improvement ships enabled.

## Integration and acceptance

320x240 NTSC, Jo Engine2026.3 pinned and read-only, no RAM cartridge assumed. Retail execution uses unmodified ROM, normal controller input, cold boot, no state loads or emulated-memory edits. Explicit diagnostic stage probes may test later graphics but never count as a natural playthrough.

Test malformed/truncated files, seek failures, non-sequential page access, cache pin/eviction/tag wrap, changed visible cells, sound batch order, unknown commands, original PCM provenance, exceptional CPU paths and whole-ROM replay. Build and read back every payload; inspect native graphics, audible playback and runtime counters. Compare CPU separately on identical inputs/bank; report the integrated streaming/audio cost separately. Save complete source and an honest verified release with evidence. No claim of arcade speed or complete-game coverage without measurements.
