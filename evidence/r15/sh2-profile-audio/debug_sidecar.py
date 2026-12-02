#!/usr/bin/env python3
"""Relink diagnostic objects with LTO debug info; require exact executed RAW."""
import hashlib
import json
import os
from pathlib import Path
import subprocess

BASE=Path(__file__).resolve().parent
folder=BASE/'sample/build'
receipt=json.loads((folder/'build_receipt.json').read_text())
original=next(c for c in receipt['commands'] if '-nostartfiles' in c)
elf=folder/'CNINJA_R14_debug.elf';raw=elf.with_suffix('.raw')
command=original[:1]+['-g']+original[1:]
command[command.index('-o')+1]=str(elf)
command=[('-Wl,-Map,'+str(elf.with_suffix('.map'))) if x.startswith('-Wl,-Map,') else x for x in command]
compiler=Path(command[0]).parent.parent
env=os.environ.copy()
for key in ['GCC_EXEC_PREFIX','COMPILER_PATH','LIBRARY_PATH','CPATH','C_INCLUDE_PATH','CPLUS_INCLUDE_PATH']:
    env.pop(key,None)
env.update(COMPILER_PATH=os.pathsep.join(str(compiler/p) for p in ['libexec/gcc/sh-none-elf/8.2.0','sh-none-elf/bin']),
           LIBRARY_PATH=os.pathsep.join(str(compiler/p) for p in ['lib/gcc/sh-none-elf/8.2.0','sh-none-elf/lib']),
           TMPDIR=str(folder/'tmp'),LC_ALL='C')
with (BASE/'debug-sidecar-link.log').open('w') as log:
    subprocess.run(command,cwd=folder,env=env,stdout=log,stderr=subprocess.STDOUT,check=True)
copy=[str(compiler/'bin/sh-none-elf-objcopy'),'-O','binary',str(elf),str(raw)]
subprocess.run(copy,cwd=folder,env=env,check=True)
executed=folder/'CNINJA_R14.raw'
if raw.read_bytes()!=executed.read_bytes():raise ValueError('Debug relink differs from the executed RAW')
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
report={'passed':True,'executed_elf':str(folder/'CNINJA_R14.elf'),'executed_elf_sha256':sha(folder/'CNINJA_R14.elf'),
        'debug_elf':str(elf),'debug_elf_sha256':sha(elf),'raw_sha256':sha(raw),'identical_raw':True,
        'debug_elf_was_executed':False,'commands':[command,copy]}
(BASE/'debug-sidecar-identity.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:v for k,v in report.items() if k!='commands'},indent=2))
