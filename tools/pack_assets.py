#!/usr/bin/env python3
"""Build an explicitly scoped resident graphics bank from decoded CNinja ROMs.

Pixels remain linear 4bpp, high nibble first. The Saturn renderer converts
16x16 backgrounds to four VDP2 cells when uploading. No asset is substituted
or dropped to make a memory budget pass. Full-game coverage is not inferred
from a successful pack of a finite set of board snapshots.
"""

import argparse
import hashlib
import json
from pathlib import Path
import struct
import sys


MAGIC = b"CNJAS01\0"
HEADER_BYTES = 128
REGIONS = (("chars", 4096, 32), ("tiles1", 4096, 128),
           ("tiles2", 8192, 128), ("sprites1", 16384, 128))
VDP1_BYTES = 0x7E000 - 0x10000
VDP2_BYTES = 0x40000


def align32(value):
    return (value + 31) & ~31


def collect_usage(snapshots):
    """Conservatively include all enabled map entries and complete sprites."""
    usage = {name: set() for name, _, _ in REGIONS}
    for snapshot in snapshots:
        control = snapshot["ctrl"]
        maps = snapshot["map"]
        display = snapshot["display"]
        if len(control) != 2 or any(len(c) != 8 for c in control):
            raise ValueError("snapshot ctrl must contain two sets of eight words")
        if len(maps) != 4 or any(len(m) != 2048 for m in maps):
            raise ValueError("snapshot map must contain four sets of 2048 words")
        if len(display) != 1024:
            raise ValueError("snapshot display must contain 1024 words")
        for plane, words in enumerate(maps):
            chip, half = plane >> 1, plane & 1
            if not ((control[chip][5] >> (half * 8)) & 0x80):
                continue
            small = (control[chip][6] >> (half * 8)) & 0x80
            kind = "chars" if small else ("tiles1" if chip == 0 else "tiles2")
            bank = 0
            if chip == 1 and not small:
                bank = 0 if ((control[chip][7] >> (half * 8)) & 0xF0) else 4096
            usage[kind].update((word & 4095) + bank for word in words)
        # All sprite slots are examined, including code zero: the original
        # device does not use a zero code as an end-of-list marker.
        for index in range(0, 1024, 4):
            y, code = display[index:index + 2]
            count = 1 << ((y >> 9) & 3)
            first = code & ~(count - 1)
            for column in range(1 + ((y >> 11) & 1)):
                usage["sprites1"].update((first - column * count + row) & 16383
                                        for row in range(count))
    return usage


def build_bank(decoded, usage, max_bytes=640 * 1024):
    records = []
    sources = {}
    for name, universe, tile_size in REGIONS:
        path = Path(decoded) / (name + ".4bpp")
        data = path.read_bytes()
        if len(data) != universe * tile_size:
            raise ValueError(f"{path.name}: expected {universe * tile_size} bytes, got {len(data)}")
        ids = sorted(set(usage.get(name, ())))
        for code in ids:
            if isinstance(code, bool) or not isinstance(code, int) or not 0 <= code < universe:
                raise ValueError(f"{name}: invalid original asset ID {code!r}")
        payload = b"".join(data[code * tile_size:(code + 1) * tile_size] for code in ids)
        records.append((name, universe, tile_size, ids, payload))
        sources[name] = {"file": path.name, "bytes": len(data),
                         "sha256": hashlib.sha256(data).hexdigest()}
    vdp1_bytes = len(records[0][4]) + len(records[3][4])
    # One clear 16x16 pattern is reserved for an explicitly missing BG ID.
    vdp2_bytes = 128 + len(records[1][4]) + len(records[2][4])
    if vdp1_bytes > VDP1_BYTES:
        raise ValueError(f"VDP1 resident budget exceeded: {vdp1_bytes} > {VDP1_BYTES} bytes")
    if vdp2_bytes > VDP2_BYTES:
        raise ValueError(f"VDP2 resident budget exceeded: {vdp2_bytes} > {VDP2_BYTES} bytes")
    bank = bytearray(HEADER_BYTES)
    report = {"format": "CNJAS01", "coverage": "selected assets only; no full-game claim",
              "pixel_format": "linear 4bpp, high nibble first",
              "sources": sources, "vdp1_bytes": vdp1_bytes, "vdp2_bytes": vdp2_bytes,
              "budgets": {"bank_bytes": max_bytes, "vdp1_bytes": VDP1_BYTES,
                          "vdp2_bytes": VDP2_BYTES}, "regions": {}}
    for index, (name, universe, tile_size, ids, payload) in enumerate(records):
        ids_offset = len(bank)
        bank.extend(struct.pack(">" + "H" * len(ids), *ids))
        bank.extend(bytes(align32(len(bank)) - len(bank)))
        data_offset = len(bank)
        bank.extend(payload)
        struct.pack_into(">6I", bank, 32 + index * 24, universe, tile_size, len(ids),
                         ids_offset, data_offset, len(payload))
        report["regions"][name] = {"count": len(ids), "ids": ids,
                                    "payload_bytes": len(payload)}
    if len(bank) > max_bytes:
        raise ValueError(f"main RAM asset budget exceeded: {len(bank)} > {max_bytes} bytes")
    struct.pack_into(">8s6I", bank, 0, MAGIC, 1, len(bank), HEADER_BYTES, 4, 1, 0)
    report["bank_bytes"] = len(bank)
    report["bank_sha256"] = hashlib.sha256(bank).hexdigest()
    return bytes(bank), report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--decoded", type=Path, required=True)
    parser.add_argument("--snapshot", type=Path, action="append", default=[],
                        help="Board JSON file, or directory recursively containing Board JSON files")
    parser.add_argument("--usage", type=Path, action="append", default=[],
                        help="Explicit region -> original ID list; merged with snapshots")
    parser.add_argument("--all-chars", action="store_true",
                        help="Include all 4096 character tiles; other regions retain explicit coverage")
    parser.add_argument("--max-bytes", type=int, default=640 * 1024)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--report", type=Path, required=True)
    args = parser.parse_args()
    try:
        if not args.snapshot and not args.usage and not args.all_chars:
            raise ValueError("provide --snapshot, --usage or --all-chars; coverage must be explicit")
        paths = []
        for path in args.snapshot:
            paths.extend(sorted(path.rglob("*.json")) if path.is_dir() else [path])
        snapshots = [json.loads(path.read_text()) for path in paths]
        usage = collect_usage(snapshots)
        usage_inputs = []
        for path in args.usage:
            raw = path.read_bytes()
            explicit = json.loads(raw)
            usage_input = {"file": str(path), "sha256": hashlib.sha256(raw).hexdigest()}
            if "frames" in explicit:
                usage_input["frames"] = explicit["frames"]
            usage_inputs.append(usage_input)
            for name, ids in explicit.items():
                if name == "frames" and isinstance(ids, int):
                    continue
                if name not in usage:
                    raise ValueError(f"unknown graphics region {name!r}")
                usage[name].update(ids)
        if args.all_chars:
            usage["chars"].update(range(4096))
        bank, report = build_bank(args.decoded, usage, args.max_bytes)
        report["all_chars"] = args.all_chars
        if args.all_chars:
            report["coverage"] = "all characters; selected background and sprite assets only; no full-game claim"
        report["snapshots"] = [str(path) for path in paths]
        report["usage_files"] = [str(path) for path in args.usage]
        report["usage_inputs"] = usage_inputs
        report["snapshot_inputs"] = [
            {"file": str(path), "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
             "ticks": snapshot.get("ticks")}
            for path, snapshot in zip(paths, snapshots)]
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.report.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_bytes(bank)
        args.report.write_text(json.dumps(report, indent=2) + "\n")
        print(f"{args.out}: {len(bank)} bytes; VDP1 {report['vdp1_bytes']}, VDP2 {report['vdp2_bytes']}")
    except (OSError, ValueError, KeyError, TypeError) as error:
        parser.exit(2, f"asset pack error: {error}\n")


if __name__ == "__main__":
    main()
