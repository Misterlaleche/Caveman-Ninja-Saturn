"""Stage-specific final-SH2 cost gate; reads ELF and matching LTO assembly."""
import argparse
from pathlib import Path
import re
import struct

p=argparse.ArgumentParser()
p.add_argument('elf',type=Path)
p.add_argument('assembly',type=Path)
a=p.parse_args()
b=a.elf.read_bytes();h=struct.unpack_from('>16sHHIIIIIHHHHHH',b)
assert b[:6]==b'\x7fELF\x01\x02', 'requires ELF32 big-endian'
sections=[struct.unpack_from('>IIIIIIIIII',b,h[6]+i*h[11]) for i in range(h[12])]
matches=[]
for section in sections:
    if section[1]!=2:continue
    strings=sections[section[6]]
    names=b[strings[4]:strings[4]+strings[5]]
    for at in range(section[4],section[4]+section[5],section[9]):
        n,value,size,info,other,index=struct.unpack_from('>IIIBBH',b,at)
        name=names[n:].split(b'\0')[0].decode()
        if name.startswith('_board_fuse_step') and info&15==2:matches.append((name,size))
assert len(matches)==1,matches
name,size=matches[0];text=a.assembly.read_text()
start=re.search(r'^'+re.escape(name)+r':\n',text,re.M)
assert start, name
# Include the first delayed branch's slot: it is still unconditional entry
# work. Later saves on genuinely separate cold paths would not count here.
lines=text[start.end():].splitlines();entry=[]
for i,line in enumerate(lines):
    entry.append(line)
    op=line.strip().split(None,1)[0] if line.strip() else ''
    if op.startswith(('bt','bf','bra','jmp','rts')):
        if op.endswith('.s') and i+1<len(lines):entry.append(lines[i+1])
        break
saves=re.findall(r'\b(?:mov|sts)\.l\s+(r\d+|pr),@-r15','\n'.join(entry))
failures=[]
if size>1024:failures.append(f'selector size {size} exceeds single-tail budget 1024')
if saves!=['r8','pr']:failures.append(f'entry saves {saves} differ from baseline [r8, pr]')
print(f'Final SH2 selector: {size} bytes; entry saves {saves}')
for failure in failures:print('FAIL '+failure)
if not failures:print('PASS shared-fallback structural cost gate')
raise SystemExit(bool(failures))
