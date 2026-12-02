#!/usr/bin/env python3
"""Private application-driven CCR comparison; no SDK or emulator memory edits."""
import difflib
import hashlib
import importlib.util
import json
from pathlib import Path
import sys

BASE = Path(__file__).resolve().parent
WORK = BASE.parent.parent
SOURCE = WORK / 'caveman-r14'
mode = int(sys.argv[1])
if mode not in (1, 5):
    raise SystemExit('Only mixed-cache control 1 and data-replacement-disabled 5')
out = BASE / ('mixed' if mode == 1 else 'instructions')
spec = importlib.util.spec_from_file_location('cache_benchmark', SOURCE / 'tools/benchmark/fixed_input.py')
benchmark = importlib.util.module_from_spec(spec)
spec.loader.exec_module(benchmark)
original_prepare = benchmark.prepare


def prepare(*args, **kwargs):
    tree = original_prepare(*args, **kwargs)
    path = tree / 'src/main.c'
    original = path.read_text()
    helper = '''
/* DIAGNOSTIC ONLY. Same text/layout on both sides; only this mode word differs.
   SH7604 manual section 8.2: CE=1, OD=4. Cache-through execution while purging.
   All guest clocks, program bytes and inputs remain unchanged. */
volatile unsigned int cn_cache_experiment_mode = @MODE@u;
static __attribute__((noinline, noclone)) void cn_cache_apply(unsigned int value)
{
    JO_SH2_CCR = 0;
    JO_SH2_CCR = 0x10;
    JO_SH2_CCR = (unsigned char)value;
}
'''.replace('@MODE@', str(mode))
    anchor = 'void jo_main(void)\n'
    start = '    start_ms = previous_ms = jo_get_ticks();'
    if original.count(anchor) != 1 or original.count(start) != 1:
        raise ValueError('Main anchors changed')
    modified = original.replace(anchor, helper + '\n' + anchor)
    modified = modified.replace(start,
        '    ((void (*)(unsigned int))((uintptr_t)cn_cache_apply | 0x20000000u))(cn_cache_experiment_mode);\n' + start)
    path.write_text(modified)
    (out / 'cache_main.diff').write_text(''.join(difflib.unified_diff(
        original.splitlines(True), modified.splitlines(True), fromfile='timing/main.c', tofile='cache/main.c')))
    provenance = json.loads((out / 'diagnostic_provenance.json').read_text())
    provenance.update(generated_main_sha256=hashlib.sha256(modified.encode()).hexdigest(),
                      diagnostic_cache_mode=mode, cache_configuration_by_application=True,
                      cache_wrapper_sha256=hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
                      manual='https://antime.kapsi.fi/sega/files/sh7604.pdf#page=230',
                      source_and_SDK_unchanged=True)
    (out / 'diagnostic_provenance.json').write_text(json.dumps(provenance, indent=2) + '\n')
    return tree


benchmark.prepare = prepare
sys.argv = [str(SOURCE / 'tools/benchmark/fixed_input.py'),
    '--source', str(SOURCE), '--output', str(out),
    '--sdk', str(WORK / 'host_tools/sdk/joengine-2026.3'),
    '--sdk-zip', '/workspace/scratch/2f839389de56/project_sources/02-joengine-2026.3.zip',
    '--iso-tool', str(WORK / 'host_tools/genisoimage/usr/bin/genisoimage'),
    '--runtime', str(WORK / 'host_tools/mednafen_appimage/AppDir'),
    '--bios', str(WORK / 'project_sources/02-mpr-17933-1-.bin'),
    '--host-events', str(WORK / 'host_tools/r13a_perf_trace/independent-play-v1/events.csv'),
    '--stream-assets', str(WORK / 'recovered/r13-inputs/GRAPH.BIN'),
    '--audio-dir', str(WORK / 'recovered/r13-inputs/audio'),
    '--record-audio', '--seconds', '360', '--fast-forward', '8',
    '--checkpoints', '300,360,600,1200', '--build-arg=--native-blocks',
    '--build-arg=--native-routines', '--build-arg=--slice-exec',
    '--build-arg=--jobs=2', '--build-arg=--revision=R14']
raise SystemExit(benchmark.main())
