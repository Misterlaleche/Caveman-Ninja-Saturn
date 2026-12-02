_native_hot_run:
	mov.l	r8,@-r15	!,
	mov.l	r9,@-r15	!,
	mov.l	r10,@-r15	!,
	mov.l	r11,@-r15	!,
	mov.l	r12,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:100:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved() ||
	mov.l	.L411,r9	!, tmp1422
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:99: {
	mov.l	r13,@-r15	!,
	mov	r4,r13	! opcode, opcode
	mov.l	r14,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:100:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved() ||
	mov.l	@(52,r9),r8	! cpu.cycles_remaining, remaining
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:99: {
	sts.l	pr,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:100:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved() ||
	cmp/pl	r8	! remaining
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:100:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved() ||
	mov.l	.L412,r11	!, tmp1420
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:100:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved() ||
	bf.s	.L18		!
	add	#-48,r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:340:     if(native_slice_callbacks_trusted)
	mov.l	.L413,r1	!, tmp602
	mov.b	@r1,r1	! native_slice_callbacks_trusted, native_slice_callbacks_trusted
	tst	r1,r1	! native_slice_callbacks_trusted
	bf	.L376		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:344:     return execution_is_unobserved() && cpu.int_ack==interrupt_ack &&
	mov.l	.L414,r0	!, tmp639
	jsr	@r0	! tmp639
	mov.l	r5,@r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:346:         !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	tst	r0,r0	! _535
	bt.s	.L18		!
	mov.l	@r15,r5	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:344:     return execution_is_unobserved() && cpu.int_ack==interrupt_ack &&
	mov.l	@(60,r9),r2	! cpu.int_ack, cpu.int_ack
	mov.l	.L415,r1	!, tmp642
	cmp/eq	r1,r2	! tmp642, cpu.int_ack
	bf.s	.L679		!
	mov	#0,r0	!, <retval>
	bra	.L377
	nop	!
.L18:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:101:        ((uintptr_t)program&1u))return 0;
	mov	#0,r0	!, <retval>
.L679:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:311: }
	add	#48,r15	!,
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
.L376:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov.l	@(32,r9),r1	! cpu.model, cpu.model
	tst	r1,r1	! cpu.model
	bf.s	.L679		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:316:     return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
	mov	r11,r2	! tmp1420, tmp609
	add	#96,r2	!, tmp609
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:316:     return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
	mov.b	@(4,r2),r0	!, tmp609,
	tst	r0,r0	! cpu.stopped
	bf.s	.L679		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:316:     return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
	mov.b	@(5,r2),r0	!, tmp609, cpu.trace_pending
	tst	r0,r0	! cpu.trace_pending
	bf.s	.L679		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov	r11,r2	! tmp1420, tmp617
	add	#64,r2	!, tmp617
	mov.w	@(8,r2),r0	!, tmp617, tmp1519
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:316:     return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
	cmp/pz	r0	! tmp1519
	bf.s	.L18		!
	extu.w	r0,r1	!, _551
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov	r11,r0	! tmp1420, tmp621
	add	#80,r0	!, tmp621
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov.b	@(8,r0),r0	!, tmp621, cpu.nmi_pending
	tst	r0,r0	! cpu.nmi_pending
	bf.s	.L679		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:318:        cpu.irq_level<=(int)((cpu.sr>>8)&7u);
	mov	r1,r0	! _551, tmp626
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov.l	@(20,r2),r1	! cpu.irq_level, cpu.irq_level
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:318:        cpu.irq_level<=(int)((cpu.sr>>8)&7u);
	shlr8	r0	!, tmp626
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:318:        cpu.irq_level<=(int)((cpu.sr>>8)&7u);
	and	#7,r0	!, tmp629
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	cmp/gt	r0,r1	! tmp629, cpu.irq_level
	bt.s	.L679		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:342:             !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	mov	r2,r6	!,
	add	#64,r6	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:341:         return native_cpu_state_is_unobserved() &&
	mov.b	@(7,r6),r0	!,, cpu.operand_program_space
	tst	r0,r0	! cpu.operand_program_space
	bf.s	.L18		!
	mov.l	r6,@(8,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:342:             !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	mov.l	@(8,r15),r7	! %sfp,
.L680:
	mov.b	@(6,r7),r0	!,, cpu.fault_bus_word_valid
	tst	r0,r0	! cpu.fault_bus_word_valid
	bf.s	.L679		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:101:        ((uintptr_t)program&1u))return 0;
	mov.l	.L416,r1	!, tmp657
	mov.l	@r1,r6	! program, _3
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:100:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved() ||
	mov	r6,r0	! _3,
	tst	#1,r0	!,
	bf.s	.L18		!
	mov	#0,r4	!, retired
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:102:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	.L417,r1	!, tmp1419
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:104:     unsigned retired=0,last_valid=cpu.fault_pc_valid;
	mov.l	@(8,r15),r7	! %sfp,
	mov	r6,r10	! _3, _3
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:103:     u16 last_ir=cpu.ir;
	mov.w	@(10,r1),r0	!, tmp1419, cpu.ir
	extu.w	r0,r0	! cpu.ir,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:102:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	@(4,r1),r2	! cpu.ppc,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:102:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	@(56,r1),r3	! cpu.fault_pc,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:103:     u16 last_ir=cpu.ir;
	mov.l	r0,@(16,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:104:     unsigned retired=0,last_valid=cpu.fault_pc_valid;
	mov.b	@(2,r7),r0	!,, cpu.fault_pc_valid
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:102:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	@(0,r1),r12	! cpu.pc, pc
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:104:     unsigned retired=0,last_valid=cpu.fault_pc_valid;
	extu.b	r0,r0	! cpu.fault_pc_valid,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:102:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	r2,@(4,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:102:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	r3,@(20,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:104:     unsigned retired=0,last_valid=cpu.fault_pc_valid;
	mov.l	r0,@(12,r15)	!, %sfp
.L21:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:110:         if(kind>=HOT_MOVE){
	mov	#6,r2	!, tmp670
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:107:         u32 next=pc+2u,next_fault=fault;
	mov	r12,r14	! pc, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:110:         if(kind>=HOT_MOVE){
	cmp/hi	r2,r5	! tmp670, kind
	bt.s	.L676		!
	add	#2,r14	!, target
	bra	.L23	!
	mov	r5,r0	! kind,
.L676:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:111:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
	mov	r13,r0	! opcode, tmp671
	shlr2	r0	!, tmp671
	shlr	r0		! tmp671
	mov	#7,r7	!, _157
	and	r0,r7	! tmp671, _157
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:113:             if(kind==HOT_MOVE){
	mov	r5,r0	! kind,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:111:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
	mov	#7,r2	!, reg
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:113:             if(kind==HOT_MOVE){
	cmp/eq	#7,r0	!,
	bf.s	.L675		!
	and	r13,r2	! opcode, reg
	bra	.L378	!
	mov	r13,r6	! opcode, tmp676
.L675:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:123:                 if(mode==1u || (mode==7u && reg!=1u))break;
	mov	r7,r0	! _157,
	cmp/eq	#1,r0	!,
	bt	.L525		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:123:                 if(mode==1u || (mode==7u && reg!=1u))break;
	cmp/eq	#7,r0	!, tmp1522
	bf.s	.L184		!
	mov	r2,r0	! reg,
	cmp/eq	#1,r0	!,
	bf	.L525		!
.L184:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:124:                 if(kind==HOT_BTST){
	mov	r5,r0	! kind,
	cmp/eq	#8,r0	!,
	bf	.L673		!
	bra	.L379	!
	tst	r7,r7	! _157
.L673:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:132:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov	r13,r0	! opcode, tmp728
	shlr2	r0	!, tmp728
	shlr2	r0	!, tmp728
	shlr2	r0	!, tmp728
	mov	#3,r3	!, _401
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:132:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	tst	#3,r0	!, tmp728
	bf.s	.L672		!
	and	r0,r3	! tmp728, _401
	bra	.L154	!
	mov	#1,r0	!,
.L672:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:132:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov	r3,r0	! _401,
	cmp/eq	#1,r0	!,
	bf	.L671		!
	bra	.L380	!
	mov	#2,r0	!,
.L671:
	mov	#4,r0	!,
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:133:                     unsigned bytes=size==4u?4u:2u;
	mov	#4,r3	!, _243
.L37:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r14,r0	! target,
	tst	#1,r0	!,
	bf	.L525		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L419,r6	!, tmp733
	sub	r3,r6	! _243, tmp733
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	cmp/hi	r6,r14	! tmp733, target
	bt.s	.L525		!
	add	r3,r14	! _243, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:135:                     source=native_hot_rom_word(program+next);
	mov.w	@(r0,r10),r6	! MEM[(const NativeHotRomWord * {ref-all})_26],
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:136:                     if(size==4u)source=(source<<16)|native_hot_rom_word(program+next+2u);
	mov.l	@(24,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:135:                     source=native_hot_rom_word(program+next);
	extu.w	r6,r6	! MEM[(const NativeHotRomWord * {ref-all})_26],
	mov.l	r6,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:136:                     if(size==4u)source=(source<<16)|native_hot_rom_word(program+next+2u);
	cmp/eq	#4,r0	!,
	bt.s	.L381		!
	mov	#8,r6	!, cost
.L31:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:140:             if(mode==0u)value=cpu.d_regs[reg].l;
	tst	r7,r7	! _157
.L698:
	bt.s	.L699		!
	mov	r2,r0	! reg, tmp741
.L42:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:142:             else if(mode==7u && reg==4u){
	mov	r7,r0	! _157,
	cmp/eq	#7,r0	!,
	movt	r3		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:142:             else if(mode==7u && reg==4u){
	mov	r2,r0	! reg, tmp1523
	cmp/eq	#4,r0	!, tmp1523
	bf.s	.L529		!
	mov.l	r3,@(36,r15)	!, %sfp
	tst	r3,r3	!
	bf	.L670		!
.L529:
	bra	.L44	!
	mov	r7,r0	! _157,
.L670:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:143:                 unsigned bytes=size==4u?4u:2u;
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	bf	.L669		!
	bra	.L159	!
	mov	#4,r2	!, _246
.L669:
	mov	#2,r2	!, _246
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r14,r0	! target,
.L692:
	tst	#1,r0	!,
	bf	.L525		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L419,r3	!, tmp755
	sub	r2,r3	! _246, tmp755
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	cmp/hs	r14,r3	! target, tmp755
	bt	.L552		!
.L525:
	bra	.L678	!
	mov	r4,r10	! retired, retired
.L552:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:145:                 value=native_hot_rom_word(program+next);
	mov.w	@(r0,r10),r3	! MEM[(const NativeHotRomWord * {ref-all})_38],
	add	r14,r2	! target, _246
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:146:                 if(size==4u)value=(value<<16)|native_hot_rom_word(program+next+2u);
	mov.l	@(24,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:145:                 value=native_hot_rom_word(program+next);
	extu.w	r3,r3	! MEM[(const NativeHotRomWord * {ref-all})_38], high
	mov.l	r2,@(32,r15)	! _246, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:146:                 if(size==4u)value=(value<<16)|native_hot_rom_word(program+next+2u);
	cmp/eq	#4,r0	!,
	bf.s	.L668		!
	mov	#4,r2	!, _247
	bra	.L382	!
	mov	r3,r2	! high, _39
.L668:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:147:                 next+=bytes;cost+=size==4u?8:4;
	add	r2,r6	! _247, cost
	bra	.L41	!
	mov.l	@(32,r15),r14	! %sfp, target
	.align 1
.L377:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:345:         !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
	mov.l	.L420,r1	!, tmp645
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:344:     return execution_is_unobserved() && cpu.int_ack==interrupt_ack &&
	mov.l	@(12,r1),r2	! cpu.reset_cb, cpu.reset_cb
	tst	r2,r2	! cpu.reset_cb
	bf	.L532		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:345:         !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
	mov.l	@(16,r1),r2	! cpu.tas_cb, cpu.tas_cb
	tst	r2,r2	! cpu.tas_cb
	bf	.L532		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:345:         !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
	mov.l	@(20,r1),r1	! cpu.illg_cb, cpu.illg_cb
	tst	r1,r1	! cpu.illg_cb
	bf	.L532		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:346:         !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	mov.l	.L421,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:345:         !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
	mov.b	@(7,r1),r0	!,, cpu.operand_program_space
	tst	r0,r0	! cpu.operand_program_space
	bt.s	.L539		!
	mov.l	r1,@(8,r15)	!, %sfp
.L532:
	bra	.L679	!
	mov	#0,r0	!, <retval>
.L539:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/board.c:342:             !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	bra	.L680	!
	mov.l	@(8,r15),r7	! %sfp,
.L422:
	.align 2
.L411:
	.long	_cpu+188
.L412:
	.long	_cpu
.L413:
	.long	_native_slice_callbacks_trusted.lto_priv.215
.L414:
	.long	_execution_is_unobserved.lto_priv.227
.L415:
	.long	_interrupt_ack.lto_priv.183
.L416:
	.long	_program.lto_priv.219
.L417:
	.long	_cpu+64
.L419:
	.long	786432
.L420:
	.long	_cpu+252
.L421:
	.long	_cpu+128
	.align 1
.L381:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov	r10,r6	! _3, tmp737
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:136:                     if(size==4u)source=(source<<16)|native_hot_rom_word(program+next+2u);
	mov.l	@(28,r15),r3	! %sfp, _27
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	add	r12,r6	! pc, tmp737
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:136:                     if(size==4u)source=(source<<16)|native_hot_rom_word(program+next+2u);
	mov.w	@(4,r6),r0	!, tmp737,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:136:                     if(size==4u)source=(source<<16)|native_hot_rom_word(program+next+2u);
	shll16	r3	!, _27
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:136:                     if(size==4u)source=(source<<16)|native_hot_rom_word(program+next+2u);
	extu.w	r0,r6	!, MEM[(const NativeHotRomWord * {ref-all})_29]
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:136:                     if(size==4u)source=(source<<16)|native_hot_rom_word(program+next+2u);
	or	r3,r6		! _27, MEM[(const NativeHotRomWord * {ref-all})_29]
	mov.l	r6,@(28,r15)	! MEM[(const NativeHotRomWord * {ref-all})_29], %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:137:                     next+=bytes;cost=(size==4u?8:4)+(size==4u && mode==0u?6:4);
	tst	r7,r7	! _157
	bt.s	.L39		!
	mov	#14,r6	!, cost
	bra	.L383	!
	mov	#12,r6	!, cost
.L39:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:140:             if(mode==0u)value=cpu.d_regs[reg].l;
	mov	r2,r0	! reg, tmp741
.L699:
	shll2	r0	!, tmp741
	mov.l	@(r0,r11),r3	! cpu.d_regs[reg_289].l, high
.L41:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:172:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#1,r0	!,
	bt	.L665		!
	bra	.L681	!
	cmp/eq	#2,r0	!,
.L665:
	extu.b	r3,r0	! high,
	mov.l	@(20,r15),r2	! %sfp,
	mov.l	r0,@(32,r15)	!, %sfp
	mov	#0,r0	!,
	mov.l	r0,@(44,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:173:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.w	.L423,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:172:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	r2,@(36,r15)	!, %sfp
	mov.w	.L424,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:173:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.l	r0,@(40,r15)	!, %sfp
.L60:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:175:             if(kind==HOT_MOVE){
	mov	r5,r0	! kind,
	cmp/eq	#7,r0	!,
	bf	.L664		!
	bra	.L384	!
	mov	r13,r3	! opcode, tmp852
.L664:
	mov.w	@(8,r1),r0	!, tmp1419, cpu.sr
	extu.w	r0,r0	! cpu.sr,
	mov.l	r0,@(12,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:197:             }else if(kind==HOT_BTST){
	mov	r5,r0	! kind,
	cmp/eq	#8,r0	!,
	bf.s	.L663		!
	mov.l	@(28,r15),r0	! %sfp, source
	bra	.L385	!
	mov.l	@(12,r15),r5	! %sfp, _92
.L663:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:206:                 source&=mask;u32 result=(value-source)&mask;
	mov.l	@(32,r15),r7	! %sfp, _97
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:206:                 source&=mask;u32 result=(value-source)&mask;
	and	r2,r0	! _1037, source
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:206:                 source&=mask;u32 result=(value-source)&mask;
	sub	r0,r7	! source, _97
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:206:                 source&=mask;u32 result=(value-source)&mask;
	mov	r7,r5	! _97,
	and	r2,r5	! _1037,
	mov.l	r5,@(16,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:207:                 unsigned flags=(source>value?1u:0u)|
	mov.l	@(32,r15),r5	! %sfp,
	cmp/hi	r5,r0	!, source
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:208:                     (((source^value)&(result^value)&sign)?2u:0u)|
	mov.l	@(28,r15),r5	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:207:                 unsigned flags=(source>value?1u:0u)|
	movt	r0		!
	mov.l	r0,@(4,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:208:                     (((source^value)&(result^value)&sign)?2u:0u)|
	xor	r3,r5	! high,
	mov.l	r5,@(28,r15)	!, %sfp
	xor	r7,r3	! _97, tmp979
	mov.l	@(40,r15),r5	! %sfp,
	and	r5,r2	!, tmp977
	mov.l	@(28,r15),r5	! %sfp,
	and	r5,r2	!, tmp978
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:208:                     (((source^value)&(result^value)&sign)?2u:0u)|
	tst	r3,r2	! tmp979, tmp978
	bt.s	.L700		!
	mov.l	@(16,r15),r7	! %sfp,
	or	#2,r0		!, _639
.L700:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:209:                     (result?0u:4u)|((result&sign)?8u:0u);
	tst	r7,r7	!
	bf.s	.L662		!
	mov.l	@(40,r15),r2	! %sfp,
	bra	.L89	!
	or	#4,r0		!, _639
.L662:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:209:                     (result?0u:4u)|((result&sign)?8u:0u);
	tst	r7,r2	!,
	bt.s	.L689		!
	mov.l	@(12,r15),r3	! %sfp,
	or	#8,r0		!, _639
.L689:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:210:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	mov	#-16,r2	!, tmp985
	and	r3,r2	!, tmp984
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:210:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	or	r2,r0		! tmp984, tmp988
.L373:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:204:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov.w	r0,@(8,r1)	!,, tmp1419
.L685:
	mov.l	@(36,r15),r2	! %sfp,
	mov.l	@(44,r15),r0	! %sfp,
	mov.l	r2,@(20,r15)	!, %sfp
	mov.l	r0,@(12,r15)	!, %sfp
.L72:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:300:         pc=next;remaining-=cost;++retired;
	sub	r6,r8	! cost, remaining
.L690:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:303:         if(remaining<=0 || native_dispatch_entry(pc) || !native_hot_rom(pc,2))break;
	cmp/pl	r8	! remaining
	bf.s	.L177		!
	add	#1,r4	!, retired
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_dispatch.inc:212:     if(pc>=0x46038u)return 0;
	mov.l	.L425,r2	!, tmp1203
	cmp/hi	r2,r14	! tmp1203, target
	bt	.L121		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_dispatch.inc:213:     unsigned page=native_dispatch_pages[pc>>8];
	mov.l	.L426,r2	!, tmp1205
	mov	r14,r0	! target, tmp1206
	shlr8	r0	!, tmp1206
	mov.b	@(r0,r2),r2	! native_dispatch_pages,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r14,r0	! target, tmp1209
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	extu.b	r2,r3	!, tmp1211
	mov.l	.L427,r2	!, tmp1204
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r0	!, tmp1209
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shll2	r3	!, tmp1211
	shll2	r3	!, tmp1211
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r0	!, tmp1209
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	and	#15,r0	!, tmp1210
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	add	r3,r2	! tmp1211, tmp1212
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov.b	@(r0,r2),r3	! native_dispatch_entries, tmp1487
	mov	r14,r0	! target, tmp1215
	mov.l	.L428,r2	!, tmp1214
	and	#15,r0	!, tmp1215
	mov.b	@(r0,r2),r2	! bit, tmp1486
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:303:         if(remaining<=0 || native_dispatch_entry(pc) || !native_hot_rom(pc,2))break;
	tst	r2,r3	! tmp1486, tmp1487
	bf	.L177		!
.L121:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L429,r2	!,
	cmp/hs	r14,r2	! target,
	bf.s	.L177		!
	mov	r14,r2	! target, tmp1485
	shlr	r2		! tmp1485
	bt	.L177		!
	bra	.L386	!
	mov	r14,r0	! target,
.L177:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:22:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	mov.l	r13,@(16,r15)	! opcode, %sfp
.L683:
	mov	r4,r10	! retired, retired
	mov.l	r12,@(4,r15)	! pc, %sfp
	mov	r14,r12	! target, pc
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:307:     if(!retired)return 0;
	tst	r10,r10	! retired
.L682:
	bf.s	.L667		!
	mov.l	@(4,r15),r2	! %sfp,
	bra	.L679	!
	mov	#0,r0	!, <retval>
.L667:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	@(16,r15),r0	! %sfp,
	mov.w	r0,@(10,r1)	!,, tmp1419
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	mov.l	@(12,r15),r0	! %sfp, tmp1309
	mov.l	@(8,r15),r3	! %sfp,
	and	#1,r0	!, tmp1309
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	r2,@(4,r1)	!, cpu.ppc
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	mov.l	@(20,r15),r2	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	mov.b	r0,@(2,r3)	! tmp1309,,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	mov	#0,r0	!, tmp1312
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	r12,@(0,r1)	! pc, cpu.pc
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	mov.l	r2,@(56,r1)	!, cpu.fault_pc
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	mov.l	r0,@(40,r1)	! tmp1312, cpu.exception_thrown
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_kernels.inc:17:     cpu.fault_program_access=false;cpu.fault_valid=false;cpu.group0_fault=false;
	mov.l	.L430,r1	!, tmp1314
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	r8,@(52,r9)	! remaining, cpu.cycles_remaining
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	mov	r1,r2	! tmp1314, tmp1322
	add	#-30,r2	!, tmp1322
	mov.w	r0,@(16,r2)	! tmp1312,, tmp1322
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	add	#-14,r1	!, tmp1326
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:309:     board_native_hot_control_instructions+=retired;
	mov.l	.L431,r2	!, tmp1329
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_kernels.inc:17:     cpu.fault_program_access=false;cpu.fault_valid=false;cpu.group0_fault=false;
	mov.w	r0,@(16,r1)	! tmp1312,, tmp1326
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_kernels.inc:17:     cpu.fault_program_access=false;cpu.fault_valid=false;cpu.group0_fault=false;
	mov.w	r0,@(24,r1)	! tmp1312,, tmp1326
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	mov.b	r0,@(2,r1)	! tmp1315,, tmp1326
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:310:     return 1;
	mov	#1,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:309:     board_native_hot_control_instructions+=retired;
	mov.l	@r2,r1	! board_native_hot_control_instructions, board_native_hot_control_instructions
	add	r10,r1	! retired, tmp1331
	mov.l	r1,@r2	! tmp1331, board_native_hot_control_instructions
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:311: }
	add	#48,r15	!,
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
.L382:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov	r10,r3	! _3, tmp759
	add	r14,r3	! target, tmp759
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:146:                 if(size==4u)value=(value<<16)|native_hot_rom_word(program+next+2u);
	mov.w	@(2,r3),r0	!, tmp759,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:146:                 if(size==4u)value=(value<<16)|native_hot_rom_word(program+next+2u);
	shll16	r2	!, _39
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:146:                 if(size==4u)value=(value<<16)|native_hot_rom_word(program+next+2u);
	extu.w	r0,r3	!, MEM[(const NativeHotRomWord * {ref-all})_41]
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:146:                 if(size==4u)value=(value<<16)|native_hot_rom_word(program+next+2u);
	or	r2,r3		! _39, high
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:147:                 next+=bytes;cost+=size==4u?8:4;
	mov	#8,r2	!, _247
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:147:                 next+=bytes;cost+=size==4u?8:4;
	add	r2,r6	! _247, cost
	bra	.L41	!
	mov.l	@(32,r15),r14	! %sfp, target
	.align 1
.L378:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:114:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	mov	r13,r0	! opcode, tmp677
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:114:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr8	r6	!, tmp676
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:114:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr2	r0	!, tmp677
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:114:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr2	r6	!, tmp676
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:114:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr2	r0	!, tmp677
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:114:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr2	r6	!, tmp676
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:114:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr2	r0	!, tmp677
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:114:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	and	#7,r0	!, tmp677
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:114:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	extu.w	r6,r6	! tmp676,
	mov.l	r6,@(24,r15)	!, %sfp
	cmp/eq	#5,r0	!, tmp677
	mov	#-1,r3	!, tmp682
	negc	r3,r3	! tmp682, tmp681
	mov	#2,r6	!, tmp685
	cmp/hi	r6,r0	! tmp685, tmp677
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:114:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	mov.l	r0,@(28,r15)	! tmp677, %sfp
	movt	r6		! tmp1518
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:115:                 size=top==1u?1u:top==3u?2u:4u;
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#1,r0	!,
	bf.s	.L660		!
	and	r6,r3	! tmp1518, _747
	bra	.L25	!
	tst	r3,r3	! _747
.L660:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:115:                 size=top==1u?1u:top==3u?2u:4u;
	cmp/eq	#3,r0	!,
	bf	.L659		!
	bra	.L26	!
	mov	#2,r0	!,
.L659:
	mov	#4,r0	!,
	mov.l	r0,@(24,r15)	!, %sfp
.L27:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:119:                 if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
	tst	r3,r3	! _747
	bt.s	.L701		!
	tst	r7,r7	! _157
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:119:                 if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
	mov.l	@(28,r15),r0	! %sfp,
	cmp/eq	#7,r0	!,
	bf.s	.L371		!
	mov	r13,r0	! opcode, tmp696
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:120:                     !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
	shlr8	r0	!, tmp696
	shlr	r0		! tmp696
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:120:                     !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
	and	#7,r0	!, tmp699
	cmp/eq	#1,r0	!, tmp699
	bt	.L30		!
	.align 2
.L371:
	mov	r4,r10	! retired, retired
	.align 2
.L678:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:307:     if(!retired)return 0;
	bra	.L682	!
	tst	r10,r10	! retired
	.align 1
.L423:
	.short	128
.L424:
	.short	255
.L432:
	.align 2
.L425:
	.long	286775
.L426:
	.long	_native_dispatch_pages
.L427:
	.long	_native_dispatch_entries
.L428:
	.long	_bit.6780
.L429:
	.long	786430
.L430:
	.long	_cpu+126
.L431:
	.long	_board_native_hot_control_instructions
	.align 1
.L23:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:212:         }else if(kind==HOT_MOVEQ){
	cmp/eq	#2,r0	!,
	bt.s	.L387		!
	cmp/eq	#3,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:216:         }else if(kind==HOT_RTS){
	bf.s	.L658		!
	cmp/eq	#1,r0	!, tmp1528
	bra	.L388	!
	mov.l	@(60,r11),r6	! cpu.a_regs[7].l, sp
.L658:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:223:         }else if(kind==HOT_BRANCH || kind==HOT_DBCC){
	bt.s	.L544		!
	cmp/eq	#6,r0	!, tmp1529
	bf.s	.L657		!
	cmp/eq	#5,r0	!,
.L544:
	bra	.L186	!
	mov	r13,r0	! opcode, tmp1038
.L657:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:254:         }else if(kind==HOT_CONTROL){
	bf.s	.L656		!
	cmp/eq	#4,r0	!,
	bra	.L389	!
	mov	r13,r0	! opcode, tmp1102
.L656:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:297:         }else if(kind!=HOT_NOP)break;
	bf.s	.L371		!
	mov	#0,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:108:         unsigned valid=0;
	mov.l	r0,@(12,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:109:         int cost=4;
	bra	.L72	!
	mov	#4,r6	!, cost
	.align 1
.L30:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:140:             if(mode==0u)value=cpu.d_regs[reg].l;
	tst	r7,r7	! _157
	.align 1
.L701:
	bt.s	.L655		!
	mov	#0,r3	!,
	bra	.L40	!
	mov	r7,r0	! _157,
.L655:
	mov.l	r3,@(28,r15)	!, %sfp
	bra	.L39	!
	mov	#4,r6	!, cost
	.align 1
.L387:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:214:             cpu.d_regs[(opcode>>9)&7u].l=value;
	mov	r13,r0	! opcode, tmp991
	shlr8	r0	!, tmp991
	shlr	r0		! tmp991
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:214:             cpu.d_regs[(opcode>>9)&7u].l=value;
	and	#7,r0	!, tmp995
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:213:             u32 value=(u32)(s32)(s8)opcode;
	exts.b	r13,r2	! opcode, _108
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:214:             cpu.d_regs[(opcode>>9)&7u].l=value;
	shll2	r0	!, tmp995
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	mov.l	.L433,r3	!, tmp1000
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	tst	r2,r2	! _108
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:214:             cpu.d_regs[(opcode>>9)&7u].l=value;
	mov.l	r2,@(r0,r11)	! _108, cpu.d_regs[_110].l
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	mov.w	@(8,r1),r0	!, tmp1419, cpu.sr
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	bf.s	.L654		!
	and	r3,r0	! tmp1000, prephitmp_236
	bra	.L92	!
	or	#4,r0		!, prephitmp_236
.L654:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	cmp/pz	r2	! _108
	bt	.L93		!
	or	#8,r0		!, prephitmp_236
.L93:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	mov.w	r0,@(8,r1)	! prephitmp_236,, tmp1419
.L684:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:108:         unsigned valid=0;
	mov	#0,r0	!,
	mov.l	r0,@(12,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:109:         int cost=4;
	bra	.L72	!
	mov	#4,r6	!, cost
	.align 1
.L386:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov.w	@(r0,r10),r2	! MEM[(const NativeHotRomWord * {ref-all})_182],
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:12:     switch(opcode>>12){
	mov	#7,r7	!, tmp1234
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	extu.w	r2,r2	! MEM[(const NativeHotRomWord * {ref-all})_182], opcode
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:12:     switch(opcode>>12){
	mov	r2,r3	! opcode, tmp1232
	shlr8	r3	!, tmp1232
	shlr2	r3	!, tmp1232
	shlr2	r3	!, tmp1232
	cmp/hi	r7,r3	! tmp1234, tmp1232
	bt	.L548		!
	mova	.L123,r0	!
	mov.b	@(r0,r3),r3	! tmp1232, tmp1236
	braf	r3
	nop	! tmp1236
.L124:
.L434:
	.align 2
.L433:
	.long	65520
	.align 2
.L123:
	.byte	.L128-.L124
	.byte	.L127-.L124
	.byte	.L127-.L124
	.byte	.L127-.L124
	.byte	.L126-.L124
	.byte	.L125-.L124
	.byte	.L171-.L124
	.byte	.L122-.L124
	.align 1
.L171:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:21:     case 6:return HOT_BRANCH;
	mov	#1,r5	!, kind
.L22:
	mov.l	r12,@(4,r15)	! pc, %sfp
.L694:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:28:            (opcode&0xf1c0u)==0x41c0u)return HOT_CONTROL;
	mov	r14,r12	! target, pc
	mov.l	r13,@(16,r15)	! opcode, %sfp
	bra	.L21	!
	mov	r2,r13	! opcode, opcode
	.align 1
.L125:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:23:     case 5:return (opcode&0xf0f8u)==0x50c8u?HOT_DBCC:HOT_NONE;
	mov.w	.L435,r3	!,
	mov.w	.L436,r7	!,
	and	r2,r3	! opcode, tmp1276
	cmp/eq	r7,r3	! tmp1275, tmp1276
	bf	.L548		!
	bra	.L22	!
	mov	#6,r5	!, kind
	.align 1
.L126:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:25:         if(opcode==0x4e75u)return HOT_RTS;
	mov.w	.L437,r3	!,
	cmp/eq	r3,r2	! tmp1279, opcode
	bf	.L652		!
	bra	.L179	!
	mov	#3,r5	!, kind
.L652:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:26:         if(opcode==0x4e71u)return HOT_NOP;
	add	#-4,r3	!, tmp1282
	cmp/eq	r3,r2	! tmp1282, opcode
	bf	.L651		!
	bra	.L180	!
	mov	#4,r5	!, kind
.L651:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:27:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L438,r7	!,
	mov	#-128,r3	!, tmp1285
	and	r2,r3	! opcode, tmp1288
	cmp/eq	r7,r3	!, tmp1288
	bt	.L182		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:27:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L443,r3	!,
	mov.w	.L440,r0	!,
	and	r2,r3	! opcode, tmp1294
	cmp/eq	r0,r3	!, tmp1294
	bf	.L548		!
.L182:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:28:            (opcode&0xf1c0u)==0x41c0u)return HOT_CONTROL;
	bra	.L22	!
	mov	#5,r5	!, kind
	.align 1
.L127:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:16:         return (((opcode>>6)&7u)-3u<=1u)?HOT_NONE:HOT_MOVE;
	mov	r2,r0	! opcode, tmp1239
	shlr2	r0	!, tmp1239
	shlr2	r0	!, tmp1239
	shlr2	r0	!, tmp1239
	and	#7,r0	!, tmp1242
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:16:         return (((opcode>>6)&7u)-3u<=1u)?HOT_NONE:HOT_MOVE;
	add	#-3,r0	!, tmp1243
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:16:         return (((opcode>>6)&7u)-3u<=1u)?HOT_NONE:HOT_MOVE;
	mov	#1,r3	!, tmp1244
	cmp/hi	r3,r0	! tmp1244, tmp1243
	bf	.L548		!
	bra	.L22	!
	mov	#7,r5	!, kind
	.align 1
.L122:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:22:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	mov.w	.L444,r6	!,
	tst	r6,r2	!, opcode
	bf	.L548		!
	bra	.L22	!
	mov	#2,r5	!, kind
	.align 1
.L128:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	mov.w	.L442,r5	!,
	mov	#-64,r3	!, tmp1246
	and	r2,r3	! opcode, tmp1249
	cmp/eq	r5,r3	!, tmp1249
	bt	.L551		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	mov.w	.L443,r7	!,
	mov.w	.L444,r3	!,
	and	r2,r7	! opcode, tmp1255
	cmp/eq	r3,r7	! tmp1254, tmp1255
	bf	.L650		!
.L551:
	bra	.L174	!
	mov	#8,r5	!, kind
.L650:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:19:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	mov.w	.L445,r3	!,
	mov.w	.L446,r7	!,
	and	r2,r3	! opcode, tmp1261
	cmp/eq	r7,r3	! tmp1260, tmp1261
	bf.s	.L548		!
	mov	r2,r0	! opcode, tmp1266
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:19:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	mov.w	.L447,r3	!,
	and	#192,r0	!, tmp1266
	cmp/eq	r3,r0	! tmp1265, tmp1266
	bf	.L653		!
.L548:
	bra	.L683	!
	mov.l	r13,@(16,r15)	! opcode, %sfp
.L653:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:19:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	bra	.L22	!
	mov	#9,r5	!, kind
	.align 1
.L388:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov	r6,r0	! sp,
	tst	#1,r0	!,
	bf	.L553		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.l	.L448,r2	!, _447
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.w	.L449,r5	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	add	r6,r2	! sp, _447
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	cmp/hi	r5,r2	!, _447
	bt	.L553		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:219:             const u16 *word=&board.ram[(sp-0x184000u)>>1];
	mov.w	.L450,r7	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:219:             const u16 *word=&board.ram[(sp-0x184000u)>>1];
	shlr	r2		! _111
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:219:             const u16 *word=&board.ram[(sp-0x184000u)>>1];
	add	r7,r2	!, tmp1008
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:220:             next=((u32)word[0]<<16)|word[1];
	mov.l	.L451,r7	!, tmp1011
	add	r2,r2	! tmp1009
	add	r7,r2	! tmp1011, tmp1010
	mov.w	@(2,r2),r0	!, tmp1010,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:220:             next=((u32)word[0]<<16)|word[1];
	mov.w	@r2,r2	! MEM[(const u16 *)&board].ram,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:220:             next=((u32)word[0]<<16)|word[1];
	extu.w	r0,r14	!, MEM[(const u16 *)word_363 + 2B]
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:220:             next=((u32)word[0]<<16)|word[1];
	shll16	r2	!, tmp1020
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:220:             next=((u32)word[0]<<16)|word[1];
	or	r2,r14		! tmp1020, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L455,r2	!,
	cmp/hs	r14,r2	! target,
	bf.s	.L553		!
	mov	r14,r2	! target, tmp1500
	shlr	r2		! tmp1500
	bt.s	.L553		!
	mov	#0,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:222:             cpu.a_regs[7].l=sp+4u;cost=16;
	add	#4,r6	!, sp
	mov.l	r6,@(60,r11)	! sp, cpu.a_regs[7].l
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:222:             cpu.a_regs[7].l=sp+4u;cost=16;
	mov	#16,r6	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:108:         unsigned valid=0;
	bra	.L72	!
	mov.l	r0,@(12,r15)	!, %sfp
	.align 1
.L186:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:224:             unsigned condition=(opcode>>8)&15u;
	shlr8	r0	!, tmp1038
	and	#15,r0	!, tmp1038
	mov.l	r0,@(24,r15)	! tmp1038, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:225:             unsigned wide=kind==HOT_DBCC || !(opcode&255u);
	mov	r5,r0	! kind,
	cmp/eq	#6,r0	!,
	bf	.L649		!
	bra	.L97	!
	mov	r12,r2	! pc, tmp1481
.L649:
	extu.b	r13,r2	! opcode, opcode
	tst	r2,r2	! opcode
	bt	.L648		!
	bra	.L390	!
	exts.b	r13,r3	! opcode, displacement
.L648:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L453,r2	!,
	cmp/hs	r12,r2	! pc,
	bf.s	.L553		!
	mov	r12,r2	! pc, tmp1480
	shlr	r2		! tmp1480
	bt.s	.L553		!
	mov	r14,r0	! target,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:229:                 displacement=(s16)native_hot_rom_word(program+pc+2u);next=pc+4u;
	mov	r12,r7	! pc, next
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:229:                 displacement=(s16)native_hot_rom_word(program+pc+2u);next=pc+4u;
	mov.w	@(r0,r10),r3	! MEM[(const NativeHotRomWord * {ref-all})_145], displacement
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:229:                 displacement=(s16)native_hot_rom_word(program+pc+2u);next=pc+4u;
	add	#4,r7	!, next
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:229:                 displacement=(s16)native_hot_rom_word(program+pc+2u);next=pc+4u;
	mov	#1,r6	!, _900
	.align 2
.L137:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:243:             }else if(condition==1u){
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#1,r0	!,
	bf	.L647		!
	bra	.L391	!
	add	r3,r14	! displacement, target
.L647:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	mov.w	@(8,r1),r0	!, tmp1419,
	mov	#15,r5	!,
	mov	r0,r2	!, cpu.sr
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	mov.l	@(24,r15),r0	! %sfp, tmp1087
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	and	r5,r2	!, tmp1086
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	mov.l	.L454,r5	!, tmp1081
	shll2	r0	!, tmp1087
	shll2	r0	!, tmp1087
	add	r5,r0	! tmp1081, tmp1088
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:249:             }else if(native_hot_condition(condition)){
	mov.b	@(r0,r2),r2	! truth, tmp1090
	tst	r2,r2	! tmp1090
	bf.s	.L646		!
	add	r3,r14	! displacement, target
	bra	.L102	!
	mov	#0,r0	!,
.L646:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L455,r6	!,
	cmp/hs	r14,r6	! target,
	bf.s	.L553		!
	mov	r14,r2	! target, tmp1498
	shlr	r2		! tmp1498
	bf	.L565		!
.L553:
	bra	.L678	!
	mov	r4,r10	! retired, retired
.L565:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:108:         unsigned valid=0;
	mov	#0,r0	!,
	mov.l	r0,@(12,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:252:                 cost=10;
	bra	.L72	!
	mov	#10,r6	!, cost
	.align 1
.L435:
	.short	-3848
.L436:
	.short	20680
.L437:
	.short	20085
.L438:
	.short	20096
.L443:
	.short	-3648
.L440:
	.short	16832
.L444:
	.short	256
.L442:
	.short	2048
.L445:
	.short	-256
.L446:
	.short	3072
.L447:
	.short	192
.L449:
	.short	16380
.L450:
	.short	16400
.L456:
	.align 2
.L448:
	.long	-1589248
.L451:
	.long	_board
.L455:
	.long	786430
.L453:
	.long	786428
.L454:
	.long	_truth.6837
	.align 1
.L379:
	mov.w	.L457,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:125:                     size=mode==0u?4u:1u;
	bt.s	.L645		!
	and	r13,r3	! opcode, _895
	bra	.L34	!
	tst	r3,r3	! _895
.L645:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:126:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	tst	r3,r3	! _895
	bf	.L644		!
	bra	.L35	!
	mov	r14,r3	! target, tmp1482
.L644:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:126:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov	r13,r0	! opcode, tmp719
	shlr8	r0	!, tmp719
	shlr	r0		! tmp719
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:126:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	and	#7,r0	!, tmp723
	shll2	r0	!, tmp723
	mov.l	@(r0,r11),r0	! cpu.d_regs[_21].l,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:126:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov	#6,r6	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:126:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov.l	r0,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:140:             if(mode==0u)value=cpu.d_regs[reg].l;
	mov	r2,r0	! reg, tmp726
	shll2	r0	!, tmp726
	mov.l	@(20,r15),r2	! %sfp,
	mov.l	@(r0,r11),r3	! cpu.d_regs[reg_289].l, high
	mov	#0,r0	!,
	mov.l	r0,@(44,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:125:                     size=mode==0u?4u:1u;
	mov	#4,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:140:             if(mode==0u)value=cpu.d_regs[reg].l;
	mov.l	r2,@(36,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:125:                     size=mode==0u?4u:1u;
	mov.l	r0,@(24,r15)	!, %sfp
.L36:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:172:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov	#-1,r2	!, _1037
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:173:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.l	.L458,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:141:             else if(mode==1u)value=cpu.a_regs[reg].l;
	mov.l	r3,@(32,r15)	! high, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:173:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	bra	.L60	!
	mov.l	r0,@(40,r15)	!, %sfp
	.align 1
.L40:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:141:             else if(mode==1u)value=cpu.a_regs[reg].l;
	cmp/eq	#1,r0	!,
	bt	.L643		!
	bra	.L158	!
	mov	#0,r3	!,
.L643:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:141:             else if(mode==1u)value=cpu.a_regs[reg].l;
	shll2	r2	!, tmp1516
	add	r11,r2	! tmp1420, tmp1517
	mov.l	@(32,r2),r3	! cpu.a_regs[reg_289].l, high
	mov	#0,r2	!,
	mov.l	r2,@(28,r15)	!, %sfp
	mov	#4,r6	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:172:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#2,r0	!,
.L681:
	bf.s	.L642		!
	mov	#0,r0	!,
	bra	.L66	!
	extu.w	r3,r2	! high,
.L642:
	mov.l	@(20,r15),r2	! %sfp,
	mov.l	r0,@(44,r15)	!, %sfp
	bra	.L36	!
	mov.l	r2,@(36,r15)	!, %sfp
	.align 1
.L154:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:132:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:133:                     unsigned bytes=size==4u?4u:2u;
	bra	.L37	!
	mov	#2,r3	!, _243
	.align 1
.L92:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	bra	.L684	!
	mov.w	r0,@(8,r1)	! prephitmp_236,, tmp1419
	.align 1
.L384:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:176:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	mov	r13,r0	! opcode, tmp855
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:176:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	shlr2	r3	!, tmp852
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:176:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	shlr8	r0	!, tmp855
	shlr	r0		! tmp855
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:176:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	shlr2	r3	!, tmp852
	shlr2	r3	!, tmp852
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:176:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	and	#7,r0	!, tmp855
	mov.l	r0,@(28,r15)	! tmp855, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:177:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov	r3,r0	! tmp852,
	mov	#7,r5	!, _428
	tst	#7,r0	!,
	bt.s	.L641		!
	and	r3,r5	! tmp852, _428
	bra	.L68	!
	mov	r5,r0	! _428,
.L641:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:177:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov.l	@(28,r15),r0	! %sfp, tmp859
	mov	r11,r3	! tmp1420, tmp860
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:177:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov.l	@(32,r15),r5	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:177:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	shll2	r0	!, tmp859
	add	r0,r3	! tmp859, tmp860
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:177:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov.l	@r3,r7	! cpu.d_regs[dreg_334].l, cpu.d_regs[dreg_334].l
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:177:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	not	r2,r2	! _1037, tmp864
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:177:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	and	r7,r2	! cpu.d_regs[dreg_334].l, tmp865
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:177:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	or	r5,r2		!, tmp867
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:177:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov.l	r2,@r3	! tmp867, cpu.d_regs[dreg_334].l
.L69:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:196:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	mov.l	.L459,r2	!, tmp953
	mov.w	@(8,r1),r0	!, tmp1419, cpu.sr
	and	r2,r0	! tmp953, _922
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:196:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	mov.l	@(32,r15),r2	! %sfp,
	tst	r2,r2	!
	bf	.L640		!
	bra	.L83	!
	or	#4,r0		!, _922
.L640:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:196:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	mov.l	@(40,r15),r3	! %sfp,
	tst	r2,r3	!,
	bt	.L564		!
	or	#8,r0		!, _922
.L564:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:204:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	bra	.L685	!
	mov.w	r0,@(8,r1)	!,, tmp1419
	.align 1
.L25:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:119:                 if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
	bt.s	.L702		!
	mov.l	@(28,r15),r0	! %sfp, tmp1520
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:119:                 if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
	cmp/eq	#7,r0	!,
	bf	.L566		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:120:                     !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
	mov	r13,r3	! opcode, tmp690
	shlr8	r3	!, tmp690
	shlr	r3		! tmp690
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:120:                     !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
	mov	r3,r0	! tmp693,
	and	#7,r0	!,
	cmp/eq	#1,r0	!,
	bf.s	.L566		!
	mov.l	@(28,r15),r0	! %sfp, tmp1520
.L702:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:121:                    (size==1u && (dmode==1u || mode==1u)))break;
	cmp/eq	#1,r0	!, tmp1520
	bt.s	.L566		!
	mov	r7,r0	! _157, tmp1521
	cmp/eq	#1,r0	!, tmp1521
	bt.s	.L566		!
	mov	#1,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:112:             u32 source=0,value;
	mov	#0,r3	!,
	mov.l	r3,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:109:         int cost=4;
	mov	#4,r6	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:115:                 size=top==1u?1u:top==3u?2u:4u;
	bra	.L31	!
	mov.l	r0,@(24,r15)	!, %sfp
	.align 1
.L34:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:126:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	bf.s	.L639		!
	mov	r13,r0	! opcode, tmp1357
	bra	.L392	!
	mov	r14,r3	! target, tmp1483
.L639:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:126:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	shlr8	r0	!, tmp1357
	shlr	r0		! tmp1357
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:126:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	and	#7,r0	!, tmp1361
	shll2	r0	!, tmp1361
	mov.l	@(r0,r11),r0	! cpu.d_regs[_659].l,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:126:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov	#4,r6	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:126:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov.l	r0,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:125:                     size=mode==0u?4u:1u;
	mov	#1,r0	!,
	bra	.L31	!
	mov.l	r0,@(24,r15)	!, %sfp
	.align 1
.L385:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:204:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov	#-5,r0	!, tmp964
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:204:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	tst	r7,r7	! _157
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:204:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	and	r0,r5	! tmp964, _92
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:204:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	bt.s	.L86		!
	mov	#31,r2	!, _256
	mov	#7,r2	!, _256
.L86:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:204:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov.l	@(28,r15),r3	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:204:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	and	r2,r3	! tmp966,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:204:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov.l	.L460,r2	!, tmp965
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:204:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	shll2	r3	!, tmp967
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:204:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov	r3,r0	! tmp967,
	mov.l	@(r0,r2),r2	! bits, tmp970
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:204:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov.l	@(32,r15),r3	! %sfp,
	tst	r2,r3	! tmp970,
	bf	.L87		!
	mov	#4,r7	!,
	or	r7,r5		!, _92
.L87:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:204:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	bra	.L373	!
	mov	r5,r0	!,
	.align 1
.L457:
	.short	256
.L461:
	.align 2
.L458:
	.long	-2147483648
.L459:
	.long	65520
.L460:
	.long	_bits.6873
	.align 1
.L44:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:151:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	cmp/eq	#2,r0	!,
	bf.s	.L638		!
	mov	#1,r0	!, tmp768
	bra	.L393	!
	shll2	r2	!, tmp1514
.L638:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:152:                 else if(mode==5u || mode==6u){
	mov	r7,r3	! _157,
	add	#-5,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:152:                 else if(mode==5u || mode==6u){
	cmp/hi	r0,r3	! tmp768,
	bt	.L637		!
	bra	.L394	!
	mov	r14,r3	! target, tmp1513
.L637:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:163:                 }else if(mode==7u && reg==1u){
	mov	r2,r0	! reg, tmp1524
	cmp/eq	#1,r0	!, tmp1524
	bf.s	.L566		!
	mov.l	@(36,r15),r2	! %sfp,
	tst	r2,r2	!
	bt.s	.L566		!
	mov	r14,r2	! target, tmp1508
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	shlr	r2		! tmp1508
	bt	.L566		!
	mov.l	.L462,r3	!,
	cmp/hs	r14,r3	! target,
	bt	.L573		!
.L566:
	bra	.L678	!
	mov	r4,r10	! retired, retired
.L573:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov	r10,r2	! _3, tmp814
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:165:                     address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	mov	r14,r0	! target,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	add	r14,r2	! target, tmp814
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:165:                     address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	mov.w	@(r0,r10),r3	! MEM[(const NativeHotRomWord * {ref-all})_57],
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:166:                     next+=4u;next_fault+=4u;cost+=12;
	add	#4,r14	!, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:165:                     address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	mov.w	@(2,r2),r0	!, tmp814,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:165:                     address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	shll16	r3	!, tmp813
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:165:                     address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	extu.w	r0,r2	!, MEM[(const NativeHotRomWord * {ref-all})_61]
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:165:                     address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	or	r2,r3		! MEM[(const NativeHotRomWord * {ref-all})_61], tmp813
	mov.l	r3,@(32,r15)	! tmp813, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:166:                     next+=4u;next_fault+=4u;cost+=12;
	add	#12,r6	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:166:                     next+=4u;next_fault+=4u;cost+=12;
	mov.l	r14,@(40,r15)	! target, %sfp
.L48:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:168:                 if(size==4u)cost+=4;
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	bf.s	.L636		!
	cmp/eq	#1,r0	!,
	bra	.L395	!
	add	#4,r6	!, cost
.L636:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:39:     return (size==1u || !(address&1u)) &&
	bt	.L635		!
	bra	.L686	!
	mov.l	@(32,r15),r0	! %sfp,
.L635:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L463,r2	!, tmp1355
	mov.l	@(32,r15),r0	! %sfp,
	cmp/hi	r2,r0	! tmp1355,
	bt	.L595		!
	bra	.L687	!
	mov.l	r14,@(36,r15)	! target, %sfp
.L595:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L464,r3	!, _37
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.w	.L465,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	add	r0,r3	!, _37
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	cmp/hi	r2,r3	! tmp1367, _37
	bt.s	.L574		!
	mov	r3,r2	! _37, _574
.L696:
	mov.w	.L466,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:61:     const u16 *word=&board.ram[(address-0x184000u)>>1];
	shlr	r2		! _574
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:62:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	mov.l	@(24,r15),r0	! %sfp,
	add	r3,r2	!, tmp834
	mov.l	.L467,r3	!, tmp833
	add	r2,r2	! tmp835
	cmp/eq	#1,r0	!,
	add	r3,r2	! tmp833, tmp836
	mov.w	@r2,r3	! MEM[(const u16 *)&board].ram,
	bf.s	.L705		!
	extu.w	r3,r3	! tmp837, pretmp_749
	bra	.L396	!
	mov.l	@(32,r15),r0	! %sfp,
.L705:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:63:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	cmp/eq	#2,r0	!,
	bf	.L375		!
	bra	.L688	!
	mov	#1,r0	!,
.L375:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:63:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	mov.w	@(2,r2),r0	!, tmp836, MEM[(const u16 *)word_575 + 2B]
.L693:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:63:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	shll16	r3	!, tmp848
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:63:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	extu.w	r0,r0	! MEM[(const u16 *)word_575 + 2B], MEM[(const u16 *)word_575 + 2B]
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:63:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	or	r0,r3		! MEM[(const u16 *)word_575 + 2B], high
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:115:                 size=top==1u?1u:top==3u?2u:4u;
	mov	#1,r0	!,
	mov.l	r14,@(36,r15)	! target, %sfp
	mov.l	r0,@(44,r15)	!, %sfp
	bra	.L36	!
	mov.l	@(40,r15),r14	! %sfp, target
	.align 1
.L89:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:210:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	bra	.L689	!
	mov.l	@(12,r15),r3	! %sfp,
	.align 1
.L66:
	mov.l	r2,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:172:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov	#0,r0	!,
	mov.l	@(20,r15),r2	! %sfp,
	mov.l	r0,@(44,r15)	!, %sfp
	mov.l	r2,@(36,r15)	!, %sfp
.L139:
	mov	#2,r0	!,
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:173:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.l	.L468,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:172:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	.L469,r2	!, _1037
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:173:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	bra	.L60	!
	mov.l	r0,@(40,r15)	!, %sfp
	.align 1
.L26:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:115:                 size=top==1u?1u:top==3u?2u:4u;
	bra	.L27	!
	mov.l	r0,@(24,r15)	!, %sfp
	.align 1
.L465:
	.short	16383
.L466:
	.short	16400
.L470:
	.align 2
.L462:
	.long	786428
.L463:
	.long	786431
.L464:
	.long	-1589248
.L467:
	.long	_board
.L468:
	.long	32768
.L469:
	.long	65535
	.align 1
.L389:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:255:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u;
	shlr2	r0	!, tmp1102
	shlr	r0		! tmp1102
	mov	#7,r2	!, _281
	and	r0,r2	! tmp1102, _281
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:259:             if(mode==2u){address=cpu.a_regs[reg].l;index=0;}
	mov	r2,r0	! _281,
	mov	#7,r3	!, _286
	cmp/eq	#2,r0	!,
	bf.s	.L631		!
	and	r13,r3	! opcode, _286
	bra	.L397	!
	mov	r3,r7	! _286, tmp1496
.L631:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:261:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	mov	r2,r6	! _281, tmp1111
	add	#-5,r6	!, tmp1111
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:261:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	mov	#2,r7	!, tmp989
	cmp/hi	r7,r6	! tmp989, tmp1111
	bt	.L574		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:261:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	cmp/eq	#7,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:261:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	mov	#3,r6	!, tmp1005
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:261:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	movt	r7		! _140
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:261:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	cmp/hi	r6,r3	! tmp1005, _286
	bf.s	.L187		!
	tst	r7,r7	! _140
	bf	.L574		!
.L187:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:262:                 unsigned bytes=mode==7u && reg==1u?6u:4u;
	mov	r3,r0	! _286,
	cmp/eq	#1,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:262:                 unsigned bytes=mode==7u && reg==1u?6u:4u;
	movt	r6		! tmp1495
	mov	r7,r0	! _140,
	and	r6,r0	! tmp1495,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:262:                 unsigned bytes=mode==7u && reg==1u?6u:4u;
	tst	r6,r7	! tmp1495, _140
	mov	#6,r6	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:262:                 unsigned bytes=mode==7u && reg==1u?6u:4u;
	mov.l	r0,@(36,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:262:                 unsigned bytes=mode==7u && reg==1u?6u:4u;
	bf.s	.L108		!
	mov.l	r6,@(40,r15)	!, %sfp
	mov	#4,r0	!,
	mov.l	r0,@(40,r15)	!, %sfp
.L108:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r12,r0	! pc,
	tst	#1,r0	!,
	bf.s	.L574		!
	mov.l	@(40,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L471,r6	!, tmp1123
	sub	r0,r6	!, tmp1123
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	cmp/hi	r6,r12	! tmp1123, pc
	bf.s	.L581		!
	mov	r14,r0	! target,
.L574:
	bra	.L678	!
	mov	r4,r10	! retired, retired
.L581:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov.w	@(r0,r10),r6	! MEM[(const NativeHotRomWord * {ref-all})_146],
	mov	r6,r0	!,
	mov.w	r0,@(28,r15)	!,,
	extu.w	r6,r0	!,
	mov.l	r0,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:265:                 next=pc+bytes;
	mov.l	@(40,r15),r0	! %sfp,
	add	r12,r0	! pc,
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:266:                 if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	mov	r2,r0	! _281,
	cmp/eq	#5,r0	!,
	bf.s	.L630		!
	tst	r3,r3	! _286
	bra	.L398	!
	exts.w	r6,r7	!, _466
.L630:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:267:                 else if(mode==7u && reg==0u){address=(u32)(s32)(s16)ext;index=3;}
	bf.s	.L579		!
	tst	r7,r7	! _140
	bf.s	.L629		!
	mov.w	@(28,r15),r0	!,,
.L579:
	bra	.L110	!
	mov.l	@(36,r15),r6	! %sfp,
.L629:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:267:                 else if(mode==7u && reg==0u){address=(u32)(s32)(s16)ext;index=3;}
	mov	#3,r5	!, kind
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:267:                 else if(mode==7u && reg==0u){address=(u32)(s32)(s16)ext;index=3;}
	exts.w	r0,r7	!, address
.L106:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:281:             if(!lea){
	mov.w	.L472,r6	!,
	mov.w	.L473,r0	!,
	and	r13,r6	! opcode, tmp1164
	extu.w	r6,r6	! tmp1164, tmp1168
	cmp/eq	r0,r6	!, tmp1168
	bf	.L628		!
	bra	.L117	!
	mov	r13,r0	! opcode, tmp1346
.L628:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L484,r6	!,
	cmp/hs	r7,r6	! address,
	bf	.L582		!
	mov	r7,r6	! address, tmp1488
	shlr	r6		! tmp1488
	bt	.L582		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:283:                 if(call){
	mov.l	.L475,r6	!, tmp1179
	mov.w	.L476,r0	!,
	and	r13,r6	! opcode, tmp1183
	cmp/eq	r0,r6	!, tmp1183
	bf.s	.L627		!
	mov	r5,r0	! kind,
	bra	.L399	!
	mov.l	@(60,r11),r6	! cpu.a_regs[7].l, _170
.L627:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:294:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.l	.L477,r6	!, tmp1364
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:294:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov	#0,r5	!, _266
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:294:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.b	@(r0,r6),r6	! jump_cost,
	extu.b	r6,r6	! tmp1365, _241
.L144:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:294:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	add	r5,r6	! _266, cost
.L138:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:295:             next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	mov	r2,r0	! _281,
	cmp/eq	#7,r0	!,
	bf.s	.L695		!
	mov	#1,r0	!,
	bra	.L400	!
	tst	r3,r3	! _286
.L119:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:296:             valid=1;
	mov	#1,r0	!,
.L695:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:295:             next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	mov.l	r14,@(20,r15)	! target, %sfp
	mov	r7,r14	! address, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:296:             valid=1;
	mov.l	r0,@(12,r15)	!, %sfp
.L590:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:300:         pc=next;remaining-=cost;++retired;
	bra	.L690	!
	sub	r6,r8	! cost, remaining
	.align 1
.L68:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:178:                 else if(dmode==1u)cpu.a_regs[dreg].l=size==2u?(u32)(s32)(s16)value:value;
	cmp/eq	#1,r0	!,
	bf.s	.L625		!
	cmp/eq	#7,r0	!,
	bra	.L401	!
	mov.l	@(24,r15),r0	! %sfp,
.L625:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:181:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	bf	.L586		!
	mov	#1,r2	!, tmp1526
	cmp/hs	r7,r2	! tmp1527, tmp1526
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:181:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	mov	r14,r2	! target,
	add	#4,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:181:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	bt.s	.L77		!
	mov.l	r2,@(36,r15)	!, %sfp
.L586:
	bra	.L185	!
	mov	r14,r3	! target,
.L77:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L478,r2	!,
	cmp/hs	r14,r2	! target,
	bf.s	.L582		!
	mov	r14,r2	! target, tmp1501
	shlr	r2		! tmp1501
	bt.s	.L582		!
	mov	r10,r2	! _3, tmp912
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:189:                         address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	mov	r14,r0	! target,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	add	r14,r2	! target, tmp912
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:189:                         address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	mov.w	@(r0,r10),r3	! MEM[(const NativeHotRomWord * {ref-all})_80], tmp911
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:190:                         next+=4u;cost+=12;
	add	#4,r14	!, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:189:                         address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	mov.w	@(2,r2),r0	!, tmp912,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:189:                         address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	shll16	r3	!, tmp911
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:189:                         address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	extu.w	r0,r2	!, MEM[(const NativeHotRomWord * {ref-all})_84]
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:189:                         address=((u32)native_hot_rom_word(program+next)<<16)|native_hot_rom_word(program+next+2u);
	or	r2,r3		! MEM[(const NativeHotRomWord * {ref-all})_84], tmp911
	mov.l	r3,@(28,r15)	! tmp911, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:190:                         next+=4u;cost+=12;
	add	#12,r6	!, cost
.L76:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:192:                     if(size==4u)cost+=4;
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	bf.s	.L623		!
	cmp/eq	#1,r0	!,
	bra	.L402	!
	add	#4,r6	!, cost
.L623:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:39:     return (size==1u || !(address&1u)) &&
	bt	.L622		!
	bra	.L691	!
	mov.l	@(28,r15),r0	! %sfp,
.L622:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	@(28,r15),r0	! %sfp,
	mov.l	.L479,r2	!, _935
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.w	.L480,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	add	r0,r2	!, _935
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	cmp/hi	r3,r2	! tmp1344, _935
	bf	.L591		!
.L582:
	bra	.L678	!
	mov	r4,r10	! retired, retired
.L591:
	mov.w	.L481,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:222:     u16 *word=&board.ram[(address-0x184000u)>>1];
	shlr	r2		! _933
	mov.l	@(32,r15),r0	! %sfp,
	add	r3,r2	!, tmp1339
	mov.l	.L482,r7	!, tmp1341
	add	r2,r2	! tmp1340
	extu.w	r0,r3	!, _412
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	mov.l	@(28,r15),r0	! %sfp,
	add	r2,r7	! tmp1340, tmp1341
	mov.w	@r7,r2	! MEM[(u16 *)&board].ram,
	tst	#1,r0	!,
	bf.s	.L621		!
	extu.w	r2,r2	! tmp1342, pretmp_941
	bra	.L403	!
	extu.b	r2,r2	! pretmp_941, pretmp_941
.L621:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	mov.w	.L483,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	extu.b	r3,r3	! _412, _412
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	and	r0,r2	! tmp923, tmp922
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	or	r3,r2		! _412, tmp927
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	mov.w	r2,@r7	! tmp927, MEM[(u16 *)&board].ram
.L82:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:196:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	mov	r5,r0	! _428,
	mov.l	@(36,r15),r2	! %sfp,
	cmp/eq	#1,r0	!,
	mov	#1,r0	!,
	mov.l	r2,@(20,r15)	!, %sfp
	bt.s	.L590		!
	mov.l	r0,@(12,r15)	!, %sfp
	bra	.L69	!
	mov.l	r0,@(44,r15)	!, %sfp
	.align 1
.L390:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:107:         u32 next=pc+2u,next_fault=fault;
	mov	r14,r7	! target, next
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:225:             unsigned wide=kind==HOT_DBCC || !(opcode&255u);
	bra	.L137	!
	mov	#0,r6	!, _900
	.align 1
.L380:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:132:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:133:                     unsigned bytes=size==4u?4u:2u;
	bra	.L37	!
	mov	#2,r3	!, _243
	.align 1
.L392:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	shlr	r3		! tmp1483
	bt	.L592		!
	mov.l	.L484,r6	!, tmp1531
	cmp/hs	r14,r6	! tmp1532, tmp1531
	bf.s	.L592		!
	mov	r14,r0	! target,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:129:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov.w	@(r0,r10),r6	! MEM[(const NativeHotRomWord * {ref-all})_684],
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:129:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov	r12,r14	! pc, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:129:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	extu.b	r6,r6	! MEM[(const NativeHotRomWord * {ref-all})_684],
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:125:                     size=mode==0u?4u:1u;
	mov	#1,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:129:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov.l	r6,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:129:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	add	#4,r14	!, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:125:                     size=mode==0u?4u:1u;
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:129:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	bra	.L31	!
	mov	#8,r6	!, cost
	.align 1
.L472:
	.short	-3648
.L473:
	.short	16832
.L476:
	.short	20096
.L480:
	.short	16383
.L481:
	.short	16400
.L483:
	.short	-256
.L485:
	.align 2
.L471:
	.long	786432
.L484:
	.long	786430
.L475:
	.long	65472
.L477:
	.long	_jump_cost.6898
.L478:
	.long	786428
.L479:
	.long	-1589248
.L482:
	.long	_board
	.align 1
.L35:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	shlr	r3		! tmp1482
	bt	.L592		!
	mov.l	.L498,r6	!, tmp1533
	cmp/hs	r14,r6	! tmp1534, tmp1533
	bf.s	.L592		!
	mov	r14,r0	! target,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:129:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov.w	@(r0,r10),r6	! MEM[(const NativeHotRomWord * {ref-all})_661],
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:129:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov	r12,r14	! pc, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:129:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	extu.b	r6,r6	! MEM[(const NativeHotRomWord * {ref-all})_661],
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:125:                     size=mode==0u?4u:1u;
	mov	#4,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:129:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov.l	r6,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:129:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	add	#4,r14	!, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:125:                     size=mode==0u?4u:1u;
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:129:                         source=native_hot_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	bra	.L39	!
	mov	#10,r6	!, cost
	.align 1
.L97:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	shlr	r2		! tmp1481
	bt	.L592		!
	mov.l	.L487,r3	!, tmp1535
	cmp/hs	r12,r3	! tmp1536, tmp1535
	bf.s	.L592		!
	mov	r14,r0	! target,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:229:                 displacement=(s16)native_hot_rom_word(program+pc+2u);next=pc+4u;
	mov.w	@(r0,r10),r7	! MEM[(const NativeHotRomWord * {ref-all})_130], _99
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	mov	#15,r2	!,
	mov.w	@(8,r1),r0	!, tmp1419,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:229:                 displacement=(s16)native_hot_rom_word(program+pc+2u);next=pc+4u;
	mov	r12,r3	! pc, next
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	mov	r0,r6	!, cpu.sr
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	mov.l	@(24,r15),r0	! %sfp, tmp1396
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	and	r2,r6	!, tmp1395
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:95:     return truth[condition][cpu.sr&15u];
	mov.l	.L488,r2	!, tmp1390
	shll2	r0	!, tmp1396
	shll2	r0	!, tmp1396
	add	r2,r0	! tmp1390, tmp1397
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:232:                 if(native_hot_condition(condition))cost=12;
	mov.b	@(r0,r6),r2	! truth, tmp1399
	tst	r2,r2	! tmp1399
	bf.s	.L620		!
	add	#4,r3	!, next
	bra	.L404	!
	mov	r13,r0	! opcode,
.L620:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:108:         unsigned valid=0;
	mov	#0,r0	!,
	mov.l	r0,@(12,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:229:                 displacement=(s16)native_hot_rom_word(program+pc+2u);next=pc+4u;
	mov	r3,r14	! next, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:232:                 if(native_hot_condition(condition))cost=12;
	bra	.L72	!
	mov	#12,r6	!, cost
	.align 1
.L83:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:204:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	bra	.L685	!
	mov.w	r0,@(8,r1)	!,, tmp1419
	.align 1
.L159:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	bra	.L692	!
	mov	r14,r0	! target,
	.align 1
.L393:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:151:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	add	r11,r2	! tmp1420, tmp1515
	mov.l	@(32,r2),r2	! cpu.a_regs[reg_289].l,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:151:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	add	#4,r6	!, cost
	mov.l	r14,@(40,r15)	! target, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:151:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	bra	.L48	!
	mov.l	r2,@(32,r15)	!, %sfp
	.align 1
.L395:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:39:     return (size==1u || !(address&1u)) &&
	mov.l	@(32,r15),r0	! %sfp,
.L686:
	tst	#1,r0	!,
	bt.s	.L598		!
	mov.l	@(24,r15),r0	! %sfp,
.L592:
	bra	.L678	!
	mov	r4,r10	! retired, retired
.L598:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L489,r2	!, tmp820
	sub	r0,r2	!, tmp820
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	@(32,r15),r0	! %sfp,
	cmp/hi	r2,r0	! tmp820,
	bf	.L57		!
	bra	.L405
	nop	!
.L57:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:57:         if(size==1u)return program[address];
	mov.l	@(24,r15),r0	! %sfp,
.L697:
	mov.l	@(32,r15),r2	! %sfp, _178
	cmp/eq	#1,r0	!,
	bf.s	.L634		!
	add	r10,r2	! _3, _178
	bra	.L140	!
	mov.l	@(32,r15),r0	! %sfp,
.L634:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:59:         return size==2u?high:(high<<16)|native_hot_rom_word(program+address+2u);
	mov.l	@(24,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:58:         u32 high=native_hot_rom_word(program+address);
	mov.w	@r2,r3	! MEM[(const NativeHotRomWord * {ref-all})_178],
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:59:         return size==2u?high:(high<<16)|native_hot_rom_word(program+address+2u);
	cmp/eq	#2,r0	!,
	bt.s	.L61		!
	extu.w	r3,r3	! MEM[(const NativeHotRomWord * {ref-all})_178], high
	bra	.L693	!
	mov.w	@(2,r2),r0	!, tmp836, MEM[(const u16 *)word_575 + 2B]
.L61:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:172:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov	#1,r0	!,
.L688:
	mov.l	r14,@(36,r15)	! target, %sfp
	mov.l	r3,@(32,r15)	! high, %sfp
	mov.l	@(40,r15),r14	! %sfp, target
	bra	.L139	!
	mov.l	r0,@(44,r15)	!, %sfp
	.align 1
.L391:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L498,r2	!,
	cmp/hi	r2,r14	!, target
	bt.s	.L599		!
	mov	r14,r0	! target, tmp1069
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:244:                 u32 target=pc+2u+(u32)displacement,sp=cpu.a_regs[7].l-4u;
	mov.l	@(60,r11),r2	! cpu.a_regs[7].l, _131
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:244:                 u32 target=pc+2u+(u32)displacement,sp=cpu.a_regs[7].l-4u;
	mov	r2,r3	! _131, sp
	add	#-4,r3	!, sp
	or	r3,r0		! sp, tmp1069
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	tst	#1,r0	!, tmp1069
	bf	.L599		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.l	.L491,r5	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.w	.L492,r6	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	add	r5,r2	!, _458
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	cmp/hi	r6,r2	!, _458
	bt	.L599		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:247:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	.L493,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:246:                 u16 *word=&board.ram[(sp-0x184000u)>>1];
	shlr	r2		! _132
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:247:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	r3,@(60,r11)	! sp, cpu.a_regs[7].l
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:247:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	add	r0,r2	!, tmp1073
	mov.l	.L494,r3	!, tmp1072
	add	r2,r2	! tmp1074
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:247:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov	r7,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:247:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	add	r3,r2	! tmp1072, tmp1075
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:247:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov	r7,r3	! next, tmp1076
	shlr16	r3	!, tmp1076
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:247:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	r0,@(2,r2)	!,, tmp1075
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:108:         unsigned valid=0;
	mov	#0,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:247:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	r3,@r2	! tmp1076, MEM[(u16 *)&board].ram
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:248:                 next=target;cost=18;
	mov	#18,r6	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:108:         unsigned valid=0;
	mov.l	r0,@(12,r15)	!, %sfp
.L600:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:300:         pc=next;remaining-=cost;++retired;
	bra	.L690	!
	sub	r6,r8	! cost, remaining
	.align 1
.L102:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:253:             }else cost=wide?12:8;
	tst	r6,r6	! _900
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:108:         unsigned valid=0;
	mov.l	r0,@(12,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:253:             }else cost=wide?12:8;
	mov	r7,r14	! next, target
	bt.s	.L600		!
	mov	#8,r6	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:232:                 if(native_hot_condition(condition))cost=12;
	bra	.L72	!
	mov	#12,r6	!, cost
	.align 1
.L185:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:181:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	add	#2,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:182:                     if(dmode==2u){address=cpu.a_regs[dreg].l;cost+=4;}
	mov	r5,r0	! _428,
	cmp/eq	#2,r0	!,
	bt.s	.L617		!
	mov.l	r3,@(36,r15)	!, %sfp
	bra	.L75	!
	mov	r14,r0	! target,
.L617:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:182:                     if(dmode==2u){address=cpu.a_regs[dreg].l;cost+=4;}
	mov.l	@(28,r15),r0	! %sfp, tmp1504
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:182:                     if(dmode==2u){address=cpu.a_regs[dreg].l;cost+=4;}
	add	#4,r6	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:182:                     if(dmode==2u){address=cpu.a_regs[dreg].l;cost+=4;}
	shll2	r0	!, tmp1504
	add	r11,r0	! tmp1420, tmp1505
	mov.l	@(32,r0),r0	! cpu.a_regs[dreg_334].l,
	bra	.L76	!
	mov.l	r0,@(28,r15)	!, %sfp
	.align 1
.L397:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:259:             if(mode==2u){address=cpu.a_regs[reg].l;index=0;}
	shll2	r7	!, tmp1496
	add	r11,r7	! tmp1420, tmp1497
	mov.l	@(32,r7),r7	! cpu.a_regs[reg_389].l, address
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:259:             if(mode==2u){address=cpu.a_regs[reg].l;index=0;}
	mov	#0,r5	!, kind
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:107:         u32 next=pc+2u,next_fault=fault;
	bra	.L106	!
	mov.l	r14,@(24,r15)	! target, %sfp
	.align 1
.L394:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	shlr	r3		! tmp1513
	bt	.L599		!
	mov.l	.L498,r3	!,
	cmp/hs	r14,r3	! target,
	bt	.L604		!
.L599:
	bra	.L678	!
	mov	r4,r10	! retired, retired
.L604:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov	r14,r0	! target,
	mov.w	@(r0,r10),r3	! MEM[(const NativeHotRomWord * {ref-all})_45],
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:155:                     address=cpu.a_regs[reg].l;
	shll2	r2	!, tmp1511
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	extu.w	r3,r0	! MEM[(const NativeHotRomWord * {ref-all})_45],
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:155:                     address=cpu.a_regs[reg].l;
	add	r11,r2	! tmp1420, tmp1512
	mov.l	@(32,r2),r2	! cpu.a_regs[reg_289].l,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov.l	r0,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:154:                     u16 ext=native_hot_rom_word(program+next);next+=2u;
	mov	r14,r0	! target,
	add	#2,r0	!,
	mov.l	r0,@(40,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:156:                     if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
	mov	r7,r0	! _157,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:155:                     address=cpu.a_regs[reg].l;
	mov.l	r2,@(36,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:156:                     if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
	cmp/eq	#5,r0	!,
	bf.s	.L616		!
	exts.w	r3,r2	! MEM[(const NativeHotRomWord * {ref-all})_45], _899
	bra	.L406	!
	mov.l	@(36,r15),r0	! %sfp,
.L616:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:158:                         unsigned xr=(ext>>12)&7u;
	mov.l	@(32,r15),r0	! %sfp, tmp784
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:159:                         u32 index=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	cmp/pz	r2	! _899
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:158:                         unsigned xr=(ext>>12)&7u;
	shlr8	r0	!, tmp784
	shlr2	r0	!, tmp784
	shlr2	r0	!, tmp784
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:159:                         u32 index=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	bt.s	.L615		!
	and	#7,r0	!, xr
	bra	.L407	!
	mov	r0,r2	! xr, tmp1509
.L615:
	shll2	r0	!, tmp792
	mov.l	@(r0,r11),r3	! cpu.d_regs[xr_318].l, index
.L52:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:160:                         if(!(ext&0x800u))index=(u32)(s32)(s16)index;
	mov.l	@(32,r15),r2	! %sfp,
	mov.w	.L496,r0	!,
	tst	r0,r2	!,
	bf.s	.L703		!
	mov.l	@(32,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:160:                         if(!(ext&0x800u))index=(u32)(s32)(s16)index;
	exts.w	r3,r3	! index, index
.L703:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:161:                         address+=index+(u32)(s32)(s8)ext;cost+=10;
	add	#10,r6	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:161:                         address+=index+(u32)(s32)(s8)ext;cost+=10;
	exts.b	r0,r2	!, _365
	mov.l	@(36,r15),r0	! %sfp,
	add	r0,r2	!, _665
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:161:                         address+=index+(u32)(s32)(s8)ext;cost+=10;
	add	r2,r3	! _665, index
	bra	.L48	!
	mov.l	r3,@(32,r15)	! index, %sfp
	.align 1
.L401:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:178:                 else if(dmode==1u)cpu.a_regs[dreg].l=size==2u?(u32)(s32)(s16)value:value;
	cmp/eq	#2,r0	!,
	bf	.L71		!
	mov.l	@(32,r15),r2	! %sfp,
	exts.w	r2,r2	!,
	mov.l	r2,@(32,r15)	!, %sfp
.L71:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:178:                 else if(dmode==1u)cpu.a_regs[dreg].l=size==2u?(u32)(s32)(s16)value:value;
	mov.l	@(28,r15),r0	! %sfp, tmp1506
	mov.l	@(32,r15),r3	! %sfp,
	shll2	r0	!, tmp1506
	add	r11,r0	! tmp1420, tmp1507
	mov.l	r3,@(32,r0)	!, cpu.a_regs[dreg_334].l
	mov.l	@(36,r15),r2	! %sfp,
	mov.l	@(44,r15),r0	! %sfp,
	mov.l	r2,@(20,r15)	!, %sfp
	bra	.L72	!
	mov.l	r0,@(12,r15)	!, %sfp
	.align 1
.L404:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:235:                     u16 count=(u16)(cpu.d_regs[reg].w-1u);
	and	#7,r0	!,
	shll2	r0	!,
	mov	r11,r2	! tmp1420, tmp1048
	add	r0,r2	! tmp1423, tmp1048
	mov	r0,r5	!, tmp1423
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:235:                     u16 count=(u16)(cpu.d_regs[reg].w-1u);
	mov.w	@(2,r2),r0	!, tmp1048,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:236:                     if(count!=0xffffu){
	mov.l	.L497,r6	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:235:                     u16 count=(u16)(cpu.d_regs[reg].w-1u);
	mov	r0,r2	!, cpu.d_regs[reg_373].D.1500.w
	add	#-1,r2	!, tmp1051
	extu.w	r2,r2	! tmp1051, count
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:236:                     if(count!=0xffffu){
	cmp/eq	r6,r2	!, count
	bt	.L163		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:237:                         next=pc+2u+(u32)displacement;
	mov	r7,r3	! _99, next
	add	r14,r3	! target, next
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r3,r7	! next, tmp1499
	shlr	r7		! tmp1499
	bt	.L605		!
	mov.l	.L498,r7	!,
	cmp/hs	r3,r7	! next,
	bf	.L605		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:239:                         cost=10;
	mov	#10,r6	!, cost
.L100:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:241:                     cpu.d_regs[reg].w=count;
	mov	r2,r0	!,
	add	r11,r5	! tmp1420, tmp1064
	mov.w	r0,@(2,r5)	!,, tmp1064
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:108:         unsigned valid=0;
	mov	#0,r0	!,
	mov.l	r0,@(12,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:241:                     cpu.d_regs[reg].w=count;
	bra	.L72	!
	mov	r3,r14	! next, target
	.align 1
.L492:
	.short	16380
.L493:
	.short	16400
.L496:
	.short	2048
.L499:
	.align 2
.L498:
	.long	786430
.L487:
	.long	786428
.L488:
	.long	_truth.6837
.L489:
	.long	786432
.L491:
	.long	-1589252
.L494:
	.long	_board
.L497:
	.long	65535
	.align 1
.L402:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:39:     return (size==1u || !(address&1u)) &&
	mov.l	@(28,r15),r0	! %sfp,
.L691:
	tst	#1,r0	!,
	bf.s	.L605		!
	mov.l	@(28,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L506,r3	!, _931
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.w	.L507,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	add	r0,r3	!, _931
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	@(24,r15),r0	! %sfp,
	sub	r0,r2	!, tmp1336
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	cmp/hi	r2,r3	! tmp1336, _931
	bt.s	.L605		!
	mov.l	@(32,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:222:     u16 *word=&board.ram[(address-0x184000u)>>1];
	shlr	r3		! _929
	extu.w	r0,r7	!, _990
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:226:     }else if(size==2u)*word=(u16)value;
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#2,r0	!,
	bf.s	.L614		!
	mov	r7,r0	!,
	bra	.L408
	nop	!
.L614:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	mov.w	.L502,r2	!,
	add	r3,r2	! _929, tmp941
	mov.l	.L503,r3	!, tmp940
	add	r2,r2	! tmp942
	add	r3,r2	! tmp940, tmp943
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	mov.l	@(32,r15),r3	! %sfp, tmp944
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	mov.w	r0,@(2,r2)	!,, tmp943
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	shlr16	r3	!, tmp944
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	bra	.L82	!
	mov.w	r3,@r2	! tmp944, MEM[(u16 *)&board].ram
	.align 1
.L158:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:141:             else if(mode==1u)value=cpu.a_regs[reg].l;
	mov.l	r3,@(28,r15)	!, %sfp
	bra	.L42	!
	mov	#4,r6	!, cost
	.align 1
.L75:
	tst	#1,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:183:                     else if(dmode==5u){
	mov	r5,r0	! _428,
	movt	r2		! _179
	cmp/eq	#5,r0	!,
	bt	.L613		!
	bra	.L77
	nop	!
.L613:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L504,r3	!,
	cmp/hs	r14,r3	! target,
	bf	.L605		!
	tst	r2,r2	! _179
	bf	.L608		!
.L605:
	bra	.L678	!
	mov	r4,r10	! retired, retired
.L608:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:185:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)native_hot_rom_word(program+next);
	mov	r14,r0	! target,
	mov.w	@(r0,r10),r3	! MEM[(const NativeHotRomWord * {ref-all})_76], MEM[(const NativeHotRomWord * {ref-all})_76]
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:186:                         next+=2u;cost+=8;
	add	#8,r6	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:185:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)native_hot_rom_word(program+next);
	mov.l	@(28,r15),r0	! %sfp, tmp1502
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:186:                         next+=2u;cost+=8;
	mov.l	@(36,r15),r14	! %sfp, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:185:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)native_hot_rom_word(program+next);
	shll2	r0	!, tmp1502
	mov	r0,r2	! tmp1502, tmp1503
	add	r11,r2	! tmp1420, tmp1503
	mov.l	@(32,r2),r2	! cpu.a_regs[dreg_334].l, cpu.a_regs[dreg_334].l
	add	r2,r3	! cpu.a_regs[dreg_334].l, MEM[(const NativeHotRomWord * {ref-all})_76]
	bra	.L76	!
	mov.l	r3,@(28,r15)	! MEM[(const NativeHotRomWord * {ref-all})_76], %sfp
	.align 1
.L174:
	bra	.L694	!
	mov.l	r12,@(4,r15)	! pc, %sfp
	.align 1
.L163:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:240:                     }else cost=14;
	bra	.L100	!
	mov	#14,r6	!, cost
	.align 1
.L400:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:295:             next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	bf	.L120		!
	mov	r12,r14	! pc, target
	add	#4,r14	!, target
.L611:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:296:             valid=1;
	bra	.L695	!
	mov	#1,r0	!,
	.align 1
.L117:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:292:             if(lea)cpu.a_regs[(opcode>>9)&7u].l=address;
	shlr8	r0	!, tmp1346
	shlr	r0		! tmp1346
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:292:             if(lea)cpu.a_regs[(opcode>>9)&7u].l=address;
	and	#7,r0	!, tmp1350
	shll2	r0	!, tmp1350
	add	#32,r0	!, tmp1351
	mov.l	r7,@(r0,r11)	! address, cpu.a_regs[_176].l
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:294:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov	r5,r0	! kind,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:294:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.l	.L505,r7	!, tmp1353
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:294:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.b	@(r0,r7),r7	! lea_cost,
	extu.b	r7,r6	! tmp1354, cost
	bra	.L138	!
	mov.l	@(24,r15),r7	! %sfp, address
	.align 1
.L179:
	bra	.L694	!
	mov.l	r12,@(4,r15)	! pc, %sfp
	.align 1
.L180:
	bra	.L694	!
	mov.l	r12,@(4,r15)	! pc, %sfp
	.align 1
.L398:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:266:                 if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	mov	r3,r6	! _286, tmp1493
	shll2	r6	!, tmp1493
	add	r11,r6	! tmp1420, tmp1494
	mov.l	@(32,r6),r6	! cpu.a_regs[reg_389].l, cpu.a_regs[reg_389].l
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:266:                 if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	mov	#1,r5	!, kind
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:266:                 if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	bra	.L106	!
	add	r6,r7	! cpu.a_regs[reg_389].l, address
	.align 1
.L405:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L506,r3	!, _37
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.w	.L507,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	add	r0,r3	!, _37
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	@(24,r15),r0	! %sfp,
	sub	r0,r2	!, tmp822
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	cmp/hs	r3,r2	! _37, tmp822
	bf.s	.L609		!
	mov.l	@(32,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:56:     if(address<CN_PROGRAM_BYTES){
	mov.l	.L508,r2	!, tmp824
	cmp/hi	r2,r0	! tmp824,
	bf	.L612		!
	bra	.L696	!
	mov	r3,r2	! _37, _574
.L612:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:57:         if(size==1u)return program[address];
	bra	.L697	!
	mov.l	@(24,r15),r0	! %sfp,
	.align 1
.L140:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:57:         if(size==1u)return program[address];
	mov.l	r14,@(36,r15)	! target, %sfp
	.align 1
.L687:
	mov.b	@(r0,r10),r3	! *_560,
	mov	#1,r0	!,
	extu.b	r3,r3	! *_560, high
	mov.l	r0,@(24,r15)	!, %sfp
	mov.l	r0,@(44,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:173:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	add	#127,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:57:         if(size==1u)return program[address];
	mov.l	@(40,r15),r14	! %sfp, target
	mov.l	r3,@(32,r15)	! high, %sfp
	mov.w	.L511,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:173:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	bra	.L60	!
	mov.l	r0,@(40,r15)	!, %sfp
	.align 1
.L110:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:268:                 else if(mode==7u && reg==1u){
	tst	r6,r6	!
	bt.s	.L111		!
	mov.w	@(28,r15),r0	!,,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:49:     return *(const NativeHotRomWord *)p;
	mov	r10,r7	! _3, tmp1136
	add	r12,r7	! pc, tmp1136
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:269:                     address=((u32)ext<<16)|native_hot_rom_word(program+pc+4u);index=4;
	mov.l	@(32,r15),r6	! %sfp, tmp1139
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:269:                     address=((u32)ext<<16)|native_hot_rom_word(program+pc+4u);index=4;
	mov	#4,r5	!, kind
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:269:                     address=((u32)ext<<16)|native_hot_rom_word(program+pc+4u);index=4;
	mov.w	@(4,r7),r0	!, tmp1136,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:269:                     address=((u32)ext<<16)|native_hot_rom_word(program+pc+4u);index=4;
	shll16	r6	!, tmp1139
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:269:                     address=((u32)ext<<16)|native_hot_rom_word(program+pc+4u);index=4;
	extu.w	r0,r7	!, MEM[(const NativeHotRomWord * {ref-all})_156]
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:269:                     address=((u32)ext<<16)|native_hot_rom_word(program+pc+4u);index=4;
	bra	.L106	!
	or	r6,r7		! tmp1139, address
	.align 1
.L396:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:62:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	and	#1,r0	!,
	mov.l	r0,@(44,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:62:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	mov.l	@(32,r15),r0	! %sfp,
	tst	#1,r0	!,
	bt.s	.L64		!
	mov	#1,r0	!,
	mov.l	@(44,r15),r0	! %sfp,
	extu.b	r3,r3	! pretmp_749, high
	mov.l	r3,@(32,r15)	! high, %sfp
	mov.l	r0,@(24,r15)	!, %sfp
.L372:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:173:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.w	.L510,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:62:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	mov.l	r14,@(36,r15)	! target, %sfp
	mov.w	.L511,r2	!,
	mov.l	@(40,r15),r14	! %sfp, target
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:173:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	bra	.L60	!
	mov.l	r0,@(40,r15)	!, %sfp
	.align 1
.L507:
	.short	16384
.L502:
	.short	16400
.L511:
	.short	255
.L510:
	.short	128
.L512:
	.align 2
.L506:
	.long	-1589248
.L503:
	.long	_board
.L504:
	.long	786430
.L505:
	.long	_lea_cost.6897
.L508:
	.long	786431
	.align 1
.L120:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:295:             next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	mov	r3,r0	! _286,
	cmp/eq	#1,r0	!,
	bf	.L611		!
	mov	r12,r14	! pc, target
	bra	.L119	!
	add	#6,r14	!, target
	.align 1
.L406:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:156:                     if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
	add	#8,r6	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:156:                     if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
	add	r2,r0	! _899,
	bra	.L48	!
	mov.l	r0,@(32,r15)	!, %sfp
	.align 1
.L399:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:284:                     u32 sp=cpu.a_regs[7].l-4u;
	mov	r6,r0	! _170,
	add	#-4,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	tst	#1,r0	!,
	bf.s	.L609		!
	mov.l	r0,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.l	.L513,r0	!,
	add	r0,r6	!, _471
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.w	.L514,r0	!,
	cmp/hi	r0,r6	!, _471
	bf.s	.L674		!
	mov.l	@(28,r15),r0	! %sfp,
.L609:
	bra	.L678	!
	mov	r4,r10	! retired, retired
.L674:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:286:                     u16 *word=&board.ram[(sp-0x184000u)>>1];
	shlr	r6		! _171
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:287:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	r0,@(60,r11)	!, cpu.a_regs[7].l
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:287:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	.L518,r0	!,
	add	r0,r6	!, tmp1190
	mov.l	.L519,r0	!, tmp1189
	add	r6,r6	! tmp1191
	add	r0,r6	! tmp1189, tmp1192
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:287:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	@(24,r15),r0	! %sfp, tmp1193
	shlr16	r0	!, tmp1193
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:287:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	r0,@r6	! tmp1193, MEM[(u16 *)&board].ram
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:287:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	@(24,r15),r0	! %sfp,
	mov.w	r0,@(2,r6)	!,, tmp1192
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:294:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov	r5,r0	! kind,
	mov.l	.L517,r6	!, tmp1198
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:294:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov	#8,r5	!, _266
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:294:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.b	@(r0,r6),r6	! jump_cost,
	bra	.L144	!
	extu.b	r6,r6	! tmp1199, _241
	.align 1
.L111:
	exts.w	r0,r6	!, _940
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:270:                 }else if(mode==7u && reg==2u){address=pc+2u+(u32)(s32)(s16)ext;index=5;}
	mov	r3,r0	! _286, tmp1530
	cmp/eq	#2,r0	!, tmp1530
	bf.s	.L112		!
	tst	r7,r7	! _140
	bt.s	.L112		!
	mov	r6,r7	! _940, address
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:270:                 }else if(mode==7u && reg==2u){address=pc+2u+(u32)(s32)(s16)ext;index=5;}
	bra	.L106	!
	add	r14,r7	! target, address
	.align 1
.L408:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:226:     }else if(size==2u)*word=(u16)value;
	mov.w	.L518,r2	!,
	add	r2,r3	!, tmp937
	mov.l	.L519,r2	!, tmp936
	mov	r3,r0	! tmp937, tmp938
	add	r0,r0	! tmp938
	bra	.L82	!
	mov.w	r7,@(r0,r2)	! _990, MEM[(u16 *)&board].ram
	.align 1
.L403:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:225:         else *word=(u16)((*word&255u)|((value&255u)<<8));
	shll8	r3	!, tmp933
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:225:         else *word=(u16)((*word&255u)|((value&255u)<<8));
	or	r3,r2		! tmp933, tmp935
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_objects.inc:225:         else *word=(u16)((*word&255u)|((value&255u)<<8));
	bra	.L82	!
	mov.w	r2,@r7	! tmp935, MEM[(u16 *)&board].ram
	.align 1
.L407:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:159:                         u32 index=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	shll2	r2	!, tmp1509
	add	r11,r2	! tmp1420, tmp1510
	bra	.L52	!
	mov.l	@(32,r2),r3	! cpu.a_regs[xr_318].l, index
	.align 1
.L64:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:62:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	shlr8	r3	!, high
	mov.l	r3,@(32,r15)	! high, %sfp
	bra	.L372	!
	mov.l	r0,@(44,r15)	!, %sfp
	.align 1
.L112:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:272:                     unsigned xr=(ext>>12)&7u;
	mov.l	@(32,r15),r0	! %sfp, tmp1143
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:273:                     u32 value=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	cmp/pz	r6	! _940
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:272:                     unsigned xr=(ext>>12)&7u;
	shlr8	r0	!, tmp1143
	shlr2	r0	!, tmp1143
	shlr2	r0	!, tmp1143
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:273:                     u32 value=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	bf.s	.L409		!
	and	#7,r0	!, xr
	shll2	r0	!, tmp1151
	mov.l	@(r0,r11),r7	! cpu.d_regs[xr_406].l, value
.L114:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:274:                     if(!(ext&0x800u))value=(u32)(s32)(s16)value;
	mov.l	@(32,r15),r5	! %sfp,
	mov.w	.L520,r6	!,
	tst	r6,r5	!,
	bf.s	.L704		!
	mov.l	@(32,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:274:                     if(!(ext&0x800u))value=(u32)(s32)(s16)value;
	exts.w	r7,r7	! value, value
.L704:
	exts.b	r0,r6	!, _923
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:275:                     address=(mode==6u?cpu.a_regs[reg].l:pc+2u)+value+(u32)(s32)(s8)ext;
	mov	r2,r0	! _281,
	cmp/eq	#6,r0	!,
	bt	.L410		!
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:275:                     address=(mode==6u?cpu.a_regs[reg].l:pc+2u)+value+(u32)(s32)(s8)ext;
	add	r14,r6	! target, tmp1366
	add	r6,r7	! tmp1366, address
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:276:                     index=mode==6u?2u:6u;
	bra	.L106	!
	mov	#6,r5	!, kind
	.align 1
.L409:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:273:                     u32 value=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	mov	r0,r7	! xr, tmp1491
	shll2	r7	!, tmp1491
	add	r11,r7	! tmp1420, tmp1492
	bra	.L114	!
	mov.l	@(32,r7),r7	! cpu.a_regs[xr_406].l, value
	.align 1
.L410:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:275:                     address=(mode==6u?cpu.a_regs[reg].l:pc+2u)+value+(u32)(s32)(s8)ext;
	mov	r3,r5	! _286, tmp1489
	shll2	r5	!, tmp1489
	add	r11,r5	! tmp1420, tmp1490
	mov.l	@(32,r5),r5	! cpu.a_regs[reg_389].l, cpu.a_regs[reg_389].l
	add	r5,r6	! cpu.a_regs[reg_389].l, tmp1162
	add	r6,r7	! tmp1162, address
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:276:                     index=mode==6u?2u:6u;
	bra	.L106	!
	mov	#2,r5	!, kind
	.align 1
.L383:
! /workspace/scratch/2e50c771c446/caveman-r15-hot-rom/src/native_hot_control.inc:140:             if(mode==0u)value=cpu.d_regs[reg].l;
	bra	.L698	!
	tst	r7,r7	! _157
	.align 1
.L514:
	.short	16380
.L518:
	.short	16400
.L520:
	.short	2048
.L521:
	.align 2
.L513:
	.long	-1589252
.L519:
	.long	_board
.L517:
	.long	_jump_cost.6898
	.size	_native_hot_run, .-_native_hot_run
