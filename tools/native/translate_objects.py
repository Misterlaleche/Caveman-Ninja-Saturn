#!/usr/bin/env python3
"""Offline CFG compiler for selected complete active-object behavior bodies.

Entry selection follows the retained R12 call profiles. The generated code
contains no runtime decoder and no hidden continuation. Internal calls,
branches and returns use native labels plus the actual guest stack. Other
callees and faulting control transfers remain explicit core boundaries.
"""
import argparse
import copy
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
import translate as base
import translate_movement as movement

ROOT=base.ROOT
ENTRIES=(0x33540,0x33588,0x3361a,0x33662,0x3b536,0x36132,0x20d48,
         0x20d28,0x2d890,0x2d8c0,0x2d98c,0x2da16,0x2da9c,0x2daac,0x2db10,
         0xf422,0xf436,0xf486,0xf4da,0xf536,
         0x3bbdc,0x3bcf2,0x3bd24,0x35d8c,0x3ebd4,0x452e0)
CALL_BODIES=set(ENTRIES)
INACTIVE_WALKS={0x3354a,0x3359a,0x335e2,0x33624,0x3366c}
CONTROL={'bra','bcc','dbcc','jsr','bsr','rts'}
SUPPORTED=movement.SUPPORTED|{'addq','clr','bsr'}
CONDITIONS={
    0:('1',0),1:('0',0),2:('!(cpu.sr&5u)',5),3:('(cpu.sr&5u)',5),
    4:('!(cpu.sr&1u)',1),5:('(cpu.sr&1u)',1),6:('!(cpu.sr&4u)',4),
    7:('(cpu.sr&4u)',4),8:('!(cpu.sr&2u)',2),9:('(cpu.sr&2u)',2),
    10:('!(cpu.sr&8u)',8),11:('(cpu.sr&8u)',8),
    12:('!(((cpu.sr>>2)^cpu.sr)&2u)',10),
    13:('(((cpu.sr>>2)^cpu.sr)&2u)',10),
    14:('!(cpu.sr&4u) && !(((cpu.sr>>2)^cpu.sr)&2u)',14),
    15:('(cpu.sr&4u) || (((cpu.sr>>2)^cpu.sr)&2u)',14)}


def successors(i):
    end=i['pc']+i['len'];op=i['op']
    if op=='rts':return []
    if op=='bra':return [i['target']]
    if op in ('bcc','dbcc'):return [end,i['target']]
    return [end]


def decode_cfg(program):
    cache={};functions={};external=[]
    with tempfile.TemporaryDirectory(prefix='cninja_objects_') as tmp:
        exe=Path(tmp)/'decode'
        subprocess.run(['cc','-std=c11','-O2','-Wall','-Wextra','-Werror',
            '-Wno-misleading-indentation','-I',str(base.VENDOR),
            str(Path(__file__).with_name('decode_export.c')),
            str(base.VENDOR/'decode.c'),'-o',str(exe)],check=True)
        for entry in ENTRIES:
            pending={entry};seen=set()
            while pending:
                wanted=sorted(p for p in pending if p not in cache)
                if wanted:
                    result=subprocess.run([str(exe),str(program)],
                        input=''.join(f'{p:x}\n' for p in wanted),text=True,
                        capture_output=True,check=True)
                    cache.update((d['pc'],d) for d in map(json.loads,result.stdout.splitlines()))
                frontier=pending-seen;pending=set()
                for pc in sorted(frontier):
                    i=cache[pc]
                    if i['op'] not in SUPPORTED:
                        raise ValueError(f'Unsupported {i["op"]} in full CFG at {pc:x}')
                    seen.add(pc)
                    for p in successors(i):
                        if p&1 or not 0<=p<0xc0000:
                            external.append({'pc':pc,'target':p,'reason':'faulting branch'})
                        elif p not in seen:pending.add(p)
                    if i['op'] in ('jsr','bsr'):
                        target=i['target'] if i['op']=='bsr' else i['src']['value'] if i['src']['mode'] in (base.ABS,base.PCDISP) else None
                        external.append({'pc':pc,'target':target,
                            'reason':'internal call' if target in CALL_BODIES else 'external/dynamic call'})
                if len(seen)>2048:raise ValueError('CFG exceeded explicit family bound')
            functions[entry]=sorted(seen)
    sites=set().union(*map(set,functions.values()))
    instructions=[cache[p] for p in sorted(sites)]
    occupied=set()
    for i in instructions:
        span=set(range(i['pc'],i['pc']+i['len']))
        if occupied&span:raise ValueError('Overlapping instructions in object CFG')
        occupied.update(span)
    return instructions,functions,external


def memory(e):return base.mem(e) or e['mode']==base.PRE


def ordinary_absolute(e,size,writing=False):
    if e['mode'] not in (base.ABS,base.PCDISP):return False
    a=e['value']
    if size>1 and a&1:return False
    return (not writing and 0<=a<=0xc0000-size) or 0x184000<=a<=0x188000-size or 0x1a4000<=a<=0x1a4800-size


def special(i):
    if i['op'] in ('jsr','bsr','rts','dbcc'):return True
    if i['op'] in ('bra','bcc') and i['target']&1:return True
    if i['dst']['mode']==base.AN and i['dst']['reg']==0:return True
    if i['op']=='lea':return False
    for e in (i['src'],i['dst']):
        if not memory(e):continue
        if e['mode'] in (base.IND,base.DISP) and e['reg']==0 and e['disp']>=0:continue
        if ordinary_absolute(e,i['size'],e is i['dst'] and i['op'] not in ('cmp','cmpi','tst','btst')):continue
        return True
    return False


def blocks(instructions):
    sites={i['pc'] for i in instructions};leaders=set(ENTRIES)
    previous=None
    for i in instructions:
        if previous is None or previous['pc']+previous['len']!=i['pc']:leaders.add(i['pc'])
        if i['op'] in CONTROL:leaders.update(successors(i))
        if special(i):leaders.add(i['pc']);leaders.update(successors(i))
        previous=i
    leaders&=sites;result=[]
    for i in instructions:
        if i['pc'] in leaders:result.append([])
        result[-1].append(i)
    for b in result:
        if any(i['op'] in CONTROL or special(i) for i in b[:-1]):raise ValueError('Unsafe block')
    return result


def parts(i):
    op=i['op'];size=i['size'];pc=i['pc'];src=i['src'];dst=i['dst']
    if op in ('bra','bcc','dbcc'):
        return dict(pre=[],body=[],fault=None,cycles=None,nexts=successors(i))
    if op=='bsr':
        return dict(pre=['u32 stack=cpu.a_regs[7].l-4u;',
            'if(cpu.a_regs[7].l>0xffffffu || !native_memory_ok(stack,4u,1))goto native_done;'],
            body=[f'native_write(stack,4u,{base.hx(pc+i["len"])});','cpu.a_regs[7].l=stack;'],
            fault=None,cycles=18,nexts=None)
    if op=='move' and dst['mode']==base.PRE:
        if size!=4 or dst['reg']!=7 or src['mode'] not in (base.DN,base.AN):
            raise ValueError('Unsupported predecrement form')
        return dict(pre=[f'u32 sv={base.reg(src)};','u32 stack=cpu.a_regs[7].l-4u;',
            'if(cpu.a_regs[7].l>0xffffffu || !native_memory_ok(stack,4u,1))goto native_done;'],
            body=['native_write(stack,4u,sv);','cpu.a_regs[7].l=stack;',
                  'native_logic_flags(sv,0xffffffffu,0x80000000u);'],
            fault=pc+4,cycles=12,nexts=None)
    if op=='clr':
        if dst['mode']==base.DN:
            mask=(1<<(8*size))-1
            return dict(pre=[],body=[f'{base.reg(dst)}&=~{base.hx(mask)};',
                'cpu.sr=(u16)((cpu.sr&~15u)|4u);'],fault=None,cycles=6 if size==4 else 4,nexts=None)
        if not base.mem(dst):raise ValueError('Unsupported CLR EA')
        return dict(pre=[f'u32 da={base.address(dst)};',
            f'if(!native_memory_ok(da,{size}u,1))goto native_done;'],
            body=[f'native_write(da,{size}u,0u);','cpu.sr=(u16)((cpu.sr&~15u)|4u);'],
            fault=base.fault(dst,pc+2),cycles=(12 if size==4 else 8)+base.cost(dst,size),nexts=None)
    if op=='asr' and size==4:
        if dst['mode']!=base.DN or i['shift_reg'] or not 1<=i['data']<=8:raise ValueError('Unsupported ASR')
        reg=base.reg(dst);count=i['data']
        return dict(pre=[],body=[f'u32 old={reg};',f'u32 result=(old>>{count})|((old&0x80000000u)?{base.hx(0xffffffff<<(32-count))}:0u);',
            f'{reg}=result;','native_logic_flags(result,0xffffffffu,0x80000000u);',
            f'cpu.sr=(cpu.sr&~17u)|((old&{base.hx(1<<(count-1))})?17u:0u);'],
            fault=None,cycles=8+2*count,nexts=None)
    if op=='lsr' and size==4:
        if dst['mode']!=base.DN or i['shift_reg'] or not 1<=i['data']<=8:raise ValueError('Unsupported LSR')
        reg=base.reg(dst);count=i['data']
        return dict(pre=[],body=[f'u32 old={reg};',f'u32 result=old>>{count};',f'{reg}=result;',
            'native_logic_flags(result,0xffffffffu,0x80000000u);',
            f'cpu.sr=(cpu.sr&~17u)|((old&{base.hx(1<<(count-1))})?17u:0u);'],
            fault=None,cycles=8+2*count,nexts=None)
    if op=='addq':
        aliased=copy.deepcopy(i);aliased['op']='subq';p=base.instruction_parts(aliased)
        p['body']=[s.replace('dv-sv','dv+sv').replace(',1,0);',',0,0);') for s in p['body']]
    else:p=movement.parts(i)
    if op in ('addq','subq') and base.mem(dst):p['cycles']=(12 if size==4 else 8)+base.cost(dst,size)
    return p


def lower(block):
    result=[parts(i) for i in block];live=31
    for i,p in reversed(list(zip(block,result))):
        written=15 if i['op']=='clr' else 31 if i['op']=='addq' else movement.flag_write(i)
        needed=live&written
        if written and not needed:
            p['body']=[s for s in p['body'] if not (s.startswith('native_logic_flags(') or
                s.startswith('native_arithmetic_flags(') or s.startswith('cpu.sr='))]
        elif written==31 and needed==16 and i['op'] in ('add','addi','addq','sub','subi','subq','neg'):
            sub=i['op'] in ('sub','subi','subq','neg');mask=(1<<(8*i['size']))-1
            source='dv' if i['op']=='neg' else 'sv';dest='0u' if i['op']=='neg' else 'dv'
            carry=f'(({source}&{base.hx(mask)})>({dest}&{base.hx(mask)}))' if sub else f'((result&{base.hx(mask)})<({dest}&{base.hx(mask)}))'
            p['body']=[f'cpu.sr=(u16)((cpu.sr&~16u)|({carry}?16u:0u));'
                if s.startswith('native_arithmetic_flags(') else s for s in p['body']]
        live=(live&~written)|(CONDITIONS[i['cond']][1] if i['op'] in ('bcc','dbcc') else 0)
    return result


def object_ram_access(line,instruction):
    # ordinary_guard has proved every nonnegative A0-relative operand in this
    # block belongs to work RAM. Keep other dynamic operands on checked bus
    # helpers, including stack and indexed/pointer accesses.
    for name,operand in (('s',instruction['src']),('d',instruction['dst'])):
        if operand['mode'] in (base.IND,base.DISP) and operand['reg']==0 and operand['disp']>=0:
            line=line.replace(f'native_read({name}a,',f'native_objects_ram_read({name}a,')
            if name=='d':line=line.replace('native_write(da,','native_objects_ram_write(da,')
    return line


def emit_block(block,leaders):
    first=block[0]['pc'];last=block[-1];lowered=lower(block)
    prefix=sum(p['cycles'] for p in lowered[:-1]);out=[f'OBJ_{first:x}: {{',f'if(remaining<={prefix})goto native_done;']
    if first in INACTIVE_WALKS:
        out.append('if(retired && native_kernels_enabled)goto native_done; /* The chain offers R10 its compact inactive traversal. */')
    if last['op'] in ('bra','bcc') and last['target']&1:
        out.append(f'if({CONDITIONS[last["cond"]][0]})goto native_done; /* Core owns the odd-target fault. */')
    out+=movement.ordinary_guard(block)
    for i,p in zip(block,lowered):
        if special(i):
            for e in (i['src'],i['dst']):
                if memory(e) and e['mode'] in (base.IND,base.DISP,base.IDX,base.POST):
                    out.append(f'if(cpu.a_regs[{e["reg"]}].l>0xffffffu)goto native_done;')
        out.append(f'{{ /* {i["pc"]:06x}: {i["op"]} */')
        for line in p['pre']:
            if not special(i) and 'if(!native_memory_ok(' in line:continue
            # Only known absolute protection reads use the board bus. Keeping
            # them isolated prevents speculative device reads before a later guard.
            is_device=any(e['mode']==base.ABS and 0x1bc000<=e['value']<0x1c0000 for e in (i['src'],i['dst']))
            if is_device:
                line=line.replace('native_memory_ok(','native_objects_memory_ok(').replace('native_read(','native_objects_read(')
            out.append(object_ram_access(line,i))
            if line.startswith('u32 ') and '=' in line:out.append(f'(void){line[4:line.index("=")]};')
        out+=[object_ram_access(line,i) for line in p['body']]
        if any(s.startswith('u32 result=') for s in p['body']):out.append('(void)result;')
        if i['op'] in ('jsr','rts'):
            out+=movement.metadata(block,lowered)
            out+=[f'remaining-={prefix+p["cycles"]};retired+={len(block)};','next_pc=target;']
            if first in ENTRIES:out.append('++entries;')
            out.append('goto native_resume;')
        out.append('}')
    if last['op'] not in ('jsr','rts'):
        out+=movement.metadata(block,lowered);out.append(f'retired+={len(block)};')
        if first in ENTRIES:out.append('++entries;')
        target,end=last['target'],last['pc']+last['len']
        def jump(pc):return f'goto OBJ_{pc:x};' if pc in leaders else 'goto native_done;'
        if last['op']=='bsr':
            out+=[f'remaining-={prefix+18};next_pc={base.hx(target)};',jump(target)]
        elif last['op']=='dbcc':
            cond=CONDITIONS[last['cond']][0];reg=base.reg(last['dst'])
            out+=[f'if({cond}){{remaining-={prefix+12};next_pc={base.hx(end)};{jump(end)}}}',
                  f'u32 count=({reg}-1u)&0xffffu;',f'{reg}=({reg}&0xffff0000u)|count;',
                  f'if(count!=0xffffu){{remaining-={prefix+10};next_pc={base.hx(target)};{jump(target)}}}',
                  f'remaining-={prefix+14};next_pc={base.hx(end)};',jump(end)]
        elif last['op']=='bra':
            out+=[f'remaining-={prefix+10};next_pc={base.hx(target)};',jump(target)]
        elif last['op']=='bcc':
            if not target&1:
                out.append(f'if({CONDITIONS[last["cond"]][0]}){{remaining-={prefix+10};next_pc={base.hx(target)};{jump(target)}}}')
            out+=[f'remaining-={prefix+(12 if last["len"]==4 else 8)};next_pc={base.hx(end)};',jump(end)]
        else:
            out+=[f'remaining-={prefix+lowered[-1]["cycles"]};next_pc={base.hx(end)};',jump(end)]
    out.append('}');return '\n'.join(out)


HELPERS=r'''/* Protection reads retain latch/bank effects through the original
 * trusted callbacks. Dynamic device accesses and all device writes fall back. */
static inline int native_objects_memory_ok(u32 address,unsigned size,int writing)
{
    return native_memory_ok(address,size,writing) ||
        (!writing && (size==1u || !(address&1u)) &&
         address>=0x1bc000u && address<=0x1c0000u-size);
}
static inline u32 native_objects_read(u32 address,unsigned size)
{
    if(address<0x1bc000u)return native_read(address,size);
    if(size==1u)return read_byte(&cpu,address);
    if(size==2u)return read_word(&cpu,address);
    return read_long(&cpu,address);
}
/* Only the generator's preflighted nonnegative A0 operands use these. */
static inline u32 native_objects_ram_read(u32 address,unsigned size)
{
    const u16 *word=&board.ram[(address-0x184000u)>>1];
    if(size==1u)return (address&1u)?(*word&255u):(*word>>8);
    if(size==2u)return *word;
    return ((u32)word[0]<<16)|word[1];
}
static inline void native_objects_ram_write(u32 address,unsigned size,u32 value)
{
    u16 *word=&board.ram[(address-0x184000u)>>1];
    if(size==1u){
        if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
        else *word=(u16)((*word&255u)|((value&255u)<<8));
    }else if(size==2u)*word=(u16)value;
    else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
}
'''


def generate(rom,instructions):
    grouped=blocks(instructions);leaders={b[0]['pc'] for b in grouped};spans=[]
    for i in instructions:
        if spans and spans[-1][1]==i['pc']:spans[-1][1]+=i['len']
        else:spans.append([i['pc'],i['pc']+i['len']])
    out=['/* Generated by tools/native/translate_objects.py; do not edit. */',
         '#ifndef CN_NATIVE_OBJECTS_INC','#define CN_NATIVE_OBJECTS_INC',
         'unsigned board_native_objects_instructions,board_native_objects_entries,board_native_objects_dispatches;',
         'static u8 native_objects_valid;']
    for n,(lo,hi) in enumerate(spans):
        out.append(f'static const u8 native_objects_bytes_{n}[]={{')
        out.extend(','.join(f'0x{x:02x}' for x in rom[j:min(j+20,hi)])+',' for j in range(lo,hi,20));out.append('};')
    out+=['static void prepare_native_objects(void)','{','native_objects_valid=']
    out.append(' &&\n'.join(f'!memcmp(program+{base.hx(lo)},native_objects_bytes_{n},sizeof(native_objects_bytes_{n}))' for n,(lo,hi) in enumerate(spans))+';')
    pages=sorted({pc>>8 for pc in leaders});extent=max(pages)+1
    out+=['}',HELPERS,'static inline int native_objects_entry(u32 pc)','{',f'static const u8 pages[{base.hx(extent)}]={{']
    out.extend(f'[{base.hx(page)}]=1,' for page in pages)
    out+=['};',f'return pc<{base.hx(extent<<8)} && pages[pc>>8];','}',
          '/* Keep this large generated graph compact: SH-2 code shares WRAM',
          ' * with the audio heap. This is local to the object body. */',
          '#if defined(__GNUC__) && !defined(__clang__)',
          '__attribute__((optimize("Os")))',
          '#endif',
          'static CN_FUSION_NOINLINE int fuse_native_objects(void)','{',
          'if(!native_objects_valid || !native_function_allowed())return 0;',
          'unsigned retired=0,entries=0,last_pc=0,last_ir=0;',
          'u32 next_pc=cpu.pc,fault_pc=cpu.fault_pc;unsigned fault_valid=0;',
          'int remaining=cpu.cycles_remaining;','native_resume:','switch(next_pc){']
    out.extend(f'case {base.hx(pc)}:goto OBJ_{pc:x};' for pc in sorted(leaders))
    out+=['default:goto native_done;','}'];out.extend(emit_block(b,leaders) for b in grouped)
    out+=['native_done:','if(!retired)return 0;',
          'native_kernel_finish(next_pc,last_pc,(u16)last_ir,fault_pc,fault_valid,remaining);',
          'board_native_objects_instructions+=retired;board_native_objects_entries+=entries;',
          '++board_native_objects_dispatches;return 1;','}','#endif']
    return '\n'.join(out)+'\n',grouped,spans


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--program',type=Path,default=ROOT/'data/regions/maincpu.bin')
    p.add_argument('--output',type=Path,default=ROOT/'src/native_objects.inc')
    p.add_argument('--manifest',type=Path,default=ROOT/'evidence/r13/objects/translation.json')
    p.add_argument('--test-sites',type=Path,default=ROOT/'tests/fixtures/native_objects_sites.inc')
    p.add_argument('--check',action='store_true');args=p.parse_args()
    rom=args.program.read_bytes()
    if hashlib.sha256(rom).hexdigest()!=base.ROM_SHA:raise ValueError('Require original World-v4 ROM')
    instructions,functions,external=decode_cfg(args.program)
    output,grouped,spans=generate(rom,instructions)
    inputs=[Path(__file__),Path(base.__file__),Path(movement.__file__),
            Path(__file__).with_name('decode_export.c'),base.VENDOR/'decode.c',base.VENDOR/'decode.h']
    manifest={'rom_sha256':base.ROM_SHA,'entry_points':list(ENTRIES),
        'translated_sites':len(instructions),'functions':{f'{pc:06x}':v for pc,v in functions.items()},
        'blocks':[[i['pc'] for i in b] for b in grouped],'signature_spans':spans,
        'instructions':instructions,'boundaries':external,
        'tool_inputs_sha256':{str(q.relative_to(ROOT)):base.sha(q) for q in inputs},
        'generated_sha256':hashlib.sha256(output.encode()).hexdigest()}
    encoded=json.dumps(manifest,indent=2,sort_keys=True)+'\n'
    site_text='/* Original decoded PCs for independent-core differential coverage. */\nstatic const unsigned object_sites[]={\n'
    site_text+='\n'.join(','.join(base.hx(i['pc']) for i in instructions[n:n+12])+',' for n in range(0,len(instructions),12))+'\n};\n'
    if args.check:
        if args.output.read_text()!=output or args.manifest.read_text()!=encoded or args.test_sites.read_text()!=site_text:raise ValueError('Generated files stale')
    else:
        args.output.parent.mkdir(parents=True,exist_ok=True);args.output.write_text(output)
        args.manifest.parent.mkdir(parents=True,exist_ok=True);args.manifest.write_text(encoded)
        args.test_sites.parent.mkdir(parents=True,exist_ok=True);args.test_sites.write_text(site_text)
    print(json.dumps({'translated_sites':len(instructions),'semantic_blocks':len(grouped),'signatures':len(spans),
                      'generated_sha256':manifest['generated_sha256']}))


if __name__=='__main__':main()
