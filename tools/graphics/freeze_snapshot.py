#!/usr/bin/env python3
"""Export an explicitly frozen renderer-only fixture from a completed Board."""
import argparse
import hashlib
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
from reference_video import validate_snapshot


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("snapshot", type=Path)
    parser.add_argument("--out", required=True, type=Path)
    args = parser.parse_args()
    raw = args.snapshot.read_bytes()
    state = json.loads(raw)
    validate_snapshot(state)
    args.out.mkdir(parents=True, exist_ok=False)
    text = ["/* DIAGNOSTIC ONLY: frozen completed-board renderer fixture.",
            " * Does not exercise CPU/gameplay and must not enter retail sources.",
            " * Include after board.h; call once after board_reset; omit board_step.",
            " * The completed source snapshot and all hashes are in manifest.json. */"]
    fields = ("ctrl", "map", "row", "pal", "display")
    for field in fields:
        value = state[field]
        words = [word for row in value for word in row] if isinstance(value[0], list) else value
        text.append(f"static const unsigned short cn_fixture_{field}[{len(words)}] = {{")
        text.extend("    " + ",".join(f"0x{word:04x}" for word in words[i:i + 16]) + ","
                    for i in range(0, len(words), 16))
        text.append("};")
    text.append("static void cn_graphics_fixture_apply(void)\n{")
    for field in fields:
        text.extend(["    {", f"        unsigned short *dst = (unsigned short *)board.{field};",
                     f"        for (unsigned int i = 0; i < sizeof(cn_fixture_{field}) / 2; ++i)",
                     f"            dst[i] = cn_fixture_{field}[i];", "    }"])
    text.extend([f"    board.ticks = {state['ticks']}u;", "    board.sound_count = 0;", "}"])
    fixture = args.out / "frozen_frame.inc"
    fixture.write_text("\n".join(text) + "\n")
    (args.out / "board.json").write_bytes(raw)
    sha = lambda path: hashlib.sha256(path.read_bytes()).hexdigest()
    manifest = {
        "scope": "Diagnostic frozen renderer-only fixture; not gameplay/CPU or retail acceptance",
        "source": str(args.snapshot.resolve()), "source_sha256": hashlib.sha256(raw).hexdigest(),
        "ticks": state["ticks"], "fields": list(fields),
        "production_files_modified": False, "rom_bytes_modified": False,
        "fixture_sha256": sha(fixture),
        "generator_sha256": sha(Path(__file__)),
        "required_integration": ["Use an isolated diagnostic source copy",
                                 "Include frozen_frame.inc after board.h",
                                 "Call cn_graphics_fixture_apply once after board_reset",
                                 "Omit board_step and audio consumption; continue actual video_draw and VBlank"],
    }
    (args.out / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    print(fixture)


if __name__ == "__main__":
    main()
