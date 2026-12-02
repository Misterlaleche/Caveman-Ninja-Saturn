#!/usr/bin/env python3
"""Private native SH-2 sampling experiment; never writes production sources/SDK."""
import argparse
import hashlib
import importlib.util
import json
from pathlib import Path
import shutil
import sys

BASE = Path(__file__).resolve().parent
WORK = BASE.parent.parent
SOURCE = WORK / "caveman-r15"
SNAPSHOT = BASE / "source_snapshot"
BENCHMARK = BASE / "fixed_input_frozen.py"
SDK = WORK / "host_tools/sdk/joengine-2026.3"


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def load(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


INSTRUMENTATION = r'''
/* DIAGNOSTIC ONLY. All histograms are linker-reserved BSS in HIGH work RAM.
   No low RAM, no heap allocation, no ROM mutation, no emulator memory writes.
   VBlank is not sampled by the SDK FRT sampler (same interrupt priority).
   Both builds use the same text and layout; only this nonzero data word differs. */
volatile unsigned int cn_sh2_profile_mode = @MODE@u;
typedef struct {
    unsigned int head[4];
    unsigned int histogram[JO_PROFILE_SAMPLING_BINS];
    unsigned int tail[4];
} CnSh2ProfileBuffer;
CnSh2ProfileBuffer cn_sh2_profile_buffers[3]
    __attribute__((used, externally_visible, aligned(16)));
typedef struct {
    unsigned int magic, first_tick, last_tick, phase, guard_errors;
    unsigned int address, bytes, start_cost_ms, stop_cost_ms;
} CnSh2ProfileRecord;
volatile CnSh2ProfileRecord cn_sh2_profile_records[3];

static unsigned int cn_sh2_profile_guards(unsigned int slot)
{
    unsigned int errors = 0;
    for (unsigned int i = 0; i < 4; ++i) {
        if (cn_sh2_profile_buffers[slot].head[i] != 0x434e5030u) ++errors;
        if (cn_sh2_profile_buffers[slot].tail[i] != 0x434e5031u) ++errors;
    }
    return errors;
}

static void cn_sh2_profile_before_capture(void)
{
    for (unsigned int slot = 0; slot < 3; ++slot) {
        volatile CnSh2ProfileRecord *record = &cn_sh2_profile_records[slot];
        if (record->phase != 1 || board.ticks != record->last_tick) continue;
        unsigned int before = jo_get_ticks();
        if (cn_sh2_profile_mode == 1) jo_profile_sampling_stop();
        record->stop_cost_ms = jo_get_ticks() - before;
        record->guard_errors = cn_sh2_profile_guards(slot);
        record->phase = 2;
    }
}

static void cn_sh2_profile_after_capture(void)
{
    static const unsigned int ticks[4] = {300, 360, 600, 1200};
    for (unsigned int slot = 0; slot < 3; ++slot) {
        volatile CnSh2ProfileRecord *record = &cn_sh2_profile_records[slot];
        if (record->phase || board.ticks != ticks[slot]) continue;
        unsigned int address = (unsigned int)cn_sh2_profile_buffers[slot].histogram;
        unsigned int size = sizeof(cn_sh2_profile_buffers[slot].histogram);
        record->magic = 0x434e5032u;
        record->first_tick = ticks[slot];
        record->last_tick = ticks[slot + 1];
        record->address = address;
        record->bytes = size;
        if (address < 0x06004010u || address > 0x060fbbf0u - size) {
            record->guard_errors = 0xffffffffu;
            record->phase = 3;
            continue;
        }
        for (unsigned int i = 0; i < 4; ++i) {
            cn_sh2_profile_buffers[slot].head[i] = 0x434e5030u;
            cn_sh2_profile_buffers[slot].tail[i] = 0x434e5031u;
        }
        unsigned int before = jo_get_ticks();
        if (cn_sh2_profile_mode == 1)
            jo_profile_sampling_start(cn_sh2_profile_buffers[slot].histogram, JO_NULL);
        else
            jo_memset(cn_sh2_profile_buffers[slot].histogram, 0, size);
        record->start_cost_ms = jo_get_ticks() - before;
        record->phase = 1;
    }
}
'''


def setup():
    if SNAPSHOT.exists():
        return
    BASE.mkdir(parents=True, exist_ok=True)
    baseline_hashes = {}
    for subdir in ("src", "tools"):
        shutil.copytree(SOURCE / subdir, SNAPSHOT / subdir,
                        ignore=shutil.ignore_patterns("__pycache__", "*.pyc"))
        for path in sorted((SOURCE / subdir).rglob("*")):
            if path.is_file() and path.suffix in (".c", ".h", ".inc", ".py"):
                baseline_hashes[str(path.relative_to(SOURCE))] = sha(path)
    (SNAPSHOT / "data").symlink_to(SOURCE / "data", target_is_directory=True)
    shutil.copy2(WORK / "caveman-r15/tools/benchmark/fixed_input.py", BENCHMARK)
    builder = SNAPSHOT / "tools/build_saturn.py"
    original = builder.read_text()
    modified = original.replace(
        'engine_units = ENGINE_UNITS + (["audio"] if args.audio_dir else [])',
        'engine_units = ENGINE_UNITS + ["profile"] + (["audio"] if args.audio_dir else [])')
    modified = modified.replace('defines = ["JO_FRAMERATE=1",',
                                'defines = ["JO_COMPILE_WITH_PROFILER_SUPPORT", "JO_PROFILE_SAMPLING_BINS=20480", "JO_FRAMERATE=1",')
    modified = modified.replace('flags = ["-m2", "-mb", "-O2",',
                                'flags = ["-g", "-m2", "-mb", "-O2",')
    if original == modified or modified.count('"JO_COMPILE_WITH_PROFILER_SUPPORT"') != 1:
        raise ValueError("Build anchors changed")
    builder.write_text(modified)
    (BASE / "setup_provenance.json").write_text(json.dumps({
        "diagnostic_only": True, "source": str(SOURCE),
        "source_hashes": baseline_hashes, "benchmark_sha256": sha(BENCHMARK),
        "private_build_driver_original_sha256": hashlib.sha256(original.encode()).hexdigest(),
        "private_build_driver_sha256": sha(builder),
        "SDK_modified": False, "source_snapshot_has_no_source_links": True,
        "audio": False, "state_loads": False, "ROM_patches": False,
        "emulator_memory_writes": False,
    }, indent=2) + "\n")


def validate_layout(elf, reader):
    symbols = reader.symbols(elf)
    address = symbols["cn_sh2_profile_buffers"]
    size = symbols.sizes["cn_sh2_profile_buffers"]
    if size != 3 * (81920 + 32) or not 0x06004000 <= address < address + size <= 0x060fbc00:
        raise ValueError("Histogram BSS extent is not safely inside high RAM")
    if symbols.sizes["cn_sh2_profile_records"] != 3 * 9 * 4:
        raise ValueError("Unexpected profile record layout")
    # verify_elf already rejects every load/BSS segment outside high RAM/stack.
    # Additional coverage check: the final bin is reserved for outside-code PCs.
    import subprocess
    lines = subprocess.check_output(["nm", "-n", str(elf)], text=True).splitlines()
    plain = {line.split()[-1]: int(line.split()[0], 16)
             for line in lines if len(line.split()) >= 3}
    if plain["__etext"] > 0x06004000 + 16 * (20480 - 1):
        raise ValueError("Histogram does not cover the full text section")
    if address + size > plain["__bend"] or plain["__jo_work_end"] > 0x060fbc00:
        raise ValueError("Histogram is not fully reserved before allocator/stack")
    return {"address": hex(address), "bytes": size, "bss_end": hex(plain["__bend"]),
            "work_end": hex(plain["__jo_work_end"]), "stack_bottom": "0x060fbc00",
            "heap_after_work_bytes": 0x060fbc00 - plain["__jo_work_end"],
            "text_end": hex(plain["__etext"]), "full_text_covered": True}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("control", "sample"))
    args = parser.parse_args()
    setup()
    benchmark = load("profile_benchmark", BENCHMARK)
    original_prepare = benchmark.prepare
    original_load = benchmark.load_module

    def prepare(*positional, **kwargs):
        tree = original_prepare(*positional, **kwargs)
        path = tree / "src/main.c"
        text = path.read_text()
        declaration = INSTRUMENTATION.replace("@MODE@", "1" if args.mode == "sample" else "2")
        text = text.replace("static void frame(void)\n", declaration + "\nstatic void frame(void)\n", 1)
        text = text.replace("    cn_benchmark_capture();\n",
                            "    cn_sh2_profile_before_capture();\n"
                            "    cn_benchmark_capture();\n"
                            "    cn_sh2_profile_after_capture();\n", 1)
        path.write_text(text)
        return tree

    def load_checked(name, path):
        module = original_load(name, path)
        if name == "benchmark_build":
            original_main = module.main
            def build():
                result = original_main()
                if result:
                    return result
                out = BASE / args.mode
                reader = original_load("profile_layout_reader", SNAPSHOT / "tools/native_state.py")
                layout = validate_layout(out / "build/CNINJA_R14.elf", reader)
                (out / "profile_layout.json").write_text(json.dumps(layout, indent=2) + "\n")
                return 0
            module.main = build
        return module

    benchmark.prepare = prepare
    benchmark.load_module = load_checked
    sys.argv = [str(BENCHMARK), "--source", str(SNAPSHOT), "--output", str(BASE / args.mode),
        "--sdk", str(SDK), "--sdk-zip", "/workspace/scratch/2f839389de56/project_sources/02-joengine-2026.3.zip",
        "--iso-tool", str(WORK / "host_tools/genisoimage/usr/bin/genisoimage"),
        "--runtime", str(WORK / "host_tools/mednafen_appimage/AppDir"),
        "--bios", str(WORK / "project_sources/02-mpr-17933-1-.bin"),
        "--stream-assets", str(WORK / "recovered/r13-inputs/GRAPH.BIN"),
        "--checkpoints", "300,360,600,1200",
        "--host-events", str(WORK / "host_tools/r13a_perf_trace/independent-play-v1/events.csv"),
        "--build-arg=--native-blocks", "--build-arg=--native-routines", "--build-arg=--slice-exec",
        "--build-arg=--jobs=2", "--build-arg=--revision=R14"]
    return benchmark.main()


if __name__ == "__main__":
    raise SystemExit(main())
