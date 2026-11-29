#!/usr/bin/env python3
"""Bind an ordinary-input renderer replay to retained, precompiled source bytes.

This diagnostic writes only to --out. It uses the current production renderer,
the historical host harness/stub generator, and a fixed controller tape. ROM,
GRAPH and reference snapshots are read in place and hashed before and after.
"""
import argparse
import datetime as dt
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import shlex
import shutil
import subprocess as sp
import sys
import time


TICKS = (60000, 76000, 84000, 90000, 106000, 115000, 124500, 128000, 129000)
EXPECTED_TAPE_SHA = "365f96a4e61761c0630e2ca95cd639703aa3fc9415907a954f3b22ce4439d2cc"
EXPECTED_ROM_SHA = "b5653f72c96fab80e44f6b2c12eb93bed63b9a1386c32a4f7d732fbbaac578a1"


def sha(path):
    digest = hashlib.sha256()
    with Path(path).open("rb") as handle:
        for block in iter(lambda: handle.read(1048576), b""):
            digest.update(block)
    return digest.hexdigest()


def identity(path):
    path = Path(path).resolve()
    return {"path": str(path), "bytes": path.stat().st_size, "sha256": sha(path)}


def now():
    return dt.datetime.now(dt.timezone.utc).isoformat()


def dump(path, value):
    Path(path).write_text(json.dumps(value, indent=2) + "\n")


def replace_once(text, old, new):
    assert text.count(old) == 1, repr(old)
    return text.replace(old, new)


def compare_snapshots(actual, reference, tick):
    av, rv = json.loads(actual.read_text()), json.loads(reference.read_text())
    counts = lambda v: sum(counts(x) for x in v) if isinstance(v, list) else 1
    fields = sorted(set(av) | set(rv))
    return {
        "tick": tick,
        "renderer": identity(actual),
        "r05_generic": identity(reference),
        "raw_json_equal": actual.read_bytes() == reference.read_bytes(),
        "fields_equal": {key: av.get(key) == rv.get(key) for key in fields},
        "field_scalar_counts": {key: counts(av[key]) for key in sorted(av)},
        "reported_tick_matches": av["ticks"] == rv["ticks"] == tick,
    }


def main():
    if not __debug__:
        raise SystemExit('Optimized Python is unsupported: integrity assertions must remain enabled')
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", required=True, type=Path)
    parser.add_argument("--tape", required=True, type=Path)
    parser.add_argument("--r05-reference", required=True, type=Path)
    parser.add_argument("--previous-renderer", required=True, type=Path)
    parser.add_argument("--out", required=True, type=Path)
    args = parser.parse_args()
    repo, tape, reference, previous, out = (p.resolve() for p in
        (args.repo, args.tape, args.r05_reference, args.previous_renderer, args.out))
    out.mkdir(parents=True, exist_ok=True)
    captured = out / "source"
    captured.mkdir(exist_ok=False)
    started = time.monotonic()
    start_utc = now()
    script = Path(__file__).resolve()
    script_initial = identity(script)
    original_files = [p for p in (repo / "src").rglob("*")
                      if p.is_file() and p.suffix in (".c", ".h", ".inc")]
    original_files += [repo / relative for relative in (
        "tests/graphics_video_harness.c", "tests/test_graphics_video.py",
        "tests/test_graphics_stream.py", "tools/graphics/replay.c",
        "tools/graphics/run_replay.py", "evidence/r06/phases/render_tape.py",
        "tools/stages/campaign_tape.py", "evidence/r06/phases/campaign_generator.c")]
    source_sha = {}
    for original in sorted(original_files):
        relative = original.relative_to(repo)
        target = captured / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        data = original.read_bytes()
        target.write_bytes(data)
        target.chmod(0o444)
        source_sha[str(relative)] = hashlib.sha256(data).hexdigest()
    rom = repo / "data/regions/maincpu.bin"
    graph = repo / "data/graphics/GRAPH.BIN"
    inputs = {"maincpu": identity(rom), "graph": identity(graph), "tape": identity(tape),
              "r05_report": identity(reference / "verified.json"),
              "previous_renderer_report": identity(previous / "renderer.json")}
    for tick in TICKS:
        inputs[f"r05_tick{tick}"] = identity(reference / f"r05_generic_tick{tick}_board.json")
        inputs[f"previous_tick{tick}"] = identity(previous / f"tick{tick}_board.json")
    assert inputs["maincpu"]["sha256"] == EXPECTED_ROM_SHA
    assert inputs["tape"]["sha256"] == EXPECTED_TAPE_SHA
    assert inputs["tape"]["bytes"] == 520000
    old_reference = json.loads((reference / "verified.json").read_text())
    assert old_reference["all_equal"] and old_reference["tape_sha256"] == EXPECTED_TAPE_SHA
    assert old_reference["rom_sha256"] == EXPECTED_ROM_SHA
    for tick in TICKS:
        assert inputs[f"r05_tick{tick}"]["sha256"] == old_reference["reference_snapshot_sha256"][str(tick)]

    # Import only captured Python modules; this function emits the historical
    # fake-VRAM ABI used by the actual production video.c implementation.
    sys.dont_write_bytecode = True
    sys.path.insert(0, str(captured / "tests"))
    spec = importlib.util.spec_from_file_location("bound_graphics_video", captured / "tests/test_graphics_video.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    assert Path(sys.modules["test_graphics_stream"].__file__).resolve() == captured / "tests/test_graphics_stream.py"
    stub = out / "stub"
    module.write_headers(stub)

    # These transformations are identical to render_tape.py: substitute only
    # its host input loop and add read-only snapshots/counters/event logging.
    generated = (captured / "tools/graphics/replay.c").read_text()
    generated = replace_once(generated, '#include "../../tests/graphics_video_harness.c"',
                             '#include "source/tests/graphics_video_harness.c"')
    begin = generated.index("        if (play) {")
    end = generated.index("        board_step(pad, system);", begin)
    generated = generated[:begin] + '''        unsigned char bytes[4];
        if(fread(bytes,1,4,tape)!=4)return 2;
        pad=(u16)(bytes[0]<<8|bytes[1]);system=(u16)(bytes[2]<<8|bytes[3]);
''' + generated[end:]
    generated = replace_once(generated, "    clock_t started = clock();",
        "    FILE *tape=fopen(" + json.dumps(str(tape)) + ',"rb");if(!tape)return 2;\n    clock_t started = clock();')
    snapshot_code = "".join("        if(board.ticks==" + str(tick) + ")save_snapshot(" +
        json.dumps(str(out / ("tick" + str(tick)))) + ");\n" for tick in TICKS)
    generated = replace_once(generated, "        unsigned int before = assets_stream_stats()->page_reads;",
                             snapshot_code + "        unsigned int before = assets_stream_stats()->page_reads;")
    generated = replace_once(generated, "        if (scene != previous_scene",
        '        for(unsigned j=0;j<board.sound_count;j++)fprintf(stderr,"sound,%u,%u,%02x\\n",board.ticks,scene,board.sounds[j]);\n'
        "        if (scene != previous_scene")
    generated = replace_once(generated, "    save_snapshot(argv[7]);", '''    fprintf(stderr,"native_counts");
    for(unsigned i=0;i<CN_NATIVE_BLOCK_COUNT;i++)fprintf(stderr,",%u",board_native_iterations[i]);
    fputc('\\n',stderr);
    save_snapshot(argv[7]);''')
    driver = out / "renderer.c"
    driver.write_text(generated)
    generated_files = [driver, *sorted(stub.rglob("*.h"))]
    for path in generated_files:
        path.chmod(0o444)

    cc = Path(shutil.which("cc")).resolve()
    compiler = {"driver": identity(cc),
                "version": sp.check_output([str(cc), "--version"], text=True),
                "target": sp.check_output([str(cc), "-dumpmachine"], text=True).strip(),
                "python": identity(sys.executable), "python_version": sys.version}
    for name in ("cc1", "collect2", "as", "ld"):
        reported = sp.check_output([str(cc), "-print-prog-name=" + name], text=True).strip()
        path = Path(reported)
        if not path.is_absolute():
            path = Path(shutil.which(reported))
        compiler[name] = identity(path)
    flags = ["-O2", "-std=c11", "-Wall", "-Wextra", "-Werror",
             "-DCN_NATIVE_BLOCKS=1", "-DCN_SLICE_EXEC=1", "-DCN_FAST_POLLS=1"]
    includes = ["-I" + str(stub), "-I" + str(captured / "src")]
    sources = [driver, captured / "src/assets.c", captured / "src/board.c",
               *sorted((captured / "src/core/src/m68k").glob("*.c"))]
    translations = out / "translation"
    translations.mkdir()
    commands = []
    translation_files = []
    for index, source in enumerate(sources):
        destination = translations / f"{index:02d}_{source.stem}.i"
        deps = destination.with_suffix(".d")
        command = [str(cc), *flags, *includes, "-E", "-MD", "-MF", str(deps),
                   "-MT", str(destination), str(source), "-o", str(destination)]
        commands.append(command)
        with destination.with_suffix(".log").open("wb") as log:
            result = sp.run(command, stdout=log, stderr=sp.STDOUT)
        assert result.returncode == 0, f"Preprocessing failed: {source}"
        destination.chmod(0o444)
        translation_files.append(destination)
    primary_translation = translation_files[0].read_text()
    assert "probe_instruction" not in primary_translation
    assert "probe_scene" not in primary_translation

    # GCC dependency files include both the copied project headers and every
    # system header. The preprocessed translations retain all header content.
    dependencies = set()
    for depfile in translations.glob("*.d"):
        text = depfile.read_text().replace("\\\n", " ")
        dependencies.update(Path(token).resolve() for token in shlex.split(text.split(":", 1)[1]))
    project_dependencies = {}
    external_dependencies = {}
    for dependency in sorted(dependencies):
        if dependency.is_relative_to(out):
            project_dependencies[str(dependency.relative_to(out))] = sha(dependency)
        else:
            # No production repository source may leak into the build.
            assert not dependency.is_relative_to(repo), dependency
            external_dependencies[str(dependency)] = sha(dependency)
    executable = out / "renderer"
    compile_command = [str(cc), *flags, *map(str, translation_files), "-o", str(executable)]
    run_command = [str(executable), str(rom), str(graph), "130000", "2", "play",
                   str(out / "transitions.csv"), str(out / "renderer_raw.json")]
    captured_sha = {str(path.relative_to(out)): sha(path) for path in
                   [*(captured / rel for rel in source_sha), *generated_files, *translation_files]}
    manifest = {
        "scope": "Immutable captured source and preprocessed C compiled before ordinary-input replay; production guest/video unchanged",
        "capture_started_utc": start_utc,
        "manifest_before_compile_utc": now(),
        "source_repository": str(repo),
        "source_sha256": source_sha,
        "captured_files_sha256": captured_sha,
        "project_compilation_dependencies_sha256": project_dependencies,
        "system_compilation_dependencies_sha256": external_dependencies,
        "inputs": inputs,
        "verifier_script": script_initial,
        "compiler": compiler,
        "preprocess_commands": commands,
        "compile_command": compile_command,
        "run_command": run_command,
        "snapshot_ticks": list(TICKS),
        "scene_probe_defined": False,
        "transition_probe_defined": False,
        "translation_contains_probe_code": False,
        "production_source_modified_by_verifier": False,
        "guest_state_injection": False,
        "build_from": "Retained *.i translations generated only from captured source and stub headers",
    }
    dump(out / "precompile_manifest.json", manifest)
    manifest_initial = identity(out / "precompile_manifest.json")
    build_start = time.monotonic()
    with (out / "compile.log").open("wb") as log:
        build = sp.run(compile_command, stdout=log, stderr=sp.STDOUT)
    build_elapsed = time.monotonic() - build_start
    assert build.returncode == 0, "Compiler failure"
    exe_initial = identity(executable)
    dump(out / "prerun_executable.json", {"utc": now(), "executable": exe_initial,
                                         "manifest": manifest_initial})
    run_start = time.monotonic()
    run_utc = now()
    with (out / "run.stdout").open("wb") as stdout, (out / "sound_events.csv").open("wb") as stderr:
        result = sp.run(run_command, stdout=stdout, stderr=stderr)
    run_elapsed = time.monotonic() - run_start
    run_ended_utc = now()

    unchanged = {
        "script": identity(script) == script_initial,
        "manifest": identity(out / "precompile_manifest.json") == manifest_initial,
        "executable": identity(executable) == exe_initial,
        "captured_files": all(sha(out / rel) == value for rel, value in captured_sha.items()),
        "project_dependencies": all(sha(out / rel) == value for rel, value in project_dependencies.items()),
        "system_dependencies": all(sha(path) == value for path, value in external_dependencies.items()),
        "inputs": all(identity(value["path"]) == value for value in inputs.values()),
        "compiler": all(identity(value["path"]) == value for value in compiler.values()
                        if isinstance(value, dict) and "path" in value),
    }
    comparisons = [compare_snapshots(out / f"tick{tick}_board.json",
                                    reference / f"r05_generic_tick{tick}_board.json", tick)
                   for tick in TICKS]
    raw_report = json.loads((out / "renderer_raw.json").read_text())
    renderer_report = dict(raw_report)
    renderer_report.update({"scenario": "Fixed input-only tape from reset; no scene/state injection",
                            "exit_status": result.returncode,
                            "tape_sha256": inputs["tape"]["sha256"],
                            "rom_sha256": inputs["maincpu"]["sha256"],
                            "graph_sha256": inputs["graph"]["sha256"],
                            "source_sha256": source_sha,
                            "precompile_manifest_sha256": manifest_initial["sha256"],
                            "executable_sha256": exe_initial["sha256"]})
    renderer_report["native_iterations"] = [int(value) for row in
        (out / "sound_events.csv").read_text().splitlines() if row.startswith("native_counts,")
        for value in row.split(",")[1:]]
    dump(out / "renderer.json", renderer_report)
    prior_report = json.loads((previous / "renderer.json").read_text())
    metric_comparison = {key: value == prior_report[key] for key, value in raw_report.items()
                         if key not in ("host_cpu_seconds", "scenario")}
    zero_errors = ("capacity_failures", "read_failures", "lifetime_errors", "missing_resources",
                   "unsupported_seen", "stale_views", "command_drops", "vram_bounds_errors")
    checks = {
        "run_exit_zero": result.returncode == 0,
        "identities_unchanged": all(unchanged.values()),
        "exact_ticks": raw_report["ticks"] == raw_report["frames_built"] == 130000,
        "lag_two": raw_report["display_lag"] == 2 and raw_report["frames_presented"] == 129998,
        "renderer_error_counters_zero": all(raw_report[key] == 0 for key in zero_errors),
        "nine_r05_snapshots_byte_and_field_equal": all(c["raw_json_equal"] and c["reported_tick_matches"]
            and all(c["fields_equal"].values()) for c in comparisons),
        "previous_renderer_metrics_equal_except_host_cpu_time": all(metric_comparison.values()),
        "previous_renderer_native_counts_equal": renderer_report["native_iterations"] == prior_report["native_iterations"],
        "previous_renderer_transition_bytes_equal": (out / "transitions.csv").read_bytes() == (previous / "transitions.csv").read_bytes(),
        "previous_renderer_sound_event_bytes_equal": (out / "sound_events.csv").read_bytes() == (previous / "sound_events.csv").read_bytes(),
        "previous_renderer_nine_snapshot_bytes_equal": all((out / f"tick{t}_board.json").read_bytes() ==
            (previous / f"tick{t}_board.json").read_bytes() for t in TICKS),
    }
    report = {
        "scope": raw_report["scope"],
        "all_pass": all(checks.values()),
        "checks": checks,
        "identities_unchanged_after_run": unchanged,
        "precompile_manifest": manifest_initial,
        "executable": exe_initial,
        "renderer_report": identity(out / "renderer.json"),
        "renderer_raw_report": identity(out / "renderer_raw.json"),
        "transitions": identity(out / "transitions.csv"),
        "sound_events": identity(out / "sound_events.csv"),
        "snapshots": comparisons,
        "previous_renderer_metric_comparison": metric_comparison,
        "timing": {"run_started_utc": run_utc, "run_ended_utc": run_ended_utc,
                   "build_wall_seconds": build_elapsed, "run_wall_seconds": run_elapsed,
                   "renderer_host_cpu_seconds": raw_report["host_cpu_seconds"],
                   "total_verifier_wall_seconds": time.monotonic() - started,
                   "interpretation": "Host diagnostic cost only; no Saturn performance claim"},
    }
    dump(out / "verified.json", report)
    print(json.dumps({"all_pass": report["all_pass"], "checks": checks,
                      "verified_sha256": sha(out / "verified.json"), "timing": report["timing"]}, indent=2), flush=True)
    return 0 if report["all_pass"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
