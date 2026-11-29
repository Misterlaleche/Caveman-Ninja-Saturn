#!/usr/bin/env python3
"""Verify audio payload, command dispatcher, native loader contract and capture provenance."""
from __future__ import annotations
import argparse
import hashlib
import json
from pathlib import Path
import struct
import subprocess
import sys
import wave
import numpy as np

ROOT=Path(__file__).resolve().parents[2]
DEFAULT_OUTPUT=ROOT/'evidence/r06/audio/verification'

def sha(path):return hashlib.sha256(Path(path).read_bytes()).hexdigest()

def run(output,name,command):
    result=subprocess.run([str(s) for s in command],cwd=ROOT,capture_output=True,text=True)
    (output/(name+'.log')).write_text(result.stdout+result.stderr)
    assert result.returncode==0,(name,result.returncode,result.stdout,result.stderr)
    return {'command':[str(s) for s in command],'exit_code':result.returncode}

def pcm(path):
    with wave.open(str(path),'rb') as w:
        assert (w.getnchannels(),w.getframerate(),w.getsampwidth())==(2,44100,2)
        return np.frombuffer(w.readframes(w.getnframes()),'<i2').reshape(-1,2)

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--sdk',type=Path,default=ROOT.parent/'baseline_src/.sdk/joengine-2026.3')
    p.add_argument('--output',type=Path,default=DEFAULT_OUTPUT)
    p.add_argument('--build',type=Path,default=Path('/tmp/cninja_r06_audio_verify'))
    p.add_argument('--captures',type=Path,default=ROOT/'evidence/r04/audio')
    a=p.parse_args();output=a.output;output.mkdir(exist_ok=True,parents=True)
    build=a.build.resolve();build.mkdir(exist_ok=True,parents=True)
    common=['cc','-std=c11','-O2','-Wall','-Wextra','-Werror','-Isrc']
    checks={}
    checks['command_compile']=run(output,'command_compile',common+['-DCN_SOUND_TEST=1','tests/test_sound.c','src/sound.c','-o',build/'sound'])
    checks['command_contract']=run(output,'command_contract',[build/'sound'])
    checks['native_compile']=run(output,'native_compile',common+['-DCN_SATURN','-DCN_AUDIO=1','-Itests/audio_stub','tests/test_sound_native.c','src/sound.c','-o',build/'native'])
    checks['native_contract']=run(output,'native_contract',[build/'native'])
    checks['disabled_compile']=run(output,'disabled_compile',common+['-c','src/sound.c','-o',build/'disabled.o'])
    checks['payload']=run(output,'payload',[sys.executable,'-m','unittest','discover','-s','tests','-p','test_audio_assets.py','-v'])
    checks['ima']=run(output,'ima',[sys.executable,'-m','unittest','discover','-s','tests','-p','test_ima.py','-v'])
    for name in ('fx_budget','cache_probe','failure_probe','fx_cache_diagnostics'):
        checks[name]=run(output,name,[sys.executable,'-m','unittest','discover','-s','tests','-p','test_'+name+'.py','-v'])
    sdk=a.sdk.resolve();cc=sdk/'Compiler/LINUX/bin/sh-none-elf-gcc-8.2.0'
    shflags=['-m2','-mb','-O2','-std=gnu11','-fms-extensions','-fno-common','-fno-builtin','-Wall','-Wextra','-Werror','-Wno-unused-parameter',
        '-I'+str(sdk/'jo_engine'),'-I'+str(sdk/'Compiler/WINDOWS/sh-elf/include'),'-Isrc',
        '-DCN_SATURN','-DCN_AUDIO=1','-DJO_FRAMERATE=1','-DJO_COMPILE_WITH_FS_SUPPORT','-DJO_COMPILE_WITH_AUDIO_SUPPORT',
        '-DJO_NTSC_VERSION','-DJO_MAX_SPRITE=16','-DJO_MAP_MAX_LAYER=8','-DJO_MAX_SPRITE_ANIM=16','-DNDEBUG']
    checks['actual_sh2_compile']=run(output,'actual_sh2_compile',[cc]+shflags+['-c','src/sound.c','-o',build/'sound_sh2.o'])
    # Derive the telemetry ABI from the real SH-2 compiler, including no-audio
    # static globals; this does not infer target layout from a host struct.
    fields=('magic version capacity_bytes current_bytes peak_bytes payload_bytes peak_payload_bytes '
        'allocator_bytes peak_allocator_bytes cached_assets peak_cached_assets hits misses evictions '
        'loads failures read_bytes max_asset_bytes music_ring_primed prime_failures').split()
    abi_source=build/'cache_abi.c'
    abi_source.write_text('#include <stddef.h>\n#include "sound.h"\n'
        'const unsigned cn_cache_abi[] __attribute__((section(".cnabi"))) = {'+
        ','.join(['sizeof(CnFxCacheStats)']+['offsetof(CnFxCacheStats,'+f+')' for f in fields])+'};\n')
    checks['actual_sh2_abi_compile']=run(output,'actual_sh2_abi_compile',[cc]+shflags+['-c',abi_source,'-o',build/'cache_abi.o'])
    objcopy=sdk/'Compiler/LINUX/bin/sh-none-elf-objcopy'
    checks['actual_sh2_abi_extract']=run(output,'actual_sh2_abi_extract',[objcopy,'-O','binary','--only-section=.cnabi',build/'cache_abi.o',build/'cache_abi.bin'])
    values=struct.unpack('>21I',(build/'cache_abi.bin').read_bytes())
    assert values==(80,*range(0,80,4)),values
    abi={'size_bytes':values[0],'field_offsets':dict(zip(fields,values[1:])),
        'compiler_sha256':sha(cc),'source_sha256':sha(abi_source),'object_sha256':sha(build/'cache_abi.o')}
    allocator=sdk/'jo_engine/malloc.c'
    checks['shared_heap_allocator_compile']=run(output,'shared_heap_allocator_compile',
        ['cc','-std=gnu11','-O2','-fms-extensions','-DJO_FRAMERATE=1','-Wall','-Wextra',
         '-Werror','-Wno-unused-parameter','-I'+str(sdk/'jo_engine'),'-c',allocator,'-o',build/'sdk_malloc_host.o'])
    checks['shared_heap_compile']=run(output,'shared_heap_compile',common+
        ['-DCN_SATURN','-DCN_AUDIO=1','-Itests/audio_stub','tests/test_sound_heap.c','src/sound.c',
         build/'sdk_malloc_host.o','-Wl,--wrap=jo_malloc_with_behaviour','-o',build/'shared_heap'])
    checks['shared_heap_contract']=run(output,'shared_heap_contract',[build/'shared_heap'])
    shared_heap={'allocator_path':str(allocator),'allocator_sha256':sha(allocator),
        'test_source_sha256':sha(ROOT/'tests/test_sound_heap.c'),
        'allocator_object_sha256':sha(build/'sdk_malloc_host.o'),'test_binary_sha256':sha(build/'shared_heap'),
        'notes':'Unmodified pinned Jo malloc.c linked on host. FS allocates 32768 bytes, music 262144; saved Saturn heap sizes and the exact failing sequence are reproduced before 4096 additional operations.'}
    captures=a.captures;natural=pcm(captures/'natural/out.wav')
    original_events=list(struct.iter_unpack('>dBBB',(captures/'natural/chips.bin').read_bytes()))
    isolation=[]
    for name,end in [('coin_isolated',2.598),('start04',4.072),('music05',4.109)]:
        frames=int(end*44100)
        other=pcm(captures/name/'out.wav')
        mismatches=int(np.count_nonzero(np.any(natural[:frames]!=other[:frames],axis=1)))
        chip1=[e for e in original_events if e[0]<end]
        chip2=[e for e in struct.iter_unpack('>dBBB',(captures/name/'chips.bin').read_bytes()) if e[0]<end]
        assert mismatches==0 and chip1==chip2,name
        isolation.append({'capture':name,'end_seconds':end,'frames_compared':frames,
                          'mismatching_stereo_frames':mismatches,'chip_events_compared':len(chip1),'chip_events_equal':True})
    manifest=json.loads((ROOT/'data/audio/manifest.json').read_text())
    report={'checks':checks,'capture_prefixes':isolation,'native_scsp_emulation_tested_here':False,
            'hardware_saturn_tested':False,'note':'Native contract uses real PCM files and stub Jo hardware. Audible Saturn output and stream underruns require the integrated native run.',
            'payload_bytes':manifest['total_disc_payload_bytes'],'resident_bytes':manifest['resident_fx_bytes'],
            'fx_cache_abi':abi,'shared_heap':shared_heap,
            'sources':{str(ROOT.joinpath(f).relative_to(ROOT)):sha(ROOT/f) for f in
                ['src/sound.c','src/sound.h','data/audio/catalog.inc','data/audio/manifest.json',
                 'tools/audio/trace.lua','tools/audio/build_assets.py','tools/audio/ima.py',
                 'tools/audio/extend_assets.py','tools/audio/fx_budget.py','tools/audio/probe_cache.py',
                 'tools/audio/probe_cache_fixture.inc','tools/audio/validate_cache.py',
                 'tools/audio/probe_failure.py','tools/audio/probe_failure_fixture.inc','tools/audio/validate_failure.py',
                 'tests/test_sound.c','tests/test_sound_native.c','tests/test_sound_heap.c','tests/audio_stub/jo/jo.h']}}
    (output/'report.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps({'passed':True,'checks':list(checks),'capture_prefixes':isolation},indent=2))

if __name__=='__main__':main()
