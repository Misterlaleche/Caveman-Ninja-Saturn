#!/usr/bin/env python3
"""Private application sampler; never edits production, SDK or guest state."""
import argparse
import difflib
import hashlib
import importlib.util
import json
from pathlib import Path
import shutil
import subprocess
import sys

BASE=Path(__file__).resolve().parent
WORK=BASE.parent.parent
SOURCE=WORK/'caveman-r15-prefilter-integrated'
REVISION='c092bf1b217a02d9d76cf89316d42d7b5070eb31'
SNAPSHOT=BASE/'source_snapshot'
BENCHMARK=BASE/'fixed_input_frozen.py'
SDK=WORK/'host_tools/sdk/joengine-2026.3'
SDK_ZIP=Path('/workspace/scratch/2f839389de56/project_sources/02-joengine-2026.3.zip')
CHECKPOINTS=(300,360,600,1200)
CODE_START=0x06004000
STACK_BOTTOM=0x060fbc00

def sha(path):return hashlib.sha256(Path(path).read_bytes()).hexdigest()
def write(path,obj):path.write_text(json.dumps(obj,indent=2)+'\n')
def load(name,path):
    spec=importlib.util.spec_from_file_location(name,path)
    module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module);return module
def input_hashes(root):
    return {str(f.relative_to(root)):sha(f) for sub in ['src','tools']
            for f in sorted((root/sub).rglob('*')) if f.is_file() and f.suffix in ['.c','.h','.inc','.py']}

def setup():
    revision=subprocess.check_output(['git','rev-parse','HEAD'],cwd=SOURCE,text=True).strip()
    if revision!=REVISION:raise ValueError('Selected production source revision changed')
    current=input_hashes(SOURCE)
    if SNAPSHOT.exists():
        old=json.loads((BASE/'setup_provenance.json').read_text())
        if old['source_hashes']!=current:raise ValueError('Frozen source inputs changed')
        return
    for sub in ['src','tools']:
        shutil.copytree(SOURCE/sub,SNAPSHOT/sub,ignore=shutil.ignore_patterns('__pycache__','*.pyc'))
    (SNAPSHOT/'data').symlink_to(SOURCE/'data',target_is_directory=True)
    shutil.copyfile(SOURCE/'tools/benchmark/fixed_input.py',BENCHMARK)
    builder=SNAPSHOT/'tools/build_saturn.py';original=builder.read_text();text=original
    anchors=[('engine_units = ENGINE_UNITS + (["audio"] if args.audio_dir else [])',
              'engine_units = ENGINE_UNITS + ["profile"] + (["audio"] if args.audio_dir else [])'),
             ('defines = ["JO_FRAMERATE=1",','defines = ["JO_COMPILE_WITH_PROFILER_SUPPORT", "JO_FRAMERATE=1",'),
             ('flags = ["-m2", "-mb", "-O2",','flags = ["-g", "-m2", "-mb", "-O2",'),
             ('    receipt["raw_bytes"] = raw.stat().st_size',
              '    receipt["raw_bytes"] = raw.stat().st_size\n    receipt["coarse_profile_layout"] = CN_PROFILE_LINK_GATE(elf)')]
    for old,new in anchors:
        if text.count(old)!=1:raise ValueError('Build anchor changed: '+old)
        text=text.replace(old,new)
    builder.write_text(text)
    write(BASE/'setup_provenance.json',{'diagnostic_only':True,'source':str(SOURCE),
        'source_revision':REVISION,'source_hashes':current,'benchmark_sha256':sha(BENCHMARK),
        'private_builder_original_sha256':hashlib.sha256(original.encode()).hexdigest(),
        'private_builder_sha256':sha(builder),'SDK_modified':False,'SDK_sampler_called':False,
        'SDK_sampler_macros_redefined':False,'audio_enabled':True,'state_loads':False,
        'ROM_patches':False,'emulator_memory_writes':False,
        'snapshot_transport':'Read-only observational native states; never restored.'})

def all_symbols(elf):
    lines=subprocess.check_output(['nm','-n',str(elf)],text=True).splitlines()
    return {x.split()[-1]:int(x.split()[0],16) for x in lines if len(x.split())>=3}

def validate_layout(elf):
    reader=load('coarse_layout_state',SNAPSHOT/'tools/native_state.py')
    symbols=reader.symbols(elf);plain=all_symbols(elf)
    buffer=symbols['cn_coarse_buffer'];size=symbols.sizes['cn_coarse_buffer']
    record=symbols['cn_coarse_record'];record_size=symbols.sizes['cn_coarse_record']
    pointer=symbols['cn_coarse_histogram'];pointer_size=symbols.sizes['cn_coarse_histogram']
    overflow=symbols['cn_coarse_overflow'];overflow_size=symbols.sizes['cn_coarse_overflow']
    if size!=2048*2+32 or record_size!=77*4 or pointer_size!=4 or overflow_size!=4:
        raise ValueError('Unexpected application profiler object ABI')
    app_bytes=size+record_size+pointer_size+overflow_size
    if app_bytes>5*1024:raise ValueError('Application profiler BSS exceeds5KiB')
    for address,n in [(buffer,size),(record,record_size),(pointer,pointer_size),(overflow,overflow_size)]:
        if not CODE_START<=address<address+n<=plain['__bend']<=STACK_BOTTOM:
            raise ValueError('Profiler object is not wholly reserved in high BSS')
    if buffer&15:raise ValueError('Histogram guard buffer lost16-byte alignment')
    coverage_end=CODE_START+2047*256
    if plain['__etext']>coverage_end:raise ValueError('256-byte bins do not cover all text')
    if plain['__jo_work_end']>STACK_BOTTOM:raise ValueError('JO_WORK reaches native stack')
    heap_begin=(plain['__jo_work_end']+15)&~15;heap_bytes=STACK_BOTTOM-heap_begin
    # main.c configures 16 sectors. backend_load opens this reader before
    # allocating its FX payload; the music ring is live during active music.
    # This necessary capacity bound precedes the runtime allocator check.
    music=262144+8;effect=((105288+31)&~31)+8;reader_bytes=16*2048+8
    result={'buffer_address':hex(buffer),'buffer_bytes':size,'record_address':hex(record),
        'record_bytes':record_size,'application_diagnostic_bss_bytes':app_bytes,
        'application_cap_bytes':5*1024,'text_end':hex(plain['__etext']),
        'histogram_counter_bytes':2,'histogram_bins':2048,'bucket_bytes':256,
        'overflow_address':hex(overflow),'sampling_interval_frt_ticks':512,
        'coverage_end_exclusive':hex(coverage_end),'all_text_covered':True,
        'bss_end':hex(plain['__bend']),'work_start':hex(plain['__jo_work_start']),
        'work_end':hex(plain['__jo_work_end']),'heap_begin':hex(heap_begin),
        'heap_after_work_bytes':heap_bytes,'stack_bottom':hex(STACK_BOTTOM),
        'required_music_block_bytes':music,'required_largest_fx_block_bytes':effect,
        'required_reader_block_bytes':reader_bytes,
        'minimum_capacity_headroom_bytes':heap_bytes-music-effect-reader_bytes,
        'capacity_gate_passed':heap_bytes>=music+effect+reader_bytes,
        'runtime_heap_audio_gate_pending':True}
    write(elf.parent.parent/'profile_layout.json',result)
    if not result['capacity_gate_passed']:
        raise ValueError('Contiguous main heap fails music+largestFX+32KiB reader capacity gate')
    return result

def configure_benchmark(mode):
    benchmark=load('coarse_benchmark',BENCHMARK)
    original_prepare=benchmark.prepare;original_load=benchmark.load_module
    def prepare(source,out,assets,graphics_mode='selected_bank',checkpoints=CHECKPOINTS):
        saved=out/'main-before-profile.c'
        if not saved.exists():
            tree=original_prepare(source,out,assets,graphics_mode,checkpoints)
            saved.write_bytes((tree/'src/main.c').read_bytes())
        else:tree=out/'generated_source'
        text=saved.read_text();template=(BASE/'coarse_profile.inc').read_text()
        if template.count('@MODE@')!=1:raise ValueError('Mode word template changed')
        declaration=template.replace('@MODE@','1' if mode=='sample' else '2')
        if text.count('static void frame(void)\n')!=1 or text.count('    cn_benchmark_capture();\n')!=1:
            raise ValueError('Benchmark capture anchors changed')
        text=text.replace('static void frame(void)\n',declaration+'\nstatic void frame(void)\n',1)
        text=text.replace('    cn_benchmark_capture();\n',
                          '    cn_coarse_before_capture();\n    cn_benchmark_capture();\n    cn_coarse_after_capture();\n',1)
        (tree/'src/main.c').write_text(text)
        (out/'profile_main.diff').write_text(''.join(difflib.unified_diff(
            saved.read_text().splitlines(True),text.splitlines(True),fromfile='benchmark/main.c',tofile='coarse/main.c')))
        write(out/'profile_provenance.json',{'diagnostic_only':True,'mode':mode,
            'template_sha256':sha(BASE/'coarse_profile.inc'),'generated_main_sha256':sha(tree/'src/main.c'),
            'SDK_modified':False,'audio_enabled':True,'original_music_work_bytes':262144,
            'original_fx_cache_capacity_bytes':131072,'profile_ticks':[600,1200],
            'bucket_bytes':256,'counter_bytes':2,'counter_count':2048,
            'sampling_interval_frt_ticks':512,'overflow_invalidates_profile':True,'state_loads':False})
        return tree
    def load_checked(name,path):
        module=original_load(name,path)
        if name=='benchmark_build':module.CN_PROFILE_LINK_GATE=validate_layout
        return module
    benchmark.prepare=prepare;benchmark.load_module=load_checked;return benchmark

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action',choices=['prepare','link','control','sample'])
    args=parser.parse_args();setup()
    if args.action=='prepare':
        print('Private source snapshot prepared; no build or run.');return 0
    mode='sample' if args.action=='sample' else 'control'
    benchmark=configure_benchmark(mode)
    if args.action=='link':
        out=BASE/'link_control';out.mkdir(exist_ok=True)
        tree=benchmark.prepare(SNAPSHOT,out,WORK/'recovered/r13-inputs/GRAPH.BIN','stream',CHECKPOINTS)
        sys.path.insert(0,str(SNAPSHOT/'tools'))
        builder=benchmark.load_module('benchmark_build',SNAPSHOT/'tools/build_saturn.py');builder.ROOT=tree
        sys.argv=['build_saturn.py','--sdk',str(SDK),'--sdk-zip',str(SDK_ZIP),
            '--stream-assets',str(WORK/'recovered/r13-inputs/GRAPH.BIN'),
            '--program',str(SNAPSHOT/'data/regions/maincpu.bin'),'--output',str(out/'build'),
            '--fast-polls','--native-blocks','--native-routines','--slice-exec','--jobs=2','--revision=R14',
            '--audio-dir',str(WORK/'recovered/r13-inputs/audio')]
        write(out/'build_invocation.json',{'ROOT_override':str(tree),'argv':sys.argv,'disc':False})
        return builder.main()
    if (BASE/args.action/'benchmark_report.json').exists():
        raise ValueError('A completed run exists; do not overwrite verified evidence')
    if args.action=='sample':
        validation=BASE/'control_validation.json'
        if not validation.exists() or not json.loads(validation.read_text())['passed']:
            raise ValueError('The control must fully validate before sampling')
    sys.argv=[str(BENCHMARK),'--source',str(SNAPSHOT),'--output',str(BASE/args.action),
        '--sdk',str(SDK),'--sdk-zip',str(SDK_ZIP),
        '--iso-tool',str(WORK/'host_tools/genisoimage/usr/bin/genisoimage'),
        '--runtime',str(WORK/'host_tools/mednafen_appimage/AppDir'),
        '--bios',str(WORK/'project_sources/02-mpr-17933-1-.bin'),
        '--stream-assets',str(WORK/'recovered/r13-inputs/GRAPH.BIN'),
        '--audio-dir',str(WORK/'recovered/r13-inputs/audio'),'--record-audio',
        '--checkpoints','300,360,600,1200','--seconds','360',
        '--host-events',str(WORK/'host_tools/r13a_perf_trace/independent-play-v1/events.csv'),
        '--build-arg=--native-blocks','--build-arg=--native-routines','--build-arg=--slice-exec',
        '--build-arg=--jobs=2','--build-arg=--revision=R14']
    return benchmark.main()

if __name__=='__main__':raise SystemExit(main())
