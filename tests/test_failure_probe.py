"""A missing CD effect must preserve the longer effect and active music."""
import copy
import json
from pathlib import Path
import sys
import tempfile
import unittest

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools/audio'))
import probe_failure as probe
import validate_failure as validator


class FailureProbe(unittest.TestCase):
    def test_prepare_omits_only_the_intended_disc_member_and_keeps_runtime(self):
        with tempfile.TemporaryDirectory(prefix='cninja_r06_failure_probe_') as temporary:
            output=Path(temporary)/'source';fixture=probe.prepare(ROOT,output)
            self.assertEqual({p.name for p in (output/'data/audio/disc').iterdir()},
                             {'M04.WAV','M0F.WAV','F38.PCM'})
            for name in ('src/sound.c','src/sound.h','data/audio/catalog.inc','data/audio/manifest.json'):
                self.assertEqual(probe.sha(output/name),probe.sha(ROOT/name))
            self.assertEqual(fixture['expected_missing_filename'],'F22.PCM')
            self.assertIn('--require-fx-cache',fixture['forbidden_launcher_args'])
            self.assertIn('--require-clean-audio',fixture['forbidden_launcher_args'])
            self.assertEqual(fixture['schedule'],probe.SCHEDULE)
            self.assertEqual(fixture['probe_symbol_bytes'],80+96*len(probe.SCHEDULE))

    def test_transport_requires_exactly_one_expected_failure_without_stopping_fx(self):
        manifest=json.loads((ROOT/'data/audio/manifest.json').read_text())
        fixture=dict(profile='r06_missing_fx',binding='a'*64,diagnostic_main_sha256='b'*64,
            generator_sha256=probe.sha(probe.__file__),
            template_sha256=probe.sha(Path(probe.__file__).with_name('probe_failure_fixture.inc')),
            schedule=probe.SCHEDULE,expected_missing_filename='F22.PCM')
        rows=[];now=500;music=0;failure=0
        for i,action in enumerate(probe.SCHEDULE):
            now+=action['delay_ms']+100;old=music
            if action['label']=='music_start':music=15
            if action['label']=='music_stop':music=0
            if action['label']=='missing_fx':failure=1
            rows.append(dict(step=i,tick=i+1,before_ms=now,after_ms=now+20,
                command_count=len(action['commands']),command_word=probe.packed(action['commands']),
                before_music=old,after_music=music,before_fx=0,
                after_fx=int(action['label']=='missing_fx'),underruns=0,failures=failure,
                error=0x10022 if failure else 0,graph_reads=i+1,graph_sectors=2*i+2,
                cache_bytes=0,cache_peak=104552,cache_hits=0,cache_misses=2 if failure else 0,
                cache_evictions=1 if failure else 0,cache_loads=1 if failure else 0,
                cache_failures=failure,payload_bytes=0,allocator_bytes=0));now+=20
        commands=[c for a in probe.SCHEDULE for c in a['commands']];h=2166136261
        for c in commands:h=((h^c)*16777619)&0xffffffff
        state=dict(complete=True,binding='a'*64,diagnostic_main_sha256='b'*64,
            manifest_sha256=probe.sha(ROOT/'data/audio/manifest.json'),music_buffer=262144,
            disc_inputs={a['filename']:a['sha256'] for a in manifest['assets'] if a['command'] in (4,15,0x38)},
            runtime=dict(status=4,error=0),rows=rows,prime_window=dict(before_ms=50,after_ms=400),
            sound=dict(enabled=1,ready=1,resident_bytes=0,error=0x10022,load_failures=1,
                unknown=0,underruns_total=0,duplicate_batches=0,unsupported_controls=0,
                commands=5,music_starts=1,effects=1,controls=2,command_hash=h,
                command_counts={'01':1,'03':1,'0f':1,'22':1,'38':1}),
            fx_cache=dict(magic=0x43465843,version=1,capacity_bytes=131072,
                current_bytes=0,payload_bytes=0,allocator_bytes=0,cached_assets=0,peak_bytes=104552,
                hits=0,misses=2,loads=1,evictions=1,failures=1,music_ring_primed=1,prime_failures=0),
            disc=dict(reads=200,io_errors=0,bad_requests=0))
        self.assertTrue(all(validator.transport(state,fixture,manifest,ROOT/'data/audio').values()))
        for field,value in [('error',0x10023),('load_failures',2),('underruns_total',1)]:
            bad=copy.deepcopy(state);bad['sound'][field]=value
            self.assertFalse(all(validator.transport(bad,fixture,manifest,ROOT/'data/audio').values()),field)
        for label,field,value in [('missing_fx','after_fx',0),('fx_expired','after_fx',1),('music_alive','after_music',0)]:
            bad=copy.deepcopy(state)
            bad['rows'][next(i for i,a in enumerate(probe.SCHEDULE) if a['label']==label)][field]=value
            self.assertFalse(all(validator.transport(bad,fixture,manifest,ROOT/'data/audio').values()),label)
        bad=copy.deepcopy(state);bad['disc_inputs']['F22.PCM']='c'*64
        self.assertFalse(all(validator.transport(bad,fixture,manifest,ROOT/'data/audio').values()))


if __name__=='__main__':unittest.main()
