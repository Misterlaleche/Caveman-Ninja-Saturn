! entry
.L4983:
	mov	r8,r3
	add	#112,r3
	mov.b	r0,@(2,r3)
	mov	r8,r13
	mov.b	r0,@(0,r3)
	mov	r8,r3
	add	#126,r3
	add	#64,r13
	mov.w	r0,@(2,r3)
	mov.w	r0,@(10,r3)
	mov.l	r0,@(40,r13)
	mov	r8,r0
	add	#96,r0
	mov.b	@(4,r0),r0
	tst	r0,r0
	bt.s	.L4066
	mov.l	@(20,r13),r3
	tst	r3,r3
	bt.s	.L4067
	mov	r13,r2
	mov.l	.L4406,r0
	jsr	@r0
	nop
	mov	r13,r2
	add	#124,r2
	tst	r0,r0
	bt.s	.L4068
	mov.l	@(52,r2),r1
	add	#-44,r1
	bra	.L4211
	mov.l	r1,@(52,r2)
	.align 1

! unstopped_zero_check
.L4066:
	tst	r3,r3
	bt	.L4070
	bra	.L4322
	nop

! unstopped_nonzero_CALL
.L4322:
	mov.l	.L4429,r0
	jsr	@r0
	nop
	tst	r0,r0
	bf	.L4976
	bra	.L4070
	nop

_check_interrupts.constprop.39:
	mov.l	r8,@-r15
	mov.l	r9,@-r15
	mov.l	r10,@-r15
	mov.l	.L4048,r10
	mov.l	r11,@-r15
	mov.l	@(20,r10),r8
	tst	r8,r8
	bt.s	.L4036
	sts.l	pr,@-r15
	mov.w	@(8,r10),r0
	extu.w	r0,r1
	mov	r8,r0
	cmp/eq	#7,r0
	bt.s	.L4045
	mov	r1,r0
	shlr8	r0
	and	#7,r0
	cmp/gt	r0,r8
	bt.s	.L4046
	movt	r9
	mov	r9,r0
.L4058:
	lds.l	@r15+,pr
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L4045:
	mov	r10,r0
	add	#16,r0
	mov.b	@(8,r0),r0
	extu.b	r0,r9
	tst	r9,r9
	bt.s	.L4058
	mov	r9,r0
.L4046:
	mov.l	.L4049,r1
	mov.l	@(0,r1),r1
	tst	r1,r1
	bt	.L4031
	mov.l	.L4052,r4
	jsr	@r1
	mov	#7,r5
.L4031:
	mov.l	.L4051,r11
	mov.l	@(60,r11),r0
	tst	r0,r0
	bt.s	.L4059
	mov	r8,r4
	mov.l	.L4052,r4
	jsr	@r0
	mov	r8,r5
	cmp/eq	#-1,r0
	bt.s	.L4032
	cmp/eq	#-2,r0
	bt.s	.L4034
	mov	#24,r4
	extu.b	r0,r4
.L4034:
	mov.l	.L4053,r1
	jsr	@r1
	shll8	r8
	mov.w	.L4054,r1
	mov.w	@(8,r10),r0
	and	r1,r0
	mov.l	.L4055,r1
	or	r8,r0
	mov.w	r0,@(8,r10)
	mov	#0,r0
	mov.b	r0,@(8,r1)
	mov.l	@(60,r11),r1
	tst	r1,r1
	bt	.L4047
.L4035:
	mov.l	.L4056,r1
	mov	#0,r0
	mov.b	r0,@(4,r1)
	mov	r9,r0
	lds.l	@r15+,pr
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L4036:
	mov	#0,r9
	mov	r9,r0
	lds.l	@r15+,pr
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L4032:
	mov	r8,r4
	.align 1
.L4059:
	bra	.L4034
	add	#24,r4
	.align 1
.L4047:
	bra	.L4035
	mov.l	r1,@(20,r10)
	.align 1
.L4054:
	.short	-1793
.L4057:
	.align 2
.L4048:
	.long	_cpu+64
.L4049:
	.long	_cpu+252
.L4052:
	.long	_cpu
.L4051:
	.long	_cpu+188
.L4053:
	.long	_m68k_exception.constprop.136
.L4055:
	.long	_cpu+80
.L4056:
	.long	_cpu+96
	.size	_check_interrupts.constprop.39, .-_check_interrupts.constprop.39
