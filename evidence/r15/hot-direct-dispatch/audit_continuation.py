#!/usr/bin/env python3
"""Record a manually selected, condition-bound path through exact emitted SH-2."""
from pathlib import Path
import hashlib
import json
import re

OUT=Path(__file__).resolve().parent
ROOT=OUT.parents[1]


def path_report(file,segments):
    text=file.read_text()
    records=[]
    for start,end,skip,take,expected in segments:
        block=text[text.index(start+":")+len(start)+1:]
        if end:block=block[:block.index(end+":")]
        instructions=[line.split("!")[0].strip() for line in block.splitlines()
                      if line.startswith("\t") and not line.lstrip().startswith((".","!"))]
        selected=instructions[skip:] if take is None else instructions[skip:skip+take]
        assert len(selected)==expected,(start,end,len(selected),expected)
        records.append({"from":start,"until":end,"skip_instructions":skip,"take_instructions":take,
                        "instructions_executed":len(selected),"instructions":selected})
    all_instructions=[i for record in records for i in record["instructions"]]
    stack_accesses=[i for i in all_instructions if re.search(r"@\(\d+,r15\)|@r15",i)]
    return {"assembly":str(file),"assembly_sha256":hashlib.sha256(file.read_bytes()).hexdigest(),
            "instructions_executed":len(all_instructions),"stack_accesses":stack_accesses,"segments":records}


a=path_report(ROOT/"host_tools/r15-hot-rom-scope/assembly/native_hot_run.s",[
    (".L690",".L121",0,None,26), (".L121",".L177",0,None,8),
    (".L386",".L124",0,None,13), (".L126",".L652",0,3,3),
    (".L652",".L651",0,None,5), (".L180",".L398",0,None,2),
    (".L694",".L125",0,None,4), (".L21",".L676",0,None,7),
    (".L23",".L658",0,5,5), (".L658",".L544",0,None,4),
    (".L657",".L656",0,2,2), (".L656",".L30",0,None,5),
    (".L72",".L690",0,None,1),
])
b=path_report(OUT/"assembly/native_hot_run.s",[
    (".L2569",".L2329",3,None,20), (".L2328",".L2039",0,None,7),
    (".L2039",".L2079",0,None,8), (".L2293",".L1948",0,None,7),
    (".L2040",".L1940",0,None,15), (".L1942",".L2550",0,3,3),
    (".L2550",".L2549",0,None,5), (".L2063",".L2306",0,None,3),
    (".L1950",".L2569",0,None,1), (".L2569",None,0,3,3),
])
text=(OUT/"assembly/native_hot_run.s").read_text()
source=""
extra_slot=[]
for line in text.splitlines():
    if line.startswith("! /"):source=line.split(": ",1)[-1]
    if "@(48,r15)" in line:
        extra_slot.append({"source":source,"instruction":line.strip()})
report={"path":"From after one instruction's cost subtraction through the next NOP's cost subtraction, with one retirement increment in the cyclic path.",
        "preconditions":"Positive remaining budget, next PC canonical even ROM below 0x46038, native entry bit clear, aligned program host pointer, next opcode 0x4e71.",
        "baseline":a,"candidate":b,
        "instruction_change":b["instructions_executed"]-a["instructions_executed"],
        "extra_frame_slot":{"offset":48,"bytes":4,"meaning":"MOVE destination mode, computed once and retained across destination preflight/write/final flag selection.","accesses":extra_slot},
        "other_allocation_changes":["Candidate cost uses SP+24, and retired count uses SP+4; the old path retained those in registers.",
                                    "Candidate continuation reloads program through its retained global-address register; the old path retains the host base itself in a register."],
        "not_a_cycle_or_native_speed_estimate":True,"frame_gate_still_failed":True}
(OUT/"continuation-audit.json").write_text(json.dumps(report,indent=2)+"\n")
print(json.dumps({"baseline_instructions":a["instructions_executed"],"candidate_instructions":b["instructions_executed"],
                  "baseline_stack_accesses":len(a["stack_accesses"]),"candidate_stack_accesses":len(b["stack_accesses"]),
                  "extra_slot_accesses":len(extra_slot),"instruction_change":report["instruction_change"]},indent=2))
