! entry
mov	r8,r3
	add	#112,r3
	mov.b	r0,@(2,r3)
	mov	r8,r2
	mov.b	r0,@(0,r3)
	mov	r8,r3
	add	#64,r2
	add	#126,r3
	mov.l	r0,@(40,r2)
	mov.w	r0,@(2,r3)
	mov.w	r0,@(10,r3)
	mov	r8,r0
	add	#96,r0
	mov.b	@(4,r0),r0
	tst	r0,r0
	bt.s	.L4059
	mov.l	@(20,r2),r4
	tst	r4,r4
	bt.s	.L4060
	mov	r4,r0
	cmp/eq	#7,r0
	bf	.L4960
	bra	.L4318
	mov	r8,r0

! unstopped_check
.L4059:
	tst	r4,r4
	bt.s	.L4064
	mov	r4,r0
	cmp/eq	#7,r0
	bf	.L4959
	bra	.L4319
	mov	r8,r0
.L4959:
	mov.b	@(8,r2),r0
	and	#7,r0
	cmp/ge	r4,r0
	movt	r0
.L4066:
	tst	r0,r0
	bf	.L4064

_service_interrupt.constprop.39:
	mov.l	r8,@-r15
	mov.l	r9,@-r15
	mov.l	.L4042,r1
	sts.l	pr,@-r15
	mov.l	@(0,r1),r1
	tst	r1,r1
	bt.s	.L4028
	mov	r4,r8
	mov.l	.L4045,r4
	jsr	@r1
	mov	#7,r5
.L4028:
	mov.l	.L4044,r9
	mov.l	@(60,r9),r0
	tst	r0,r0
	bt.s	.L4052
	mov	r8,r4
	mov.l	.L4045,r4
	jsr	@r0
	mov	r8,r5
	cmp/eq	#-1,r0
	bt.s	.L4029
	cmp/eq	#-2,r0
	bt	.L4033
	bra	.L4031
	extu.b	r0,r4
	.align 1
.L4029:
	mov	r8,r4
	.align 1
.L4052:
	add	#24,r4
.L4031:
	mov.l	.L4046,r1
	jsr	@r1
	shll8	r8
	mov.l	.L4047,r1
	mov.w	.L4048,r2
	mov.w	@(8,r1),r0
	and	r2,r0
	or	r8,r0
	mov	r1,r2
	add	#16,r2
	mov.w	r0,@(8,r1)
	mov	#0,r0
	mov.b	r0,@(8,r2)
	mov.l	@(60,r9),r2
	tst	r2,r2
	bt	.L4041
	mov.l	.L4050,r1
	mov.b	r0,@(4,r1)
	lds.l	@r15+,pr
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L4041:
	mov.l	r2,@(20,r1)
	mov.l	.L4050,r1
	mov.b	r0,@(4,r1)
	lds.l	@r15+,pr
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L4033:
	bra	.L4031
	mov	#24,r4
	.align 1
.L4048:
	.short	-1793
.L4051:
	.align 2
.L4042:
	.long	_cpu+252
.L4045:
	.long	_cpu
.L4044:
	.long	_cpu+188
.L4046:
	.long	_m68k_exception.constprop.136
.L4047:
	.long	_cpu+64
.L4050:
	.long	_cpu+96
	.size	_service_interrupt.constprop.39, .-_service_interrupt.constprop.39
