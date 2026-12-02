#!/usr/bin/env python3
"""Compile only the changed board TU, reuse exact baseline objects, and audit LTO."""
import hashlib
import json
import os
from pathlib import Path
import re
import runpy
import subprocess
import sys


ROOT=Path(__file__).resolve().parents[2]
OUT=Path(__file__).resolve().parent/"assembly"
SOURCE=ROOT/"caveman-r15-hot-dispatch"
BASE=ROOT/"host_tools/r15-windows-hot-rom"
OUT.mkdir(exist_ok=True)
(OUT/"tmp").mkdir(exist_ok=True)
sha=lambda path:hashlib.sha256(path.read_bytes()).hexdigest()
receipt=json.loads((BASE/"build/build_receipt.json").read_text())
compile_command=list(next(c for c in receipt["commands"]
    if "-c" in c and c[c.index("-c")+1].endswith("/board.c")))
old_source=Path(compile_command[compile_command.index("-c")+1])
old_object=compile_command[compile_command.index("-o")+1]
assert old_source.read_bytes()==(SOURCE/"src/board.c").read_bytes()
for original in old_source.parent.glob("native*.inc"):
    if original.name!="native_hot_control.inc":
        assert original.read_bytes()==(SOURCE/"src"/original.name).read_bytes(),original
assert (old_source.parent/"board.h").read_bytes()==(SOURCE/"src/board.h").read_bytes()
compile_command[compile_command.index("-c")+1]=str(SOURCE/"src/board.c")
compile_command[compile_command.index("-o")+1]=str(OUT/"board.o")
compile_command=["-I"+str(SOURCE/"src") if x=="-I"+str(old_source.parent) else x for x in compile_command]
link=list(next(c for c in receipt["commands"] if "-nostartfiles" in c))
baseline_elf=Path(link[link.index("-o")+1])
elf=OUT/"dispatch.elf"
link=[str(OUT/"board.o") if x==old_object else x for x in link]
link[link.index("-o")+1]=str(elf)
link=["-Wl,-Map,"+str(elf.with_suffix(".map")) if x.startswith("-Wl,-Map,") else x for x in link]
link += ["-save-temps","-fverbose-asm"]
compiler=Path(compile_command[0]).parent.parent
env=os.environ.copy()
for key in ("GCC_EXEC_PREFIX","COMPILER_PATH","LIBRARY_PATH","CPATH","C_INCLUDE_PATH","CPLUS_INCLUDE_PATH"):
    env.pop(key,None)
env.update(COMPILER_PATH=os.pathsep.join(str(compiler/p) for p in
               ("libexec/gcc/sh-none-elf/8.2.0","sh-none-elf/bin")),
           LIBRARY_PATH=os.pathsep.join(str(compiler/p) for p in
               ("lib/gcc/sh-none-elf/8.2.0","sh-none-elf/lib")),
           TMPDIR=str(OUT/"tmp"),LC_ALL="C")
copy=[str(compiler/"bin/sh-none-elf-objcopy"),"-O","binary",str(elf),str(elf.with_suffix(".raw"))]
(OUT/"commands.json").write_text(json.dumps({"compile":compile_command,"link":link,"objcopy":copy},indent=2)+"\n")
if "--analyze-only" not in sys.argv[1:]:
    with (OUT/"build.log").open("w") as log:
        for command in (compile_command,link,copy):
            subprocess.run(command,cwd=OUT,env=env,stdout=log,stderr=subprocess.STDOUT,check=True)
helpers=runpy.run_path(str(ROOT/"host_tools/r15-sh2-profile-audio/elf_helpers.py"))


def assembly(directory,name):
    expression=re.compile(r"^"+re.escape(name)+r":\n(.*?)^\s*\.size\s+"+re.escape(name)+r",[^\n]*",re.M|re.S)
    for path in sorted(directory.glob("*.ltrans*.s")):
        match=expression.search(path.read_text())
        if match:return match.group(0)
    raise ValueError((directory,name))


def shape(path,directory):
    sections=helpers["sections"](path)
    functions=helpers["functions"](path)
    symbols={line.split()[-1]:int(line.split()[0],16) for line in
             subprocess.check_output(["nm","-n",str(path)],text=True).splitlines()
             if re.match(r"^[0-9a-fA-F]+\s",line)}
    runner=next(f for f in functions if f["name"]=="_native_hot_run")
    body=assembly(directory,"_native_hot_run")
    instructions=[line.split("!")[0].strip() for line in body.splitlines()
                  if line.startswith("\t") and not line.lstrip().startswith((".","!"))]
    prologue=instructions[:55]
    saves=re.findall(r"(?:mov\.l\s+(r\d+),@-r15|sts\.l\s+(pr),@-r15)","\n".join(prologue))
    frame=re.findall(r"add\s+#-(\d+),r15","\n".join(prologue))
    selectors=[f for f in functions if f["name"].startswith("_board_fuse_step")]
    # GCC repeats the source line at both its cold return and actual test.
    # Count the emitted sequence after a program-value load instead of counting
    # those comments. This distinguishes one real test from two annotations.
    guard_sequences=[]
    lines=body.splitlines()
    for index,line in enumerate(lines):
        if line.startswith("\t") and re.search(r"!\s*program,",line):
            following=[row.split("!")[0].strip() for row in lines[index:index+14]
                       if row.startswith("\t") and not row.lstrip().startswith(".")]
            if any(re.fullmatch(r"tst\s+#1,r0",row) for row in following[:5]):
                guard_sequences.append(following[:5])
    nm_rows=subprocess.check_output(["nm","-S",str(path)],text=True).splitlines()
    bss_symbols=[]
    for row in nm_rows:
        match=re.fullmatch(r"([0-9a-fA-F]+) ([0-9a-fA-F]+) [bB] (\S+)",row)
        if match:
            address,size=int(match[1],16),int(match[2],16)
            if sections[".bss"]["address"]<=address<sections[".bss"]["address"]+sections[".bss"]["bytes"]:
                name=re.sub(r"\.lto_priv\.\d+$",".lto_priv",match[3])
                bss_symbols.append({"name":name,"bytes":size})
    return {"elf":str(path),"elf_sha256":sha(path),
        "sections":{name:{key:sections[name][key] for key in ("address","bytes")}
                    for name in (".text",".rodata",".data",".bss","JO_WORK")},
        "runner_bytes":runner["end"]-runner["address"],"runner_address":runner["address"],
        "saved_registers":[a or b for a,b in saves],"local_stack_bytes":int(frame[0]),
        "selector_bytes":sum(f["end"]-f["address"] for f in selectors),
        "jo_work_start":symbols["__jo_work_start"],"jo_work_end":symbols["__jo_work_end"],
        "bss_end":symbols["_end"],
        "generic_alignment_source_sites":body.count("if (!((uintptr_t)p & 1u))"),
        "scoped_alignment_source_sites":body.count("((uintptr_t)program&1u)"),
        "scoped_alignment_emitted_guard_sequences":guard_sequences,
        "bss_symbols":sorted(bss_symbols,key=lambda item:(item["name"],item["bytes"])),
        "runner_assembly_sha256":hashlib.sha256(body.encode()).hexdigest(),
        "runner_prologue":prologue},body


baseline,base_body=shape(baseline_elf,ROOT/"host_tools/r15-hot-rom-scope/assembly")
candidate,new_body=shape(elf,OUT)
assert (ROOT/"host_tools/r15-hot-rom-scope/assembly/scope.raw").read_bytes()==baseline_elf.with_suffix(".raw").read_bytes(),"Baseline assembly differs from actual native image"
(OUT/"baseline-native_hot_run.s").write_text(base_body+"\n")
(OUT/"native_hot_run.s").write_text(new_body+"\n")
checks={"runner_no_growth":candidate["runner_bytes"]<=baseline["runner_bytes"],
        "frame_no_growth":candidate["local_stack_bytes"]<=baseline["local_stack_bytes"],
        "saves_no_growth":set(candidate["saved_registers"])<=set(baseline["saved_registers"]),
        "text_rodata_no_growth":sum(candidate["sections"][s]["bytes"] for s in (".text",".rodata"))<=
                                sum(baseline["sections"][s]["bytes"] for s in (".text",".rodata")),
        "jo_work_unchanged":all(candidate[k]==baseline[k] for k in ("jo_work_start","jo_work_end")),
        "bss_allocations_unchanged":candidate["bss_symbols"]==baseline["bss_symbols"],
        "generic_word_alignment_branches_removed":candidate["generic_alignment_source_sites"]==0,
        "single_scoped_alignment_guard":len(candidate["scoped_alignment_emitted_guard_sequences"])==1}
report={"source_head":subprocess.check_output(["git","-C",str(SOURCE),"rev-parse","HEAD"],text=True).strip(),
        "source_sha256":sha(SOURCE/"src/native_hot_control.inc"),"baseline":baseline,"candidate":candidate,
        "checks":checks,"passed":all(checks.values()),"native_timing_claim":False,
        "object_reuse":"Only board.c was recompiled; every other object is the exact executed combined baseline.",
        "baseline_assembly_raw_matches_executed":True,"sdk_changed":False}
(OUT/"shape.json").write_text(json.dumps(report,indent=2)+"\n")
print(json.dumps({"baseline_runner":baseline["runner_bytes"],"candidate_runner":candidate["runner_bytes"],
                  "baseline_frame":baseline["local_stack_bytes"],"candidate_frame":candidate["local_stack_bytes"],
                  "checks":checks,"passed":report["passed"]},indent=2))
raise SystemExit(0 if report["passed"] else 1)
