#!/usr/bin/env python3
"""Compare retained Saturn RAM against MAIN and immutable SH-2 ELF sections.

Read-only, standard-library analysis. No emulator, symbol-tool, or repository-tool
dependency; the mapping is pinned and validated against retained R03 evidence.
"""
import argparse
import gzip
import hashlib
import io
import json
from pathlib import Path
import struct
import sys
import zlib

RAM_BYTES = 0x100000
MAIN_ADDRESS = 0x00200000
MAIN_BYTES = 0x0C0000
HIGH_ADDRESS = 0x06000000
ENTRY_ADDRESS = 0x06004000
MAX_STATE_BYTES = 128 * 1024 * 1024
REQUIRED_SECTIONS = ("JO_START", ".text", ".rodata")


def sha(data):
    return hashlib.sha256(data).hexdigest()


def span(data, offset, size, label):
    if offset < 0 or size < 0 or offset > len(data) or size > len(data) - offset:
        raise ValueError(f"{label}: range {offset:#x}+{size:#x} exceeds {len(data):#x}")
    return data[offset:offset + size]


def cstring(table, offset, label):
    if not 0 <= offset < len(table):
        raise ValueError(label + ": string offset outside table")
    end = table.find(b"\0", offset)
    if end < 0:
        raise ValueError(label + ": unterminated string")
    return table[offset:end].decode("ascii")


def parse_state(encoded):
    compressed = encoded.startswith(b"\x1f\x8b")
    if compressed:
        with gzip.GzipFile(fileobj=io.BytesIO(encoded)) as handle:
            raw = handle.read(MAX_STATE_BYTES + 1)
    else:
        raw = encoded
    if len(raw) > MAX_STATE_BYTES:
        raise ValueError("State exceeds analysis size limit")
    if len(raw) < 32 or raw[:8] != b"MDFNSVST":
        raise ValueError("Expected native MDFNSVST state header")
    width, height = struct.unpack_from("<II", raw, 24)
    preview_bytes = width * height * 3
    span(raw, 32, preview_bytes, "State preview")
    pos = 32 + preview_bytes
    sections = {}
    fields_count = 0
    while pos < len(raw):
        header = span(raw, pos, 36, "State section header")
        name = header[:32].split(b"\0", 1)[0].decode("ascii")
        if not name or name in sections:
            raise ValueError("Empty or duplicate state section: " + name)
        size = struct.unpack_from("<I", header, 32)[0]
        start, end = pos + 36, pos + 36 + size
        span(raw, start, size, "State section " + name)
        fields, q = {}, start
        while q < end:
            length = raw[q]
            if q + length + 5 > end:
                raise ValueError("Truncated field header in " + name)
            key = raw[q + 1:q + 1 + length].decode("ascii")
            if not key or key in fields:
                raise ValueError("Empty or duplicate field in " + name + ": " + key)
            count = struct.unpack_from("<I", raw, q + length + 1)[0]
            first = q + length + 5
            if count > end - first:
                raise ValueError("Truncated field payload: " + name + "/" + key)
            fields[key] = {"data": raw[first:first + count], "payload_offset": first}
            fields_count += 1
            q = first + count
        sections[name] = fields
        pos = end
    return sections, {
        "gzip": compressed, "encoded_bytes": len(encoded),
        "decoded_bytes": len(raw), "encoded_sha256": sha(encoded),
        "decoded_sha256": sha(raw), "preview_width": width,
        "preview_height": height, "section_count": len(sections),
        "field_count": fields_count,
    }


def ram_field(sections, name):
    matches = [(section, fields[name]) for section, fields in sections.items() if name in fields]
    if len(matches) != 1:
        raise ValueError(f"Expected exactly one {name} field; found {len(matches)}")
    section, item = matches[0]
    if section != "MAIN":
        raise ValueError(f"{name} is outside the validated MAIN state section")
    stored = item["data"]
    if len(stored) != RAM_BYTES:
        raise ValueError(f"{name}: expected 1 MiB, found {len(stored)} bytes")
    # Mednafen stores Saturn work RAM as host little-endian 16-bit words.
    # Swap relative to this FIELD, even when its file offset is odd.
    decoded = bytearray(stored)
    decoded[0::2], decoded[1::2] = stored[1::2], stored[0::2]
    return bytes(decoded), {
        "section": section, "field": name, "bytes": len(stored),
        "decoded_state_payload_offset": item["payload_offset"],
        "stored_sha256": sha(stored), "saturn_address_order_sha256": sha(decoded),
        "transform": "swap adjacent bytes within each 16-bit word, relative to field start",
    }


def parse_elf(data):
    if len(data) < 52 or data[:7] != b"\x7fELF\x01\x02\x01":
        raise ValueError("Expected ELF32 big-endian version-1 file")
    values = struct.unpack_from(">HHIIIIIHHHHHH", data, 16)
    kind, machine, version, entry, phoff, shoff, flags, ehsize, phsize, phnum, shsize, shnum, names_index = values
    if kind != 2 or machine != 42 or version != 1 or ehsize != 52:
        raise ValueError("Expected ELF32 SH executable with standard header")
    if flags & 0x1F != 2 or entry != ENTRY_ADDRESS:
        raise ValueError("Expected SH-2 flags and entry at 0x06004000")
    if phsize != 32 or not phnum or phnum == 0xFFFF or shsize != 40 or not shnum:
        raise ValueError("Missing/unsupported ELF tables or extended numbering")
    if not 0 < names_index < shnum:
        raise ValueError("Invalid section-name table index")
    span(data, phoff, phnum * phsize, "ELF program table")
    span(data, shoff, shnum * shsize, "ELF section table")
    segments = []
    for index in range(phnum):
        ptype, offset, address, physical, filesz, memsz, pflags, alignment = struct.unpack_from(">8I", data, phoff + index * phsize)
        if ptype != 1:
            continue
        if filesz > memsz or physical != address:
            raise ValueError("Invalid sizes or distinct physical/runtime load addresses")
        span(data, offset, filesz, "ELF load payload")
        if not HIGH_ADDRESS <= address <= address + memsz <= HIGH_ADDRESS + RAM_BYTES:
            raise ValueError("ELF load segment outside supported high WorkRAM")
        segments.append({"offset": offset, "address": address, "file_bytes": filesz,
                         "memory_bytes": memsz, "flags": pflags, "alignment": alignment})
    if not any(s["flags"] & 1 and s["address"] <= entry < s["address"] + s["file_bytes"] for s in segments):
        raise ValueError("Entry is not backed by an executable load segment")
    initialized = sorted((s["address"], s["address"] + s["file_bytes"]) for s in segments if s["file_bytes"])
    if any(first[1] > second[0] for first, second in zip(initialized, initialized[1:])):
        raise ValueError("Overlapping initialized ELF load segments")
    headers = [struct.unpack_from(">10I", data, shoff + index * shsize) for index in range(shnum)]
    names = headers[names_index]
    if names[1] != 3:
        raise ValueError("ELF section-name table is not STRTAB")
    strings = span(data, names[4], names[5], "ELF section names")
    sections = []
    for index, h in enumerate(headers):
        nameoff, stype, sflags, address, offset, size, link, info, alignment, entsize = h
        name = cstring(strings, nameoff, "ELF section name")
        if stype != 8:
            span(data, offset, size, "ELF section " + name)
        sections.append({"index": index, "name": name, "type": stype, "flags": sflags,
                         "address": address, "offset": offset, "bytes": size,
                         "link": link, "entry_bytes": entsize})
    selected = []
    for name in REQUIRED_SECTIONS:
        found = [s for s in sections if s["name"] == name]
        if len(found) != 1:
            raise ValueError("Missing or duplicate required ELF section: " + name)
        s = found[0]
        if s["type"] != 1 or not s["bytes"] or not s["flags"] & 2 or s["flags"] & 1:
            raise ValueError("Required section is not immutable allocated PROGBITS: " + name)
        if name in ("JO_START", ".text") and not s["flags"] & 4:
            raise ValueError("Required code section is not executable: " + name)
        backed = [p for p in segments if p["address"] <= s["address"] and
                  s["address"] + s["bytes"] <= p["address"] + p["file_bytes"] and
                  s["offset"] == p["offset"] + s["address"] - p["address"]]
        if len(backed) != 1:
            raise ValueError("Required section lacks one exact file-backed PT_LOAD mapping: " + name)
        selected.append(s)
    if selected[0]["address"] != entry:
        raise ValueError("JO_START does not start at the ELF entry")
    ordered = sorted((s["address"], s["address"] + s["bytes"]) for s in selected)
    if any(first[1] > second[0] for first, second in zip(ordered, ordered[1:])):
        raise ValueError("Required immutable ELF sections overlap")
    return {"entry": entry, "flags": flags, "segments": segments,
            "sections": sections, "selected": selected}


def compare(expected, actual, address):
    if len(expected) != len(actual):
        raise ValueError("Internal comparison length mismatch")
    bad = [i for i, (a, b) in enumerate(zip(expected, actual)) if a != b]
    return {"address": f"0x{address:08x}", "end_exclusive": f"0x{address + len(expected):08x}",
            "bytes": len(expected), "identical": not bad, "mismatched_bytes": len(bad),
            "expected_sha256": sha(expected), "loaded_sha256": sha(actual),
            "first_differences": [{"offset": i, "address": f"0x{address + i:08x}",
                                   "expected": f"{expected[i]:02x}", "loaded": f"{actual[i]:02x}"}
                                  for i in bad[:16]]}


def elf_symbols(elf, parsed):
    result = []
    for s in parsed["sections"]:
        if s["type"] not in (2, 11):
            continue
        if s["entry_bytes"] != 16 or s["bytes"] % 16 or not 0 <= s["link"] < len(parsed["sections"]):
            raise ValueError("Invalid ELF symbol table")
        linked = parsed["sections"][s["link"]]
        if linked["type"] != 3:
            raise ValueError("ELF symbols do not link to STRTAB")
        strings = span(elf, linked["offset"], linked["bytes"], "ELF symbol names")
        for pos in range(s["offset"], s["offset"] + s["bytes"], 16):
            name, value, size, info, other, section = struct.unpack_from(">IIIBBH", elf, pos)
            symbol_name = cstring(strings, name, "ELF symbol name")
            if symbol_name and section:
                result.append({"name": symbol_name, "address": value, "bytes": size,
                               "section_index": section, "type": info & 15})
    return result


def one_symbol(symbols, name, suffix=False):
    matches = [s for s in symbols if s["name"] == name or (suffix and s["name"].startswith(name + "."))]
    if not matches:
        return None
    distinct = {(s["address"], s["bytes"]) for s in matches}
    if len(distinct) != 1:
        raise ValueError("Ambiguous ELF symbol: " + name)
    return matches[0]


def runtime_marker(elf, parsed, high):
    symbol = one_symbol(elf_symbols(elf, parsed), "_cn_stats", suffix=True)
    if symbol is None:
        return {"present": False, "note": "ELF has no cn_stats symbol; mutable runtime metadata omitted"}
    if symbol["bytes"] < 20:
        raise ValueError("cn_stats is shorter than its stable marker prefix")
    address = symbol["address"]
    magic, version, status, error, ticks = struct.unpack(">5I", span(high, address - HIGH_ADDRESS, 20, "cn_stats"))
    return {"present": True, "address": f"0x{address:08x}", "magic": f"0x{magic:08x}",
            "version": version, "status": status, "error": error, "completed_ticks": ticks,
            "marker_valid": magic == 0x434E5231 and version == 1,
            "scope": "Observed mutable metadata only; not a gameplay/acceptance gate"}


def memory_geometry(elf, parsed, high=None, receipt=None):
    def region(start, end, **extra):
        if end < start:
            raise ValueError("Inverted memory range")
        return {"start": f"0x{start:08x}", "end_exclusive": f"0x{end:08x}", "bytes": end - start, **extra}
    sections = [s for s in parsed["sections"] if s["flags"] & 2 and s["bytes"]]
    geometry = {
        "scope": "ELF section geometry plus explicitly verified SDK allocator layout; no peak-use estimate",
        "allocated_sections": {s["name"]: region(s["address"], s["address"] + s["bytes"],
                                type="NOBITS" if s["type"] == 8 else "PROGBITS", writable=bool(s["flags"] & 1),
                                elf_file_offset=None if s["type"] == 8 else s["offset"]) for s in sections},
        "allocated_section_bytes_sum": sum(s["bytes"] for s in sections),
        "low_work_ram": region(MAIN_ADDRESS, MAIN_ADDRESS + RAM_BYTES),
        "main_loaded_range": region(MAIN_ADDRESS, MAIN_ADDRESS + MAIN_BYTES),
        "high_work_ram": region(HIGH_ADDRESS, HIGH_ADDRESS + RAM_BYTES),
        "static_address_extent": region(min(s["address"] for s in sections), max(s["address"] + s["bytes"] for s in sections)),
        "sdk_layout_verified": False,
        "limits": ["Static section totals include embedded allocator storage; do not add them to heap capacity.",
                   "Allocator usage percent divides by registered heap-zone capacity, not all WorkRAM.",
                   "Stack reservation is an address limit, not observed peak stack depth or remaining stack.",
                   "Unused address gaps are not automatically free heap."],
    }
    symbols = elf_symbols(elf, parsed)
    boundary_names = ("__bstart", "__bend", "__jo_work_start", "__jo_work_end", "_end")
    geometry["linker_symbols"] = {name: f"0x{s['address']:08x}" for name in boundary_names
                                  if (s := one_symbol(symbols, name)) is not None}
    stack_literal = one_symbol(symbols, ".stack_top")
    if stack_literal:
        address = stack_literal["address"]
        mappings = [p for p in parsed["segments"] if p["address"] <= address and address + 4 <= p["address"] + p["file_bytes"]]
        if len(mappings) != 1:
            raise ValueError("Stack-top literal has ambiguous load mapping")
        p = mappings[0]
        stack_top = struct.unpack(">I", span(elf, p["offset"] + address - p["address"], 4, "Stack-top literal"))[0]
        geometry["startup_stack_top_literal"] = {"elf_address": f"0x{address:08x}", "value": f"0x{stack_top:08x}"}
    else:
        stack_top = None
    if receipt is None:
        geometry["allocator_note"] = "No build receipt supplied; SDK-dependent heap/stack bounds are not inferred"
        return geometry
    artifact_matches = [v.get("sha256") == sha(elf) for k, v in receipt.get("artifacts", {}).items() if k.endswith(".elf")]
    if not any(artifact_matches):
        raise ValueError("Build receipt does not bind the supplied ELF hash")
    profile_path = Path(__file__).with_name("memory_layout_profile.json")
    profile = json.loads(profile_path.read_text())
    geometry["memory_layout_profile_sha256"] = sha(profile_path.read_bytes())
    sdk_hashes = receipt.get("effective_sdk_inputs_sha256", {})
    geometry["sdk_source_hash_matches"] = {name: sdk_hashes.get(name) == value for name, value in profile["source_sha256"].items()}
    if not all(geometry["sdk_source_hash_matches"].values()):
        geometry["allocator_note"] = "Receipt SDK hashes differ or are absent; no pinned allocator-layout inference"
        return geometry
    defines = {item[2:] for command in receipt.get("commands", []) for item in command if item.startswith("-D")}
    unsupported = [d for d in defines if d.split("=", 1)[0] in ("JO_STACK_GUARD_SIZE", "JO_COMPILE_WITH_RAM_CARD_SUPPORT")]
    if unsupported:
        geometry["allocator_note"] = "This analyzer does not derive zones for optional guard/cartridge builds"
        geometry["unsupported_memory_defines"] = sorted(unsupported)
        return geometry
    rules = profile["rules"]
    bottom, top = rules["master_stack_bottom"], rules["master_stack_top"]
    if stack_top != top:
        raise ValueError("Startup stack-top literal differs from pinned SDK layout")
    required = {name: one_symbol(symbols, name, suffix=name == "_global_memory")
                for name in ("__bend", "__jo_work_start", "__jo_work_end", "_global_memory")}
    if any(v is None for v in required.values()):
        geometry["allocator_note"] = "Required linker/global-memory symbols unavailable; allocator geometry omitted"
        return geometry
    bend = required["__bend"]["address"]
    work_start, work_end = required["__jo_work_start"]["address"], required["__jo_work_end"]["address"]
    if not HIGH_ADDRESS <= bend <= work_start <= work_end <= bottom:
        raise ValueError("Invalid static/work/stack order")
    global_memory = required["_global_memory"]
    if f"JO_GLOBAL_MEMORY_SIZE_FOR_MALLOC={global_memory['bytes']}" not in defines:
        geometry["allocator_note"] = "Global allocator symbol size is not bound by an explicit matching compile definition"
        return geometry
    expected = [(global_memory["address"], global_memory["address"] + global_memory["bytes"], "global_memory inside .bss")]
    alignment = rules["high_heap_alignment"]
    for begin, end, source in ((bend, work_start, "gap after .bss"), (work_end, bottom, "after JO_WORK before master stack")):
        begin = (begin + alignment - 1) & ~(alignment - 1)
        if end - begin >= rules["minimum_high_heap_zone_bytes"]:
            expected.append((begin, end, source))
    geometry.update(sdk_layout_verified=True, master_stack_reservation=region(bottom, top),
                    expected_heap_zones=[region(a, b, source=why) for a, b, why in expected],
                    expected_heap_capacity_bytes=sum(b - a for a, b, _ in expected),
                    embedded_heap_bytes_already_in_bss=global_memory["bytes"],
                    compile_memory_defines=sorted(d for d in defines if "MEMORY" in d or "STACK" in d or "RAM_CARD" in d))
    if high is None:
        geometry["runtime_heap"] = {"examined": False}
        return geometry
    def get(address, size):
        return span(high, address - HIGH_ADDRESS, size, "Runtime allocator")
    zones_symbol = one_symbol(symbols, "_memory_zones", suffix=True)
    count_symbol = one_symbol(symbols, "___jo_memory_zone_index", suffix=True)
    if not zones_symbol or not count_symbol:
        geometry["runtime_heap"] = {"examined": False, "reason": "Allocator metadata symbols unavailable"}
        return geometry
    count = struct.unpack(">I", get(count_symbol["address"], 4))[0]
    if not 0 < count <= zones_symbol["bytes"] // 16:
        raise ValueError("Allocator zone count outside its ELF object")
    zones, total_free, fragments, total = [], 0, 0, 0
    actual_bounds = []
    for i in range(count):
        begin, high_ptr, end, first_free = struct.unpack(">4I", get(zones_symbol["address"] + i * 16, 16))
        if not HIGH_ADDRESS <= begin <= high_ptr <= end <= HIGH_ADDRESS + RAM_BYTES or not begin <= first_free <= high_ptr:
            raise ValueError("Allocator zone pointers outside validated high-RAM bounds")
        free = end - high_ptr
        cur, blocks = begin, []
        while cur < high_ptr:
            owner, size = struct.unpack(">h2xI", get(cur, 8))
            if size < 8 or size % 4 or size > high_ptr - cur or owner not in (-1, i):
                raise ValueError("Invalid runtime allocator block header")
            blocks.append(region(cur, cur + size, free=owner == -1, header_bytes=8))
            if owner == -1:
                free += size
            cur += size
        zones.append(region(begin, end, index=i, high=f"0x{high_ptr:08x}", first_free=f"0x{first_free:08x}",
                            free_bytes=free, used_including_headers=end - begin - free, blocks=blocks))
        total += end - begin
        total_free += free
        fragments += len(blocks)
        actual_bounds.append((begin, end))
    runtime = {"examined": True, "zones": zones, "registered_capacity_bytes": total,
               "free_bytes_including_reusable_blocks_and_unused_tails": total_free,
               "used_bytes_including_headers": total - total_free,
               "recomputed_usage_percent": (total - total_free) * 100 // total,
               "recomputed_fragmentation_block_count": fragments,
               "registered_zones_match_derived_geometry": actual_bounds == [(a, b) for a, b, _ in expected]}
    memory_stats = one_symbol(symbols, "_cn_memory_stats", suffix=True)
    if memory_stats and memory_stats["bytes"] >= 12:
        usage, blocks, samples = struct.unpack(">3I", get(memory_stats["address"], 12))
        runtime["sampled_cn_memory_stats"] = {"usage_percent": usage, "fragments": blocks, "samples": samples}
        runtime["sample_matches_current_allocator"] = usage == runtime["recomputed_usage_percent"] and blocks == fragments
        runtime["sampling_note"] = "cn_memory_stats may precede the snapshot; any difference is reported, not silently normalized"
    geometry["runtime_heap"] = runtime
    return geometry


def analyze(state, elf, program, receipt=None):
    if len(program) != MAIN_BYTES:
        raise ValueError(f"Caveman Ninja MAIN must be exactly {MAIN_BYTES} bytes")
    fields, state_info = parse_state(state)
    low, low_info = ram_field(fields, "WorkRAML")
    high, high_info = ram_field(fields, "WorkRAMH")
    parsed = parse_elf(elf)
    program_result = compare(program, low[:MAIN_BYTES], MAIN_ADDRESS)
    section_results = {}
    for s in parsed["selected"]:
        expected = span(elf, s["offset"], s["bytes"], "ELF immutable payload")
        actual = span(high, s["address"] - HIGH_ADDRESS, s["bytes"], "High WorkRAM section")
        section_results[s["name"]] = dict(compare(expected, actual, s["address"]), elf_file_offset=s["offset"])
    extra = [s["name"] for s in parsed["sections"] if s["flags"] & 2 and not s["flags"] & 1
             and s["type"] != 8 and s["bytes"] and s["name"] not in REQUIRED_SECTIONS]
    return {
        "schema_version": 1,
        "scope": "One retained emulated Saturn state; exact full MAIN and named immutable ELF section bytes",
        "identity_pass": program_result["identical"] and all(s["identical"] for s in section_results.values()),
        "state": state_info, "ram_fields": {"low": low_info, "high": high_info},
        "elf": {"sha256": sha(elf), "bytes": len(elf), "architecture": "ELF32 big-endian SH-2",
                "entry": f"0x{parsed['entry']:08x}", "segments": parsed["segments"]},
        "main_program": program_result, "immutable_sections": section_results,
        "runtime": runtime_marker(elf, parsed, high),
        "memory_geometry": memory_geometry(elf, parsed, high, receipt),
        "additional_readonly_allocated_sections_not_compared": extra,
        "excluded": ["mutable .data", ".bss", "JO_WORK", "heap", "stack", "inter-section padding",
                     "graphics/audio files and caches", "disc CUE/BIN identity", "physical hardware"],
        "limitations": ["Byte identity covers only this snapshot and the explicitly compared ranges.",
                        "Does not establish uninterrupted execution, natural phase completion, performance or sound/video correctness.",
                        "Byte order and address mappings are explicit, not selected heuristically to obtain a match.",
                        "Malformed, ambiguous, unsupported or truncated input is an error, never an identity pass."],
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--state", type=Path)
    parser.add_argument("--elf", required=True, type=Path)
    parser.add_argument("--program", type=Path, default=Path(__file__).resolve().parents[3] / "data/regions/maincpu.bin")
    parser.add_argument("--output", type=Path)
    parser.add_argument("--receipt", type=Path, help="Defaults to build_receipt.json beside ELF when present")
    parser.add_argument("--run-report", type=Path, help="Attach original native acceptance only after matching its retained-state hash")
    parser.add_argument("--geometry-only", action="store_true", help="Inspect ELF/static geometry without asserting RAM identity")
    parser.add_argument("--label", default="explicitly supplied retained snapshot")
    args = parser.parse_args()
    if args.geometry_only == (args.state is not None):
        parser.error("Supply either --state or --geometry-only, not both")
    if args.geometry_only and args.run_report:
        parser.error("--run-report requires a retained --state")
    inputs = {name: str(getattr(args, name).resolve()) for name in ("state", "elf", "program") if getattr(args, name) is not None}
    try:
        receipt_path = args.receipt or args.elf.parent / "build_receipt.json"
        receipt = json.loads(receipt_path.read_text()) if args.receipt or receipt_path.is_file() else None
        if receipt is not None:
            inputs["receipt"] = str(receipt_path.resolve())
        elf = args.elf.read_bytes()
        if args.geometry_only:
            result = {"schema_version": 1, "identity_pass": None, "ram_examined": False,
                      "elf_sha256": sha(elf), "memory_geometry": memory_geometry(elf, parse_elf(elf), receipt=receipt)}
        else:
            result = analyze(args.state.read_bytes(), elf, args.program.read_bytes(), receipt)
        if args.run_report:
            report_bytes = args.run_report.read_bytes()
            original_report = json.loads(report_bytes)
            latest = original_report.get("latest", {})
            if latest.get("state_sha256") != result["state"]["encoded_sha256"]:
                raise ValueError("Native run report does not bind the supplied state's exact hash")
            result["native_run_context"] = {
                "report": str(args.run_report.resolve()), "report_sha256": sha(report_bytes),
                "retained_state_reference": latest.get("file"), "retained_state_hash_verified": True,
                "original_acceptance": original_report.get("acceptance"),
                "scope": "Preserved original run acceptance; independent of this byte-identity result",
            }
            inputs["run_report"] = str(args.run_report.resolve())
        result.update(label=args.label, inputs=inputs, analyzer_sha256=sha(Path(__file__).read_bytes()))
        if receipt is not None:
            result["build_receipt_sha256"] = sha(receipt_path.read_bytes())
        status = 0 if args.geometry_only or result["identity_pass"] else 1
    except (OSError, ValueError, EOFError, struct.error, zlib.error) as exc:
        result = {"schema_version": 1, "identity_pass": False, "analysis_error": str(exc),
                  "label": args.label, "inputs": inputs, "analyzer_sha256": sha(Path(__file__).read_bytes())}
        status = 2
    text = json.dumps(result, indent=2) + "\n"
    if args.output:
        args.output.write_text(text)
        print(json.dumps({"identity_pass": result["identity_pass"], "exit_status": status,
                          "output": str(args.output.resolve()), "analysis_error": result.get("analysis_error")}))
    else:
        print(text, end="")
    return status


if __name__ == "__main__":
    sys.exit(main())
