import pathlib,resource,sys,types
root=pathlib.Path('/workspace/scratch/14c9b4f74bac/cninja_r05')
sys.path.insert(0,str(root/'tools/audio'))
import validate_cache as v
import validate_native as n

def wrap(module,name):
 original=getattr(module,name)
 def traced(*args,**kwargs):
  summaries=[f'array:{getattr(a,"shape",None)}' if hasattr(a,'shape') else str(a)[:100] for a in args[:2]]
  print('ENTER',module.__name__,name,summaries,'maxRSS',resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,flush=True)
  result=original(*args,**kwargs)
  print('LEAVE',module.__name__,name,'maxRSS',resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,flush=True)
  return result
 setattr(module,name,traced)
for name in ('read_native','locate_fx','locate','master','render','fx_references','analyze'):wrap(v,name)
wrap(n,'band');wrap(v,'band')
base=pathlib.Path('/tmp/cninja_r06_native_20261129/audio_probe_fixed')
args=types.SimpleNamespace(run=base/'native_run',state_json=base/'state.json',fixture=base/'source/fixture.json',assets=root/'data/audio',wav=base/'native_run/native/output.wav',output=pathlib.Path('/tmp/cninja_r06_audio_tests/trace_waveform.json'))
raise SystemExit(0 if v.analyze(args) else 1)
