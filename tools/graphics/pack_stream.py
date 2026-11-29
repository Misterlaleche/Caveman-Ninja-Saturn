#!/usr/bin/env python3
"""Pack complete original graphics into a sector-indexed, immutable disc source.

No coverage trace or chosen ID set is accepted. Runtime demand determines what
is resident. This file supplies original IDs; it does not establish that any
particular phase, visual mode, or transition has been executed correctly.
"""
import argparse
import hashlib
import json
from pathlib import Path
import struct

PAGE_BYTES = 2048
REGIONS = (("chars", 4096, 32), ("tiles1", 4096, 128),
           ("tiles2", 8192, 128), ("sprites1", 16384, 128))


def build_stream(decoded):
    data = bytearray(PAGE_BYTES)
    report = {
        "format": "CNJGS01", "pixel_format": "linear 4bpp, high nibble first",
        "sector_bytes": PAGE_BYTES,
        "coverage": "all original graphic IDs; phase execution and visual correctness require separate evidence",
        "regions": {},
        "runtime_cache": {"immutable_chars": 4096, "immutable_glyph_views": 2,
                          "glyph_vram_bytes": 262144, "sprite_slots": 1472,
                          "shared_background_slots": 2047, "protected_views": 4,
                          "vdp1_texture_bytes": 450560, "vdp2_pattern_bytes": 262144},
    }
    for kind, (name, universe, tile_bytes) in enumerate(REGIONS):
        path = Path(decoded) / (name + ".4bpp")
        payload = path.read_bytes()
        if len(payload) != universe * tile_bytes:
            raise ValueError(f"{path}: expected {universe * tile_bytes} bytes, got {len(payload)}")
        offset = len(data)
        struct.pack_into(">6I", data, 32 + kind * 24,
                         universe, tile_bytes, universe, 0, offset, len(payload))
        data.extend(payload)
        report["regions"][name] = {
            "original_ids": [0, universe - 1], "count": universe, "tile_bytes": tile_bytes,
            "payload_offset": offset, "payload_bytes": len(payload),
            "input": str(path), "sha256": hashlib.sha256(payload).hexdigest(),
        }
    struct.pack_into(">8s6I", data, 0, b"CNJGS01\0", 1, len(data), PAGE_BYTES, 4, 1, PAGE_BYTES)
    report["file_bytes"] = len(data)
    report["file_sha256"] = hashlib.sha256(data).hexdigest()
    return bytes(data), report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--decoded", required=True, type=Path)
    parser.add_argument("--out", required=True, type=Path)
    parser.add_argument("--report", required=True, type=Path)
    args = parser.parse_args()
    try:
        data, report = build_stream(args.decoded)
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.report.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_bytes(data)
        args.report.write_text(json.dumps(report, indent=2) + "\n")
        print(json.dumps({"file": str(args.out), "bytes": len(data),
                          "sha256": report["file_sha256"]}, indent=2))
    except (OSError, ValueError) as error:
        parser.exit(2, f"graphics stream error: {error}\n")


if __name__ == "__main__":
    main()
