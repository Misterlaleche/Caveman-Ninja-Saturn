#!/usr/bin/env python3
"""Package the committed R04 release and its selected reproducibility evidence.

Run after the final retail run, both accepted CPU benchmarks and host comparison
have finished. --list is read-only and may be used before those runs exist.
No emulator, SDK, BIOS or host test executable is included. Files are streamed
through SHA-256/CRC checks and ZIP writing; no second tree of large WAVs is made.

Examples:
  python3 tools/package_r04.py --list
  python3 tools/package_r04.py --output /path/Caveman_Ninja_Saturn_R04.zip

The same committed inputs produce the same ZIP with the same Python/zlib/Git
versions. ZIP order, timestamps, permissions and compression settings are fixed.
Historical receipts retain their original absolute paths; PACKAGE_MANIFEST.json
describes the actual archive selection, including deliberately omitted captures.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import re
import stat
import subprocess
import tempfile
import wave
import zipfile
import zlib

ROOT = Path(__file__).resolve().parents[1]
BASE_COMMIT = "59cb28ce563f7a47c17e8e7e221de8239f83c98c"
PREFIX = "Caveman_Ninja_Saturn_R04/"
STAMP = (2026, 11, 29, 0, 0, 0)
CHUNK = 1024 * 1024
SOURCE_DIRS = ("src", "tools", "tests", "docs", "experiments")
TOP_FILES = ("README.md", "STATUS.md", "THIRD_PARTY.md", "Makefile", ".gitignore")
SKIP_DIRS = {".git", ".sdk", "__pycache__", ".pytest_cache", "build", "objects",
             "runtime_state", "runtime", "cache", "tmp", "temp", "nvram", "states"}
SKIP_SUFFIXES = {".pyc", ".pyo", ".o", ".a", ".so", ".dll", ".exe", ".class",
                 ".jar", ".iso", ".elf", ".lck", ".lock", ".tcd"}
EVIDENCE_SUFFIXES = {".json", ".md", ".txt", ".csv", ".tsv", ".log", ".diff",
                     ".patch", ".asm", ".c", ".cpp", ".h", ".inc", ".py",
                     ".lua", ".java", ".cfg", ".png", ".jpg", ".svg", ".wav",
                     ".pcm", ".bin", ".gpr", ".gbf", ".prp", ".dat", ".bak"}
NATIVE_CHECKS = ("process_exited_cleanly", "application_running_without_load_error",
                 "requested_tick_reached", "native_320x240_noninterlaced",
                 "video_without_reported_losses", "assets_without_reported_losses",
                 "stream_cache_without_failures", "stream_disc_without_failures",
                 "audio_backend_ready", "audio_transport_without_losses",
                 "audio_commands_have_assets", "audio_music_and_effects_exercised")


def safe_name(value):
    """Use portable, normalized relative ZIP names, including for receipt keys."""
    value = str(value)
    parts = PurePosixPath(value).parts
    if (not value or value.startswith("/") or "\\" in value or ":" in value
            or "\x00" in value or any(p in (".", "..") for p in value.split("/"))
            or not parts or PurePosixPath(value).as_posix() != value):
        raise ValueError(f"Unsafe relative path: {value!r}")
    return value


def regular(path, directory=False):
    """Reject symlinks at every level, not only the last component."""
    path = Path(os.path.abspath(path))
    for part in (path, *path.parents):
        if part.is_symlink():
            raise ValueError(f"Symlink is not a package input: {part}")
    mode = path.stat().st_mode
    if not (stat.S_ISDIR(mode) if directory else stat.S_ISREG(mode)):
        raise ValueError(f"Expected {'directory' if directory else 'regular file'}: {path}")
    return path


def signature(path):
    s = regular(path).stat()
    return s.st_dev, s.st_ino, s.st_size, s.st_mtime_ns, s.st_ctime_ns


def stream_info(stream, destination=None):
    digest, crc, size = hashlib.sha256(), 0, 0
    while data := stream.read(CHUNK):
        digest.update(data)
        crc = zlib.crc32(data, crc)
        size += len(data)
        if destination is not None:
            destination.write(data)
    return {"bytes": size, "sha256": digest.hexdigest(), "crc32": f"{crc & 0xffffffff:08x}"}


def git(*arguments, text=True):
    return subprocess.check_output(["git", *arguments], cwd=ROOT, text=text)


class Package:
    def __init__(self, args):
        self.args = args
        self.files = {}
        self.source_files = set()
        self.missing = []
        self.runs = {}
        self.snapshots = {}
        self.builds = {}
        self.cached = {}
        self.allowed_snapshots = {
            Path(os.path.abspath(p)) for p in (
                ROOT, ROOT / "../r04_baseline_source", ROOT / "../r04_cpu_candidate_source",
                ROOT / "../r04_cpu_corrected_source", ROOT / "../r04_integrated_rejected_source",
                ROOT / "../r04_integrated_19_source", *args.snapshot_root)}

    def local(self, value):
        p = Path(value)
        p = Path(os.path.abspath(p if p.is_absolute() else ROOT / p))
        if not p.is_relative_to(ROOT):
            raise ValueError(f"Release paths must be inside the checkout: {p}")
        return p

    def name(self, path):
        return safe_name(self.local(path).relative_to(ROOT).as_posix())

    def absent(self, path):
        if self.args.list:
            self.missing.append(str(path))
            return False
        raise ValueError(f"Required release input is missing: {path}")

    def add(self, path, name=None, committed=False):
        path = Path(path)
        if not path.exists() and not path.is_symlink():
            return self.absent(path)
        path = regular(path)
        name = safe_name(name if name is not None else self.name(path))
        if name in self.files and self.files[name] != path:
            raise ValueError(f"Two inputs claim archive name: {name}")
        self.files[name] = path
        if committed:
            self.source_files.add(name)
        return True

    def read(self, path):
        if not Path(path).exists():
            self.absent(path)
            return {}
        return json.loads(regular(path).read_text())

    def info(self, path):
        path = regular(path)
        before = signature(path)
        if path not in self.cached or self.cached[path][0] != before:
            with path.open("rb") as source:
                value = stream_info(source)
            if before != signature(path) or value["bytes"] != before[2]:
                raise ValueError(f"Input changed while hashing: {path}")
            self.cached[path] = before, value
        return self.cached[path][1]

    def match(self, path, expected, size=None):
        actual = self.info(path)
        if actual["sha256"] != expected or (size is not None and actual["bytes"] != size):
            raise ValueError(f"Hash/size differs from recorded evidence: {path}")
        return actual

    def tree(self, root, *, evidence=False, committed=False):
        if not root.exists():
            self.absent(root)
            return
        regular(root, directory=True)
        for parent, directories, names in os.walk(root, followlinks=False):
            directories[:] = sorted(d for d in directories if d not in SKIP_DIRS
                                    and not (evidence and d in {
                                        "native", "checkpoints", "snapshots", "generated_source"}))
            for d in directories:
                regular(Path(parent) / d, directory=True)
            for name in sorted(names):
                path = Path(parent) / name
                suffix = path.suffix.lower()
                if suffix in SKIP_SUFFIXES or (evidence and suffix not in EVIDENCE_SUFFIXES):
                    continue
                regular(path)
                # Extensionless host test runners are not reproducibility source.
                with path.open("rb") as stream:
                    if stream.read(4) in (b"\x7fELF", b"MZ\x90\x00"):
                        continue
                self.add(path, committed=committed)

    def native_run(self, directory, role):
        name = self.name(directory)
        for filename in ("report.json", "observations.json", "plan.json", "run.log"):
            self.add(directory / filename)
        report = self.read(directory / "report.json")
        plan = self.read(directory / "plan.json")
        latest = report.get("latest") or {}
        final_state = None
        if latest.get("file"):
            checkpoint = Path(latest["file"]).name
            safe_name(checkpoint)
            final_state = directory / "checkpoints" / checkpoint
            self.add(final_state)
            board = final_state.with_name(final_state.stem + "_board.json")
            if latest.get("application_loaded") or board.exists():
                self.add(board)
        elif not self.args.list:
            raise ValueError(f"Native report has no final checkpoint: {directory}")
        shots = sorted((directory / "native/snaps").glob("*.png"))
        chosen = sorted({0, len(shots) // 3, 2 * len(shots) // 3, len(shots) - 1}) if shots else []
        for i in chosen:
            self.add(shots[i])
        audio = directory / "native/output.wav"
        if audio.exists() or plan.get("audio_recording") or role == "retail_acceptance":
            self.add(audio)
        self.runs[name] = {
            "role": role, "acceptance_passed": report.get("acceptance", {}).get("passed"),
            "required_for_release": role == "retail_acceptance",
            "launched_disc_hashes_recorded": bool(plan.get("cue_sha256") and plan.get("bin_sha256")),
            "disc_inputs_unchanged": report.get("disc_inputs_unchanged"),
            "final_state": self.name(final_state) if final_state is not None else None,
            "selected_screenshots": [self.name(shots[i]) for i in chosen],
            "audio_recording": self.name(audio) if audio.exists() else None,
        }
        return report, plan

    def build(self, directory, *, retail=False, required=True):
        receipt = self.read(directory / "build_receipt.json")
        self.add(directory / "build_receipt.json")
        stem = "CNINJA_" + receipt.get("revision", "R04")
        for suffix in (".elf", ".raw", ".map"):
            path = directory / (stem + suffix)
            if required or path.exists():
                self.add(path)
        if required or (directory / "logs").exists():
            self.tree(directory / "logs")
        if retail:
            for suffix in (".bin", ".cue"):
                self.add(directory / (stem + suffix), stem + suffix)
        self.builds[self.name(directory)] = receipt
        return receipt

    def benchmark_sources(self, directory):
        """Materialize linked snapshots from an explicit, hash-bound allowlist.

        Never traverse generated_source links. Only receipt-enumerated source
        paths are read from the known frozen source roots. The ZIP gets regular
        files, so the resulting snapshot is usable without those external roots.
        """
        provenance = self.read(directory / "diagnostic_provenance.json")
        original = self.read(directory / "source_sha256.json")
        receipt = self.builds.get(self.name(directory / "build"), {})
        recorded = receipt.get("application_inputs_sha256", {})
        declared = provenance.get("source")
        source_root = Path(os.path.abspath(declared)) if declared else None
        generated = directory / "generated_source"
        materialized = []
        for relative, expected in sorted(recorded.items()):
            safe_name(relative)
            if (PurePosixPath(relative).parts[0] not in ("src", "tools")
                    and relative not in ("data/audio/catalog.inc", "data/audio/manifest.json")):
                raise ValueError(f"Unexpected benchmark source input: {relative}")
            candidate = generated / relative
            # A previously packaged snapshot consists of regular files already.
            linked = any(p.is_symlink() for p in (candidate, *candidate.parents))
            if linked or not candidate.is_file():
                if source_root not in self.allowed_snapshots:
                    raise ValueError(f"Unapproved frozen source root: {source_root}; use --snapshot-root")
                candidate = source_root / relative
            self.add(candidate, self.name(generated) + "/" + relative)
            if not self.args.list:
                self.match(candidate, expected)
                if relative != "src/main.c" and original.get(relative) != expected:
                    raise ValueError(f"Benchmark changed an unlisted source: {directory}/{relative}")
            materialized.append(relative)
        # The early build receipts predate catalog hashing; keep the exact frozen
        # catalog they consumed and label that provenance limit in the manifest.
        unrecorded = []
        if source_root in self.allowed_snapshots:
            for relative in ("data/audio/catalog.inc", "data/audio/manifest.json"):
                candidate = source_root / relative
                if relative not in recorded and candidate.is_file():
                    self.add(candidate, self.name(generated) + "/" + relative)
                    unrecorded.append(relative)
            if original:
                original_main = source_root / "src/main.c"
                self.add(original_main, self.name(directory) + "/original_main.c")
                if not self.args.list:
                    for relative, expected in original.items():
                        safe_name(relative)
                        if (PurePosixPath(relative).parts[0] not in ("src", "tools")
                                and relative not in ("data/audio/catalog.inc", "data/audio/manifest.json")):
                            raise ValueError(f"Unexpected original source key: {relative}")
                        self.match(source_root / relative, expected)
        if not self.args.list and recorded:
            self.match(generated / "src/main.c", provenance["generated_main_sha256"])
        self.snapshots[self.name(generated)] = {
            "materialized_build_inputs": materialized,
            "additional_frozen_inputs_not_bound_by_historical_receipt": unrecorded,
            "symlinks_in_archive": False,
        }

    def select(self):
        for name in TOP_FILES:
            self.add(ROOT / name, committed=True)
        for name in SOURCE_DIRS:
            self.tree(ROOT / name, committed=True)
        for name in ("data/manifest.json", "data/ASSET.BIN", "data/graphics/GRAPH.BIN"):
            self.add(ROOT / name, committed=name == "data/manifest.json")
        for name in ("data/regions", "data/decoded", "data/audio"):
            self.tree(ROOT / name)
        for name in ("data/audio/catalog.inc", "data/audio/manifest.json"):
            self.add(ROOT / name, committed=True)
        self.add(self.local(self.args.graphics_manifest), "data/graphics/manifest.json")
        self.tree(ROOT / "evidence/r04", evidence=True)
        self.tree(ROOT / "evidence/r03/ghidra", evidence=True)
        # Preserve import provenance and the R03 results used to interpret R04.
        for relative in ("evidence/rom/report.md", "evidence/r03/performance_comparison.json",
                         "evidence/r03/assets_report.json", "evidence/r03/assets_preservation.json",
                         "evidence/r03/implementation_ledger.md", "evidence/r03/review.md",
                         "evidence/r03/retail_identity.json"):
            if (ROOT / relative).is_file():
                self.add(ROOT / relative)
        # Each host replay retains its final full snapshot, not every checkpoint.
        for directory in sorted((ROOT / "evidence/r04").rglob("snapshots")):
            if directory.is_dir() and "native" not in directory.parts:
                snapshots = sorted(directory.glob("*.json"))
                if snapshots:
                    self.add(snapshots[-1])
        final_native = self.local(self.args.native)
        discovered = {p.parent for p in (ROOT / "evidence/r04").rglob("observations.json")}
        discovered.add(final_native)
        for directory in sorted(discovered):
            role = "retail_acceptance" if directory == final_native else "retained_diagnostic"
            self.native_run(directory, role)
        self.build(self.local(self.args.build), retail=True)
        # Earlier normal audio failures have distinct executables. Retain their
        # exact ELF/RAW/map and receipts without promoting them to release gates.
        for previous in ("build/r04_early", "build/r04_final2"):
            if (ROOT / previous / "build_receipt.json").exists():
                self.build(ROOT / previous)
        benchmarks = {self.local(self.args.baseline), self.local(self.args.candidate)}
        integrated = self.local(self.args.integrated)
        if integrated.exists():
            benchmarks.add(integrated)
        benchmarks.update(p.parent for p in (ROOT / "evidence/r04").glob("ab_*/diagnostic_provenance.json"))
        for directory in sorted(benchmarks):
            # Explicit CLI paths also work outside the default evidence subtree.
            if not directory.is_relative_to(ROOT / "evidence/r04"):
                self.tree(directory, evidence=True)
            self.add(directory / "benchmark_report.json")
            if self.name(directory / "native_run") not in self.runs:
                self.native_run(directory / "native_run", "retained_diagnostic")
            self.build(directory / "build")
            self.benchmark_sources(directory)
        # Native graphics fixtures have their own exact ELF and receipts. Keep
        # failed/incomplete earlier fixture builds as diagnostics without gates.
        for receipt in sorted((ROOT / "evidence/r04").rglob("build_receipt.json")):
            if receipt.parent.name == "build" and self.name(receipt.parent) not in self.builds:
                self.build(receipt.parent, required=False)

    def verify_builds(self):
        final = self.local(self.args.build)
        required_builds = {final, self.local(self.args.baseline) / "build",
                           self.local(self.args.candidate) / "build"}
        integrated = self.local(self.args.integrated)
        if integrated.exists():
            required_builds.add(integrated / "build")
        for name, receipt in self.builds.items():
            directory = ROOT / name
            if directory in required_builds and receipt.get("status") != "compiled_and_disc_verified":
                raise ValueError(f"Incomplete build receipt: {directory}")
            stem = "CNINJA_" + receipt.get("revision", "R04")
            artifacts = receipt.get("artifacts", {})
            required = ({stem + suffix for suffix in (".elf", ".raw")}
                        if directory in required_builds else set())
            if directory == final:
                required.update(stem + suffix for suffix in (".bin", ".cue"))
            if not required <= artifacts.keys():
                raise ValueError(f"Build receipt omits required artifacts: {directory}")
            for filename, info in artifacts.items():
                safe_name(filename)
                if "/" in filename:
                    raise ValueError(f"Artifact name must be flat: {filename}")
                path = directory / filename
                # ISO/staging duplicates are not package prerequisites, but verify
                # them too when they still exist in the original build directory.
                if filename in required or path.exists():
                    self.match(path, info["sha256"], info["bytes"])
        receipt = self.builds[self.name(final)]
        if (receipt.get("revision") != "R04" or receipt.get("resolution") != [320, 240]
                or receipt.get("audio") is not True or receipt.get("stream_assets") is not True
                or receipt.get("application_inputs_unchanged") is not True):
            raise ValueError("Final build must be stable R04 with 320x240, stream graphics and audio")
        recorded = receipt.get("application_inputs_sha256", {})
        current = {p.relative_to(ROOT).as_posix()
                   for name in ("src", "tools") for p in (ROOT / name).rglob("*")
                   if p.is_file() and p.suffix in (".c", ".h", ".inc", ".py")}
        current.update(("data/audio/catalog.inc", "data/audio/manifest.json"))
        if set(recorded) != current:
            raise ValueError("Final receipt source inventory differs from current application inputs")
        for name, expected in recorded.items():
            self.match(ROOT / safe_name(name), expected)
        payload = {"MAIN.BIN": ROOT / "data/regions/maincpu.bin",
                   "GRAPH.BIN": ROOT / "data/graphics/GRAPH.BIN"}
        payload.update({p.name: p for p in (ROOT / "data/audio/disc").iterdir()
                        if p.is_file() and p.suffix.upper() in (".BIN", ".WAV", ".PCM")})
        if payload.keys() != receipt.get("disc_inputs_sha256", {}).keys():
            raise ValueError("Final disc input inventory differs from current data")
        resources = receipt.get("disc_verification", {}).get("resources", {})
        for name, path in payload.items():
            self.match(path, receipt["disc_inputs_sha256"][name])
            if resources.get(name, {}).get("sha256") != self.info(path)["sha256"]:
                raise ValueError(f"Disc readback does not bind current payload: {name}")
        self.match(final / "CNINJA_R04.raw", resources["0.BIN"]["sha256"], resources["0.BIN"]["bytes"])
        cue = (final / "CNINJA_R04.cue").read_text()
        if re.findall(r'^FILE\s+"([^"\n]+)"\s+BINARY\s*$', cue, re.MULTILINE) != ["CNINJA_R04.bin"]:
            raise ValueError("Retail CUE must reference only the adjacent CNINJA_R04.bin")

    def verify_data(self):
        manifest = self.read(ROOT / "data/manifest.json")
        for key in ("regions", "decoded"):
            for item in manifest[key].values():
                self.match(ROOT / "data" / safe_name(item["path"]), item["sha256"], item["size"])
        graphics = self.read(self.local(self.args.graphics_manifest))
        self.match(ROOT / "data/graphics/GRAPH.BIN", graphics["file_sha256"], graphics["file_bytes"])
        for name, item in graphics["regions"].items():
            self.match(ROOT / "data/decoded" / (safe_name(name) + ".4bpp"), item["sha256"], item["payload_bytes"])
        audio = self.read(ROOT / "data/audio/manifest.json")
        assets = audio["assets"]
        if len(assets) != 32 or audio.get("music_count") != 12 or audio.get("fx_count") != 20:
            raise ValueError("R04 audio manifest must contain 12 music cues and 20 effects")
        filenames = [safe_name(item["filename"]) for item in assets]
        payloads = {p.name for p in (ROOT / "data/audio/disc").iterdir() if p.is_file()}
        if len(set(filenames)) != 32 or set(filenames) != payloads:
            raise ValueError("Audio payload inventory differs from the 32-entry manifest")
        for item in assets:
            self.match(ROOT / "data/audio/disc" / safe_name(item["filename"]), item["sha256"], item["bytes"])
            master = ROOT / safe_name(item["source"])
            if not master.is_relative_to(ROOT / "evidence/r04/audio"):
                raise ValueError("Audio master is outside the original-capture evidence")
            self.match(master, item["source_sha256"])
            receipt = self.read(ROOT / safe_name(item["receipt"]))
            if receipt.get("exit_code") != 0 or receipt.get("wav_sha256") != item["source_sha256"]:
                raise ValueError(f"Audio capture receipt does not bind its master: {master}")

    def verify_launched_disc(self, directory, stem, report, plan):
        if report.get("disc_inputs_unchanged") is not True:
            raise ValueError("Final native evidence must verify that launched CUE/BIN/ELF inputs stayed unchanged")
        self.match(directory / (stem + ".cue"), plan["cue_sha256"])
        self.match(directory / (stem + ".bin"), plan["bin_sha256"])
        self.match(directory / (stem + ".elf"), plan["elf_sha256"])

    def verify_runs(self):
        final = self.local(self.args.native)
        for name, selected in self.runs.items():
            directory = ROOT / name
            report = self.read(directory / "report.json")
            plan = self.read(directory / "plan.json")
            latest = report.get("latest") or {}
            if selected["final_state"] and latest.get("state_sha256"):
                self.match(ROOT / selected["final_state"], latest["state_sha256"])
            if directory != final:
                continue  # A failed historical run is evidence, not a release gate.
            acceptance = report.get("acceptance", {})
            if acceptance.get("passed") is not True or any(
                    acceptance.get("checks", {}).get(k) is not True for k in NATIVE_CHECKS):
                raise ValueError("Final native report did not pass all graphics/audio acceptance checks")
            if (plan.get("emulated_memory_writes") is not False or plan.get("state_loads") is not False
                    or plan.get("require_clean_video") is not True or plan.get("require_clean_audio") is not True):
                raise ValueError("Final native run must be a clean cold boot with ordinary inputs")
            self.verify_launched_disc(self.local(self.args.build), "CNINJA_R04", report, plan)
            with wave.open(str(final / "native/output.wav"), "rb") as wav:
                if wav.getnframes() == 0:
                    raise ValueError("Final native audio recording is empty")
                selected["recorded_audio"] = {"frames": wav.getnframes(), "rate": wav.getframerate(),
                                              "channels": wav.getnchannels(), "sample_bytes": wav.getsampwidth()}
        host_dir = self.local(self.args.host_compare)
        host = self.read(host_dir / "comparison.json")
        if host.get("passed") is not True or host.get("sources_unchanged") is not True:
            raise ValueError("Final host equivalence did not pass")
        for name, expected in host["source_sha256"].items():
            self.match(ROOT / safe_name(name), expected)
        for name, variants in host["file_sha256"].items():
            for variant, expected in variants.items():
                self.match(host_dir / safe_name(variant) / safe_name(name), expected)
        self.match(ROOT / "data/regions/maincpu.bin", host["rom_sha256"])
        benchmarks = [self.local(self.args.baseline), self.local(self.args.candidate)]
        integrated = self.local(self.args.integrated)
        if integrated.exists():
            benchmarks.append(integrated)
        for directory in benchmarks:
            report = self.read(directory / "benchmark_report.json")
            checks = ("native_acceptance", "exact_checkpoints_published", "source_unchanged",
                      "matches_host_play_v1_digests")
            if report.get("passed") is not True or any(report.get("checks", {}).get(k) is not True for k in checks):
                raise ValueError(f"Required CPU benchmark did not pass: {directory}")
            native = self.read(directory / "native_run/report.json")
            if native.get("acceptance", {}).get("passed") is not True:
                raise ValueError(f"Required CPU benchmark native run failed: {directory}")
            stem = report["artifact_stem"]
            for suffix in ("elf", "raw"):
                self.match(directory / "build" / (stem + "." + suffix), report["exact_" + suffix + "_sha256"])
            self.match(ROOT / self.runs[self.name(directory / "native_run")]["final_state"], report["final_state_sha256"])
            asset = "data/graphics/GRAPH.BIN" if report.get("graphics_mode") == "stream" else "data/ASSET.BIN"
            self.match(ROOT / asset, report["assets_sha256"])
            self.match(host_dir / "base/events.csv", report["host_events_source"]["sha256"])
            self.match(directory / "build" / (stem + ".elf"),
                       self.read(directory / "native_run/plan.json")["elf_sha256"])
            role = "accepted_cpu_benchmark"
            if directory == integrated:
                if report.get("graphics_mode") != "stream" or report.get("audio_enabled") is not True:
                    raise ValueError("Integrated benchmark must enable complete graphics and original audio")
                if any(native["acceptance"].get("checks", {}).get(k) is not True for k in NATIVE_CHECKS):
                    raise ValueError("Integrated benchmark failed graphics/audio acceptance")
                self.verify_launched_disc(directory / "build", stem, native,
                                          self.read(directory / "native_run/plan.json"))
                role = "accepted_integrated_benchmark"
            self.runs[self.name(directory / "native_run")].update(role=role, required_for_release=True)

    def verify_committed_sources(self):
        commit = git("rev-parse", "HEAD").strip()
        subprocess.run(["git", "merge-base", "--is-ancestor", BASE_COMMIT, commit], cwd=ROOT, check=True)
        algorithm = git("rev-parse", "--show-object-format").strip()
        tracked = {}
        for record in git("ls-tree", "-r", "-z", "--full-tree", "HEAD", text=False).split(b"\0"):
            if record:
                header, filename = record.split(b"\t", 1)
                mode, kind, object_id = header.decode().split()
                tracked[filename.decode()] = mode, kind, object_id
        for name in sorted(self.source_files):
            mode, kind, expected = tracked.get(name, (None, None, None))
            if kind != "blob" or mode not in ("100644", "100755"):
                raise ValueError(f"Commit this release source before packaging: {name}")
            path = self.files[name]
            size = regular(path).stat().st_size
            digest = hashlib.new(algorithm, f"blob {size}\0".encode())
            with path.open("rb") as source:
                while data := source.read(CHUNK):
                    digest.update(data)
            if digest.hexdigest() != expected:
                raise ValueError(f"Source differs from the committed history: {name}")
        return commit

    def verify(self):
        self.verify_builds()
        self.verify_data()
        self.verify_runs()
        return self.verify_committed_sources()


def zip_info(name, size):
    info = zipfile.ZipInfo(PREFIX + safe_name(name), STAMP)
    info.create_system = 3
    info.external_attr = (stat.S_IFREG | 0o644) << 16
    info.compress_type = zipfile.ZIP_DEFLATED
    info.file_size = size
    return info


def write_archive(package, output, commit):
    output = Path(os.path.abspath(output))
    if output.exists() or output.is_symlink():
        raise ValueError(f"Refusing to overwrite an existing output: {output}")
    if output.suffix.lower() != ".zip":
        raise ValueError("--output must end in .zip")
    for parent in output.parents:
        if parent.is_symlink():
            raise ValueError(f"Output parent is a symlink: {parent}")
    output.parent.mkdir(parents=True, exist_ok=True)
    regular(output.parent, directory=True)
    with tempfile.TemporaryDirectory(prefix=".cninja-r04-package-", dir=output.parent) as temporary:
        temporary = Path(temporary)
        bundle = temporary / "SOURCE_HISTORY.bundle"
        subprocess.run(["git", "-c", "pack.threads=1", "bundle", "create", str(bundle), "HEAD"],
                       cwd=ROOT, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        subprocess.run(["git", "bundle", "verify", str(bundle)], cwd=ROOT, check=True,
                       stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        if git("bundle", "list-heads", str(bundle)).strip() != commit + " HEAD":
            raise ValueError("Source bundle does not reference the verified commit")
        package.add(bundle, "SOURCE_HISTORY.bundle")
        entries = {name: package.info(path) for name, path in sorted(package.files.items())}
        manifest = {
            "release": "R04", "date": "2026-11-29", "source_commit": commit,
            "baseline_commit": BASE_COMMIT, "retail_disc": "CNINJA_R04.cue",
            "physical_saturn_tested": False,
            "selection": "Complete application source, tests, tools, docs and experiments; original ROM regions and decoded graphics; resident R03 bank, complete R04 graphics stream, all 32 audio payloads and original audio masters; saved Ghidra analysis/project; exact retail and benchmark ELF/RAW/map, receipts and logs. One final state/Board snapshot and representative screenshots are retained per native run; host replays retain final snapshots and complete event logs. SDK/JDK/Ghidra/MAME/Mednafen runtimes, BIOS, host executables, caches, ISO/staging duplicates and intermediate checkpoints are excluded.",
            "evidence_policy": "The final native run, both accepted CPU benchmarks and final host comparison are release gates; the integrated graphics/audio benchmark is also required to pass whenever its directory exists. Final retail and integrated native evidence bind launched CUE/BIN/ELF bytes and verify they stayed unchanged. Older native plans do not record CUE/BIN hashes; that historical provenance limit is explicit in native_runs. Earlier runs and the first CPU candidate are retained as superseded diagnostics, including failed or interrupted results; their original acceptance fields are never rewritten. Benchmark correctness passing alone is not a performance endorsement. Diagnostic scene probes are not natural-playthrough evidence. Historical absolute paths and lists of intermediate captures do not promise additional archive members.",
            "source_history": "SOURCE_HISTORY.bundle is verified, contains HEAD and all reachable history including the R03 baseline, and binds every committed application/source document included here. Git clone the bundle to recover history. Hash-checked benchmark generated_source files are ordinary files, not links; historical receipts that predate catalog hashing are explicitly identified below.",
            "required_evidence": {
                "retail_build": package.name(package.args.build),
                "native": package.name(package.args.native),
                "cpu_baseline": package.name(package.args.baseline),
                "cpu_candidate": package.name(package.args.candidate),
                "integrated_benchmark": (package.name(package.args.integrated)
                                         if package.local(package.args.integrated).exists() else None),
                "host_comparison": package.name(package.args.host_compare) + "/comparison.json",
            },
            "native_runs": package.runs, "benchmark_source_snapshots": package.snapshots,
            "manifest_binding": "files binds every payload member by byte length, SHA-256 and CRC32. PACKAGE_MANIFEST.json excludes itself to avoid a circular digest; its exact bytes, SHA-256 and CRC32 are independently verified and printed in the packaging result, alongside the complete ZIP SHA-256.",
            "files": entries,
        }
        payload = (json.dumps(manifest, indent=2, sort_keys=True, ensure_ascii=False) + "\n").encode()
        manifest_info = {"bytes": len(payload), "sha256": hashlib.sha256(payload).hexdigest(),
                         "crc32": f"{zlib.crc32(payload) & 0xffffffff:08x}"}
        staged = temporary / "release.zip"
        with zipfile.ZipFile(staged, "w", zipfile.ZIP_DEFLATED, compresslevel=6, allowZip64=True) as archive:
            for name, path in sorted(package.files.items()):
                regular(path)
                with path.open("rb") as source, archive.open(zip_info(name, entries[name]["bytes"]), "w") as target:
                    actual = stream_info(source, target)
                if actual != entries[name]:
                    raise ValueError(f"Input changed during ZIP writing: {name}")
            archive.writestr(zip_info("PACKAGE_MANIFEST.json", len(payload)), payload)
        # Reading every member to EOF invokes ZIP's CRC check, while independent
        # streaming digests also verify the recorded byte lengths and SHA-256s.
        verified = {**entries, "PACKAGE_MANIFEST.json": manifest_info}
        with zipfile.ZipFile(staged) as archive:
            expected_names = {PREFIX + name for name in verified}
            if set(archive.namelist()) != expected_names or len(archive.infolist()) != len(expected_names):
                raise ValueError("ZIP member inventory differs from the manifest")
            for name, expected in sorted(verified.items()):
                info = archive.getinfo(PREFIX + name)
                if info.file_size != expected["bytes"] or f"{info.CRC:08x}" != expected["crc32"]:
                    raise ValueError(f"ZIP member metadata verification failed: {name}")
                with archive.open(info) as member:
                    if stream_info(member) != expected:
                        raise ValueError(f"ZIP member verification failed: {name}")
        for path, (before, _) in package.cached.items():
            if signature(path) != before:
                raise ValueError(f"Input changed before packaging completed: {path}")
        if package.verify_committed_sources() != commit:
            raise ValueError("Git HEAD changed while packaging")
        package.verify_builds()  # Includes newly added or removed application files.
        with staged.open("rb") as source:
            result = stream_info(source)
        # An existing user file is never replaced, including one created mid-run.
        os.link(staged, output)
        return {"file": str(output), **result, "entries": len(verified), "source_commit": commit,
                "package_manifest": manifest_info, "crc_and_member_hashes_verified": True}


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--output", type=Path, help="New ZIP path; an existing file is never overwritten")
    parser.add_argument("--list", "--dry-run", dest="list", action="store_true",
                        help="List selected regular files and missing prerequisites without hashing, writing or requiring completed reports")
    parser.add_argument("--build", type=Path, default=Path("build/r04_release"))
    parser.add_argument("--native", type=Path, default=Path("evidence/r04/native_release"))
    parser.add_argument("--baseline", type=Path, default=Path("evidence/r04/ab_r03_complete"))
    parser.add_argument("--candidate", type=Path, default=Path("evidence/r04/ab_slice_corrected"))
    parser.add_argument("--integrated", type=Path, default=Path("evidence/r04/ab_integrated_release"),
                        help="Integrated graphics/audio benchmark; required to pass if its directory exists")
    parser.add_argument("--host-compare", type=Path, default=Path("evidence/r04/host_compare_accepted"))
    parser.add_argument("--graphics-manifest", type=Path, default=Path("evidence/r04/phases/graphics_stream.json"))
    parser.add_argument("--snapshot-root", type=Path, action="append", default=[],
                        help="Explicitly allow an additional frozen benchmark source root; receipt-listed files only")
    args = parser.parse_args()
    if not args.list and args.output is None:
        parser.error("--output is required unless --list is used")
    try:
        package = Package(args)
        package.select()
        if args.list:
            result = {"selection_only": True, "acceptance_and_hashes_not_checked": True,
                      "files": {name: {"bytes": path.stat().st_size} for name, path in sorted(package.files.items())},
                      "selected_bytes": sum(p.stat().st_size for p in package.files.values()),
                      "missing_prerequisites": sorted(set(package.missing)),
                      "source_history": "Generated and verified only during actual packaging",
                      "native_runs": package.runs, "benchmark_source_snapshots": package.snapshots}
        else:
            commit = package.verify()
            result = write_archive(package, args.output, commit)
        print(json.dumps(result, indent=2, sort_keys=True))
    except (OSError, ValueError, KeyError, subprocess.CalledProcessError, zipfile.BadZipFile, wave.Error) as error:
        parser.exit(2, f"R04 packaging error: {error}\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
