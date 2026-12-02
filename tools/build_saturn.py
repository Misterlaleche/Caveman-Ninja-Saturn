#!/usr/bin/env python3
"""Isolated, reproducible SH-2 build using the user's Jo Engine SDK.

No objects or settings are written into the SDK or another port. Every command
and input hash is retained in the output directory. This verifies compilation
and disc contents; it does not claim hardware execution.
"""
from __future__ import annotations
import argparse
import concurrent.futures
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
SDK_SHA256 = "341209b0216f2e2247f26946a192cfe295d69a38df99c6639c86ee524eed5383"
ENGINE_UNITS = "font input physics core math malloc tools palette sprites map list sprite_animator image vdp2 time vdp1_command_pipeline vdp2_malloc smpc dsp fs".split()

def digest(path):
    with Path(path).open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()

def dump(path, value):
    path.write_text(json.dumps(value, indent=2, sort_keys=True) + "\n")

def application_inputs_sha256(root):
    root = Path(root)
    result = {str(s.relative_to(root)): digest(s)
              for directory in (root / "src", root / "tools")
              for s in sorted(directory.rglob("*"))
              if s.is_file() and s.suffix in (".c", ".h", ".inc", ".py")}
    # sound.c includes this generated file even in a disabled-audio build.
    # Disc PCM/WAV hashes cannot bind the compiled command/rate/loop mapping.
    catalog = root / "data/audio/catalog.inc"
    if not catalog.is_file():
        raise ValueError("Compiled audio catalog is missing: " + str(catalog))
    result["data/audio/catalog.inc"] = digest(catalog)
    manifest = catalog.with_name("manifest.json")
    if manifest.is_file():
        result["data/audio/manifest.json"] = digest(manifest)
    return result

def disc_inputs(program, assets=None, graphics=None, audio_dir=None):
    program = Path(program)
    if not program.is_file() or program.stat().st_size != 0xc0000:
        raise ValueError("Disc requires the 0xc0000-byte original main program")
    if (assets is None) == (graphics is None):
        raise ValueError("Choose exactly one of --assets or --stream-assets")
    inputs = {"MAIN.BIN": program}
    source = Path(graphics if graphics is not None else assets)
    if not source.is_file() or source.stat().st_size == 0:
        raise ValueError("Graphics input is missing or empty")
    if graphics is not None:
        with source.open("rb") as stream:
            magic = stream.read(8)
        if source.stat().st_size % 2048 or magic != b"CNJGS01\0":
            raise ValueError("Stream graphics require a complete CNJGS01 sector file")
    inputs["GRAPH.BIN" if graphics is not None else "ASSET.BIN"] = source
    if audio_dir is not None:
        audio_dir = Path(audio_dir)
        if not audio_dir.is_dir():
            raise ValueError("Audio disc directory is missing")
        payload = [p for p in sorted(audio_dir.iterdir())
                   if p.is_file() and p.suffix.upper() in (".BIN", ".WAV", ".PCM")]
        if not payload:
            raise ValueError("Audio disc directory has no payload")
        reserved = {"0.BIN", "MAIN.BIN", "ASSET.BIN", "GRAPH.BIN", "ABS.TXT", "CPY.TXT", "BIB.TXT"}
        for path in payload:
            if (not re.fullmatch(r"[A-Z0-9_]{1,8}\.[A-Z0-9]{1,3}", path.name)
                    or path.name in reserved or path.stat().st_size == 0):
                raise ValueError("Invalid or conflicting audio filename: " + path.name)
            inputs[path.name] = path
    return inputs

def stage_disc_files(directory, inputs):
    directory = Path(directory)
    if directory.is_symlink():
        raise ValueError("Disc staging directory must not be a symlink")
    directory.mkdir(parents=True, exist_ok=True)
    previous = list(directory.iterdir())
    if any(p.is_symlink() or not p.is_file() for p in previous):
        raise ValueError("Disc staging contains a symlink or unexpected directory")
    for name, source in inputs.items():
        if Path(name).name != name or not Path(source).is_file():
            raise ValueError("Invalid disc input mapping")
    for path in previous:
        if path.name not in inputs:
            path.unlink()
    for name, source in inputs.items():
        shutil.copyfile(source, directory / name)

def extract_sdk(archive, destination, linux=False):
    if digest(archive) != SDK_SHA256:
        raise ValueError("The supplied SDK differs from the pinned Jo Engine 2026.3 input")
    prefixes = ["joengine-2026.3/jo_engine/", "joengine-2026.3/Compiler/COMMON/",
                "joengine-2026.3/Compiler/WINDOWS/sh-elf/include/"]
    if linux:
        prefixes.append("joengine-2026.3/Compiler/LINUX/")
    with zipfile.ZipFile(archive) as z:
        for info in z.infolist():
            if info.is_dir() or not any(info.filename.startswith(p) for p in prefixes):
                continue
            relative = Path(info.filename)
            if relative.is_absolute() or ".." in relative.parts:
                raise ValueError("Unsafe SDK archive member")
            target = destination / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(z.read(info))
            if linux and ("/bin/" in info.filename or "/libexec/" in info.filename or "/Other Utilities/" in info.filename):
                target.chmod(0o755)
    return destination / "joengine-2026.3"

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--sdk", type=Path, default=ROOT / ".sdk/joengine-2026.3")
    p.add_argument("--sdk-zip", type=Path)
    p.add_argument("--compiler", type=Path, help="Read-only Compiler/LINUX directory")
    p.add_argument("--output", type=Path, default=ROOT / "build/saturn")
    graphics_options = p.add_mutually_exclusive_group()
    graphics_options.add_argument("--assets", type=Path)
    graphics_options.add_argument("--stream-assets", type=Path, help="Complete sector-aligned GRAPH.BIN")
    p.add_argument("--audio-dir", type=Path, help="Flat original-audio PCM/WAV disc payload directory")
    p.add_argument("--music-buffer", type=int, default=262144,
                   help="Jo music work-RAM bytes; power of two, at least 16384 (default: 262144)")
    p.add_argument("--program", type=Path, default=ROOT / "data/regions/maincpu.bin")
    p.add_argument("--iso-tool", type=Path)
    p.add_argument("--disc", action="store_true")
    p.add_argument("--fast-polls", action="store_true", help="Use the differentially verified original-ROM wait-loop batching")
    p.add_argument("--native-blocks", action="store_true", help="Use verified native original-ROM sprite/record loops")
    p.add_argument("--native-routines", action="store_true", help="Use verified native display, movement and collision functions")
    p.add_argument("--slice-exec", action="store_true", help="Use differentially verified per-slice CPU fault recovery")
    p.add_argument("--revision", choices=("R01", "R03", "R04", "R05", "R06", "R10", "R11", "R12", "R13", "R13A", "R14"), default="R01",
                   help="Disc metadata and artifact names; R01 preserves the baseline naming")
    p.add_argument("--jobs", type=int, default=4)
    args = p.parse_args()
    if args.music_buffer < 16384 or args.music_buffer & (args.music_buffer-1):
        p.error("--music-buffer must be a power of two, at least 16384")
    payload = disc_inputs(args.program, args.assets, args.stream_assets, args.audio_dir) if args.disc else {}
    name = "CNINJA_" + args.revision
    out = args.output.resolve()
    sdk = args.sdk.resolve()
    if not (sdk / "jo_engine/jo/jo.h").is_file():
        if not args.sdk_zip:
            p.error("Provide --sdk or --sdk-zip")
        sdk = extract_sdk(args.sdk_zip, sdk.parent, linux=not args.compiler)
    compiler = (args.compiler or sdk / "Compiler/LINUX").resolve()
    cc = compiler / "bin/sh-none-elf-gcc-8.2.0"
    objcopy = compiler / "bin/sh-none-elf-objcopy"
    if not cc.is_file():
        if args.sdk_zip and not args.compiler:
            sdk = extract_sdk(args.sdk_zip, sdk.parent, linux=True)
        if not cc.is_file():
            p.error("SH-2 GCC 8.2.0 not found; provide --compiler or --sdk-zip")
    out.mkdir(parents=True, exist_ok=True)
    (out / "objects").mkdir(exist_ok=True)
    (out / "logs").mkdir(exist_ok=True)
    (out / "tmp").mkdir(exist_ok=True)
    env = os.environ.copy()
    for key in ("GCC_EXEC_PREFIX", "COMPILER_PATH", "LIBRARY_PATH", "CPATH", "C_INCLUDE_PATH", "CPLUS_INCLUDE_PATH"):
        env.pop(key, None)
    env.update(COMPILER_PATH=os.pathsep.join(str(compiler / s) for s in ("libexec/gcc/sh-none-elf/8.2.0", "sh-none-elf/bin")),
               LIBRARY_PATH=os.pathsep.join(str(compiler / s) for s in ("lib/gcc/sh-none-elf/8.2.0", "sh-none-elf/lib")),
               TMPDIR=str(out / "tmp"), LC_ALL="C")
    jo = sdk / "jo_engine"
    common = sdk / "Compiler/COMMON"
    defines = ["JO_FRAMERATE=1", "JO_FRAMERATE_DYNAMIC", "JO_COMPILE_WITH_FS_SUPPORT",
               "JO_COMPILE_WITH_PRINTF_SUPPORT", "JO_GLOBAL_MEMORY_SIZE_FOR_MALLOC=16384",
               "JO_VDP1_MAX_COMMANDS=640", "JO_MAX_SPRITE=16", "JO_MAX_FILE_IN_IMAGE_PACK=32",
               "JO_MAP_MAX_LAYER=8", "JO_MAX_SPRITE_ANIM=16",
               "JO_MAX_FS_BACKGROUND_JOBS=" + str(2 if args.audio_dir else 1),
               "JO_SCREEN_WIDTH=320", "JO_SCREEN_HEIGHT=240", "JO_NTSC_VERSION", "CN_SATURN", "NDEBUG"]
    defines.append("CN_FAST_POLLS=" + str(int(args.fast_polls)))
    defines.append("CN_NATIVE_BLOCKS=" + str(int(args.native_blocks)))
    defines.append("CN_NATIVE_ROUTINES=" + str(int(args.native_routines)))
    defines.append("CN_SLICE_EXEC=" + str(int(args.slice_exec)))
    defines.append("CN_STREAM_ASSETS=" + str(int(args.stream_assets is not None)))
    defines.append("CN_AUDIO=" + str(int(args.audio_dir is not None)))
    if args.audio_dir:
        defines += ["JO_COMPILE_WITH_AUDIO_SUPPORT", "JO_AUDIO_MUSIC_BUFFER_SIZE=" + str(args.music_buffer)]
    defines.append('CN_BUILD_REVISION="' + args.revision + '"')
    flags = ["-m2", "-mb", "-O2", "-flto", "-std=gnu11", "-fms-extensions", "-fno-common",
             "-fno-builtin", "-fno-ident", "-fno-unwind-tables", "-fno-asynchronous-unwind-tables",
             "-ffunction-sections", "-fdata-sections", "-fno-isolate-erroneous-paths-dereference",
             "-Wall", "-Wextra", "-Wno-unused-parameter", "-Werror=incompatible-pointer-types",
             "-I" + str(jo), "-I" + str(sdk / "Compiler/WINDOWS/sh-elf/include"),
             "-I" + str(ROOT / "src")] + ["-D" + s for s in defines]
    sources = sorted((ROOT / "src").glob("*.c")) + sorted((ROOT / "src/core/src/m68k").glob("*.c"))
    if not (ROOT / "src/board.c").is_file() or not (ROOT / "src/video.c").is_file():
        raise ValueError("Application sources incomplete")
    engine_units = ENGINE_UNITS + (["audio"] if args.audio_dir else [])
    sources += [jo / (name + ".c") for name in engine_units]
    sources.append(jo / "start.S")
    sdk_inputs = set(s for s in sources if s.is_relative_to(sdk))
    sdk_inputs.update(s for directory in (jo, sdk / "Compiler/WINDOWS/sh-elf/include")
                      for s in directory.rglob("*") if s.is_file() and s.suffix in (".h", ".inc"))
    sdk_inputs.update(common / name for name in ("jo.linker", "IP.BIN", "JoEngineIsoToBin.c"))
    effective_sdk = {str(s.relative_to(sdk)): digest(s) for s in sorted(sdk_inputs)}
    sdk_provenance = {"expected_archive_sha256": SDK_SHA256,
                      "archive_verified": False, "effective_inputs_match_archive": None}
    if args.sdk_zip:
        archive_sha = digest(args.sdk_zip)
        if archive_sha != SDK_SHA256:
            raise ValueError("The supplied SDK archive differs from the pinned Jo Engine 2026.3 input")
        with zipfile.ZipFile(args.sdk_zip) as archive:
            mismatches = [relative for relative, sha in effective_sdk.items()
                          if hashlib.sha256(archive.read("joengine-2026.3/" + relative)).hexdigest() != sha]
        if mismatches:
            raise ValueError("Effective SDK inputs differ from the supplied archive: " + ", ".join(mismatches))
        sdk_provenance.update(archive_verified=True, archive_sha256=archive_sha,
                              effective_inputs_match_archive=True)
    receipt = {"status": "building", "sdk_provenance": sdk_provenance,
               "effective_sdk_inputs_sha256": effective_sdk,
               "compiler_sha256": digest(cc), "resolution": [320, 240],
               "fast_polls": args.fast_polls,
               "native_blocks": args.native_blocks,
               "native_routines": args.native_routines,
               "slice_exec": args.slice_exec,
               "stream_assets": args.stream_assets is not None,
               "audio": args.audio_dir is not None,
               "music_work_buffer_bytes": args.music_buffer if args.audio_dir else 0,
               "disc_inputs_sha256": {name: digest(path) for name, path in payload.items()},
               "revision": args.revision,
               "cartridge_required": False, "physical_saturn_tested": False,
               "source_sha256": {str(s): digest(s) for s in sources}, "commands": []}
    receipt["application_inputs_sha256"] = application_inputs_sha256(ROOT)
    dump(out / "build_receipt.json", receipt)

    def compile_one(item):
        index, source = item
        name = f"{index:02d}_{source.stem}"
        obj = out / "objects" / (name + ".o")
        command = [str(cc), *flags, "-c", str(source), "-o", str(obj)]
        run = subprocess.run(command, env=env, cwd=out, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        (out / "logs" / (name + ".log")).write_text(run.stdout)
        return source, obj, command, run.returncode, run.stdout

    with concurrent.futures.ThreadPoolExecutor(max_workers=max(1, min(args.jobs, 8))) as pool:
        results = list(pool.map(compile_one, enumerate(sources)))
    failed = []
    for source, obj, command, status, log in results:
        receipt["commands"].append(command)
        if status:
            failed.append(str(source))
            print(log, file=sys.stderr)
    if failed:
        receipt.update(status="compile_failed", failed=failed)
        dump(out / "build_receipt.json", receipt)
        return 1

    def run(command, name, cwd=out):
        receipt["commands"].append([str(s) for s in command])
        result = subprocess.run([str(s) for s in command], cwd=cwd, env=env, text=True,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        (out / "logs" / name).write_text(result.stdout)
        if result.returncode:
            receipt.update(status="failed", failed_command=[str(s) for s in command])
            dump(out / "build_receipt.json", receipt)
            print(result.stdout, file=sys.stderr)
            raise subprocess.CalledProcessError(result.returncode, command)

    elf = out / (name + ".elf")
    raw = out / (name + ".raw")
    run([cc, "-m2", "-mb", "-O2", "-flto", "-Wl,--gc-sections", "-Wl,--relax",
         "-Wl,-T," + str(common / "jo.linker"), "-Wl,-Map," + str(out / (name + ".map")),
         "-Wl,-e,_jo_start", "-nostartfiles", *[r[1] for r in results],
         "-Wl,--start-group", "-lc", "-lgcc", "-lnosys", "-Wl,--end-group", "-o", elf], "link.log")
    run([objcopy, "-O", "binary", elf, raw], "objcopy.log")
    from verify_elf import verify_elf
    receipt["elf_verification"] = verify_elf(elf, raw)
    receipt["raw_bytes"] = raw.stat().st_size

    if args.disc:
        iso_tool = args.iso_tool or shutil.which("genisoimage") or shutil.which("mkisofs")
        if not iso_tool:
            raise ValueError("Install genisoimage or provide --iso-tool")
        cd = out / "cd"
        stage_disc_files(cd, {"0.BIN": raw, **payload})
        for name in ("ABS.TXT", "CPY.TXT", "BIB.TXT"):
            (cd / name).write_text("Caveman Ninja Saturn " + args.revision + " development build. Original game: Data East.\n")
        template = bytearray((common / "IP.BIN").read_bytes())
        def field(offset, size, value):
            encoded = value.encode("ascii")
            if len(encoded) > size: raise ValueError("IP metadata too long")
            template[offset:offset + size] = encoded.ljust(size, b" ")
        field(0x10, 16, "JO-ENGINE")
        field(0x20, 10, "CN-SATR13A" if args.revision == "R13A" else "CN-SAT-" + args.revision)
        field(0x2a, 6, {"R01": "V0.010", "R03": "V0.030", "R04": "V0.040", "R05": "V0.050", "R06": "V0.060", "R10": "V0.100", "R11": "V0.110", "R12": "V0.120", "R13": "V0.130", "R13A": "V0.131", "R14": "V0.140"}[args.revision])
        field(0x30, 8, {"R01": "20261127", "R03": "20261128", "R04": "20261129", "R05": "20261129", "R06": "20261129", "R10": "20261129", "R11": "20261129", "R12": "20261130", "R13": "20261130", "R13A": "20261201", "R14": "20261202"}[args.revision])
        field(0x50, 16, "J")
        field(0x60, 112, "CAVEMAN NINJA SATURN " + args.revision)
        boot = out / "game.ip.bin"
        boot.write_bytes(template)
        iso = out / ("CNINJA_" + args.revision + ".iso")
        run([iso_tool, "-quiet", "-sysid", "SEGA SATURN", "-volid", "CNINJA_" + args.revision,
             "-volset", "CNINJA_" + args.revision, "-publisher", "HOMEBREW DEVELOPMENT", "-preparer", "HOMEBREW DEVELOPMENT",
             "-appid", "CNINJA_" + args.revision, "-generic-boot", boot, "-full-iso9660-filenames", "-o", iso, cd], "iso.log")
        cue = out / ("CNINJA_" + args.revision + ".cue")
        cue.write_text('FILE "' + iso.name + '" BINARY\n  TRACK 01 MODE1/2048\n    INDEX 01 00:00:00\n')
        converter = compiler / "Other Utilities/JoEngineIsoToBin"
        if not converter.is_file():
            converter = out / "JoEngineIsoToBin"
            run(["cc", "-O2", common / "JoEngineIsoToBin.c", "-o", converter], "build_converter.log")
        run([converter, iso, out / ("CNINJA_" + args.revision + ".bin"), cue], "bin.log")
        # Read every resource back out of ISO9660, independent of the input directory.
        sys.path.insert(0, str(ROOT / "tools"))
        from verify_disc import verify_disc
        receipt["disc_verification"] = verify_disc(out / ("CNINJA_" + args.revision + ".bin"), cd)
    receipt["artifacts"] = {p.name: {"bytes": p.stat().st_size, "sha256": digest(p)}
                            for p in out.glob("CNINJA_" + args.revision + ".*") if p.is_file()}
    receipt["application_inputs_unchanged"] = (
        application_inputs_sha256(ROOT) == receipt["application_inputs_sha256"])
    receipt["disc_inputs_unchanged"] = (
        {name: digest(path) for name, path in payload.items()} == receipt["disc_inputs_sha256"])
    if not receipt["application_inputs_unchanged"] or not receipt["disc_inputs_unchanged"]:
        receipt["status"] = "source_changed_during_build"
        dump(out / "build_receipt.json", receipt)
        raise ValueError("Application or disc inputs changed during compilation; rebuild from stable sources")
    receipt["status"] = "compiled_and_disc_verified" if args.disc else "compiled"
    dump(out / "build_receipt.json", receipt)
    print(json.dumps({"status": receipt["status"], "raw_bytes": receipt["raw_bytes"], "output": str(out)}, indent=2))
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
