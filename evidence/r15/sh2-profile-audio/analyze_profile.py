#!/usr/bin/env python3
"""Validate observational states and attribute the application-only sampler.

No emulator attachment, memory write, ROM patch or state restoration occurs.
The control validation is a mandatory input to the separate sample driver.
"""
import argparse
from collections import defaultdict
import hashlib
import importlib.util
import json
from pathlib import Path
import re
import struct
import subprocess

BASE=Path(__file__).resolve().parent
WORK=BASE.parent.parent
CODE_START=0x06004000
BINS=2048
BIN_BYTES=256
RECORD_FIELDS=('magic version first_tick last_tick phase guard_errors restore_errors '
 'address bytes bin_bytes bins start_cost_ms stop_cost_ms vbr old_vector old_tier '
 'old_vcrc old_iprb old_tocr old_ocra old_tcr active_tier final_vector final_tier '
 'final_vcrc final_iprb final_tocr final_ocra final_tcr').split()
STATS=('tick audio_enabled audio_ready audio_error commands effects music_starts '
 'load_failures underruns_total unknown cache_hits cache_misses cache_evictions '
 'cache_loads cache_failures prime_failures cache_current_bytes cache_peak_bytes '
 'max_asset_bytes cache_read_bytes cache_capacity_bytes memory_usage_percent '
 'memory_fragments main_audio_total_ms').split()

def load(name,path):
    spec=importlib.util.spec_from_file_location(name,path)
    module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module);return module
state=load('coarse_state',BASE/'source_snapshot/tools/native_state.py')
old=load('symbol_helpers',BASE/'elf_helpers.py')
sections=old.sections
functions=old.functions
resolve_lines=old.resolve_lines

def sha(path):return hashlib.sha256(Path(path).read_bytes()).hexdigest()
def read(path):return json.loads(Path(path).read_text())
def write(path,value):Path(path).write_text(json.dumps(value,indent=2)+'\n')
def require(value,message):
    if not value:raise ValueError(message)

def heap_zones(raw,symbols,reserved):
    def words(address,count):return struct.unpack_from('>'+str(count)+'I',raw,address-0x06000000)
    count=words(symbols['__jo_memory_zone_index'],1)[0]
    require(1<=count<=8,'Invalid initialized heap-zone count')
    zones=[]
    for index in range(count):
        begin,high,end,first_free=words(symbols['memory_zones']+16*index,4)
        require(0x06000000<=begin<=high<=end<=0x060fbc00,'Heap zone outside high RAM')
        for address,n in reserved:
            require(max(begin,address)>=min(end,address+n),'Profiler object overlaps allocator zone')
        address=begin;blocks=[]
        while address<high:
            zone=struct.unpack_from('>h',raw,address-0x06000000)[0]
            size=words(address+4,1)[0]
            require(size>=8 and size%4==0 and address+size<=high,'Invalid heap block')
            require(zone in (-1,index),'Heap block has wrong owner')
            blocks.append({'address':hex(address),'bytes':size,'zone':zone,'free':zone==-1})
            address+=size
        zones.append({'begin':hex(begin),'high':hex(high),'end':hex(end),'bytes':end-begin,
          'unallocated_tail_bytes':end-high,'live_bytes':sum(b['bytes'] for b in blocks if not b['free']),
          'blocks':blocks})
    require(zones[-1]['bytes']==400944,'Original main heap extent changed')
    return zones

def source_validity(folder):
    setup=read(BASE/'setup_provenance.json');source=Path(setup['source'])
    require(all(sha(source/k)==v for k,v in setup['source_hashes'].items()),'Frozen production source changed')
    receipt=read(folder/'build/build_receipt.json')
    sdk=WORK/'host_tools/sdk/joengine-2026.3'
    require(all(sha(sdk/k)==v for k,v in receipt['effective_sdk_inputs_sha256'].items()),'SDK changed')
    require(receipt['audio'] and receipt['music_work_buffer_bytes']==262144,'Production audio buffer changed')
    require(receipt['application_inputs_unchanged'] and receipt['disc_inputs_unchanged'],'Built inputs changed')
    return {'production_source_unchanged':True,'effective_SDK_inputs_unchanged':True,
            'SDK_modified':False,'music_work_buffer_bytes':262144,'source_revision':setup['source_revision']}

def read_run(name):
    folder=BASE/name
    native=read(folder/'native_run/report.json');bench=read(folder/'benchmark_report.json')
    require(bench['passed'] and native['acceptance']['passed'],'Benchmark/native acceptance failed')
    require(bench['audio_enabled'],'Full-audio benchmark was not enabled')
    require(len(bench['checkpoint_digest_checks'])==4 and all(x['matches'] for x in bench['checkpoint_digest_checks']),
            'The four canonical guest digests did not all pass')
    elf=folder/'build/CNINJA_R14.elf';symbols=state.symbols(elf)
    path=Path(native['latest']['file']);fields=state.state_fields(path);raw=state.high_memory(path,fields)
    def words(address,count):return struct.unpack_from('>'+str(count)+'I',raw,address-0x06000000)
    mode=words(symbols['cn_coarse_mode'],1)[0];expected=1 if name=='sample' else 2
    require(mode==expected,'Wrong mode word in native state')
    require(symbols.sizes['cn_coarse_buffer']==4128 and symbols.sizes['cn_coarse_record']==308,
            'Unexpected profiler object extent')
    values=words(symbols['cn_coarse_record'],77)
    record=dict(zip(RECORD_FIELDS,values[:29]))
    endpoints={str(tick):dict(zip(STATS,values[offset:offset+24])) for tick,offset in [(600,29),(1200,53)]}
    hist_address=symbols['cn_coarse_buffer']+16
    require(record['magic']==0x434e4832 and record['version']==1 and record['phase']==2,
            'Sampler did not finish the selected window')
    require(record['first_tick']==600 and record['last_tick']==1200,'Wrong profiling interval')
    require(record['guard_errors']==0 and record['restore_errors']==0,'Guard/configuration error')
    require(record['address']==hist_address and record['bytes']==BINS*2 and record['bins']==BINS
            and record['bin_bytes']==BIN_BYTES,'Counter ABI mismatch')
    require(words(hist_address-16,4)==(0x434e4830,)*4 and words(hist_address+BINS*2,4)==(0x434e4831,)*4,
            'Histogram guard corrupted')
    require(words(symbols['cn_coarse_histogram'],1)[0]==hist_address,'Histogram pointer changed')
    require(words(symbols['cn_coarse_overflow'],1)[0]==0,'Halfword counter saturated; profile invalid')
    histogram=struct.unpack_from('>'+str(BINS)+'H',raw,hist_address-0x06000000)
    require((sum(histogram)>0)==(name=='sample'),'Wrong control/sample activity')
    require(record['active_tier']==(9 if name=='sample' else 1),'Unexpected active FRT enable mask')
    for key in ['vector','tier','vcrc','iprb','tocr','ocra','tcr']:
        require(record['old_'+key]==record['final_'+key],'Configuration restoration mismatch: '+key)
    require(words(record['vbr']+0x66*4,1)[0]==record['old_vector'],'Restored vector changed after stop')
    regs=fields['SH2-M']
    require(regs['CCR']==b'\x01','Cache configuration changed')
    for key,field in [('tier','FRT.TIER'),('tcr','FRT.TCR'),('tocr','FRT.TOCR'),('vcrc','VCRC'),('iprb','IPRB')]:
        value=int.from_bytes(regs[field],'little')
        # Mednafen serializes TOCR's writable bits. The hardware readback
        # includes fixed-one bits7..5 (SDK sega_saturn.h:582-583).
        if key=='tocr':value|=0xe0
        require(value==record['old_'+key],'Live timer differs from restored '+key)
    require(not regs['FRT.TIER'][0]&8,'Sampler interrupt remains enabled')
    for tick,stats in endpoints.items():
        require(stats['tick']==int(tick),'Endpoint counter tick differs')
        require(stats['audio_enabled']==1 and stats['audio_ready']==1,'Endpoint audio is not ready')
        for key in ['audio_error','load_failures','underruns_total','unknown','cache_failures','prime_failures']:
            require(stats[key]==0,'Endpoint audio/cache failure: '+key)
        require(stats['cache_capacity_bytes']==131072 and stats['cache_peak_bytes']<=131072,
                'Endpoint FX cache capacity changed or exceeded')
    reserved=[(symbols[k],symbols.sizes[k]) for k in ['cn_coarse_buffer','cn_coarse_record','cn_coarse_histogram','cn_coarse_overflow']]
    zones=heap_zones(raw,symbols,reserved)
    result={'mode':name,'passed':True,'audio_enabled':True,'checkpoint_digest_checks':bench['checkpoint_digest_checks'],
        'windows':bench['windows'],'record':record,'exact_endpoint_counters':endpoints,
        'histogram_sum':sum(histogram),'max_counter':max(histogram),'saturation_latch':0,
        'heap_zones':zones,'native_memory':native['latest']['memory'],'sound':native['latest']['sound'],
        'fx_cache':native['latest']['fx_cache'],'native_acceptance':native['acceptance'],
        'layout':read(folder/'profile_layout.json'),'exact_elf_sha256':sha(elf),
        'exact_raw_sha256':sha(folder/'build/CNINJA_R14.raw'),
        'exact_disc_sha256':sha(folder/'build/CNINJA_R14.bin'),
        'exact_state_sha256':sha(path),'native_state':str(path),'source_validity':source_validity(folder),
        'final_master_registers_hex':{k:regs[k].hex() for k in ['CCR','FRT.TIER','FRT.TCR','FRT.TOCR','VCRC','IPRB']}}
    return result,histogram,elf

def group(name):
    p=name.lstrip('_').split('.')[0]
    if name.startswith('['):return name
    if p=='native_hot_run':return 'Bounded hot control/data runner'
    if p.startswith(('m68k_','update_flags_')) or p in ['check_interrupts','alu_base_cycles','set_fault_pc','set_fc','finish_memory_callback']:
        return 'MC68000 interpreter and direct helpers'
    if p in ['board_fuse_step','execution_is_unobserved','native_function_allowed','native_kernel_allowed','native_memory_ok','slice_callbacks_are_trusted']:
        return 'Native dispatch and eligibility guards'
    if p.startswith(('fuse_native_','native_')):return 'Existing native families'
    if p in ['read_byte','read_word','read_long','write_byte','write_short','write_word','write_long','protection_read']:
        return 'Board memory bus and protection'
    if p.startswith(('ashiftrt_','ashlsi3','ashrsi3','lshrsi3')) or p in ['mulsi3','udivsi3','divsi3','sdivsi3','umodsi3','modsi3','divdi3','moddi3','udivdi3','umoddi3','udiv_qrnnd_16']:
        return 'Compiler arithmetic helpers'
    if 'audio' in p or p.startswith(('sound_','backend_')):return 'Observable audio functions (excludes masked/VBlank work)'
    if p=='frame':return 'Frame with inlined board/video work'
    if 'video' in p or 'sprite' in p or 'vdp' in p:return 'Video functions'
    if 'jo_fs_' in p or 'jo_cd_' in p or p.startswith('cn_disc_') or p=='memory_valid':return 'CD and filesystem functions'
    return 'Other exactly contained functions'

def unsized_function_candidates(elf):
    entries=[]
    for line in subprocess.check_output(['nm','-S','-n',str(elf)],text=True).splitlines():
        fields=line.split()
        if len(fields)==3 and fields[1]=='T':entries.append((int(fields[0],16),fields[2],False))
        if len(fields)==4 and fields[2]=='T':entries.append((int(fields[0],16),fields[3],True))
    addresses=sorted(set(x[0] for x in entries));result=[]
    for address,name,sized in entries:
        following=next((a for a in addresses if a>address),None)
        if not sized and following:result.append({'name':name,'address':address,'end':following})
    return result

def summarize(histogram,elf,debug_elf=None):
    symbols=functions(elf);unsized=unsized_function_candidates(elf);total=sum(histogram);by_function=defaultdict(int);by_group=defaultdict(int)
    bins=[];source=defaultdict(int);inline=defaultdict(int);category_lower=defaultdict(int);category_upper=defaultdict(int)
    function_lower=defaultdict(int);function_upper=defaultdict(int)
    positions=[CODE_START+i*BIN_BYTES+BIN_BYTES//2 for i,n in enumerate(histogram[:-1]) if n]
    debug=resolve_lines(debug_elf,positions) if debug_elf else {}
    for index,count in enumerate(histogram):
        if not count:continue
        begin=CODE_START+index*BIN_BYTES
        matches=[s for s in symbols if s['address']<=begin and begin+BIN_BYTES<=s['end']]
        intersections=[s for s in symbols if max(s['address'],begin)<min(s['end'],begin+BIN_BYTES)] if index<BINS-1 else []
        cursor=begin;gaps=[]
        for s in sorted(intersections,key=lambda x:(x['address'],x['end'])):
            first=max(begin,s['address']);last=min(begin+BIN_BYTES,s['end'])
            if first>cursor:gaps.append([hex(cursor),hex(first)])
            cursor=max(cursor,last)
        if cursor<begin+BIN_BYTES:gaps.append([hex(cursor),hex(begin+BIN_BYTES)])
        categories=sorted(set(group(s['name']) for s in intersections))
        whole_category=categories[0] if len(categories)==1 and not gaps else None
        if whole_category:category_lower[whole_category]+=count
        for category in categories:category_upper[category]+=count
        for s in intersections:function_upper[s['name']]+=count
        for s in matches:function_lower[s['name']]+=count
        name=('[outside covered text range]' if index==BINS-1 else
              matches[0]['name'] if len(matches)==1 else '[function boundary or unmapped bin]')
        by_function[name]+=count;by_group[group(name)]+=count
        stack=debug.get(begin+BIN_BYTES//2,[])
        if stack:
            source[re.sub(r':\d+(?: .*?)?$','',stack[0]['location'])]+=count
            inline[stack[0]['function']]+=count
        bins.append({'index':index,'start':hex(begin),'end_exclusive':hex(begin+BIN_BYTES),
            'samples':count,'percent_of_samples':count*100/total,'exact_containing_symbol':name,
            'every_intersecting_function':[{'name':s['name'],'start':hex(s['address']),'end_exclusive':hex(s['end']),
                'overlap_bytes':min(s['end'],begin+BIN_BYTES)-max(s['address'],begin),'category':group(s['name'])} for s in intersections],
            'unsized_global_text_candidates_inferred_extent':[{'name':s['name'],'start':hex(s['address']),
                'inferred_end_exclusive':hex(s['end']),'basis':'Next distinct global text symbol; inferred, excluded from exact bounds.'}
                for s in unsized if max(s['address'],begin)<min(s['end'],begin+BIN_BYTES)],
            'uncovered_symbol_intervals':gaps,'possible_symbol_categories':categories,
            'category_only_whole_interval':whole_category,'midpoint_debug_stack_estimate':stack})
    def rank(d):return [{'name':k,'samples':v,'percent_of_samples':v*100/total} for k,v in sorted(d.items(),key=lambda x:(-x[1],x[0]))]
    def bounds(lower,upper):return [{'name':k,'certain_samples':lower.get(k,0),'possible_samples':v,
        'certain_percent':lower.get(k,0)*100/total,'possible_percent':v*100/total}
        for k,v in sorted(upper.items(),key=lambda x:(-x[1],x[0]))]
    return {'total_samples':total,'outside_range_samples':histogram[-1],
        'exact_symbol_groups':rank(by_group),'function_containment':rank(by_function),
        'function_sample_bounds':bounds(function_lower,function_upper),
        'category_only_sample_bounds':bounds(category_lower,category_upper),
        'bounds_note':'Each lower bound uses only whole-bin containment; category lower bounds additionally allow complete symbol coverage by multiple functions in the same category. Upper bounds assign the entire intersecting bin to each possible owner. Upper bounds overlap and must not be summed. Symbol gaps remain unresolved.',
        'source_midpoint_estimate':rank(source),'inlined_function_midpoint_estimate':rank(inline),
        'hottest_bins':sorted(bins,key=lambda x:-x['samples']),
        'hottest_ambiguous_bins':[x for x in sorted(bins,key=lambda x:-x['samples']) if x['exact_containing_symbol'].startswith('[')]}

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action',choices=['control','pair'])
    args=parser.parse_args()
    control,_,control_elf=read_run('control')
    if args.action=='control':
        write(BASE/'control_validation.json',control)
        print(json.dumps({'control_passed':True,'histogram_sum':control['histogram_sum'],
                         'exact_endpoint_counters':control['exact_endpoint_counters']},indent=2));return
    sample,histogram,sample_elf=read_run('sample')
    cs,ss=sections(control_elf),sections(sample_elf)
    require(cs.keys()==ss.keys(),'ELF section inventory differs')
    for name in cs:
        if cs[name]['address']:
            require((cs[name]['address'],cs[name]['bytes'],cs[name]['kind'])==
                    (ss[name]['address'],ss[name]['bytes'],ss[name]['kind']),'Allocated section layout differs: '+name)
        if name in ['.text','.rodata']:
            require(cs[name]['data']==ss[name]['data'],'Code/read-only data differs: '+name)
    require(control['layout']==sample['layout'],'Link/layout gates differ')
    cr=(BASE/'control/build/CNINJA_R14.raw').read_bytes();sr=(BASE/'sample/build/CNINJA_R14.raw').read_bytes()
    differences=[i for i,(a,b) in enumerate(zip(cr,sr)) if a!=b]
    mode=state.symbols(sample_elf)['cn_coarse_mode']
    require(len(cr)==len(sr) and differences==[mode-CODE_START+3] and cr[differences[0]]==2 and sr[differences[0]]==1,
            'RAW images differ beyond the nonzero mode byte')
    cache_keys=STATS[:21]
    endpoint_changes={tick:{key:{'control':control['exact_endpoint_counters'][tick][key],
                                'sample':sample['exact_endpoint_counters'][tick][key]}
                  for key in cache_keys if control['exact_endpoint_counters'][tick][key]!=sample['exact_endpoint_counters'][tick][key]}
                  for tick in ['600','1200']}
    invariant_keys=['tick','audio_enabled','audio_ready','audio_error','commands','effects','music_starts',
                    'load_failures','underruns_total','unknown','cache_failures','prime_failures',
                    'max_asset_bytes','cache_capacity_bytes']
    require(all(key not in changes for changes in endpoint_changes.values() for key in invariant_keys),
            'Exact sound command coverage/configuration or failure counters differ')
    before=next(w for w in control['windows'] if w['first_tick']==600)
    after=next(w for w in sample['windows'] if w['first_tick']==600)
    debug_elf=BASE/'sample/build/CNINJA_R14_debug.elf';debug_raw=debug_elf.with_suffix('.raw')
    if debug_elf.exists():require(debug_raw.read_bytes()==sr,'DWARF sidecar is not byte-identical')
    profile=summarize(histogram,sample_elf,debug_elf if debug_elf.exists() else None)
    baseline=read(WORK/'host_tools/r15-windows-prefilter-integrated/benchmark_report.json')
    base_window=next(w for w in baseline['windows'] if w['first_tick']==600)
    report={'passed':True,'diagnostic_only':True,'full_audio_enabled':True,'source_revision':control['source_validity']['source_revision'],
        'control':control,'sample':sample,'profile':profile,'window':[600,1200],
        'identical_text_sha256':hashlib.sha256(cs['.text']['data']).hexdigest(),
        'raw_only_difference_address':hex(mode+3),'counter_bits':16,'bin_bytes':256,'sample_interval_frt_ticks':512,
        'sample_saturation_detected':False,'audio_cache_endpoint_differences':endpoint_changes,
        'control_sample_cache_history_identical':not any(endpoint_changes.values()),
        'interpretation':'Broad observed CPU-hotspot ranking of the instrumented full-audio c092 configuration; not exact production CPU shares or production CD/cache-cost attribution.',
        'production_cache_history_identical':False,
        'production_cache_effect':read(BASE/'production-cache-effect.json'),
        'debug_sidecar':read(BASE/'debug-sidecar-identity.json') if debug_elf.exists() else None,
        'paired_sampling_overhead':{k:{'control':before[k],'sample':after[k],'difference':after[k]-before[k],
            'percent':100*(after[k]/before[k]-1)} for k in ['elapsed_ms','logic_ms','video_ms']},
        'control_diagnostic_effect_vs_production':{k:{'production':base_window[k],'control':before[k],
            'difference':before[k]-base_window[k],'percent':100*(before[k]/base_window[k]-1)}
            for k in ['elapsed_ms','logic_ms','video_ms']},
        'counted_samples_per_emulated_second':sum(histogram)*1000/after['elapsed_ms'],
        'qualifications':[
          'Counts are observable master SH-2 PC shares, not inclusive CPU time.',
          'Full audio is enabled, but level15 cannot sample equal/higher interrupts or masked sections; VBlank music decoding is excluded.',
          'The handler cannot sample itself; rearm cost and periodic phase bias remain.',
          '256-byte boundary bins remain unresolved; DWARF midpoint rows are coarse estimates, not exact source attribution.',
          'Control and sample contain the same SDK profiler hooks and application layout; common instrumentation cost is reported separately.',
          'Main heap is unchanged; the pre-DMA allocator gap is smaller. All exact control/sample endpoint cache differences are retained and must be considered before attribution.',
          'Production cache history differs from the control. Common instrumentation representativeness is limited even if the paired cache counters are identical.',
          'No state was loaded/restored, no guest/ROM memory was patched, and no disc is a user deliverable.']}
    write(BASE/'sample_validation.json',sample);write(BASE/'profile_report.json',report)
    write(BASE/'histogram.json',{'bin_bytes':256,'counter_bits':16,'code_start':hex(CODE_START),'outside_index':BINS-1,'counts':list(histogram)})
    print(json.dumps({'passed':True,'total_samples':sum(histogram),'paired_sampling_overhead':report['paired_sampling_overhead'],
        'exact_symbol_groups':profile['exact_symbol_groups']},indent=2))

if __name__=='__main__':main()
