#!/usr/bin/env python3
"""Compare an explicitly frozen native Saturn viewport to its Board reference."""
import argparse
import hashlib
import json
from pathlib import Path
import sys

from PIL import Image, ImageChops

ROOT = Path(__file__).resolve().parents[4]
sys.path.insert(0, str(ROOT / "tools"))
from reference_video import load_graphics, palette_rgb, render_indices


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fixture", type=Path, required=True)
    parser.add_argument("--native-build", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=False)
    snapshot_path = args.fixture / "board.json"
    snapshot = json.loads(snapshot_path.read_text())
    run = args.native_build / "native_run"
    native_report = json.loads((run / "report.json").read_text())
    latest = native_report["latest"]
    state_path = Path(latest["file"])
    board_path = state_path.with_name(state_path.stem + "_board.json")
    native_board = json.loads(board_path.read_text())
    field_equality = {key: snapshot[key] == native_board[key]
                      for key in ("ctrl", "map", "row", "pal", "display", "ticks")}
    indices = render_indices(snapshot, load_graphics(ROOT / "data"), 320)
    palette = palette_rgb(snapshot["pal"])
    rgb = bytes(channel & 0xf8 for index in indices for channel in palette[index])
    expected = Image.frombytes("RGB", (320, 240), rgb)
    # This Mednafen320-dot mode saves341 raw columns. The documented viewport
    # occupies x=11..330; do not resize, stretch or search for a best alignment.
    crop = (11, 0, 331, 240)
    captures = sorted((run / "native/snaps").glob("*.png"))
    if not captures:
        raise ValueError("No native F9 screenshot was captured")
    sequence = []
    for path in captures:
        raw = Image.open(path).convert("RGB")
        if raw.size != (341, 240):
            sequence.append({"file": path.name, "raw_size": list(raw.size), "comparable": False})
            continue
        viewport = raw.crop(crop)
        data = viewport.tobytes()
        pixels = sum(data[i:i + 3] != rgb[i:i + 3] for i in range(0, len(rgb), 3))
        sequence.append({"file": path.name, "raw_size": list(raw.size), "comparable": True,
                         "differing_pixels": pixels})
    final_path = captures[-1]
    raw = Image.open(final_path).convert("RGB")
    if raw.size != (341, 240):
        raise ValueError("The final capture does not have the required raw mode dimensions")
    actual = raw.crop(crop)
    difference = ImageChops.difference(actual, expected)
    central_a, central_b = actual.crop((32, 0, 288, 240)), expected.crop((32, 0, 288, 240))
    central_diff = ImageChops.difference(central_a, central_b)
    data, center = difference.tobytes(), central_diff.tobytes()
    nonzero = lambda values: sum(any(values[i:i + 3]) for i in range(0, len(values), 3))
    actual.save(args.out / "native_viewport.png")
    expected.save(args.out / "reference_rgb555.png")
    difference.save(args.out / "difference.png")
    sha = lambda path: hashlib.sha256(path.read_bytes()).hexdigest()
    hardware = latest["hardware_video"]
    result = {
        "scope": "Frozen completed-board renderer/VDP comparison only; no CPU progression, natural phase completion or physical-console claim",
        "fixture_tick": snapshot["ticks"], "render_fields_identical": field_equality,
        "raw_capture_dimensions": list(raw.size), "raw_capture_nonblack_bounds": raw.getbbox(),
        "native_hardware_mode": hardware, "viewport_crop_xyxy_exclusive": list(crop),
        "viewport_dimensions": [320, 240], "reference_center_crop_xyxy_exclusive": [32, 0, 288, 240],
        "center_dimensions": [256, 240], "rescaling": False,
        "palette_conversion": "Original RGB888 channels &0xF8, matching RGB555 expanded with low bits zero",
        "viewport_differing_pixels": nonzero(data), "viewport_pixels": 320 * 240,
        "center_differing_pixels": nonzero(center), "center_pixels": 256 * 240,
        "maximum_channel_difference": max(data), "capture_sequence": sequence,
        "native_acceptance": native_report["acceptance"],
        "frozen_cadence_counters_are_not_game_performance": True,
        "inputs_sha256": {str(snapshot_path): sha(snapshot_path), str(board_path): sha(board_path),
                          str(final_path): sha(final_path), "tools/reference_video.py": sha(ROOT / "tools/reference_video.py"),
                          str(args.native_build / "build/CNINJA_R06.elf"): sha(args.native_build / "build/CNINJA_R06.elf")},
    }
    result["passed"] = (all(field_equality.values()) and not nonzero(data) and
                        hardware["active_width"] == 320 and hardware["active_height"] == 240 and
                        hardware["InterlaceMode"] == 0 and native_report["acceptance"]["passed"])
    (args.out / "comparison.json").write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps({key: result[key] for key in ("passed", "fixture_tick", "viewport_differing_pixels",
                                                  "center_differing_pixels", "maximum_channel_difference")}, indent=2))
    raise SystemExit(0 if result["passed"] else 1)


if __name__ == "__main__":
    main()
