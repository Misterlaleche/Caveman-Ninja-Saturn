_fuse_native_sprite_chain:
	mov.l	r8,@-r15	!,
	mov.l	r9,@-r15	!,
	mov.l	r10,@-r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_sprite_chain.inc:6:     unsigned completed=0;
	mov	#0,r10	!, completed
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_sprite_chain.inc:5: {
	mov.l	r11,@-r15	!,
	mov.l	r12,@-r15	!,
	mov.l	.L809,r11	!, tmp224
	mov.l	r13,@-r15	!,
	mov.l	r14,@-r15	!,
	mov.l	@(0,r11),r7	! cpu.pc, _3
	mov.w	.L810,r9	!,
	mov.w	.L811,r8	!,
	mov.w	.L812,r14	!,
	mov.w	.L813,r13	!,
	mov.w	.L814,r12	!,
	sts.l	pr,@-r15	!,
	.align 2
.L798:
	cmp/eq	r9,r7	! tmp180, _3
	bt.s	.L787		!
	cmp/hi	r9,r7	! tmp180, _3
	bf.s	.L806		!
	cmp/eq	r8,r7	! tmp225, _3
	bt.s	.L790		!
	cmp/hi	r8,r7	! tmp225, _3
	bf.s	.L807		!
	cmp/eq	r14,r7	! tmp226, _3
	bt.s	.L790		!
	cmp/eq	r13,r7	! tmp227, _3
