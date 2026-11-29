#!/usr/bin/env python3
"""Run deliberate unsafe backend variants only in disposable temporary trees."""
import hashlib
import json
from pathlib import Path
import resource
import shutil
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parents[4]
HERE=Path(__file__).resolve().parent
MUTANTS={
    'ignore_unsplittable_slack':('SOUND_ALLOCATOR_SLACK=8','SOUND_ALLOCATOR_SLACK=0','actual_heap<=131072'),
    'free_without_sdk_forget':('{ jo_audio_free_pcm(&cached_sounds[index]); }',
        '{ jo_free(cached_sounds[index].data); cached_sounds[index].data=0; }','sdk_cache[j].data!=p'),
    'audible_priming':('backend_set_music_volume(0);','backend_set_music_volume(127);','!game_music_plays'),
    'stop_live_fx_on_failed_load':('if (!cache_ensure(index)) return;',
        'if (!cache_ensure(index)) { clear_effects(); return; }','cn_sound_stats.active_fx==1')}

def no_core():resource.setrlimit(resource.RLIMIT_CORE,(0,0))
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()

def main():
    source=(ROOT/'src/sound.c').read_text();rows=[]
    with tempfile.TemporaryDirectory(prefix='cninja_r06_audio_mutants_') as name:
        root=Path(name);(root/'src').mkdir();(root/'data/audio').mkdir(parents=True)
        shutil.copy2(ROOT/'src/sound.h',root/'src/sound.h')
        shutil.copy2(ROOT/'data/audio/catalog.inc',root/'data/audio/catalog.inc')
        for label,(old,new,expected) in MUTANTS.items():
            assert source.count(old)==1,(label,source.count(old))
            path=root/'src/sound.c';path.write_text(source.replace(old,new))
            binary=root/label
            command=['cc','-std=c11','-O2','-Wall','-Wextra','-Werror','-DCN_SATURN','-DCN_AUDIO=1',
                '-Itests/audio_stub','-I'+str(root/'src'),'tests/test_sound_native.c',str(path),'-o',str(binary)]
            compiled=subprocess.run(command,cwd=ROOT,text=True,capture_output=True)
            assert compiled.returncode==0,(label,compiled.stderr)
            result=subprocess.run([str(binary)],cwd=ROOT,text=True,capture_output=True,preexec_fn=no_core)
            assert result.returncode!=0 and expected in result.stderr,(label,result.returncode,result.stderr)
            row=dict(name=label,source_sha256=sha(path),replacement=dict(old=old,new=new),
                compile_exit_code=compiled.returncode,exit_code=result.returncode,
                expected_assertion=expected,stdout=result.stdout,stderr=result.stderr)
            (HERE/(label+'.log')).write_text(result.stdout+result.stderr);rows.append(row)
    report=dict(passed=True,scope='Negative controls of the host native-API model; not a Saturn hardware or SCSP-emulation claim',
        inputs={rel:sha(ROOT/rel) for rel in ('src/sound.c','src/sound.h','data/audio/catalog.inc','tests/test_sound_native.c','tests/audio_stub/jo/jo.h')},
        controls=rows)
    (HERE/'negative_controls.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(dict(passed=True,rejected_variants=[r['name'] for r in rows])))

if __name__=='__main__':main()
