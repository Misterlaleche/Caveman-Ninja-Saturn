#!/usr/bin/env python3
"""Private compiler-size/cache experiment; original source and SDK are unchanged."""
import importlib.util,json,hashlib,sys
from pathlib import Path
BASE=Path(__file__).resolve().parent
WORK=BASE.parent.parent
SOURCE=WORK/'caveman-r15'
mode=sys.argv[1]
if mode not in ('Os','O3','video-O3'):raise SystemExit('Expected Os, O3 or video-O3')
def load(name,path):
 s=importlib.util.spec_from_file_location(name,path);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
benchmark=load('cflags_benchmark',SOURCE/'tools/benchmark/fixed_input.py')
original_load=benchmark.load_module
builder_path=BASE/f'build_{mode}.py'
original=(SOURCE/'tools/build_saturn.py').read_text()
anchor='flags = ["-m2", "-mb", "-O2",'
if original.count(anchor)!=1:raise ValueError('Builder flag anchor changed')
changed=original.replace(anchor,f'flags = ["-m2", "-mb", "-{mode}",')
if mode=='video-O3':
    changed=original
    compile_anchor='command = [str(cc), *flags, "-c", str(source), "-o", str(obj)]'
    if changed.count(compile_anchor)!=1:raise ValueError('Compile anchor changed')
    changed=changed.replace(compile_anchor,'command = [str(cc), *flags, *(["-O3"] if source.name in ("video.c", "assets.c") else []), "-c", str(source), "-o", str(obj)]')
builder_path.write_text(changed)
(BASE/f'{mode}-provenance.json').write_text(json.dumps({'diagnostic_only':True,'source_commit':'801c654','original_builder_sha256':hashlib.sha256(original.encode()).hexdigest(),'modified_builder_sha256':hashlib.sha256(changed.encode()).hexdigest(),'compile_optimization':mode,'SDK_source_modified':False,'original_source_modified':False},indent=2)+'\n')
sys.path.insert(0,str(SOURCE/'tools'))
def redirected(name,path):
 return original_load(name,builder_path if name=='benchmark_build' else path)
benchmark.load_module=redirected
sys.argv=[str(SOURCE/'tools/benchmark/fixed_input.py'),'--source',str(SOURCE),'--output',str(BASE/mode),'--sdk',str(WORK/'host_tools/sdk/joengine-2026.3'),'--sdk-zip','/workspace/scratch/2f839389de56/project_sources/02-joengine-2026.3.zip','--iso-tool',str(WORK/'host_tools/genisoimage/usr/bin/genisoimage'),'--runtime',str(WORK/'host_tools/mednafen_appimage/AppDir'),'--bios',str(WORK/'project_sources/02-mpr-17933-1-.bin'),'--host-events',str(WORK/'host_tools/r13a_perf_trace/independent-play-v1/events.csv'),'--stream-assets',str(WORK/'recovered/r13-inputs/GRAPH.BIN'),'--audio-dir',str(WORK/'recovered/r13-inputs/audio'),'--record-audio','--seconds','360','--fast-forward','8','--checkpoints','300,360,600,1200','--build-arg=--native-blocks','--build-arg=--native-routines','--build-arg=--slice-exec','--build-arg=--jobs=2','--build-arg=--revision=R14']
raise SystemExit(benchmark.main())
