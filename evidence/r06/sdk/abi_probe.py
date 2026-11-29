#!/usr/bin/env python3
"""Measure public jo_sound layout using the actual unmodified SH-2 GCC compiler."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import struct
import subprocess
import zipfile

p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--old-zip',type=Path,required=True)
p.add_argument('--new-zip',type=Path,required=True)
p.add_argument('--compiler',type=Path,required=True)
p.add_argument('--work',type=Path,required=True)
args=p.parse_args()
out=Path(__file__).resolve().parent
work=args.work.resolve();work.mkdir(parents=True,exist_ok=True)
compiler=args.compiler.resolve();cc=compiler/'bin/sh-none-elf-gcc-8.2.0';objcopy=compiler/'bin/sh-none-elf-objcopy'
env=os.environ.copy()
for key in ('GCC_EXEC_PREFIX','COMPILER_PATH','LIBRARY_PATH','CPATH','C_INCLUDE_PATH','CPLUS_INCLUDE_PATH'):env.pop(key,None)
env['COMPILER_PATH']=os.pathsep.join(str(compiler/s) for s in ('libexec/gcc/sh-none-elf/8.2.0','sh-none-elf/bin'))
env['LIBRARY_PATH']=os.pathsep.join(str(compiler/s) for s in ('lib/gcc/sh-none-elf/8.2.0','sh-none-elf/lib'))
fields=['sizeof','data','data_length','mode','current_playing_channel','sample_rate','volume','pan','resident','reverb']
report={'compiler':str(cc),'compiler_sha256':hashlib.sha256(cc.read_bytes()).hexdigest(),'fields':fields,'versions':{}}
for version,path in [('2026.3',args.old_zip),('2026.7',args.new_zip)]:
    root=work/version;root.mkdir(exist_ok=True)
    with zipfile.ZipFile(path) as z:
        for header in ('audio.h','types.h'):
            (root/header).write_bytes(z.read('joengine-'+version+'/jo_engine/jo/'+header))
    source='#include <stddef.h>\n#include <stdbool.h>\n#define JO_COMPILE_WITH_AUDIO_SUPPORT\n#include "types.h"\n#include "audio.h"\nconst unsigned int jo_sound_layout[] = { sizeof(jo_sound), '+', '.join('offsetof(jo_sound,'+f+')' for f in fields[1:])+' };\n'
    (root/'probe.c').write_text(source)
    commands=[[str(cc),'-m2','-mb','-std=gnu11','-c',str(root/'probe.c'),'-o',str(root/'probe.o')],
              [str(objcopy),'-O','binary','-j','.rodata',str(root/'probe.o'),str(root/'probe.bin')]]
    logs=[]
    for cmd in commands:
        run=subprocess.run(cmd,env=env,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        logs.append(run.stdout)
        if run.returncode:raise RuntimeError(run.stdout)
    raw=(root/'probe.bin').read_bytes()
    values=struct.unpack('>'+str(len(fields))+'I',raw)
    report['versions'][version]={'layout':dict(zip(fields,values)),'commands':commands,'logs':logs,
       'header_sha256':{n:hashlib.sha256((root/n).read_bytes()).hexdigest() for n in ('audio.h','types.h')},'probe_source':source,'raw_layout_hex':raw.hex()}
report['script_sha256']=hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
(out/'abi_probe.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({v:r['layout'] for v,r in report['versions'].items()},indent=2))
