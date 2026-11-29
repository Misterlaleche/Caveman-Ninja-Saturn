"""The R06 diagnostic must bind real inputs and reject missing tails/clock drift."""
from collections import Counter
import copy
import json
from pathlib import Path
import sys
import tempfile
import unittest
import wave
import numpy as np
from scipy.signal import resample_poly
from scipy.signal import correlate,find_peaks

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools/audio'))
import probe_cache as probe
import validate_cache as validator
from validate_native import read_native as legacy_read_native

class CacheProbe(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.manifest=json.loads((ROOT/'data/audio/manifest.json').read_text())
        cls.assets={a['command']:a for a in cls.manifest['assets']}

    def test_plan_has_every_new_effect_before_churn_and_a_complete_music_wrap(self):
        actions=probe.schedule(self.manifest)
        wanted={0x17,0x21,0x22,0x23,0x27,0x2a,0x2e,0x34,0x36,0x37,0x38,
                0x3a,0x3b,0x3e,0x3f,0x46,0x4a,0x4c,0x4e,0x51,0x56,0x58}
        isolated=[a for a in actions if a['label'].startswith('isolated_') and a['commands']]
        self.assertEqual({a['commands'][0] for a in isolated},wanted)
        self.assertEqual(len(isolated),22)
        labels={a['label']:a for a in actions}
        self.assertEqual(labels['quiet_begin']['commands'],[])
        self.assertGreaterEqual(labels['quiet_end']['delay_ms'],2000)
        self.assertEqual(labels['pre_music_fx']['commands'],[0x1e])
        self.assertEqual(labels['overlap']['commands'],[0x19,0x1e,0x14,0x17])
        self.assertGreater(labels['music_wrap_observe']['delay_ms'],self.assets[15]['duration']*1000+4000)
        for i,a in enumerate(actions[:-1]):
            if a in isolated:
                duration=self.assets[a['commands'][0]]['duration']*1000
                self.assertGreaterEqual(actions[i+1]['delay_ms'],duration+400)

    def test_prepare_leaves_retail_unchanged_and_binds_all_copied_sources(self):
        before=probe.sha(ROOT/'src/main.c')
        with tempfile.TemporaryDirectory(prefix='cninja_r06_probe_prepare_') as temp:
            dest=Path(temp)/'source';fixture=probe.prepare(ROOT,dest)
            self.assertEqual(probe.sha(ROOT/'src/main.c'),before)
            self.assertNotEqual(probe.sha(dest/'src/main.c'),before)
            self.assertEqual(fixture['diagnostic_main_sha256'],probe.sha(dest/'src/main.c'))
            self.assertEqual(fixture['probe_symbol_bytes'],80+80*len(fixture['schedule']))
            self.assertEqual(fixture['prime_symbol_bytes'],8)
            self.assertIn('--require-fx-cache',fixture['required_launcher_args'])
            for name,digest in fixture['original_inputs'].items():self.assertEqual(probe.sha(ROOT/name),digest)
            with self.assertRaisesRegex(ValueError,'empty'):probe.prepare(ROOT,dest)

    def test_explicit_targets_preserve_order_and_only_schedule_requested_isolated_effects(self):
        try:
            actions=probe.schedule(self.manifest,effects=(0x1e,0x17))
        except TypeError:
            self.fail('The cache probe cannot yet exercise an explicit phase-effect selection')
        isolated=[a for a in actions if a['label'].startswith('isolated_') and a['commands']]
        self.assertEqual([a['commands'] for a in isolated],[[0x1e],[0x17]])
        labels={a['label']:a for a in actions}
        self.assertGreaterEqual(labels['isolated_17']['delay_ms'],self.assets[0x1e]['duration']*1000+400)
        self.assertGreaterEqual(labels['isolated_end']['delay_ms'],self.assets[0x17]['duration']*1000+400)
        self.assertIn('music_wrap_observe',labels)

    def test_invalid_duplicate_and_non_effect_targets_are_rejected(self):
        for effects in ((),(0x17,0x17),(0x0f,),(0x65,),(True,),(0x1e,256)):
            with self.assertRaises(ValueError,msg=effects):
                probe.schedule(self.manifest,effects=effects)

    def test_prepared_explicit_selection_is_bound_to_fixture_and_schedule(self):
        with tempfile.TemporaryDirectory() as tmp:
            fixture=probe.prepare(ROOT,Path(tmp)/'source',effects=(0x1e,0x17))
            self.assertEqual(fixture['effects'],[0x1e,0x17])
            self.assertEqual(fixture['profile'],'pcm_cache_targets_v1')
            self.assertEqual(fixture['schedule'],probe.schedule(self.manifest,effects=(0x1e,0x17)))

    def test_explicit_selection_exercises_current_largest_memory_boundary(self):
        actions=probe.schedule(self.manifest,effects=(0x1f,0x5a))
        labels={a['label']:a for a in actions}
        self.assertIn('churn_catalogue_boundary',labels)
        self.assertEqual(labels['churn_catalogue_boundary']['commands'],[0x4a,0x5a,0x1f])
        self.assertLess(actions.index(labels['churn_catalogue_boundary']),actions.index(labels['churn_c']))

    def sample_transport(self,effects=probe.NEW_FX):
        actions=probe.schedule(self.manifest,effects);rows=[];now=500;music=0
        for i,a in enumerate(actions):
            now+=a['delay_ms']+100
            before=music
            if 15 in a['commands']:music=15
            if 3 in a['commands'] or 1 in a['commands']:music=0
            fx=3 if a['label'] in ('overlap','churn_catalogue_boundary') else int(any(c>=0x12 for c in a['commands']))
            rows.append(dict(step=i,tick=i+1,before_ms=now,after_ms=now+20,
                command_count=len(a['commands']),command_word=probe.packed(a['commands']),before_music=before,
                after_music=music,after_fx=fx,underruns=0,failures=0,graph_reads=i+1,graph_sectors=i*2+2,
                cache_bytes=32776,cache_peak=100000,cache_hits=2*i,cache_misses=i,
                cache_evictions=i//2,cache_loads=i,cache_failures=0));now+=20
        cmds=[c for a in actions for c in a['commands']];counts=Counter(cmds);fnv=2166136261
        for c in cmds:fnv=((fnv^c)*16777619)&0xffffffff
        fixture=dict(profile='r06_pcm_cache' if effects==probe.NEW_FX else 'pcm_cache_targets_v1',
            effects=list(effects),binding='a'*64,diagnostic_main_sha256='b'*64,
            generator_sha256=probe.sha(probe.__file__),template_sha256=probe.sha(Path(probe.__file__).with_name('probe_cache_fixture.inc')),schedule=actions)
        state=dict(complete=True,binding='a'*64,diagnostic_main_sha256='b'*64,
            manifest_sha256=probe.sha(ROOT/'data/audio/manifest.json'),music_buffer=262144,
            disc_inputs={a['filename']:a['sha256'] for a in self.manifest['assets']},rows=rows,
            runtime=dict(status=4,error=0),prime_window=dict(before_ms=50,after_ms=400),
            sound=dict(enabled=1,ready=1,resident_bytes=0,error=0,load_failures=0,unknown=0,underruns_total=0,
                duplicate_batches=0,unsupported_controls=0,commands=len(cmds),music_starts=1,
                effects=sum(c>=0x12 for c in cmds),controls=2,command_hash=fnv,
                command_counts={'%02x'%c:n for c,n in sorted(counts.items())}),
            fx_cache=dict(magic=0x43465843,version=1,capacity_bytes=131072,current_bytes=32776,peak_bytes=100000,
                payload_bytes=32768,allocator_bytes=8,cached_assets=1,music_ring_primed=1,prime_failures=0,
                hits=20,misses=30,loads=30,evictions=29,failures=0),disc=dict(reads=200,io_errors=0,bad_requests=0))
        return state,fixture

    def test_transport_rejects_cache_loss_wrong_order_and_priming_commands(self):
        state,fixture=self.sample_transport()
        self.assertTrue(all(validator.transport(state,fixture,self.manifest,ROOT/'data/audio').values()))
        for field,value in [('failures',1),('prime_failures',1),('current_bytes',131064),('hits',0),('evictions',0)]:
            bad=copy.deepcopy(state);bad['fx_cache'][field]=value
            self.assertFalse(all(validator.transport(bad,fixture,self.manifest,ROOT/'data/audio').values()),field)
        bad=copy.deepcopy(state);bad['sound']['music_starts']=2
        self.assertFalse(validator.transport(bad,fixture,self.manifest,ROOT/'data/audio')['dispatch_counts'])
        bad=copy.deepcopy(state);bad['rows'][5]['command_word']^=1
        self.assertFalse(validator.transport(bad,fixture,self.manifest,ROOT/'data/audio')['ordered_rows'])

    def test_explicit_transport_rejects_changed_or_missing_selection(self):
        state,fixture=self.sample_transport(effects=(0x1f,0x5a))
        self.assertTrue(all(validator.transport(state,fixture,self.manifest,ROOT/'data/audio').values()))
        bad=copy.deepcopy(fixture);bad['effects'].reverse()
        result=validator.transport(state,bad,self.manifest,ROOT/'data/audio')
        self.assertFalse(result['fixture_schedule'])
        self.assertFalse(result['ordered_rows'])
        bad=copy.deepcopy(fixture);del bad['effects']
        self.assertFalse(validator.transport(state,bad,self.manifest,ROOT/'data/audio')['fixture_profile'])

    def test_explicit_payload_references_do_not_claim_missing_original_masters(self):
        coin=dict(self.assets[0x1e],source='tests/absent_original_master.wav')
        try:
            refs,meta=validator.fx_references(coin,ROOT/'data/audio',payload_only=True)
        except TypeError:
            self.fail('Missing explicitly scoped payload-only anchor reference')
        self.assertEqual(set(refs),{'decoded'})
        self.assertIsNone(meta['source_sha256'])
        with self.assertRaises(FileNotFoundError):validator.fx_references(coin,ROOT/'data/audio')
        music=dict(self.assets[15],source='tests/absent_original_master.wav')
        self.assertTrue(hasattr(validator,'music_pcm'),'Missing pinned music payload reference')
        refs,meta=validator.music_pcm(music,ROOT/'data/audio',payload_only=True)
        self.assertEqual(set(refs),{'decoded'})
        self.assertEqual(len(refs['decoded']),1328609)
        self.assertEqual(meta['references_verified'],['decoded'])
        self.assertIsNone(meta['source_pcm16le_sha256'])
        with self.assertRaises(FileNotFoundError):validator.music_pcm(music,ROOT/'data/audio')
        with tempfile.TemporaryDirectory() as tmp:
            assets=Path(tmp);(assets/'disc').mkdir()
            raw=bytearray((ROOT/'data/audio/disc'/music['filename']).read_bytes());raw[-1]^=1
            (assets/'disc'/music['filename']).write_bytes(raw)
            with self.assertRaisesRegex(ValueError,'payload hash'):
                validator.music_pcm(music,assets,payload_only=True)
        bad=dict(music,decoded_pcm16le_sha256='0'*64)
        with self.assertRaisesRegex(ValueError,'decoded hash'):
            validator.music_pcm(bad,ROOT/'data/audio',payload_only=True)

    def test_priming_silence_rejects_an_audible_sample_burst(self):
        silence=np.zeros(44100,np.float32)
        self.assertTrue(validator.quiet(silence,0,len(silence))['passed'])
        silence[22050:22150]=100
        self.assertFalse(validator.quiet(silence,0,len(silence))['passed'])

    def test_complete_long_effect_passes_and_truncated_tail_or_stretch_fail(self):
        asset=self.assets[0x4a];refs,meta=validator.fx_references(asset,ROOT/'data/audio')
        start=44100;native=np.zeros(start+len(refs['decoded'])+44100,np.float32)
        native[start:start+len(refs['decoded'])]=refs['decoded']
        self.assertTrue(validator.check_effect(native,asset,refs,meta,start)['passed'])
        cut=native.copy();cut[start+len(refs['decoded'])-4410:start+len(refs['decoded'])]=0
        self.assertFalse(validator.check_effect(cut,asset,refs,meta,start)['passed'])
        stretched=resample_poly(refs['decoded'],1002,1000)
        wrong=np.zeros(start+len(stretched)+44100,np.float32);wrong[start:start+len(stretched)]=stretched
        self.assertFalse(validator.check_effect(wrong,asset,refs,meta,start)['passed'])

    def test_32000_reference_uses_fixed_integer_scsp_pitch(self):
        rate,fields=validator.scsp_rate(32000)
        self.assertEqual(fields,{'octave':-1,'fns':462})
        # 22050 * (1024 + 462) / 1024, with no fitted clock correction.
        self.assertEqual(rate,31998.33984375)

    def test_windowed_location_matches_full_search_across_boundaries_and_peaks(self):
        rng=np.random.default_rng(0x263006)
        reference=rng.normal(size=173).astype(np.float32)
        native=rng.normal(scale=.01,size=20000).astype(np.float32)
        # Nearby peaks exercise SciPy's distance arbitration across chunk edges.
        for at,gain in ((701,2.),(1301,3.),(4352,4.),(9101,2.)):
            native[at:at+len(reference)]+=reference*gain
        def previous(lo,hi,earliest):
            n=len(reference);lo=max(0,int(lo));hi=min(len(native)-n,int(hi))
            series=native[lo:hi+n].astype(np.float64);target=reference.astype(np.float64);target-=target.mean()
            sums=np.r_[0,np.cumsum(series)];squares=np.r_[0,np.cumsum(series*series)]
            energy=squares[n:]-squares[:-n]-(sums[n:]-sums[:-n])**2/n
            scores=correlate(series,target,mode='valid',method='fft')/np.sqrt(np.maximum(energy,1)*float(target@target))
            index=int(np.argmax(scores))
            if earliest:
                peaks,_=find_peaks(scores,height=validator.LIMITS['decoded'],distance=validator.RATE//10)
                if len(peaks):index=int(peaks[0])
            return lo+index,float(scores[index])
        for lo,hi in ((0,len(native)),(250,8000),(702,1300),(9101,9101)):
            for earliest in (False,True):
                expected=previous(lo,hi,earliest)
                for chunk in (37,173,601,4352,100000):
                    actual=validator.locate_fx(native,reference,lo,hi,earliest=earliest,chunk_samples=chunk)
                    self.assertEqual(actual[0],expected[0],(lo,hi,earliest,chunk))
                    self.assertAlmostEqual(actual[1],expected[1],places=11)

    def test_windowed_fir_preserves_samples_across_chunk_and_file_edges(self):
        rng=np.random.default_rng(0x44100)
        stereo=rng.integers(-32768,32768,size=(105337,2),dtype=np.int16)
        for at in (0,126,127,128,10006,10007,44100,len(stereo)-1):stereo[at]=(-32768,32767)
        with tempfile.TemporaryDirectory(prefix='cninja_r06_fir_') as temporary:
            path=Path(temporary)/'native.wav'
            with wave.open(str(path),'wb') as writer:
                writer.setparams((2,2,44100,0,'NONE','not compressed'));writer.writeframes(stereo.astype('<i2').tobytes())
            expected=legacy_read_native(path)
            for chunk in (127,10007,44100):
                actual=validator.read_native(path,chunk_frames=chunk)
                self.assertEqual(actual.shape,expected.shape)
                np.testing.assert_allclose(actual,expected,rtol=0,atol=.02)

if __name__=='__main__':unittest.main()
