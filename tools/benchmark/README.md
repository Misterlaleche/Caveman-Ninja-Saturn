# Fixed-input native cost benchmark

`fixed_input.py` creates a **diagnostic-only** Saturn build for repeatable CPU
cost comparisons. It does not change retail source or replace ordinary
cold-boot/controller acceptance. Host elapsed time is never reported as Saturn
performance.

The script copies and changes only `src/main.c` in a fresh generated tree. All
other source files and input data are symlinks used only for reads. These are
ordinary symlinks, not filesystem-enforced read-only mounts: keep the supplied
source stable while the benchmark runs. The script checks its source hashes
again after execution. It builds through the supplied source's existing
`build_saturn.py`, with that module's `ROOT` pointed at the generated tree.

## Run

Use a new output directory for each run. Keep the same SDK, BIOS, ROM, assets,
native runtime, input schedule and digest definitions for both sides of an A/B
comparison. `--fast-polls` is enabled by this script; additional supported build
options can be passed with repeated `--build-arg=--flag` arguments.

```sh
python tools/benchmark/fixed_input.py \
  --source /absolute/path/to/source \
  --output /absolute/path/to/new/benchmark-output \
  --sdk /absolute/path/to/joengine-2026.3 \
  --sdk-zip /absolute/path/to/joengine-2026.3.zip \
  --iso-tool /absolute/path/to/genisoimage \
  --runtime /absolute/path/to/Mednafen/AppDir \
  --bios /absolute/path/to/mpr-17933.bin \
  --host-events /absolute/path/to/independent/play-v1/events.csv
```

`--host-events` is optional for exploratory use. **Supply it for accepted A/B
evidence** and require `matches_host_play_v1_digests: true` in both reports.

## Inputs and checkpoints

The diagnostic copies the input and state-digest functions directly from the
supplied `tools/host_runner.c`, renaming only their function names. Their hashes
are recorded in `diagnostic_provenance.json`. The input call uses the pre-step
`board.ticks` immediately before the existing logic timing boundary:

- Default pad `0xffff`, system `0xfff7`.
- Coin at frames 300–304; Start at frames 360–364.
- Right at frames 480–1499; during that interval, attack when `frame % 20 < 10`
  and jump when `80 <= frame % 120 < 90`.

The ordinary native runner is invoked without `--play`; its only scripted keys
are fast-forward and native F5/F9 capture. No ROM bytes, PC, gameplay RAM, or
loaded emulator states are changed by the benchmark helper.

After completed-frame statistics and video work, immutable records at exact
ticks **600** and **1200** by default save cumulative logic/video/elapsed milliseconds and
the canonical `fnv1a32-cpu-board-devices-v2` state digest. Each record publishes
its validity marker last. The runner stops after an observed tick of at least
1201, ensuring the exact-1200 record is fully published even when F5 capture
interrupts the application mid-frame.

For title and gameplay measurements in one run, add:

```sh
  --checkpoints 300,360,600,1200
```

This selects completed ticks 300, 360, 600 and 1200, and reports the consecutive
windows 300–360, 360–600 and 600–1200. Use the same selection and the same
benchmark script for both sides of a comparison. The script accepts 2 to 16
strictly increasing, unique ticks from 1 through 4294967294, and rejects invalid
selections before creating the output directory. The native runner's stop tick
is always the final requested tick plus one.

The play-v1 input schedule uses the tick before the step: the 300 record is
before the first coin input, while the 360 record is before the first Start
input. These endpoints distinguish title/credit activity from later gameplay;
inspect the retained screenshots for the exact scene reached.

## Read the result

`benchmark_report.json` contains the requested exact records and checks.
`performance` describes the span from the first to the last requested tick;
`windows` describes each consecutive pair, with the update count calculated
from its actual completed ticks. The default retains its existing 600-update
performance fields. `mean_logic_ms_per_update` and
`mean_video_ms_per_update` are **means from cumulative deltas**, not sampled
medians. `updates_per_emulated_second` uses the exact endpoint elapsed-ms delta.
Zero or reversed elapsed windows and reversed cumulative logic/video counters
fail the measurement checks. Missing publication markers or incorrect tick
identities produce no performance window. The record array must also fit in
high RAM and match the exact symbol extent in the associated ELF.

Direct checksum work is outside the logic and video timers. These timers are
wall times: VBlank interrupt work, including music decoding, can occur inside
either timer. They do not measure exclusive game CPU or renderer cost.

Each elapsed window includes its first checkpoint's direct capture cost and
any intermediate checkpoint costs, but excludes its final endpoint's capture
cost. This sum is reported as `capture_overhead_ms_in_elapsed`; the default
pair also keeps `checkpoint_600_digest_overhead_ms_in_elapsed`. The raw elapsed
value is retained rather than silently subtracting diagnostic work.
Diagnostic code also changes
executable layout and cache behavior; compare identically instrumented builds
and retain ordinary retail runs as the separate product acceptance evidence.

When `--host-events` is supplied, `checkpoint_digest_checks` reports expected,
actual and match status for every selected tick. A missing or mismatched host
digest at any checkpoint fails `matches_host_play_v1_digests`. Both provenance
and the final report identify the benchmark script that performed the run,
including when its `--source` is a different checkout.

The independent host `play-v1` reference used for R01 has digests `f04ead09` at
tick 600 and `5f56553d` at tick 1200. Matching digests establish the recorded
checkpoint comparison; broader CPU equivalence remains the responsibility of
the separate differential tests.

Every run retains the generated `main.c`, exact source diff, source/input
hashes, build invocation, native invocation, build receipt and logs, exact
ELF/RAW/disc images, native observations, and native states retained by the
existing runner.
