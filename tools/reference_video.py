#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-3-Clause
# MAME video semantics: copyright-holders Bryan McPhail, David Haywood.
# BSD-3-Clause terms are reproduced in the adjacent import_rom.py.
"""Reconstruct CNinja Board snapshots using ROM graphics and original palette.

Reference: MAME f21838404062226f0e62477da6a1c74e8f58a4ee,
cninja_v.cpp, deco16ic.cpp, shared/decospr.cpp and emu/drawgfx.cpp.
This is a reconstruction of the supplied state, not a MAME screenshot or a
capture of unrecorded mid-frame raster events. The 320 view extends the
background by 32 pixels per side and preserves all arcade coordinates.
"""
import argparse
from array import array
import hashlib
import json
from pathlib import Path


def validate_snapshot(snapshot):
    for key, rows, columns in (("ctrl", 2, 8), ("map", 4, 2048), ("row", 4, 1024)):
        value = snapshot.get(key)
        if not isinstance(value, list) or len(value) != rows or any(
                not isinstance(row, list) or len(row) != columns for row in value):
            raise ValueError(f"Snapshot {key} must have shape {rows}x{columns}")
        if any(type(word) is not int or not 0 <= word <= 65535 for row in value for word in row):
            raise ValueError(f"Snapshot {key} contains a non-word value")
    for key, count in (("pal", 4096), ("display", 1024)):
        value = snapshot.get(key)
        if not isinstance(value, list) or len(value) != count or any(
                type(word) is not int or not 0 <= word <= 65535 for word in value):
            raise ValueError(f"Snapshot {key} must contain {count} unsigned words")
    if type(snapshot.get("ticks")) is not int or snapshot["ticks"] < 0:
        raise ValueError("Snapshot ticks must be a nonnegative integer")


def palette_rgb(words):
    """68000 big-endian words: [xxBB, GGRR], with unmodified eight-bit channels."""
    if len(words) != 4096:
        raise ValueError("Palette must contain 4096 words")
    return [(words[i + 1] & 255, (words[i + 1] >> 8) & 255, words[i] & 255)
            for i in range(0, 4096, 2)]


def sprite_tiles(snapshot, width=256):
    """Yield 16x16 sprite tiles in hardware priority order, with visible Y origin.

    Tuple: code, color-bank, flip-X, flip-Y, output-X, output-Y, priority-mask.
    Crucially, width never changes the chip's wrap threshold or 240-X origin.
    """
    if width not in (256, 320):
        raise ValueError("Reference width must be 256 or 320")
    ram = snapshot["display"]
    flip = bool(snapshot["ctrl"][0][0] & 0x80)
    offset_x = (width - 256) // 2
    masks = (0, 0xF0, 0xFC, 0xFC)
    for offset in range(1020, -1, -4):
        yword, code, xword = ram[offset:offset + 3]
        if yword & 0x1000 and snapshot["ticks"] & 1:
            continue
        fx, fy = bool(yword & 0x2000), bool(yword & 0x4000)
        multi = (1 << ((yword >> 9) & 3)) - 1
        double_width = bool(yword & 0x0800)
        x, y = xword & 511, yword & 511
        if x >= 256:
            x -= 512
        if y >= 256:
            y -= 512
        x, y = 240 - x, 240 - y
        code &= ~multi
        inc = -1 if fy else 1
        if not fy:
            code += multi
        step = -16
        if flip:
            x, y = 240 - x, 240 - y
            fx, fy, step = not fx, not fy, 16
        color, mask = (xword >> 9) & 31, masks[xword >> 14]
        for n in range(multi, -1, -1):
            tile = code - n * inc
            ypos = y + step * n - 8
            yield tile, color, fx, fy, x + offset_x, ypos, mask
            if double_width:
                yield (tile - (multi + 1), color, fx, fy,
                       x + offset_x + (16 if flip else -16), ypos, mask)


def _draw_playfield(snapshot, graphics, layer, pixels, priority, width):
    chip, which = divmod(layer, 2)
    control = snapshot["ctrl"][chip]
    shift = which * 8
    control0 = (control[5] >> shift) & 255
    control1 = (control[6] >> shift) & 255
    if not control0 & 0x80:
        return
    size = 8 if control1 & 0x80 else 16
    name = "chars" if size == 8 else ("tiles1" if chip == 0 else "tiles2")
    data = graphics[name]
    tile_bytes = size * size // 2
    tile_count = len(data) // tile_bytes
    base_color = 512 if name == "tiles2" else 0
    color_banks = 64 if name == "tiles2" else 32
    color_add = (0, 16, 0, 48)[layer]
    bank_value = (control[7] >> shift) & 255
    bank = (0 if bank_value & 0xF0 else 0x1000) if chip else 0
    map_words, rows = snapshot["map"][layer], snapshot["row"][layer]
    scrollx, scrolly = control[1 + which * 2:3 + which * 2]
    map_width, map_height = size * 64, size * 32
    xmask, ymask = map_width - 1, map_height - 1
    row_style = (control0 >> 3) & 15
    row_type = (1 << row_style) if row_style <= 8 else map_height
    col_type = 8 << (control0 & 7)
    row_enabled, col_enabled = bool(control1 & 0x40), bool(control1 & 0x20)
    flip = bool(snapshot["ctrl"][0][0] & 0x80)
    custom_flip = flip and row_enabled and col_enabled
    offset_x = (width - 256) // 2
    opaque = layer == 3
    for y in range(240):
        screen_y = y + 8
        logical_y = 255 - screen_y if flip and not custom_flip else screen_y
        sy = (scrolly + logical_y) & ymask
        row_offset = rows[sy // row_type] if row_enabled else 0
        for x in range(width):
            logical_x = x - offset_x
            if flip and not custom_flip:
                logical_x = 255 - logical_x
            sx = (scrollx + row_offset + logical_x) & xmask
            column_offset = rows[512 + ((sx & 511) // col_type)] if col_enabled else 0
            py = (sy + column_offset) & ymask
            px = sx
            if custom_flip:
                # MAME's simultaneous-scroll rasterizer reads the globally
                # flipped tilemap pixmap directly rather than normal draw().
                px, py = xmask - px, ymask - py
            column, row = px // size, py // size
            index = row * 64 + column if size == 8 else (
                (column & 31) + row * 32 + ((column & 32) << 5))
            word = map_words[index]
            color = word >> 12
            tx, ty = px & (size - 1), py & (size - 1)
            if word & 0x8000:
                if control1 & 1:
                    tx = size - 1 - tx
                    color &= 7
                if control1 & 2:
                    ty = size - 1 - ty
                    color &= 7
            code = ((word & 0xFFF) + bank) % tile_count
            packed = data[code * tile_bytes + ty * (size // 2) + tx // 2]
            pen = (packed >> 4) if tx % 2 == 0 else (packed & 15)
            if not pen and not opaque:
                continue
            destination = y * width + x
            pixels[destination] = base_color + ((color + color_add) % color_banks) * 16 + pen
            # PF2's two passes have disjoint pens, so one sampling pass preserves
            # the same pixels and OR-composed priority bitmap.
            level = 1 if layer == 3 else (2 if layer == 2 else (4 if pen >= 8 else 2))
            if layer != 0:
                priority[destination] |= level


def render_indices(snapshot, graphics, width=256):
    validate_snapshot(snapshot)
    if width not in (256, 320):
        raise ValueError("Reference width must be 256 or 320")
    for name, tile_bytes in (("chars", 32), ("tiles1", 128), ("tiles2", 128), ("sprites1", 128)):
        if not graphics.get(name) or len(graphics[name]) % tile_bytes:
            raise ValueError(f"Invalid packed graphics: {name}")
    pixels = array("H", [512]) * (width * 240)
    priority = bytearray(width * 240)
    for layer in (3, 2, 1):
        _draw_playfield(snapshot, graphics, layer, pixels, priority, width)
    data = graphics["sprites1"]
    count = len(data) // 128
    for code, color, fx, fy, x, y, mask in sprite_tiles(snapshot, width):
        if x > width - 1 or x < -15 or y > 239 or y < -15:
            continue
        base = (code % count) * 128
        for dy in range(max(0, -y), min(16, 240 - y)):
            sy = 15 - dy if fy else dy
            for dx in range(max(0, -x), min(16, width - x)):
                sx = 15 - dx if fx else dx
                packed = data[base + sy * 8 + sx // 2]
                pen = (packed >> 4) if sx % 2 == 0 else (packed & 15)
                if not pen:
                    continue
                target = (y + dy) * width + x + dx
                if not (1 << priority[target]) & (mask | 0x80000000):
                    pixels[target] = 768 + color * 16 + pen
                priority[target] = 31
    _draw_playfield(snapshot, graphics, 0, pixels, priority, width)
    return pixels


def load_graphics(directory):
    return {name: (Path(directory) / "decoded" / f"{name}.4bpp").read_bytes()
            for name in ("chars", "tiles1", "tiles2", "sprites1")}


def render_file(source, graphics, output):
    from PIL import Image
    source, output = Path(source), Path(output)
    snapshot = json.loads(source.read_text())
    palette = palette_rgb(snapshot["pal"])
    output.mkdir(parents=True, exist_ok=True)
    records = []
    native = None
    for width in (256, 320):
        pixels = render_indices(snapshot, graphics, width)
        rgb = bytes(channel for index in pixels for channel in palette[index])
        path = output / f"{source.stem}_{width}.png"
        Image.frombytes("RGB", (width, 240), rgb).save(path)
        record = {"path": path.name, "width": width, "height": 240,
                  "rgb_sha256": hashlib.sha256(rgb).hexdigest(),
                  "png_sha256": hashlib.sha256(path.read_bytes()).hexdigest()}
        if width == 256:
            native = pixels
        else:
            record["center_matches_256"] = all(
                native[y * 256:(y + 1) * 256] == pixels[y * 320 + 32:y * 320 + 288]
                for y in range(240))
            if not record["center_matches_256"]:
                raise RuntimeError("320 reconstruction changed the native 256-pixel center")
        records.append(record)
    report = {"snapshot": str(source), "snapshot_sha256": hashlib.sha256(source.read_bytes()).hexdigest(),
              "ticks": snapshot["ticks"], "images": records,
              "scope": "Static reconstruction of Board snapshot; no unrecorded raster events; not a MAME capture"}
    (output / f"{source.stem}_render.json").write_text(json.dumps(report, indent=2) + "\n")
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    parser.add_argument("snapshots", type=Path, nargs="+")
    parser.add_argument("--data", type=Path, default=Path(__file__).resolve().parents[1] / "data")
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    try:
        graphics = load_graphics(args.data)
        for source in args.snapshots:
            report = render_file(source, graphics, args.out)
            print(f"tick {report['ticks']}: 256x240 and extended 320x240; central pixels identical")
    except (OSError, ValueError, KeyError) as error:
        parser.exit(1, f"Reference render failed: {error}\n")


if __name__ == "__main__":
    main()
