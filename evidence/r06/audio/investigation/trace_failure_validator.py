#!/usr/bin/env python3
"""Read-only logging wrapper; run serially after other native/analysis work stops."""
import argparse
import pathlib
import resource
import sys
import types
ROOT=pathlib.Path(__file__).resolve().parents[4]
sys.path.insert(0,str(ROOT/'tools/audio'))
import validate_failure as validator
import validate_cache as cache

def wrap(module,name):
    original=getattr(module,name)
    def traced(*args,**kwargs):
        summaries=[('array:'+str(value.shape)) if hasattr(value,'shape') else str(value)[:100] for value in args[:2]]
        print('ENTER',module.__name__,name,summaries,'maxRSS_KiB',resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,flush=True)
        result=original(*args,**kwargs)
        print('LEAVE',module.__name__,name,'maxRSS_KiB',resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,flush=True)
        return result
    setattr(module,name,traced)

for function in ('analyze','bind_run','read_native','master','convert','decode_blocks','render','locate','fx_references','locate_fx','score','quiet'):
    wrap(validator,function)
for function in ('band','master','render'):
    wrap(cache,function)
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--base',type=pathlib.Path,default=pathlib.Path('/tmp/cninja_r06_native_20261129/audio_failure_final'))
parser.add_argument('--output',type=pathlib.Path,default=pathlib.Path('/tmp/cninja_r06_audio_tests/failure_trace_waveform.json'))
a=parser.parse_args()
args=types.SimpleNamespace(run=a.base/'native_run',state_json=a.base/'state.json',fixture=a.base/'source/fixture.json',
    assets=ROOT/'data/audio',wav=a.base/'native_run/native/output.wav',output=a.output)
raise SystemExit(0 if validator.analyze(args) else 1)
