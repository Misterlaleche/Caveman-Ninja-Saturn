#!/usr/bin/env python3
"""Wrap the fixed-input native runner with an explicit original scene10 load.

Use --prepare-only to inspect the generated main and provenance without
building or starting Mednafen. The ordinary 42k route is separate evidence.
"""
import argparse
import csv
import difflib
import hashlib
import importlib.util
import json
from pathlib import Path
import re
import sys

HERE = Path(__file__).resolve().parent
PROBE = [0x16b0, 505, 3, 2]
NATIVE_NAMES = ("sprite_clear", "strided_clear", "object_sort", "stage_fill",
                "stage_copy", "sprite_pack", "sprite_pack_flip")
ROM_SHA = "b5653f72c96fab80e44f6b2c12eb93bed63b9a1386c32a4f7d732fbbaac578a1"
GRAPH_SHA = "81c833df8f0e0092b48fa8384a83ed05b12cf39c1a1652d1726b958eb9b214cf"


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    loaded = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(loaded)
    return loaded


def save(path, data):
    path.write_text(json.dumps(data, indent=2) + "\n")


def compiled_guest_file(name):
    return (name in ("board.c", "board.h", "deco104_table.inc")
            or name.startswith("native_") and name.endswith(".inc")
            or name.startswith("core/") and Path(name).suffix in (".c", ".h"))


def validate_host(source, assets, events):
    """Reject stale checkpoints before preparing a diagnostic executable."""
    path = HERE / "scene10_host.json"
    host = json.loads(path.read_text())
    if not host.get("equal") or host["probe_expected"] != PROBE:
        raise ValueError("Require the independently matching scene10 host probe")
    if host["streams"]["r05_generic"] != host["streams"]["r06_native"]:
        raise ValueError("Independent scene10 streams differ")
    if host["rom_sha256"] != ROM_SHA or sha(source / "data/regions/maincpu.bin") != ROM_SHA:
        raise ValueError("Original program identity changed")
    if sha(assets) != GRAPH_SHA:
        raise ValueError("Require the original complete GRAPH.BIN")
    if sha(HERE / "scene10_hook.inc") != host["hook_sha256"]:
        raise ValueError("Hook changed after the host checkpoint run")
    if sha(HERE / "scene10_host.py") != host["host_script_sha256"]:
        raise ValueError("Host driver changed after checkpoint generation")
    if sha(events) != host["events_sha256"]:
        raise ValueError("Require the independent scene10 checkpoint file")
    text = (source / "tools/host_runner.c").read_text()
    for field, pattern in (
            ("digest", r"^static unsigned digest\(void\)\n\{.*?^\}"),
            ("inputs", r"^static void inputs\([^\n]+\)\n\{.*?^\}")):
        match = re.search(pattern, text, re.M | re.S)
        if match is None or hashlib.sha256(match.group().encode()).hexdigest() != host["extracted_" + field + "_sha256"]:
            raise ValueError("Benchmark " + field + " differs from the host reference")
    expected = {name: digest for name, digest in host["sources"]["r06_native"].items()
                if compiled_guest_file(name)}
    actual = {str(p.relative_to(source / "src")): sha(p)
              for p in sorted((source / "src").rglob("*"))
              if p.is_file() and compiled_guest_file(str(p.relative_to(source / "src")))}
    if actual != expected:
        raise ValueError("Guest execution sources changed; regenerate scene10_host.py checkpoints")
    with events.open() as stream:
        checkpoints = list(csv.DictReader(stream))
    if [int(row["frame"]) for row in checkpoints] != [600, 1200]:
        raise ValueError("Require exactly the tick600 and tick1200 host checkpoints")
    return {"host_report": str(path), "host_report_sha256": sha(path),
            "host_events": str(events), "host_events_sha256": sha(events),
            "independent_stream": host["streams"]["r05_generic"],
            "guest_source_sha256": actual, "checkpoints": checkpoints}


def add_scene(source, out, tree, binding):
    main = tree / "src/main.c"
    text = main.read_text()
    frame = "static void frame(void)\n"
    step = "        cn_benchmark_inputs(board.ticks, 1, &pad, &system);\n"
    if text.count(frame) != 1 or text.count(step) != 1:
        raise ValueError("Generated fixed-input main anchors changed")
    hook = HERE / "scene10_hook.inc"
    text = text.replace(frame, hook.read_text() + "\n" + frame, 1)
    text = text.replace(step, step + "        cn_stage10_arm();\n", 1)
    main.write_text(text)
    original = (source / "src/main.c").read_text()
    (out / "source_main.diff").write_text("".join(difflib.unified_diff(
        original.splitlines(True), text.splitlines(True),
        fromfile="retail/src/main.c", tofile="diagnostic/src/main.c")))
    path = out / "diagnostic_provenance.json"
    data = json.loads(path.read_text())
    data.update(generated_main_sha256=sha(main), emulated_memory_writes=True,
                scene_hook_sha256=sha(hook), diagnostic_wrapper_sha256=sha(__file__),
                host_reference=binding,
                selector_intervention={"original_pc": "0x0016b0", "armed_tick": 500,
                                       "expected_instruction_tick": 505,
                                       "writes": [{"address": "0x1bc000", "bits": 16, "value": 16},
                                                  {"address": "0x1bc006", "bits": 16, "value": 3}],
                                       "round_rom_word": "0x033c56",
                                       "completion_condition_skipped": False},
                probe_words=["pc", "instruction_tick", "round", "write_count"],
                expected_probe=PROBE, native_counter_extent_bytes=28,
                scope="Explicit scene10 ordinary-loader initialization; not natural traversal, a saved state or a retail build.")
    save(path, data)
    return tree


def main():
    parser = argparse.ArgumentParser(description=__doc__, add_help=False)
    parser.add_argument("--source", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--stream-assets", required=True, type=Path)
    parser.add_argument("--host-events", type=Path, default=HERE / "scene10_events.csv")
    parser.add_argument("--prepare-only", action="store_true")
    args, extra = parser.parse_known_args()
    source, out = args.source.resolve(), args.output.resolve()
    assets, events = args.stream_assets.resolve(), args.host_events.resolve()
    binding = validate_host(source, assets, events)
    bench = module("scene10_fixed_input", source / "tools/benchmark/fixed_input.py")
    original_prepare = bench.prepare

    def prepare(source, out, assets, graphics_mode):
        return add_scene(source, out, original_prepare(source, out, assets, graphics_mode), binding)

    if args.prepare_only:
        if extra:
            raise ValueError("--prepare-only does not consume native build/run options")
        original_main = sha(source / "src/main.c")
        out.mkdir(parents=True, exist_ok=False)
        prepare(source, out, assets, "stream")
        if sha(source / "src/main.c") != original_main:
            raise ValueError("Retail main changed while preparing the diagnostic copy")
        print(out / "generated_source/src/main.c")
        return 0
    bench.prepare = prepare
    sys.argv = [str(source / "tools/benchmark/fixed_input.py"), "--source", str(source),
                "--output", str(out), "--stream-assets", str(assets),
                "--host-events", str(events), "--build-arg=--native-blocks",
                "--build-arg=--slice-exec", *extra]
    status = bench.main()
    if status:
        return status
    report = json.loads((out / "benchmark_report.json").read_text())
    native = json.loads((out / "native_run/report.json").read_text())
    receipt = json.loads((out / "build/build_receipt.json").read_text())
    elf = out / "build" / ("CNINJA_" + receipt["revision"] + ".elf")
    reader = module("scene10_native_state", source / "tools/native_state.py")
    symbols = reader.symbols(elf)
    memory = reader.high_memory(native["latest"]["file"])

    def words(name, count):
        if symbols.sizes.get(name) != count * 4:
            raise ValueError("Unexpected ELF extent for " + name)
        start = symbols[name] - 0x06000000
        if not 0 <= start <= len(memory) - count * 4:
            raise ValueError("Symbol outside Saturn high RAM: " + name)
        return [int.from_bytes(memory[i:i+4], "big") for i in range(start, start+count*4, 4)]

    probe = words("cn_stage10_probe", 4)
    counts = words("board_native_iterations", 7)
    before = words("cn_stage10_before_native", 7)
    delta = [end - start for end, start in zip(counts, before)]
    checks = {"benchmark_and_host_checkpoints": report["passed"],
              "exact_probe_pc_tick_round_writes": probe == PROBE,
              "native_counters_monotonic_since_scene_hook": all(value >= 0 for value in delta),
              "normal_packets_after_scene_hook": delta[5] > 0,
              "flipped_packets_after_scene_hook": delta[6] > 0,
              "stage_copy_after_scene_hook": delta[4] > 0}
    save(out / "scene10_acceptance.json", {
        "passed": all(checks.values()), "checks": checks, "probe": probe,
        "native_counter_extent_bytes": 28,
        "native_fused_iterations": dict(zip(NATIVE_NAMES, counts)),
        "native_before_scene_hook": dict(zip(NATIVE_NAMES, before)),
        "native_since_scene_hook": dict(zip(NATIVE_NAMES, delta)),
        "checkpoint_hashes": [row["state_fnv32_hex"] for row in report["checkpoints"]],
        "host_reference": binding,
        "exact_elf_sha256": sha(elf),
        "final_state_sha256": sha(native["latest"]["file"]),
        "diagnostic_provenance_sha256": sha(out / "diagnostic_provenance.json"),
        "scope": "Diagnostic selector0x10, exactly two device writes at original PC0x16b0/tick505, original 68000 continues. No ending override or natural stage-clear claim."})
    return 0 if all(checks.values()) else 1


if __name__ == "__main__":
    raise SystemExit(main())
