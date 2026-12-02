#!/usr/bin/env python3
"""Compare two renderers after every original tick; fake hardware, no timing claim."""
import argparse
import ctypes
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

WRAPPER = r'''
#include "HARNESS"
int parity_init(unsigned char *rom, const unsigned char *graph, unsigned int bytes)
{
    test_source = graph; test_source_bytes = bytes;
    board_reset(rom, CN_DEFAULT_DIP);
    return assets_stream_init(bytes, test_read, 0) && video_init();
}
void parity_step(unsigned int frame, unsigned short pad, unsigned short system)
{
    board_step(pad, system);
    test_tag = frame; video_draw();
    if (frame >= 2) {
        test_tag = frame - 2; test_changed = 1; video_blank();
    }
}
const void *parity_area(unsigned int area, unsigned int *bytes)
{
    static BoardDevices devices;
    switch (area) {
    case 0: *bytes = sizeof(test_vdp1); return test_vdp1;
    case 1: *bytes = sizeof(test_vdp2); return test_vdp2;
    case 2: *bytes = sizeof(test_cram); return test_cram;
    case 3: *bytes = sizeof(test_registers); return test_registers;
    case 4: *bytes = emit.used * sizeof(test_commands[0]); return test_commands;
    case 5: *bytes = emit.used * sizeof(test_keys[0]); return test_keys;
    case 6: *bytes = sizeof(board); return &board;
    case 7: *bytes = sizeof(CnAssetStreamStats); return (const void *)assets_stream_stats();
    case 8: *bytes = sizeof(board_map_generations); return &board_map_generations;
    case 9: *bytes = sizeof(board_palette_generations); return &board_palette_generations;
    case 10: board_get_devices(&devices); *bytes = sizeof(devices); return &devices;
    default: *bytes = 0; return 0;
    }
}
void parity_work(unsigned int output[4])
{
    output[0] = assets_stats()->requests;
    output[1] = video_work_stats()->map_cells_scanned;
    output[2] = video_work_stats()->map_cells_written;
    output[3] = video_stats()->frames_built;
}
unsigned int parity_error(void)
{
    const CnVideoStats *v = video_stats();
    const volatile CnAssetStreamStats *s = assets_stream_stats();
    return v->command_drops | v->missing_resources | v->unsupported_seen | v->stale_views |
           s->capacity_failures | s->read_failures | s->lifetime_errors | test_memory_errors;
}
'''


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--baseline', required=True, type=Path)
    parser.add_argument('--candidate', required=True, type=Path)
    parser.add_argument('--program', required=True, type=Path)
    parser.add_argument('--graph', required=True, type=Path)
    parser.add_argument('--out', required=True, type=Path)
    parser.add_argument('--ticks', type=int, default=1200)
    parser.add_argument('--independent-boards', action='store_true',
                        help='Execute each variant with its own board/core and compare device/generation state too')
    args = parser.parse_args()
    if sys.flags.optimize:
        parser.error('Optimized Python is not supported for renderer evidence; use normal Python')
    baseline, candidate, out = args.baseline.resolve(), args.candidate.resolve(), args.out.resolve()
    if not 1 <= args.ticks <= 1500:
        parser.error('This fixed play-v1 comparison supports 1..1500 ticks')
    out.mkdir(parents=True, exist_ok=False)
    sys.path.insert(0, str(baseline / 'tests'))
    from test_graphics_video import write_headers
    write_headers(out / 'stub')
    commands, libraries = [], []
    inputs = [base / name for base in (baseline, candidate) for name in
              ('src/video.c', 'src/video.h', 'src/assets.c', 'src/assets.h',
               'tests/graphics_video_harness.c')]
    inputs += [p for p in (baseline / 'src').rglob('*') if p.suffix in ('.c', '.h', '.inc')]
    if args.independent_boards:
        inputs += [p for p in (candidate / 'src').rglob('*') if p.suffix in ('.c', '.h', '.inc')]
    inputs += [candidate / name for name in ('src/assets.h', 'src/board.h', 'src/core/include/m68k.h')]
    inputs += [baseline / 'tests/test_graphics_video.py', baseline / 'tests/test_graphics_stream.py',
               args.program, args.graph, Path(__file__)]
    inputs = [p for p in inputs if p.is_file()]
    before = {str(p): sha(p) for p in inputs}
    for name, renderer in [('baseline', baseline), ('candidate', candidate)]:
        engine = renderer if args.independent_boards else baseline
        source = out / (name + '.c')
        source.write_text(WRAPPER.replace('HARNESS', str(renderer / 'tests/graphics_video_harness.c')))
        target = out / (name + '.so')
        command = ['cc', '-O2', '-std=c11', '-Wall', '-Wextra', '-Werror', '-shared', '-fPIC',
                   '-DCN_NATIVE_BLOCKS=1', '-DCN_FAST_POLLS=1', '-DCN_SLICE_EXEC=1', '-DCN_NATIVE_ROUTINES=1',
                   '-I', str(out / 'stub'), '-I', str(engine / 'src'), str(source),
                   str(renderer / 'src/assets.c'), str(engine / 'src/board.c'),
                   *map(str, sorted((engine / 'src/core/src/m68k').glob('*.c'))), '-o', str(target)]
        built = subprocess.run(command, capture_output=True, text=True)
        (out / (name + '_compile.log')).write_text(built.stdout + built.stderr)
        if built.returncode:
            raise RuntimeError(built.stderr)
        commands.append(command)
        library = ctypes.CDLL(str(target), mode=os.RTLD_LOCAL | getattr(os, 'RTLD_DEEPBIND', 0))
        library.parity_init.argtypes = (ctypes.c_void_p, ctypes.c_void_p, ctypes.c_uint)
        library.parity_init.restype = ctypes.c_int
        library.parity_step.argtypes = (ctypes.c_uint, ctypes.c_ushort, ctypes.c_ushort)
        library.parity_area.argtypes = (ctypes.c_uint, ctypes.POINTER(ctypes.c_uint))
        library.parity_area.restype = ctypes.c_void_p
        library.parity_work.argtypes = (ctypes.POINTER(ctypes.c_uint),)
        library.parity_error.restype = ctypes.c_uint
        libraries.append(library)
    rom = ctypes.create_string_buffer(args.program.read_bytes())
    graph_bytes = args.graph.read_bytes()
    graph = ctypes.create_string_buffer(graph_bytes)
    for library in libraries:
        if not library.parity_init(rom, graph, len(graph_bytes)):
            raise RuntimeError('Renderer initialization failed')
    areas = ['vdp1_vram', 'vdp2_vram', 'cram', 'registers', 'commands', 'keys', 'board', 'stream_state']
    if args.independent_boards:
        areas += ['map_generations', 'palette_generations', 'devices']
    hashers = {name: hashlib.sha256() for name in areas}
    bytes_compared = 0
    for frame in range(args.ticks):
        pad, system = 0xffff, 0xfff7
        if 300 <= frame < 305: system &= ~1
        if 360 <= frame < 365: pad &= ~128
        if 480 <= frame < 1500:
            pad &= ~8
            if frame % 20 < 10: pad &= ~16
            if 80 <= frame % 120 < 90: pad &= ~32
        for library in libraries:
            library.parity_step(frame, pad, system)
            error = library.parity_error()
            if error:
                raise RuntimeError(('Renderer error', frame, error))
        for area, name in enumerate(areas):
            records = []
            for library in libraries:
                count = ctypes.c_uint()
                pointer = library.parity_area(area, ctypes.byref(count))
                records.append(ctypes.string_at(pointer, count.value))
            if records[0] != records[1]:
                mismatch = next((i for i, (a, b) in enumerate(zip(*records)) if a != b), None)
                raise AssertionError((frame + 1, name, mismatch, list(map(len, records))))
            hashers[name].update(len(records[0]).to_bytes(4, 'little'))
            hashers[name].update(records[0])
            bytes_compared += len(records[0])
    if before != {str(p): sha(p) for p in inputs}:
        raise RuntimeError('Inputs changed during comparison')
    work = {}
    for name, library in zip(('baseline', 'candidate'), libraries):
        counters = (ctypes.c_uint * 4)()
        library.parity_work(counters)
        work[name] = dict(zip(('asset_requests', 'map_cells_scanned', 'map_cells_written', 'frames_built'), counters))
        if work[name]['frames_built'] != args.ticks:
            raise RuntimeError((name, 'Incomplete renderer activity', work[name], args.ticks))
    cpu_scope = ('Each variant executes its own board/core; device and map/palette generations also match. '
                 if args.independent_boards else 'Both variants use the immutable baseline CPU. ')
    report = {'passed': True, 'scope': 'Original play-v1 with two-frame display lag. ' + cpu_scope +
              'Each variant uses its own renderer/assets/harness. Host fake hardware, not Saturn timing.',
              'independent_boards': args.independent_boards,
              'ticks': args.ticks, 'display_lag': 2, 'bytes_compared': bytes_compared,
              'area_stream_sha256': {name: hasher.hexdigest() for name, hasher in hashers.items()},
              'inputs_sha256': before, 'compile_commands': commands, 'work': work}
    (out / 'report.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps({key: report[key] for key in ('passed', 'ticks', 'display_lag', 'bytes_compared', 'work')}, indent=2))


if __name__ == '__main__':
    main()
