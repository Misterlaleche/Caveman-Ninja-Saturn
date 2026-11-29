"""Serialize the sprite differential fixtures on independently compiled R05/R06."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess as sp
import tempfile

here=Path(__file__).resolve().parent
root=here.parents[2]
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--baseline',type=Path,required=True)
p.add_argument('--out',type=Path,required=True)
a=p.parse_args();a.out=a.out.resolve();a.out.mkdir(parents=True,exist_ok=True)
digest=lambda path:hashlib.sha256(path.read_bytes()).hexdigest()
test=root/'tests/test_native_sprite.c'
report={'scope':'Isolated PC/register/RAM setup around original instruction-byte fixtures; not campaign evidence',
        'test_sha256':digest(test),'sources':{},'streams':{}}
with tempfile.TemporaryDirectory(prefix='cn_r06_sprite_oracle_') as work:
    work=Path(work)
    shutil.copy2(test,work/'test_native_sprite.c')
    for label,tree in [('r05_generic',a.baseline),('r06_native',root)]:
        src=work/label/'src';shutil.copytree(tree/'src',src)
        report['sources'][label]={str(f.relative_to(src)):digest(f) for f in sorted(src.rglob('*')) if f.is_file()}
        exe=work/label/'fixtures'
        flags=['-O2','-std=c11','-Wall','-Wextra','-Werror']
        if label=='r06_native':flags+=['-DCN_NATIVE_BLOCKS=1','-DCN_SLICE_EXEC=1']
        sp.run(['cc',*flags,'-I'+str(src),str(work/'test_native_sprite.c'),str(src/'board.c'),*map(str,sorted((src/'core/src/m68k').glob('*.c'))),'-o',str(exe)],check=True)
        with (a.out/(label+'.log')).open('w') as log:
            proc=sp.Popen([str(exe),'--emit'],stdout=sp.PIPE,stderr=log)
            h=hashlib.sha256();count=0
            for block in iter(lambda:proc.stdout.read(1<<20),b''):count+=len(block);h.update(block)
            assert proc.wait()==0
        report['streams'][label]={'bytes':count,'sha256':h.hexdigest()}
        print(label,report['streams'][label],flush=True)
        assert report['streams'][label]==report['streams']['r05_generic']
report['equal']=True
(a.out/'verified.json').write_text(json.dumps(report,indent=2)+'\n')
