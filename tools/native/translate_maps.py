#!/usr/bin/env python3
"""Compile the complete World-v4 map driver and four copy loops offline.

All 95 guest instructions are selected by CFG reachability, independently of
profiles. Native blocks are connected by direct C jumps; BSR/RTS retain the
real guest stack and return through known architectural PCs. Dynamic accesses
stand alone and preflight before mutation. Budget-limited block prefixes and
unsupported accesses remain the independent interpreter's responsibility.
"""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
import translate as base
import translate_movement as movement

ROOT=base.ROOT
ENTRIES=(0x22a38,0x22a8e,0x22abc,0x22aea,0x22b18,0x22b46)
SPAN=(0x22a38,0x22b9a)
SUPPORTED=set('move movea and andi cmp bcc bra bsr rts add addi subq ext lsr lsl or'.split())
CONTROL={'bcc','bra','bsr','rts'}


def decode(program):
    with tempfile.TemporaryDirectory(prefix='cninja_maps_') as tmp:
        exe=Path(tmp)/'decode'
        subprocess.run(['cc','-std=c11','-O2','-Wall','-Wextra','-Werror',
                        '-Wno-misleading-indentation','-I',str(base.VENDOR),
                        str(Path(__file__).with_name('decode_export.c')),
                        str(base.VENDOR/'decode.c'),'-o',str(exe)],check=True)
        result=subprocess.run([str(exe),str(program)],
            input='\n'.join(f'{p:x}' for p in range(*SPAN,2))+'\n',
            text=True,capture_output=True,check=True)
    return {i['pc']:i for i in map(json.loads,result.stdout.splitlines())}


def successors(i):
    end=i['pc']+i['len']
    if i['op']=='rts':return []
    if i['op']=='bra':return [i['target']]
    if i['op'] in ('bcc','bsr'):return [end,i['target']]
    return [end]


def closure(decoded):
    sites=set();functions={}
    for entry in ENTRIES:
        seen=set();pending=[entry]
        while pending:
            pc=pending.pop()
            if pc in seen:continue
            if pc not in decoded:raise ValueError(f'CFG escapes maps at {pc:x}')
            i=decoded[pc]
            if i['op'] not in SUPPORTED:raise ValueError(f'Unsupported {i["op"]} at {pc:x}')
            seen.add(pc);pending.extend(successors(i))
        functions[entry]=sorted(seen);sites.update(seen)
    instructions=[decoded[p] for p in sorted(sites)]
    occupied=[]
    for i in instructions:occupied.extend(range(i['pc'],i['pc']+i['len']))
    if occupied!=list(range(*SPAN)) or len(instructions)!=95:
        raise ValueError('Incomplete or overlapping maps CFG')
    return instructions,functions


def dynamic(i):
    return i['op'] in ('bsr','rts') or any(base.mem(e) and e['mode']!=base.ABS for e in (i['src'],i['dst']))


def blocks(instructions):
    leaders=set(ENTRIES)
    for i in instructions:
        if i['op'] in CONTROL:leaders.update(successors(i))
        if dynamic(i):leaders.add(i['pc']);leaders.update(successors(i))
    result=[]
    for i in instructions:
        if i['pc'] in leaders:result.append([])
        result[-1].append(i)
    for block in result:
        if any(i['op'] in CONTROL or dynamic(i) for i in block[:-1]):
            raise ValueError('Unsafe interior block operation')
    return result


def parts(i):
    op=i['op'];pc=i['pc'];reg=base.reg(i['dst']);size=i['size']
    if op=='bsr':
        return dict(pre=['u32 stack=cpu.a_regs[7].l-4u;',
                         'if(cpu.a_regs[7].l>0xffffffu || !native_memory_ok(stack,4u,1))goto native_done;'],
                    body=[f'native_write(stack,4u,{base.hx(pc+i["len"])});','cpu.a_regs[7].l=stack;'],
                    fault=None,cycles=18,nexts=successors(i))
    if op=='ext':
        if size!=4 or i['dst']['mode']!=base.DN:raise ValueError('Unsupported EXT')
        return dict(pre=[],body=[f'{reg}=(u32)(s32)(s16){reg};',
                                f'native_logic_flags({reg},0xffffffffu,0x80000000u);'],
                    fault=None,cycles=4,nexts=None)
    if op=='lsr':
        if size not in (2,4) or i['shift_reg'] or not 1<=i['data']<=8 or i['dst']['mode']!=base.DN:
            raise ValueError('Unsupported LSR')
        mask=(1<<(size*8))-1;count=i['data'];sign=1<<(size*8-1)
        return dict(pre=[],body=[f'u32 old={reg}&{base.hx(mask)};',
            f'u32 result=old>>{count};',f'{reg}=({reg}&~{base.hx(mask)})|result;',
            f'native_logic_flags(result,{base.hx(mask)},{base.hx(sign)});',
            f'cpu.sr=(cpu.sr&~17u)|((old&{base.hx(1<<(count-1))})?17u:0u);'],
            fault=None,cycles=(8 if size==4 else 6)+2*count,nexts=None)
    part=movement.parts(i)
    if op=='subq' and base.mem(i['dst']):
        part['cycles']=(12 if size==4 else 8)+base.cost(i['dst'],size)
    return part


def lower(block):
    result=[parts(i) for i in block];live=31
    for i,p in reversed(list(zip(block,result))):
        written=15 if i['op']=='ext' else movement.flag_write(i)
        needed=live&written
        if written and not needed:
            p['body']=[s for s in p['body'] if not (s.startswith('native_logic_flags(') or
                s.startswith('native_arithmetic_flags(') or s.startswith('cpu.sr='))]
        elif written==31 and needed==16 and i['op'] in ('add','addi','subq'):
            mask=(1<<(i['size']*8))-1
            carry=f'((sv&{base.hx(mask)})>(dv&{base.hx(mask)}))' if i['op']=='subq' else f'((result&{base.hx(mask)})<(dv&{base.hx(mask)}))'
            p['body']=[f'cpu.sr=(u16)((cpu.sr&~16u)|({carry}?16u:0u));' if s.startswith('native_arithmetic_flags(') else s for s in p['body']]
        live=(live&~written)|(movement.CONDITIONS[i['cond']][1] if i['op']=='bcc' else 0)
    return result


MEMORY_HELPERS=r'''/* Only immutable ROM and plain RAM/map windows are admitted. ROM writes
 * are ignored exactly as by the board bus. Device accesses stay interpreted. */
static inline int native_maps_is_map(u32 address,unsigned size)
{
    return address<=0xffffffu && (address&0xfed000u)==0x144000u &&
        (address&0xfffu)<=0x1000u-size;
}
static inline int native_maps_memory_ok(u32 address,unsigned size,int writing)
{
    if(size!=1u && size!=2u && size!=4u)return 0;
    if(size>1u && (address&1u))return 0;
    return native_memory_ok(address,size,writing) || address<=CN_PROGRAM_BYTES-size ||
        native_maps_is_map(address,size);
}
static inline u32 native_maps_read(u32 address,unsigned size)
{
    if(!native_maps_is_map(address,size))return native_read(address,size);
    unsigned plane=((address>>15)&2u)|((address>>13)&1u);
    const u16 *word=&board.map[plane][(address&0xfffu)>>1];
    if(size==1u)return (address&1u)?(*word&255u):(*word>>8);
    if(size==2u)return *word;
    return ((u32)word[0]<<16)|word[1];
}
static inline void native_maps_write(u32 address,unsigned size,u32 value)
{
    if(address<CN_PROGRAM_BYTES)return;
    if(!native_maps_is_map(address,size)){native_write(address,size,value);return;}
    unsigned plane=((address>>15)&2u)|((address>>13)&1u);
    u16 *word=&board.map[plane][(address&0xfffu)>>1];
    u16 old=*word;
    if(size==1u){
        if(address&1u)*word=(u16)((old&0xff00u)|(value&255u));
        else *word=(u16)((old&255u)|((value&255u)<<8));
    }else *word=(u16)(size==4u?value>>16:value);
    board_map_notify(plane,old^*word);
    if(size==4u){old=word[1];word[1]=(u16)value;board_map_notify(plane,old^word[1]);}
}
'''


def emit_block(block,leaders,return_targets):
    first=block[0]['pc'];last=block[-1];lowered=lower(block)
    prefix=sum(p['cycles'] for p in lowered[:-1])
    out=[f'MAP_{first:x}: {{',f'if(remaining<={prefix})goto native_done;']
    for i,p in zip(block,lowered):
        if dynamic(i):
            for e in (i['src'],i['dst']):
                if base.mem(e) and e['mode'] in (base.IND,base.DISP,base.IDX):
                    out.append(f'if(cpu.a_regs[{e["reg"]}].l>0xffffffu)goto native_done;')
        out.append(f'{{ /* {i["pc"]:06x}: {i["op"]} */')
        for line in p['pre']:
            if not dynamic(i) and 'if(!native_memory_ok(' in line:continue
            if i['op'] not in ('bsr','rts'):
                line=line.replace('native_memory_ok(','native_maps_memory_ok(').replace('native_read(','native_maps_read(')
            out.append(line)
            if line.startswith('u32 ') and '=' in line:
                out.append(f'(void){line[4:line.index("=")]};')
        for line in p['body']:
            if i['op'] not in ('bsr','rts'):line=line.replace('native_write(','native_maps_write(')
            out.append(line)
        if any(s.startswith('u32 result=') for s in p['body']):out.append('(void)result;')
        if i['op']=='rts':
            out+=movement.metadata(block,lowered)
            out+=[f'remaining-={prefix+p["cycles"]};retired+={len(block)};','next_pc=target;','switch(target){']
            out += [f'case {base.hx(t)}:goto MAP_{t:x};' for t in return_targets]
            out+=['default:goto native_done;','}']
        out.append('}')
    if last['op']!='rts':
        out+=movement.metadata(block,lowered);out.append(f'retired+={len(block)};')
        if first in ENTRIES:out.append('++entries;')
        target,end=last['target'],last['pc']+last['len']
        if last['op']=='bsr':
            out+=[f'remaining-={prefix+18};next_pc={base.hx(target)};',f'goto MAP_{target:x};']
        elif last['op']=='bra':
            out+=[f'remaining-={prefix+10};next_pc={base.hx(target)};',f'goto MAP_{target:x};']
        elif last['op']=='bcc':
            cond=movement.CONDITIONS[last['cond']][0]
            out+=[f'if({cond}){{remaining-={prefix+10};next_pc={base.hx(target)};goto MAP_{target:x};}}',
                  f'remaining-={prefix+(12 if last["len"]==4 else 8)};next_pc={base.hx(end)};',f'goto MAP_{end:x};']
        else:
            out+=[f'remaining-={prefix+lowered[-1]["cycles"]};next_pc={base.hx(end)};',
                  f'goto MAP_{end:x};' if end in leaders else 'goto native_done;']
    out.append('}')
    return '\n'.join(out)


def generate(rom,instructions):
    grouped=blocks(instructions);leaders={b[0]['pc'] for b in grouped}
    returns=sorted({i['pc']+i['len'] for i in instructions if i['op']=='bsr'})
    out=['/* Generated by tools/native/translate_maps.py; do not edit. */',
         '#ifndef CN_NATIVE_MAPS_INC','#define CN_NATIVE_MAPS_INC',
         '/* Complete map driver and loops; guest PC/stack are the only continuation. */',
         'unsigned board_native_maps_instructions,board_native_maps_entries,board_native_maps_dispatches;',
         'static unsigned char native_maps_valid;','static const u8 native_maps_bytes[]={']
    raw=rom[SPAN[0]:SPAN[1]]
    out += [','.join(f'0x{x:02x}' for x in raw[p:p+20])+',' for p in range(0,len(raw),20)]
    out+=['};',MEMORY_HELPERS,'static void prepare_native_maps(void)','{',
          f'native_maps_valid=!memcmp(program+{base.hx(SPAN[0])},native_maps_bytes,sizeof(native_maps_bytes));','}',
          'static inline int native_maps_entry(u32 pc)','{','switch(pc){']
    out += [f'case {base.hx(pc)}:' for pc in sorted(leaders)]
    out += ['return 1;','default:return 0;','}','}',
            'static CN_FUSION_NOINLINE int fuse_native_maps(void)','{',
            'if(!native_maps_valid || !native_function_allowed())return 0;',
            'unsigned retired=0,entries=0,last_pc=0,last_ir=0;',
            'u32 next_pc=cpu.pc,fault_pc=cpu.fault_pc;unsigned fault_valid=0;',
            'int remaining=cpu.cycles_remaining;','switch(next_pc){']
    out += [f'case {base.hx(pc)}:goto MAP_{pc:x};' for pc in sorted(leaders)]
    out += ['default:return 0;','}']
    out += [emit_block(b,leaders,returns) for b in grouped]
    out += ['native_done:','if(!retired)return 0;',
            'native_kernel_finish(next_pc,last_pc,(u16)last_ir,fault_pc,fault_valid,remaining);',
            'board_native_maps_instructions+=retired;board_native_maps_entries+=entries;',
            '++board_native_maps_dispatches;return 1;','}','#endif']
    return '\n'.join(out)+'\n',grouped


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--program',type=Path,default=ROOT/'data/regions/maincpu.bin')
    parser.add_argument('--output',type=Path,default=ROOT/'src/native_maps.inc')
    parser.add_argument('--manifest',type=Path,default=ROOT/'evidence/r13/maps/translation.json')
    parser.add_argument('--check',action='store_true');args=parser.parse_args()
    rom=args.program.read_bytes()
    if hashlib.sha256(rom).hexdigest()!=base.ROM_SHA:raise ValueError('Require original World-v4 ROM')
    instructions,functions=closure(decode(args.program));output,grouped=generate(rom,instructions)
    inputs=[Path(__file__),Path(base.__file__),Path(movement.__file__),Path(__file__).with_name('decode_export.c'),base.VENDOR/'decode.c',base.VENDOR/'decode.h']
    manifest={'rom_sha256':base.ROM_SHA,'entry_points':list(ENTRIES),'translated_sites':len(instructions),
        'functions':{f'{pc:06x}':sites for pc,sites in functions.items()},
        'blocks':[[i['pc'] for i in b] for b in grouped],'instructions':instructions,
        'tool_inputs_sha256':{str(q.relative_to(ROOT)):base.sha(q) for q in inputs},
        'generated_sha256':hashlib.sha256(output.encode()).hexdigest()}
    encoded=json.dumps(manifest,indent=2,sort_keys=True)+'\n'
    if args.check:
        if args.output.read_text()!=output or args.manifest.read_text()!=encoded:raise ValueError('Generated maps files are stale')
    else:
        args.output.parent.mkdir(parents=True,exist_ok=True);args.output.write_text(output)
        args.manifest.parent.mkdir(parents=True,exist_ok=True);args.manifest.write_text(encoded)
    print(json.dumps({'translated_sites':len(instructions),'semantic_blocks':len(grouped),'generated_sha256':manifest['generated_sha256']}))


if __name__=='__main__':main()
