"""Execute the narrow emitted IRQ instruction language against its contract.

This does not emulate Saturn timing. It checks index bounds, preserved machine
context, FRC+512 wrap, saturation detection and allowed writes independently of
the C orchestration. The small counter variant must retain full text coverage.
"""
import ast
import json
from pathlib import Path
import random
import re

BASE=Path(__file__).resolve().parent
TEXT=(BASE/'coarse_profile.inc').read_text()
block=TEXT.split('__asm__(',1)[1].split('\n);',1)[0]
ASM=''.join(ast.literal_eval(line) for line in block.splitlines() if line.startswith('"'))
HIST_PTR=0x06060000
HIST=0x06061000
OVERFLOW=0x06063020
STACK=0x060fb000
FRT=0xfffffe10

def assemble(text):
    code=[];labels={};literals={}
    for raw in text.splitlines():
        line=raw.strip()
        if ':' in line:
            label,line=line.split(':',1);labels[label]=len(code);line=line.strip()
            if line.startswith('.long '):literals[label]=line[6:];continue
        if line and not line.startswith('.'):code.append(line)
    return code,labels,literals

def execute(assembly,pc,frc,sr,seed,initial=0):
    code,labels,literals=assemble(assembly);rng=random.Random(seed)
    regs=[rng.getrandbits(32) for _ in range(16)];regs[15]=STACK
    original=list(regs);mem={};writes=[]
    def put(a,n,v,record=True):
        for i in range(n):mem[a+i]=(v>>(8*(n-1-i)))&255
        if record:writes.append((a,n))
    def get(a,n):return sum(mem.get(a+i,0)<<(8*(n-1-i)) for i in range(n))
    put(HIST_PTR,4,HIST,False);put(STACK-8,4,pc,False);put(STACK-4,4,sr,False)
    put(FRT+1,1,0x9f,False);put(FRT+2,1,frc>>8,False);put(FRT+3,1,frc,False)
    wanted=min(((pc-0x06004000)&0xffffffff)//256,2047)
    put(HIST+wanted*2,2,initial,False)
    for i in range(4):put(HIST-16+i*4,4,0x434e4830,False);put(HIST+2048*2+i*4,4,0x434e4831,False)
    regs[15]-=8;cursor=0;t=sr&1;steps=0;returned_pc=returned_sr=None
    def ri(s):return int(s[1:])
    def operand(s):
        if s.startswith('#'):return int(s[1:],0)&0xffffffff
        return regs[ri(s)]
    def addr(s):
        m=re.fullmatch(r'@\((\d+),(r\d+)\)',s)
        if m:return (regs[ri(m[2])]+int(m[1]))&0xffffffff
        if s.startswith('@'):return regs[ri(s[1:])]
        raise ValueError(s)
    while cursor<len(code):
        steps+=1
        if steps>100:raise AssertionError('Unexpected handler loop')
        line=code[cursor];cursor+=1
        op,_,rest=line.partition(' ')
        if op=='nop':continue
        if op=='rte':
            assert code[cursor]=='nop','RTE delay slot must remain inert'
            returned_pc=get(regs[15],4);returned_sr=get(regs[15]+4,4);regs[15]+=8;break
        if op in ['bf','bt']:
            if bool(t)==(op=='bt'):cursor=labels[rest[:-1]]
            continue
        if op=='bra':
            assert code[cursor]=='nop','BRA delay slot must remain inert'
            cursor=labels[rest[:-1]]
            continue
        parts=re.split(r',(?!(?:[^()]*)\))',rest);a=parts[0];b=parts[1] if len(parts)>1 else None
        if op in ['mov.l','mov.w','mov.b']:
            n={'mov.l':4,'mov.w':2,'mov.b':1}[op]
            if a.endswith('f') and a[:-1] in literals:
                value=literals[a[:-1]]
                regs[ri(b)]={'_cn_coarse_histogram':HIST_PTR,'_cn_coarse_overflow':OVERFLOW}.get(value,0) if value.startswith('_') else int(value,0)
            elif b=='@-r15':regs[15]-=n;put(regs[15],n,regs[ri(a)])
            elif a=='@r15+':regs[ri(b)]=get(regs[15],n);regs[15]+=n
            elif a.startswith('@'):
                v=get(addr(a),n);regs[ri(b)]=(v if n==4 or v<(1<<(n*8-1)) else v|((0xffffffff<<(n*8))&0xffffffff))
            elif b.startswith('@'):put(addr(b),n,regs[ri(a)])
            else:raise ValueError(line)
        elif op=='mov':regs[ri(b)]=operand(a)
        elif op=='add':regs[ri(b)]=(regs[ri(b)]+operand(a))&0xffffffff
        elif op=='sub':regs[ri(b)]=(regs[ri(b)]-operand(a))&0xffffffff
        elif op=='shlr2':regs[ri(a)]>>=2
        elif op=='shlr8':regs[ri(a)]>>=8
        elif op=='shlr':t=regs[ri(a)]&1;regs[ri(a)]>>=1
        elif op=='shll':t=(regs[ri(a)]>>31)&1;regs[ri(a)]=(regs[ri(a)]<<1)&0xffffffff
        elif op=='shll2':regs[ri(a)]=(regs[ri(a)]<<2)&0xffffffff
        elif op=='shll8':regs[ri(a)]=(regs[ri(a)]<<8)&0xffffffff
        elif op=='cmp/hi':t=int(regs[ri(b)]>regs[ri(a)])
        elif op=='cmp/eq':t=int(regs[ri(b)]==operand(a))
        elif op=='extu.b':regs[ri(b)]=regs[ri(a)]&255
        elif op=='extu.w':regs[ri(b)]=regs[ri(a)]&65535
        elif op=='or':regs[ri(b)]|=operand(a)
        elif op=='and':regs[ri(b)]&=operand(a)
        elif op=='swap.b':
            v=regs[ri(a)];regs[ri(b)]=(v&0xffff0000)|((v&255)<<8)|((v>>8)&255)
        else:raise ValueError('Unexpected IRQ instruction: '+line)
    assert regs==original,'Interrupted general-register context changed'
    assert (returned_pc,returned_sr)==(pc,sr),'RTE did not restore exact interrupted PC/SR'
    assert get(HIST+wanted*2,2)==min(initial+1,65535),'Wrong sample bin/count or saturation wrap'
    assert get(OVERFLOW,4)==int(initial==65535),'Missing or false saturation flag'
    assert get(FRT+4,2)==(frc+512)&65535,'Wrong OCRA interval or16-bit wrap'
    assert get(FRT+1,1)==0x97,'FTCSR changed beyond OCFA'
    allowed={(OVERFLOW,4) if initial==65535 else (HIST+wanted*2,2),(FRT+4,1),(FRT+5,1),(FRT+1,1),
             (STACK-12,4),(STACK-16,4),(STACK-20,4)}
    assert set(writes)==allowed,'Handler wrote outside counter/timer/private IRQ stack'
    assert all(get(HIST-16+i*4,4)==0x434e4830 and get(HIST+2048*2+i*4,4)==0x434e4831 for i in range(4))

cases=[]
for index in range(2048):
    for offset in [0,255]:cases.append((0x06004000+256*index+offset,(index*41)&65535,0x70000000|index,index))
for pc in [0,1,0x06003fff,0x06004000,0x06083eff,0x06083f00,0x06084000,0xffffffff]:
    for frc in [0,1,0xfdff,0xfe00,0xffff]:
        for initial in [0,65534,65535]:cases.append((pc,frc,0x700003f3,pc^frc,initial))
for case in cases:execute(ASM,*case)
# These mutations must fail independently of the source's chosen constants.
mutants={
 'stock16byte_width':ASM.replace('    shlr8 r0\n','    shlr2 r0\n    shlr2 r0\n'),
 'wrong_stacked_pc':ASM.replace('@(12,r15)','@(8,r15)'),
 'outside_bin_off_by_one':ASM.replace('.long 2047','.long 2048'),
 'missing_r2_restore':ASM.replace('    mov.l @r15+,r2\n',''),
 'missing_saturation_branch':ASM.replace('    bt 5f\n',''),
 'wrong_interval':ASM.replace('.long 512','.long 48')}
mutation_results={}
for name,asm in mutants.items():
    failures=0
    for case in cases:
        try:execute(asm,*case)
        except AssertionError:failures+=1
    assert failures,name+' was not detected';mutation_results[name]=failures
report={'passed':True,'context_and_index_cases':len(cases),'mutations_detected':mutation_results,
        'scope':'Instruction semantics, exact R0-R15/PC/SR restoration, allowed writes, bin/guard bounds, uint16 saturation invalidation and FRC512 wrap; not a timing model or independent C installer execution.'}
(BASE/'handler-checks.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
