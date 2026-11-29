#!/usr/bin/env python3
"""Build an isolated frozen-board Saturn renderer fixture; never launch it."""
import argparse
import difflib
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[4]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fixture", type=Path, required=True,
                        help="Directory emitted by freeze_snapshot.py")
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--sdk", type=Path, required=True)
    parser.add_argument("--sdk-zip", type=Path)
    parser.add_argument("--iso-tool", type=Path)
    parser.add_argument("--runtime", type=Path, required=True)
    parser.add_argument("--bios", type=Path, required=True)
    args = parser.parse_args()
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=False)
    source = out / "source"
    hashes = {}
    inputs = [p for p in (ROOT / "src").rglob("*") if p.suffix in (".c", ".h", ".inc")]
    inputs += [ROOT / "tools" / name for name in ("build_saturn.py", "verify_elf.py", "verify_disc.py")]
    inputs += [p for p in (ROOT / "data/audio/catalog.inc", ROOT / "data/audio/manifest.json") if p.is_file()]
    for path in inputs:
        data = path.read_bytes()
        relative = path.relative_to(ROOT)
        destination = source / relative
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_bytes(data)
        hashes[str(relative)] = hashlib.sha256(data).hexdigest()
    original = (source / "src/main.c").read_text()
    replacements = {
        '#include "board.h"': '#include "board.h"\n#include "frozen_frame.inc"',
        '        board_step(pad, system);': '        /* Diagnostic frozen completed Board: no CPU/gameplay steps. */',
        '    board_reset(program, CN_DEFAULT_DIP);': '    board_reset(program, CN_DEFAULT_DIP);\n    cn_graphics_fixture_apply();',
    }
    changed = original
    for before, after in replacements.items():
        if changed.count(before) != 1:
            raise ValueError("Diagnostic source anchor is ambiguous/missing: " + before)
        changed = changed.replace(before, after)
    (source / "src/main.c").write_text(changed)
    shutil.copyfile(args.fixture / "frozen_frame.inc", source / "src/frozen_frame.inc")
    shutil.copyfile(args.fixture / "manifest.json", out / "fixture_manifest.json")
    (out / "source_main.diff").write_text("".join(difflib.unified_diff(
        original.splitlines(keepends=True), changed.splitlines(keepends=True),
        fromfile="production/src/main.c", tofile="diagnostic/src/main.c")))
    build = out / "build"
    command = [sys.executable, str(source / "tools/build_saturn.py"), "--sdk", str(args.sdk.resolve()),
               "--output", str(build), "--stream-assets", str(ROOT / "data/graphics/GRAPH.BIN"),
               "--program", str(ROOT / "data/regions/maincpu.bin"), "--revision", "R06", "--native-blocks", "--slice-exec", "--fast-polls", "--disc", "--jobs", "3"]
    if args.sdk_zip:
        command.extend(["--sdk-zip", str(args.sdk_zip.resolve())])
    if args.iso_tool:
        command.extend(["--iso-tool", str(args.iso_tool.resolve())])
    run = [sys.executable, str(ROOT / "tools/run_mednafen.py"), "--runtime", str(args.runtime.resolve()),
           "--bios", str(args.bios.resolve()), "--cue", str(build / "CNINJA_R06.cue"),
           "--elf", str(build / "CNINJA_R06.elf"), "--output", str(out / "native_run"),
           "--seconds", "30", "--fast-forward", "4", "--retain-every", "10", "--require-clean-video"]
    manifest = {"scope": "Frozen renderer-only Saturn diagnostic; no CPU/gameplay/ending acceptance",
                "source_capture_sha256": hashes, "production_source_modified": False,
                "rom_bytes_modified": False, "cpu_steps_executed": False,
                "changes": list(replacements.values()), "build_command": command, "run_command": run,
                "native_emulator_launched": False}
    (out / "diagnostic_provenance.json").write_text(json.dumps(manifest, indent=2) + "\n")
    (out / "native_command.json").write_text(json.dumps(run, indent=2) + "\n")
    result = subprocess.run(command, capture_output=True, text=True)
    (out / "build_driver.log").write_text(result.stdout + result.stderr)
    print(result.stdout)
    if result.returncode:
        print(result.stderr, file=sys.stderr)
    raise SystemExit(result.returncode)


if __name__ == "__main__":
    main()
