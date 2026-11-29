#!/usr/bin/env python3
"""Reproduce only the isolated synthetic decoder/emitter/SH-2 compiler spike."""
from pathlib import Path
import hashlib
import json
import os
import shutil
import struct
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
BUILD = HERE / "build"
EVIDENCE = ROOT / "evidence/r02/neogeorecomp_spike.json"
COMPILER = Path(sys.argv[1] if len(sys.argv) > 1 else "/workspace/scratch/3072c1898e51/r17_perf09/work/sdk/Compiler/LINUX")
BUILD.mkdir(exist_ok=True)
(BUILD / "tmp").mkdir(exist_ok=True)
env = os.environ.copy()
for key in ("GCC_EXEC_PREFIX", "COMPILER_PATH", "LIBRARY_PATH", "CPATH", "C_INCLUDE_PATH", "CPLUS_INCLUDE_PATH"):
    env.pop(key, None)
env["TMPDIR"] = str(BUILD / "tmp")
env["LC_ALL"] = "C"
commands = []

def run(args, name, custom_env=None):
    args = [str(a) for a in args]
    p = subprocess.run(args, cwd=HERE, env=custom_env or env, text=True, capture_output=True)
    (BUILD / (name + ".stdout")).write_text(p.stdout)
    (BUILD / (name + ".stderr")).write_text(p.stderr)
    commands.append({"name": name, "argv": args, "returncode": p.returncode,
                     "stdout": str((BUILD / (name + ".stdout")).relative_to(ROOT)),
                     "stderr": str((BUILD / (name + ".stderr")).relative_to(ROOT))})
    if p.returncode:
        raise RuntimeError(name + ": " + p.stderr + p.stdout)
    return p.stdout

def sha256(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

upstream = json.loads((HERE / "upstream_files.json").read_text())
for item in upstream["files"]:
    p = HERE / "vendor" / item["path"]
    data = p.read_bytes()
    item["bytes"] = len(data)
    item["sha256"] = sha256(p)
    actual = hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()
    item["git_blob_verified"] = actual == item["git_blob_sha"]
    if not item["git_blob_verified"]:
        raise RuntimeError("Upstream file differs: " + item["path"])

host_cc = shutil.which("cc")
core_sources = sorted((ROOT / "src/core/src/m68k").glob("*.c"))
reference_files = core_sources + [ROOT / "src/core/include/m68k.h",
                               ROOT / "src/core/src/m68k/m68k_internal.h", ROOT / "src/core/LICENSE"]
reference = [{"path": str(p.relative_to(ROOT)), "sha256": sha256(p)} for p in reference_files]
run([host_cc, "-std=c11", "-O2", "-Wall", "-Wextra", "emit_fixture.c",
     "vendor/tools/m68krecomp/decode.c", "vendor/tools/m68krecomp/emit.c",
     "-o", BUILD / "emit_fixture"], "host_emitter_compile")
emission = json.loads(run([BUILD / "emit_fixture", "generated_cases.c"], "emit"))
sh_env = env.copy()
sh_env["COMPILER_PATH"] = os.pathsep.join(str(COMPILER / s) for s in ("libexec/gcc/sh-none-elf/8.2.0", "sh-none-elf/bin"))
sh_env["LIBRARY_PATH"] = os.pathsep.join(str(COMPILER / s) for s in ("lib/gcc/sh-none-elf/8.2.0", "sh-none-elf/lib"))
shcc = COMPILER / "bin/sh-none-elf-gcc-8.2.0"
version = run([shcc, "--version"], "sh_gcc_version", sh_env).splitlines()[0]
obj = BUILD / "generated_sh2.o"
run([shcc, "-m2", "-mb", "-O2", "-std=c11", "-ffreestanding", "-fno-common", "-fno-builtin",
     "-Ivendor/include", "-c", "generated_cases.c", "-o", obj], "sh_compile", sh_env)
elf_text = run(["readelf", "-h", "-S", "-s", obj], "elf_inspect")
blob = obj.read_bytes()
header = struct.unpack(">16sHHIIIIIHHHHHH", blob[:52])
if blob[:6] != b"\x7fELF\x01\x02" or header[1] != 1 or header[2] != 42:
    raise RuntimeError("Expected 32-bit big-endian SuperH relocatable ELF")
sections = [struct.unpack(">10I", blob[header[6]+i*header[11]:header[6]+i*header[11]+40]) for i in range(header[12])]
strsec = sections[header[13]]
names = blob[strsec[4]:strsec[4]+strsec[5]]
def zstr(data, start):
    return data[start:data.index(0, start)].decode()
section_info = [{"name": zstr(names,s[0]), "type": s[1], "flags": s[2], "bytes": s[5]} for s in sections]
undefined = []
functions = []
for section in sections:
    if section[1] != 2:
        continue
    ss = sections[section[6]]
    strings = blob[ss[4]:ss[4]+ss[5]]
    for pos in range(section[4], section[4]+section[5], section[9]):
        name,value,size,info,other,index = struct.unpack(">IIIBBH", blob[pos:pos+16])
        if not name:
            continue
        symname = zstr(strings,name)
        if index == 0:
            undefined.append(symname)
        if info & 15 == 2:
            functions.append({"name":symname,"bytes":size})
host_version = run([host_cc,"--version"],"host_cc_version").splitlines()[0]
run([host_cc, "-std=c11", "-O2", "-Wall", "-Wextra", "-Ivendor/include",
     "-I" + str(ROOT / "src"), "compare_host.c", "generated_cases.c",
     *core_sources, "-o", BUILD / "compare_host"], "host_compare_compile")
comparison = json.loads(run([BUILD / "compare_host"], "host_compare"))
total_bytes = sum(p.stat().st_size for p in HERE.rglob("*") if p.is_file())
if total_bytes > 5_000_000:
    raise RuntimeError("Experiment exceeded the 5 MB limit")
result = {
 "checked_date_utc":"2026-11-27",
 "scope":"8 synthetic instruction encodings; no game ROM translated; no production integration",
 "upstream":upstream, "reference_core":{"name":"Rocket 68 from current port","files":reference},
 "emission":emission,
 "compiler":{"version":version,"flags":["-m2","-mb","-O2","-std=c11","-ffreestanding","-fno-common","-fno-builtin"],
             "executable_sha256":sha256(shcc)},
 "object":{"path":str(obj.relative_to(ROOT)),"sha256":sha256(obj),"file_bytes":len(blob),
           "elf_class":32,"endianness":"big","type":"ET_REL","machine":"EM_SH (42)","flags":header[7],
           "text_bytes":sum(s["bytes"] for s in section_info if s["flags"] & 4),
           "allocated_bytes":sum(s["bytes"] for s in section_info if s["flags"] & 2),
           "sections":section_info,"functions":functions,"undefined_symbols":undefined},
 "host":{"compiler":host_version,"comparison":comparison},
 "timing_adapter":"Exact-opcode whitelist in samples.h, referenced to current Rocket 68; BNE/DBRA path adjustments retained from emitter. Calibration only, not independent or complete timing validation.",
 "mmio_scope":"Simulated callbacks at 0x1bc000 and 0x1bc0a8; values, ordered events and read/write side-effect counters compared. This is not a DECO104 implementation.",
 "claims":{"source_to_sh2_object":True,"host_semantics_for_fixtures":comparison["semantic_failures"]==0,
           "sh2_execution_tested":False,"linked_saturn_executable":False,"irq_or_rte_tested":False,
           "full_game_coverage":False,"speed_or_fps_measured":False},
 "limitations":["Synthetic examples, not actual ROM blocks or execution-frequency coverage.",
                "Host semantics only; the SH-2 object was not executed.",
                "Relocatable object retains CPU, cycle, mapping and slow-bus external symbols; no runtime integration.",
                "The upstream 64-bit cycle/counter and page-table interfaces remain in emitted code.",
                "No IRQ, RTE, exceptions, odd-address, self-modifying-code or dispatcher conformance.",
                "No speed, FPS, code expansion or memory prediction for the full 768 KiB program."],
 "experiment_total_bytes":total_bytes,"commands":commands
}
EVIDENCE.parent.mkdir(parents=True,exist_ok=True)
EVIDENCE.write_text(json.dumps(result,indent=2)+"\n")
print(json.dumps({"object_bytes":len(blob),"text_bytes":result["object"]["text_bytes"],
                  "allocated_bytes":result["object"]["allocated_bytes"],"comparison":comparison,
                  "experiment_total_bytes":total_bytes,"evidence":str(EVIDENCE)},indent=2))
