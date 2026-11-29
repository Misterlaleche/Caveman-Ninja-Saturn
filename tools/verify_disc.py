#!/usr/bin/env python3
"""Read-only verification of raw Mode-1 Saturn disc images and root resources."""
import argparse
import hashlib
import json
from pathlib import Path
import struct

SYNC = b"\x00" + b"\xff" * 10 + b"\x00"

def verify_disc(image, expected_dir):
    image, expected_dir = Path(image), Path(expected_dir)
    size = image.stat().st_size
    if size == 0 or size % 2352:
        raise ValueError("Raw disc size must be a positive multiple of 2352")
    with image.open("rb") as stream:
        def read(lba, count):
            if lba < 0 or count < 0 or (lba + (count + 2047)//2048) * 2352 > size:
                raise ValueError("ISO9660 extent outside the data track")
            result = bytearray()
            while count:
                stream.seek(lba * 2352)
                sector = stream.read(2352)
                if sector[:12] != SYNC or sector[15] != 1:
                    raise ValueError(f"Invalid Mode-1 sector {lba}")
                used = min(count, 2048)
                result += sector[16:16 + used]
                count -= used
                lba += 1
            return bytes(result)

        boot = read(0, 256)
        if boot[:16] != b"SEGA SEGASATURN ":
            raise ValueError("Saturn boot signature missing")
        pvd = read(16, 2048)
        if pvd[:7] != b"\x01CD001\x01":
            raise ValueError("ISO9660 primary volume descriptor missing")
        root_lba = struct.unpack_from("<I", pvd, 158)[0]
        root_size = struct.unpack_from("<I", pvd, 166)[0]
        directory = read(root_lba, root_size)
        entries, pos = {}, 0
        while pos < len(directory):
            length = directory[pos]
            if not length:
                pos = ((pos // 2048) + 1) * 2048
                continue
            if length < 34 or pos + length > len(directory):
                raise ValueError("Malformed ISO9660 directory record")
            record = directory[pos:pos + length]
            pos += length
            name_size = record[32]
            if 33 + name_size > length:
                raise ValueError("Malformed ISO9660 filename")
            if record[25] & 2:
                continue
            name = record[33:33 + name_size].decode("ascii").split(";")[0]
            lba, length = struct.unpack_from("<I", record, 2)[0], struct.unpack_from("<I", record, 10)[0]
            if name in entries:
                raise ValueError("Ambiguous duplicate root filename")
            entries[name] = (lba, length)
        verified = {}
        for source in sorted(expected_dir.iterdir()):
            if not source.is_file(): continue
            key = source.name.upper()
            if key not in entries:
                raise ValueError(f"Missing disc file: {key}")
            lba, length = entries[key]
            raw = read(lba, length)
            expected = source.read_bytes()
            if raw != expected:
                raise ValueError(f"Disc data differs: {key}")
            verified[key] = {"lba": lba, "bytes": length, "sha256": hashlib.sha256(raw).hexdigest()}
    return {"mode": "MODE1/2352", "sectors": size // 2352, "boot_signature": True,
            "resources": verified, "physical_saturn_tested": False}

if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("image", type=Path)
    p.add_argument("expected_dir", type=Path)
    a = p.parse_args()
    print(json.dumps(verify_disc(a.image, a.expected_dir), indent=2))
