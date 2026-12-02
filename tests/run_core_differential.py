#!/usr/bin/env python3
"""Link focused C tests against both current core and immutable git revision.

Only core symbols defined by the old objects are renamed; libc and the shared
test bus callbacks keep their normal identity. No ROM or board fixture is
needed. This is intentionally separate from the historical Python test suite.
"""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess


def run(command, *, cwd, log):
    result = subprocess.run(command, cwd=cwd, stdout=log, stderr=subprocess.STDOUT)
    if result.returncode:
        raise RuntimeError(f"command failed ({result.returncode}): {command}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--oracle-revision", default="3ee4502")
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--cc", default="cc")
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    frozen = output / "frozen"
    frozen.mkdir(exist_ok=True)
    revision = subprocess.check_output(
        ["git", "rev-parse", args.oracle_revision], cwd=root, text=True).strip()
    paths = subprocess.check_output(
        ["git", "ls-tree", "-r", "--name-only", revision, "src/core"], cwd=root, text=True).splitlines()
    hashes = {}
    for path in paths:
        content = subprocess.check_output(["git", "show", f"{revision}:{path}"], cwd=root)
        target = frozen / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(content)
        hashes[path] = hashlib.sha256(content).hexdigest()
    commands = []
    objects = []
    common = [args.cc, "-std=c11", "-O2", "-Wall", "-Wextra", "-Werror", "-Wclobbered"]
    with (output / "build.log").open("w") as log:
        for source in sorted((frozen / "src/core/src/m68k").glob("*.c")):
            obj = output / ("original_" + source.stem + ".o")
            command = common + ["-c", str(source), "-o", str(obj)]
            commands.append(command)
            run(command, cwd=root, log=log)
            objects.append(obj)
        symbols = set()
        for obj in objects:
            table = subprocess.check_output(["nm", "-g", "--defined-only", str(obj)], text=True)
            for line in table.splitlines():
                fields = line.split()
                if len(fields) == 3:
                    symbols.add(fields[2])
        rename = output / "oracle-symbols.txt"
        rename.write_text("".join(f"{name} oracle_{name}\n" for name in sorted(symbols)))
        oracle_objects = []
        for obj in objects:
            target = output / obj.name.replace("original_", "oracle_", 1)
            command = ["objcopy", f"--redefine-syms={rename}", str(obj), str(target)]
            commands.append(command)
            run(command, cwd=root, log=log)
            oracle_objects.append(target)
        tests = []
        for name in ("scalar_ea", "core_opcodes", "mapped_bus"):
            executable = output / name
            command = common + ["-DCN_FROZEN_EA_ORACLE=1", "-I", str(root / "src"),
                                str(root / "tests" / f"test_{name}.c")]
            if name == "mapped_bus":
                command += ["-DCN_FROZEN_MAPPED_ORACLE=1", "-DCN_SLICE_EXEC=1", str(root / "src/board.c")]
            command += [str(path) for path in sorted((root / "src/core/src/m68k").glob("*.c"))]
            command += [str(path) for path in oracle_objects] + ["-o", str(executable)]
            commands.append(command)
            run(command, cwd=root, log=log)
            with (output / (name + ".log")).open("w") as result:
                run([str(executable)], cwd=root, log=result)
            text = (output / (name + ".log")).read_text().strip()
            print(text, flush=True)
            tests.append({"name": name, "result": text, "passed": True})
    (output / "commands.json").write_text(json.dumps(commands, indent=2) + "\n")
    (output / "report.json").write_text(json.dumps({
        "oracle_revision": revision, "oracle_source_sha256": hashes,
        "tests": tests, "passed": True,
        "scope": "Complete CPU (except jmp_buf), memory, callbacks, direct-word count and cycles."
    }, indent=2) + "\n")


if __name__ == "__main__":
    main()
