from pathlib import Path
import collections,gzip,hashlib,json,struct,types
ROOT=Path('/workspace/scratch/2e50c771c446');WORK=Path(__file__).resolve().parent
profile=json.loads((ROOT/'host_tools/r15-trace/r14_decoded_profile.json').read_text())
decoded={i['pc']:i for i in profile['instructions']}
rom=(ROOT/'recovered/r13-inputs/MAIN.BIN').read_bytes()
control=types.ModuleType('control_reference')
source=(ROOT/'host_tools/r15-hot-control/analyze_control.py').read_text()
control.__dict__['__file__']=str(ROOT/'host_tools/r15-hot-control/analyze_control.py')
exec(compile(source[:source.index('counts=collections.Counter();')],control.__dict__['__file__'],'exec'),control.__dict__)
NONE,DN,AN,IND,POST,PRE,DISP,IDX,ABS,PCDISP,PCIDX,IMM=range(12)
mode_names=['none','Dn','An','(An)','(An)+','-(An)','d16(An)','d8(An,Xn)','absolute','d16(PC)','d8(PC,Xn)','#imm']
def label(e):return ('abs.W' if e['reg']==0 else 'abs.L') if e['mode']==ABS else mode_names[e['mode']]
def u32(v):return v&0xffffffff
def s16(v):return (v&32767)-(v&32768)
def region(address,size,write):
    if address>0xffffff:return 'high_alias'
    if size>1 and address&1:return 'odd'
    if not write and address<=len(rom)-size:return 'ROM'
    if 0x184000<=address<=0x188000-size:return 'WRAM'
    if 0x1a4000<=address<=0x1a4800-size:return 'sprite_RAM'
    if 0x19c000<=address<=0x19e000-size:return 'palette_RAM'
    if 0x140000<=address<=0x160000-size:return 'video_RAM'
    if write and address<len(rom):return 'ROM_write'
    return 'device_or_unmapped'
def cost(e,size):
    m=e['mode'];wide=size==4
    if m in (NONE,DN,AN):return 0
    if m in (IND,POST):return 8 if wide else 4
    if m==PRE:return 10 if wide else 6
    if m in (DISP,PCDISP):return 12 if wide else 8
    if m in (IDX,PCIDX):return 14 if wide else 10
    if m==ABS:return (16 if wide else 12) if e['reg']==1 else (12 if wide else 8)
    if m==IMM:return 8 if wide else 4
    raise ValueError(m)
def operand(e,a,d,size,write):
    m=e['mode'];r=e['reg']
    if m in (DN,AN):return 'register',None
    if m==IMM:return ('invalid_immediate_write',None) if write else ('immediate',None)
    step=2 if size==1 and r==7 else size
    if m in (IND,POST,PRE):
        if m==PRE:a[r]=u32(a[r]-step)
        address=a[r]
        if m==POST:a[r]=u32(a[r]+step)
    elif m==DISP:address=u32(a[r]+e['disp'])
    elif m==IDX:
        x=e['xreg'];value=a[x-8] if x>=8 else d[x]
        if not e['xlong']:value=s16(value)
        address=u32(a[r]+value+e['disp'])
    elif m in (ABS,PCDISP):address=u32(e['value'])
    else:return 'unsupported_mode',None
    return region(address,size,write),address

data_names={'move','movea','btst','cmpi'}
variants=['control_only','bounded_no_index','bounded','all_ordinary']
class TraceSummary:
    def __init__(self):
        self.eligible=collections.Counter();self.reject=collections.Counter();self.chains=collections.Counter();self.breaks=collections.Counter();self.last=None;self.length=0;self.mismatches=[];self.at_entry=0
    def accept(self,r,name,end,cycles,why):
        if why:
            if name:self.reject[(name,why)]+=1
            if self.length:self.chains[self.length]+=1
            self.last=None;self.length=0;return
        self.eligible[name]+=1;self.at_entry+=r[0] in control.entries
        compatible=False
        if self.last:
            old,old_end,old_cost=self.last
            same_slice=r[4]==old[4];same_native=r[21]==old[21]
            pc_ok=r[0]==old_end;cycles_ok=r[3]==u32(old[3]-old_cost)
            compatible=same_slice and same_native and pc_ok and cycles_ok and r[0] not in control.entries
            if same_slice and same_native and old[3]>old_cost and (not pc_ok or not cycles_ok):
                if len(self.mismatches)<12:self.mismatches.append({'old_pc':hex(old[0]),'old_op':hex(old[1]),'old_cycles':old[3],'expected_pc':hex(old_end),'cost':old_cost,'next_pc':hex(r[0]),'next_cycles':r[3]})
            if not compatible:
                self.breaks['slice' if not same_slice else 'native_progress' if not same_native else 'native_entry' if r[0] in control.entries else 'other_boundary']+=1
        if compatible:self.length+=1
        else:
            if self.length:self.chains[self.length]+=1
            self.length=1
        self.last=(r,end,cycles)
    def finish(self,total):
        if self.length:self.chains[self.length]+=1
        n=sum(self.eligible.values());b=sum(self.chains.values());assert sum(k*v for k,v in self.chains.items())==n
        return {'eligible':dict(self.eligible),'eligible_total':n,'eligible_fraction':n/total,'rejections':{': '.join(k):v for k,v in self.reject.items()},'bursts':b,'mean_burst_length':n/b,'max_burst_length':max(self.chains),'burst_histogram':dict(sorted(self.chains.items())),'boundary_counts':dict(self.breaks),'potential_removed_between_instruction_dispatches':n-b,'eligible_at_known_native_entry':self.at_entry,'prediction_mismatch_samples':self.mismatches}

summaries={v:TraceSummary() for v in variants}
pc_hits=collections.Counter();names=collections.Counter();guards=collections.Counter();modes=collections.Counter();pairs=collections.Counter();operand_regions=collections.Counter();data_rejected=collections.Counter();static_misses=[];selected_total=0
size_counts=collections.Counter();noncanonical=[];no_memory=collections.Counter();eligible_by_pc=collections.Counter();rejected_by_pc=collections.Counter()
with gzip.open(WORK/'data_trace.bin.gz','rb') as f:
    while block:=f.read(96*8192):
        assert len(block)%96==0
        for r in struct.iter_unpack('<24I',block):
            pc,op,sr,remaining,target=r[:5];pc_hits[pc]+=1;guards[r[23]]+=1
            i=decoded.get(pc)
            if not i or i['opcode']!=op:
                if len(static_misses)<20:static_misses.append((pc,op))
            name=i['op'] if i else None
            if name not in data_names:
                cn,end,cyc,why=control.plan(r[:23])
                if r[23] and not why:why='dynamic_guard'
                for s in summaries.values():s.accept(r,cn,end,cyc,why)
                continue
            selected_total+=1;names[name]+=1;size=i['size'];size_counts[(name,size)]+=1
            src,dst=i['src'],i['dst']
            for role,e in [('src',src),('dst',dst)]:modes[(name,role,label(e))]+=1
            pairs[(name,label(src),label(dst),size)]+=1
            a=list(r[5:13]);d=r[13:21];access=[]
            if name in ('move','movea'):
                sreg,sa=operand(src,a,d,size,False);dreg,da=operand(dst,a,d,size,True)
                access=[('read',sreg,sa),('write',dreg,da)]
                cycles=cost(src,size)+cost(dst,size)+(2 if dst['mode']==PRE else 4)
            elif name=='btst':
                reg,addr=operand(dst,a,d,4 if dst['mode']==DN else 1,False);access=[('read',reg,addr)]
                dynamic=src['mode']==DN
                cycles=(6 if dynamic else 10) if dst['mode']==DN else (4 if dynamic else 8)+cost(dst,1)
            else:
                reg,addr=operand(dst,a,d,size,False);access=[('read',reg,addr)]
                cycles=(8 if size==4 else 4)+cost(dst,size)+(6 if size==4 and dst['mode']==DN else 4)
            for direction,reg,addr in access:operand_regions[(name,direction,reg)]+=1
            if all(addr is None for direction,reg,addr in access):no_memory[name]+=1
            why=None
            if r[23]:why='dynamic_guard'
            elif pc&1 or pc>len(rom)-i['len']:why='extension_range'
            else:
                for direction,reg,addr in access:
                    if reg not in ('register','immediate','ROM','WRAM'):
                        why=direction+'_'+reg;break
            if why:data_rejected[(name,why)]+=1;rejected_by_pc[(pc,why)]+=1
            else:eligible_by_pc[pc]+=1
            allowed=all(e['mode'] in (DN,AN,IND,DISP,IDX,IMM) or (e['mode']==ABS and e['reg']==1) for e in (src,dst))
            no_index=allowed and all(e['mode']!=IDX for e in (src,dst))
            for v,s in summaries.items():
                reason=why
                if v=='control_only':reason='data_family'
                elif v=='bounded' and not allowed:reason='excluded_address_mode'
                elif v=='bounded_no_index' and not no_index:reason='excluded_address_mode'
                s.accept(r,name,pc+i['len'],cycles,reason)

total=sum(pc_hits.values());expected={int(p,16):n for p,n in profile['counts'].items()}
assert dict(pc_hits)==expected, 'residual PC counts differ from retained trace'
assert not static_misses,static_misses
result={'core_source':'e5e272b1e5ee9bedaf9383242cb93abb38d2d99d','retained_trace_source':profile['source_commit'],'window':[600,1200],'read_only_dynamic_profile':True,'residual_instruction_count':total,'retained_pc_histogram_matches_exactly':True,'family_counts':dict(names),'data_total':selected_total,'data_fraction':selected_total/total,'guard_bits_histogram':dict(guards),'size_counts':{f'{n}.{s}':v for (n,s),v in size_counts.items()},'mode_counts':[{'family':n,'role':r,'mode':m,'count':v} for (n,r,m),v in modes.most_common()],'mode_pairs':[{'family':n,'source':s,'destination':d,'bytes':z,'count':v} for (n,s,d,z),v in pairs.most_common()],'operand_region_counts':[{'family':n,'direction':d,'region':r,'count':v} for (n,d,r),v in operand_regions.most_common()],'ordinary_data_rejections':{': '.join(k):v for k,v in data_rejected.items()},'data_without_memory':dict(no_memory),'variants':{v:s.finish(total) for v,s in summaries.items()},'top_rejected_sites':[{'pc':f'{p:06x}','reason':why,'count':n,'instruction':decoded[p]} for (p,why),n in rejected_by_pc.most_common(15)],'limits':['Read-only observation and static code-shape evidence, not a native speed result.','The retained residual trace precedes later idle-wait coalescing; hot-control candidate counts confirm these family totals before that separate change.','The bounded proposal excludes postincrement/predecrement, abs.W and PC-relative operand forms; all unrecognized cases fall back.','Only canonical complete ordinary ROM reads and WRAM reads/writes are admitted; device/video/palette/sprite accesses remain interpreted.']}
assert not result['variants']['control_only']['prediction_mismatch_samples']
for v in variants:assert not result['variants'][v]['prediction_mismatch_samples'],(v,result['variants'][v]['prediction_mismatch_samples'])
assert result['variants']['control_only']['eligible_total']==423670
(WORK/'coverage.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps({k:result[k] for k in ['residual_instruction_count','family_counts','data_total','data_fraction','guard_bits_histogram','ordinary_data_rejections','data_without_memory']},indent=2))
for v,r in result['variants'].items():print(v,json.dumps({k:r[k] for k in ['eligible','eligible_total','eligible_fraction','bursts','mean_burst_length','max_burst_length','potential_removed_between_instruction_dispatches','prediction_mismatch_samples']}))
