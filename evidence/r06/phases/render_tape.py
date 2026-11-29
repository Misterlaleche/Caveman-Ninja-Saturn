"""Replay a fixed ordinary controller tape on the actual current renderer/cache."""
import argparse, hashlib, json, subprocess as sp, sys, tempfile
from pathlib import Path
root=Path(__file__).resolve().parents[3]
p=argparse.ArgumentParser();p.add_argument('--tape',type=Path,required=True);p.add_argument('--out',type=Path,required=True);p.add_argument('--snapshot-ticks',default='15800,23000');a=p.parse_args()
a.tape=a.tape.resolve();a.out=a.out.resolve();a.out.mkdir(parents=True,exist_ok=True)
sys.path.insert(0,str(root/'tests'))
from test_graphics_video import write_headers
s=(root/'tools/graphics/replay.c').read_text().replace('#include "../../tests/graphics_video_harness.c"','#include "'+str(root/'tests/graphics_video_harness.c')+'"')
begin=s.index('        if (play) {');end=s.index('        board_step(pad, system);',begin)
s=s[:begin]+'''        unsigned char bytes[4];
        if(fread(bytes,1,4,tape)!=4)return 2;
        pad=(u16)(bytes[0]<<8|bytes[1]);system=(u16)(bytes[2]<<8|bytes[3]);
'''+s[end:]
s=s.replace('    clock_t started = clock();','    FILE *tape=fopen('+json.dumps(str(a.tape))+',"rb");if(!tape)return 2;\n    clock_t started = clock();')
extra=''
for t in a.snapshot_ticks.split(','):
 if t: extra+='        if(board.ticks=='+str(int(t))+')save_snapshot('+json.dumps(str(a.out/('tick'+str(int(t)))))+');\n'
s=s.replace('        unsigned int before = assets_stream_stats()->page_reads;',extra+'        unsigned int before = assets_stream_stats()->page_reads;')
s=s.replace('        if (scene != previous_scene','''        for(unsigned j=0;j<board.sound_count;j++)fprintf(stderr,"sound,%u,%u,%02x\\n",board.ticks,scene,board.sounds[j]);
        if (scene != previous_scene''')
s=s.replace('    save_snapshot(argv[7]);','''    fprintf(stderr,"native_counts");
    for(unsigned i=0;i<CN_NATIVE_BLOCK_COUNT;i++)fprintf(stderr,",%u",board_native_iterations[i]);
    fputc('\\n',stderr);
    save_snapshot(argv[7]);''')
with tempfile.TemporaryDirectory(prefix='cn_r06_renderer_') as temp:
 t=Path(temp);write_headers(t/'stub');(t/'renderer.c').write_text(s);src=root/'src';exe=t/'renderer'
 sp.run(['cc','-O2','-std=c11','-Wall','-Wextra','-Werror','-DCN_NATIVE_BLOCKS=1','-DCN_SLICE_EXEC=1','-DCN_FAST_POLLS=1','-I'+str(t/'stub'),'-I'+str(src),str(t/'renderer.c'),str(src/'assets.c'),str(src/'board.c'),*map(str,sorted((src/'core/src/m68k').glob('*.c'))),'-o',str(exe)],check=True)
 with (a.out/'sound_events.csv').open('w') as events:
  r=sp.run([str(exe),str(root/'data/regions/maincpu.bin'),str(root/'data/graphics/GRAPH.BIN'),str(a.tape.stat().st_size//4),'2','play',str(a.out/'transitions.csv'),str(a.out/'renderer.json')],stderr=events)
 report=json.loads((a.out/'renderer.json').read_text());report['exit_status']=r.returncode;report['tape_sha256']=hashlib.sha256(a.tape.read_bytes()).hexdigest();report['rom_sha256']=hashlib.sha256((root/'data/regions/maincpu.bin').read_bytes()).hexdigest();report['scenario']='Fixed input-only tape from reset; no scene/state injection'
 compiled=[root/'src/board.c',root/'src/board.h',root/'src/assets.c',root/'src/video.c',root/'tools/graphics/replay.c',root/'tests/graphics_video_harness.c',*sorted((root/'src').glob('native_*.inc')),*sorted((root/'src/core/src/m68k').glob('*')),*sorted((root/'src/core/include').glob('*'))]
 report['source_sha256']={str(p.relative_to(root)):hashlib.sha256(p.read_bytes()).hexdigest() for p in compiled if p.is_file()}
 report['native_iterations']=[int(x) for row in (a.out/'sound_events.csv').read_text().splitlines() if row.startswith('native_counts,') for x in row.split(',')[1:]]
 (a.out/'renderer.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
 sys.exit(r.returncode)
