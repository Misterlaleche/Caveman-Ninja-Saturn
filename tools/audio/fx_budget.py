"""Conservative copied-SCSP allocation proof for the public Jo PCM backend."""
COPIED_POOL_BYTES = 524288 - 4096 - 65568
CACHE_CAPACITY_BYTES = 131072
ALLOCATOR_HEADER_BYTES = 8
ALLOCATOR_SLACK_BYTES = 8


def aligned_bytes(asset):
    return (asset['bytes'] + 31) & ~31


def prove(assets, pool=COPIED_POOL_BYTES):
    """Every arrival must fit regardless of the positions of compatible voices.

    k active intervals leave at most k+1 gaps. Requiring active_bytes+(k+1)*N
    bytes guarantees a gap for N. Masks, rather than observed timing, bound the
    simultaneously active descriptors. Rounding to 32 dominates Jo's copy-4.
    """
    fx=[a for a in assets if a.get('kind','fx')=='fx']
    for a in fx:
        if (not 0<a['frames']<=65535 or a['bits'] not in (8,16) or
            a['bytes']!=a['frames']*(a['bits']//8) or not 8000<=a['rate']<=44100 or
            not a['voice_mask'] or a['voice_mask']&~0xf000 or
            aligned_bytes(a)+ALLOCATOR_HEADER_BYTES+ALLOCATOR_SLACK_BYTES>CACHE_CAPACITY_BYTES):
            raise ValueError('Invalid PCM slot/cache contract: %02X'%a['command'])
    subsets=[()]
    def visit(prefix,mask,start):
        if len(prefix)==4:return
        for i in range(start,len(fx)):
            a=fx[i]
            if a['voice_mask']&mask:continue
            row=prefix+(a,);subsets.append(row)
            visit(row,mask|a['voice_mask'],i+1)
    visit((),0,0)
    rows=[]
    for new in fx:
        compatible=[s for s in subsets if all(not a['voice_mask']&new['voice_mask'] for a in s)]
        witness=max(compatible,key=lambda s:sum(aligned_bytes(a) for a in s)+(len(s)+1)*aligned_bytes(new))
        bound=sum(aligned_bytes(a) for a in witness)+(len(witness)+1)*aligned_bytes(new)
        rows.append({'command':new['command'],'incoming_aligned_bytes':aligned_bytes(new),
            'other_commands':[a['command'] for a in witness],
            'other_active_bytes':sum(aligned_bytes(a) for a in witness),
            'required_pool_bytes':bound,'headroom_bytes':pool-bound})
    largest=max(subsets,key=lambda s:sum(aligned_bytes(a) for a in s))
    worst=max((r['required_pool_bytes'] for r in rows),default=0)
    if worst>pool:raise ValueError('Unsafe fragmented SCSP allocation: %d > %d'%(worst,pool))
    return {'copied_pool_bytes':pool,'worst_required_bytes':worst,'headroom_bytes':pool-worst,
        'subsets_enumerated':len(subsets),'max_live_aligned_bytes':sum(aligned_bytes(a) for a in largest),
        'max_live_commands':[a['command'] for a in largest],
        'max_simultaneous_channels':max(map(len,subsets)),'per_asset':rows}
