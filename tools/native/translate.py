#!/usr/bin/env python3
"""Static native C for profiled CNinja display/order instructions.

The MC68000 decoder runs OFFLINE. The restricted emitter owns timing,
preflight, native operations and metadata. Uncovered sites stay interpreted.
"""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parents[2]
ROM_SHA='b5653f72c96fab80e44f6b2c12eb93bed63b9a1386c32a4f7d732fbbaac578a1'
PROFILES=[ROOT/'evidence/r07/irq_fastpath/profile'/name for name in
    ('play-v1_600_1200.tsv','campaign_600_1200.tsv','campaign_40000_42000.tsv')]
VENDOR=ROOT/'experiments/neogeorecomp/vendor/tools/m68krecomp'
OPS=set('move movea moveq lea or andi eori tst swap add adda sub subq addi cmp cmpi neg btst bchg bclr bset lsl nop bra bcc dbcc'.split())
# These entries return to the outer selector before displacing an old fusion.
FUSIONS={0x315a,0x3294,0x32f0,0x25d24}
NONE,DN,AN,IND,POST,PRE,DISP,IDX,ABS,PCDISP,PCIDX,IMM=range(12)

def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def hx(n):return f'0x{n&0xffffffff:x}u'
def reg(e):return f'cpu.{"d" if e["mode"]==DN else "a"}_regs[{e["reg"]}].l'
def mem(e):return e['mode'] in (IND,POST,DISP,IDX,ABS,PCDISP)
def extra(e,size):
    m=e['mode']
    if m in (DISP,IDX,PCDISP):return 2
    if m==ABS:return 4 if e['reg']==1 else 2
    if m==IMM:return 4 if size==4 else 2
    return 0

def cost(e,size):
    m=e['mode'];long=size==4
    if m in (NONE,DN,AN):return 0
    if m in (IND,POST):return 8 if long else 4
    if m in (DISP,PCDISP):return 12 if long else 8
    if m==IDX:return 14 if long else 10
    if m==ABS:return (16 if long else 12) if e['reg']==1 else (12 if long else 8)
    if m==IMM:return 8 if long else 4
    raise ValueError('Unsupported EA cost')

def fault(e,cursor):
    m=e['mode']
    if m in (IND,POST,DISP,IDX,PCDISP):return cursor
    if m==ABS:return cursor+(4 if e['reg']==1 else 2)
    return None

def address(e,adjust=None):
    m=e['mode'];adjust=adjust or {}
    a=f'cpu.a_regs[{e["reg"]}].l'
    if e['reg'] in adjust:a=f'({a}+{adjust[e["reg"]]}u)'
    if m in (IND,POST):return a
    if m==DISP:return f'({a}+{hx(e["disp"])})'
    if m==IDX:
        x=e['xreg'];xr=f'cpu.{"a" if x>=8 else "d"}_regs[{x%8}].l'
        if not e['xlong']:xr=f'(u32)(s32)(s16){xr}'
        return f'({a}+{xr}+{hx(e["disp"])})'
    if m in (ABS,PCDISP):return hx(e['value'])
    raise ValueError('Unsupported EA address')

def value(e,name):
    if e['mode'] in (DN,AN):return reg(e)
    if e['mode']==IMM:return hx(e['value'])
    if mem(e):return f'native_read({name}a,{name}size)'
    raise ValueError('Unsupported EA value')

def condition(n):
    return {0:'1',1:'0',5:'(cpu.sr&1u)',6:'!(cpu.sr&4u)',7:'(cpu.sr&4u)'}[n]

def instruction_parts(i):
    pc,op,size,word=i['pc'],i['op'],i['size'],i['opcode']
    src,dst=i['src'],i['dst'];end=pc+i['len'];lines=[];pre=[];body=[]
    fv=None;cycles=0;nexts=None
    def ea(e,name,sz,write=False,adjust=None,read=True):
        if mem(e):
            pre.append(f'u32 {name}a={address(e,adjust)};')
            pre.append(f'if(!native_memory_ok({name}a,{sz}u,{int(write)}))goto native_done;')
        if read:
            v=value(e,name).replace(name+'size',str(sz)+'u')
            pre.append(f'u32 {name}v={v};')
        if e['mode']==POST:
            body.append(f'cpu.a_regs[{e["reg"]}].l+={2 if sz==1 and e["reg"]==7 else sz}u;')
    def put(e,v,sz,name='d'):
        mask=(1<<(8*sz))-1
        if e['mode']==DN:return f'{reg(e)}=({reg(e)}&~{hx(mask)})|(({v})&{hx(mask)});'
        if e['mode']==AN:return f'{reg(e)}={v};'
        return f'native_write({name}a,{sz}u,{v});'
    def flags(v,sz):return f'native_logic_flags({v},{hx((1<<(8*sz))-1)},{hx(1<<(8*sz-1))});'
    def alu_flags(s,d,v,sz,sub,keepx=False):
        return f'native_arithmetic_flags({s},{d},{v},{hx((1<<(8*sz))-1)},{hx(1<<(8*sz-1))},{int(sub)},{int(keepx)});'
    if op in ('move','movea'):
        # Read source before destination preflight; only ordinary reads allowed.
        ea(src,'s',size)
        adj={src['reg']:(2 if size==1 and src['reg']==7 else size)} if src['mode']==POST else {}
        ea(dst,'d',size,True,adj,False)
        fv=fault(src,pc+2)
        after=pc+2+extra(src,size)
        if mem(dst):fv=after+2+(2 if dst['mode']==ABS and dst['reg']==1 and src['mode'] in (DN,AN) else 0)
        elif fault(dst,after) is not None:fv=fault(dst,after)
        if op=='movea':body.append(put(dst,'(u32)(s32)(s16)sv' if size==2 else 'sv',4))
        else:body += [put(dst,'sv',size),flags('sv',size)]
        cycles=4+cost(src,size)+cost(dst,size)
    elif op=='moveq':
        body += [put(dst,hx(i['data']),4),flags(hx(i['data']),4)];cycles=4
    elif op=='lea':
        # LEA computes an address; it must not require a mapped data operand.
        body.append(put(dst,address(src),4));fv=fault(src,pc+2)
        cycles={IND:4,DISP:8,IDX:12,PCDISP:8,ABS:12 if src['reg']==1 else 8}[src['mode']]
    elif op in ('bra','bcc','dbcc'):
        if i['target']&1:raise ValueError('Odd branch is not translatable')
        cond=condition(i['cond'])
        if op=='dbcc':
            pre.append(f'u32 count=({reg(dst)}-1u)&0xffffu;')
            body += [f'if({cond}){{remaining-=12;next_pc={hx(end)};}}else{{',
                     f'{reg(dst)}=({reg(dst)}&0xffff0000u)|count;',
                     f'if(count!=0xffffu){{remaining-=10;next_pc={hx(i["target"])};}}else{{remaining-=14;next_pc={hx(end)};}}', '}']
        else:body.append(f'if({cond}){{remaining-=10;next_pc={hx(i["target"])};}}else{{remaining-={12 if i["len"]==4 else 8};next_pc={hx(end)};}}')
        nexts=[end,i['target']];cycles=None
    elif op in ('nop','swap','lsl'):
        cycles=4
        if op=='swap':body += [f'u32 result=({reg(dst)}<<16)|({reg(dst)}>>16);',put(dst,'result',4),flags('result',4)]
        elif op=='lsl':
            if i['shift_reg'] or not 1<=i['data']<=8 or dst['mode']!=DN:raise ValueError('Unsupported shift')
            count=i['data'];mask=(1<<(size*8))-1
            body += [f'u32 old={reg(dst)}&{hx(mask)};',f'u32 result=(old<<{count})&{hx(mask)};',put(dst,'result',size),flags('result',size),
                     f'cpu.sr=(cpu.sr&~17u)|((old&{hx(1<<(size*8-count))})?17u:0u);']
            cycles=(8 if size==4 else 6)+2*count
    elif op in ('btst','bchg','bclr','bset'):
        if src['mode']!=IMM:raise ValueError('Only immediate bit operations')
        ea(dst,'d',size,op!='btst');fv=fault(dst,pc+4)
        bit=src['value']&(31 if dst['mode']==DN else 7);mask=1<<bit
        body.append(f'cpu.sr=(cpu.sr&~4u)|((dv&{hx(mask)})?0u:4u);')
        if op!='btst':body.append(put(dst,{'bchg':f'dv^{hx(mask)}','bclr':f'dv&~{hx(mask)}','bset':f'dv|{hx(mask)}'}[op],size))
        cycles=(10 if op=='btst' else (12 if op=='bclr' else 10)+2*(bit>=16)) if dst['mode']==DN else (8 if op=='btst' else 12)+cost(dst,1)
    elif op in ('tst','neg'):
        ea(dst,'d',size,op=='neg');fv=fault(dst,pc+2)
        if op=='tst':body.append(flags('dv',size));cycles=4+cost(dst,size)
        else:
            body += ['u32 result=0u-dv;',put(dst,'result',size),alu_flags('dv','0u','result',size,True)]
            cycles=(6 if size==4 else 4) if dst['mode']==DN else (12 if size==4 else 8)+cost(dst,size)
    else:
        # Arithmetic/logical families: only one operand may be memory.
        immediate=op in ('andi','eori','addi','cmpi')
        quick=op=='subq'
        if quick:pre.append(f'u32 sv={i["data"]}u;')
        else:ea(src,'s',size)
        ea(dst,'d',size,op not in ('cmp','cmpi'))
        cursor=pc+2+(extra(src,size) if immediate else 0)
        fv=fault(dst,cursor) if mem(dst) else fault(src,pc+2)
        if op=='adda':
            body.append(put(dst,f'dv+{("(u32)(s32)(s16)sv" if size==2 else "sv")}',4))
            cycles=(8 if size==2 or src['mode'] in (DN,AN,IMM) else 6)+cost(src,size)
        else:
            expr='dv+sv' if op in ('add','addi') else 'dv-sv' if op in ('sub','subq','cmp','cmpi') else 'dv|sv' if op=='or' else 'dv&sv' if op=='andi' else 'dv^sv'
            body.append(f'u32 result={expr};')
            if op not in ('cmp','cmpi'):body.append(put(dst,'result',size))
            if op in ('or','andi','eori'):body.append(flags('result',size))
            else:body.append(alu_flags('sv','dv','result',size,op in ('sub','subq','cmp','cmpi'),op in ('cmp','cmpi')))
            if immediate:
                if op=='cmpi':base=(6 if dst['mode']==DN else 4) if size==4 else 4
                else:base=(8 if size==4 else 4) if dst['mode']==DN else (12 if size==4 else 8)
                cycles=base+cost(src,size)+cost(dst,size)
            elif quick:cycles=8 if size==4 else 4
            elif op=='cmp':cycles=(6 if size==4 else 4)+cost(src,size)
            elif mem(dst):cycles=(12 if size==4 else 8)+cost(dst,size)
            else:cycles=(8 if src['mode'] in (DN,AN,IMM) else 6) if size==4 else 4;cycles+=cost(src,size)
    return {'pre':pre,'body':body,'fault':fv,'cycles':cycles,'nexts':nexts}

def emit_instruction(i,sites):
    pc,word=i['pc'],i['opcode'];end=pc+i['len'];lines=[]
    part=instruction_parts(i)
    pre,body,fv,cycles,nexts=(part[k] for k in ('pre','body','fault','cycles','nexts'))
    lines += [f'L_{pc:x}: {{', 'if(remaining<=0)goto native_done;']
    if pc in FUSIONS:lines.append('if(retired)goto native_done; /* old fusion has first refusal */')
    lines += pre
    lines += [f'last_pc={hx(pc)};last_ir={hx(word)};fault_valid={int(fv is not None)};']
    if fv is not None:lines.append(f'fault_pc={hx(fv)};')
    lines += body
    lines.append('++retired;')
    if cycles is not None:lines += [f'remaining-={cycles};next_pc={hx(end)};']
    if nexts:
        for n in sorted(set(nexts)):
            if n in sites:lines.append(f'if(next_pc=={hx(n)})goto L_{n:x};')
        lines.append('goto native_done;')
    elif end in sites:lines.append(f'goto L_{end:x};')
    else:lines.append('goto native_done;')
    lines.append('}')
    return '\n'.join(lines)

def generate(rom,instructions):
    accepted=[i for i in instructions if i['op'] in OPS]
    sites={i['pc'] for i in accepted}
    text=['/* Generated by tools/native/translate.py; do not edit. */']
    signatures=[];raw=[]
    for i in accepted:
        signatures.append((i['pc'],len(raw),i['len']));raw+=list(rom[i['pc']:i['pc']+i['len']])
    text.append('static const unsigned char native_routine_bytes[]={'+','.join(f'0x{b:02x}' for b in raw)+'};')
    text.append('static const struct {u32 pc;unsigned short offset,bytes;} native_routine_signatures[]={')
    text += [f'{{{hx(pc)},{offset},{n}}},' for pc,offset,n in signatures];text.append('};')
    text += ['static int native_routines_run(void)','{','unsigned retired=0,last_pc=0,last_ir=0;',
             'u32 next_pc=cpu.pc,fault_pc=cpu.fault_pc;unsigned fault_valid=0;',
             'int remaining=cpu.cycles_remaining;','switch(next_pc){']
    text += [f'case {hx(i["pc"])}:goto L_{i["pc"]:x};' for i in accepted]
    text += ['default:return 0;','}']
    text += [emit_instruction(i,sites) for i in accepted]
    text += ['native_done:','if(!retired)return 0;',
             'cpu.pc=next_pc;cpu.ppc=last_pc;cpu.ir=(u16)last_ir;',
             'cpu.cycles_remaining=remaining;cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_valid!=0;',
             'cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;',
             'cpu.fault_program_access=false;cpu.fault_valid=false;cpu.group0_fault=false;',
             'cpu.fault_trap_active=false;cpu.memory_callback_state=0;',
             'board_native_routine_instructions+=retired;return 1;','}']
    return '\n'.join(text)+'\n',accepted

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--program',type=Path,default=ROOT/'data/regions/maincpu.bin')
    p.add_argument('--output',type=Path,default=ROOT/'src/native_routines_generated.inc')
    p.add_argument('--manifest',type=Path,default=ROOT/'evidence/r09/native_routines/translation.json')
    p.add_argument('--check',action='store_true');a=p.parse_args()
    rom=a.program.read_bytes()
    if hashlib.sha256(rom).hexdigest()!=ROM_SHA:raise ValueError('Require the original World ver4 ROM')
    counts={};observed={}
    for profile in PROFILES:
        counts[profile.name]={}
        for line in profile.read_text().splitlines():
            t=line.split()
            if t and t[0]=='pc':
                pc,opcode,n=int(t[1],16),int(t[2],16),int(t[3])
                if 0x3118<=pc<0x3400 or 0x25d0c<=pc<0x25d78:
                    if int.from_bytes(rom[pc:pc+2],'big')!=opcode:raise ValueError('Profile opcode differs from ROM')
                    observed[pc]=opcode;counts[profile.name][pc]=n
    with tempfile.TemporaryDirectory(prefix='cninja_decode_') as tmp:
        exe=Path(tmp)/'decode'
        subprocess.run(['cc','-std=c11','-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-I',str(VENDOR),str(Path(__file__).with_name('decode_export.c')),str(VENDOR/'decode.c'),'-o',str(exe)],check=True)
        s=subprocess.run([str(exe),str(a.program)],input='\n'.join(f'{pc:x}' for pc in sorted(observed))+'\n',text=True,capture_output=True,check=True)
    instructions=[json.loads(line) for line in s.stdout.splitlines()]
    output,accepted=generate(rom,instructions)
    manifest={'rom_sha256':ROM_SHA,'profiles':{str(q.relative_to(ROOT)):sha(q) for q in PROFILES},
        'tool_inputs_sha256':{str(q.relative_to(ROOT)):sha(q) for q in [Path(__file__),Path(__file__).with_name('decode_export.c'),VENDOR/'decode.c',VENDOR/'decode.h']},
        'observed_sites':len(instructions),'translated_sites':len(accepted),'instructions':accepted,
        'excluded':[{'pc':i['pc'],'op':i['op']} for i in instructions if i['op'] not in OPS],
        'covered_residual_instructions':{name:sum(c.get(i['pc'],0) for i in accepted) for name,c in counts.items()},
        'generated_sha256':hashlib.sha256(output.encode()).hexdigest()}
    mt=json.dumps(manifest,indent=2,sort_keys=True)+'\n'
    if a.check:
        if a.output.read_text()!=output or a.manifest.read_text()!=mt:raise ValueError('Generated files are stale')
    else:
        a.output.parent.mkdir(parents=True,exist_ok=True);a.output.write_text(output)
        a.manifest.parent.mkdir(parents=True,exist_ok=True);a.manifest.write_text(mt)
    print(json.dumps({k:manifest[k] for k in ('observed_sites','translated_sites','covered_residual_instructions','generated_sha256')}))

if __name__=='__main__':main()
