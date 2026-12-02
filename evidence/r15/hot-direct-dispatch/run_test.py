#!/usr/bin/env python3
"""Build/run one scoped host gate against the retained independent R14 core."""
import argparse
import hashlib
import json
import re
import subprocess
from pathlib import Path


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("test",choices=("scope","data","control","dispatch"))
    parser.add_argument("--phase",required=True)
    parser.add_argument("--expect-red",action="store_true")
    args=parser.parse_args()
    root=Path(__file__).resolve().parents[2]
    source=root/"caveman-r15-hot-dispatch"
    out=Path(__file__).resolve().parent
    oracle=root/"host_tools/r15-core/frozen-differential"
    suffix={"scope":"rom_scope","data":"data","control":"control","dispatch":"dispatch"}[args.test]
    fixture=source/f"tests/test_native_hot_{suffix}.c"
    stem=f"{args.phase}-{args.test}"
    binary=out/stem
    core=source/"src/core/src/m68k"
    names=("m68k","ops_arith","ops_bit","ops_control","ops_logic","ops_move")
    objects=[oracle/f"oracle_{name}.o" for name in names]
    command=["cc","-std=c11","-O2","-flto","-Wall","-Wextra","-Werror","-Wclobbered",
             "-DCN_NATIVE_ROUTINES=1","-DCN_NATIVE_BLOCKS=1","-DCN_FAST_POLLS=1","-DCN_SLICE_EXEC=1",
             "-I",str(source/"src"),str(fixture),*[str(core/f"{name}.c") for name in names],
             *map(str,objects),"-o",str(binary)]
    compile_commands=[]
    if args.test=="dispatch":
        index=command.index(str(fixture))
        object_path=out/f"{stem}.o"
        instrument=command[:index]+["-finstrument-functions","-c",str(fixture),"-o",str(object_path)]
        compile_commands.append(instrument)
        command[index]=str(object_path)
    compile_commands.append(command)
    with (out/f"{stem}.build.log").open("w") as log:
        for build_command in compile_commands:
            subprocess.run(build_command,stdout=log,stderr=subprocess.STDOUT,check=True)
    run_command=[str(binary),str(root/"recovered/r13-inputs/MAIN.BIN")]
    matrix=out/f"{stem}.activity.bin"
    if args.test=="dispatch":run_command.append(str(matrix))
    result=subprocess.run(run_command,cwd=source,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    (out/f"{stem}.log").write_text(result.stdout)
    if args.expect_red:
        passed=(result.returncode!=0 and "complete frozen-state prefix cases" in result.stdout and
                "differs from frozen" not in result.stdout and
                re.search(r"[1-9]\d* internal-classifier failures",result.stdout) is not None)
    else:
        passed=result.returncode==0
    report={"phase":args.phase,"test":args.test,"expected_red":args.expect_red,
            "source_head":subprocess.check_output(["git","-C",str(source),"rev-parse","HEAD"],text=True).strip(),
            "source_sha256":sha(source/"src/native_hot_control.inc"),"fixture_sha256":sha(fixture),
            "binary_sha256":sha(binary),"oracle_objects_sha256":{p.name:sha(p) for p in objects},
            "compile_commands":compile_commands,"run_command":run_command,"run_cwd":str(source),"exit_code":result.returncode,
            "output":result.stdout,"passed":passed}
    if args.test=="dispatch":
        report["activity_matrix_sha256"]=sha(matrix)
        report["activity_matrix_bytes"]=matrix.stat().st_size
    (out/f"{stem}.json").write_text(json.dumps(report,indent=2)+"\n")
    print(result.stdout,end="")
    print(f"Expected {'RED' if args.expect_red else 'GREEN'} gate: {'PASS' if passed else 'FAIL'}")
    raise SystemExit(0 if passed else 1)


if __name__=="__main__":main()
