"""Validate a real SH-2 executable before accepting a Saturn build."""
from pathlib import Path
import struct

def verify_elf(elf, raw):
    data, payload = Path(elf).read_bytes(), Path(raw).read_bytes()
    if len(data) < 52 or data[:7] != b"\x7fELF\x01\x02\x01":
        raise ValueError("Expected ELF32 big-endian executable")
    machine = struct.unpack_from(">H", data, 18)[0]
    if machine != 42: raise ValueError("ELF is not SH architecture")
    entry, phoff = struct.unpack_from(">II", data, 24)
    phsize, phcount = struct.unpack_from(">HH", data, 42)
    if not payload or phsize < 32 or not phcount:
        raise ValueError("Empty program or no loadable segments")
    segments = []
    load_bytes = []
    entry_valid = False
    for index in range(phcount):
        offset = phoff + index * phsize
        if offset + 32 > len(data): raise ValueError("Truncated ELF program table")
        kind, fileoff, address, physical, filesz, memsz, flags, alignment = struct.unpack_from(">8I", data, offset)
        if kind != 1: continue
        if filesz > memsz or fileoff + filesz > len(data): raise ValueError("Bad ELF segment")
        if not 0x06004000 <= address <= address + memsz <= 0x060fbc00:
            raise ValueError("Program outside high work RAM or overlapping stack")
        if physical != address:
            raise ValueError("Saturn raw image requires identical load and runtime addresses")
        if flags & 1 and address <= entry < address + filesz:
            entry_valid = True
        segments.append({"address": address, "file_bytes": filesz, "memory_bytes": memsz})
        if filesz:
            load_bytes.append((address, data[fileoff:fileoff + filesz]))
    if entry != 0x06004000 or not entry_valid:
        raise ValueError("Reset entry is not backed by executable loadable code")
    if not segments: raise ValueError("No loadable program")
    end = max(address + len(value) for address, value in load_bytes)
    expected = bytearray(end - 0x06004000)
    occupied = bytearray(len(expected))
    for address, value in load_bytes:
        offset = address - 0x06004000
        if any(occupied[offset:offset + len(value)]):
            raise ValueError("Overlapping initialized ELF segments")
        expected[offset:offset + len(value)] = value
        occupied[offset:offset + len(value)] = b"\x01" * len(value)
    if payload != expected:
        raise ValueError("Raw executable differs from ELF load bytes")
    return {"architecture": "SH-2 ELF32 big-endian", "entry": entry,
            "raw_bytes": len(payload), "raw_matches_elf": True, "segments": segments}
