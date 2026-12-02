! Exact final-link assembly excerpt; full assembly SHA-256: 386da5790d25fc11d947612bb581d59cb790e269ab4592b1bb8eaa8724e645f9
.L5760:
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:378:     cache_views[index] = (CacheView){.tag = tag, .valid = 1};
	mov.l	@(r0,r15),r0	! %sfp,
	mov	#0,r5	!,
	mov.w	.L5095,r6	!,
	mul.l	r6,r0	! tmp2954,
	mov.w	.L5096,r0	!,
	sts	macl,r9	!, tmp2953
	mov.l	@(r0,r15),r1	! %sfp,
	mov.l	.L5097,r0	!, tmp2958
	add	r1,r9	!, tmp2955
	jsr	@r0	! tmp2958
	mov	r9,r4	! tmp2955,
	mov.w	.L5098,r0	!,
	mov	#1,r1	!, tmp2970
	mov.l	r1,@(4,r9)	! tmp2970, cache_views[index_746].valid
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:70:         demand.words[i] = 0;
	mov	#0,r3	!, tmp2978
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:378:     cache_views[index] = (CacheView){.tag = tag, .valid = 1};
	mov.l	@(r0,r15),r2	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:379:     current_view = index;
	mov	#68,r0	!,
	mov.l	.L5099,r4	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:378:     cache_views[index] = (CacheView){.tag = tag, .valid = 1};
	mov.l	r2,@r9	!, cache_views[index_746].tag
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:380:     current_valid = 1;
	mov.l	.L5100,r2	!, tmp2972
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:379:     current_view = index;
	mov.l	@(r0,r15),r5	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:380:     current_valid = 1;
	mov.l	r1,@r2	! tmp2970, current_valid
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:381:     current_demands_valid = 1;
	mov.l	.L5101,r2	!, tmp2974
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:379:     current_view = index;
	mov.l	r5,@r4	!, current_view
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:381:     current_demands_valid = 1;
	mov.l	r1,@r2	! tmp2970, current_demands_valid
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:382:     pending_demands = 0;
	mov	#0,r2	!, tmp2977
	mov.l	.L5102,r1	!, tmp2976
	mov.l	r2,@r1	! tmp2977, pending_demands
	mov.l	.L5103,r2	!, ivtmp.1201
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:70:         demand.words[i] = 0;
	mov.w	.L5104,r1	!,
	.align 2
.L3747:
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:69:     for (unsigned int i = 0; i < sizeof(demand.words) / sizeof(demand.words[0]); ++i)
	dt	r1		! tmp5675
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:70:         demand.words[i] = 0;
	mov.l	r3,@r2	! tmp2978, MEM[base: _2503, offset: 0B]
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:69:     for (unsigned int i = 0; i < sizeof(demand.words) / sizeof(demand.words[0]); ++i)
	bf.s	.L3747		!
	add	#4,r2	!, ivtmp.1201
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:384:     ++cn_asset_stream_stats.active_views;
	mov.l	@(44,r15),r10	! %sfp,
	mov.l	@(32,r10),r1	! cn_asset_stream_stats.active_views, _910
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:384:     ++cn_asset_stream_stats.active_views;
	add	#1,r1	!, _911
	mov.l	r1,@(32,r10)	! _911, cn_asset_stream_stats.active_views
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:385:     if (cn_asset_stream_stats.active_views > cn_asset_stream_stats.peak_active_views)
	mov.l	@(32,r10),r2	! cn_asset_stream_stats.active_views, _912

.L5104:
	.short	1024
.L5103:
	.long	_demand.lto_priv.263

! Reset clear
	add	#1,r0	!, i
	mov.l	.L7207,r2	!, ivtmp.1682
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:70:         demand.words[i] = 0;
	mov	#0,r3	!, tmp2285
	mov.w	.L7208,r1	!,
	.align 2
.L6576:
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:69:     for (unsigned int i = 0; i < sizeof(demand.words) / sizeof(demand.words[0]); ++i)
	dt	r1		! tmp3270
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:70:         demand.words[i] = 0;
	mov.l	r3,@r2	! tmp2285, MEM[base: _155, offset: 0B]
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-demand-clear/assets.c:69:     for (unsigned int i = 0; i < sizeof(demand.words) / sizeof(demand.words[0]); ++i)
	bf.s	.L6576		!
	add	#4,r2	!, ivtmp.1682
	mov.l	.L7209,r1	!,
.L7208:
	.short	1024
.L7207:
	.long	_demand.lto_priv.263
