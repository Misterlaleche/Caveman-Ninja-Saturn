#!/usr/bin/env python3
"""Inspect native Mednafen snapshots without changing emulated memory."""
import gzip
import hashlib
from pathlib import Path
import struct
import subprocess
import re

RUNTIME_FIELDS = "magic version status error ticks callbacks vblanks elapsed_ms missed_slots logic_last_ms logic_max_ms logic_total_ms video_last_ms video_max_ms video_total_ms pc pad system assets_bytes asset_address".split()
VIDEO_FIELDS = "ready frames_built frames_presented last_tick commands max_commands command_drops missing_resources unsupported_flags unsupported_seen stale_views vdp1_bytes vdp2_bytes".split()
ASSET_FIELDS = "bank_bytes requests misses last_kind last_code error ready".split()
STREAM_FIELDS = ("streaming source_bytes page_reads tiles_uploaded evictions capacity_failures "
                 "read_failures lifetime_errors active_views peak_active_views background_epoch "
                 "resident_sprites resident_backgrounds peak_sprite_pins peak_background_pins").split()
DISC_FIELDS = "ready file_bytes reads reopens seek_bytes io_errors bad_requests last_offset".split()
VIDEO_WORK_FIELDS = "demand_rebuilds demand_cells_compared background_cells_covered background_ids_required".split()
VIDEO_WORK_R10_FIELDS = VIDEO_WORK_FIELDS + "demand_cells_scanned map_cells_scanned map_cells_written".split()
VIDEO_PHASE_FIELDS = "select demand resolve maps view sprites hud".split()
SOUND_FIELDS = ("magic version ready error batches commands effects music_starts controls unknown "
               "unsupported_controls duplicate_batches load_failures resident_bytes active_music active_fx "
               "underruns underruns_total last_command last_control last_tick last_unsupported command_hash "
               "enabled control_27 control_28 control_29 control_2a control_2b recent_count").split()
FX_CACHE_FIELDS = ("magic version capacity_bytes current_bytes peak_bytes payload_bytes "
                   "peak_payload_bytes allocator_bytes peak_allocator_bytes cached_assets "
                   "peak_cached_assets hits misses evictions loads failures read_bytes "
                   "max_asset_bytes music_ring_primed prime_failures").split()

class SymbolTable(dict):
    """Address mapping with the exact ELF extents for versioned diagnostics."""
    def __init__(self):
        super().__init__()
        self.sizes = {}

def symbols(elf):
    lines = subprocess.check_output(["nm", "-S", "-n", str(elf)], text=True)
    result = SymbolTable()
    for m in re.finditer(r"^([0-9a-fA-F]+) ([0-9a-fA-F]+) [A-Za-z] _([^\s]+)$", lines, re.M):
        name = m.group(3).split(".")[0]
        result[name] = int(m.group(1), 16)
        result.sizes[name] = int(m.group(2), 16)
    return result

def state_fields(path):
    raw = Path(path).read_bytes()
    if raw[:2] == b"\x1f\x8b": raw = gzip.decompress(raw)
    if raw[:8] != b"MDFNSVST": raise ValueError("Not a native Mednafen state")
    width, height = struct.unpack_from("<II", raw, 24)
    pos = 32 + width * height * 3
    sections = {}
    while pos + 36 <= len(raw):
        name = raw[pos:pos+32].split(b"\0")[0].decode("ascii")
        size = struct.unpack_from("<I", raw, pos + 32)[0]
        start, end = pos + 36, pos + 36 + size
        if end > len(raw): raise ValueError("Incomplete state section")
        entries, q = {}, start
        while q < end:
            length = raw[q]
            key = raw[q+1:q+1+length].decode("ascii")
            count = struct.unpack_from("<I", raw, q+length+1)[0]
            first = q + length + 5
            if first + count > end: raise ValueError("Incomplete state field")
            entries[key] = raw[first:first+count]
            q = first + count
        sections[name] = entries
        pos = end
    if pos != len(raw): raise ValueError("Incomplete state tail")
    return sections

def high_memory(path, sections=None):
    for fields in (sections or state_fields(path)).values():
        if "WorkRAMH" in fields:
            value = bytearray(fields["WorkRAMH"])
            if len(value) != 1048576: raise ValueError("Wrong Saturn RAM size")
            value[0::2], value[1::2] = value[1::2], value[0::2]
            return value
    raise ValueError("WorkRAMH missing")

def low_memory(path, sections=None):
    for fields in (sections or state_fields(path)).values():
        if "WorkRAML" in fields:
            value = bytearray(fields["WorkRAML"])
            if len(value) != 1048576: raise ValueError("Wrong Saturn low RAM size")
            value[0::2], value[1::2] = value[1::2], value[0::2]
            return value
    raise ValueError("WorkRAML missing")

def inspect(path, sym, include_board=False):
    sections = state_fields(path)
    raw = high_memory(path, sections)
    def at(address, n=4):
        offset = address - 0x06000000
        if not 0 <= offset <= len(raw)-n: raise ValueError("Symbol outside high RAM")
        return int.from_bytes(raw[offset:offset+n], "big")
    base = sym["cn_stats"]
    runtime = {name: at(base + 4*i) for i, name in enumerate(RUNTIME_FIELDS)}
    if runtime["magic"] != 0x434e5231 or runtime["version"] != 1:
        return {"application_loaded": False, "runtime": runtime}
    result = {"application_loaded": True, "runtime": runtime,
              "state_sha256": hashlib.sha256(Path(path).read_bytes()).hexdigest()}
    if "cn_sound_boot_latch_overwrites" in sym:
        if getattr(sym,"sizes",{}).get("cn_sound_boot_latch_overwrites")!=4:
            raise ValueError("Unknown cold sound latch counter extent")
        result["sound_boot_latch_overwrites"]=at(sym["cn_sound_boot_latch_overwrites"])
    if "board_native_routine_instructions" in sym:
        if getattr(sym, "sizes", {}).get("board_native_routine_instructions") != 4:
            raise ValueError("Unknown native routine counter extent in ELF")
        result["native_routine_instructions"] = at(sym["board_native_routine_instructions"])
    if "board_native_kernel_instructions" in sym:
        if getattr(sym, "sizes", {}).get("board_native_kernel_instructions") != 12:
            raise ValueError("Unknown native kernel counter extent in ELF")
        result["native_kernel_instructions"] = {
            name: at(sym["board_native_kernel_instructions"] + 4*i)
            for i, name in enumerate(("poll", "object_walk", "tile_query"))}
    for key in ("native_function_instructions", "native_function_entries"):
        symbol = "board_" + key
        if symbol in sym:
            if getattr(sym, "sizes", {}).get(symbol) != 8:
                raise ValueError("Unknown native function counter extent in ELF")
            result[key] = {name: at(sym[symbol] + 4*i)
                           for i, name in enumerate(("movement", "collision"))}
    if "board_native_iterations" in sym:
        names = ("sprite_clear", "strided_clear", "object_sort", "stage_fill", "stage_copy",
                 "sprite_pack", "sprite_pack_flip", "object_scan")
        size = getattr(sym, "sizes", {}).get("board_native_iterations")
        if size not in (12, 20, 28, 32):
            raise ValueError("Unknown native counter array extent in ELF")
        result["native_fused_iterations"] = {
            name: at(sym["board_native_iterations"] + 4*i)
            for i, name in enumerate(names[:size//4])}
    if "board_slice_executions" in sym:
        result["slice_execution"] = {"executions": at(sym["board_slice_executions"]),
                                     "fallbacks": at(sym["board_slice_fallbacks"])}
    if "board_rom_bus_fetches" in sym:
        if getattr(sym, "sizes", {}).get("board_rom_bus_fetches") != 4:
            raise ValueError("Unknown ROM bus counter extent in ELF")
        result["rom_bus_fetches"] = at(sym["board_rom_bus_fetches"])
    for symbol, key, fields in (("cn_video_stats", "video", VIDEO_FIELDS),
                                ("cn_asset_stats", "assets", ASSET_FIELDS),
                                ("cn_asset_stream_stats", "asset_stream", STREAM_FIELDS),
                                ("cn_disc_stats", "disc", DISC_FIELDS),
                                ("cn_disc_cache_stats", "disc_cache", ("hits", "bytes")),
                                ("cn_disc_io_stats", "disc_io", ("sectors", "seeks", "max_burst_sectors")),
                                ("cn_sound_stats", "sound", SOUND_FIELDS)):
        if symbol in sym:
            result[key] = {name: at(sym[symbol] + 4*i) for i, name in enumerate(fields)}
    if "cn_disc_memory_stats" in sym:
        symbol = "cn_disc_memory_stats"
        if getattr(sym, "sizes", {}).get(symbol) != 40:
            raise ValueError("Unknown disc memory counter extent in ELF")
        fields = ("magic", "version", "allocation_base", "allocation_bytes", "cache_base",
                  "cache_bytes", "guard_head_base", "guard_tail_base", "guard_checks", "guard_failures")
        memory = {name: at(sym[symbol]+4*i) for i, name in enumerate(fields)}
        begin, size = memory["allocation_base"], memory["allocation_bytes"]
        capacity = memory["cache_bytes"]
        # Reject overlap with the complete original 768 KiB program. This
        # physical check is independent of the application's guard counter.
        valid = (memory["magic"] == 0x434e444d and memory["version"] == 1
                 and 0x002c0000 <= begin < 0x00300000 and not (begin & 15)
                 and size == capacity+32 and begin+size <= 0x00300000
                 and capacity > 0 and capacity % 8192 == 0
                 and memory["cache_base"] == begin+16
                 and memory["guard_head_base"] == begin
                 and memory["guard_tail_base"] == begin+16+capacity
                 and result.get("disc_cache", {}).get("bytes") == capacity)
        memory.update(layout_valid=valid, guards_intact=False)
        if valid:
            low = low_memory(path, sections)
            for kind in ("head", "tail"):
                offset = memory["guard_"+kind+"_base"]-0x00200000
                memory["guard_"+kind+"_words"] = [
                    int.from_bytes(low[offset+4*i:offset+4*i+4], "big") for i in range(4)]
            memory["guards_intact"] = (memory["guard_head_words"] == [0x434e4c30]*4
                                       and memory["guard_tail_words"] == [0x434e4c31]*4)
        result["disc_memory"] = memory
    if "cn_video_work_stats" in sym:
        extent = getattr(sym, "sizes", {}).get("cn_video_work_stats")
        if extent not in (16, 28):
            raise ValueError("Unknown video work counter extent in ELF")
        fields = VIDEO_WORK_FIELDS if extent == 16 else VIDEO_WORK_R10_FIELDS
        result["video_work"] = {name: at(sym["cn_video_work_stats"] + 4*i)
                                for i, name in enumerate(fields)}
    if "cn_video_phase_stats" in sym:
        if getattr(sym, "sizes", {}).get("cn_video_phase_stats") != 28:
            raise ValueError("Unknown video phase counter extent in ELF")
        result["video_phases_ms"] = {name: at(sym["cn_video_phase_stats"] + 4*i)
                                     for i, name in enumerate(VIDEO_PHASE_FIELDS)}
    for symbol, key, fields in (
            ("cn_video_hud_stats", "video_hud", ("rebuilds", "cells_scanned", "candidates", "empty_strips")),
            ("cn_video_map_stats", "video_map", ("slot_uploads", "dependency_invalidations", "fallback_invalidations", "full_maps")),
            ("cn_video_sprite_stats", "video_sprite", ("decoded_pieces", "reused_frames", "overflow_frames", "emitted_pieces"))):
        if symbol in sym:
            if getattr(sym, "sizes", {}).get(symbol) != 4*len(fields):
                raise ValueError("Unknown " + key + " counter extent in ELF")
            result[key] = {name: at(sym[symbol] + 4*i) for i, name in enumerate(fields)}
    if "sound" in result and result["sound"]["magic"] == 0x434e4153:
        sound = result["sound"]
        recent = sym["cn_sound_stats"] + 4*len(SOUND_FIELDS)
        count = min(32, sound["recent_count"])
        sound["recent_commands"] = [at(recent + 4*((sound["recent_count"]-count+i)&31))
                                    for i in range(count)]
        counts = recent + 32*4
        sound["command_counts"] = {f"{i:02x}": at(counts + 4*i)
                                    for i in range(256) if at(counts + 4*i)}
    if "cn_fx_cache_stats" in sym:
        if getattr(sym, "sizes", {}).get("cn_fx_cache_stats") != 4*len(FX_CACHE_FIELDS):
            raise ValueError("Unknown FX cache diagnostic extent in ELF")
        cache_base = sym["cn_fx_cache_stats"]
        magic, version = at(cache_base), at(cache_base + 4)
        if magic != 0x43465843 or version != 1:
            raise ValueError("Unknown FX cache diagnostic magic or version")
        cache = {"magic": magic, "version": version}
        cache.update({name: at(cache_base + 4*i)
                      for i, name in enumerate(FX_CACHE_FIELDS[2:], 2)})
        result["fx_cache"] = cache
    if "cn_audio_timing" in sym:
        result["audio_timing"] = {"last_ms": at(sym["cn_audio_timing"]),
                                  "total_ms": at(sym["cn_audio_timing"]+4)}
    if "cn_memory_stats" in sym:
        result["memory"] = {name: at(sym["cn_memory_stats"]+4*i) for i,name in
                            enumerate(("usage_percent", "fragments", "samples"))}
    if "cn_asset_missing_ids" in sym:
        offset = sym["cn_asset_missing_ids"] - 0x06000000
        if not 0 <= offset <= len(raw) - 4096:
            raise ValueError("Missing-ID record outside high RAM")
        missing = raw[offset:offset + 4096]
        result["missing_asset_ids"] = {
            name: [code for code in range(count)
                   if missing[start + (code >> 3)] & (1 << (code & 7))]
            for name, start, count in (("chars", 0, 4096), ("tiles1", 512, 4096),
                                       ("tiles2", 1024, 8192), ("sprites", 2048, 16384))}
    vdp = sections.get("VDP2", {})
    if all(name in vdp for name in ("HRes", "VRes", "InterlaceMode", "Clock28M")):
        hardware = {name: int.from_bytes(vdp[name], "little")
                    for name in ("HRes", "VRes", "InterlaceMode", "Clock28M")}
        hardware["active_width"] = (320, 352, 640, 704)[hardware["HRes"] & 3]
        hardware["active_height"] = (224, 240, 256, None)[hardware["VRes"] & 3]
        result["hardware_video"] = hardware
    if include_board:
        offset = sym["board"] - 0x06000000
        def words(count):
            nonlocal offset
            out = list(struct.unpack_from(">" + "H" * count, raw, offset))
            offset += 2*count
            return out
        result["board"] = {
            "ctrl": [words(8) for _ in range(2)],
            "map": [words(2048) for _ in range(4)],
            "row": [words(1024) for _ in range(4)],
            "pal": words(4096), "ram": words(8192),
            "sprites": words(1024), "display": words(1024),
            "pad": words(1)[0], "dip": words(1)[0], "system": words(1)[0],
            "ticks": at(sym["board"] + 53288), "dmas": at(sym["board"] + 53292),
            "environment": "native Saturn emulation; read-only F5 inspection"}
    return result
