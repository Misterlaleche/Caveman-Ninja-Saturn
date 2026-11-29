#!/usr/bin/env python3
"""Package the R06 disc and prepared reconstruction inputs after checking the evidence."""
import argparse
import csv
import hashlib
import os
import re
import struct
import sys
from pathlib import Path
import subprocess
import tempfile

from benchmark.fixed_input import FIELDS, MAGIC
from build_saturn import SDK_SHA256, application_inputs_sha256, disc_inputs
from package_r05 import (BENCH_CHECKS, DIGESTS, NATIVE_CHECKS, Members, archive, checks,
                         committed, dump, git, info, launch, match, read, regular,
                         require, safe_name)
from native_state import high_memory, inspect, symbols
from reference_video import load_graphics, palette_rgb, render_indices
from run_mednafen import acceptance
from verify_elf import verify_elf

ROOT = Path(__file__).resolve().parents[1]
EVIDENCE = ROOT / "evidence/r06"
NATIVE = Path("/tmp/cninja_r06_native_20261129")
BASE = "031ddb488b03074e54d605021ba081696216123e"
STEM = "CNINJA_R06"
FLAGS = ("native_blocks", "fast_polls", "slice_exec", "stream_assets")
FX_CHECKS = ("fx_cache_versioned_telemetry", "fx_cache_within_main_ram_budget",
             "fx_cache_loaded_without_failures", "fx_copied_pool_has_music_reservation")
NEW_COMMANDS = frozenset(bytes.fromhex("17 21 22 23 27 2A 2E 34 36 37 38 3A 3B 3E 3F 46 4A 4C 4E 51 56 58"))
MASTERS = {"bytes": 4798249, "sha256": "2f438c2ba158cc49023255d89d75d6e1d86cbcf80582dffc513798c10b88078b"}
R05_UPDATES_PER_SECOND = 2.599608325678931
PLAY_V1_EVENTS = "02e29db810ff9669863ec913208764a91fb70ed8ba20b82723ff6a63188b2ae6"
FROZEN_TICK = 40000
FROZEN_SNAPSHOT = "1d751ed84967cdb673e1d2bac4600d17ba1cf259bf05715135cbe4947a6596e9"
SCENE_PROBE = [0x16b0, 505, 3, 2]
LOSS_FIELDS = ("missing_resources", "unsupported_seen", "stale_views", "command_drops",
               "capacity_failures", "read_failures", "lifetime_errors", "vram_bounds_errors")


def cpu_sources(current, recorded):
    def guest(name):
        path = Path(name)
        return (name in ("board.c", "board.h", "cadence.h", "deco104_table.inc")
                or path.match("native_*.inc")
                or name.startswith("core/") and path.suffix in (".c", ".h"))

    actual = {name[4:]: sha for name, sha in current.items()
              if name.startswith("src/") and guest(name[4:])}
    expected = {name: sha for name, sha in recorded.items() if guest(name)}
    differing = sorted(name for name in actual.keys() | expected.keys()
                       if actual.get(name) != expected.get(name))
    require(actual and not differing, f"Stale CPU oracle sources: {differing}")


def audio_catalog(assets, previous, payload):
    def index(rows):
        result = {}
        names = set()
        for row in rows:
            command, kind, filename = (row[key] for key in ("command", "kind", "filename"))
            require(type(command) is int and 0 < command <= 255 and command not in result
                    and filename not in names and kind in ("music", "fx"), "Invalid audio asset identity")
            canonical = f"F{command:02X}.PCM" if kind == "fx" else f"M{command:02X}.WAV"
            require(filename == canonical, f"Unexpected audio filename: {filename}")
            names.add(filename)
            result[command] = row
        return result

    old, new = index(previous), index(assets)
    require(len(old) == 32 and len(new) == 54
            and sum(row["kind"] == "fx" for row in new.values()) == 42, "Wrong R06 audio counts")
    additions = new.keys() - old.keys()
    require(additions == NEW_COMMANDS and all(new[i]["kind"] == "fx" for i in additions),
            "Wrong R06 effect command set")
    fields = ("kind", "filename", "bytes", "sha256")
    for command, previous_row in old.items():
        require(command in new and all(new[command][k] == previous_row[k] for k in fields),
                f"R05 payload changed for command {command:02X}")
    require({r["filename"]: {k: r[k] for k in ("bytes", "sha256")} for r in assets} ==
            {name: {k: record[k] for k in ("bytes", "sha256")} for name, record in payload.items()},
            "Audio catalog mismatch against prepared payloads")


def native_checks(values, clean_audio):
    required = NATIVE_CHECKS + FX_CHECKS if clean_audio else NATIVE_CHECKS[:8]
    checks(values, (*required, "launched_inputs_unchanged"))


def ghidra_profile(manifest, comparison, rom):
    language = manifest["language_binding"]
    require(manifest["rom_sha256"] == rom and manifest["processor"] == "68000:BE:32:default"
            and language["declared_cpu"] == "68040" and language["exact_mc68000"] is False
            and manifest["superset_analysis_acknowledged"] is True
            and manifest["analysis_scope"] == "acknowledged_68040_superset_rom_analysis",
            "Ghidra evidence must acknowledge its actual 68040 superset")
    require(comparison["exact_mc68000"] is False and comparison["fixture_hex"] == "66ff4e714e75"
            and comparison["ghidra_instruction_bytes"] == 6 and comparison["mc68000_instruction_bytes"] == 2
            and comparison["mc68000_execution"] == {"model": 0, "opcode": 0x66FF, "after_branch": 258,
                                                  "after_nop": 260, "branch_exception": 0, "final_exception": 0},
            "Ghidra evidence must retain the actual 66ff branch mismatch")


def bound_files(group, folder, hashes, prefix=""):
    for name, sha in hashes.items():
        group.add(prefix + safe_name(name), folder / name, sha)


def host_proofs(group, current, disc):
    folder = EVIDENCE / "phases"
    prefix = "evidence/r06/phases/"
    identity = read(folder / "implementation_identity.json")
    require(set(identity["production_and_test_sha256"]) == {
        "src/board.c", "src/board.h", "src/native_sprite.inc", "tests/test_native_sprite.c"},
        "Incomplete sprite implementation identity")
    bound_files(group, ROOT, identity["production_and_test_sha256"])
    bound_files(group, folder, identity["evidence_sha256"], prefix)
    bound_files(group, folder, identity["tape_sha256"], prefix)
    require(identity["rom_sha256"] == disc["MAIN.BIN"] and identity["graphics_sha256"] == disc["GRAPH.BIN"],
            "Phase evidence used different ROM/graphics")
    routes = (
        ("round3", 42000, 2278248000, "b26175801cad8ad639cae5977eded8ff1fe48097a511a37c915a6e7c87fb7500",
         "e700957c06c9f5f3f3ae64175ed8f436958cb6c029a9b8bc3842981815c28fd0"),
        ("branch08", 23000, 1247612000, "d3db5db028ff3483415fb1a966433ab12e916251770fab4184a81e34f4fbe97e",
         "cc39d793106d8a5bfb249b1ea8e6c2784d6c041eb3da9e84a5b567e637e28d73"),
    )
    for name, ticks, size, sha, tape in routes:
        proof = read(folder / f"oracle_{name}_native/verified.json")
        cpu_sources(current, proof["sources"]["current"])
        require(proof["equal"] is True and proof["ticks"] == ticks and proof["rom_sha256"] == disc["MAIN.BIN"]
                and proof["tape_sha256"] == identity["tape_sha256"][f"campaign_{name}_pads.bin"] == tape
                and proof["streams"] == dict.fromkeys(("r05_generic", "r05_observed", "current_native"),
                                                      {"bytes": size, "sha256": sha}),
                f"Host route mismatch: {name}")
        bound_files(group, folder, proof["verifier_sha256"], prefix)
    sprite = read(folder / "sprite_oracle_review1/verified.json")
    cpu_sources(current, sprite["sources"]["r06_native"])
    require(sprite["equal"] is True and identity["review_round_1"]["checks"] == 8582
            and sprite["test_sha256"] == identity["production_and_test_sha256"]["tests/test_native_sprite.c"]
            and sprite["streams"] == dict.fromkeys(("r05_generic", "r06_native"), {
                "bytes": 465556336, "sha256": "3d64824543756fdfdd0306a50114ab56c6f8d9bb67ecc245000464a1fc5eaf8e"}),
            "Sprite instruction oracle mismatch")
    renderer = read(folder / "renderer_round3_native/renderer.json")
    bound_files(group, ROOT, renderer["source_sha256"])
    require(renderer["ticks"] == 42000 and all(renderer.get(k) == 0 for k in LOSS_FIELDS)
            and renderer["rom_sha256"] == disc["MAIN.BIN"] and renderer["exit_status"] == 0
            and renderer["tape_sha256"] == routes[0][-1], "Renderer route mismatch")
    snapshots = read(folder / "renderer_round3_native/snapshot_match.json")
    require([r["tick"] for r in snapshots] == [15800, 23000, FROZEN_TICK, 42000]
            and snapshots[2]["sha256"] == FROZEN_SNAPSHOT and all(r["equal"] is True for r in snapshots),
            "Independent renderer snapshot mismatch")
    for row in snapshots:
        bound_files(group, ROOT, {row[k]: row["sha256"] for k in ("generic_r05", "production_renderer")})

    ghidra = EVIDENCE / "ghidra"
    verification = read(ghidra / "verification.json")
    required = ("fresh_exit_zero", "superset_acknowledged", "exact_mc68000_false", "real_branch_mismatch_recorded",
                "phase_export_complete", "directed_export_complete", "rom_unchanged", "runner_matches_run",
                "phase_script_hashes", "phase_output_hashes", "directed_output_hashes", "descriptor_still_matches",
                "sdk_same_source_compiler", "sdk_new_inputs_match")
    checks(verification["checks"], required)
    require(verification["all_passed"] is True and set(verification["production_sha256"]) == {
        "tools/ghidra/run_analysis.py", "tests/test_ghidra_analysis.py"}, "Incomplete Ghidra production identity")
    bound_files(group, ROOT, verification["production_sha256"])
    ghidra_profile(read(ghidra / "fresh_analysis_manifest.json"),
                   read(ghidra / "processor_probe/comparison.json"), disc["MAIN.BIN"])
    prefix = "evidence/r06/ghidra/"
    fresh_path = ghidra / "fresh_analysis_manifest.json"
    fresh = read(fresh_path)
    phase = read(ghidra / "phase_export_manifest.json")
    directed = read(ghidra / "directed/manifest.json")
    require(fresh["headless_exit_status"] == phase["returncode"] == directed["returncode"] == 0
            and fresh["analysis_reported_success"] is True and fresh["export_completed"] is True
            and fresh["rom_unchanged_after_run"] is True and phase["export_complete"] is True
            and directed["export_complete"] is True
            and phase["rom_sha256_before"] == phase["rom_sha256_after"] == directed["rom_sha256"] == disc["MAIN.BIN"],
            "Ghidra export provenance mismatch")
    match(fresh_path, phase["fresh_analysis_manifest_sha256"])
    bound_files(group, ROOT / "tools/ghidra", fresh["scripts_sha256"], "tools/ghidra/")
    bound_files(group, ghidra, phase["scripts_sha256"], prefix)
    bound_files(group, ghidra, phase["output_sha256"], prefix)
    bound_files(group, ghidra / "directed", directed["outputs_sha256"], prefix + "directed/")
    match(ghidra / "ExportR06DirectedEvidence.java", directed["script_sha256"])


def build_inputs(receipt, current, disc, audio, replacements=None):
    replacements = replacements or {}
    key_prefixes = ("src/", "data/audio/")
    compiled = receipt["application_inputs_sha256"]
    if replacements:
        compiled = {k: v for k, v in compiled.items() if k.startswith(key_prefixes)}
        current = {k: v for k, v in current.items() if k.startswith(key_prefixes)} | replacements
    sdk = receipt["sdk_provenance"]
    require(receipt["revision"] == "R06" and receipt["resolution"] == [320, 240]
            and receipt["music_work_buffer_bytes"] == (262144 if audio else 0)
            and all(receipt[k] is True for k in FLAGS) and receipt["audio"] is audio
            and receipt["physical_saturn_tested"] is False and receipt["cartridge_required"] is False
            and sdk["archive_sha256"] == SDK_SHA256 and sdk["archive_verified"] is True
            and sdk["effective_inputs_match_archive"] is True, "Wrong R06 build flags or pinned SDK")
    require(compiled == current and receipt["disc_inputs_sha256"] == disc, "Stale R06 application or disc inputs")
    resources = receipt["disc_verification"]["resources"]
    required = {**disc, "0.BIN": receipt["artifacts"][STEM + ".raw"]["sha256"]}
    require(set(resources) == required.keys() | {"ABS.TXT", "CPY.TXT", "BIB.TXT"}
            and all(resources[k]["sha256"] == value for k, value in required.items()),
            "Wrong verified R06 disc resources")


def native_run(base, group, label, clean_audio=False, stop_tick=None):
    build, run = base / "build", base / "native_run"
    prefix = f"evidence/r06/native/{label}"
    for name in ("plan.json", "report.json", "observations.json", "run.log"):
        require(regular(run / name).stat().st_size <= 4_000_000, f"Oversized native evidence: {run / name}")
    receipt, latest = launch(build, run, group, prefix, (), True)
    plan, report, observations = (read(run / name) for name in ("plan.json", "report.json", "observations.json"))
    native_checks(report["acceptance"]["checks"], clean_audio)
    require(observations and report["observations"] == len(observations) and observations[-1] == latest
            and latest["native_state_retained"] is True
            and all(d["physical_saturn_tested"] is False for d in (plan, report))
            and plan["require_clean_video"] is True and plan["require_fx_cache"] is clean_audio,
            f"Wrong R06 launch requirements or observations: {label}")
    state = run / "checkpoints" / Path(latest["file"]).name
    elf = build / (STEM + ".elf")
    verify_elf(elf, build / (STEM + ".raw"))
    measured = inspect(state, symbols(elf))
    require(all(latest.get(name) == value for name, value in measured.items()), f"Native observations differ from state: {label}")
    recomputed = acceptance([measured], report["exit_code"], stop_tick, True, clean_audio, clean_audio)
    checks(recomputed["checks"], NATIVE_CHECKS + FX_CHECKS if clean_audio else NATIVE_CHECKS[:8])
    cue = regular(build / (STEM + ".cue")).read_text()
    files = re.findall(r'^\s*FILE\s+"([^"\r\n]+)"\s+BINARY\s*$', cue, re.M | re.I)
    require(files == [STEM + ".bin"] and re.search(r"^\s*TRACK 01 MODE1/2352\s*$", cue, re.M | re.I)
            and Path(plan["bin_path"]).name == files[0], f"Wrong R06 CUE target: {label}")
    with regular(build / (STEM + ".bin")).open("rb") as stream:
        header = stream.read(128)[16:]
    require(header[:16] == b"SEGA SEGASATURN " and header[0x20:0x38] == b"CN-SAT-R06V0.06020261129",
            f"Wrong R06 disc version or date: {label}")
    screenshots = sorted((run / "native/snaps").glob("*.png"))
    require(screenshots and [path.name for path in screenshots] == [Path(path).name for path in report["screenshots"]],
            f"Wrong native screenshot inventory: {label}")
    for ext in ("elf", "raw", "map"):
        name = STEM + "." + ext
        group.add(f"{prefix}/{name}", build / name, receipt["artifacts"][name]["sha256"])
    return receipt, state, report


def state_words(state, elf, name, count):
    sym = symbols(elf)
    memory = high_memory(state)
    offset = sym[name] - 0x06000000
    require(sym.sizes.get(name) == count * 4 and 0 <= offset <= len(memory) - count * 4,
            f"Unexpected native symbol layout: {name}")
    return struct.unpack_from(f">{count}I", memory, offset)


def verify_benchmark_report(report, words, events, label):
    width = len(FIELDS)
    records = [dict(zip(FIELDS, words[i:i + width])) for i in (0, width)]
    for row in records:
        row["state_fnv32_hex"] = f'{row["state_fnv32"]:08x}'
    first, last = records
    require((first["tick"], last["tick"]) == (600, 1200)
            and first["valid"] == last["valid"] == MAGIC
            and report["checkpoints"] == records
            and all(type(published[field]) is int for published in report["checkpoints"] for field in FIELDS)
            and {r["tick"]: r["state_fnv32_hex"] for r in records} == events
            and (label != "integrated" or events == DIGESTS)
            and report["expected_host_digests"] == {str(k): v for k, v in events.items()},
            f"Exact native checkpoint mismatch: {label}")
    updates = last["tick"] - first["tick"]
    elapsed = last["elapsed_ms"] - first["elapsed_ms"]
    logic = last["logic_total_ms"] - first["logic_total_ms"]
    video = last["video_total_ms"] - first["video_total_ms"]
    require(elapsed > 0 and logic >= 0 and video >= 0, f"Invalid emulated timing window: {label}")
    expected = {"first_tick": first["tick"], "last_tick": last["tick"], "updates": updates,
                "elapsed_ms": elapsed, "logic_ms": logic, "video_ms": video,
                "mean_logic_ms_per_update": logic / updates, "mean_video_ms_per_update": video / updates,
                "updates_per_emulated_second": updates * 1000 / elapsed,
                "checkpoint_600_digest_overhead_ms_in_elapsed": first["capture_cost_ms"]}
    require(report["performance"] == expected, f"Wrong emulated timing breakdown: {label}")


def benchmark(base, group, label, current, disc, ruling=None):
    audio = label == "integrated"
    receipt, state, native = native_run(base, group, label, audio, stop_tick=1201)
    prefix = f"evidence/r06/native/{label}/"
    build = base / "build"
    elf = build / (STEM + ".elf")
    benchmark_path = base / "benchmark_report.json"
    report, prov = read(benchmark_path), read(base / "diagnostic_provenance.json")
    checks(report["checks"], BENCH_CHECKS)
    require(report["passed"] is True and report["diagnostic_only"] is True
            and report["final_state_sha256"] == native["latest"]["state_sha256"]
            and report["audio_enabled"] is audio and report["graphics_mode"] == prov["graphics_mode"] == "stream"
            and report["assets_sha256"] == prov["assets_sha256"] == disc["GRAPH.BIN"]
            and prov["state_loads"] is False and prov["rom_patches"] is False
            and prov["rom_sha256"] == disc["MAIN.BIN"] and prov["emulated_memory_writes"] is (not audio)
            and prov["original_main_sha256"] == current["src/main.c"]
            and all(report[f"exact_{k}_sha256"] == receipt["artifacts"][STEM + "." + k]["sha256"]
                    for k in ("elf", "raw")), f"Wrong benchmark identity: {label}")
    match(ROOT / "tools/benchmark/fixed_input.py", prov["benchmark_script_sha256"])
    generated = prov["generated_main_sha256"]
    group.add(prefix + "diagnostic_main.c", base / "generated_source/src/main.c", generated)
    build_inputs(receipt, current, disc if audio else {k: disc[k] for k in ("MAIN.BIN", "GRAPH.BIN")},
                 audio, {"src/main.c": generated})
    events_path = (EVIDENCE / "integration/play_v1_events.csv" if audio else EVIDENCE / "phases/scene10_events.csv")
    require(not audio or report["host_events_source"]["sha256"] == PLAY_V1_EVENTS, "R05 play-v1 host reference changed")
    group.add(events_path.relative_to(ROOT).as_posix(), events_path, report["host_events_source"]["sha256"])
    with regular(events_path).open(newline="") as stream:
        events = {int(row["frame"]): row["state_fnv32"] for row in csv.DictReader(stream)
                  if row["frame"] in ("600", "1200")}
    words = state_words(state, elf, "cn_benchmark_records", 2 * len(FIELDS))
    verify_benchmark_report(report, words, events, label)
    perf = report["performance"]
    if audio and perf["updates_per_emulated_second"] < R05_UPDATES_PER_SECOND:
        require(ruling is not None, "Integrated cadence regressed against measured R05")
        exception = read(ruling)
        require(exception["decision"] == "accept_measured_regression"
                and exception["r05_updates_per_second"] == R05_UPDATES_PER_SECOND
                and exception["r06_updates_per_second"] == perf["updates_per_emulated_second"]
                and exception["benchmark_sha256"] == info(benchmark_path)["sha256"]
                and exception["reason"].strip(), "Invalid documented integrated cadence ruling")
        group.add(prefix + "cadence_ruling.json", ruling)
    if label == "scene10":
        scene10(group, base, current, disc, prov, state, elf, native, events)
    for name in ("benchmark_report.json", "diagnostic_provenance.json", "source_main.diff"):
        group.add(prefix + name, base / name)


def scene10(group, base, current, disc, prov, state, elf, native, events):
    folder = EVIDENCE / "phases"
    host = read(folder / "scene10_host.json")
    binding = prov["host_reference"]
    cpu_sources(current, host["sources"]["r06_native"])
    cpu_sources(current, binding["guest_source_sha256"])
    require(host["equal"] is True and host["rom_sha256"] == disc["MAIN.BIN"]
            and host["streams"]["r05_generic"] == host["streams"]["r06_native"] == binding["independent_stream"]
            and host["probe_expected"] == binding["independent_stream"]["probe"] == SCENE_PROBE,
            "Scene10 host reference mismatch")
    match(folder / "scene10_host.json", binding["host_report_sha256"])
    match(folder / "scene10_events.csv", binding["host_events_sha256"])
    match(folder / "scene10_hook.inc", prov["scene_hook_sha256"])
    match(folder / "native_scene10.py", prov["diagnostic_wrapper_sha256"])
    expect_writes = [{"address": "0x1bc000", "bits": 16, "value": 16},
                     {"address": "0x1bc006", "bits": 16, "value": 3}]
    intervention = prov["selector_intervention"]
    require(intervention["writes"] == expect_writes and intervention["original_pc"] == "0x0016b0"
            and intervention["expected_instruction_tick"] == 505 and intervention["completion_condition_skipped"] is False,
            "Scene10 diagnostic intervention mismatch")
    path = base / "scene10_acceptance.json"
    result = read(path)
    names = ("sprite_clear", "strided_clear", "object_sort", "stage_fill", "stage_copy", "sprite_pack", "sprite_pack_flip")
    before = dict(zip(names, state_words(state, elf, "cn_stage10_before_native", 7)))
    after = native["latest"]["native_fused_iterations"]
    delta = {k: after[k] - before[k] for k in names}
    require(result["passed"] is True and result["host_reference"] == binding
            and result["checkpoint_hashes"] == [events[600], events[1200]]
            and result["probe"] == list(state_words(state, elf, "cn_stage10_probe", 4)) == SCENE_PROBE
            and result["native_counter_extent_bytes"] == 28
            and result["native_before_scene_hook"] == before and result["native_fused_iterations"] == after
            and result["native_since_scene_hook"] == delta and min(delta.values()) >= 0
            and all(delta[k] > 0 for k in ("stage_copy", "sprite_pack", "sprite_pack_flip"))
            and result["final_state_sha256"] == native["latest"]["state_sha256"], "Native scene10 probe mismatch")
    checks(result["checks"], ("benchmark_and_host_checkpoints", "exact_probe_pc_tick_round_writes",
                             "native_counters_monotonic_since_scene_hook", "normal_packets_after_scene_hook",
                             "flipped_packets_after_scene_hook", "stage_copy_after_scene_hook"))
    match(elf, result["exact_elf_sha256"])
    match(base / "diagnostic_provenance.json", result["diagnostic_provenance_sha256"])
    group.add("evidence/r06/native/scene10/scene10_acceptance.json", path)


def verify_frozen_images(snapshot, graphics, screenshot, comparison):
    from PIL import Image, ImageChops

    palette = palette_rgb(snapshot["pal"])
    indices = render_indices(snapshot, graphics, 320)
    rgb = bytes(channel & 0xF8 for index in indices for channel in palette[index])
    reference = Image.frombytes("RGB", (320, 240), rgb)
    with Image.open(regular(screenshot)) as actual:
        require(actual.size == (341, 240), "Wrong raw native screenshot dimensions")
        viewport = actual.convert("RGBA").crop((11, 0, 331, 240))
    require(viewport.tobytes() == reference.convert("RGBA").tobytes(),
            "Native screenshot pixels differ from the reconstructed frozen reference")
    difference = ImageChops.difference(viewport.convert("RGB"), reference)
    for name, expected in (("reference_rgb555.png", reference), ("native_viewport.png", viewport),
                           ("difference.png", difference)):
        with Image.open(regular(comparison / name)) as saved:
            require(saved.format == "PNG" and saved.size == expected.size
                    and saved.convert("RGBA").tobytes() == expected.convert("RGBA").tobytes(),
                    f"Frozen PNG differs from the recomputed pixels: {name}")


def frozen(base, group, current, disc):

    fixture, diag, comparison = (base / name for name in ("fixture", "native", "comparison"))
    prefix = "evidence/r06/native/frozen_round3/"
    receipt, state, run = native_run(diag, group, "frozen_round3")
    fx, prov = read(fixture / "manifest.json"), read(diag / "diagnostic_provenance.json")
    fields = ("ctrl", "map", "row", "pal", "display")
    require(fx["ticks"] == FROZEN_TICK and fx["source_sha256"] == FROZEN_SNAPSHOT
            and fx["fields"] == list(fields) and fx["production_files_modified"] is False
            and fx["rom_bytes_modified"] is False and prov["cpu_steps_executed"] is False
            and prov["production_source_modified"] is False and prov["rom_bytes_modified"] is False,
            "Frozen renderer fixture mismatch")
    match(ROOT / "tools/graphics/freeze_snapshot.py", fx["generator_sha256"])
    for name, digest in prov["source_capture_sha256"].items():
        require(current.get(name) == digest, f"Stale frozen source capture: {name}")
    require(prov["source_capture_sha256"]["src/main.c"] == current["src/main.c"], "Frozen original main changed")
    generated = diag / "source/src/main.c"
    generated_sha = info(generated)["sha256"]
    group.add(prefix + "diagnostic_main.c", generated, generated_sha)
    build_inputs(receipt, current, {k: disc[k] for k in ("MAIN.BIN", "GRAPH.BIN")}, False,
                 {"src/main.c": generated_sha, "src/frozen_frame.inc": fx["fixture_sha256"]})
    match(diag / "source/src/frozen_frame.inc", fx["fixture_sha256"])
    group.add(prefix + "fixture/frozen_frame.inc", fixture / "frozen_frame.inc", fx["fixture_sha256"])
    group.add(prefix + "fixture/board.json", fixture / "board.json", FROZEN_SNAPSHOT)
    report = read(comparison / "comparison.json")
    require(report["passed"] is True and report["fixture_tick"] == FROZEN_TICK and report["rescaling"] is False
            and report["viewport_dimensions"] == [320, 240] and report["viewport_crop_xyxy_exclusive"] == [11, 0, 331, 240]
            and report["viewport_differing_pixels"] == report["center_differing_pixels"] == report["maximum_channel_difference"] == 0
            and report["viewport_pixels"] == 76800 and report["native_acceptance"] == run["acceptance"]
            and report["render_fields_identical"] == dict.fromkeys((*fields, "ticks"), True),
            "Frozen viewport comparison mismatch")
    screenshot = diag / "native_run/native/snaps" / Path(run["screenshots"][-1]).name
    elf = diag / "build" / (STEM + ".elf")
    board_file = state.with_name(state.stem + "_board.json")
    expected_inputs = (fixture / "board.json", board_file, screenshot, ROOT / "tools/reference_video.py", elf)
    require({Path(name).name: sha for name, sha in report["inputs_sha256"].items()} ==
            {path.name: info(path)["sha256"] for path in expected_inputs}, "Stale frozen comparison inputs")
    board = inspect(state, symbols(elf), include_board=True)["board"]
    snapshot = read(fixture / "board.json")
    require(board == read(board_file) and all(board[k] == snapshot[k] for k in (*fields, "ticks")),
            "Frozen snapshot fields differ from measured Saturn board")
    manifest = read(ROOT / "data/manifest.json")["decoded"]
    for name in ("chars", "tiles1", "tiles2", "sprites1"):
        regular(ROOT / "data/decoded" / (name + ".4bpp"))
    graphics = load_graphics(ROOT / "data")
    require(all(len(data) == manifest[name]["size"] and hashlib.sha256(data).hexdigest() == manifest[name]["sha256"]
                for name, data in graphics.items()), "Original decoded graphics differ from the import manifest")
    verify_frozen_images(snapshot, graphics, screenshot, comparison)
    group.add(prefix + "checkpoints/" + board_file.name, board_file)
    for path in (fixture / "manifest.json", diag / "diagnostic_provenance.json", diag / "source_main.diff",
                 *(comparison / name for name in ("comparison.json", "reference_rgb555.png", "native_viewport.png", "difference.png"))):
        group.add(prefix + path.parent.name + "/" + path.name, path)


def retail(base, summary_path, source, play, current, disc, tmp):
    receipt, state, report = native_run(base, source, "retail", clean_audio=True, stop_tick=1201)
    build, run = base / "build", base / "native_run"
    build_inputs(receipt, current, disc, True)
    for ext in ("bin", "cue"):
        name = STEM + "." + ext
        play.add(name, build / name, receipt["artifacts"][name]["sha256"])
    summary = read(summary_path)
    checks(summary["checks"], tuple(summary["checks"]))
    require(summary["passed"] is True and summary["checks"] and summary["revision"] == "R06"
            and summary["source_inputs"] == current and summary["disc_inputs"] == disc
            and summary["physical_saturn_tested"] is False, "Stale R06 release acceptance")
    exact = {f"{ext}_sha256": receipt["artifacts"][STEM + "." + ext]["sha256"]
             for ext in ("elf", "raw", "bin", "cue")}
    exact.update(build_receipt_sha256=info(build / "build_receipt.json")["sha256"],
                 plan_sha256=info(run / "plan.json")["sha256"], report_sha256=info(run / "report.json")["sha256"],
                 state_sha256=report["latest"]["state_sha256"])
    require(all(summary["retail"].get(k) == v for k, v in exact.items()), "Release acceptance binds a different retail run")
    binding = summary["memory_identity"]
    memory_report = Path(binding["report_path"])
    if not memory_report.is_absolute():
        memory_report = ROOT / safe_name(binding["report_path"])
    source.add("evidence/r06/native/retail/memory_identity.json", memory_report, binding["report_sha256"])
    original = read(memory_report)
    analyzer = EVIDENCE / "identity/check_ram_identity.py"
    match(analyzer, original["analyzer_sha256"])
    actual = tmp / "retail_memory_recheck.json"
    subprocess.run([sys.executable, str(analyzer), "--state", str(state), "--elf", str(build / (STEM + ".elf")),
                    "--program", str(ROOT / "data/regions/maincpu.bin"), "--run-report", str(run / "report.json"),
                    "--output", str(actual)], check=True, stdout=subprocess.DEVNULL)
    measured = read(actual)
    fields = ("state", "ram_fields", "elf", "main_program", "immutable_sections", "build_receipt_sha256")
    require(original["identity_pass"] is True and measured["identity_pass"] is True
            and all(original[k] == measured[k] for k in fields)
            and original["native_run_context"]["report_sha256"] == exact["report_sha256"]
            and measured["main_program"]["expected_sha256"] == disc["MAIN.BIN"], "Retail RAM identity mismatch")
    source.add("evidence/r06/integration/release_acceptance.json", summary_path)


def audio_probe(base, group, current, disc, tmp):
    prefix = "evidence/r06/native/audio_probe/"
    receipt, checkpoint, native = native_run(base, group, "audio_probe", clean_audio=True)
    build, run = base / "build", base / "native_run"
    generated, fixture = (base / "source" / name for name in ("src/main.c", "fixture.json"))
    generated_sha = info(generated)["sha256"]
    build_inputs(receipt, current, disc, True, {"src/main.c": generated_sha})
    group.add(prefix + "diagnostic_main.c", generated, generated_sha)
    group.add(prefix + "fixture.json", fixture)
    state_path, report_path = base / "state.json", base / "waveform.json"
    state, report, fx = read(state_path), read(report_path), read(fixture)
    elf = build / (STEM + ".elf")
    require(fx["format_version"] == 1 and fx["profile"] == "r06_pcm_cache"
            and {"--require-fx-cache", "--record-audio"} <= set(fx["required_launcher_args"])
            and fx["diagnostic_main_sha256"] == generated_sha and fx["binding"] == state["binding"]
            and fx["original_inputs"].get("src/main.c") == current["src/main.c"]
            and all(current.get(name) == digest for name, digest in fx["original_inputs"].items()),
            "Stale or malformed audio probe fixture")
    require(state["complete"] is True and state["state_sha256"] == native["latest"]["state_sha256"]
            and state["elf_sha256"] == info(elf)["sha256"] and state["disc_inputs"] == disc
            and state["manifest_sha256"] == current["data/audio/manifest.json"]
            and state["diagnostic_main_sha256"] == generated_sha and report["passed"] is True,
            "Stale or failed native audio diagnostic")
    wav = regular(run / "native/output.wav")
    before_wav = info(wav)
    actual_state, actual_report = tmp / "audio_state_recheck.json", tmp / "audio_waveform_recheck.json"
    probe = ROOT / "tools/audio/probe_cache.py"
    validator = ROOT / "tools/audio/validate_cache.py"
    env = dict(os.environ, PYTHONPATH=os.pathsep.join(filter(None, (str(ROOT / "tools"), os.environ.get("PYTHONPATH")))))
    commands = (
        (probe, "inspect", "--elf", elf, "--state", checkpoint, "--output", actual_state),
        (validator, "--run", run, "--state-json", state_path, "--fixture", fixture,
         "--assets", ROOT / "data/audio", "--wav", wav, "--output", actual_report),
    )
    for command in commands:
        subprocess.run([sys.executable, *map(str, command)], cwd=ROOT, env=env, check=True, stdout=subprocess.DEVNULL)
    require(state == read(actual_state) and report == read(actual_report) and info(wav) == before_wav,
            "Audio state or waveform report differs from independent revalidation")
    group.add(prefix + "state.json", state_path)
    group.add(prefix + "waveform.json", report_path)


def payload_paths():
    return disc_inputs(ROOT / "data/regions/maincpu.bin", graphics=ROOT / "data/graphics/GRAPH.BIN",
                       audio_dir=ROOT / "data/audio/disc")


def collect_evidence(source):
    omit = {"space_reclamation", "invalid_for_exact_mc68000", "cache", "build", "runtime", "native_run", "objects",
            "oracle_round3", "renderer_round3", "renderer_08", "renderer_0c", "scene10_prepared",
            "generated_source", "__pycache__"}
    allowed = {".asm", ".c", ".csv", ".diff", ".events", ".h", ".hex", ".inc", ".java", ".json", ".log",
               ".md", ".png", ".py", ".tsv", ".txt"}
    for path in sorted(EVIDENCE.rglob("*")):
        relative = path.relative_to(EVIDENCE)
        if omit.isdisjoint(relative.parts) and path.suffix in allowed and path.is_file():
            if regular(path).stat().st_size <= 2_000_000:
                source.add(path.relative_to(ROOT).as_posix(), path)


def release(args, tmp, names):
    source, play = Members(), Members()
    head = git("rev-parse", "HEAD").decode().strip()
    git("merge-base", "--is-ancestor", BASE, head)
    committed(source, head)
    current = application_inputs_sha256(ROOT)
    require(all(source.records.get(k, {}).get("sha256") == sha for k, sha in current.items()),
            "Compiled inputs differ from the committed source inventory")
    payload = payload_paths()
    records = {name: info(path) for name, path in payload.items()}
    disc = {name: record["sha256"] for name, record in records.items()}
    for name, path in payload.items():
        source.add(path.relative_to(ROOT).as_posix(), path, disc[name])
    previous = EVIDENCE / "audio/r05_manifest.json"
    historical = hashlib.sha256(git("show", f"{BASE}:data/audio/manifest.json")).hexdigest()
    source.add(previous.relative_to(ROOT).as_posix(), previous, historical)
    manifest = read(ROOT / "data/audio/manifest.json")
    require(manifest["preserved_r05_manifest_sha256"] == historical, "R05 manifest provenance differs")
    audio_catalog(manifest["assets"], read(previous)["assets"],
                  {name: record for name, record in records.items() if name not in ("MAIN.BIN", "GRAPH.BIN")})
    captures = EVIDENCE / "audio/original_driver_captures.zip"
    source.add(captures.relative_to(ROOT).as_posix(), captures, MASTERS["sha256"])
    require(captures.stat().st_size == MASTERS["bytes"], "Wrong finite original audio masters size")

    collect_evidence(source)
    host_proofs(source, current, disc)
    retail(args.retail, args.release_acceptance, source, play, current, disc, tmp)
    benchmark(args.integrated, source, "integrated", current, disc, args.cadence_ruling)
    benchmark(args.scene10, source, "scene10", current, disc)
    frozen(args.frozen, source, current, disc)
    audio_probe(args.audio_probe, source, current, disc, tmp)

    bundle = tmp / "SOURCE_HISTORY.bundle"
    git("-c", "pack.threads=1", "bundle", "create", str(bundle), "HEAD")
    git("bundle", "verify", str(bundle))
    require(git("bundle", "list-heads", str(bundle)).decode().strip() == head + " HEAD", "Bundle HEAD mismatch")
    source.add(bundle.name, bundle)
    leeme = tmp / "LEEME.txt"
    leeme.write_text("Caveman Ninja para Saturn, R06 V0.060\n\n"
                     "Extrae CNINJA_R06.bin y CNINJA_R06.cue en la misma carpeta y abre el CUE en el emulador de Saturn.\n"
                     "Resolución de 320×240. Compilación de desarrollo verificada en Mednafen. La prueba en consola física está pendiente.\n",
                     encoding="utf-8")
    play.add(leeme.name, leeme)
    meta = {"revision": "R06", "version": "V0.060", "date": "20261129", "sdk": "Jo Engine 2026.3",
            "resolution": [320, 240], "music_work_buffer_bytes": 262144,
            "commit": head, "baseline": BASE,
            "rebuild_scope": "The prepared MAIN, GRAPH and 54 audio payloads support rebuilding the disc. "
                             "The 22 new masters support incremental audio conversion. The R05 masters remain in historical evidence.",
            "analysis_regeneration_scope": "Regenerating the frozen renderer analysis uses the original decoded ROM graphics.",
            "omissions": "SDK, BIOS, emulator, staging, ISO, duplicate disc images and full native recordings.",
            "scene10_scope": "Two application-owned selector writes during original loader execution, as a diagnostic intervention."}
    summary = {name: archive(tmp / name, group, meta) for name, group in zip(names[:2], (play, source))}
    (tmp / names[2]).write_bytes(dump(summary))
    final = Members()
    committed(final, head)
    require(git("rev-parse", "HEAD").decode().strip() == head and application_inputs_sha256(ROOT) == current
            and all(source.records.get(k) == v for k, v in final.records.items()), "Source changed before publication")
    require({k: info(v) for k, v in payload_paths().items()} == records, "Disc inputs changed before publication")
    created = []
    try:
        for name in names:
            os.link(tmp / name, args.output_dir / name)
            created.append(name)
    except OSError:
        for name in created:
            (args.output_dir / name).unlink()
        raise
    for name, result in summary.items():
        print(name, result["archive"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    defaults = {"integrated": NATIVE / "integrated", "scene10": NATIVE / "scene10", "frozen": NATIVE / "frozen_round3",
                "audio-probe": NATIVE / "audio_probe", "retail": NATIVE / "retail",
                "release-acceptance": EVIDENCE / "integration/release_acceptance.json", "output-dir": ROOT / "build/packages_r06"}
    for name, path in defaults.items():
        parser.add_argument("--" + name, type=Path, default=path)
    parser.add_argument("--cadence-ruling", type=Path, help="Explicit benchmark-bound ruling for a measured integrated regression")
    parser.add_argument("--list", action="store_true", help="List configured inputs")
    args = parser.parse_args()
    if args.list:
        print(dump({k: str(v) for k, v in vars(args).items() if k != "list"}).decode(), end="")
        return
    names = ("Caveman_Ninja_Saturn_R06_Jugable.zip", "Caveman_Ninja_Saturn_R06_Fuentes.zip", "R06_package_verification.json")
    args.output_dir = args.output_dir.absolute()
    require(not any(os.path.lexists(args.output_dir / name) for name in names), "R06 package output already exists")
    for key in ("integrated", "scene10", "frozen", "audio_probe", "retail"):
        setattr(args, key, regular(getattr(args, key), directory=True))
    args.release_acceptance = regular(args.release_acceptance)
    if args.cadence_ruling is not None:
        args.cadence_ruling = regular(args.cadence_ruling)
    args.output_dir.mkdir(parents=True, exist_ok=True)
    regular(args.output_dir, directory=True)
    with tempfile.TemporaryDirectory(dir=args.output_dir) as tmp:
        release(args, Path(tmp), names)


if __name__ == "__main__":
    main()
