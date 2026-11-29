"""Compare the same IRQ fixture against immutable R07 and candidate cores."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess


REFERENCE_CORE_SHA256 = "89b2ceb7d8671a7e95c618a836839ba628b92d64d79e97fd704bc8604e714289"


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def compile_fixture(source, fixture, output, core_override=None):
    core = source / "src/core/src/m68k"
    sources = [core_override or core / "m68k.c", *sorted(core.glob("ops_*.c"))]
    command = [
        "cc", "-std=c11", "-O2", "-flto", "-Wall", "-Wextra", "-Werror",
        "-Wclobbered", "-I" + str(source / "src"),
        "-I" + str(source / "src/core/include"), "-I" + str(core),
        str(fixture), *map(str, sources), "-o", str(output),
    ]
    result = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    output.with_suffix(".build.log").write_bytes(result.stdout)
    result.check_returncode()
    return command


def emit_stream(executable):
    digest = hashlib.sha256()
    length = 0
    with executable.with_suffix(".log").open("wb") as log:
        process = subprocess.Popen([str(executable), "--emit"], stdout=subprocess.PIPE, stderr=log)
        with process.stdout:
            for block in iter(lambda: process.stdout.read(1 << 20), b""):
                digest.update(block)
                length += len(block)
        status = process.wait()
    if status != 0:
        raise RuntimeError(f"IRQ fixture failed: {executable.with_suffix('.log')}")
    if length == 0:
        raise RuntimeError("IRQ fixture emitted no states")
    return {"bytes": length, "sha256": digest.hexdigest()}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--baseline", type=Path, required=True)
    parser.add_argument("--candidate", type=Path, default=Path(__file__).resolve().parents[3])
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--mutation-check", action="store_true")
    args = parser.parse_args()
    baseline, candidate, out = (p.resolve() for p in (args.baseline, args.candidate, args.out))
    out.mkdir(parents=True, exist_ok=True)
    fixture = candidate / "tests/test_irq_execution.c"
    original = baseline / "src/core/src/m68k/m68k.c"
    if sha(original) != REFERENCE_CORE_SHA256:
        raise ValueError("Baseline core is not the immutable R07 reference")
    report = {
        "scope": "Same deterministic IRQ fixture, separate baseline and candidate executables; no instruction semantics reimplemented by verifier",
        "baseline_public_commit": "bedc3c7e21856e8b3f6f6d43becad36cde574381",
        "fixture_sha256": sha(fixture), "verifier_sha256": sha(Path(__file__)),
        "serialization": "Fixture-defined CPU prefix with memory pointer/jmp_buf normalized, complete memory and ordered callback events at each checkpoint; host ABI",
        "source_sha256": {}, "commands": {}, "streams": {},
    }
    for label, source in [("baseline", baseline), ("candidate", candidate)]:
        files = sorted((source / "src/core").rglob("*.c")) + sorted((source / "src/core").rglob("*.h"))
        report["source_sha256"][label] = {str(p.relative_to(source)): sha(p) for p in files}
        exe = out / label
        report["commands"][label] = compile_fixture(source, fixture, exe)
        report["streams"][label] = emit_stream(exe)
        print(label, report["streams"][label], flush=True)
    report["equal"] = report["streams"]["baseline"] == report["streams"]["candidate"]
    if args.mutation_check:
        # Negative control: skipping asserted interrupts must be detected by
        # the fixture's state/frame/cycle assertions, not by matching text.
        text = original.read_text()
        old = "if (check_exceptions && check_interrupts(cpu)) {"
        if text.count(old) != 2:
            raise ValueError("Unexpected immutable reference layout for negative control")
        mutant_source = out / "wrong_irq_guard.c"
        mutant_source.write_text(text.replace(old, "if (check_exceptions && cpu->irq_level == 0 && check_interrupts(cpu)) {"))
        mutant = out / "wrong_irq_guard"
        report["commands"]["negative_control"] = compile_fixture(baseline, fixture, mutant, mutant_source)
        with mutant.with_suffix(".log").open("wb") as log:
            result = subprocess.run([str(mutant)], stdout=log, stderr=subprocess.STDOUT)
        report["negative_control"] = {
            "mutation": "Wrong level-zero guard suppresses every asserted interrupt",
            "exit_code": result.returncode,
            "detected": result.returncode == 1,
            "log_sha256": sha(mutant.with_suffix(".log")),
        }
        if not report["negative_control"]["detected"]:
            raise RuntimeError("IRQ fixture did not reject the deliberately wrong guard")
    (out / "verified.json").write_text(json.dumps(report, indent=2) + "\n")
    if not report["equal"]:
        raise RuntimeError("Independent IRQ state streams differ")
    print("Independent IRQ states match", flush=True)


if __name__ == "__main__":
    main()
