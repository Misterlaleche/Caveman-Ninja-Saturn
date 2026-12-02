from pathlib import Path
import collections as C, gzip, json, struct, sys

ROOT=Path('/workspace/scratch/2e50c771c446')
WORK=Path(__file__).resolve().parent
name=sys.argv[1];out=WORK/name
p=json.loads((out/'provenance.json').read_text())
names={v:k for k,v in p['function_ids'].items()}
groups={v:k for k,v in p['retirement_groups'].items()};groups[105]='hot_control_data'
decoded=json.loads((ROOT/'host_tools/r15-trace/r14_decoded_profile.json').read_text())
decoded={i['pc']:i for i in decoded['instructions']}
signed=lambda x:x if x<0x80000000 else x-0x100000000
fn=C.defaultdict(C.Counter);entry=C.defaultdict(C.Counter);exitpc=C.defaultdict(C.Counter)
entry_retired=C.defaultdict(C.Counter);lengths=C.defaultdict(C.Counter)
pcs=C.defaultdict(C.Counter);blocks=C.defaultdict(C.Counter);flow=C.Counter()
successors=C.Counter();handoffs=C.Counter();slice_exits=C.Counter();flat_pc=C.Counter()
corecycles=C.Counter();coreop=C.Counter();alltypes=C.Counter();leaf_cycles=C.Counter()
stack=[];flat=[];last=None;total_events=0
def finish_flat(tick,pc,nextpc,before,after,label,last_pc,last_ir,retired):
    global last
    flat_pc[(label,pc)]+=1
    r=(tick,pc,nextpc,before,after,label,last_pc,last_ir,retired)
    if last:
        continuous=(last[0]==tick and last[2]==pc and last[4]==before)
        successors[(last[5],label,'same_slice' if continuous else 'scheduler_or_exception')]+=1
        if continuous:
            flow[(last[1],pc)]+=1
            handoffs[(last[5],last[1],label,pc)]+=1
    flat.append(r);last=r

with gzip.open(out/'trace.bin.gz','rb') as f:
    while data:=f.read(32*16384):
        assert len(data)%32==0
        for r in struct.iter_unpack('<8I',data):
            typ,tick,ident,a,b,c,d,e=r;alltypes[typ]+=1;total_events+=1
            if typ==1:
                assert d==len(stack)+1
                stack.append({'id':ident,'serial':a,'tick':tick,'pc':b,'before':signed(c),
                              'child_cycles':0,'child_count':0,'children':[], 'last_pc':b,'last_ir':0})
                fn[ident]['attempts']+=1;entry[ident][b]+=1
            elif typ==2:
                s=stack.pop();assert (s['id'],s['serial'])==(ident,a)
                after=signed(c);cycles=s['before']-after
                assert cycles>=0
                fn[ident]['successful']+=bool(d);fn[ident]['declined']+=not d
                fn[ident]['guest_cycles_inclusive']+=cycles
                fn[ident]['explicit_retirement_inclusive']+=e
                fn[ident]['guest_cycles_exclusive']+=cycles-s['child_cycles']
                fn[ident]['explicit_retirement_exclusive']+=e-s['child_count']
                if d:
                    lengths[ident][e]+=1;exitpc[ident][b]+=1;entry_retired[ident][s['pc']]+=e
                    fn[ident]['returned_with_positive_budget']+=after>0
                    fn[ident]['returned_with_exhausted_budget']+=after<=0
                    if not s['children']:leaf_cycles[names[ident]]+=cycles
                if stack:
                    stack[-1]['child_cycles']+=cycles;stack[-1]['child_count']+=e
                    if d:stack[-1]['children'].append(names[ident])
                    stack[-1]['last_pc']=s['last_pc'];stack[-1]['last_ir']=s['last_ir']
                if names[ident]=='board_fuse_step' and d:
                    label=s['children'][-1] if len(s['children'])==1 else '+'.join(s['children'])
                    finish_flat(tick,s['pc'],b,s['before'],after,label,s['last_pc'],s['last_ir'],e)
            elif typ==3:
                pcs[ident][a]+=c;blocks[ident][(a,c)]+=1
                if stack:stack[-1]['last_pc']=a;stack[-1]['last_ir']=b
            elif typ==4:
                assert not stack
                pcs[0][a]+=1;coreop[e]+=1;corecycles[a]+=signed(c)-signed(d)
                finish_flat(tick,a,b,signed(c),signed(d),'generic',a,e,1)
            else:raise ValueError(r)
assert not stack

def pc_rows(counter,limit=None):
    return [{'pc':f'{pc:06x}','count':n,'op':decoded.get(pc,{}).get('op')}
            for pc,n in counter.most_common(limit)]

def component(pc):
    if 0x3118<=pc<0x313c:return 'sprite_coordinates_3118_3138'
    if 0x313c<=pc<0x315a:return 'sprite_driver_setup_313c_3156'
    if 0x315a<=pc<=0x3190:return 'sprite_object_scan_315a_3190'
    if 0x3194<=pc<=0x3290:return 'sprite_active_setup_3194_3290'
    if 0x3294<=pc<=0x334e:return 'sprite_packets_3294_334e'
    if 0x3350<=pc<=0x33fa:return 'sprite_tail_3350_33fa'
    if 0x25d0c<=pc<=0x25d74:return 'object_sort_25d0c_25d74'
    return f'other_page_{pc//256*256:06x}'

components=C.Counter()
for pc,n in pcs[101].items():components[component(pc)]+=n
op_names=C.Counter()
for pc,n in pcs[0].items():op_names[decoded.get(pc,{}).get('op','unknown')]+=n
pages=C.Counter()
for pc,n in pcs[0].items():pages[pc//256*256]+=n

# Repeated paths of completed dispatch chunks. This intentionally retains
# actual native boundaries, rather than imagining every guest opcode runs
# through the generic interpreter. Only contiguous same-slice paths count.
ngrams={n:C.Counter() for n in (2,3,4,6,8)}
trail=[]
for r in flat:
    if trail and not (trail[-1][0]==r[0] and trail[-1][2]==r[1] and trail[-1][4]==r[3]):trail=[]
    trail.append(r);trail=trail[-8:]
    for n,counts in ngrams.items():
        if len(trail)>=n:
            key=tuple((x[5],x[1]) for x in trail[-n:]);counts[key]+=1
back_edges=C.Counter()
for r in flat:
    op=decoded.get(r[6],{}).get('op')
    if op in ('bcc','dbcc') and r[2]<=r[6] and r[6]-r[2]<0x1000:
        back_edges[(r[6],r[2],r[5])]+=1

def native_region(first,last):
    hist=C.Counter();count=0;length=0;prior=None;retired=0;cycle_sum=0
    labels=C.Counter();entries=C.Counter();exits=C.Counter()
    for r in flat:
        accepted=r[5]!='generic' and r[5]!='fuse_native_hot_control' and first<=r[1]<last
        contiguous=prior is not None and prior[0]==r[0] and prior[2]==r[1] and prior[4]==r[3]
        if accepted:
            if not contiguous and length:hist[length]+=1;length=0
            length+=1;count+=1;retired+=r[8];cycle_sum+=r[3]-r[4]
            labels[r[5]]+=1;entries[r[1]]+=1;exits[r[2]]+=1
        elif length:hist[length]+=1;length=0
        prior=r if accepted else None
    if length:hist[length]+=1
    spans=sum(hist.values());assert count==sum(n*c for n,c in hist.items())
    return {'start':f'{first:06x}','end_exclusive':f'{last:06x}',
        'completed_dispatch_chunks':count,'explicit_retirement':retired,
        'guest_cycles':cycle_sum,'same_slice_contiguous_spans':spans,
        'mean_chunks_per_span':count/spans,'potential_outer_crossings_removed':count-spans,
        'span_length_histogram':dict(sorted(hist.items())),
        'by_dispatch_family':dict(labels),'entries':pc_rows(entries,20),'exits':pc_rows(exits,20)}

regions={'sprite_pipeline':native_region(0x3118,0x33fc),
         'sort_pipeline':native_region(0x25d0c,0x25d78)}
assert sum(pcs[0].values())==165728
assert sum(pcs[105].values())==651116
for group,expected in [(102,450737),(103,155457),(104,85640)]:assert sum(pcs[group].values())==expected

result={'revision':p['revision'],'window':p['window'],'canonical_files_equal':p['passed'],
 'events':total_events,'record_counts':dict(alltypes),'native_timing_claim':False,
 'functions':{names[k]:dict(v)|{'top_entries':pc_rows(entry[k],20),'top_exits':pc_rows(exitpc[k],20),
     'entry_retirement':pc_rows(entry_retired[k],20),'retirement_histogram':dict(sorted(lengths[k].items()))}
     for k,v in sorted(fn.items())},
 'retirement_groups':{groups.get(g,'generic'):{'count':sum(c.values()),'sites':len(c),'top_pcs':pc_rows(c,35),
     'top_blocks':[{'last_pc':f'{pc:06x}','opcodes':n,'executions':hits,'total_retired':n*hits}
                   for (pc,n),hits in sorted(blocks[g].items(),key=lambda kv:-kv[0][1]*kv[1])[:35]]}
     for g,c in sorted(pcs.items())},
 'generated_components':dict(components.most_common()),'generic_opcode_names':dict(op_names.most_common()),
 'whole_native_regions':regions,
 'generic_pages_256B':pc_rows(pages,40),
 'flow_edges':[{'from':f'{a:06x}','to':f'{b:06x}','count':n} for (a,b),n in flow.most_common(80)],
 'handoff_classes':[{'from':a,'to':b,'boundary':c,'count':n} for (a,b,c),n in successors.most_common()],
 'top_handoffs':[{'from_kind':a,'from_pc':f'{b:06x}','to_kind':c,'to_pc':f'{d:06x}','count':n}
                 for (a,b,c,d),n in handoffs.most_common(60)],
 'repeated_paths':{str(k):[{'path':[{'kind':kind,'pc':f'{pc:06x}'} for kind,pc in path],'count':n}
                          for path,n in counts.most_common(20)] for k,counts in ngrams.items()},
 'observed_backward_branch_exits':[{'branch_pc':f'{pc:06x}','target':f'{target:06x}','kind':kind,'count':n}
                                  for (pc,target,kind),n in back_edges.most_common(50)],
 'limitations':['Host observation counts guest instructions, cycles and native call boundaries; it is not a SH-2 time profile.',
   'Grouped native records report the last opcode plus group retirement count, not a fabricated per-opcode distribution.',
   'Fixed-loop native iteration counters remain separate from explicit instruction counters.',
   'Repeated dispatch paths can be parts of larger guest loops; branch and static ROM confirmation are required.']}
(out/'coverage.json').write_text(json.dumps(result,indent=2)+'\n')
(out/'all-pcs.json').write_text(json.dumps({groups.get(g,'generic'):{f'{pc:06x}':n for pc,n in sorted(c.items())} for g,c in pcs.items()},indent=2)+'\n')
print(name,'records',total_events,'flat execution chunks',len(flat))
for f in ['board_fuse_step','fuse_native_hot_control','fuse_native_routines','fuse_native_functions','fuse_native_bodies','fuse_native_movement','fuse_native_collision','fuse_native_objects','fuse_native_maps','fuse_native_object_scan','fuse_native_sprite_packets','fuse_native_sprite_driver','fuse_native_sort_tail']:
    v=result['functions'].get(f)
    if v:print(f,{k:v[k] for k in ['attempts','successful','declined','explicit_retirement_inclusive','returned_with_positive_budget'] if k in v})
print('generated',result['generated_components'])
print('generic',sum(pcs[0].values()),'sites',len(pcs[0]))
print('top handoffs',result['top_handoffs'][:12])
