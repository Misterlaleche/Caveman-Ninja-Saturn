#!/usr/bin/env python3
"""Package the verified R03 source, retail image and selected evidence.

Run from the development checkout after verification and committing sources.
Large intermediate runs, SDKs, runtime caches and the Saturn BIOS are excluded.
The archive manifest enumerates the exact selection, not every original log path.
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[1]


def sha(data):
    return hashlib.sha256(data).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    files = {}

    def add(relative, archive_name=None):
        source = ROOT / relative
        if source.is_symlink() or not source.is_file():
            raise ValueError(f"Expected regular file: {source}")
        name = archive_name or str(relative)
        if name.startswith("/") or ".." in Path(name).parts:
            raise ValueError(f"Unsafe archive name: {name}")
        files[name] = source

    def tree(relative, predicate=lambda path: True):
        for path in sorted((ROOT / relative).rglob("*")):
            if (path.is_file() and not path.is_symlink()
                    and "__pycache__" not in path.parts
                    and path.suffix not in (".pyc", ".o", ".so")
                    and predicate(path)):
                add(str(path.relative_to(ROOT)))

    for name in ("README.md", "STATUS.md", "THIRD_PARTY.md", "Makefile", ".gitignore",
                 "data/manifest.json", "data/ASSET.BIN", "data/regions/maincpu.bin"):
        add(name)
    for directory in ("src", "tools", "tests", "docs", "experiments", "evidence/r02"):
        tree(directory, lambda path: "build" not in path.relative_to(ROOT).parts)
    for name in ("release_usage.json", "renderer_notes.md", "native_coverage_audit.json"):
        add("evidence/video/" + name)
    for name in ("native_report.json", "native_plan.json", "performance_windows.json", "review.md"):
        add("evidence/release/" + name)
    for name in ("performance_comparison.json", "tests.log", "assets_report.json",
                 "assets_preservation.json", "implementation_ledger.md", "review.md",
                 "retail_identity.json"):
        add("evidence/r03/" + name)
    tree("evidence/r03/review_fixes")
    tree("evidence/r03/host_compare", lambda path: path.suffix in (".json", ".csv", ".log"))
    tree("evidence/r03/ghidra", lambda path: "runtime_state" not in path.parts)
    for path in sorted((ROOT / "evidence/r03/profile_review").rglob("*")):
        if (path.is_file() and "snapshots" not in path.parts
                and path.suffix in (".json", ".csv", ".md", ".log")):
            add(str(path.relative_to(ROOT)))
    for name in ("usage.json", "report.json", "events.csv"):
        add("evidence/r03/coverage_1230/" + name)

    def selected_native_run(relative, screenshots=()):
        for name in ("report.json", "observations.json", "plan.json", "run.log"):
            add(relative + "/" + name)
        report = json.loads((ROOT / relative / "report.json").read_text())
        if not report["acceptance"]["passed"]:
            raise ValueError(f"Unaccepted run: {relative}")
        checkpoint = Path(report["latest"]["file"]).name
        add(relative + "/checkpoints/" + checkpoint)
        board = Path(checkpoint).stem + "_board.json"
        if (ROOT / relative / "checkpoints" / board).is_file():
            add(relative + "/checkpoints/" + board)
        for screenshot in screenshots:
            add(relative + "/native/snaps/" + screenshot)

    selected_native_run("evidence/r03/retail_native",
                        ("CNINJA_R03-0078.png", "CNINJA_R03-0085.png"))
    for variant in ("ab_baseline", "ab_native"):
        directory = "evidence/r03/" + variant
        for path in sorted((ROOT / directory).iterdir()):
            if path.is_file() and path.suffix in (".json", ".log", ".diff"):
                add(str(path.relative_to(ROOT)))
        add(directory + "/generated_source/src/main.c")
        for path in sorted((ROOT / directory / "build").iterdir()):
            if path.is_file() and path.suffix in (".elf", ".raw", ".map", ".json"):
                add(str(path.relative_to(ROOT)))
        tree(directory + "/build/logs")
        selected_native_run(directory + "/native_run")
        benchmark = json.loads((ROOT / directory / "benchmark_report.json").read_text())
        if not benchmark["passed"]:
            raise ValueError(f"Unaccepted benchmark: {variant}")

    for suffix in ("bin", "cue"):
        add("build/r03_final/CNINJA_R03." + suffix, "CNINJA_R03." + suffix)
    for name in ("CNINJA_R03.elf", "CNINJA_R03.raw", "CNINJA_R03.map", "build_receipt.json"):
        add("build/r03_final/" + name)
    tree("build/r03_final/logs")

    receipt = json.loads((ROOT / "build/r03_final/build_receipt.json").read_text())
    for name, expected in receipt["application_inputs_sha256"].items():
        if sha((ROOT / name).read_bytes()) != expected:
            raise ValueError(f"Source differs from verified build: {name}")
    for name, info in receipt["artifacts"].items():
        if sha((ROOT / "build/r03_final" / name).read_bytes()) != info["sha256"]:
            raise ValueError(f"Artifact differs from verified build: {name}")

    commit = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    bundle = ROOT / "build/r03_final/SOURCE_HISTORY.bundle"
    subprocess.run(["git", "bundle", "create", str(bundle), "--all"], cwd=ROOT, check=True)
    subprocess.run(["git", "bundle", "verify", str(bundle)], cwd=ROOT, check=True,
                   stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    add("build/r03_final/SOURCE_HISTORY.bundle", "SOURCE_HISTORY.bundle")

    prefix = "Caveman_Ninja_Saturn_R03/"
    entries = {name: {"bytes": path.stat().st_size, "sha256": sha(path.read_bytes())}
               for name, path in sorted(files.items())}
    manifest = {
        "release": "R03", "date": "2026-11-28", "source_commit": commit,
        "restored_baseline_commit": "7a21b97", "retail_disc": "CNINJA_R03.cue",
        "physical_saturn_tested": False,
        "selection": "Complete application source, tests, normal BIN/CUE, loaded program/bank, saved Ghidra project and selected reproducibility evidence. Intermediate caches, SDK/JDK/Ghidra/Mednafen runtimes, BIOS and duplicate captures are excluded. Historical absolute log paths describe the original verification environment, not additional promised archive members.",
        "source_history": "SOURCE_HISTORY.bundle contains the restored baseline and final local source history. Git clone this bundle to recover the original baseline source for A/B reproduction; copy data/regions/maincpu.bin separately and use the same explicit --assets input for both variants.",
        "files": entries,
    }
    payload = (json.dumps(manifest, indent=2, ensure_ascii=False) + "\n").encode()
    output = args.output.resolve()
    output.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(output, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for name, path in sorted(files.items()):
            archive.write(path, prefix + name)
        archive.writestr(prefix + "PACKAGE_MANIFEST.json", payload)
    with zipfile.ZipFile(output) as archive:
        if archive.testzip() is not None:
            raise ValueError("ZIP CRC verification failed")
        assert set(archive.namelist()) == {prefix + name for name in entries} | {prefix + "PACKAGE_MANIFEST.json"}
        for name, info in entries.items():
            data = archive.read(prefix + name)
            if len(data) != info["bytes"] or sha(data) != info["sha256"]:
                raise ValueError(f"Archive member verification failed: {name}")
    (ROOT / "PACKAGE_MANIFEST.json").write_bytes(payload)
    result = {"file": str(output), "bytes": output.stat().st_size,
              "sha256": sha(output.read_bytes()), "entries": len(entries) + 1,
              "crc_and_member_hashes_verified": True, "source_commit": commit}
    print(json.dumps(result, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
