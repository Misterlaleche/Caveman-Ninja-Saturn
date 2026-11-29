#!/usr/bin/env python3
"""Build and run the actual graphics cache/renderer through original host ticks."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tests"))
from test_graphics_video import write_headers


def snapshot_sources(output):
    """Compile immutable captured bytes while other agents work in the repo."""
    target = Path(output) / "source"
    files = [p for p in (ROOT / "src").rglob("*") if p.suffix in (".c", ".h", ".inc")]
    files += [ROOT / "tools/graphics/replay.c", ROOT / "tests/graphics_video_harness.c",
              ROOT / "tests/test_graphics_video.py", ROOT / "tools/graphics/run_replay.py"]
    hashes = {}
    for original in files:
        relative = original.relative_to(ROOT)
        data = original.read_bytes()
        destination = target / relative
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_bytes(data)
        hashes[str(relative)] = hashlib.sha256(data).hexdigest()
    return target, hashes


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--ticks", type=int, default=12000)
    parser.add_argument("--lag", type=int, choices=(0, 1, 2), default=2)
    parser.add_argument("--scenario", choices=("attract", "play"), default="attract")
    args = parser.parse_args()
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=False)
    headers = out / "stub"
    write_headers(headers)
    captured, hashes = snapshot_sources(out)
    sources = [captured / "tools/graphics/replay.c", captured / "src/assets.c", captured / "src/board.c",
               *sorted((captured / "src/core/src/m68k").glob("*.c"))]
    binary = out / "renderer_replay"
    compile_command = ["cc", "-std=c11", "-O2", "-Wall", "-Wextra", "-Werror",
                       "-DCN_NATIVE_BLOCKS=1", "-DCN_FAST_POLLS=1", "-I", str(headers),
                       "-I", str(captured / "src"), *map(str, sources), "-o", str(binary)]
    compile_result = subprocess.run(compile_command, capture_output=True, text=True)
    (out / "compile.log").write_text(compile_result.stdout + compile_result.stderr)
    if compile_result.returncode:
        raise SystemExit(compile_result.stderr)
    command = [str(binary), str(ROOT / "data/regions/maincpu.bin"), str(ROOT / "data/graphics/GRAPH.BIN"),
               str(args.ticks), str(args.lag), args.scenario, str(out / "transitions.csv"), str(out / "report.json")]
    result = subprocess.run(command, capture_output=True, text=True)
    (out / "run.log").write_text(result.stdout + result.stderr)
    sha = lambda path: hashlib.sha256(path.read_bytes()).hexdigest()
    for path in (ROOT / "data/regions/maincpu.bin", ROOT / "data/graphics/GRAPH.BIN"):
        hashes[str(path.relative_to(ROOT))] = sha(path)
    manifest = {"compile_command": compile_command, "run_command": command,
                "exit_status": result.returncode, "production_rom_modified": False,
                "diagnostic_board_ram_writes": False,
                "source_capture": "Compiled immutable source/ copy; original names below identify captured bytes",
                "inputs_sha256": hashes}
    (out / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    print((out / "report.json").read_text())
    raise SystemExit(result.returncode)


if __name__ == "__main__":
    main()
