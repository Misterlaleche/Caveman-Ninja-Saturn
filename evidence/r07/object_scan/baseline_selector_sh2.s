_board_fuse_step.lto_priv.154:
	mov.l	.L398,r1
	mov.w	.L399,r2
	mov.l	@(0,r1),r1
	cmp/eq	r2,r1
	bt.s	.L397
	add	#20,r2
	cmp/eq	r2,r1
	bt	.L397
	mov.w	.L400,r2
	mov.l	.L401,r3
	cmp/eq	r2,r1
	movt	r2
	cmp/eq	r3,r1
	movt	r3
	or	r3,r2
	tst	r2,r2
	bf	.L394
	mov.l	.L402,r2
	cmp/eq	r2,r1
	bt.s	.L394
	mov	#-9,r2
	mov.w	.L403,r3
	and	r1,r2
	cmp/eq	r3,r2
	mov.w	.L404,r3
	movt	r2
	cmp/eq	r3,r1
	movt	r3
	or	r3,r2
	tst	r2,r2
	bf	.L394
	mov.w	.L405,r2
	cmp/eq	r2,r1
	bt.s	.L394
	mov	#0,r0
	rts	
	nop
	.align 1
.L394:
	mov.l	.L406,r0
	jmp	@r0
	nop
	.align 1
.L397:
	mov.l	.L407,r0
	jmp	@r0
	nop
	.align 1
.L399:
	.short	4424
.L400:
	.short	1156
.L403:
	.short	1094
.L404:
	.short	12948
.L405:
	.short	13040
.L408:
	.align 2
.L398:
	.long	_cpu+64
.L401:
	.long	73236
.L402:
	.long	154916
.L406:
	.long	_fuse_native_iterations
.L407:
	.long	_fuse_poll_iterations
	.size	_board_fuse_step.lto_priv.154, .-_board_fuse_step.lto_priv.154
