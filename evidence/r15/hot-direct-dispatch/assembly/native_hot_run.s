_native_hot_run:
	mov.l	r8,@-r15	!,
	mov.l	r9,@-r15	!,
	mov.l	r10,@-r15	!,
	mov.l	r11,@-r15	!,
	mov.l	r12,@-r15	!,
	mov	r4,r12	! opcode, opcode
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:100:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved() ||
	mov.l	.L2314,r9	!, tmp1400
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:99: {
	mov.l	r13,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:100:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved() ||
	mov.l	@(52,r9),r10	! cpu.cycles_remaining, remaining
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:99: {
	mov.l	r14,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:100:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved() ||
	cmp/pl	r10	! remaining
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:99: {
	sts.l	pr,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:100:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved() ||
	mov.l	.L2315,r11	!, tmp1402
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:100:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved() ||
	bf.s	.L1934		!
	add	#-52,r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:340:     if(native_slice_callbacks_trusted)
	mov.l	.L2316,r1	!, tmp600
	mov.b	@r1,r1	! native_slice_callbacks_trusted, native_slice_callbacks_trusted
	tst	r1,r1	! native_slice_callbacks_trusted
	bf	.L2284		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:344:     return execution_is_unobserved() && cpu.int_ack==interrupt_ack &&
	mov.l	.L2317,r0	!, tmp637
	jsr	@r0
	nop	! tmp637
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:346:         !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	tst	r0,r0	! _736
	bt.s	.L2556		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:344:     return execution_is_unobserved() && cpu.int_ack==interrupt_ack &&
	mov.l	@(60,r9),r2	! cpu.int_ack, cpu.int_ack
	mov.l	.L2318,r1	!, tmp640
	cmp/eq	r1,r2	! tmp640, cpu.int_ack
	bt	.L2285		!
.L1934:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:101:        ((uintptr_t)program&1u))return 0;
	mov	#0,r0	!, <retval>
.L2556:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:341: }
	add	#52,r15	!,
	lds.l	@r15+,pr	!,
	mov.l	@r15+,r14	!,
	mov.l	@r15+,r13	!,
	mov.l	@r15+,r12	!,
	mov.l	@r15+,r11	!,
	mov.l	@r15+,r10	!,
	mov.l	@r15+,r9	!,
	rts		
	mov.l	@r15+,r8	!,
	.align 1
.L2284:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov.l	@(32,r9),r1	! cpu.model, cpu.model
	tst	r1,r1	! cpu.model
	bf.s	.L2556		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:316:     return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
	mov	r11,r2	! tmp1402, tmp607
	add	#96,r2	!, tmp607
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:316:     return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
	mov.b	@(4,r2),r0	!, tmp607,
	tst	r0,r0	! cpu.stopped
	bf.s	.L2556		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:316:     return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
	mov.b	@(5,r2),r0	!, tmp607, cpu.trace_pending
	tst	r0,r0	! cpu.trace_pending
	bf.s	.L2556		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov	r11,r2	! tmp1402, tmp615
	add	#64,r2	!, tmp615
	mov.w	@(8,r2),r0	!, tmp615, tmp1482
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:316:     return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
	cmp/pz	r0	! tmp1482
	bf.s	.L1934		!
	extu.w	r0,r1	!, _752
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov	r11,r0	! tmp1402, tmp619
	add	#80,r0	!, tmp619
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov.b	@(8,r0),r0	!, tmp619, cpu.nmi_pending
	tst	r0,r0	! cpu.nmi_pending
	bf.s	.L2556		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:318:        cpu.irq_level<=(int)((cpu.sr>>8)&7u);
	mov	r1,r0	! _752, tmp624
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov.l	@(20,r2),r1	! cpu.irq_level, cpu.irq_level
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:318:        cpu.irq_level<=(int)((cpu.sr>>8)&7u);
	shlr8	r0	!, tmp624
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:318:        cpu.irq_level<=(int)((cpu.sr>>8)&7u);
	and	#7,r0	!, tmp627
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	cmp/gt	r0,r1	! tmp627, cpu.irq_level
	bt.s	.L2556		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:342:             !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	mov	r2,r7	!,
	add	#64,r7	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:341:         return native_cpu_state_is_unobserved() &&
	mov.b	@(7,r7),r0	!,, cpu.operand_program_space
	tst	r0,r0	! cpu.operand_program_space
	bf.s	.L1934		!
	mov.l	r7,@(12,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:342:             !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	mov.l	@(12,r15),r1	! %sfp,
.L2555:
	mov.b	@(6,r1),r0	!,, cpu.fault_bus_word_valid
	tst	r0,r0	! cpu.fault_bus_word_valid
	bf.s	.L2556		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:101:        ((uintptr_t)program&1u))return 0;
	mov.l	.L2319,r3	!, tmp1403
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:101:        ((uintptr_t)program&1u))return 0;
	mov.l	@r3,r0	! program, program
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:100:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved() ||
	tst	#1,r0	!, program
	bf.s	.L1934		!
	mov	#0,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:102:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	.L2320,r8	!, tmp1398
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:104:     unsigned retired=0,last_valid=cpu.fault_pc_valid;
	mov.l	@(12,r15),r7	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:103:     u16 last_ir=cpu.ir;
	mov.w	@(10,r8),r0	!, tmp1398, cpu.ir
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:102:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	@(4,r8),r5	! cpu.ppc,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:103:     u16 last_ir=cpu.ir;
	extu.w	r0,r0	! cpu.ir,
	mov.l	r0,@(16,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:102:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	@(0,r8),r14	! cpu.pc, pc
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:104:     unsigned retired=0,last_valid=cpu.fault_pc_valid;
	mov.b	@(2,r7),r0	!,, cpu.fault_pc_valid
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:102:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	@(56,r8),r4	! cpu.fault_pc, fault
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:104:     unsigned retired=0,last_valid=cpu.fault_pc_valid;
	mov.l	r1,@(4,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:102:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	r5,@(8,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:104:     unsigned retired=0,last_valid=cpu.fault_pc_valid;
	extu.b	r0,r5	! cpu.fault_pc_valid, last_valid
.L2040:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:113:         switch(opcode>>12){
	mov	r12,r1	! opcode, _7
	shlr8	r1	!, _7
	shlr2	r1	!, _7
	shlr2	r1	!, _7
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:113:         switch(opcode>>12){
	mov	#7,r2	!, tmp671
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:107:         u32 next=pc+2u,next_fault=fault;
	mov	r14,r13	! pc, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:113:         switch(opcode>>12){
	cmp/hi	r2,r1	! tmp671, _7
	bt.s	.L1937		!
	add	#2,r13	!, target
	mov	r1,r6	! _7,
	mova	.L1939,r0	!
	add	r6,r6	!
	mov.w	@(r0,r6),r2	!, tmp673
	braf	r2
	nop	! tmp673
.L1940:
.L2321:
	.align 2
.L2314:
	.long	_cpu+188
.L2315:
	.long	_cpu
.L2316:
	.long	_native_slice_callbacks_trusted.lto_priv.215
.L2317:
	.long	_execution_is_unobserved.lto_priv.226
.L2318:
	.long	_interrupt_ack.lto_priv.183
.L2319:
	.long	_program.lto_priv.219
.L2320:
	.long	_cpu+64
	.align 2
.L1939:
	.word	.L1944-.L1940
	.word	.L1943-.L1940
	.word	.L1943-.L1940
	.word	.L1943-.L1940
	.word	.L1942-.L1940
	.word	.L1941-.L1940
	.word	.L1941-.L1940
	.word	.L1938-.L1940
	.align 1
.L2285:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:345:         !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
	mov.l	.L2322,r1	!, tmp643
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:344:     return execution_is_unobserved() && cpu.int_ack==interrupt_ack &&
	mov.l	@(12,r1),r2	! cpu.reset_cb, cpu.reset_cb
	tst	r2,r2	! cpu.reset_cb
	bf.s	.L2556		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:345:         !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
	mov.l	@(16,r1),r2	! cpu.tas_cb, cpu.tas_cb
	tst	r2,r2	! cpu.tas_cb
	bf	.L2556		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:345:         !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
	mov.l	@(20,r1),r1	! cpu.illg_cb, cpu.illg_cb
	tst	r1,r1	! cpu.illg_cb
	bf	.L2556		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:346:         !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	mov.l	.L2323,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:345:         !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
	mov.b	@(7,r2),r0	!,, cpu.operand_program_space
	tst	r0,r0	! cpu.operand_program_space
	bf.s	.L1934		!
	mov.l	r2,@(12,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/board.c:342:             !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	bra	.L2555	!
	mov.l	@(12,r15),r1	! %sfp,
	.align 1
.L1941:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:187:             if(dbcc && (opcode&0xf0f8u)!=0x50c8u)goto hot_done;
	mov	r1,r0	! _7,
	cmp/eq	#5,r0	!,
	bf.s	.L2554		!
	mov	r12,r0	! opcode, tmp1322
	bra	.L2286
	nop	!
.L2554:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:188:             unsigned condition=(opcode>>8)&15u;
	shlr8	r0	!, tmp1322
	and	#15,r0	!, tmp1322
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:189:             unsigned wide=dbcc || !(opcode&255u);
	extu.b	r12,r1	! opcode, opcode
	tst	r1,r1	! opcode
	bt.s	.L2553		!
	mov.l	r0,@(24,r15)	! tmp1322, %sfp
	bra	.L2287	!
	mov.l	r13,@(20,r15)	! target, %sfp
.L2553:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2324,r1	!,
	cmp/hs	r14,r1	! pc,
	bf.s	.L1937		!
	mov	r14,r1	! pc, tmp1441
	shlr	r1		! tmp1441
	bt.s	.L2557		!
	mov.l	@(4,r15),r1	! %sfp,
	bra	.L2288	!
	mov	r14,r0	! pc,
	.align 2
.L1937:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:337:     if(!retired)return 0;
	mov.l	@(4,r15),r1	! %sfp,
	.align 2
.L2557:
	tst	r1,r1	!
	bf.s	.L2551		!
	mov.l	@(12,r15),r1	! %sfp,
	bra	.L2556	!
	mov	#0,r0	!, <retval>
.L2551:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	@(16,r15),r0	! %sfp,
	mov.w	r0,@(10,r8)	!,, tmp1398
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	mov	r5,r0	! last_valid, tmp1272
	and	#1,r0	!, tmp1272
	mov.b	r0,@(2,r1)	! tmp1272,,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	mov	#0,r0	!, tmp1275
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_kernels.inc:17:     cpu.fault_program_access=false;cpu.fault_valid=false;cpu.group0_fault=false;
	mov.l	.L2325,r1	!, tmp1277
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	@(8,r15),r2	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_kernels.inc:17:     cpu.fault_program_access=false;cpu.fault_valid=false;cpu.group0_fault=false;
	mov.w	r0,@(2,r1)	! tmp1275,, tmp1277
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	r2,@(4,r8)	!, cpu.ppc
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	mov	r1,r2	! tmp1277, tmp1285
	add	#-30,r2	!, tmp1285
	mov.w	r0,@(16,r2)	! tmp1275,, tmp1285
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	add	#-14,r1	!, tmp1289
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:339:     board_native_hot_control_instructions+=retired;
	mov.l	.L2326,r2	!, tmp1292
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_kernels.inc:17:     cpu.fault_program_access=false;cpu.fault_valid=false;cpu.group0_fault=false;
	mov.w	r0,@(24,r1)	! tmp1275,, tmp1289
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:339:     board_native_hot_control_instructions+=retired;
	mov.l	@(4,r15),r7	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	mov.b	r0,@(2,r1)	! tmp1278,, tmp1289
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:339:     board_native_hot_control_instructions+=retired;
	mov.l	@r2,r1	! board_native_hot_control_instructions, board_native_hot_control_instructions
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	mov.l	r0,@(40,r8)	! tmp1275, cpu.exception_thrown
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:339:     board_native_hot_control_instructions+=retired;
	add	r7,r1	!, tmp1294
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:340:     return 1;
	mov	#1,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	r14,@(0,r8)	! pc, cpu.pc
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	r10,@(52,r9)	! remaining, cpu.cycles_remaining
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	mov.l	r4,@(56,r8)	! fault, cpu.fault_pc
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:339:     board_native_hot_control_instructions+=retired;
	mov.l	r1,@r2	! tmp1294, board_native_hot_control_instructions
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:341: }
	add	#52,r15	!,
	lds.l	@r15+,pr	!,
	mov.l	@r15+,r14	!,
	mov.l	@r15+,r13	!,
	mov.l	@r15+,r12	!,
	mov.l	@r15+,r11	!,
	mov.l	@r15+,r10	!,
	mov.l	@r15+,r9	!,
	rts		
	mov.l	@r15+,r8	!,
.L2327:
	.align 2
.L2322:
	.long	_cpu+252
.L2323:
	.long	_cpu+128
.L2324:
	.long	786428
.L2325:
	.long	_cpu+126
.L2326:
	.long	_board_native_hot_control_instructions
	.align 1
.L1942:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:128:             if(opcode==0x4e75u){
	mov.w	.L2329,r1	!,
	cmp/eq	r1,r12	! tmp719, opcode
	bf	.L2550		!
	bra	.L2289	!
	mov.l	@(60,r11),r6	! cpu.a_regs[7].l, sp
.L2550:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:137:             if(opcode==0x4e71u)break;
	mov.w	.L2330,r1	!,
	cmp/eq	r1,r12	! tmp748, opcode
	bf	.L2549		!
	bra	.L2063	!
	mov	#4,r2	!,
.L2549:
	mov.w	.L2331,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:138:             if((opcode&0xffc0u)!=0x4e80u && (opcode&0xffc0u)!=0x4ec0u &&
	mov.w	.L2337,r2	!,
	and	r12,r1	! opcode, tmp751
	mov.l	r1,@(20,r15)	! tmp751, %sfp
	mov	#-128,r1	!, tmp753
	and	r12,r1	! opcode, tmp756
	cmp/eq	r2,r1	! tmp755, tmp756
	bt.s	.L2574		!
	mov	r12,r0	! opcode, tmp761
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:138:             if((opcode&0xffc0u)!=0x4e80u && (opcode&0xffc0u)!=0x4ec0u &&
	mov.w	.L2335,r1	!,
	mov.l	@(20,r15),r0	! %sfp,
	cmp/eq	r1,r0	! tmp759,
	bf.s	.L1937		!
	mov	r12,r0	! opcode, tmp761
.L2574:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:141:                 unsigned mode=(opcode>>3)&7u,reg=opcode&7u;
	shlr2	r0	!, tmp761
	shlr	r0		! tmp761
	mov	#7,r1	!, _431
	and	r0,r1	! tmp761, _431
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:145:                 if(mode==2u){address=cpu.a_regs[reg].l;index=0;}
	mov	r1,r0	! _431,
	mov	#7,r2	!, _430
	cmp/eq	#2,r0	!,
	bf.s	.L2548		!
	and	r12,r2	! opcode, _430
	bra	.L2290	!
	mov	r2,r7	! _430, tmp1478
.L2548:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:147:                     if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))goto hot_done;
	mov	r1,r6	! _431, tmp770
	add	#-5,r6	!, tmp770
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:147:                     if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))goto hot_done;
	mov	#2,r7	!, tmp765
	cmp/hi	r7,r6	! tmp765, tmp770
	bt.s	.L1937		!
	cmp/eq	#7,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:147:                     if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))goto hot_done;
	mov	#3,r6	!, tmp776
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:147:                     if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))goto hot_done;
	movt	r7		! _33
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:147:                     if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))goto hot_done;
	cmp/hi	r6,r2	! tmp776, _430
	bf.s	.L2082		!
	tst	r7,r7	! _33
	bf	.L1937		!
.L2082:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:148:                     unsigned bytes=mode==7u && reg==1u?6u:4u;
	mov	r2,r0	! _430,
	cmp/eq	#1,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:148:                     unsigned bytes=mode==7u && reg==1u?6u:4u;
	movt	r6		! tmp1477
	mov	r7,r0	! _33,
	and	r6,r0	! tmp1477,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:148:                     unsigned bytes=mode==7u && reg==1u?6u:4u;
	tst	r6,r7	! tmp1477, _33
	mov	#6,r6	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:148:                     unsigned bytes=mode==7u && reg==1u?6u:4u;
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:148:                     unsigned bytes=mode==7u && reg==1u?6u:4u;
	bf.s	.L1956		!
	mov.l	r6,@(28,r15)	!, %sfp
	mov	#4,r0	!,
	mov.l	r0,@(28,r15)	!, %sfp
.L1956:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r14,r0	! pc,
	tst	#1,r0	!,
	bf.s	.L1937		!
	mov.l	@(28,r15),r6	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2334,r0	!, tmp783
	sub	r6,r0	!, tmp782
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	cmp/hi	r0,r14	! tmp782, pc
	bt.s	.L1937		!
	mov	#40,r6	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:150:                     u16 ext=native_hot_rom_word(program+pc+2u);
	mov.l	@r3,r0	! program,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	add	r15,r6	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:150:                     u16 ext=native_hot_rom_word(program+pc+2u);
	mov.l	r0,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov.w	@(r0,r13),r0	! MEM[(const NativeHotRomWord * {ref-all})_41],
	mov.w	r0,@r6	!, %sfp
	extu.w	r0,r6	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:151:                     next=pc+bytes;
	mov.l	@(28,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov.l	r6,@(36,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:151:                     next=pc+bytes;
	add	r14,r0	! pc,
	mov.l	r0,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:152:                     if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	mov	r1,r0	! _431,
	cmp/eq	#5,r0	!,
	bf.s	.L2547		!
	tst	r2,r2	! _430
	bra	.L2291	!
	mov	r2,r7	! _430, tmp1475
.L2547:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:153:                     else if(mode==7u && reg==0u){address=(u32)(s32)(s16)ext;index=3;}
	bf.s	.L2424		!
	tst	r7,r7	! _33
	bf.s	.L2546		!
	mov	#40,r0	!,
.L2424:
	bra	.L1958	!
	mov.l	@(24,r15),r6	! %sfp,
.L2546:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:153:                     else if(mode==7u && reg==0u){address=(u32)(s32)(s16)ext;index=3;}
	mov.w	@(r0,r15),r6	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:153:                     else if(mode==7u && reg==0u){address=(u32)(s32)(s16)ext;index=3;}
	mov	#3,r0	!,
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:153:                     else if(mode==7u && reg==0u){address=(u32)(s32)(s16)ext;index=3;}
	exts.w	r6,r7	!, address
	.align 2
.L1954:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:167:                 if(!lea){
	mov.w	.L2335,r6	!,
	mov.l	@(20,r15),r0	! %sfp,
	cmp/eq	r6,r0	! tmp825,
	bf	.L2545		!
	bra	.L1965	!
	mov	r12,r0	! opcode, tmp1301
.L2545:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2336,r6	!, tmp830
	cmp/hi	r6,r7	! tmp830, address
	bt.s	.L2426		!
	mov	r7,r6	! address, tmp1469
	shlr	r6		! tmp1469
	bt.s	.L2426		!
	mov	#-64,r6	!, tmp837
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:169:                     if(call){
	mov.w	.L2337,r0	!,
	and	r12,r6	! opcode, tmp840
	cmp/eq	r0,r6	! tmp839, tmp840
	bt	.L2543		!
	bra	.L1966	!
	mov.l	@(24,r15),r0	! %sfp,
.L2543:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:170:                         u32 sp=cpu.a_regs[7].l-4u;
	mov.l	@(60,r11),r6	! cpu.a_regs[7].l, _71
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:170:                         u32 sp=cpu.a_regs[7].l-4u;
	mov	r6,r0	! _71,
	add	#-4,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	tst	#1,r0	!,
	bf.s	.L2426		!
	mov.l	r0,@(20,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.l	.L2338,r0	!,
	add	r0,r6	!, _450
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.w	.L2339,r0	!,
	cmp/hi	r0,r6	!, _450
	bt.s	.L2426		!
	shlr	r6		! _73
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:173:                         cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	.L2340,r5	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:173:                         cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	@(20,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:173:                         cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	add	r5,r6	!, tmp847
	mov.l	.L2341,r5	!, tmp846
	add	r6,r6	! tmp848
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:173:                         cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	r0,@(60,r11)	!, cpu.a_regs[7].l
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:173:                         cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	add	r5,r6	! tmp846, tmp849
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:173:                         cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	@(28,r15),r5	! %sfp, tmp850
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:173:                         cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	@(28,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:173:                         cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	shlr16	r5	!, tmp850
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:173:                         cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	r5,@r6	! tmp850, MEM[(u16 *)&board].ram
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:173:                         cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	r0,@(2,r6)	!,, tmp849
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:180:                 cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.l	@(24,r15),r0	! %sfp,
	mov.l	.L2342,r6	!, tmp855
	mov.b	@(r0,r6),r6	! jump_cost,
	extu.b	r6,r6	! tmp857, tmp856
	add	#8,r6	!, tmp856
	mov.l	r6,@(24,r15)	! tmp856, %sfp
.L2044:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:181:                 next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	mov	r1,r0	! _431,
	cmp/eq	#7,r0	!,
	bf	.L1967		!
	bra	.L2292	!
	tst	r2,r2	! _430
.L1967:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:181:                 next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	mov	r13,r4	! target, fault
.L2571:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:182:                 valid=1;
	mov	#1,r5	!, last_valid
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:181:                 next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	mov	r7,r13	! address, target
	.align 2
.L1950:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:330:         pc=next;remaining-=cost;++retired;
	mov.l	@(4,r15),r7	! %sfp,
	.align 2
.L2569:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:330:         pc=next;remaining-=cost;++retired;
	mov.l	@(24,r15),r2	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:330:         pc=next;remaining-=cost;++retired;
	add	#1,r7	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:330:         pc=next;remaining-=cost;++retired;
	sub	r2,r10	!, remaining
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:333:         if(remaining<=0 || native_dispatch_entry(pc) || !native_hot_rom(pc,2))break;
	cmp/pl	r10	! remaining
	bf.s	.L2079		!
	mov.l	r7,@(4,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_dispatch.inc:212:     if(pc>=0x46038u)return 0;
	mov.l	.L2343,r1	!, tmp1229
	cmp/hi	r1,r13	! tmp1229, target
	bt	.L2039		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_dispatch.inc:213:     unsigned page=native_dispatch_pages[pc>>8];
	mov.l	.L2344,r1	!, tmp1231
	mov	r13,r0	! target, tmp1232
	shlr8	r0	!, tmp1232
	mov.b	@(r0,r1),r1	! native_dispatch_pages,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r13,r0	! target, tmp1235
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	extu.b	r1,r2	!, tmp1237
	mov.l	.L2345,r1	!, tmp1230
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r0	!, tmp1235
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shll2	r2	!, tmp1237
	shll2	r2	!, tmp1237
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r0	!, tmp1235
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	and	#15,r0	!, tmp1236
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	bra	.L2328	!
	add	r2,r1	! tmp1237, tmp1238
	.align 1
.L2329:
	.short	20085
.L2330:
	.short	20081
.L2331:
	.short	-3648
.L2337:
	.short	20096
.L2335:
	.short	16832
.L2339:
	.short	16380
.L2340:
	.short	16400
.L2346:
	.align 2
.L2334:
	.long	786432
.L2336:
	.long	786430
.L2338:
	.long	-1589252
.L2341:
	.long	_board
.L2342:
	.long	_jump_cost.6876
.L2343:
	.long	286775
.L2344:
	.long	_native_dispatch_pages
.L2345:
	.long	_native_dispatch_entries
	.align 1
.L2328:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov.b	@(r0,r1),r2	! native_dispatch_entries, tmp1447
	mov	r13,r0	! target, tmp1241
	mov.l	.L2347,r1	!, tmp1240
	and	#15,r0	!, tmp1241
	mov.b	@(r0,r1),r1	! bit, tmp1446
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:333:         if(remaining<=0 || native_dispatch_entry(pc) || !native_hot_rom(pc,2))break;
	tst	r1,r2	! tmp1446, tmp1447
	bf	.L2079		!
.L2039:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2348,r1	!, tmp1250
	cmp/hi	r1,r13	! tmp1250, target
	bt	.L2079		!
	mov	r13,r1	! target, tmp1445
	shlr	r1		! tmp1445
	bt	.L2079		!
	bra	.L2293	!
	mov.l	@r3,r1	! program, program
.L2079:
	mov.l	r14,@(8,r15)	! pc, %sfp
	mov	r13,r14	! target, pc
	mov.l	r12,@(16,r15)	! opcode, %sfp
.L2426:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:337:     if(!retired)return 0;
	bra	.L2557	!
	mov.l	@(4,r15),r1	! %sfp,
	.align 1
.L1943:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:225:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
	mov	r12,r0	! opcode, tmp935
	shlr2	r0	!, tmp935
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:228:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	mov	r12,r2	! opcode, tmp939
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:225:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
	shlr	r0		! tmp935
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:228:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr2	r2	!, tmp939
	and	#7,r0	!, tmp935
	shlr2	r2	!, tmp939
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:228:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	mov	#7,r6	!,
	mov.l	r0,@(20,r15)	! tmp935, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:228:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr2	r2	!, tmp939
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:225:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
	mov	r12,r0	! opcode,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:228:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	and	r6,r2	!, dmode
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:225:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
	and	#7,r0	!,
	mov.l	r0,@(36,r15)	!, %sfp
	mov	r2,r0	! dmode,
	cmp/eq	#5,r0	!,
	mov	#-1,r7	!, tmp944
	negc	r7,r7	! tmp944, tmp943
	mov	#2,r6	!, tmp947
	cmp/hi	r6,r2	! tmp947, dmode
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:229:                 size=top==1u?1u:top==3u?2u:4u;
	mov	r1,r0	! _7,
	movt	r6		! tmp1466
	cmp/eq	#1,r0	!,
	bf.s	.L2540		!
	and	r6,r7	! tmp1466, _81
	bra	.L1976	!
	tst	r7,r7	! _81
.L2540:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:229:                 size=top==1u?1u:top==3u?2u:4u;
	cmp/eq	#3,r0	!,
	bf	.L2539		!
	bra	.L1977	!
	mov	#2,r0	!,
.L2539:
	mov	#4,r0	!,
	mov.l	r0,@(28,r15)	!, %sfp
.L1978:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:233:                 if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
	tst	r7,r7	! _81
	bt.s	.L2575		!
	mov.l	@(20,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:233:                 if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
	mov	r2,r0	! dmode,
	cmp/eq	#7,r0	!,
	bf	.L2426		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:234:                     !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
	mov	r12,r1	! opcode, tmp958
	shlr8	r1	!, tmp958
	shlr	r1		! tmp958
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:234:                     !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
	mov	r1,r0	! tmp961,
	and	#7,r0	!,
	cmp/eq	#1,r0	!,
	bf.s	.L2426		!
	mov.l	@(20,r15),r0	! %sfp,
.L2575:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:254:             if(mode==0u)value=cpu.d_regs[reg].l;
	tst	r0,r0	!
	bf.s	.L2538		!
	mov.l	@(20,r15),r0	! %sfp,
	bra	.L2294	!
	mov	#4,r1	!,
.L2538:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:255:             else if(mode==1u)value=cpu.a_regs[reg].l;
	cmp/eq	#1,r0	!,
	bt	.L2537		!
	bra	.L1992	!
	mov	#4,r2	!,
.L2537:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:255:             else if(mode==1u)value=cpu.a_regs[reg].l;
	mov.l	@(36,r15),r0	! %sfp, tmp1464
	mov	#4,r1	!,
	mov.l	r1,@(24,r15)	!, %sfp
	shll2	r0	!, tmp1464
	add	r11,r0	! tmp1402, tmp1465
	mov.l	@(32,r0),r2	! cpu.a_regs[reg_631].l, high
	mov	#7,r7	!, kind
	mov	#0,r6	!, source
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:286:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	@(28,r15),r0	! %sfp,
	mov.l	r4,@(36,r15)	! fault, %sfp
.L2562:
	cmp/eq	#2,r0	!,
	mov	#0,r0	!,
	bf.s	.L2017		!
	mov.l	r0,@(44,r15)	!, %sfp
	bra	.L2558	!
	mov	#2,r0	!,
.L2017:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:287:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.l	.L2349,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:286:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov	#-1,r1	!, _993
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:255:             else if(mode==1u)value=cpu.a_regs[reg].l;
	mov.l	r2,@(32,r15)	! high, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:287:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	bra	.L2010	!
	mov.l	r0,@(40,r15)	!, %sfp
.L2350:
	.align 2
.L2347:
	.long	_bit.6780
.L2348:
	.long	786430
.L2349:
	.long	-2147483648
	.align 1
.L1944:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:117:             if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)kind=HOT_BTST;
	mov.w	.L2352,r2	!,
	mov	#-64,r1	!, tmp677
	and	r12,r1	! opcode, tmp680
	cmp/eq	r2,r1	! tmp679, tmp680
	bt	.L2435		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:117:             if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)kind=HOT_BTST;
	mov.w	.L2353,r1	!,
	mov.w	.L2354,r2	!,
	and	r12,r1	! opcode, tmp686
	cmp/eq	r2,r1	! tmp685, tmp686
	bf	.L2535		!
.L2435:
	bra	.L1946	!
	mov	r12,r0	! opcode, tmp931
.L2535:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:118:             else if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)kind=HOT_CMPI;
	mov.w	.L2355,r1	!,
	mov.w	.L2356,r2	!,
	and	r12,r1	! opcode, tmp692
	cmp/eq	r2,r1	! tmp691, tmp692
	bf.s	.L2426		!
	mov	r12,r0	! opcode, tmp697
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:118:             else if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)kind=HOT_CMPI;
	mov.w	.L2357,r1	!,
	and	#192,r0	!, tmp697
	cmp/eq	r1,r0	! tmp696, tmp697
	bt.s	.L2426		!
	mov	r12,r0	! opcode, tmp923
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:225:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
	shlr2	r0	!, tmp923
	shlr	r0		! tmp923
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:225:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
	and	#7,r0	!, tmp923
	mov.l	r0,@(20,r15)	! tmp923, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:225:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
	mov	r12,r0	! opcode,
	and	#7,r0	!,
	mov.l	r0,@(36,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:118:             else if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)kind=HOT_CMPI;
	mov	#9,r7	!, kind
.L1975:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:237:                 if(mode==1u || (mode==7u && reg!=1u))goto hot_done;
	mov.l	@(20,r15),r0	! %sfp,
	cmp/eq	#1,r0	!,
	bt.s	.L2436		!
	cmp/eq	#7,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:237:                 if(mode==1u || (mode==7u && reg!=1u))goto hot_done;
	mov.l	@(36,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:237:                 if(mode==1u || (mode==7u && reg!=1u))goto hot_done;
	movt	r1		! prephitmp_259
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:237:                 if(mode==1u || (mode==7u && reg!=1u))goto hot_done;
	cmp/eq	#1,r0	!,
	bt.s	.L2083		!
	tst	r1,r1	! prephitmp_259
	bf	.L2436		!
.L2083:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:238:                 if(kind==HOT_BTST){
	mov	r7,r0	! kind,
	cmp/eq	#8,r0	!,
	bf	.L2534		!
	bra	.L2295	!
	mov.l	@(20,r15),r0	! %sfp,
.L2534:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:246:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov	r12,r1	! opcode, tmp984
	shlr2	r1	!, tmp984
	shlr2	r1	!, tmp984
	shlr2	r1	!, tmp984
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:246:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov	r1,r0	! tmp984,
	mov	#3,r2	!, _636
	tst	#3,r0	!,
	bf.s	.L2533		!
	and	r1,r2	! tmp984, _636
	bra	.L2068	!
	mov	#1,r0	!,
.L2533:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:246:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov	r2,r0	! _636,
	cmp/eq	#1,r0	!,
	bf	.L2532		!
	bra	.L2296	!
	mov	#2,r0	!,
.L2532:
	mov	#4,r0	!,
	mov.l	r0,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:247:                     unsigned bytes=size==4u?4u:2u;
	mov	#4,r1	!, _299
.L1987:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r13,r0	! target,
	tst	#1,r0	!,
	bf	.L2436		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2359,r2	!, tmp990
	sub	r1,r2	! _299, tmp989
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	cmp/hi	r2,r13	! tmp989, target
	bt.s	.L2436		!
	add	r1,r13	! _299, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:249:                     source=native_hot_rom_word(program+next);
	mov.l	@r3,r2	! program, _128
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:249:                     source=native_hot_rom_word(program+next);
	mov.w	@(r0,r2),r7	! MEM[(const NativeHotRomWord * {ref-all})_129],
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:250:                     if(size==4u)source=(source<<16)|native_hot_rom_word(program+next+2u);
	mov.l	@(28,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	bf.s	.L2531		!
	extu.w	r7,r6	! MEM[(const NativeHotRomWord * {ref-all})_129], source
	bra	.L2297	!
	add	r14,r2	! pc, tmp994
.L2531:
	mov	#8,r0	!,
	mov.l	r0,@(24,r15)	!, %sfp
	mov	#9,r7	!, kind
.L1981:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:254:             if(mode==0u)value=cpu.d_regs[reg].l;
	mov.l	@(20,r15),r0	! %sfp,
	tst	r0,r0	!
	bf.s	.L2576		!
	cmp/eq	#7,r0	!,
	bra	.L2559	!
	mov.l	@(36,r15),r0	! %sfp, tmp998
.L1989:
	mov.l	@(20,r15),r0	! %sfp,
	cmp/eq	#7,r0	!,
.L2576:
	movt	r1		! prephitmp_259
.L2041:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:256:             else if(mode==7u && reg==4u){
	mov.l	@(36,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	bf.s	.L2442		!
	tst	r1,r1	! prephitmp_259
	bf	.L2529		!
.L2442:
	bra	.L2560	!
	mov.l	@(20,r15),r0	! %sfp,
.L2529:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:257:                 unsigned bytes=size==4u?4u:2u;
	mov.l	@(28,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	bt.s	.L1995		!
	mov	#4,r1	!, _302
	bra	.L2561	!
	mov	#2,r1	!, _302
.L1995:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r13,r0	! target,
.L2563:
	tst	#1,r0	!,
	bf	.L2436		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2359,r2	!, tmp1013
	sub	r1,r2	! _302, tmp1012
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	cmp/hi	r2,r13	! tmp1012, target
	bf	.L2448		!
.L2436:
	bra	.L2557	!
	mov.l	@(4,r15),r1	! %sfp,
.L2448:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:259:                 value=native_hot_rom_word(program+next);
	mov.l	@r3,r2	! program,
	add	r13,r1	! target, _302
	mov.l	r1,@(20,r15)	! _302, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:259:                 value=native_hot_rom_word(program+next);
	mov	r2,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:259:                 value=native_hot_rom_word(program+next);
	mov.l	r2,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:261:                 next+=bytes;cost+=size==4u?8:4;
	mov	#4,r1	!, _303
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:259:                 value=native_hot_rom_word(program+next);
	mov.w	@(r0,r13),r2	! MEM[(const NativeHotRomWord * {ref-all})_144],
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:260:                 if(size==4u)value=(value<<16)|native_hot_rom_word(program+next+2u);
	mov.l	@(28,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	bf.s	.L1996		!
	extu.w	r2,r2	! MEM[(const NativeHotRomWord * {ref-all})_144], high
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov.l	@(32,r15),r1	! %sfp, tmp1017
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:260:                 if(size==4u)value=(value<<16)|native_hot_rom_word(program+next+2u);
	shll16	r2	!, _146
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	add	r13,r1	! target, tmp1017
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:260:                 if(size==4u)value=(value<<16)|native_hot_rom_word(program+next+2u);
	mov.w	@(2,r1),r0	!, tmp1017,
	extu.w	r0,r1	!, MEM[(const NativeHotRomWord * {ref-all})_149]
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:260:                 if(size==4u)value=(value<<16)|native_hot_rom_word(program+next+2u);
	or	r1,r2		! MEM[(const NativeHotRomWord * {ref-all})_149], high
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:261:                 next+=bytes;cost+=size==4u?8:4;
	mov	#8,r1	!, _303
.L1996:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:261:                 next+=bytes;cost+=size==4u?8:4;
	mov.l	@(24,r15),r0	! %sfp,
	mov.l	@(20,r15),r13	! %sfp, target
	add	r1,r0	! _303,
	mov.l	r0,@(24,r15)	!, %sfp
	mov	#7,r0	!,
	mov.l	r0,@(20,r15)	!, %sfp
	.align 2
.L1991:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:286:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	@(28,r15),r0	! %sfp,
	cmp/eq	#1,r0	!,
	bt.s	.L2527		!
	extu.b	r2,r1	! high,
	bra	.L2562	!
	mov.l	r4,@(36,r15)	! fault, %sfp
.L2527:
	mov	#0,r0	!,
	mov.l	r0,@(44,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:287:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.w	.L2360,r0	!,
	mov.l	r1,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:286:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.w	.L2361,r1	!,
	mov.l	r4,@(36,r15)	! fault, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:287:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.l	r0,@(40,r15)	!, %sfp
.L2010:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:289:             if(kind==HOT_MOVE){
	mov	r7,r0	! kind,
	cmp/eq	#7,r0	!,
	bf	.L2526		!
	bra	.L2298	!
	mov	r12,r6	! opcode, tmp1116
.L2526:
	mov.w	@(8,r8),r0	!, tmp1398, cpu.sr
	extu.w	r0,r4	! cpu.sr, pretmp_927
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:311:             }else if(kind==HOT_BTST){
	mov	r7,r0	! kind,
	cmp/eq	#8,r0	!,
	bf	.L2525		!
	bra	.L2299	!
	mov	#-5,r0	!, tmp1204
.L2525:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:320:                 source&=mask;u32 result=(value-source)&mask;
	mov.l	@(32,r15),r5	! %sfp, _214
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:320:                 source&=mask;u32 result=(value-source)&mask;
	mov	r6,r7	! source, source
	and	r1,r7	! _993, source
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:320:                 source&=mask;u32 result=(value-source)&mask;
	sub	r7,r5	! source, _214
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:320:                 source&=mask;u32 result=(value-source)&mask;
	mov	r5,r0	! _214,
	and	r1,r0	! _993,
	mov.l	r0,@(8,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:321:                 unsigned flags=(source>value?1u:0u)|
	mov.l	@(32,r15),r0	! %sfp,
	cmp/hi	r0,r7	!, source
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:322:                     (((source^value)&(result^value)&sign)?2u:0u)|
	mov	r6,r7	! source, tmp1216
	mov.l	@(40,r15),r6	! %sfp,
	xor	r2,r7	! high, tmp1216
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:321:                 unsigned flags=(source>value?1u:0u)|
	movt	r0		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:322:                     (((source^value)&(result^value)&sign)?2u:0u)|
	and	r6,r1	!, tmp1217
	and	r7,r1	! tmp1216, tmp1218
	xor	r5,r2	! _214, tmp1219
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:322:                     (((source^value)&(result^value)&sign)?2u:0u)|
	tst	r2,r1	! tmp1219, tmp1218
	bt.s	.L2036		!
	mov.l	r0,@(16,r15)	!, %sfp
	or	#2,r0		!, _875
.L2036:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:323:                     (result?0u:4u)|((result&sign)?8u:0u);
	mov.l	@(8,r15),r7	! %sfp,
	bra	.L2351	!
	tst	r7,r7	!
	.align 1
.L2352:
	.short	2048
.L2353:
	.short	-3648
.L2354:
	.short	256
.L2355:
	.short	-256
.L2356:
	.short	3072
.L2357:
	.short	192
.L2360:
	.short	128
.L2361:
	.short	255
.L2362:
	.align 2
.L2359:
	.long	786432
	.align 1
.L2351:
	bf.s	.L2524		!
	mov.l	@(40,r15),r1	! %sfp,
	bra	.L2037	!
	or	#4,r0		!, _875
.L2524:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:323:                     (result?0u:4u)|((result&sign)?8u:0u);
	tst	r7,r1	!,
	bt.s	.L2568		!
	mov	r4,r6	! pretmp_927, tmp1224
	or	#8,r0		!, _875
.L2568:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:324:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	mov	#-16,r1	!, tmp1225
	and	r1,r6	! tmp1225, tmp1224
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:324:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	or	r6,r0		! tmp1224, tmp1228
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:324:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	mov.w	r0,@(8,r8)	! tmp1228,, tmp1398
	mov.l	@(44,r15),r5	! %sfp, last_valid
	bra	.L1950	!
	mov.l	@(36,r15),r4	! %sfp, fault
	.align 1
.L1938:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:122:             if(opcode&0x100u)goto hot_done;
	mov.w	.L2365,r7	!,
	tst	r7,r12	!, opcode
	bf.s	.L2449		!
	mov	r12,r0	! opcode, tmp704
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:124:             cpu.d_regs[(opcode>>9)&7u].l=value;
	shlr8	r0	!, tmp704
	shlr	r0		! tmp704
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:124:             cpu.d_regs[(opcode>>9)&7u].l=value;
	and	#7,r0	!, tmp708
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:123:             u32 value=(u32)(s32)(s8)opcode;
	exts.b	r12,r1	! opcode, _11
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:124:             cpu.d_regs[(opcode>>9)&7u].l=value;
	shll2	r0	!, tmp708
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	mov.l	.L2364,r2	!, tmp713
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	tst	r1,r1	! _11
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:124:             cpu.d_regs[(opcode>>9)&7u].l=value;
	mov.l	r1,@(r0,r11)	! _11, cpu.d_regs[_13].l
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	mov.w	@(8,r8),r0	!, tmp1398, cpu.sr
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	bt.s	.L1948		!
	and	r2,r0	! tmp713, prephitmp_513
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	cmp/pz	r1	! _11
	bt	.L1949		!
	or	#8,r0		!, prephitmp_513
.L1949:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	mov.w	r0,@(8,r8)	! prephitmp_513,, tmp1398
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:109:         int cost=4;
	mov	#4,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:108:         unsigned valid=0;
	mov	#0,r5	!, last_valid
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:109:         int cost=4;
	bra	.L1950	!
	mov.l	r0,@(24,r15)	!, %sfp
	.align 1
.L2293:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:334:         opcode=native_hot_rom_word(program+pc);
	mov	r13,r0	! target,
	mov.l	r14,@(8,r15)	! pc, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:329:         last=pc;last_ir=opcode;last_valid=valid;fault=next_fault;
	mov	r13,r14	! target, pc
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:334:         opcode=native_hot_rom_word(program+pc);
	mov.w	@(r0,r1),r1	! MEM[(const NativeHotRomWord * {ref-all})_227],
	mov.l	r12,@(16,r15)	! opcode, %sfp
	bra	.L2040	!
	extu.w	r1,r12	! MEM[(const NativeHotRomWord * {ref-all})_227], opcode
	.align 1
.L1948:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	bra	.L1949	!
	or	#4,r0		!, prephitmp_513
	.align 1
.L2294:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:254:             if(mode==0u)value=cpu.d_regs[reg].l;
	mov.l	r1,@(24,r15)	!, %sfp
	mov	#7,r7	!, kind
	mov	#0,r6	!, source
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:254:             if(mode==0u)value=cpu.d_regs[reg].l;
	mov.l	@(36,r15),r0	! %sfp, tmp998
.L2559:
	shll2	r0	!, tmp998
	mov.l	@(r0,r11),r2	! cpu.d_regs[reg_944].l, high
	mov	#0,r0	!,
	bra	.L1991	!
	mov.l	r0,@(20,r15)	!, %sfp
	.align 1
.L2295:
	mov.w	.L2365,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:239:                     size=mode==0u?4u:1u;
	tst	r0,r0	!
	bf.s	.L2523		!
	and	r12,r2	! opcode, _686
	bra	.L1984	!
	tst	r2,r2	! _686
.L2523:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:240:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	tst	r2,r2	! _686
	bf	.L2522		!
	bra	.L1985	!
	mov	r13,r2	! target, tmp1442
.L2522:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:240:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov	r12,r2	! opcode, tmp981
	shlr8	r2	!, tmp981
	shlr	r2		! tmp981
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:240:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	shll2	r2	!, tmp982
	mov	r2,r0	! tmp982,
	mov.l	@(r0,r11),r6	! cpu.d_regs[_123].l, source
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:240:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov	#4,r2	!,
	mov.l	r2,@(24,r15)	!, %sfp
.L1986:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:256:             else if(mode==7u && reg==4u){
	mov.l	@(36,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	mov	#1,r0	!,
	bf.s	.L1994		!
	mov.l	r0,@(28,r15)	!, %sfp
	tst	r1,r1	! prephitmp_259
	bt	.L1994		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:257:                 unsigned bytes=size==4u?4u:2u;
	mov	#2,r1	!, _302
.L2561:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	bra	.L2563	!
	mov	r13,r0	! target,
	.align 1
.L1994:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:265:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	mov.l	@(20,r15),r0	! %sfp,
	.align 1
.L2560:
	cmp/eq	#2,r0	!,
	bf	.L2521		!
	bra	.L2300	!
	mov.l	@(36,r15),r0	! %sfp, tmp1462
.L2521:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:266:                 else if(mode==5u || mode==6u){
	mov.l	@(20,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:266:                 else if(mode==5u || mode==6u){
	mov	#1,r2	!, tmp1026
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:266:                 else if(mode==5u || mode==6u){
	add	#-5,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:266:                 else if(mode==5u || mode==6u){
	cmp/hi	r2,r0	! tmp1026,
	bt	.L2520		!
	bra	.L2301
	nop	!
.L2520:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:277:                 }else if(mode==7u && reg==1u){
	mov.l	@(36,r15),r0	! %sfp, tmp1487
	cmp/eq	#1,r0	!, tmp1487
	bf.s	.L2449		!
	tst	r1,r1	! prephitmp_259
	bt	.L2449		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r13,r1	! target, tmp1455
	shlr	r1		! tmp1455
	bt	.L2449		!
	mov.l	.L2366,r2	!,
	cmp/hs	r13,r2	! target,
	bt	.L2457		!
.L2449:
	bra	.L2557	!
	mov.l	@(4,r15),r1	! %sfp,
.L2457:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:279:                     address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	mov.l	@r3,r0	! program, _166
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov	r0,r1	! _166, tmp1075
	add	r13,r1	! target, tmp1075
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:279:                     address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	mov.w	@(r0,r13),r2	! MEM[(const NativeHotRomWord * {ref-all})_167], tmp1074
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:280:                     next+=4u;next_fault+=4u;cost+=12;
	add	#4,r13	!, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:279:                     address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	mov.w	@(2,r1),r0	!, tmp1075,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:279:                     address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	shll16	r2	!, tmp1074
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:279:                     address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	extu.w	r0,r1	!, MEM[(const NativeHotRomWord * {ref-all})_173]
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:279:                     address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	or	r1,r2		! MEM[(const NativeHotRomWord * {ref-all})_173], tmp1074
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:280:                     next+=4u;next_fault+=4u;cost+=12;
	mov.l	@(24,r15),r1	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:279:                     address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	mov.l	r2,@(32,r15)	! tmp1074, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:280:                     next+=4u;next_fault+=4u;cost+=12;
	add	#12,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:280:                     next+=4u;next_fault+=4u;cost+=12;
	mov.l	r13,@(40,r15)	! target, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:280:                     next+=4u;next_fault+=4u;cost+=12;
	mov.l	r1,@(24,r15)	!, %sfp
.L1998:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:282:                 if(size==4u)cost+=4;
	mov.l	@(28,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	bf.s	.L2519		!
	cmp/eq	#1,r0	!,
	bra	.L2302	!
	mov.l	@(24,r15),r1	! %sfp,
.L2519:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:39:     return (size==1u || !(address&1u)) &&
	bt	.L2518		!
	bra	.L2564	!
	mov.l	@(32,r15),r0	! %sfp,
.L2518:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L2367,r1	!, tmp1328
	mov.l	@(32,r15),r0	! %sfp,
	cmp/hi	r1,r0	! tmp1328,
	bt	.L2473		!
	bra	.L2565	!
	mov.l	@r3,r1	! program, program
.L2473:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L2368,r2	!, _615
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.w	.L2369,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	add	r0,r2	!, _615
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	cmp/hi	r1,r2	! tmp1344, _615
	bt	.L2458		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:61:     const u16 *word=&board.ram[(address-0x184000u)>>1];
	mov	r2,r1	! _615, _775
.L2572:
	mov.w	.L2370,r2	!,
	shlr	r1		! _775
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:62:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	mov.l	@(28,r15),r0	! %sfp,
	add	r2,r1	!, tmp1098
	mov.l	.L2371,r2	!, tmp1097
	add	r1,r1	! tmp1099
	cmp/eq	#1,r0	!,
	add	r2,r1	! tmp1097, tmp1100
	mov.w	@r1,r2	! MEM[(const u16 *)&board].ram,
	bf.s	.L2581		!
	extu.w	r2,r2	! tmp1101, pretmp_858
	bra	.L2303	!
	mov.l	@(32,r15),r0	! %sfp,
.L2581:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:63:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	cmp/eq	#2,r0	!,
	bf	.L2283		!
	bra	.L2566	!
	mov.l	r13,@(36,r15)	! target, %sfp
.L2283:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:63:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	mov.w	@(2,r1),r0	!, tmp1100, MEM[(const u16 *)word_776 + 2B]
.L2567:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:63:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	shll16	r2	!, tmp1112
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:63:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	extu.w	r0,r0	! MEM[(const u16 *)word_776 + 2B], MEM[(const u16 *)word_776 + 2B]
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:63:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	or	r0,r2		! MEM[(const u16 *)word_776 + 2B], high
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:229:                 size=top==1u?1u:top==3u?2u:4u;
	mov	#1,r0	!,
	mov.l	r13,@(36,r15)	! target, %sfp
	mov.l	r0,@(44,r15)	!, %sfp
	bra	.L2017	!
	mov.l	@(40,r15),r13	! %sfp, target
	.align 1
.L2068:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:246:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov.l	r0,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:247:                     unsigned bytes=size==4u?4u:2u;
	bra	.L1987	!
	mov	#2,r1	!, _299
	.align 1
.L2365:
	.short	256
.L2369:
	.short	16383
.L2370:
	.short	16400
.L2372:
	.align 2
.L2364:
	.long	65520
.L2366:
	.long	786428
.L2367:
	.long	786431
.L2368:
	.long	-1589248
.L2371:
	.long	_board
	.align 1
.L1946:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:225:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
	shlr2	r0	!, tmp931
	shlr	r0		! tmp931
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:225:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
	and	#7,r0	!, tmp931
	mov.l	r0,@(20,r15)	! tmp931, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:225:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
	mov	r12,r0	! opcode,
	and	#7,r0	!,
	mov.l	r0,@(36,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:117:             if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)kind=HOT_BTST;
	bra	.L1975	!
	mov	#8,r7	!, kind
	.align 1
.L2286:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:187:             if(dbcc && (opcode&0xf0f8u)!=0x50c8u)goto hot_done;
	mov.w	.L2373,r1	!,
	mov.w	.L2374,r2	!,
	and	r12,r1	! opcode, tmp865
	cmp/eq	r2,r1	! tmp864, tmp865
	bf.s	.L2458		!
	mov	r12,r0	! opcode, tmp1310
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2375,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:188:             unsigned condition=(opcode>>8)&15u;
	shlr8	r0	!, tmp1310
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:188:             unsigned condition=(opcode>>8)&15u;
	and	#15,r0	!, tmp1310
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	cmp/hs	r14,r1	! pc,
	bf.s	.L2458		!
	mov.l	r0,@(20,r15)	! tmp1310, %sfp
	mov	r14,r1	! pc, tmp1444
	shlr	r1		! tmp1444
	bt.s	.L2458		!
	mov	r13,r0	! target,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov.l	@r3,r1	! program, program
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	mov	#15,r6	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:193:                 displacement=(s16)native_hot_rom_word(program+pc+2u);next=pc+4u;
	mov.w	@(r0,r1),r7	! MEM[(const NativeHotRomWord * {ref-all})_742], _556
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:193:                 displacement=(s16)native_hot_rom_word(program+pc+2u);next=pc+4u;
	mov	r14,r2	! pc, next
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	mov.w	@(8,r8),r0	!, tmp1398,
	mov	r0,r1	!, cpu.sr
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	mov.l	@(20,r15),r0	! %sfp, tmp1382
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	and	r6,r1	!, tmp1381
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	mov.l	.L2383,r6	!, tmp1376
	shll2	r0	!, tmp1382
	shll2	r0	!, tmp1382
	add	r6,r0	! tmp1376, tmp1383
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:196:                 if(native_hot_condition(condition))cost=12;
	mov.b	@(r0,r1),r1	! truth, tmp1385
	tst	r1,r1	! tmp1385
	bt.s	.L2514		!
	add	#4,r2	!, next
	bra	.L2304	!
	mov	#12,r1	!,
.L2514:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:199:                     u16 count=(u16)(cpu.d_regs[reg].w-1u);
	mov	r12,r0	! opcode,
	and	#7,r0	!,
	shll2	r0	!,
	mov	r0,r1	!, tmp870
	add	r11,r1	! tmp1402, tmp870
	mov.l	r0,@(20,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:199:                     u16 count=(u16)(cpu.d_regs[reg].w-1u);
	mov.w	@(2,r1),r0	!, tmp870,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:200:                     if(count!=0xffffu){
	mov.l	.L2377,r6	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:199:                     u16 count=(u16)(cpu.d_regs[reg].w-1u);
	mov	r0,r1	!, cpu.d_regs[reg_411].D.1500.w
	add	#-1,r1	!, tmp873
	extu.w	r1,r1	! tmp873, count
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:200:                     if(count!=0xffffu){
	cmp/eq	r6,r1	!, count
	bf	.L2513		!
	bra	.L2065	!
	mov	#14,r0	!,
.L2513:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:201:                         next=pc+2u+(u32)displacement;
	mov	r7,r2	! _556, next
	add	r13,r2	! target, next
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r2,r7	! next, tmp1468
	shlr	r7		! tmp1468
	bt	.L2458		!
	mov.l	.L2384,r7	!, tmp883
	cmp/hi	r7,r2	! tmp883, next
	bf	.L2463		!
.L2458:
	bra	.L2557	!
	mov.l	@(4,r15),r1	! %sfp,
.L2463:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:203:                         cost=10;
	mov	#10,r7	!,
	mov.l	r7,@(24,r15)	!, %sfp
.L1971:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:205:                     cpu.d_regs[reg].w=count;
	mov	r1,r0	!,
	mov.l	@(20,r15),r7	! %sfp, tmp886
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:108:         unsigned valid=0;
	mov	#0,r5	!, last_valid
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:205:                     cpu.d_regs[reg].w=count;
	mov	r2,r13	! next, target
	add	r11,r7	! tmp1402, tmp886
	bra	.L1950	!
	mov.w	r0,@(2,r7)	!,, tmp886
	.align 1
.L2289:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov	r6,r0	! sp,
	tst	#1,r0	!,
	bf	.L2464		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.l	.L2379,r1	!, _511
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.w	.L2380,r7	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	add	r6,r1	! sp, _511
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	cmp/hi	r7,r1	! tmp722, _511
	bt	.L2464		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:131:                 const u16 *word=&board.ram[(sp-0x184000u)>>1];
	shlr	r1		! _15
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:131:                 const u16 *word=&board.ram[(sp-0x184000u)>>1];
	add	#20,r7	!,
	add	r7,r1	!, tmp723
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:132:                 next=((u32)word[0]<<16)|word[1];
	mov.l	.L2381,r7	!, tmp726
	add	r1,r1	! tmp724
	add	r7,r1	! tmp726, tmp725
	mov.w	@(2,r1),r0	!, tmp725,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:132:                 next=((u32)word[0]<<16)|word[1];
	mov.w	@r1,r1	! MEM[(const u16 *)&board].ram,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:132:                 next=((u32)word[0]<<16)|word[1];
	extu.w	r0,r13	!, MEM[(const u16 *)word_345 + 2B]
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:132:                 next=((u32)word[0]<<16)|word[1];
	shll16	r1	!, tmp735
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:132:                 next=((u32)word[0]<<16)|word[1];
	or	r1,r13		! tmp735, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2384,r1	!, tmp739
	cmp/hi	r1,r13	! tmp739, target
	bt	.L2464		!
	mov	r13,r1	! target, tmp1480
	shlr	r1		! tmp1480
	bt	.L2464		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:134:                 cpu.a_regs[7].l=sp+4u;cost=16;
	add	#4,r6	!, sp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:134:                 cpu.a_regs[7].l=sp+4u;cost=16;
	mov	#16,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:134:                 cpu.a_regs[7].l=sp+4u;cost=16;
	mov.l	r6,@(60,r11)	! sp, cpu.a_regs[7].l
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:108:         unsigned valid=0;
	mov	#0,r5	!, last_valid
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:134:                 cpu.a_regs[7].l=sp+4u;cost=16;
	bra	.L1950	!
	mov.l	r1,@(24,r15)	!, %sfp
	.align 1
.L2287:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:190:             s32 displacement=(s8)opcode;
	exts.b	r12,r7	! opcode, displacement
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:189:             unsigned wide=dbcc || !(opcode&255u);
	mov	#0,r6	!, _492
.L2045:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:207:             }else if(condition==1u){
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#1,r0	!,
	bf.s	.L2512		!
	mov	#15,r2	!,
	bra	.L2305	!
	add	r7,r13	! displacement, target
.L2512:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	mov.w	@(8,r8),r0	!, tmp1398,
	mov	r0,r1	!, cpu.sr
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	mov.l	@(24,r15),r0	! %sfp, tmp909
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	and	r2,r1	!, tmp908
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	mov.l	.L2383,r2	!, tmp903
	shll2	r0	!, tmp909
	shll2	r0	!, tmp909
	add	r2,r0	! tmp903, tmp910
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:213:             }else if(native_hot_condition(condition)){
	mov.b	@(r0,r1),r1	! truth, tmp912
	tst	r1,r1	! tmp912
	bf	.L2511		!
	bra	.L1973	!
	tst	r6,r6	! _492
.L2511:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2384,r1	!, tmp917
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:214:                 next=pc+2u+(u32)displacement;
	add	r7,r13	! displacement, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	cmp/hi	r1,r13	! tmp917, target
	bt	.L2464		!
	mov	r13,r1	! target, tmp1467
	shlr	r1		! tmp1467
	bf	.L2469		!
.L2464:
	bra	.L2557	!
	mov.l	@(4,r15),r1	! %sfp,
.L2469:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:216:                 cost=10;
	mov	#10,r7	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:108:         unsigned valid=0;
	mov	#0,r5	!, last_valid
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:216:                 cost=10;
	bra	.L1950	!
	mov.l	r7,@(24,r15)	!, %sfp
	.align 1
.L2373:
	.short	-3848
.L2374:
	.short	20680
.L2380:
	.short	16380
.L2385:
	.align 2
.L2375:
	.long	786428
.L2383:
	.long	_truth.6837
.L2377:
	.long	65535
.L2384:
	.long	786430
.L2379:
	.long	-1589248
.L2381:
	.long	_board
	.align 1
.L2298:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:290:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	shlr2	r6	!, tmp1116
	shlr2	r6	!, tmp1116
	shlr2	r6	!, tmp1116
	mov	r6,r0	! tmp1116,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:290:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	mov	r12,r2	! opcode, tmp1119
	and	#7,r0	!,
	shlr8	r2	!, tmp1119
	shlr	r2		! tmp1119
	mov.l	r0,@(48,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:291:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov	r6,r0	! tmp1116,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:290:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	mov	#7,r7	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:291:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	tst	#7,r0	!,
	bt.s	.L2510		!
	and	r7,r2	!, dreg
	bra	.L2019	!
	mov.l	@(48,r15),r0	! %sfp,
.L2510:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:291:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	shll2	r2	!, tmp1123
	add	r11,r2	! tmp1402, tmp1124
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:291:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov.l	@r2,r7	! cpu.d_regs[dreg_525].l, cpu.d_regs[dreg_525].l
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:291:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	not	r1,r1	! _993, tmp1128
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:291:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	and	r7,r1	! cpu.d_regs[dreg_525].l, tmp1129
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:291:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov.l	@(32,r15),r7	! %sfp,
	or	r7,r1		!, tmp1131
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:291:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov.l	r1,@r2	! tmp1131, cpu.d_regs[dreg_525].l
.L2020:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:310:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	mov.l	.L2386,r1	!, tmp1193
	mov.w	@(8,r8),r0	!, tmp1398, cpu.sr
	and	r1,r0	! tmp1193, _866
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:310:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	mov.l	@(32,r15),r1	! %sfp,
	tst	r1,r1	!
	bf.s	.L2509		!
	mov.l	@(40,r15),r2	! %sfp,
	bra	.L2031	!
	or	#4,r0		!, _866
.L2509:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:310:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	tst	r1,r2	!,
	bt	.L2282		!
	or	#8,r0		!, _866
.L2282:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:318:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov.w	r0,@(8,r8)	!,, tmp1398
.L2570:
	mov.l	@(44,r15),r5	! %sfp, last_valid
	bra	.L1950	!
	mov.l	@(36,r15),r4	! %sfp, fault
	.align 1
.L1976:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:233:                 if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
	bt.s	.L2577		!
	mov	r2,r0	! tmp1484,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:233:                 if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
	cmp/eq	#7,r0	!,
	bf	.L2470		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:234:                     !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
	mov	r12,r1	! opcode, tmp952
	shlr8	r1	!, tmp952
	shlr	r1		! tmp952
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:234:                     !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
	mov	r1,r0	! tmp955,
	and	#7,r0	!,
	cmp/eq	#1,r0	!,
	bf.s	.L2470		!
	mov	r2,r0	! tmp1484,
.L2577:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:235:                    (size==1u && (dmode==1u || mode==1u)))goto hot_done;
	cmp/eq	#1,r0	!,
	bt.s	.L2470		!
	mov.l	@(20,r15),r0	! %sfp,
	cmp/eq	#1,r0	!,
	bt.s	.L2470		!
	mov	#1,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:109:         int cost=4;
	mov	#4,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:115:             kind=HOT_MOVE;goto hot_data;
	mov	#7,r7	!, kind
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:226:             u32 source=0,value;
	mov	#0,r6	!, source
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:229:                 size=top==1u?1u:top==3u?2u:4u;
	mov.l	r0,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:109:         int cost=4;
	bra	.L1981	!
	mov.l	r1,@(24,r15)	!, %sfp
	.align 1
.L1984:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:240:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	bf	.L2508		!
	bra	.L2306	!
	mov	r13,r1	! target, tmp1443
.L2508:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:240:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov	r12,r1	! opcode, tmp1334
	shlr8	r1	!, tmp1334
	shlr	r1		! tmp1334
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:240:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	shll2	r1	!, tmp1335
	mov	r1,r0	! tmp1335,
	mov.l	@(r0,r11),r6	! cpu.d_regs[_282].l, source
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:240:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov	#6,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:254:             if(mode==0u)value=cpu.d_regs[reg].l;
	mov.l	@(36,r15),r0	! %sfp, tmp1338
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:240:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov.l	r1,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:254:             if(mode==0u)value=cpu.d_regs[reg].l;
	shll2	r0	!, tmp1338
	mov.l	@(r0,r11),r2	! cpu.d_regs[reg_456].l, high
	mov	#0,r0	!,
	mov.l	r0,@(44,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:239:                     size=mode==0u?4u:1u;
	mov	#4,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:254:             if(mode==0u)value=cpu.d_regs[reg].l;
	mov.l	r4,@(36,r15)	! fault, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:239:                     size=mode==0u?4u:1u;
	bra	.L2017	!
	mov.l	r0,@(28,r15)	!, %sfp
	.align 1
.L2299:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:318:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	and	r0,r4	! tmp1204, _209
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:318:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov.l	@(20,r15),r0	! %sfp,
	tst	r0,r0	!
	bt.s	.L2034		!
	mov	#31,r7	!, _312
	mov	#7,r7	!, _312
.L2034:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:318:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	and	r6,r7	! source, tmp1206
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:318:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov.l	.L2387,r1	!, tmp1205
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:318:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	shll2	r7	!, tmp1207
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:318:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov	r7,r0	! tmp1207,
	mov.l	@(r0,r1),r1	! bits, tmp1210
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:318:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov.l	@(32,r15),r2	! %sfp,
	tst	r1,r2	! tmp1210,
	bf	.L2035		!
	mov	#4,r5	!,
	or	r5,r4		!, _209
.L2035:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:318:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	bra	.L2282	!
	mov	r4,r0	!,
	.align 1
.L2302:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:282:                 if(size==4u)cost+=4;
	add	#4,r1	!,
	mov.l	r1,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:39:     return (size==1u || !(address&1u)) &&
	mov.l	@(32,r15),r0	! %sfp,
.L2564:
	tst	#1,r0	!,
	bt.s	.L2478		!
	mov.l	@(28,r15),r0	! %sfp,
.L2470:
	bra	.L2557	!
	mov.l	@(4,r15),r1	! %sfp,
.L2478:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L2388,r1	!, tmp1082
	sub	r0,r1	!, tmp1081
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	@(32,r15),r0	! %sfp,
	cmp/hi	r1,r0	! tmp1081,
	bf	.L2007		!
	bra	.L2307
	nop	!
.L2007:
.L2573:
	mov.l	@r3,r1	! program, pretmp_254
	add	r0,r1	!, _883
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:57:         if(size==1u)return program[address];
	mov.l	@(28,r15),r0	! %sfp,
	cmp/eq	#1,r0	!,
	bf.s	.L2517		!
	cmp/eq	#2,r0	!,
	bra	.L2050	!
	mov.l	@(32,r15),r0	! %sfp,
.L2517:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:58:         u32 high=native_hot_rom_word(program+address);
	mov.w	@r1,r2	! MEM[(const NativeHotRomWord * {ref-all})_883],
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:59:         return size==2u?high:(high<<16)|native_hot_rom_word(program+address+2u);
	bt.s	.L2011		!
	extu.w	r2,r2	! MEM[(const NativeHotRomWord * {ref-all})_883], high
	bra	.L2567	!
	mov.w	@(2,r1),r0	!, tmp1100, MEM[(const u16 *)word_776 + 2B]
.L2011:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:286:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	r13,@(36,r15)	! target, %sfp
.L2566:
	mov	#1,r0	!,
	mov.l	@(40,r15),r13	! %sfp, target
	mov.l	r0,@(44,r15)	!, %sfp
	mov	#2,r0	!,
	.align 2
.L2558:
	mov.l	r0,@(28,r15)	!, %sfp
	extu.w	r2,r1	! high,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:287:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.l	.L2389,r0	!,
	mov.l	r1,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:286:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	.L2390,r1	!, _993
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:287:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	bra	.L2010	!
	mov.l	r0,@(40,r15)	!, %sfp
	.align 1
.L2037:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:324:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	bra	.L2568	!
	mov	r4,r6	! pretmp_927, tmp1224
	.align 1
.L2290:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:145:                 if(mode==2u){address=cpu.a_regs[reg].l;index=0;}
	shll2	r7	!, tmp1478
	add	r11,r7	! tmp1402, tmp1479
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:145:                 if(mode==2u){address=cpu.a_regs[reg].l;index=0;}
	mov	#0,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:145:                 if(mode==2u){address=cpu.a_regs[reg].l;index=0;}
	mov.l	@(32,r7),r7	! cpu.a_regs[reg_352].l, address
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:145:                 if(mode==2u){address=cpu.a_regs[reg].l;index=0;}
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:107:         u32 next=pc+2u,next_fault=fault;
	bra	.L1954	!
	mov.l	r13,@(28,r15)	! target, %sfp
	.align 1
.L1977:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:229:                 size=top==1u?1u:top==3u?2u:4u;
	bra	.L1978	!
	mov.l	r0,@(28,r15)	!, %sfp
	.align 1
.L2019:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:292:                 else if(dmode==1u)cpu.a_regs[dreg].l=size==2u?(u32)(s32)(s16)value:value;
	cmp/eq	#1,r0	!,
	bf	.L2505		!
	bra	.L2308	!
	mov.l	@(28,r15),r0	! %sfp,
.L2505:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:295:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	mov.l	@(48,r15),r0	! %sfp, tmp1488
	cmp/eq	#7,r0	!, tmp1488
	bf.s	.L2477		!
	mov	#1,r1	!, tmp1489
	mov.l	@(20,r15),r0	! %sfp, tmp1490
	cmp/hs	r0,r1	! tmp1490, tmp1489
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:295:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	mov	r13,r0	! target,
	add	#4,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:295:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	bt.s	.L2027		!
	mov.l	r0,@(36,r15)	!, %sfp
.L2477:
	bra	.L2084	!
	mov.l	@(48,r15),r0	! %sfp,
.L2027:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2391,r2	!,
	cmp/hs	r13,r2	! target,
	bf	.L2479		!
	mov	r13,r1	! target, tmp1448
	shlr	r1		! tmp1448
	bt.s	.L2479		!
	mov	r13,r0	! target,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:303:                         address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	mov.l	@r3,r2	! program, _193
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov	r2,r1	! _193, tmp1179
	add	r13,r1	! target, tmp1179
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:303:                         address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	mov.w	@(r0,r2),r7	! MEM[(const NativeHotRomWord * {ref-all})_194], tmp1178
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:304:                         next+=4u;cost+=12;
	add	#4,r13	!, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:303:                         address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	mov.w	@(2,r1),r0	!, tmp1179,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:303:                         address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	shll16	r7	!, tmp1178
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:303:                         address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	extu.w	r0,r1	!, MEM[(const NativeHotRomWord * {ref-all})_200]
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:303:                         address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	or	r1,r7		! MEM[(const NativeHotRomWord * {ref-all})_200], tmp1178
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:304:                         next+=4u;cost+=12;
	mov.l	@(24,r15),r1	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:303:                         address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	mov.l	r7,@(20,r15)	! tmp1178, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:304:                         next+=4u;cost+=12;
	add	#12,r1	!,
	mov.l	r1,@(24,r15)	!, %sfp
.L2026:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:306:                     if(size==4u)cost+=4;
	mov.l	@(28,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	bf.s	.L2503		!
	cmp/eq	#1,r0	!,
	bra	.L2309	!
	mov.l	@(24,r15),r1	! %sfp,
.L2503:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:39:     return (size==1u || !(address&1u)) &&
	bt.s	.L2578		!
	mov.l	@(20,r15),r0	! %sfp,
.L2029:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:39:     return (size==1u || !(address&1u)) &&
	mov.l	@(20,r15),r0	! %sfp,
	tst	#1,r0	!,
	bf	.L2479		!
.L2578:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L2392,r1	!, tmp1185
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.w	.L2393,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	add	r0,r1	!, tmp1185
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	@(28,r15),r0	! %sfp,
	sub	r0,r2	!, tmp1186
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	cmp/hi	r2,r1	! tmp1186, tmp1185
	bt	.L2479		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:308:                     native_hot_data_write(address,size,value);
	mov.l	.L2394,r1	!, tmp1188
	mov	r0,r5	!,
	mov.l	@(20,r15),r4	! %sfp,
	mov.l	r3,@r15	!,
	jsr	@r1	! tmp1188
	mov.l	@(32,r15),r6	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:310:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	mov.l	@(48,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:295:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	mov	#1,r5	!, last_valid
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:310:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	mov.l	@(36,r15),r4	! %sfp, fault
	cmp/eq	#1,r0	!,
	bt.s	.L2481		!
	mov.l	@r15,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:295:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	mov	#1,r0	!,
	bra	.L2020	!
	mov.l	r0,@(44,r15)	!, %sfp
	.align 1
.L2296:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:246:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov.l	r0,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:247:                     unsigned bytes=size==4u?4u:2u;
	bra	.L1987	!
	mov	#2,r1	!, _299
	.align 1
.L2305:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2400,r1	!, tmp889
	cmp/hi	r1,r13	! tmp889, target
	bt.s	.L2479		!
	mov	r13,r0	! target, tmp891
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:208:                 u32 target=pc+2u+(u32)displacement,sp=cpu.a_regs[7].l-4u;
	mov.l	@(60,r11),r1	! cpu.a_regs[7].l, _98
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:208:                 u32 target=pc+2u+(u32)displacement,sp=cpu.a_regs[7].l-4u;
	mov	r1,r2	! _98, sp
	add	#-4,r2	!, sp
	or	r2,r0		! sp, tmp891
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	tst	#1,r0	!, tmp891
	bf	.L2479		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.l	.L2396,r6	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.w	.L2397,r7	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	add	r6,r1	!, _588
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	cmp/hi	r7,r1	! tmp892, _588
	bt	.L2479		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:210:                 u16 *word=&board.ram[(sp-0x184000u)>>1];
	shlr	r1		! _100
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:211:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	r2,@(60,r11)	! sp, cpu.a_regs[7].l
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:211:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	add	#20,r7	!,
	mov.l	.L2398,r2	!, tmp894
	add	r7,r1	!, tmp895
	add	r1,r1	! tmp896
	add	r2,r1	! tmp894, tmp897
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:211:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	@(20,r15),r2	! %sfp, tmp898
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:108:         unsigned valid=0;
	mov	#0,r5	!, last_valid
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:211:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	@(20,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:211:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	shlr16	r2	!, tmp898
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:211:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	r2,@r1	! tmp898, MEM[(u16 *)&board].ram
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:211:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	r0,@(2,r1)	!,, tmp897
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:212:                 next=target;cost=18;
	mov	#18,r1	!,
	mov.l	r1,@(24,r15)	!, %sfp
.L2481:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:330:         pc=next;remaining-=cost;++retired;
	bra	.L2569	!
	mov.l	@(4,r15),r7	! %sfp,
	.align 1
.L2063:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:108:         unsigned valid=0;
	mov	#0,r5	!, last_valid
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:109:         int cost=4;
	bra	.L1950	!
	mov.l	r2,@(24,r15)	!, %sfp
	.align 1
.L2306:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	shlr	r1		! tmp1443
	bt	.L2479		!
	mov.l	.L2400,r1	!, tmp1360
	cmp/hi	r1,r13	! tmp1360, target
	bf	.L2482		!
.L2479:
	bra	.L2557	!
	mov.l	@(4,r15),r1	! %sfp,
.L2482:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov.l	@r3,r1	! program, program
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:243:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov	r13,r0	! target,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:243:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov	r14,r13	! pc, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:243:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov.w	@(r0,r1),r1	! MEM[(const NativeHotRomWord * {ref-all})_911],
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:243:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	add	#4,r13	!, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:254:             if(mode==0u)value=cpu.d_regs[reg].l;
	mov.l	@(36,r15),r0	! %sfp, tmp1350
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:243:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	extu.b	r1,r6	! MEM[(const NativeHotRomWord * {ref-all})_911], source
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:243:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov	#10,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:254:             if(mode==0u)value=cpu.d_regs[reg].l;
	shll2	r0	!, tmp1350
	mov.l	@(r0,r11),r2	! cpu.d_regs[reg_456].l, high
	mov	#0,r0	!,
	mov.l	r0,@(44,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:239:                     size=mode==0u?4u:1u;
	mov	#4,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:254:             if(mode==0u)value=cpu.d_regs[reg].l;
	mov.l	r4,@(36,r15)	! fault, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:239:                     size=mode==0u?4u:1u;
	mov.l	r0,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:243:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	bra	.L2017	!
	mov.l	r1,@(24,r15)	!, %sfp
	.align 1
.L1985:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	shlr	r2		! tmp1442
	bt	.L2483		!
	mov.l	.L2400,r2	!, tmp1373
	cmp/hi	r2,r13	! tmp1373, target
	bt.s	.L2483		!
	mov	r13,r0	! target,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov.l	@r3,r2	! program, program
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:243:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov	r14,r13	! pc, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:243:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov.w	@(r0,r2),r2	! MEM[(const NativeHotRomWord * {ref-all})_868],
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:243:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	add	#4,r13	!, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:243:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	extu.b	r2,r6	! MEM[(const NativeHotRomWord * {ref-all})_868], source
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:243:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov	#8,r2	!,
	bra	.L1986	!
	mov.l	r2,@(24,r15)	!, %sfp
	.align 1
.L2393:
	.short	16384
.L2397:
	.short	16380
.L2401:
	.align 2
.L2386:
	.long	65520
.L2387:
	.long	_bits.6911
.L2388:
	.long	786432
.L2389:
	.long	32768
.L2390:
	.long	65535
.L2391:
	.long	786428
.L2392:
	.long	-1589248
.L2394:
	.long	_native_hot_data_write
.L2400:
	.long	786430
.L2396:
	.long	-1589252
.L2398:
	.long	_board
	.align 1
.L2297:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:250:                     if(size==4u)source=(source<<16)|native_hot_rom_word(program+next+2u);
	mov.w	@(4,r2),r0	!, tmp994,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:250:                     if(size==4u)source=(source<<16)|native_hot_rom_word(program+next+2u);
	mov	r6,r7	! source, _131
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:250:                     if(size==4u)source=(source<<16)|native_hot_rom_word(program+next+2u);
	extu.w	r0,r6	!, source
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:251:                     next+=bytes;cost=(size==4u?8:4)+(size==4u && mode==0u?6:4);
	mov.l	@(20,r15),r0	! %sfp,
	mov	#14,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:250:                     if(size==4u)source=(source<<16)|native_hot_rom_word(program+next+2u);
	shll16	r7	!, _131
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:251:                     next+=bytes;cost=(size==4u?8:4)+(size==4u && mode==0u?6:4);
	tst	r0,r0	!
	mov.l	r1,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:250:                     if(size==4u)source=(source<<16)|native_hot_rom_word(program+next+2u);
	or	r7,r6		! _131, source
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:251:                     next+=bytes;cost=(size==4u?8:4)+(size==4u && mode==0u?6:4);
	bf.s	.L2530		!
	mov	#9,r7	!, kind
	bra	.L2559	!
	mov.l	@(36,r15),r0	! %sfp, tmp998
.L2530:
	mov	#12,r2	!,
	bra	.L1989	!
	mov.l	r2,@(24,r15)	!, %sfp
	.align 1
.L1973:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:108:         unsigned valid=0;
	mov	#0,r5	!, last_valid
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:217:             }else cost=wide?12:8;
	bt.s	.L2502		!
	mov.l	@(20,r15),r13	! %sfp, target
	bra	.L2067	!
	mov	#12,r0	!,
.L2502:
	mov	#8,r7	!,
	bra	.L1950	!
	mov.l	r7,@(24,r15)	!, %sfp
	.align 1
.L2288:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov.l	@r3,r1	! program, program
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:193:                 displacement=(s16)native_hot_rom_word(program+pc+2u);next=pc+4u;
	add	#4,r0	!,
	mov.l	r0,@(20,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:193:                 displacement=(s16)native_hot_rom_word(program+pc+2u);next=pc+4u;
	mov	r13,r0	! target,
	mov.w	@(r0,r1),r7	! MEM[(const NativeHotRomWord * {ref-all})_459], displacement
	bra	.L2045	!
	mov	#1,r6	!, _492
	.align 1
.L2304:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:108:         unsigned valid=0;
	mov	#0,r5	!, last_valid
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:193:                 displacement=(s16)native_hot_rom_word(program+pc+2u);next=pc+4u;
	mov	r2,r13	! next, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:196:                 if(native_hot_condition(condition))cost=12;
	bra	.L1950	!
	mov.l	r1,@(24,r15)	!, %sfp
	.align 1
.L2031:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:318:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	bra	.L2570	!
	mov.w	r0,@(8,r8)	!,, tmp1398
	.align 1
.L2300:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:265:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	mov.l	@(24,r15),r1	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:265:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	shll2	r0	!, tmp1462
	add	r11,r0	! tmp1402, tmp1463
	mov.l	@(32,r0),r0	! cpu.a_regs[reg_671].l,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:265:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	add	#4,r1	!,
	mov.l	r1,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:265:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	mov.l	r0,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:265:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	bra	.L1998	!
	mov.l	r13,@(40,r15)	! target, %sfp
	.align 1
.L2084:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:295:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	mov	r13,r1	! target,
	add	#2,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:296:                     if(dmode==2u){address=cpu.a_regs[dreg].l;cost+=4;}
	cmp/eq	#2,r0	!,
	bt.s	.L2501		!
	mov.l	r1,@(36,r15)	!, %sfp
	bra	.L2025	!
	mov	r13,r0	! target,
.L2501:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:296:                     if(dmode==2u){address=cpu.a_regs[dreg].l;cost+=4;}
	mov	r2,r1	! dreg, tmp1451
	shll2	r1	!, tmp1451
	add	r11,r1	! tmp1402, tmp1452
	mov.l	@(32,r1),r1	! cpu.a_regs[dreg_525].l,
	mov.l	r1,@(20,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:296:                     if(dmode==2u){address=cpu.a_regs[dreg].l;cost+=4;}
	mov.l	@(24,r15),r1	! %sfp,
	add	#4,r1	!,
	bra	.L2026	!
	mov.l	r1,@(24,r15)	!, %sfp
	.align 1
.L1992:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:255:             else if(mode==1u)value=cpu.a_regs[reg].l;
	mov	#7,r7	!, kind
	cmp/eq	#7,r0	!,
	movt	r1		! prephitmp_259
	mov	#0,r6	!, source
	bra	.L2041	!
	mov.l	r2,@(24,r15)	!, %sfp
	.align 1
.L2301:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2406,r1	!, tmp1030
	cmp/hi	r1,r13	! tmp1030, target
	bf	.L2488		!
.L2483:
	bra	.L2557	!
	mov.l	@(4,r15),r1	! %sfp,
.L2488:
	mov	r13,r1	! target, tmp1461
	shlr	r1		! tmp1461
	bf	.L2493		!
	bra	.L2557	!
	mov.l	@(4,r15),r1	! %sfp,
.L2493:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov.l	@r3,r1	! program, program
	mov	r13,r0	! target,
	mov.w	@(r0,r1),r2	! MEM[(const NativeHotRomWord * {ref-all})_154],
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:268:                     u16 ext=native_hot_rom_word(program+next);next+=2u;
	add	#2,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	extu.w	r2,r1	! MEM[(const NativeHotRomWord * {ref-all})_154],
	mov.l	r1,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:269:                     address=cpu.a_regs[reg].l;
	mov.l	@(36,r15),r1	! %sfp, tmp1459
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:268:                     u16 ext=native_hot_rom_word(program+next);next+=2u;
	mov.l	r0,@(40,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:269:                     address=cpu.a_regs[reg].l;
	shll2	r1	!, tmp1459
	add	r11,r1	! tmp1402, tmp1460
	mov.l	@(32,r1),r1	! cpu.a_regs[reg_671].l,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:270:                     if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
	mov.l	@(20,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:269:                     address=cpu.a_regs[reg].l;
	mov.l	r1,@(36,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:270:                     if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
	cmp/eq	#5,r0	!,
	bf.s	.L2500		!
	exts.w	r2,r1	! MEM[(const NativeHotRomWord * {ref-all})_154], _878
	bra	.L2310	!
	mov.l	@(36,r15),r0	! %sfp,
.L2500:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:272:                         unsigned xr=(ext>>12)&7u;
	mov.l	@(32,r15),r0	! %sfp, tmp1044
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:273:                         u32 index=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	cmp/pz	r1	! _878
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:272:                         unsigned xr=(ext>>12)&7u;
	shlr8	r0	!, tmp1044
	shlr2	r0	!, tmp1044
	shlr2	r0	!, tmp1044
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:273:                         u32 index=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	bt.s	.L2499		!
	and	#7,r0	!, xr
	bra	.L2311	!
	mov	r0,r1	! xr, tmp1457
.L2499:
	shll2	r0	!, tmp1052
	mov.l	@(r0,r11),r2	! cpu.d_regs[xr_497].l, index
.L2002:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:274:                         if(!(ext&0x800u))index=(u32)(s32)(s16)index;
	mov.l	@(32,r15),r0	! %sfp,
	mov.w	.L2403,r1	!,
	tst	r1,r0	!,
	bf	.L2579		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:274:                         if(!(ext&0x800u))index=(u32)(s32)(s16)index;
	exts.w	r2,r2	! index, index
.L2579:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:275:                         address+=index+(u32)(s32)(s8)ext;cost+=10;
	exts.b	r0,r1	!, _608
	mov.l	@(36,r15),r0	! %sfp,
	add	r0,r1	!, _296
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:275:                         address+=index+(u32)(s32)(s8)ext;cost+=10;
	add	r1,r2	! _296, index
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:275:                         address+=index+(u32)(s32)(s8)ext;cost+=10;
	mov.l	@(24,r15),r1	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:275:                         address+=index+(u32)(s32)(s8)ext;cost+=10;
	mov.l	r2,@(32,r15)	! index, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:275:                         address+=index+(u32)(s32)(s8)ext;cost+=10;
	add	#10,r1	!,
	bra	.L1998	!
	mov.l	r1,@(24,r15)	!, %sfp
	.align 1
.L2308:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:292:                 else if(dmode==1u)cpu.a_regs[dreg].l=size==2u?(u32)(s32)(s16)value:value;
	cmp/eq	#2,r0	!,
	bf.s	.L2022		!
	mov.l	@(32,r15),r1	! %sfp,
	exts.w	r1,r1	!,
	mov.l	r1,@(32,r15)	!, %sfp
.L2022:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:292:                 else if(dmode==1u)cpu.a_regs[dreg].l=size==2u?(u32)(s32)(s16)value:value;
	shll2	r2	!, tmp1453
	mov.l	@(32,r15),r7	! %sfp,
	add	r11,r2	! tmp1402, tmp1454
	mov.l	@(44,r15),r5	! %sfp, last_valid
	mov.l	r7,@(32,r2)	!, cpu.a_regs[dreg_525].l
	bra	.L1950	!
	mov.l	@(36,r15),r4	! %sfp, fault
	.align 1
.L2067:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:217:             }else cost=wide?12:8;
	bra	.L1950	!
	mov.l	r0,@(24,r15)	!, %sfp
	.align 1
.L2065:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:204:                     }else cost=14;
	bra	.L1971	!
	mov.l	r0,@(24,r15)	!, %sfp
	.align 1
.L2292:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:181:                 next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	bf.s	.L1968		!
	mov	r2,r0	! _430,
	mov	r14,r13	! pc, target
	add	#4,r13	!, target
.L2495:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:181:                 next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	bra	.L2571	!
	mov	r13,r4	! target, fault
	.align 1
.L1965:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:178:                 if(lea)cpu.a_regs[(opcode>>9)&7u].l=address;
	shlr8	r0	!, tmp1301
	shlr	r0		! tmp1301
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:178:                 if(lea)cpu.a_regs[(opcode>>9)&7u].l=address;
	and	#7,r0	!, tmp1305
	shll2	r0	!, tmp1305
	add	#32,r0	!, tmp1306
	mov.l	r7,@(r0,r11)	! address, cpu.a_regs[_79].l
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:180:                 cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.l	@(24,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:180:                 cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.l	.L2404,r7	!, tmp1308
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:180:                 cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.b	@(r0,r7),r7	! lea_cost,
	extu.b	r7,r7	! tmp1309,
	mov.l	r7,@(24,r15)	!, %sfp
	bra	.L2044	!
	mov.l	@(28,r15),r7	! %sfp, address
	.align 1
.L1958:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:154:                     else if(mode==7u && reg==1u){
	tst	r6,r6	!
	bt.s	.L1959		!
	mov	#40,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov.l	@(32,r15),r7	! %sfp, tmp796
	add	r14,r7	! pc, tmp796
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:155:                         address=((u32)ext<<16)|native_hot_rom_word(program+pc+4u);index=4;
	mov.w	@(4,r7),r0	!, tmp796,
	extu.w	r0,r7	!, MEM[(const NativeHotRomWord * {ref-all})_56]
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:155:                         address=((u32)ext<<16)|native_hot_rom_word(program+pc+4u);index=4;
	mov.l	@(36,r15),r0	! %sfp, tmp799
	shll16	r0	!, tmp799
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:155:                         address=((u32)ext<<16)|native_hot_rom_word(program+pc+4u);index=4;
	or	r0,r7		! tmp799, address
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:155:                         address=((u32)ext<<16)|native_hot_rom_word(program+pc+4u);index=4;
	mov	#4,r0	!,
	bra	.L1954	!
	mov.l	r0,@(24,r15)	!, %sfp
	.align 1
.L2291:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:152:                     if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	shll2	r7	!, tmp1475
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:152:                     if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	mov	#40,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:152:                     if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	add	r11,r7	! tmp1402, tmp1476
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:152:                     if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	mov.w	@(r0,r15),r6	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:152:                     if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	mov.l	@(32,r7),r7	! cpu.a_regs[reg_352].l, cpu.a_regs[reg_352].l
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:152:                     if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	exts.w	r6,r0	!, _479
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:152:                     if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	add	r0,r7	! _479, address
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:152:                     if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	mov	#1,r0	!,
	bra	.L1954	!
	mov.l	r0,@(24,r15)	!, %sfp
	.align 1
.L1966:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:180:                 cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.l	.L2405,r6	!, tmp1340
	mov.b	@(r0,r6),r6	! jump_cost,
	extu.b	r6,r6	! tmp1341,
	bra	.L2044	!
	mov.l	r6,@(24,r15)	!, %sfp
	.align 1
.L2025:
	tst	#1,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:297:                     else if(dmode==5u){
	mov.l	@(48,r15),r0	! %sfp,
	movt	r1		! _697
	cmp/eq	#5,r0	!,
	bt	.L2498		!
	bra	.L2027
	nop	!
.L2498:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2406,r7	!, tmp1157
	cmp/hi	r7,r13	! tmp1157, target
	bt.s	.L2494		!
	tst	r1,r1	! _697
	bt.s	.L2494		!
	mov	r13,r0	! target,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov.l	@r3,r1	! program, program
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:300:                         next+=2u;cost+=8;
	mov.l	@(36,r15),r13	! %sfp, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:299:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)native_hot_rom_word(program+next);
	mov.w	@(r0,r1),r7	! MEM[(const NativeHotRomWord * {ref-all})_189], MEM[(const NativeHotRomWord * {ref-all})_189]
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:299:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)native_hot_rom_word(program+next);
	mov	r2,r1	! dreg, tmp1449
	shll2	r1	!, tmp1449
	add	r11,r1	! tmp1402, tmp1450
	mov.l	@(32,r1),r1	! cpu.a_regs[dreg_525].l, cpu.a_regs[dreg_525].l
	add	r1,r7	! cpu.a_regs[dreg_525].l, MEM[(const NativeHotRomWord * {ref-all})_189]
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:300:                         next+=2u;cost+=8;
	mov.l	@(24,r15),r1	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:299:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)native_hot_rom_word(program+next);
	mov.l	r7,@(20,r15)	! MEM[(const NativeHotRomWord * {ref-all})_189], %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:300:                         next+=2u;cost+=8;
	add	#8,r1	!,
	bra	.L2026	!
	mov.l	r1,@(24,r15)	!, %sfp
	.align 1
.L2309:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:306:                     if(size==4u)cost+=4;
	add	#4,r1	!,
	bra	.L2029	!
	mov.l	r1,@(24,r15)	!, %sfp
	.align 1
.L1968:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:181:                 next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	cmp/eq	#1,r0	!,
	bf	.L2495		!
	mov	r14,r13	! pc, target
	bra	.L1967	!
	add	#6,r13	!, target
	.align 1
.L1959:
	mov.w	@(r0,r15),r0	! %sfp,
	exts.w	r0,r6	!, _573
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:156:                     }else if(mode==7u && reg==2u){address=pc+2u+(u32)(s32)(s16)ext;index=5;}
	mov	r2,r0	! _430, tmp1483
	cmp/eq	#2,r0	!, tmp1483
	bf.s	.L1960		!
	tst	r7,r7	! _33
	bt.s	.L1960		!
	mov	r6,r7	! _573, address
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:156:                     }else if(mode==7u && reg==2u){address=pc+2u+(u32)(s32)(s16)ext;index=5;}
	mov	#5,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:156:                     }else if(mode==7u && reg==2u){address=pc+2u+(u32)(s32)(s16)ext;index=5;}
	add	r13,r7	! target, address
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:156:                     }else if(mode==7u && reg==2u){address=pc+2u+(u32)(s32)(s16)ext;index=5;}
	bra	.L1954	!
	mov.l	r0,@(24,r15)	!, %sfp
	.align 1
.L2403:
	.short	2048
.L2407:
	.align 2
.L2406:
	.long	786430
.L2404:
	.long	_lea_cost.6875
.L2405:
	.long	_jump_cost.6876
	.align 1
.L2050:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:57:         if(size==1u)return program[address];
	mov.l	@r3,r1	! program, program
	.align 1
.L2565:
	mov.l	r13,@(36,r15)	! target, %sfp
	mov.b	@(r0,r1),r1	! *_761,
	mov	#1,r0	!,
	extu.b	r1,r2	! *_761, high
	mov.l	r0,@(28,r15)	!, %sfp
	mov.l	r0,@(44,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:287:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	add	#127,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:57:         if(size==1u)return program[address];
	mov.l	@(40,r15),r13	! %sfp, target
	mov.l	r2,@(32,r15)	! high, %sfp
	mov.w	.L2414,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:287:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	bra	.L2010	!
	mov.l	r0,@(40,r15)	!, %sfp
	.align 1
.L2307:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L2409,r2	!, _615
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.w	.L2410,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	add	r0,r2	!, _615
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	@(28,r15),r0	! %sfp,
	sub	r0,r1	!, tmp1083
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	cmp/hi	r1,r2	! tmp1083, _615
	bf.s	.L2544		!
	mov.l	@(32,r15),r0	! %sfp,
.L2494:
	bra	.L2557	!
	mov.l	@(4,r15),r1	! %sfp,
.L2544:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:56:     if(address<CN_PROGRAM_BYTES){
	mov.l	.L2411,r1	!, tmp1085
	cmp/hi	r1,r0	! tmp1085,
	bf	.L2497		!
	bra	.L2572	!
	mov	r2,r1	! _615, _775
.L2497:
	bra	.L2573	!
	mov.l	@(32,r15),r0	! %sfp,
	.align 1
.L1960:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:158:                         unsigned xr=(ext>>12)&7u;
	mov.l	@(36,r15),r0	! %sfp, tmp803
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:159:                         u32 value=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	cmp/pz	r6	! _573
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:158:                         unsigned xr=(ext>>12)&7u;
	shlr8	r0	!, tmp803
	shlr2	r0	!, tmp803
	shlr2	r0	!, tmp803
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:159:                         u32 value=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	bf.s	.L2312		!
	and	#7,r0	!, xr
	shll2	r0	!, tmp811
	mov.l	@(r0,r11),r0	! cpu.d_regs[xr_370].l,
	mov.l	r0,@(24,r15)	!, %sfp
.L1962:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:160:                         if(!(ext&0x800u))value=(u32)(s32)(s16)value;
	mov.l	@(36,r15),r6	! %sfp,
	mov.w	.L2412,r7	!,
	tst	r7,r6	!,
	bf.s	.L2580		!
	mov	r1,r0	! _431,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:160:                         if(!(ext&0x800u))value=(u32)(s32)(s16)value;
	mov.l	@(24,r15),r0	! %sfp,
	exts.w	r0,r0	!,
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:161:                         address=(mode==6u?cpu.a_regs[reg].l:pc+2u)+value+(u32)(s32)(s8)ext;
	mov	r1,r0	! _431,
.L2580:
	mov.l	@(36,r15),r7	! %sfp,
	cmp/eq	#6,r0	!,
	bt.s	.L2313		!
	exts.b	r7,r6	!, _500
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:161:                         address=(mode==6u?cpu.a_regs[reg].l:pc+2u)+value+(u32)(s32)(s8)ext;
	mov	r13,r7	! target, tmp1342
	add	r6,r7	! _500, tmp1342
	mov.l	@(24,r15),r6	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:162:                         index=mode==6u?2u:6u;
	mov	#6,r0	!,
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:161:                         address=(mode==6u?cpu.a_regs[reg].l:pc+2u)+value+(u32)(s32)(s8)ext;
	bra	.L1954	!
	add	r6,r7	!, address
	.align 1
.L2303:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:62:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	and	#1,r0	!,
	mov.l	r0,@(44,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:62:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	mov.l	@(32,r15),r0	! %sfp,
	tst	#1,r0	!,
	bt.s	.L2014		!
	mov	#1,r0	!,
	mov.l	@(44,r15),r0	! %sfp,
	extu.b	r2,r2	! pretmp_858, high
	mov.l	r2,@(32,r15)	! high, %sfp
	mov.l	r0,@(28,r15)	!, %sfp
.L2281:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:287:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.w	.L2413,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:62:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	mov.l	r13,@(36,r15)	! target, %sfp
	mov.w	.L2414,r1	!,
	mov.l	@(40,r15),r13	! %sfp, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:287:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	bra	.L2010	!
	mov.l	r0,@(40,r15)	!, %sfp
	.align 1
.L2310:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:270:                     if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
	add	r1,r0	! _878,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:270:                     if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
	mov.l	@(24,r15),r1	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:270:                     if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
	mov.l	r0,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:270:                     if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
	add	#8,r1	!,
	bra	.L1998	!
	mov.l	r1,@(24,r15)	!, %sfp
	.align 1
.L2312:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:159:                         u32 value=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	mov	r0,r7	! xr, tmp1473
	shll2	r7	!, tmp1473
	add	r11,r7	! tmp1402, tmp1474
	mov.l	@(32,r7),r7	! cpu.a_regs[xr_370].l,
	bra	.L1962	!
	mov.l	r7,@(24,r15)	!, %sfp
	.align 1
.L2311:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:273:                         u32 index=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	shll2	r1	!, tmp1457
	add	r11,r1	! tmp1402, tmp1458
	bra	.L2002	!
	mov.l	@(32,r1),r2	! cpu.a_regs[xr_497].l, index
	.align 1
.L2313:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:161:                         address=(mode==6u?cpu.a_regs[reg].l:pc+2u)+value+(u32)(s32)(s8)ext;
	mov	r2,r7	! _430, tmp1470
	shll2	r7	!, tmp1470
	add	r11,r7	! tmp1402, tmp1471
	mov.l	@(32,r7),r7	! cpu.a_regs[reg_352].l, cpu.a_regs[reg_352].l
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:162:                         index=mode==6u?2u:6u;
	mov	#2,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:161:                         address=(mode==6u?cpu.a_regs[reg].l:pc+2u)+value+(u32)(s32)(s8)ext;
	add	r6,r7	! _500, tmp822
	mov.l	@(24,r15),r6	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:162:                         index=mode==6u?2u:6u;
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:161:                         address=(mode==6u?cpu.a_regs[reg].l:pc+2u)+value+(u32)(s32)(s8)ext;
	bra	.L1954	!
	add	r6,r7	!, address
	.align 1
.L2014:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-dispatch/src/native_hot_control.inc:62:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	shlr8	r2	!, high
	mov.l	r2,@(32,r15)	! high, %sfp
	bra	.L2281	!
	mov.l	r0,@(44,r15)	!, %sfp
	.align 1
.L2414:
	.short	255
.L2410:
	.short	16384
.L2412:
	.short	2048
.L2413:
	.short	128
.L2415:
	.align 2
.L2409:
	.long	-1589248
.L2411:
	.long	786431
	.size	_native_hot_run, .-_native_hot_run
