"""A diagnostic waveform verdict must belong to one finalized launch."""
import json
from pathlib import Path
import sys
import tempfile
import unittest

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools/audio'))
import validate_native as validator
from probe_native import sha
from run_mednafen import disc_identity


class SameRun(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        root=Path(self.tmp.name)
        self.run=root/'native_run'
        (self.run/'native').mkdir(parents=True)
        (self.run/'checkpoints').mkdir()
        self.wav=self.run/'native/output.wav'
        self.wav.write_bytes(b'finalized recording')
        self.checkpoint=self.run/'checkpoints/000.mc0'
        self.checkpoint.write_bytes(b'final state')
        build=root/'build';build.mkdir()
        cue=build/'game.cue';cue.write_text('FILE "game.bin" BINARY\n')
        binary=build/'game.bin';binary.write_bytes(b'launched binary')
        self.elf=build/'game.elf';self.elf.write_bytes(b'launched elf')
        ids=disc_identity(cue,self.elf)
        plan=dict(ids,audio_recording=str(self.wav),build_receipt_identity_verified=True)
        self.state=dict(elf_sha256=sha(self.elf),state_sha256=sha(self.checkpoint),disc_inputs={'M04.WAV':'cue hash'},
                        manifest_sha256='manifest hash',diagnostic_main_sha256='main hash')
        self.report={'exit_code':0,'observations':1,'disc_inputs_unchanged':True,'acceptance':{'passed':True},
                     'latest':{'file':str(self.checkpoint),'state_sha256':sha(self.checkpoint),'native_state_retained':True}}
        (self.run/'plan.json').write_text(json.dumps(plan))
        (self.run/'report.json').write_text(json.dumps(self.report))
        receipt={'status':'compiled_and_disc_verified','disc_inputs_sha256':self.state['disc_inputs'],
                 'application_inputs_sha256':{'data/audio/manifest.json':'manifest hash','src/main.c':'main hash'},
                 'artifacts':{p.name:{'sha256':sha(p)} for p in (cue,binary,self.elf)}}
        (build/'build_receipt.json').write_text(json.dumps(receipt))

    def check(self,wav=None):
        self.assertTrue(hasattr(validator,'bind_run'),'Full validation requires a same-run identity check')
        return validator.bind_run(self.run,wav or self.wav,self.state)

    def test_same_run_passes(self):
        self.assertEqual(self.check()['wav_sha256'],sha(self.wav))

    def test_different_run_recording_rejected_even_if_identical_bytes(self):
        other=self.run.parent/'other.wav';other.write_bytes(self.wav.read_bytes())
        with self.assertRaisesRegex(ValueError,'WAV'):self.check(other)

    def test_replaced_checkpoint_rejected(self):
        self.checkpoint.write_bytes(b'other valid state')
        with self.assertRaisesRegex(ValueError,'checkpoint'):self.check()

    def test_replaced_elf_rejected(self):
        self.elf.write_bytes(b'other valid ELF')
        with self.assertRaisesRegex(ValueError,'ELF'):self.check()

    def test_different_inspected_elf_rejected(self):
        self.state['elf_sha256']='other ELF'
        with self.assertRaisesRegex(ValueError,'ELF'):self.check()

    def test_failed_run_rejected(self):
        self.report['exit_code']=1
        (self.run/'report.json').write_text(json.dumps(self.report))
        with self.assertRaisesRegex(ValueError,'clean'):self.check()
