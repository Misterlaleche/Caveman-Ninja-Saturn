#!/usr/bin/env python3
"""Run the focused sprite-chain triple oracle and outer-call activity gate."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output',type=Path,required=True)
    parser.add_argument('--oracle-objects',type=Path,required=True)
    parser.add_argument('--rom',type=Path)
    parser.add_argument('--expect-red',action='store_true')
    parser.add_argument('--blocks',type=int,default=1,choices=[0,1])
    parser.add_argument('--routines',type=int,default=1,choices=[0,1])
    args=parser.parse_args()
    root=Path(__file__).resolve().parents[1];out=args.output.resolve();out.mkdir(parents=True,exist_ok=True)
    oracle=sorted(args.oracle_objects.resolve().glob('oracle_*.o'))
    if len(oracle)!=6:raise RuntimeError('All six independently compiled frozen R14 objects are required')
    sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
    commands=[];objects=[]
    with (out/'build.log').open('w') as log:
        def call(cmd):
            commands.append(cmd);subprocess.run(cmd,cwd=root,stdout=log,stderr=subprocess.STDOUT,check=True)
        # Non-LTO core objects make the linker-wrapped public slice boundary
        # observable. Board/helper code retains the ordinary host LTO flags.
        for source in sorted((root/'src/core/src/m68k').glob('*.c')):
            target=out/(source.stem+'.o')
            call(['cc','-std=c11','-O2','-Wall','-Wextra','-Werror','-c',str(source),'-o',str(target)])
            objects.append(target)
        binary=out/'sprite-chain'
        call(['cc','-std=c11','-O2','-flto','-Wall','-Wextra','-Werror','-Wclobbered',
              f'-DCN_NATIVE_ROUTINES={args.routines}',f'-DCN_NATIVE_BLOCKS={args.blocks}',
              '-DCN_FAST_POLLS=1','-DCN_SLICE_EXEC=1','-I',str(root/'src'),
              str(root/'tests/test_native_sprite_chain.c'),*[str(p) for p in objects],
              *[str(p) for p in oracle],'-Wl,--wrap=m68k_execute_sliced_mapped_bus','-o',str(binary)])
    rom=args.rom.resolve() if args.rom else root/'data/regions/maincpu.bin'
    cmd=[str(binary),str(rom)];commands.append(cmd)
    with (out/'result.log').open('w') as log:result=subprocess.run(cmd,cwd=root,stdout=log,stderr=subprocess.STDOUT)
    output=(out/'result.log').read_text()
    expected_red=result.returncode!=0 and 'complete states/counters match, but bounded chaining activity is absent' in output
    passed=expected_red if args.expect_red else result.returncode==0
    source_files=[root/'src/board.c',root/'tests/test_native_sprite_chain.c',
                  *sorted((root/'tests/fixtures').glob('sprite_chain*.inc'))]
    if (root/'src/native_sprite_chain.inc').exists():source_files.append(root/'src/native_sprite_chain.inc')
    report={'passed':passed,'expected_red':args.expect_red,'observed_activity_red':expected_red,
            'exit_code':result.returncode,'result':output,'commands':commands,
            'oracle_revision':'3ee4502f5f01e6c414231c8548fe4e6e8e5e9c6e',
            'oracle_object_sha256':{str(p):sha(p) for p in oracle},
            'source_sha256':{str(p.relative_to(root)):sha(p) for p in source_files},
            'rom_sha256':sha(rom),'guest_observer_for_activity':False,
            'build':{'blocks':args.blocks,'routines':args.routines,'polls':1,'sliced':1}}
    (out/'report.json').write_text(json.dumps(report,indent=2)+'\n')
    print(output.strip(),flush=True)
    if not passed:raise SystemExit('Focused gate did not produce the required result')


if __name__=='__main__':main()
