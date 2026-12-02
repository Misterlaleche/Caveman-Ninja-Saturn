# Full-audio coarse SH-2 profile: c092, gameplay600–1200

**Qualified diagnostic PASS.** This profile ranks observable master SH-2 code
in the instrumented full-audio c092 configuration. Its percentages are not exact
production CPU shares, and it does not establish production CD/cache costs.
No disc is part of this evidence package or a user deliverable.

## Validity and measured effect

Both runs start from reset with canonical play-v1 input. All four guest digests,
native video/graphics acceptance and full-audio acceptance pass. There are no
sound load failures, cache prime failures or underruns. Read-only emulator
snapshots transport the histogram; none is loaded/restored and no ROM/guest
memory is patched. SDK2026.3 remains unchanged.

The actual application histogram is2,048 uint16 counters,256 bytes per bucket,
with a512-FRT-tick rearm period.4,444 diagnostic BSS bytes fit before the existing
JO_WORK alignment boundary. The400,944-byte main heap is unchanged, preserving
the696-byte necessary capacity margin for active music, the largest FX and its
32 KiB reader. The earlier16 KiB candidate was rejected at link time and never
ran. The4 KiB version collected95,912 samples; its highest counter is8,295,
with intact guards and no saturation. Exact timer/vector restoration passes.

| Gameplay600–1200 | Production c092 | Control | Sampling |
|---|---:|---:|---:|
| Elapsed ms |63,624|63,597|64,520|
| Logic ms |52,169|51,900|52,592|
| Video ms |8,446|8,353|8,412|

Sampling adds923 ms, **1.451%** of paired elapsed time. Logic rises1.333% and
video0.706%. These are emulated Saturn-clock times, not host throughput. Common
profiler support and code-layout effects are present in both runs; the control
is−0.042% total elapsed versus production but that near-equality does not prove
identical workload distribution.

The pre-DMA allocator gap shrinks8,656→780 bytes. At exact1200, control and
sample both have72 cache hits,15 loads/misses,9 evictions and254,226 logical PCM
payload bytes read. Their exact600/1200 sound/cache counter sets match. Production
counter reconstruction from retained1174/1214 observations and the canonical
command sequence gives74 hits,13 loads/misses and242,236 bytes at1200: the
instrumented configuration has **two extra loads and11,990 extra PCM bytes**.
Production eviction/current-allocation values at1200 were not reconstructed.
The inference is documented separately; no actual CD transfer cost is inferred.

## Conservative bounds

A function lower bound includes only bins wholly inside its sized ELF symbol.
A category lower bound additionally admits bins fully covered by multiple
symbols in that same category. Upper bounds allow all samples in any intersecting
bin to belong to that owner; they overlap and must never be added together.

| Code category | Certain sample share | Possible sample share |
|Existing native families|25.334%|33.686%|
|Bounded hot control/data runner|19.138%|20.447%|
|MC68000 interpreter and direct helpers|16.391%|17.782%|
|Native dispatch and eligibility guards|3.876%|10.913%|
|CD and filesystem functions|0.463%|10.820%|
|Observable audio functions (excludes masked/VBlank work)|0.122%|8.991%|
|Other exactly contained functions|2.035%|8.762%|
|Frame with inlined board/video work|7.701%|7.732%|
|Video functions|0.432%|2.027%|
|Compiler arithmetic helpers|0.166%|1.226%|
|Board memory bus and protection|0.551%|1.205%|

The hot runner's19.138–20.447% bound is substantial. The initial per-function
unresolved share is37.592%; category-only coverage recovers several bins around
small interpreter helpers without pretending to know their individual shares.
The compiler arithmetic helpers have a1.226% possible upper bound and do not
explain most of that uncertainty.

The hottest ambiguous interval0x0600da00..0x0600db00 contains148 bytes of
jo_cd_command,92 bytes of jo_cd_stop_read and16 bytes of jo_audio_stop_music.
Its8.649% cannot be assigned to one function from this histogram. The midpoint
lands in jo_cd_command, which is only a coarse descriptive clue. The report
lists every intersecting sized function and range, remaining gaps and separately
inferred ranges for unsized assembly globals. No guessed range is used to turn
an exact lower bound into a claim.

A relinked DWARF sidecar has byte-identical RAW data to the executed sample.
The source/midpoint tables are explicitly estimates. Inlined source estimates
show native_hot_control.inc20.033%, m68k.c12.624%, and fs.c9.249%, but these do
not replace the containment bounds or overcome mixed-function bins.

## Remaining limitations

Priority15 excludes equal/higher-priority IRQs and masked sections. In particular,
VBlank music decoding is absent even though full audio is enabled. The sampler
cannot observe itself, and periodic phase bias remains. Samples measure
observable PCs, not inclusive CPU time, wall time, SCSP cost or VDP activity.
The source is frozen c092, before the later sort/palette/cache candidates.

TOCR's serialized writable bits were initially compared directly to hardware
readback. The raw validation correctly failed because the hardware reads its
reserved upper three bits as ones. The validator now reconstructs only those
proven fixed bits (SDK sega_saturn.h582–583), while preserving all lower-bit
comparisons. The original raw-check failure is preserved by a read-only rerun;
CPU before/after restoration already matched exactly. No native source was
changed to satisfy this check.

## Reproduction and files

Restore source c092bf1b217a02d9d76cf89316d42d7b5070eb31 as the sibling worktree
caveman-r15-prefilter-integrated. Place the diagnostic scripts at
host_tools/r15-sh2-profile-audio within the workspace; provide the original SDK
ZIP, BIOS, canonical events and extracted GRAPH/audio inputs at the paths in
run_profile.py. The setup snapshots src/tools and checks their hashes. It never
edits production or SDK. The original development paths/hashes are retained in
setup_provenance.json and the two build receipts.

Run check_handler.py first (4,216 contexts/boundaries/saturation cases and six
required mutation detections), then run_profile.py link. A failed layout/capacity
gate prevents disc staging. Run run_profile.py control and analyze_profile.py
control. Only a successful control_validation.json permits run_profile.py sample.
After sample completes, run debug_sidecar.py and analyze_profile.py pair. The
built-in benchmark validates all four exact guest digests and native audio/video.
The production-cache-effect derivation is retained as a labeled inference.

The compact checkpoint directory includes diagnostic source, manifests, private
main diffs, build/layout/native/checkpoint receipts, histogram and full analysis.
It excludes discs, ROM/audio payloads and SDK contents. Exact executed BIN/ELF/RAW,
WAV and observational states remain in the private working evidence. Only verified
reproducible ISO/CD staging was removed; cleanup receipts list those operations.
