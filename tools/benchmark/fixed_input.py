#!/usr/bin/env python3
"""Build and measure an isolated, DIAGNOSTIC-ONLY play-v1 Saturn image.

Only main.c is copied and changed. Other source/data files are read-only links
to --source. Retail source, ROM bytes, and emulator memory are never patched.
"""
from __future__ import annotations

import argparse
import contextlib
import csv
import difflib
import hashlib
import importlib.util
import json
from pathlib import Path
import re
import struct
import subprocess
import sys

FIELDS = "valid tick logic_total_ms video_total_ms elapsed_ms state_fnv32 pc cycles_remaining pad system capture_cost_ms".split()
MAGIC = 0x434E4231
DEFAULT_CHECKPOINTS = (600, 1200)
MAX_CHECKPOINTS = 16


def parse_checkpoints(value):
    """Reject unsafe or ambiguous tick selections before creating any output."""
    parts = value.split(",")
    if not 2 <= len(parts) <= MAX_CHECKPOINTS:
        raise argparse.ArgumentTypeError(f"checkpoints require 2 to {MAX_CHECKPOINTS} comma-separated ticks")
    if any(re.fullmatch(r"[0-9]+", part.strip()) is None for part in parts):
        raise argparse.ArgumentTypeError("checkpoints must be positive decimal integers")
    ticks = tuple(int(part) for part in parts)
    if any(not 1 <= tick <= 0xFFFFFFFE for tick in ticks):
        raise argparse.ArgumentTypeError("checkpoint ticks must be from 1 through 4294967294")
    if any(first >= last for first, last in zip(ticks, ticks[1:])):
        raise argparse.ArgumentTypeError("checkpoint ticks must be strictly increasing and unique")
    return ticks


def read_records(memory, address, checkpoints, extent):
    """Read only the selected record array, with its exact ELF size checked."""
    record_bytes = len(FIELDS) * 4
    expected_extent = len(checkpoints) * record_bytes
    if extent != expected_extent:
        raise ValueError("Benchmark checkpoint array extent differs from requested checkpoints")
    if address < 0 or address + expected_extent > len(memory):
        raise ValueError("Benchmark checkpoint array outside high RAM")
    records = []
    for slot in range(len(checkpoints)):
        values = struct.unpack_from(">" + "I" * len(FIELDS), memory, address + slot * record_bytes)
        record = dict(zip(FIELDS, values))
        record["state_fnv32_hex"] = f"{record['state_fnv32']:08x}"
        records.append(record)
    return records


def analyze_records(records, checkpoints, expected=None):
    """Compute consecutive windows and their overall span from completed ticks."""
    checkpoints = parse_checkpoints(",".join(str(tick) for tick in checkpoints))
    exact = len(records) == len(checkpoints) and all(
        r["valid"] == MAGIC and r["tick"] == tick for r, tick in zip(records, checkpoints))
    checks = {"exact_checkpoints_published": exact}
    digest_checks = []
    if expected is not None:
        digest_checks = [{"tick": tick, "expected": expected.get(tick),
                          "actual": records[i]["state_fnv32_hex"] if i < len(records) else None,
                          "matches": i < len(records) and records[i]["valid"] == MAGIC
                          and records[i]["tick"] == tick
                          and expected.get(tick) == records[i]["state_fnv32_hex"]}
                         for i, tick in enumerate(checkpoints)]
        checks["matches_host_play_v1_digests"] = exact and all(c["matches"] for c in digest_checks)
    result = {"checks": checks, "checkpoint_digest_checks": digest_checks,
              "performance": None, "windows": []}
    if not exact:
        return result

    def window(selected):
        first, last = selected[0], selected[-1]
        updates = last["tick"] - first["tick"]
        elapsed = last["elapsed_ms"] - first["elapsed_ms"]
        logic = last["logic_total_ms"] - first["logic_total_ms"]
        video = last["video_total_ms"] - first["video_total_ms"]
        return {"first_tick": first["tick"], "last_tick": last["tick"], "updates": updates,
                "logic_ms": logic, "video_ms": video, "elapsed_ms": elapsed,
                "mean_logic_ms_per_update": logic / updates,
                "mean_video_ms_per_update": video / updates,
                "updates_per_emulated_second": updates * 1000 / elapsed if elapsed > 0 else None,
                # The last record takes its elapsed snapshot before its own capture.
                "capture_overhead_ms_in_elapsed": sum(r["capture_cost_ms"] for r in selected[:-1])}

    result["windows"] = [window(records[i:i + 2]) for i in range(len(records) - 1)]
    result["performance"] = window(records)
    if checkpoints == DEFAULT_CHECKPOINTS:
        result["performance"]["checkpoint_600_digest_overhead_ms_in_elapsed"] = records[0]["capture_cost_ms"]
    checks["positive_window_elapsed_ms"] = all(w["elapsed_ms"] > 0 for w in result["windows"])
    checks["nondecreasing_timing_counters"] = all(
        w["logic_ms"] >= 0 and w["video_ms"] >= 0 for w in result["windows"])
    return result


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def write(path, value):
    path.write_text(json.dumps(value, indent=2, sort_keys=True) + "\n")


def load_module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def source_hashes(source):
    result = {str(p.relative_to(source)): sha(p)
            for name in ("src", "tools") for p in sorted((source / name).rglob("*"))
            if p.is_file() and p.suffix in (".c", ".h", ".inc", ".py")}
    for name in ("data/audio/catalog.inc", "data/audio/manifest.json"):
        if (source / name).is_file():
            result[name] = sha(source / name)
    return result


def prepare(source, out, assets, graphics_mode="selected_bank", checkpoints=DEFAULT_CHECKPOINTS):
    checkpoints = parse_checkpoints(",".join(str(tick) for tick in checkpoints))
    original = (source / "src/main.c").read_text()
    host = (source / "tools/host_runner.c").read_text()
    digest = re.search(r"^static unsigned digest\(void\)\n\{.*?^\}", host, re.M | re.S)
    inputs = re.search(r"^static void inputs\([^\n]+\)\n\{.*?^\}", host, re.M | re.S)
    if digest is None or inputs is None:
        raise ValueError("Expected host_runner digest and play-v1 input functions")
    helpers = (digest.group().replace("digest(void)", "cn_benchmark_digest(void)", 1)
               + "\n" + inputs.group().replace("inputs(", "cn_benchmark_inputs(", 1))
    selection = "\n".join(f"    {'if' if slot == 0 else 'else if'} (board.ticks == {tick}u) slot = {slot};"
                          for slot, tick in enumerate(checkpoints))
    declarations = """
/* DIAGNOSTIC ONLY: immutable completed-tick timing and state checkpoints. */
typedef struct {
    uint32_t valid, tick, logic_total_ms, video_total_ms, elapsed_ms;
    uint32_t state_fnv32, pc, cycles_remaining, pad, system, capture_cost_ms;
} CnBenchmarkRecord;
""" + f"volatile CnBenchmarkRecord cn_benchmark_records[{len(checkpoints)}];\n" + helpers + """
static void cn_benchmark_capture(void)
{
    unsigned slot;
""" + selection + """
    else return;
    volatile CnBenchmarkRecord *record = &cn_benchmark_records[slot];
    if (record->valid) return;
    uint32_t before = jo_get_ticks();
    record->tick = board.ticks;
    record->logic_total_ms = cn_stats.logic_total_ms;
    record->video_total_ms = cn_stats.video_total_ms;
    record->elapsed_ms = cn_stats.elapsed_ms;
    record->pc = cpu.pc;
    record->cycles_remaining = (uint32_t)cpu.cycles_remaining;
    record->pad = board.pad;
    record->system = board.system;
    record->state_fnv32 = cn_benchmark_digest();
    record->capture_cost_ms = jo_get_ticks() - before;
    /* Publish last. Native F5 can interrupt anywhere; readers require magic. */
    record->valid = 0x434e4231u;
}
"""
    insertion = "static void frame(void)\n"
    step = "        uint32_t before = jo_get_ticks();\n        board_step(pad, system);"
    completed = "    cn_stats.missed_slots = cadence.missed;\n"
    for anchor in (insertion, step, completed):
        if original.count(anchor) != 1:
            raise ValueError("main.c benchmark anchor missing or ambiguous: " + anchor)
    modified = original.replace(insertion, declarations + "\n" + insertion, 1)
    modified = modified.replace(step,
        "        /* DIAGNOSTIC ONLY: the host play-v1 schedule, indexed by completed ticks. */\n"
        "        cn_benchmark_inputs(board.ticks, 1, &pad, &system);\n" + step, 1)
    modified = modified.replace(completed, completed + "    cn_benchmark_capture();\n", 1)
    tree = out / "generated_source"
    (tree / "src").mkdir(parents=True)
    for p in sorted((source / "src").rglob("*")):
        target = tree / p.relative_to(source)
        if p.is_dir():
            target.mkdir(exist_ok=True)
        elif p.relative_to(source).as_posix() != "src/main.c":
            target.symlink_to(p)
    (tree / "src/main.c").write_text(modified)
    for name in ("data", "tools"):
        (tree / name).symlink_to(source / name, target_is_directory=True)
    (out / "source_main.diff").write_text("".join(difflib.unified_diff(
        original.splitlines(keepends=True), modified.splitlines(keepends=True),
        fromfile="retail/src/main.c", tofile="diagnostic/src/main.c")))
    write(out / "diagnostic_provenance.json", {
        "diagnostic_only": True, "source": str(source), "generated_source": str(tree),
        "copied_and_modified_files": ["src/main.c"], "other_source_files": "read-only links",
        "rom_patches": False, "emulated_memory_writes": False, "state_loads": False,
        "input_schedule": "host_runner play-v1", "state_digest": "fnv1a32-cpu-board-devices-v2",
        "original_main_sha256": sha(source / "src/main.c"),
        "generated_main_sha256": sha(tree / "src/main.c"),
        "extracted_inputs_sha256": hashlib.sha256(inputs.group().encode()).hexdigest(),
        "extracted_digest_sha256": hashlib.sha256(digest.group().encode()).hexdigest(),
        "rom_sha256": sha(source / "data/regions/maincpu.bin"),
        "assets_path": str(assets), "assets_sha256": sha(assets),
        "graphics_mode": graphics_mode,
        "checkpoints": checkpoints,
        "benchmark_script_sha256": sha(__file__),
    })
    return tree


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--sdk", type=Path, required=True)
    parser.add_argument("--sdk-zip", type=Path, required=True)
    parser.add_argument("--iso-tool", type=Path, required=True)
    parser.add_argument("--runtime", type=Path, required=True)
    parser.add_argument("--bios", type=Path, required=True)
    parser.add_argument("--host-events", type=Path, help="Independent play-v1 events.csv for checkpoint digest checks")
    parser.add_argument("--checkpoints", type=parse_checkpoints, default=DEFAULT_CHECKPOINTS,
                        help="2 to 16 increasing completed ticks, comma-separated (default: 600,1200)")
    graphics = parser.add_mutually_exclusive_group()
    graphics.add_argument("--assets", type=Path, help="Use this identical bank in both sides of an A/B comparison")
    graphics.add_argument("--stream-assets", type=Path, help="Measure the complete streaming renderer")
    parser.add_argument("--audio-dir", type=Path, help="Enable original music/FX and require clean native audio counters")
    parser.add_argument("--record-audio", action="store_true", help="Also retain the native output WAV")
    parser.add_argument("--seconds", type=float, default=360)
    parser.add_argument("--fast-forward", type=float, default=8)
    parser.add_argument("--build-arg", action="append", default=[], help="Extra build argument; use --build-arg=--flag")
    args = parser.parse_args()
    source, out = args.source.resolve(), args.output.resolve()
    assets = (args.stream_assets or args.assets or source / "data/ASSET.BIN").resolve()
    graphics_mode = "stream" if args.stream_assets else "selected_bank"
    out.mkdir(parents=True, exist_ok=False)
    before_hashes = source_hashes(source)
    write(out / "source_sha256.json", before_hashes)
    tree = prepare(source, out, assets, graphics_mode, args.checkpoints)
    sys.path.insert(0, str(source / "tools"))
    builder = load_module("benchmark_build", source / "tools/build_saturn.py")
    builder.ROOT = tree
    build = out / "build"
    build_args = ["build_saturn.py", "--sdk", str(args.sdk.resolve()),
        "--sdk-zip", str(args.sdk_zip.resolve()),
        "--stream-assets" if args.stream_assets else "--assets", str(assets),
        "--program", str(source / "data/regions/maincpu.bin"), "--output", str(build),
        "--fast-polls", "--disc", "--iso-tool", str(args.iso_tool.resolve()), *args.build_arg]
    if args.audio_dir:
        build_args += ["--audio-dir", str(args.audio_dir.resolve())]
    write(out / "build_invocation.json", {"module": str(source / "tools/build_saturn.py"),
        "ROOT_override": str(tree), "argv": build_args})
    sys.argv = build_args
    with (out / "build_driver.log").open("w") as log:
        with contextlib.redirect_stdout(log), contextlib.redirect_stderr(log):
            result = builder.main()
    if result:
        print((out / "build_driver.log").read_text())
        return result
    print("DIAGNOSTIC build complete: " + str(build), flush=True)
    receipt = json.loads((build / "build_receipt.json").read_text())
    stem = "CNINJA_" + receipt.get("revision", "R01")
    cue, elf, raw = (build / (stem + suffix) for suffix in (".cue", ".elf", ".raw"))
    for artifact in (cue, elf, raw):
        if not artifact.is_file():
            raise FileNotFoundError("Completed build is missing " + str(artifact))
    command = [sys.executable, str(source / "tools/run_mednafen.py"),
        "--runtime", str(args.runtime.resolve()), "--bios", str(args.bios.resolve()),
        "--cue", str(cue), "--elf", str(elf),
        "--output", str(out / "native_run"), "--seconds", str(args.seconds),
        "--fast-forward", str(args.fast_forward), "--stop-tick", str(args.checkpoints[-1] + 1),
        "--retain-every", "10", "--require-clean-video"]
    if args.audio_dir:
        command += ["--require-clean-audio"]
        if receipt.get("revision") == "R06":
            command += ["--require-fx-cache"]
    if args.record_audio:
        command += ["--record-audio"]
    write(out / "native_command.json", {"command": command, "game_key_injection": False,
        "stop_reason": f"Tick {args.checkpoints[-1] + 1} ensures the exact tick-{args.checkpoints[-1]} record is fully published"})
    with (out / "native_driver.log").open("w") as log:
        proc = subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        for line in proc.stdout:
            log.write(line)
            log.flush()
            print(line, end="", flush=True)
        run_status = proc.wait()
    native_report_path = out / "native_run/report.json"
    if not native_report_path.is_file():
        raise RuntimeError("Native runner did not produce its report; see native_driver.log")
    native_report = json.loads(native_report_path.read_text())
    reader = load_module("benchmark_state", source / "tools/native_state.py")
    symbols = reader.symbols(elf)
    memory = reader.high_memory(native_report["latest"]["file"])
    address = symbols["cn_benchmark_records"] - 0x06000000
    records = read_records(memory, address, args.checkpoints,
                           symbols.sizes.get("cn_benchmark_records"))
    checks = {"native_acceptance": run_status == 0 and native_report["acceptance"]["passed"],
        "source_unchanged": before_hashes == source_hashes(source)}
    expected = {}
    if args.host_events:
        with args.host_events.open() as stream:
            expected = {int(row["frame"]): row["state_fnv32"] for row in csv.DictReader(stream)
                        if int(row["frame"]) in args.checkpoints}
    analysis = analyze_records(records, args.checkpoints, expected if args.host_events else None)
    checks.update(analysis["checks"])
    report = {"diagnostic_only": True, "passed": all(checks.values()), "checks": checks,
        "input_schedule": "host_runner play-v1", "state_digest": "fnv1a32-cpu-board-devices-v2",
        "checkpoints": records, "expected_host_digests": expected,
        "performance": analysis["performance"], "windows": analysis["windows"],
        "requested_checkpoints": args.checkpoints,
        "checkpoint_digest_checks": analysis["checkpoint_digest_checks"],
        "timing_note": "Logic/video cumulative deltas exclude direct diagnostic checksum work but include interrupt preemption. Elapsed deltas include the separately reported capture costs at the first and intermediate checkpoints, excluding the last endpoint. All times use the emulated Saturn clock, never host throughput.",
        "benchmark_script": {"path": str(Path(__file__).resolve()), "sha256": sha(__file__)},
        "native_report": "native_run/report.json", "exact_elf_sha256": sha(elf),
        "exact_raw_sha256": sha(raw), "artifact_stem": stem,
        "assets_sha256": sha(assets),
        "graphics_mode": graphics_mode, "audio_enabled": args.audio_dir is not None,
        "final_state_sha256": sha(native_report["latest"]["file"])}
    if args.host_events:
        report["host_events_source"] = {"path": str(args.host_events.resolve()), "sha256": sha(args.host_events)}
    write(out / "benchmark_report.json", report)
    print(json.dumps(report, indent=2), flush=True)
    return 0 if report["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
