#!/usr/bin/env python3
"""Compile complete original-ROM movement bodies into native semantic blocks.

Selection is a seven-entry CFG traversal, independent of execution profiles.
Straight-line blocks share one budget/preflight and one metadata publication;
only their live final condition codes are computed. If a block cannot finish,
the existing core executes its prefix and rejoins at the next architectural
block boundary. Calls and returns use the actual guest stack. No runtime
opcode decoder or hidden host continuation is introduced.
"""
import argparse
import copy
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
import translate as base

ROOT=base.ROOT
ENTRIES=(0x10e06,0x10e94,0x10f34,0x11322,0x11348,0x11368,0x1140c)
SPANS=((0x10e06,0x113cc),(0x1140c,0x11484))
TILE_ENTRY=0x1145a
PROTECTION=0x1bc080
SUPPORTED=base.OPS|set('and ori subi asr lsr jsr rts'.split())
CONDITIONS={0:('1',0),4:('!(cpu.sr&1u)',1),5:('(cpu.sr&1u)',1),
            6:('!(cpu.sr&4u)',4),7:('(cpu.sr&4u)',4),10:('!(cpu.sr&8u)',8),
            11:('(cpu.sr&8u)',8),14:('!(cpu.sr&4u) && !(((cpu.sr>>2)^cpu.sr)&2u)',14)}


def decode(program):
    """Decode every possible even entry offline, then follow the real CFG."""
    with tempfile.TemporaryDirectory(prefix='cninja_movement_') as tmp:
        exe=Path(tmp)/'decode'
        subprocess.run(['cc','-std=c11','-O2','-Wall','-Wextra','-Werror',
                        '-Wno-misleading-indentation','-I',str(base.VENDOR),
                        str(Path(__file__).with_name('decode_export.c')),
                        str(base.VENDOR/'decode.c'),'-o',str(exe)],check=True)
        addresses=[p for lo,hi in SPANS for p in range(lo,hi,2)]
        result=subprocess.run([str(exe),str(program)],input='\n'.join(f'{p:x}' for p in addresses)+'\n',
                              text=True,capture_output=True,check=True)
    return {i['pc']:i for i in map(json.loads,result.stdout.splitlines())}


def successors(i):
    end=i['pc']+i['len']
    if i['op']=='rts':return []
    if i['op']=='bra':return [i['target']]
    if i['op']=='bcc':return [end,i['target']]
    return [end]


def closure(decoded):
    functions={};sites=set()
    for entry in ENTRIES:
        pending=[entry];seen=set()
        while pending:
            pc=pending.pop()
            if pc in seen:continue
            if pc not in decoded:raise ValueError(f'CFG leaves selected bodies at {pc:x}')
            i=decoded[pc]
            if i['op'] not in SUPPORTED:raise ValueError(f'Unsupported instruction {i["op"]} at {pc:x}')
            if i['op'] in ('bcc','bra') and (i['cond'] not in CONDITIONS or i['target']&1):
                raise ValueError(f'Unsupported branch at {pc:x}')
            seen.add(pc);pending.extend(successors(i))
        functions[entry]=sorted(seen);sites.update(seen)
    ordered=sorted(sites)
    occupied=set()
    for pc in ordered:
        i=decoded[pc]
        span=set(range(pc,pc+i['len']))
        if occupied&span:raise ValueError('Overlapping decoded instructions')
        occupied.update(span)
    expected={p for lo,hi in SPANS for p in range(lo,hi)}
    if occupied!=expected or len(ordered)!=390:raise ValueError('Incomplete movement CFG')
    return [decoded[pc] for pc in ordered],functions


def parts(i):
    op,size=i['op'],i['size'];pc=i['pc'];src,dst=i['src'],i['dst']
    if op in ('bra','bcc'):
        return dict(pre=[],body=[],fault=None,cycles=None,nexts=successors(i))
    if op in ('jsr','rts'):
        if op=='jsr':
            if src['mode'] not in (base.PCDISP,base.ABS,base.IND):raise ValueError('Unsupported call EA')
            target=base.address(src)
            pre=[f'u32 target={target};',
                 'if((target&1u) || target>0xffffffu)goto native_done;',
                 'u32 stack=cpu.a_regs[7].l-4u;',
                 'if(cpu.a_regs[7].l>0xffffffu || !native_memory_ok(stack,4u,1))goto native_done;']
            body=[f'native_write(stack,4u,{base.hx(pc+i["len"])});','cpu.a_regs[7].l=stack;']
            cycles={base.PCDISP:18,base.ABS:20,base.IND:16}[src['mode']]
            fv=base.fault(src,pc+2)
        else:
            pre=['u32 stack=cpu.a_regs[7].l;',
                 'if(!native_memory_ok(stack,4u,0))goto native_done;',
                 'u32 target=native_read(stack,4u);','if(target&1u)goto native_done;']
            body=['cpu.a_regs[7].l=stack+4u;'];cycles=16;fv=None
        return dict(pre=pre,body=body,fault=fv,cycles=cycles,nexts=None)
    if op in ('asr','lsr'):
        if size!=2 or dst['mode']!=base.DN or i['shift_reg'] or not 1<=i['data']<=8:
            raise ValueError('Unsupported shift')
        count=i['data'];reg=base.reg(dst)
        sign='(u32)(s32)(s16)' if op=='asr' else ''
        body=[f'u32 old={reg}&0xffffu;',f'u32 result=({sign}old>>{count})&0xffffu;',
              f'{reg}=({reg}&0xffff0000u)|result;',
              'native_logic_flags(result,0xffffu,0x8000u);',
              f'cpu.sr=(cpu.sr&~17u)|((old&{base.hx(1<<(count-1))})?17u:0u);']
        return dict(pre=[],body=body,fault=None,cycles=6+2*count,nexts=None)
    aliased=copy.deepcopy(i)
    aliased['op']={'and':'or','ori':'andi','subi':'addi'}.get(op,op)
    p=base.instruction_parts(aliased)
    if op=='and':p['body']=[s.replace('dv|sv','dv&sv') for s in p['body']]
    if op=='ori':p['body']=[s.replace('dv&sv','dv|sv') for s in p['body']]
    if op=='subi':
        p['body']=[s.replace('dv+sv','dv-sv').replace(',0,0);',',1,0);') for s in p['body']]
    return p


def special(i):
    if i['op'] in ('jsr','rts'):return True
    if i['op']=='lea':return False
    for e in (i['src'],i['dst']):
        if not base.mem(e):continue
        if e['mode'] in (base.IND,base.DISP) and e['reg']==0:continue
        if e['mode'] in (base.ABS,base.PCDISP) and e['value']!=PROTECTION:continue
        return True
    return False


def blocks(instructions):
    bypc={i['pc']:i for i in instructions}
    leaders=set(ENTRIES)|{0x10e08,TILE_ENTRY}
    for i in instructions:
        if i['op'] in ('bcc','bra','jsr','rts'):
            leaders.update(successors(i))
        if special(i):leaders.add(i['pc']);leaders.update(successors(i))
    result=[]
    for i in instructions:
        if i['pc'] in leaders or not result:result.append([])
        result[-1].append(i)
    for block in result:
        for i in block[:-1]:
            if i['op'] in ('bcc','bra','jsr','rts') or special(i):
                raise ValueError('Internal unsafe/block boundary')
        if any(i['pc'] not in bypc for i in block):raise ValueError('Unknown site')
    return result


def flag_write(i):
    op=i['op']
    if op in ('btst','bchg','bclr','bset'):return 4
    if op in ('add','addi','sub','subi','subq','neg','asr','lsr','lsl'):return 31
    if op in ('move','moveq','and','or','andi','ori','eori','tst','swap','cmp','cmpi'):return 15
    return 0


def block_lower(block):
    lowered=[parts(i) for i in block]
    # Full CCR is observable at every block boundary. No guard remains inside
    # an ordinary block, so only overwritten internal flags can be omitted.
    live=31
    for i,p in reversed(list(zip(block,lowered))):
        written=flag_write(i);needed=live&written
        if written and not needed:
            p['body']=[s for s in p['body'] if not (s.startswith('native_logic_flags(') or
                      s.startswith('native_arithmetic_flags(') or s.startswith('cpu.sr='))]
        elif written==31 and needed==16 and i['op'] in ('add','addi','sub','subi','subq','neg'):
            sub=i['op'] in ('sub','subi','subq','neg');mask=(1<<(8*i['size']))-1
            source='dv' if i['op']=='neg' else 'sv';dest='0u' if i['op']=='neg' else 'dv'
            carry=f'(({source}&{base.hx(mask)})>({dest}&{base.hx(mask)}))' if sub else f'((result&{base.hx(mask)})<({dest}&{base.hx(mask)}))'
            p['body']=[f'cpu.sr=(u16)((cpu.sr&~16u)|({carry}?16u:0u));' if s.startswith('native_arithmetic_flags(') else s for s in p['body']]
        live=(live&~written)|(CONDITIONS[i['cond']][1] if i['op']=='bcc' else 0)
    return lowered


def ordinary_guard(block):
    ends=[]
    for i in block:
        if i['op']=='lea':continue
        for e in (i['src'],i['dst']):
            if base.mem(e) and e['mode'] in (base.IND,base.DISP) and e['reg']==0:
                displacement=e['disp'] if e['mode']==base.DISP else 0
                if displacement<0:raise ValueError('Negative object displacement')
                ends.append(displacement+i['size'])
    if not ends:return []
    return [f'if((cpu.a_regs[0].l&1u) || cpu.a_regs[0].l-0x184000u>{base.hx(0x4000-max(ends))})goto native_done;']


def metadata(block,lowered):
    i=block[-1];p=lowered[-1]
    result=[f'last_pc={base.hx(i["pc"])};last_ir={base.hx(i["opcode"])};fault_valid={int(p["fault"] is not None)};']
    known=[q['fault'] for q in lowered if q['fault'] is not None]
    if known:result.append(f'fault_pc={base.hx(known[-1])};')
    return result


def emit_block(block,leaders):
    first=block[0]['pc'];last=block[-1];lowered=block_lower(block)
    prefix=sum(p['cycles'] for p in lowered[:-1])
    out=[f'M_{first:x}: {{',f'if(remaining<={prefix})goto native_done;']
    if first==TILE_ENTRY:
        out.append('if(retired)goto native_done; /* Give the existing R10 tile primitive first refusal. */')
    out+=ordinary_guard(block)
    for i,p in zip(block,lowered):
        is_special=special(i)
        if is_special:
            # High base aliases may wrap back into plain memory after indexed
            # addition. Preserve them for the original core.
            for e in (i['src'],i['dst']):
                if base.mem(e) and e['mode'] in (base.IND,base.DISP,base.IDX):
                    out.append(f'if(cpu.a_regs[{e["reg"]}].l>0xffffffu)goto native_done;')
        out.append(f'{{ /* {i["pc"]:06x}: {i["op"]} */')
        for line in p['pre']:
            if 'if(!native_memory_ok(' in line and not is_special:continue
            if i['src']['mode']==base.ABS and i['src']['value']==PROTECTION:
                if line.startswith('if(!native_memory_ok(sa,'):continue
                line=line.replace('native_read(sa,2u)','read_word(&cpu,sa)')
            out.append(line)
            if line.startswith('u32 ') and '=' in line:
                name=line[4:line.index('=')]
                out.append(f'(void){name};')
        out+=p['body']
        if any(s.startswith('u32 result=') for s in p['body']):out.append('(void)result;')
        if i['op'] in ('jsr','rts'):
            out+=metadata(block,lowered)
            out += [f'remaining-={p["cycles"]};retired+={len(block)};', 'next_pc=target;']
            if first in ENTRIES:out.append('++entries;')
            if i['op']=='jsr' and i['src']['mode'] in (base.PCDISP,base.ABS) and i['src']['value'] in leaders:
                out.append(f'goto M_{i["src"]["value"]:x};')
            else:out.append('goto native_done;')
        out.append('}')
    if last['op'] not in ('jsr','rts'):
        out+=metadata(block,lowered)
        out.append(f'retired+={len(block)};')
        if first in ENTRIES:out.append('++entries;')
        if last['op'] in ('bcc','bra'):
            cond=CONDITIONS[last['cond']][0]
            target,end=last['target'],last['pc']+last['len']
            if last['op']=='bra':
                out+=[f'remaining-={prefix+10};next_pc={base.hx(target)};',f'goto M_{target:x};']
            else:
                out+=[f'if({cond}){{remaining-={prefix+10};next_pc={base.hx(target)};goto M_{target:x};}}',
                      f'remaining-={prefix+(12 if last["len"]==4 else 8)};next_pc={base.hx(end)};',f'goto M_{end:x};']
        else:
            end=last['pc']+last['len']
            out += [f'remaining-={prefix+lowered[-1]["cycles"]};next_pc={base.hx(end)};',
                    f'goto M_{end:x};' if end in leaders else 'goto native_done;']
    out.append('}')
    return '\n'.join(out)


def generate(rom,instructions):
    grouped=blocks(instructions);leaders={b[0]['pc'] for b in grouped}
    text=['/* Generated by tools/native/translate_movement.py; do not edit. */',
          '/* Complete seven-body CFG; semantic blocks have no hidden continuation. */',
          'static u8 native_movement_valid;']
    for n,(lo,hi) in enumerate(SPANS):
        text.append(f'static const u8 native_movement_bytes_{n}[]={{')
        data=rom[lo:hi]
        text.extend(','.join(f'0x{x:02x}' for x in data[j:j+20])+',' for j in range(0,len(data),20))
        text.append('};')
    text += ['static void prepare_native_movement(void)','{',
             'const Deco104Port *port=&deco104_ports[(0x80u^0x2a4u)>>1];',
             'native_movement_valid=port->source==0 && !port->use_xor && !port->use_nand &&',
             'port->mapping[0]==0 && port->mapping[1]==4 && port->mapping[2]==8 && port->mapping[3]==12 &&']
    text.append(' &&\n'.join(f'!memcmp(program+{base.hx(lo)},native_movement_bytes_{n},sizeof(native_movement_bytes_{n}))' for n,(lo,hi) in enumerate(SPANS))+';')
    text += ['}', 'static CN_FUSION_NOINLINE int fuse_native_movement(void)','{',
             'if(!native_movement_valid || !native_function_allowed())return 0;',
             'unsigned retired=0,entries=0,last_pc=0,last_ir=0;',
             'u32 next_pc=cpu.pc,fault_pc=cpu.fault_pc;unsigned fault_valid=0;',
             'int remaining=cpu.cycles_remaining;','switch(next_pc){']
    text += [f'case {base.hx(pc)}:goto M_{pc:x};' for pc in sorted(leaders)]
    text += ['default:return 0;','}']
    text += [emit_block(b,leaders) for b in grouped]
    text += ['native_done:','if(!retired)return 0;',
             'native_kernel_finish(next_pc,last_pc,(u16)last_ir,fault_pc,fault_valid,remaining);',
             'board_native_function_instructions[CN_FUNCTION_MOVEMENT]+=retired;',
             'board_native_function_entries[CN_FUNCTION_MOVEMENT]+=entries;', 'return 1;','}']
    return '\n'.join(text)+'\n',grouped


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--program',type=Path,default=ROOT/'data/regions/maincpu.bin')
    p.add_argument('--output',type=Path,default=ROOT/'src/native_movement.inc')
    p.add_argument('--manifest',type=Path,default=ROOT/'evidence/r11/native_movement/translation.json')
    p.add_argument('--check',action='store_true');args=p.parse_args()
    rom=args.program.read_bytes()
    if hashlib.sha256(rom).hexdigest()!=base.ROM_SHA:raise ValueError('Require original World v4 program ROM')
    instructions,functions=closure(decode(args.program))
    output,grouped=generate(rom,instructions)
    inputs=[Path(__file__),Path(base.__file__),Path(__file__).with_name('decode_export.c'),base.VENDOR/'decode.c',base.VENDOR/'decode.h']
    manifest={'rom_sha256':base.ROM_SHA,'entry_points':list(ENTRIES),
              'translated_sites':len(instructions),'functions':{f'{pc:06x}':sites for pc,sites in functions.items()},
              'blocks':[[i['pc'] for i in b] for b in grouped],
              'instructions':instructions,'handoff':{'r10_tile':TILE_ENTRY,'rare_indirect_call':0x1107e,'rare_direct_target':0x22bba},
              'tool_inputs_sha256':{str(q.relative_to(ROOT)):base.sha(q) for q in inputs},
              'generated_sha256':hashlib.sha256(output.encode()).hexdigest()}
    encoded=json.dumps(manifest,indent=2,sort_keys=True)+'\n'
    if args.check:
        if args.output.read_text()!=output or args.manifest.read_text()!=encoded:raise ValueError('Generated files are stale')
    else:
        args.output.parent.mkdir(parents=True,exist_ok=True);args.output.write_text(output)
        args.manifest.parent.mkdir(parents=True,exist_ok=True);args.manifest.write_text(encoded)
    print(json.dumps({'translated_sites':len(instructions),'semantic_blocks':len(grouped),
                      'generated_sha256':manifest['generated_sha256']}))

if __name__=='__main__':main()
