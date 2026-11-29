#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-3-Clause
# ROM definitions/layouts: copyright-holders Bryan McPhail (MAME).
"""Validate and assemble the user-supplied CNinja World ver 4 ROM archive.

The ROM manifest and planar layout follow mamedev/mame cninja.cpp, commit
f21838404062226f0e62477da6a1c74e8f58a4ee. No ROM bytes are embedded here.
Source: https://github.com/mamedev/mame/blob/f21838404062226f0e62477da6a1c74e8f58a4ee/src/mame/dataeast/cninja.cpp

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:
1. Redistributions of source code must retain the above copyright notice,
   this list of conditions and the following disclaimer.
2. Redistributions in binary form must reproduce the above copyright notice,
   this list of conditions and the following disclaimer in the documentation
   and/or other materials provided with the distribution.
3. Neither the name of the copyright holder nor the names of its contributors
   may be used to endorse or promote products derived from this software
   without specific prior written permission.
THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE
LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
POSSIBILITY OF SUCH DAMAGE.
"""
import argparse
import hashlib
import json
from pathlib import Path
import zipfile
import zlib

MAME_COMMIT = "f21838404062226f0e62477da6a1c74e8f58a4ee"

ROM_FILES = {'gn-02-3.1k': {'size': 131072, 'crc32': '39aea12a', 'sha1': '5de4e26d2c03c559249720b6a204567673754774'},
 'gn-05-2.3k': {'size': 131072, 'crc32': '0f4360ef', 'sha1': 'd60b3377e818a037d0f94383dd207865853f529d'},
 'gn-01-2.1j': {'size': 131072, 'crc32': 'f740ef7e', 'sha1': 'e70bf04e2407dc0c512617417581388365eb1d35'},
 'gn-04-2.3j': {'size': 131072, 'crc32': 'c98fcb62', 'sha1': 'b2ee52a9418190c62e0b34920e44111270d68286'},
 'gn-00.1h': {'size': 131072, 'crc32': '0b110b16', 'sha1': 'a967c8aeae3f0cee1f354583cf26ee736636aaf8'},
 'gn-03.1k': {'size': 131072, 'crc32': '1e28e697', 'sha1': '2313e97f3a34892dfdc338944c0f00538fcae800'},
 'gl-07.13k': {'size': 65536, 'crc32': 'ca8bef96', 'sha1': 'fcdbd598c85e339a3389a2ef58cf2d5b3a2779af'},
 'gl-08.6y': {'size': 65536, 'crc32': '33a2b400', 'sha1': 'fdb8de315f33705719c0ac03a61fb56ffbfdf597'},
 'gl-09.6z': {'size': 65536, 'crc32': '5a2d4752', 'sha1': '617dd10a99b5b55ca64dcdd22a0f133b0d6b770d'},
 'mag-02.4z': {'size': 524288, 'crc32': 'de89c69a', 'sha1': 'b41bdf859854b5541c7eae7cd541b910cea1f839'},
 'mag-00.1y': {'size': 524288, 'crc32': 'a8f05d33', 'sha1': 'a1330bc9ca4648219403db087622badfc632b47d'},
 'mag-01.1z': {'size': 524288, 'crc32': '5b399eed', 'sha1': '490f8f9c0c557b0ba94c6019e3fe680641a0787e'},
 'mag-05.12y': {'size': 524288, 'crc32': '56a53254', 'sha1': '10940cfdc6fbe9013865107de3394ca7f782d9c7'},
 'mag-06.12z': {'size': 524288, 'crc32': '82d44749', 'sha1': 'c471fa573e00c2f8ae44068439ba6d849a124c68'},
 'mag-03.9y': {'size': 524288, 'crc32': '2220eb9f', 'sha1': 'bdf0bd6e6ba375f0770b9d08a7efa32201cbb6ef'},
 'mag-04.9z': {'size': 524288, 'crc32': '144b94cc', 'sha1': 'd982508608942a714b428a2b721bf24e1627cbb6'},
 'gl-06.13j': {'size': 131072, 'crc32': 'd92e519d', 'sha1': '08238f12bf7058a3965ab6348b468e3d35d4cd23'},
 'mag-07.13f': {'size': 524288, 'crc32': '08eb5264', 'sha1': '3e33085f00b758acfc78034dc9a75fd6921fc3fe'},
 'mb7122h.7v': {'size': 1024, 'crc32': 'a1267336', 'sha1': 'd11ea9d78526ac3c0dc6e57a2da5914273ad1e3f'},
 'tj-00.9j': {'size': 279, 'crc32': '46defe8f', 'sha1': '50db2c265a0ab592938f780f212ef86070b2daa2'},
 'tj-01.9h': {'size': 279, 'crc32': '7a86902d', 'sha1': '7e116dbabe615ddae1588001b31a0a6e6e4dc46d'},
 'tj-02.9h': {'size': 279, 'crc32': 'b476d59c', 'sha1': 'c17b7884180b5041d1524e9fd479cddac787a3cb'},
 'tj-03.9e': {'size': 279, 'crc32': 'cfb6e4aa', 'sha1': 'fc70d1d43d8836ae7984c432b3f9e35c2256b18e'},
 'tj-04.5n': {'size': 279, 'crc32': 'bca07086', 'sha1': 'cf713185d7430e17077a95a58a42d28336432c95'},
 'tj-05.1r': {'size': 279, 'crc32': '0dfc091b', 'sha1': 'ab7ff0c8ada10633d27d5305f1f41f738647412a'}}

REGION_LAYOUTS = {'maincpu': {'size': 786432,
             'loads': [('gn-02-3.1k', 0, 0, 131072, 2),
                       ('gn-05-2.3k', 0, 1, 131072, 2),
                       ('gn-01-2.1j', 0, 262144, 131072, 2),
                       ('gn-04-2.3j', 0, 262145, 131072, 2),
                       ('gn-00.1h', 0, 524288, 131072, 2),
                       ('gn-03.1k', 0, 524289, 131072, 2)]},
 'audiocpu': {'size': 65536, 'loads': [('gl-07.13k', 0, 0, 65536, 1)]},
 'chars': {'size': 131072, 'loads': [('gl-08.6y', 0, 1, 65536, 2), ('gl-09.6z', 0, 0, 65536, 2)]},
 'tiles1': {'size': 524288, 'loads': [('mag-02.4z', 0, 0, 524288, 1)]},
 'tiles2': {'size': 1048576,
            'loads': [('mag-00.1y', 0, 0, 262144, 1),
                      ('mag-00.1y', 262144, 524288, 262144, 1),
                      ('mag-01.1z', 0, 262144, 262144, 1),
                      ('mag-01.1z', 262144, 786432, 262144, 1)]},
 'sprites1': {'size': 2097152,
              'loads': [('mag-05.12y', 0, 0, 524288, 1),
                        ('mag-06.12z', 0, 524288, 524288, 1),
                        ('mag-03.9y', 0, 1048576, 524288, 1),
                        ('mag-04.9z', 0, 1572864, 524288, 1)]},
 'oki1': {'size': 262144, 'loads': [('gl-06.13j', 0, 0, 131072, 1)]},
 'oki2': {'size': 524288, 'loads': [('mag-07.13f', 0, 0, 524288, 1)]},
 'proms': {'size': 1024, 'loads': [('mb7122h.7v', 0, 0, 1024, 1)]},
 'plds': {'size': 3584,
          'loads': [('tj-00.9j', 0, 0, 279, 1),
                    ('tj-01.9h', 0, 512, 279, 1),
                    ('tj-02.9h', 0, 1024, 279, 1),
                    ('tj-03.9e', 0, 1536, 279, 1),
                    ('tj-04.5n', 0, 2048, 279, 1),
                    ('tj-05.1r', 0, 2560, 279, 1)]}}


def digests(data):
    return {"size": len(data), "crc32": f"{zlib.crc32(data) & 0xffffffff:08x}",
            "sha1": hashlib.sha1(data).hexdigest(),
            "sha256": hashlib.sha256(data).hexdigest()}


def validate_blob(name, data, expected):
    """Require all three independent identifiers, not the ZIP directory CRC."""
    actual = digests(data)
    for key, label in (("size", "size"), ("crc32", "CRC32"), ("sha1", "SHA-1")):
        if actual[key] != expected[key]:
            raise ValueError(f"{name}: {label} mismatch: {actual[key]} != {expected[key]}")
    return actual


def read_verified_archive(path, expected=None):
    expected = ROM_FILES if expected is None else expected
    with zipfile.ZipFile(path) as archive:
        members = {}
        for info in archive.infolist():
            if info.is_dir():
                continue
            if info.filename in members:
                raise ValueError(f"Duplicate archive member: {info.filename}")
            members[info.filename] = info
        missing = sorted(set(expected) - set(members))
        unexpected = sorted(set(members) - set(expected))
        if missing:
            raise ValueError("Missing ROMs: " + ", ".join(missing))
        if unexpected:
            raise ValueError("Unexpected ROMs: " + ", ".join(unexpected))
        blobs = {}
        for name, spec in expected.items():
            info = members[name]
            if info.file_size != spec["size"]:
                raise ValueError(f"{name}: size mismatch: {info.file_size} != {spec['size']}")
            blob = archive.read(info)
            validate_blob(name, blob, spec)
            blobs[name] = blob
    return blobs


def assemble_region(name, blobs):
    """MAME-style loads: (filename, source, destination, length, byte stride)."""
    spec = REGION_LAYOUTS[name]
    region = bytearray(spec["size"])
    for filename, source, destination, length, stride in spec["loads"]:
        data = blobs[filename]
        if source < 0 or source + length > len(data):
            raise ValueError(f"{filename}: truncated ROM load")
        if destination < 0 or destination + (length - 1) * stride >= len(region):
            raise ValueError(f"{name}: ROM load outside region")
        region[destination:destination + length * stride:stride] = data[source:source + length]
    return bytes(region)


def decode_planar(data, tile_size):
    """Decode MAME cninja layouts to row-major Saturn 4bpp, high nibble first.

    MAME readbit is MSB-first. Its planes [half+8, half, 8, 0]
    have weights [8, 4, 2, 1]. Each half-ROM holds two byte planes.
    This integer lookup processes eight pixels together without widening the
    persistent graphics to eight bits per pixel.
    """
    if tile_size not in (8, 16):
        raise ValueError("Tile size must be 8 or 16")
    tile_bytes = tile_size * tile_size // 2
    if not data or len(data) % tile_bytes:
        raise ValueError("Graphics region size is not a whole number of tiles")
    spread = [sum(((value >> (7 - x)) & 1) << (28 - x * 4)
                  for x in range(8)) for value in range(256)]
    half = len(data) // 2
    stride = tile_bytes // 2
    blocks = (0,) if tile_size == 8 else (32, 0)
    result = bytearray(len(data))
    target = 0
    for tile in range(len(data) // tile_bytes):
        base = tile * stride
        for y in range(tile_size):
            for xoffset in blocks:
                source = base + y * 2 + xoffset
                row = (spread[data[source]] | spread[data[source + 1]] << 1 |
                       spread[data[source + half]] << 2 |
                       spread[data[source + half + 1]] << 3)
                result[target:target + 4] = row.to_bytes(4, "big")
                target += 4
    return bytes(result)


def import_archive(path, output):
    """Validate every member before creating any output files."""
    path, output = Path(path), Path(output)
    blobs = read_verified_archive(path)
    regions = {name: assemble_region(name, blobs) for name in REGION_LAYOUTS}
    manifest = {"schema": 1, "set": "cninja", "description": "Caveman Ninja (World ver 4)",
                "mame_commit": MAME_COMMIT,
                "source": f"https://github.com/mamedev/mame/blob/{MAME_COMMIT}/src/mame/dataeast/cninja.cpp",
                "input": {"filename": path.name, **digests(path.read_bytes())},
                "roms": {name: {**digests(blob), "verified": True}
                         for name, blob in blobs.items()},
                "regions": {}, "decoded": {}}
    (output / "regions").mkdir(parents=True, exist_ok=True)
    for name, blob in regions.items():
        relative = f"regions/{name}.bin"
        (output / relative).write_bytes(blob)
        manifest["regions"][name] = {"path": relative, **digests(blob),
                                     "loads": REGION_LAYOUTS[name]["loads"]}
    (output / "decoded").mkdir(parents=True, exist_ok=True)
    for name, tile_size in (("chars", 8), ("tiles1", 16), ("tiles2", 16), ("sprites1", 16)):
        blob = decode_planar(regions[name], tile_size)
        relative = f"decoded/{name}.4bpp"
        (output / relative).write_bytes(blob)
        manifest["decoded"][name] = {
            "path": relative, **digests(blob), "width": tile_size, "height": tile_size,
            "tile_bytes": tile_size * tile_size // 2,
            "tile_count": len(blob) // (tile_size * tile_size // 2),
            "format": "4bpp row-major; left pixel in high nibble; pen zero transparent"}
    (output / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    return manifest


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    parser.add_argument("archive", type=Path)
    parser.add_argument("--out", type=Path, default=Path(__file__).resolve().parents[1] / "data")
    args = parser.parse_args()
    try:
        manifest = import_archive(args.archive, args.out)
    except (ValueError, OSError, zipfile.BadZipFile) as error:
        parser.exit(1, f"ROM import failed: {error}\n")
    print(f"Verified {len(manifest['roms'])} ROMs; wrote {len(manifest['regions'])} regions "
          f"and {len(manifest['decoded'])} packed graphics sets to {args.out}")


if __name__ == "__main__":
    main()
