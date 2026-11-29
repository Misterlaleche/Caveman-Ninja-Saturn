from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import re
import subprocess

parent=Path(__file__).parent
root=parent.parent
receipt=json.loads((root/'bench-r07-scan/build/build_receipt.json').read_text())
original=(parent/'m68k_baseline.c').read_text()
needle='check_exceptions && check_interrupts(cpu)'
assert original.count(needle)==2
zero=original.replace(needle,'check_exceptions && cpu->irq_level != 0 && check_interrupts(cpu)')
prepare=re.compile(r'    if \(cpu->stopped\) \{\n        if \(check_exceptions.*?\n    \}\n\n    if \(check_exceptions.*?\n    \}', re.S)
new_prepare='''    if (check_exceptions && cpu->irq_level != 0 && check_interrupts(cpu)) {
        cpu->cycles_remaining -= 44;
        return false;
    }

    if (cpu->stopped) {
        cpu->cycles_remaining -= 4;
        return false;
    }'''
zero_common,n=prepare.subn(new_prepare,original,count=1)
assert n==1
beg=original.index('static bool check_interrupts(M68kCpu* cpu)')
end=original.index('/* 68000 base cycle',beg)
block=original[beg:end]
service=block.split('        int serviced_level = cpu->irq_level;\n',1)[1].split('\n        return true;',1)[0]
service='\n'.join(line[4:] for line in service.splitlines())
masked='''static __attribute__((noinline)) void service_interrupt(M68kCpu* cpu, int serviced_level) {
'''+service+'''
}

M68K_STEP_INLINE bool check_interrupts(M68kCpu* cpu) {
    int level = cpu->irq_level;
    if (level == 0) return false;

    /* Levels 1-6 are level-sensitive against the SR mask.  Level 7 is
     * edge-sensitive: only a latched transition to 7 is serviced. */
    if (level == 7 ? !cpu->nmi_pending : level <= ((cpu->sr >> 8) & 7)) {
        return false;
    }

    service_interrupt(cpu, level);
    return true;
}

'''
masked=original[:beg]+masked+original[end:]
variants={'baseline':original,'zero':zero,'zero_common':zero_common,'masked':masked}
def compile_variant(item):
    name, source=item
    out=parent/name
    out.mkdir(exist_ok=True)
    cc=next(cmd for cmd in receipt['commands'] if any(x.endswith('/m68k.c') for x in cmd))
    link=next(cmd for cmd in receipt['commands'] if '-Wl,--relax' in cmd)
    if name!='baseline':
        src=out/'m68k.c'
        src.write_text(source)
        obj=src.with_suffix('.o')
        original_src=next(x for x in cc if x.endswith('/m68k.c'))
        original_obj=cc[-1]
        cc=[str(src) if x==original_src else str(obj) if x==original_obj else x for x in cc]
        cc+=['-I'+str(Path(original_src).parent)]
        subprocess.run(cc,check=True,cwd=out,env=os.environ|{'TMPDIR':str(out)})
        link=[str(obj) if x==original_obj else x for x in link]
    link=[x for x in link if not x.startswith('-Wl,-Map,')]
    link=link[:1]+['-save-temps=obj']+link[1:-1]+[str(out/'image.elf')]
    subprocess.run(link,check=True,cwd=out,env=os.environ|{'TMPDIR':str(out)})
    asm=next(x for x in out.glob('*.s') if '_m68k_execute_sliced_rom.constprop.' in x.read_text())
    print(name,asm.name)
with ThreadPoolExecutor(max_workers=2) as pool:
    list(pool.map(compile_variant,variants.items()))
