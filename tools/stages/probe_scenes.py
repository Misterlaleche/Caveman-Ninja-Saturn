#!/usr/bin/env python3
"""DIAGNOSTIC ONLY: select original scenes before the original loader executes.

These runs cannot be used as retail acceptance or as evidence of a completed
phase. The original ROM and PC are unchanged. The isolated host binary writes
the selected scene/round to two original device registers once at PC 0x16B0.
"""
import argparse
import concurrent.futures
import hashlib
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tests"))
from test_graphics_video import write_headers
sys.path.insert(0, str(ROOT / "tools/graphics"))
from run_replay import snapshot_sources


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--ticks", type=int, default=1200)
    parser.add_argument("--scene", type=lambda s: int(s, 0), action="append")
    parser.add_argument("--jobs", type=int, default=2)
    parser.add_argument("--transition-contract", action="store_true",
                        help="Diagnostic only: at tick1200 publish the original scene38->44 completion writes")
    args = parser.parse_args()
    scenes = args.scene or list(range(0, 0x3c, 4))
    if any(scene < 0 or scene > 0x48 or scene % 4 for scene in scenes):
        parser.error("Scene selectors must be multiples of four in 0..0x48")
    if args.transition_contract and (scenes != [0x38] or args.ticks <= 1200):
        parser.error("The derived transition contract requires --scene0x38 and --ticks greater than1200")
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=False)
    headers = out / "stub"
    write_headers(headers)
    captured, hashes = snapshot_sources(out)
    sources = [captured / "tools/graphics/replay.c", captured / "src/assets.c", captured / "src/board.c",
               *sorted((captured / "src/core/src/m68k").glob("*.c"))]
    binary = out / "diagnostic_scene_probe"
    command = ["cc", "-std=c11", "-O2", "-Wall", "-Wextra", "-Werror", "-DCN_SCENE_PROBE=1",
               "-DCN_NATIVE_BLOCKS=1", "-DCN_FAST_POLLS=1", "-I", str(headers),
               "-I", str(captured / "src"), *map(str, sources), "-o", str(binary)]
    if args.transition_contract:
        command.insert(1, "-DCN_TRANSITION_PROBE=1")
    result = subprocess.run(command, capture_output=True, text=True)
    (out / "compile.log").write_text(result.stdout + result.stderr)
    if result.returncode:
        raise SystemExit(result.stderr)

    def run(scene):
        target = out / f"scene_{scene:02x}"
        target.mkdir()
        invocation = [str(binary), str(ROOT / "data/regions/maincpu.bin"), str(ROOT / "data/graphics/GRAPH.BIN"),
                      str(args.ticks), "2", "play", str(target / "transitions.csv"),
                      str(target / "report.json"), str(scene)]
        result = subprocess.run(invocation, capture_output=True, text=True)
        (target / "run.log").write_text(result.stdout + result.stderr)
        report = json.loads((target / "report.json").read_text())
        report.update(exit_status=result.returncode, invocation=invocation)
        return report

    with concurrent.futures.ThreadPoolExecutor(max_workers=max(1, min(args.jobs, 3))) as pool:
        reports = list(pool.map(run, scenes))
    for path in (ROOT / "data/regions/maincpu.bin", ROOT / "data/graphics/GRAPH.BIN",
                 ROOT / "tools/stages/probe_scenes.py"):
        hashes[str(path.relative_to(ROOT))] = hashlib.sha256(path.read_bytes()).hexdigest()
    summary = {
        "scope": "Diagnostic scene initialization/graphics demand only; no completed-phase or retail acceptance claim",
        "intervention": {"pc": "0x0016b0", "device_writes": ["0x1bc000: selected scene", "0x1bc006: original round table"],
                         "round_table_rom_address": "0x033c4e", "program_or_pc_modified": False},
        "compile_command": command,
        "source_capture": "Compiled immutable source/ copy; original names below identify captured bytes",
        "inputs_sha256": hashes,
        "scenes": reports,
    }
    if args.transition_contract:
        summary["transition_intervention"] = {
            "scope": "Completion condition explicitly skipped; original transition/ending loader executes normally",
            "contract_rom_instructions": "0x033b52..0x033b84",
            "consumer_pc": "0x0017c0", "earliest_tick": 1200,
            "writes": ["bset0 at0x184d72", "previous selector0x38 at0x184d6c",
                       "next selector0x44 at0x1bc000", "ROM-table round6 at0x1bc006"],
            "program_or_pc_modified": False,
            "natural_phase_completion_claim": False,
        }
    (out / "summary.json").write_text(json.dumps(summary, indent=2) + "\n")
    print(json.dumps({"scenes": len(reports), "successful": sum(r["exit_status"] == 0 for r in reports),
                      "max_bg_pins": max(r["peak_background_pins"] for r in reports),
                      "max_sprite_pins": max(r["peak_sprite_pins"] for r in reports),
                      "unsupported_seen": sorted(set(r["unsupported_seen"] for r in reports))}, indent=2))


if __name__ == "__main__":
    main()
