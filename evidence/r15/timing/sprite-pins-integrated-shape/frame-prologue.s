_frame:
	mov.l	r8,@-r15	!,
	mov.l	r9,@-r15	!,
	mov.l	r10,@-r15	!,
	mov.l	r11,@-r15	!,
	mov.l	r12,@-r15	!,
	mov.l	r13,@-r15	!,
	mov.l	r14,@-r15	!,
	mov.w	.L4606,r1	!,
	sts.l	pr,@-r15	!,
	sub	r1,r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/main.c:185:     uint32_t now = jo_get_ticks();
	mov.l	.L4623,r1	!,
	jsr	@r1
	nop	!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/main.c:186:     uint32_t elapsed = now - previous_ms;
	mov.l	.L4608,r1	!, tmp1680
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/main.c:186:     uint32_t elapsed = now - previous_ms;
	mov	r0,r7	! now, elapsed
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/cadence.h:11:     uint64_t phase = clock->phase + (uint64_t)elapsed_ms * 375u;
	mov.l	.L4617,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/cadence.h:11:     uint64_t phase = clock->phase + (uint64_t)elapsed_ms * 375u;
	clrt	
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/main.c:186:     uint32_t elapsed = now - previous_ms;
	mov.l	@r1,r2	! previous_ms, previous_ms
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/cadence.h:12:     uint32_t due = (uint32_t)(phase / 6439u);
	mov	#0,r6	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/main.c:187:     previous_ms = now;
	mov.l	r0,@r1	! now, previous_ms
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/main.c:186:     uint32_t elapsed = now - previous_ms;
	sub	r2,r7	! previous_ms, elapsed
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/main.c:188:     ++cn_stats.callbacks;
