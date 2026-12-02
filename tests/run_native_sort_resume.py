#!/usr/bin/env python3
"""Build the bounded-sort fixture against an immutable, separately linked core.

The oracle is extracted from git and its exported symbols are renamed, so
current board helpers and current CPU implementation cannot become the oracle.
Use --oracle-objects to reuse an already verified frozen build directory.
"""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--rom", type=Path)
    parser.add_argument("--oracle-revision", default="3ee4502f5f01e6c414231c8548fe4e6e8e5e9c6e")
    parser.add_argument("--oracle-objects", type=Path)
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    revision = subprocess.check_output(
        ["git", "rev-parse", args.oracle_revision], cwd=root, text=True).strip()
    commands, hashes = [], {}
    with (output / "build.log").open("w") as log:
        def run(command):
            commands.append(command)
            subprocess.run(command, cwd=root, stdout=log,
                           stderr=subprocess.STDOUT, check=True)

        if args.oracle_objects:
            oracle_objects = sorted(args.oracle_objects.resolve().glob("oracle_*.o"))
            if len(oracle_objects) != 6:
                raise RuntimeError("expected all six independently compiled oracle objects")
        else:
            frozen = output / "frozen"
            paths = subprocess.check_output(
                ["git", "ls-tree", "-r", "--name-only", revision, "src/core"],
                cwd=root, text=True).splitlines()
            for path in paths:
                data = subprocess.check_output(["git", "show", f"{revision}:{path}"], cwd=root)
                target = frozen / path
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(data)
                hashes[path] = hashlib.sha256(data).hexdigest()
            original_objects = []
            symbols = set()
            for source in sorted((frozen / "src/core/src/m68k").glob("*.c")):
                obj = output / ("original_" + source.stem + ".o")
                run(["cc", "-std=c11", "-O2", "-Wall", "-Wextra", "-Werror",
                     "-c", str(source), "-o", str(obj)])
                original_objects.append(obj)
                table = subprocess.check_output(["nm", "-g", "--defined-only", str(obj)], text=True)
                for line in table.splitlines():
                    fields = line.split()
                    if len(fields) == 3:
                        symbols.add(fields[2])
            rename = output / "oracle-symbols.txt"
            rename.write_text("".join(f"{name} oracle_{name}\n" for name in sorted(symbols)))
            oracle_objects = []
            for obj in original_objects:
                target = output / obj.name.replace("original_", "oracle_", 1)
                run(["objcopy", f"--redefine-syms={rename}", str(obj), str(target)])
                oracle_objects.append(target)
        executable = output / "sort-resume"
        run(["cc", "-std=c11", "-O2", "-flto", "-Wall", "-Wextra", "-Werror", "-Wclobbered",
             "-DCN_NATIVE_ROUTINES=1", "-DCN_NATIVE_BLOCKS=1", "-DCN_FAST_POLLS=1", "-DCN_SLICE_EXEC=1",
             "-I", str(root / "src"), str(root / "tests/test_native_sort_resume.c")]
            + [str(path) for path in sorted((root / "src/core/src/m68k").glob("*.c"))]
            + [str(path) for path in oracle_objects] + ["-o", str(executable)])
    rom = args.rom.resolve() if args.rom else root / "data/regions/maincpu.bin"
    command = [str(executable), str(rom)]
    commands.append(command)
    with (output / "result.log").open("w") as log:
        subprocess.run(command, cwd=root, stdout=log, stderr=subprocess.STDOUT, check=True)
    result = (output / "result.log").read_text().strip()
    (output / "report.json").write_text(json.dumps({
        "oracle_revision": revision, "oracle_source_sha256": hashes,
        "oracle_object_sha256": {str(path): hashlib.sha256(path.read_bytes()).hexdigest()
                                 for path in oracle_objects},
        "rom_sha256": hashlib.sha256(rom.read_bytes()).hexdigest(),
        "commands": commands, "passed": True, "result": result,
        "scope": "Complete CPU except jmp_buf, board, devices, map generations, ordered observer events and new-tail activity."
    }, indent=2) + "\n")
    print(result)


if __name__ == "__main__":
    main()
