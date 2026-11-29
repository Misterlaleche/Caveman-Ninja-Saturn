#!/usr/bin/env python3
"""Export selected phases from an already completed fresh ROM-only Ghidra run."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import time

p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--analysis-output',type=Path,required=True)
p.add_argument('--ghidra-dir',type=Path,required=True)
p.add_argument('--jdk-dir',type=Path,required=True)
args=p.parse_args()
out=Path(__file__).resolve().parent
repo=out.parents[2]
base=args.analysis_output.resolve()
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
manifest=json.loads((base/'manifest.json').read_text())
assert manifest['exit_status']==0 and manifest['analysis_reported_success'] and manifest['export_completed']
assert manifest['rom_unchanged_after_run']
assert manifest['superset_analysis_acknowledged'] is True
assert manifest['language_binding']['exact_mc68000'] is False
env=os.environ.copy()
env['JAVA_HOME']=str(args.jdk_dir.resolve())
env['PATH']=str(args.jdk_dir.resolve()/'bin')+os.pathsep+env.get('PATH','')
env['JAVA_TOOL_OPTIONS']=manifest['environment_overrides']['JAVA_TOOL_OPTIONS']
cmd=[str(args.ghidra_dir.resolve()/'support/analyzeHeadless'),str(base/'projects'),'cninja_world4','-process','maincpu.bin',
     '-readOnly','-noanalysis','-scriptPath',str(out)+';'+str(repo/'tools/stages'),
     '-postScript','ExportStageListing.java',str(base/'phase_full'),
     '-postScript','ExportR06PhaseEvidence.java',str(out),
     '-postScript','ExportR06DirectedEvidence.java',str(out/'directed'),
     '-log',str(base/'phase_analysis.log'),'-scriptlog',str(base/'phase_script.log')]
started=time.monotonic()
with (out/'phase_export.log').open('w') as log:
    result=subprocess.run(cmd,stdout=log,stderr=subprocess.STDOUT,env=env,timeout=120)
console=(out/'phase_export.log').read_text()
shutil.copy2(base/'manifest.json',out/'fresh_analysis_manifest.json')
shutil.copy2(base/'console.log',out/'fresh_analysis.log')
shutil.copy2(base/'decompilation.tsv',out/'fresh_analysis_decompilation.tsv')
probe_out=out/'processor_probe';probe_out.mkdir(exist_ok=True)
for f in (base/'processor_probe').iterdir():
    if f.is_file() and f.suffix in ('.json','.tsv','.c','.java','.log'):
        shutil.copy2(f,probe_out/f.name)
rom=repo/'data/regions/maincpu.bin'
report={'command':cmd,'read_only':True,'reanalysis':False,'elapsed_seconds':round(time.monotonic()-started,3),
        'returncode':result.returncode,'export_complete':'R06_PHASE_EXPORT_COMPLETE' in console,
        'full_listing':str(base/'phase_full/original_rom.asm'),
        'rom_sha256_before':manifest['rom_sha256'],'rom_sha256_after':sha(rom),
        'fresh_analysis_manifest_sha256':sha(out/'fresh_analysis_manifest.json'),
        'superset_analysis_acknowledged':True,
        'language_binding':manifest['language_binding'],
        'processor_compatibility':manifest['processor_compatibility'],
        'scripts_sha256':{n:sha(out/n) for n in ('ExportR06PhaseEvidence.java','ExportR06DirectedEvidence.java','export_phase_evidence.py')},
        'output_sha256':{f.name:sha(f) for f in sorted(out.iterdir()) if f.is_file() and f.suffix in ('.asm','.hex','.tsv','.c')},
        'caveats':['The installed Ghidra profile is a 68040 superset; its 66ff decoding differs from MC68000.',
                   'Function boundaries, prototypes and disassembly are inferred by Ghidra.',
                   'ROM only: no board RAM or MMIO mapping. Gaps may be data or code not recovered by vector-seeded analysis.',
                   'Pseudocode is not the original source; exact instruction bytes and observed execution must arbitrate.']}
report['full_listing_sha256']=sha(Path(report['full_listing'])) if Path(report['full_listing']).exists() else None
(out/'phase_export_manifest.json').write_text(json.dumps(report,indent=2)+'\n')
directed=out/'directed'
directed_report={'command':cmd,'environment_overrides':manifest['environment_overrides'],
                 'read_only_analysis_changes_discarded':True,'superset_analysis_acknowledged':True,
                 'analysis_scope':manifest['analysis_scope'],'rom_sha256':sha(rom),
                 'returncode':result.returncode,'export_complete':'R06_DIRECTED_EXPORT_COMPLETE' in console,
                 'script_sha256':sha(out/'ExportR06DirectedEvidence.java'),
                 'outputs_sha256':{p.name:sha(p) for p in sorted(directed.iterdir()) if p.is_file() and p.suffix in ('.tsv','.asm','.c')},
                 'language_binding':manifest['language_binding'],'processor_compatibility':manifest['processor_compatibility']}
(directed/'manifest.json').write_text(json.dumps(directed_report,indent=2)+'\n')
shutil.copy2(out/'phase_export.log',directed/'export.log')
print(json.dumps({k:report[k] for k in ('returncode','export_complete','elapsed_seconds','rom_sha256_after','full_listing')},indent=2))
if result.returncode or not report['export_complete'] or not directed_report['export_complete'] or report['rom_sha256_after']!=report['rom_sha256_before']:
    raise SystemExit(1)
