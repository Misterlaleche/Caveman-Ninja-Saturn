_board_fuse_step.lto_priv.154:
	mov.l	.L402,r1
	mov.l	.L403,r2
	mov.l	@(0,r1),r1
	extu.b	r1,r0
	mov.b	@(r0,r2),r2
	tst	r2,r2
	bt	.L391
	mov.w	.L404,r2
	cmp/eq	r2,r1
	bt.s	.L399
	add	#20,r2
	cmp/eq	r2,r1
	bt	.L399
	mov.w	.L405,r2
	mov.l	.L406,r3
	cmp/eq	r2,r1
	movt	r2
	cmp/eq	r3,r1
	movt	r3
	or	r3,r2
	tst	r2,r2
	bf	.L395
	mov.l	.L407,r2
	cmp/eq	r2,r1
	bt.s	.L395
	mov	#-9,r2
	mov.w	.L408,r3
	and	r1,r2
	cmp/eq	r3,r2
	mov.w	.L409,r3
	movt	r2
	cmp/eq	r3,r1
	movt	r3
	or	r3,r2
	tst	r2,r2
	bf	.L395
	mov.w	.L410,r2
	cmp/eq	r2,r1
	bt	.L395
.L391:
	rts	
	mov	#0,r0
	.align 1
.L395:
	mov.l	.L411,r0
	jmp	@r0
	nop
	.align 1
.L399:
	mov.l	.L412,r0
	jmp	@r0
	nop
	.align 1
.L404:
	.short	4424
.L405:
	.short	1156
.L408:
	.short	1094
.L409:
	.short	12948
.L410:
	.short	13040
.L413:
	.align 2
.L402:
	.long	_cpu+64
.L403:
	.long	_may_fuse.2008
.L406:
	.long	73236
.L407:
	.long	154916
.L411:
	.long	_fuse_native_iterations
.L412:
	.long	_fuse_poll_iterations
	.size	_board_fuse_step.lto_priv.154, .-_board_fuse_step.lto_priv.154
