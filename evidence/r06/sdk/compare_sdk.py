#!/usr/bin/env python3
"""Read-only ZIP/source integrity and targeted Jo Engine 2026.3 -> 2026.7 diff."""
import argparse
import collections
import difflib
import hashlib
import json
from pathlib import Path
import zipfile

def sha(data):
    return hashlib.sha256(data).hexdigest()

parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--old-zip',type=Path,required=True)
parser.add_argument('--new-zip',type=Path,required=True)
parser.add_argument('--old-source',type=Path,required=True)
parser.add_argument('--output',type=Path,required=True)
args=parser.parse_args()
args.output.mkdir(parents=True,exist_ok=True)
archives=[zipfile.ZipFile(args.old_zip),zipfile.ZipFile(args.new_zip)]
paths=[args.old_zip,args.new_zip]
maps=[{i.filename.split('/',1)[1]:i for i in z.infolist() if '/' in i.filename and not i.is_dir()} for z in archives]
report={'archives':[], 'changes':[], 'old_source_validation':{}, 'selected_files':{}, 'compiler_linux_identical':True}
for path,z,m in zip(paths,archives,maps):
    bad=z.testzip()
    report['archives'].append({'path':str(path),'bytes':path.stat().st_size,'sha256':sha(path.read_bytes()),'files':len(m),'members':len(z.infolist()),'expanded_bytes':sum(i.file_size for i in z.infolist()),'all_members_crc_valid':bad is None,'bad_member':bad})
counts=collections.Counter()
for name in sorted(set(maps[0])|set(maps[1])):
    a=maps[0].get(name); b=maps[1].get(name)
    kind='added' if a is None else 'removed' if b is None else 'changed' if (a.CRC,a.file_size)!=(b.CRC,b.file_size) else 'identical'
    counts[kind]+=1
    if kind!='identical':
        report['changes'].append({'kind':kind,'path':name,'old_bytes':a.file_size if a else None,'new_bytes':b.file_size if b else None})
        if name.startswith('Compiler/LINUX/'): report['compiler_linux_identical']=False
report['counts']=dict(counts)
source_matches=[]; source_mismatches=[]; source_missing=[]
for name,meta in maps[0].items():
    if not name.startswith(('jo_engine/','Compiler/COMMON/','Compiler/LINUX/')): continue
    p=args.old_source/name
    if not p.exists(): source_missing.append(name);continue
    if sha(p.read_bytes())==sha(archives[0].read(meta)): source_matches.append(name)
    else:source_mismatches.append(name)
report['old_source_validation']={'matched_count':len(source_matches),'mismatches':source_mismatches,'missing':source_missing}
critical_unchanged={}
for name in sorted(set(maps[0])&set(maps[1])):
    if name.startswith(('Compiler/LINUX/','jo_engine/sound_driver/')) or name in ('jo_engine/internal/fs.h','Compiler/COMMON/IP.BIN'):
        hashes=[sha(z.read(m[name])) for z,m in zip(archives,maps)]
        critical_unchanged[name]={'old_sha256':hashes[0],'new_sha256':hashes[1],'identical':hashes[0]==hashes[1]}
report['critical_unchanged_sha256']=critical_unchanged
report['compiler_linux_identical']=all(v['identical'] for k,v in critical_unchanged.items() if k.startswith('Compiler/LINUX/'))
selected=['jo_engine/audio.c','jo_engine/jo/audio.h','jo_engine/internal/audio.h','jo_engine/malloc.c','jo_engine/jo/malloc.h','jo_engine/fs.c','jo_engine/jo/fs.h','jo_engine/core.c','jo_engine/jo/core.h','jo_engine/jo/types.h','jo_engine/jo/conf.h','jo_engine/jo/video.h','jo_engine/video.c','jo_engine/start.S','Compiler/COMMON/ip.S','Compiler/COMMON/jo.linker','Compiler/COMMON/jo_engine_makefile','jo_engine/internal/sega_saturn.h','jo_engine/jo/sega_saturn.h','jo_engine/jo/vdp2.h','jo_engine/internal/vdp2.h','jo_engine/vdp2.c','jo_engine/vdp1_command_pipeline.c','jo_engine/slave.c']
diffs=args.output/'diffs';diffs.mkdir(exist_ok=True)
for name in selected:
    data=[z.read(m[name]) if name in m else b'' for z,m in zip(archives,maps)]
    report['selected_files'][name]={'old_sha256':sha(data[0]) if name in maps[0] else None,'new_sha256':sha(data[1]) if name in maps[1] else None,'old_bytes':len(data[0]),'new_bytes':len(data[1]),'identical':data[0]==data[1]}
    if data[0]!=data[1]:
        patch='\n'.join(difflib.unified_diff(data[0].decode(errors='replace').splitlines(),data[1].decode(errors='replace').splitlines(),fromfile='2026.3/'+name,tofile='2026.7/'+name,n=3))+'\n'
        (diffs/(name.replace('/','__')+'.diff')).write_text(patch)
report['script_sha256']=sha(Path(__file__).read_bytes())
(args.output/'comparison.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:report[k] for k in ['archives','counts','compiler_linux_identical','old_source_validation']},indent=2))
if any(not x['all_members_crc_valid'] for x in report['archives']) or source_mismatches:
    raise SystemExit(1)
