import json,pathlib,os,subprocess,hashlib
base=pathlib.Path('/workspace/scratch/2e50c771c446');repo=base/'caveman-r15-sprite-chain';out=base/'host_tools/r15-sprite-chain'
receipt=base/'host_tools/r15-windows-palette-integrated/build/build_receipt.json';j=json.loads(receipt.read_text())
cmds=j['commands'];link=next(c for c in cmds if any(x.endswith('.elf') for x in c) and '-nostartfiles' in c)
compile=next(c for c in cmds if '-c' in c and any(x.endswith('src/board.c') for x in c))
sdk=base/'host_tools/sdk/joengine-2026.3/Compiler/LINUX';env=os.environ.copy()
env['COMPILER_PATH']=str(sdk/'libexec/gcc/sh-none-elf/8.2.0')+':'+str(sdk/'sh-none-elf/bin')
env['LIBRARY_PATH']=str(sdk/'lib/gcc/sh-none-elf/8.2.0')+':'+str(sdk/'sh-none-elf/lib')
identity=[]
for stage in ('candidate',):
 dest=out/('assembly-'+stage);dest.mkdir(exist_ok=True)
 run_commands=[];objects={}
 if stage=='candidate':
  command=list(compile);src_i=command.index('-c')+1;obj_i=command.index('-o')+1
  command[src_i]=str(repo/'src/board.c');old_object=command[obj_i];command[obj_i]=str(dest/'01_board.o')
  objects[old_object]=command[obj_i];run_commands.append(command)
 command=[objects.get(x,x) for x in link]
 command += ['-save-temps','-fverbose-asm']
 command[command.index('-o')+1]=str(dest/'final.elf')
 command=[('-Wl,-Map,'+str(dest/'final.map')) if x.startswith('-Wl,-Map,') else x for x in command]
 run_commands.append(command)
 (dest/'commands.json').write_text(json.dumps(run_commands,indent=2)+'\n')
 with (dest/'build.log').open('w') as log:
  for c in run_commands:subprocess.run(c,cwd=dest,env=env,stdout=log,stderr=log,check=True)
 digest=hashlib.sha256((dest/'final.elf').read_bytes()).hexdigest()
 identity.append({'stage':stage,'elf_sha256':digest,'baseline_receipt':str(receipt),'byte_identical_to_executed_baseline':digest==j['artifacts']['CNINJA_R14.elf']['sha256'],'source_sha256':{f:hashlib.sha256((repo/f).read_bytes()).hexdigest() for f in ('src/board.c','src/native_sprite_chain.inc')}})
 (out/'assembly-identity.json').write_text(json.dumps(identity,indent=2)+'\n')
 if stage=='baseline' and not identity[-1]['byte_identical_to_executed_baseline']:raise SystemExit('Baseline final link changed')
 print(stage,digest,flush=True)
