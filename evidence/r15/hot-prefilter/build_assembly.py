from pathlib import Path
import hashlib,json,subprocess
root=Path('/workspace/scratch/2e50c771c446');repo=root/'caveman-r15-data-prefilter';out=root/'host_tools/r15-hot-prefilter/assembly';out.mkdir(exist_ok=True)
baseline=root/'host_tools/r15-windows-hot-data';r=json.loads((baseline/'build/build_receipt.json').read_text())
compile=list(next(c for c in r['commands'] if '-c' in c and c[c.index('-c')+1].endswith('/board.c')))
oldobj=compile[compile.index('-o')+1];oldsrc=Path(compile[compile.index('-c')+1]);assert oldsrc.read_bytes()==(repo/'src/board.c').read_bytes()
compile[compile.index('-o')+1]=str(out/'board.o');compile[compile.index('-c')+1]=str(repo/'src/board.c')
compile=[('-I'+str(repo/'src')) if x=='-I'+str(oldsrc.parent) else x for x in compile]
link=list(next(c for c in r['commands'] if '-nostartfiles' in c));original=link[link.index('-o')+1]
link=[str(out/'board.o') if x==oldobj else x for x in link];link[link.index('-o')+1]=str(out/'data.elf')
link=[('-Wl,-Map,'+str(out/'data.map')) if x.startswith('-Wl,-Map,') else x for x in link]+['-save-temps','-fverbose-asm']
(out/'commands.json').write_text(json.dumps({'baseline':original,'compile':compile,'link':link},indent=2)+'\n')
with (out/'build.log').open('w') as log:
 subprocess.run(compile,cwd=out,stdout=log,stderr=subprocess.STDOUT,check=True)
 subprocess.run(link,cwd=out,stdout=log,stderr=subprocess.STDOUT,check=True)
print('data SH-2 ELF linked',hashlib.sha256((out/'data.elf').read_bytes()).hexdigest(),flush=True)
