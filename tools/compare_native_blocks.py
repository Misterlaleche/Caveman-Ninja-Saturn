#!/usr/bin/env python3
"""Replay identical ROM inputs through base, polls, native loops and slice execution.

Host elapsed time is deliberately not used as a Saturn speed measurement.
The comparison covers every per-frame state/event digest, all complete periodic
snapshots and observed graphic resources. Full CPU state is additionally tested
by test_native_blocks.c and test_native_sort.c.
"""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--program", type=Path, default=ROOT / "data/regions/maincpu.bin")
    p.add_argument("--output", type=Path, required=True)
    p.add_argument("--frames", type=int, default=1200)
    p.add_argument("--scenario", choices=("play", "attract"), default="play")
    args = p.parse_args()
    out = args.output.resolve()
    out.mkdir(parents=True, exist_ok=False)
    sources = [ROOT / "tools/host_runner.c", ROOT / "src/board.c",
               *sorted((ROOT / "src/core/src/m68k").glob("*.c"))]
    inputs = [*sources, *sorted((ROOT / "src").rglob("*.h")),
              *sorted((ROOT / "src").rglob("*.inc"))]
    before = {str(x.relative_to(ROOT)): sha(x) for x in inputs}
    records = {}
    commands = []
    for name, defines in (("base", []), ("polls", ["-DCN_FAST_POLLS=1"]),
                          ("native", ["-DCN_FAST_POLLS=1", "-DCN_NATIVE_BLOCKS=1"]),
                          ("sliced", ["-DCN_FAST_POLLS=1", "-DCN_NATIVE_BLOCKS=1", "-DCN_SLICE_EXEC=1"])):
        exe = out / (name + "_runner")
        command = ["cc", "-std=c11", "-O2", "-Wall", "-Wextra", "-Werror",
                   *defines, "-I", str(ROOT / "src"), *map(str, sources), "-o", str(exe)]
        commands.append(command)
        with (out / (name + "_compile.log")).open("w") as log:
            subprocess.run(command, stdout=log, stderr=subprocess.STDOUT, check=True)
        command = [str(exe), str(args.program.resolve()), str(args.frames),
                   str(out / name), args.scenario, "quiet"]
        commands.append(command)
        with (out / (name + "_run.log")).open("w") as log:
            subprocess.run(command, stdout=log, stderr=subprocess.STDOUT, check=True)
        report = json.loads((out / name / "report.json").read_text())
        if report["completed_frames"] != args.frames:
            raise RuntimeError(name + " did not complete the requested route")
        records[name] = report
    paths = [Path("events.csv"), Path("usage.json"),
             *sorted(x.relative_to(out / "base") for x in (out / "base/snapshots").glob("*.json"))]
    differences = []
    matched = {}
    for path in paths:
        hashes = {name: sha(out / name / path) for name in records}
        matched[str(path)] = hashes
        if len(set(hashes.values())) != 1:
            differences.append(str(path))
    native_counts = records["native"].get("native_fused_iterations", [])
    all_exercised = bool(native_counts) and all(x > 0 for x in native_counts)
    slice_counts = records["sliced"].get("slice_execution", {})
    slice_exercised = slice_counts.get("executions", 0) > 0
    after = {str(x.relative_to(ROOT)): sha(x) for x in inputs}
    unchanged = before == after
    result = {
        "passed": not differences and all_exercised and slice_exercised and unchanged,
        "frames": args.frames, "scenario": args.scenario + "-v1",
        "rom_sha256": sha(args.program), "source_sha256": before,
        "sources_unchanged": unchanged, "commands": commands,
        "compared_files": len(paths), "differences": differences,
        "all_native_blocks_exercised": all_exercised,
        "native_fused_iterations": native_counts,
        "slice_execution": slice_counts, "slice_exercised": slice_exercised,
        "final_state_fnv32": {name: r["final_state_fnv32"] for name, r in records.items()},
        "file_sha256": matched,
        "limits": ["Host replay does not measure Saturn speed.",
                   "Quiet mode disables per-instruction fault observers to exercise native blocks.",
                   "Periodic snapshots and per-frame FNV32 digests supplement whole-state unit tests; "
                   "they are not proof of every possible game route."],
    }
    (out / "comparison.json").write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps({k: result[k] for k in ("passed", "frames", "compared_files",
                     "differences", "native_fused_iterations", "final_state_fnv32")}, indent=2))
    return 0 if result["passed"] else 1


if __name__ == "__main__":
    sys.exit(main())
