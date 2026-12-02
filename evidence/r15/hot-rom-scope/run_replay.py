#!/usr/bin/env python3
"""Reset/input-only replay; private host printing reads existing native counters."""
from pathlib import Path
import hashlib
import json
import re
import subprocess

ROOT=Path(__file__).resolve().parents[2]
OUT=Path(__file__).resolve().parent/"replay"
OUT.mkdir(exist_ok=True)
SOURCE=ROOT/"caveman-r15-hot-rom"
BASE=ROOT/"caveman-r15-sprite-pins-integrated"
CANONICAL=ROOT/"host_tools/r15-core/fetch-replay/r14"
sha=lambda path:hashlib.sha256(path.read_bytes()).hexdigest()
assert (SOURCE/"tools/host_runner.c").read_bytes()==(BASE/"tools/host_runner.c").read_bytes()
host=(SOURCE/"tools/host_runner.c").read_text()
counter_function=["extern unsigned board_native_hot_control_instructions;",
                  "static void scope_counters(void)","{"]
declarations=re.findall(r"extern unsigned ([^;]+);",(SOURCE/"src/board.h").read_text())
declarations.append("board_native_hot_control_instructions")
for declaration in declarations:
    for entry in declaration.split(","):
        name=entry.strip()
        array=re.fullmatch(r"(\w+)\[(\w+)\]",name)
        if array:
            name,size=array.groups()
            counter_function.append(f'    for(unsigned i=0;i<{size};i++)printf("counter %u {name}[%u] %u\\n",board.ticks,i,{name}[i]);')
        else:
            assert re.fullmatch(r"board_\w+",name),name
            counter_function.append(f'    printf("counter %u {name} %u\\n",board.ticks,{name});')
counter_function.append("}")
needle="int main(int argc,char **argv)"
assert host.count(needle)==1
host=host.replace(needle,"\n".join(counter_function)+"\n"+needle)
needle="    board_reset(program,CN_DEFAULT_DIP);"
assert host.count(needle)==1
host=host.replace(needle,needle+"\n    scope_counters();")
needle="        if(board.ticks%60==0 || board.ticks==count || first_fault.valid)snapshot(snapdir);"
assert host.count(needle)==1
host=host.replace(needle,needle+"\n        if(board.ticks==300 || board.ticks==360 || board.ticks==600 || board.ticks==1200)scope_counters();")
private_host=OUT/"host.c"
private_host.write_text(host)
reports={}
for name,source in (("baseline",BASE),("candidate",SOURCE)):
    binary=OUT/name
    core=source/"src/core/src/m68k"
    command=["cc","-std=c11","-O2","-flto","-Wall","-Wextra","-Werror","-Wclobbered",
             "-DCN_NATIVE_ROUTINES=1","-DCN_NATIVE_BLOCKS=1","-DCN_FAST_POLLS=1","-DCN_SLICE_EXEC=1",
             "-I",str(source/"src"),str(private_host),str(source/"src/board.c"),
             *[str(p) for p in sorted(core.glob("*.c"))],"-o",str(binary)]
    with (OUT/f"{name}.build.log").open("w") as log:
        subprocess.run(command,cwd=source,stdout=log,stderr=subprocess.STDOUT,check=True)
    run=[str(binary),str(ROOT/"recovered/r13-inputs/MAIN.BIN"),"1200",str(OUT/f"{name}-play"),"play","quiet"]
    result=subprocess.run(run,cwd=source,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,check=True)
    (OUT/f"{name}.log").write_text(result.stdout)
    counts={}
    for line in result.stdout.splitlines():
        if line.startswith("counter "):
            _,tick,key,value=line.split()
            counts.setdefault(tick,{})[key]=int(value)
    files=["events.csv","usage.json"]+[str(p.relative_to(CANONICAL)) for p in sorted((CANONICAL/"snapshots").glob("*.json"))]
    comparisons=[{"file":f,"equal":(CANONICAL/f).read_bytes()==(OUT/f"{name}-play"/f).read_bytes(),
                  "sha256":sha(OUT/f"{name}-play"/f)} for f in files]
    assert len(comparisons)==23
    assert all(c["equal"] for c in comparisons)
    reports[name]={"source_head":subprocess.check_output(["git","-C",str(source),"rev-parse","HEAD"],text=True).strip(),
                   "source_sha256":sha(source/"src/native_hot_control.inc"),"binary_sha256":sha(binary),
                   "compile_command":command,"run_command":run,"counters":counts,"canonical_files":comparisons}
    print(name+": 23 canonical files match",flush=True)
same=reports["baseline"]["counters"]==reports["candidate"]["counters"]
report={"passed":same,"no_guest_observers":True,"reset_and_input_only":True,"native_timing_claim":False,
        "private_host_sha256":sha(private_host),"same_all_family_counters":same,"runs":reports}
(OUT/"report.json").write_text(json.dumps(report,indent=2)+"\n")
assert same,"Existing family counters changed"
b=reports["candidate"]["counters"]
print("All existing native counters match at 0/300/360/600/1200; gameplay hot retirement:",
      b["1200"]["board_native_hot_control_instructions"]-b["600"]["board_native_hot_control_instructions"])
