_native_hot_run:
	mov.l	r8,@-r15	!,
	mov.l	r9,@-r15	!,
	mov.l	r10,@-r15	!,
	mov.l	r11,@-r15	!,
	mov.l	r12,@-r15	!,
	mov	r4,r12	! opcode, opcode
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:88:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved())return 0;
	mov.l	.L448,r9	!, tmp1662
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:87: {
	mov.l	r13,@-r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:88:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved())return 0;
	mov.l	@(52,r9),r8	! cpu.cycles_remaining, remaining
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:87: {
	mov.l	r14,@-r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:88:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved())return 0;
	cmp/pl	r8	! remaining
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:87: {
	sts.l	pr,@-r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:88:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved())return 0;
	mov.l	.L449,r10	!, tmp1658
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:88:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved())return 0;
	bf.s	.L18		!
	add	#-48,r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:340:     if(native_slice_callbacks_trusted)
	mov.l	.L450,r1	!, tmp735
	mov.b	@r1,r1	! native_slice_callbacks_trusted, native_slice_callbacks_trusted
	tst	r1,r1	! native_slice_callbacks_trusted
	bf	.L400		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:344:     return execution_is_unobserved() && cpu.int_ack==interrupt_ack &&
	mov.l	.L451,r0	!, tmp772
	jsr	@r0	! tmp772
