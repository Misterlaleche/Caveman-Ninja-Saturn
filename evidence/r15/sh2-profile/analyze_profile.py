#!/usr/bin/env python3
"""Read exact native F5 states and corresponding ELF; never changes them."""
from collections import defaultdict
import hashlib
import importlib.util
import json
from pathlib import Path
import re
import struct
import subprocess

BASE = Path(__file__).resolve().parent
WORK = BASE.parent.parent
spec = importlib.util.spec_from_file_location("profile_state", BASE / "source_snapshot/tools/native_state.py")
state = importlib.util.module_from_spec(spec)
spec.loader.exec_module(state)
BINS = 20480
BIN_BYTES = 16
CODE_START = 0x06004000
RECORD_FIELDS = "magic first_tick last_tick phase guard_errors address bytes start_cost_ms stop_cost_ms".split()


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def sections(elf):
    data = elf.read_bytes()
    shoff = struct.unpack_from(">I", data, 32)[0]
    size, count, string_index = struct.unpack_from(">3H", data, 46)
    tables = [struct.unpack_from(">10I", data, shoff + size * i) for i in range(count)]
    strings = data[tables[string_index][4]:tables[string_index][4] + tables[string_index][5]]
    result = {}
    for row in tables:
        name = strings[row[0]:].split(b"\0")[0].decode()
        result[name] = {"address": row[3], "bytes": row[5], "file_offset": row[4],
                        "kind": row[1], "data": data[row[4]:row[4] + row[5]] if row[1] != 8 else b""}
    return result


def functions(elf):
    lines = subprocess.check_output(["nm", "-S", "-n", str(elf)], text=True)
    result = []
    for line in lines.splitlines():
        match = re.fullmatch(r"([0-9a-fA-F]+) ([0-9a-fA-F]+) ([tT]) (\S+)", line)
        if match:
            address, size = int(match[1], 16), int(match[2], 16)
            if size:
                result.append({"address": address, "end": address + size, "name": match[4]})
    return result


def read_run(name):
    folder = BASE / name
    native = json.loads((folder / "native_run/report.json").read_text())
    benchmark = json.loads((folder / "benchmark_report.json").read_text())
    elf = folder / "build/CNINJA_R14.elf"
    symbols = state.symbols(elf)
    raw = state.high_memory(native["latest"]["file"])
    mode = struct.unpack_from(">I", raw, symbols["cn_sh2_profile_mode"] - 0x06000000)[0]
    expected_mode = 1 if name == "sample" else 2
    if mode != expected_mode:
        raise ValueError("Wrong diagnostic mode in native state")
    buffers_base = symbols["cn_sh2_profile_buffers"]
    if symbols.sizes["cn_sh2_profile_buffers"] != 3 * (BINS * 4 + 32):
        raise ValueError("Unexpected reserved buffer extent")
    records_base = symbols["cn_sh2_profile_records"] - 0x06000000
    ticks = [300, 360, 600, 1200]
    records, histograms = [], []
    for slot in range(3):
        record = dict(zip(RECORD_FIELDS, struct.unpack_from(">9I", raw, records_base + slot * 36)))
        address = buffers_base + slot * (BINS * 4 + 32) + 16
        if (record["magic"] != 0x434e5032 or record["phase"] != 2 or record["guard_errors"] != 0
                or record["first_tick"] != ticks[slot] or record["last_tick"] != ticks[slot + 1]
                or record["address"] != address or record["bytes"] != BINS * 4):
            raise ValueError("Profile window not completed safely: " + repr(record))
        offset = address - 0x06000000
        head = struct.unpack_from(">4I", raw, offset - 16)
        tail = struct.unpack_from(">4I", raw, offset + BINS * 4)
        if head != (0x434e5030,) * 4 or tail != (0x434e5031,) * 4:
            raise ValueError("Profile buffer guard damaged")
        histogram = struct.unpack_from(">" + "I" * BINS, raw, offset)
        if (sum(histogram) > 0) != (expected_mode == 1):
            raise ValueError("Unexpected histogram activity")
        records.append(record)
        histograms.append(histogram)
    zone_count = struct.unpack_from(">I", raw, symbols["__jo_memory_zone_index"] - 0x06000000)[0]
    zones_base = symbols["memory_zones"] - 0x06000000
    zones = []
    for index in range(zone_count):
        begin, high, end, first_free = struct.unpack_from(">4I", raw, zones_base + index * 16)
        if max(begin, buffers_base) < min(end, buffers_base + 3 * (BINS * 4 + 32)):
            raise ValueError("Histogram overlaps an allocator zone")
        zones.append({"begin": hex(begin), "high": hex(high), "end": hex(end),
                      "unallocated_tail_bytes": end - high})
    if not benchmark["passed"] or not native["acceptance"]["passed"]:
        raise ValueError("Native benchmark acceptance failed")
    result = {"mode": name, "benchmark_passed": benchmark["passed"],
              "checkpoint_digest_checks": benchmark["checkpoint_digest_checks"],
              "windows": benchmark["windows"], "records": records,
              "heap_zones": zones, "memory": native["latest"]["memory"],
              "disc_memory": native["latest"]["disc_memory"],
              "exact_elf_sha256": sha(elf),
              "exact_disc_sha256": sha(folder / "build/CNINJA_R14.bin"),
              "exact_raw_sha256": sha(folder / "build/CNINJA_R14.raw"),
              "exact_state_sha256": sha(native["latest"]["file"]),
              "generated_main_sha256": sha(folder / "generated_source/src/main.c"),
              "build_receipt": str(folder / "build/build_receipt.json"),
              "native_state": native["latest"]["file"],
              "layout": json.loads((folder / "profile_layout.json").read_text())}
    registers = state.state_fields(native["latest"]["file"])["SH2-M"]
    result["final_master_registers_hex"] = {
        key: registers[key].hex() for key in ("CCR", "FRT.TIER", "FRT.TCR", "VCRC", "IPRB")}
    if (registers["CCR"] != b"\x01" or registers["FRT.TIER"][0] & 8
            or (expected_mode == 1 and registers["FRT.TIER"] != b"\x01")):
        raise ValueError("Unexpected cache configuration or sampler not stopped")
    return result, histograms, elf


def resolve_lines(elf, addresses):
    # Each bin spans 16 bytes. The midpoint location is descriptive, not an exact PC.
    command = ["addr2line", "-e", str(elf), "-a", "-f", "-i", "-C"]
    result = subprocess.run(command, input="".join(f"{a:x}\n" for a in addresses),
                            text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True)
    current, pending = None, []
    mapping = {}
    for line in result.stdout.splitlines():
        if line.startswith("0x"):
            if current is not None:
                mapping[current] = [{"function": pending[i], "location": pending[i + 1]}
                                    for i in range(0, len(pending), 2)]
            current, pending = int(line, 16), []
        else:
            pending.append(line)
    if current is not None:
        mapping[current] = [{"function": pending[i], "location": pending[i + 1]}
                            for i in range(0, len(pending), 2)]
    return mapping


def summarize_histograms(histograms, elf, debug_elf):
    symbols = functions(elf)
    positions = [CODE_START + i * BIN_BYTES + 8 for i in range(BINS - 1)
                 if any(hist[i] for hist in histograms)]
    debug = resolve_lines(debug_elf, positions)
    summaries = []
    for histogram in histograms:
        total = sum(histogram)
        by_function = defaultdict(int)
        by_source = defaultdict(int)
        by_innermost = defaultdict(int)
        bins = []
        for index, count in enumerate(histogram):
            if not count:
                continue
            begin = CODE_START + index * BIN_BYTES
            if index == BINS - 1:
                name = "[outside covered code]"
            else:
                matches = [s for s in symbols if s["address"] <= begin and begin + BIN_BYTES <= s["end"]]
                name = matches[0]["name"] if len(matches) == 1 else "[function boundary or uncovered bin]"
            by_function[name] += count
            stack = debug.get(begin + 8, [])
            innermost = stack[0] if stack else {"function": "??", "location": "??"}
            location = re.sub(r":\d+(?: .*?)?$", "", innermost["location"])
            by_source[location] += count
            by_innermost[innermost["function"]] += count
            bins.append({"start": hex(begin), "end_exclusive": hex(begin + BIN_BYTES),
                         "samples": count, "percent_of_samples": count * 100 / total,
                         "exact_containing_symbol": name, "midpoint_debug_stack": stack})

        def rank(values):
            return [{"name": name, "samples": count, "percent_of_samples": count * 100 / total}
                    for name, count in sorted(values.items(), key=lambda item: (-item[1], item[0]))]

        groups = defaultdict(int)
        members = defaultdict(list)
        for name, count in by_function.items():
            plain = name.lstrip("_").split(".")[0]
            if name.startswith("["):
                group = name
            elif plain.startswith(("m68k_", "update_flags_")) or plain in ("check_interrupts", "alu_base_cycles"):
                group = "MC68000 interpreter and direct helpers"
            elif plain in ("board_fuse_step", "execution_is_unobserved", "native_function_allowed",
                           "native_kernel_allowed", "native_memory_ok"):
                group = "Native dispatch and eligibility guards"
            elif plain.startswith("fuse_native_"):
                group = "Native function family (includes dispatch within these functions)"
            elif plain in ("read_byte", "read_word", "read_long", "write_byte", "write_short",
                           "write_word", "write_long", "protection_read"):
                group = "Board memory bus and protection"
            elif plain in ("jo_smpc_handler", "jo_smpc_parse_port", "jo_core_vblank_out_handler",
                           "jo_profile_sprite_end_handler"):
                group = "Known lower-priority interrupt functions"
            elif plain == "frame":
                group = "Frame function with inlined board/video work"
            elif plain.startswith("jo_cd_") or plain in ("jo_fs_read_sectors", "cn_disc_graphics_read"):
                group = "CD and filesystem functions"
            else:
                group = "Other exactly contained functions"
            groups[group] += count
            members[group].append(name)
        summaries.append({"total_samples": total,
            "outside_code_samples": histogram[-1],
            "exact_symbol_groups": [dict(row, member_symbols=sorted(members[row["name"]]))
                                    for row in rank(groups)],
            "function_containment": rank(by_function),
            "source_midpoint_estimate": rank(by_source),
            "inlined_function_midpoint_estimate": rank(by_innermost),
            "hottest_bins": sorted(bins, key=lambda row: -row["samples"])[:100]})
    return summaries


def main():
    control, control_histograms, control_elf = read_run("control")
    sample, histograms, sample_elf = read_run("sample")
    cs, ss = sections(control_elf), sections(sample_elf)
    if cs[".text"]["address"] != ss[".text"]["address"] or cs[".text"]["data"] != ss[".text"]["data"]:
        raise ValueError("Sampling/control text differs; cannot claim identical code")
    if control["layout"] != sample["layout"]:
        raise ValueError("Sampling/control memory layouts differ")
    control_raw = (BASE / "control/build/CNINJA_R14.raw").read_bytes()
    sample_raw = (BASE / "sample/build/CNINJA_R14.raw").read_bytes()
    differing = [i for i, (a, b) in enumerate(zip(control_raw, sample_raw)) if a != b]
    if len(control_raw) != len(sample_raw) or len(differing) != 1:
        raise ValueError("More than the diagnostic mode byte differs in raw images")
    debug_elf = BASE / "sample/build/CNINJA_R14_debug.elf"
    debug_raw = BASE / "sample/build/CNINJA_R14_debug.raw"
    if debug_raw.read_bytes() != sample_raw:
        raise ValueError("Debug sidecar is not byte-identical to sampled executable")
    profiles = summarize_histograms(histograms, sample_elf, debug_elf)
    windows = []
    for index, (before, after) in enumerate(zip(control["windows"], sample["windows"])):
        deltas = {key: {"control": before[key], "sample": after[key],
                        "difference": after[key] - before[key],
                        "relative_percent": 100 * (after[key] / before[key] - 1)}
                  for key in ("elapsed_ms", "logic_ms", "video_ms")}
        windows.append({"first_tick": before["first_tick"], "last_tick": before["last_tick"],
                        "counted_samples_per_emulated_second_including_interrupts_and_overhead":
                            profiles[index]["total_samples"] * 1000 / after["elapsed_ms"],
                        "measured_instrumentation_effect": deltas, "profile": profiles[index]})
    setup = json.loads((BASE / "setup_provenance.json").read_text())
    baseline_unchanged = all(sha(WORK / "caveman-r15" / relative) == digest
                             for relative, digest in setup["source_hashes"].items())
    build = json.loads((BASE / "sample/build/build_receipt.json").read_text())
    sdk_unchanged = all(sha(WORK / "host_tools/sdk/joengine-2026.3" / relative) == digest
                       for relative, digest in build["effective_sdk_inputs_sha256"].items())
    if not baseline_unchanged or not sdk_unchanged:
        raise ValueError("Baseline or SDK changed during the diagnostic")
    report = {"diagnostic_only": True, "audio_enabled": False,
        "baseline_source": str(WORK / "caveman-r15"), "source_snapshot": str(BASE / "source_snapshot"),
        "control": control, "sample": sample, "windows": windows,
        "identical_text_sha256": hashlib.sha256(cs[".text"]["data"]).hexdigest(),
        "raw_images_differ_only_at_mode_byte": hex(CODE_START + differing[0]),
        "sample_bin_bytes": BIN_BYTES, "sample_interval_FRT_ticks": 48,
        "sample_interval_CPU_clocks_nominal": 1536,
        "baseline_source_unchanged": baseline_unchanged, "effective_SDK_inputs_unchanged": sdk_unchanged,
        "debug_sidecar": {"elf": str(debug_elf), "sha256": sha(debug_elf),
                          "raw_bytes_identical_to_sampled_image": True,
                          "purpose": "Exact-address inline/source attribution; this ELF was not executed"},
        "limitations": [
            "Master SH-2 PC samples from a native Mednafen cold boot, not a physical Saturn measurement.",
            "No audio in either diagnostic; do not infer full-audio IRQ share or production cadence.",
            "SDK sampling IRQ has the same priority as VBlank and cannot sample inside VBlank.",
            "Histogram shares are among counted PCs, not inclusive function costs or total-system CPU time.",
            "The sampling handler cannot sample itself. Its IRQ, cache and scheduling cost is included in the paired timing effect.",
            "The public sampler changes FRT interrupt configuration as documented in profile.c; final TIER is 0x81 in the never-started control and 0x01 after sampling_stop. OCIAE is clear in both; no dual-CPU support is compiled. The timing effect measures full public-sampler activation, not an isolated count of handler instructions.",
            "Profiler support/counters and reserved buffers exist in both paired builds; timing differences isolate switching sampling on within this pair, with normal timer quantization.",
            "Each counter spans 16 code bytes; exact function totals use only bins fully contained in one ELF symbol. DWARF midpoint estimates can cross line/inlining boundaries.",
            "Timer-driven sampling can have phase bias; no confidence interval is claimed from sample count alone.",
            "Benchmark digest calculation is outside sampled windows. Elapsed timing deltas include the separately recorded checkpoint/start/stop costs.",
        ]}
    (BASE / "profile_report.json").write_text(json.dumps(report, indent=2) + "\n")
    for window in windows:
        print(window["first_tick"], window["last_tick"], json.dumps(window["measured_instrumentation_effect"]))
        print("samples", window["profile"]["total_samples"])
        for row in window["profile"]["function_containment"][:15]:
            print(f"  {row['percent_of_samples']:6.2f}% {row['samples']:9d} {row['name']}")


if __name__ == "__main__":
    main()
