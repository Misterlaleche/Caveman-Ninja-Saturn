"""Independent generic R05 / observed generic / current-native full-state oracle."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess as sp
import tempfile

here = Path(__file__).resolve().parent
root = here.parents[2]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--baseline', type=Path, required=True)
parser.add_argument('--tape', type=Path, required=True)
parser.add_argument('--out', type=Path, required=True)
args = parser.parse_args()
args.out = args.out.resolve()
args.out.mkdir(parents=True, exist_ok=True)
args.tape = args.tape.resolve()
rom = root / 'data/regions/maincpu.bin'
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
report = {
    'scope': 'Every completed tick from reset with fixed pad/system words; no saved-state or selector setup',
    'rom_sha256': sha(rom), 'tape_sha256': sha(args.tape),
    'ticks': args.tape.stat().st_size // 4,
    'serialization': 'Native host ABI CPU prefix through cycles_remaining with nonsemantic jmp_buf zeroed, complete Board, complete BoardDevices',
    'sources': {}, 'streams': {},
    'verifier_sha256': {p.name: sha(p) for p in [here / 'fixed_replay.c', here / 'snapshot.inc', Path(__file__)]},
}
assert report['rom_sha256'] == 'b5653f72c96fab80e44f6b2c12eb93bed63b9a1386c32a4f7d732fbbaac578a1'
assert args.tape.stat().st_size % 4 == 0
with tempfile.TemporaryDirectory(prefix='cn_r06_oracle_') as work:
    work = Path(work)
    for source_label, tree in [('baseline', args.baseline), ('current', root)]:
        src = work / source_label / 'src'
        shutil.copytree(tree / 'src', src)
        report['sources'][source_label] = {str(p.relative_to(src)): sha(p) for p in sorted(src.rglob('*')) if p.is_file()}
    for label, source_label, observed in [('r05_generic', 'baseline', False), ('r05_observed', 'baseline', True), ('current_native', 'current', False)]:
        src = work / source_label / 'src'
        exe = work / label
        flags = ['-O2', '-std=c11', '-Wall', '-Wextra', '-Werror']
        if source_label == 'current':
            flags += ['-DCN_NATIVE_BLOCKS=1', '-DCN_SLICE_EXEC=1', '-DCN_FAST_POLLS=1']
        sp.run(['cc', *flags, '-I' + str(src), str(here / 'fixed_replay.c'), str(src / 'board.c'), *map(str, sorted((src / 'core/src/m68k').glob('*.c'))), '-o', str(exe)], check=True)
        with (args.out / (label + '.log')).open('w') as log:
            p = sp.Popen([str(exe), str(rom), str(args.tape), str(report['ticks']), str(int(observed)), str(args.out / label)], stdout=sp.PIPE, stderr=log)
            h = hashlib.sha256()
            n = 0
            for block in iter(lambda: p.stdout.read(1 << 20), b''):
                n += len(block)
                h.update(block)
            assert p.wait() == 0
        report['streams'][label] = {'bytes': n, 'sha256': h.hexdigest()}
        print(label, report['streams'][label], flush=True)
        assert report['streams'][label] == report['streams']['r05_generic']
    report['equal'] = True
    (args.out / 'verified.json').write_text(json.dumps(report, indent=2) + '\n')
