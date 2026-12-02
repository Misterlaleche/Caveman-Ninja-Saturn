_native_hot_run:
	mov.l	r8,@-r15	!,
	mov.l	r9,@-r15	!,
	mov.l	r10,@-r15	!,
	mov.l	r11,@-r15	!,
	mov.l	r12,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:85:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved())return 0;
	mov.l	.L450,r9	!, tmp1648
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:84: {
	mov.l	r13,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:85:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved())return 0;
	mov.l	@(52,r9),r8	! cpu.cycles_remaining, remaining
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:84: {
	mov.l	r14,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:85:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved())return 0;
	cmp/pl	r8	! remaining
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:84: {
	sts.l	pr,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:85:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved())return 0;
	mov.l	.L451,r12	!, tmp1649
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:85:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved())return 0;
	bf.s	.L18		!
	add	#-52,r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:321:     if(native_slice_callbacks_trusted)
	mov.l	.L452,r1	!, tmp731
	mov.b	@r1,r1	! native_slice_callbacks_trusted, native_slice_callbacks_trusted
	tst	r1,r1	! native_slice_callbacks_trusted
	bf	.L400		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:325:     return execution_is_unobserved() && cpu.int_ack==interrupt_ack &&
	mov.l	.L453,r0	!, tmp768
	mov.l	r4,@(4,r15)	!,
	jsr	@r0	! tmp768
	mov.l	r5,@r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:327:         !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	tst	r0,r0	! _592
	mov.l	@(4,r15),r4	!,
	bt.s	.L18		!
	mov.l	@r15,r5	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:325:     return execution_is_unobserved() && cpu.int_ack==interrupt_ack &&
	mov.l	@(60,r9),r2	! cpu.int_ack, cpu.int_ack
	mov.l	.L454,r1	!, tmp771
	cmp/eq	r1,r2	! tmp771, cpu.int_ack
	bf.s	.L756		!
	mov	#0,r0	!, <retval>
	bra	.L401
	nop	!
.L18:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:85:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved())return 0;
	mov	#0,r0	!, <retval>
.L756:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:295: }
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
.L400:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:298:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov.l	@(32,r9),r1	! cpu.model, cpu.model
	tst	r1,r1	! cpu.model
	bf.s	.L756		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:297:     return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
	mov	r12,r2	! tmp1649, tmp738
	add	#96,r2	!, tmp738
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:297:     return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
	mov.b	@(4,r2),r0	!, tmp738,
	tst	r0,r0	! cpu.stopped
	bf.s	.L756		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:297:     return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
	mov.b	@(5,r2),r0	!, tmp738, cpu.trace_pending
	tst	r0,r0	! cpu.trace_pending
	bf.s	.L756		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:298:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov	r12,r2	! tmp1649, tmp746
	add	#64,r2	!, tmp746
	mov.w	@(8,r2),r0	!, tmp746, tmp1769
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:297:     return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
	cmp/pz	r0	! tmp1769
	bf.s	.L18		!
	extu.w	r0,r1	!, _608
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:298:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov	r12,r0	! tmp1649, tmp750
	add	#80,r0	!, tmp750
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:298:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov.b	@(8,r0),r0	!, tmp750, cpu.nmi_pending
	tst	r0,r0	! cpu.nmi_pending
	bf.s	.L756		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:299:        cpu.irq_level<=(int)((cpu.sr>>8)&7u);
	mov	r1,r0	! _608, tmp755
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:298:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov.l	@(20,r2),r1	! cpu.irq_level, cpu.irq_level
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:299:        cpu.irq_level<=(int)((cpu.sr>>8)&7u);
	shlr8	r0	!, tmp755
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:299:        cpu.irq_level<=(int)((cpu.sr>>8)&7u);
	and	#7,r0	!, tmp758
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:298:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	cmp/gt	r0,r1	! tmp758, cpu.irq_level
	bt.s	.L756		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:323:             !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	mov	r2,r6	!,
	add	#64,r6	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:322:         return native_cpu_state_is_unobserved() &&
	mov.b	@(7,r6),r0	!,, cpu.operand_program_space
	tst	r0,r0	! cpu.operand_program_space
	bf.s	.L18		!
	mov.l	r6,@(16,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:323:             !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	mov.l	@(16,r15),r7	! %sfp,
.L757:
	mov.b	@(6,r7),r0	!,, cpu.fault_bus_word_valid
	tst	r0,r0	! cpu.fault_bus_word_valid
	bf.s	.L756		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:86:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	.L455,r1	!, tmp1651
	mov	#0,r10	!, retired
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:88:     unsigned retired=0,last_valid=cpu.fault_pc_valid;
	mov.l	@(16,r15),r6	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:86:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	@(4,r1),r2	! cpu.ppc,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:87:     u16 last_ir=cpu.ir;
	mov.w	@(10,r1),r0	!, tmp1651, cpu.ir
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:86:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	r2,@(8,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:87:     u16 last_ir=cpu.ir;
	extu.w	r0,r0	! cpu.ir,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:248:                 u16 ext=m68k_rom_word(program+pc+2u);
	mov.l	.L456,r2	!, tmp798
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:86:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	@(56,r1),r3	! cpu.fault_pc,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:248:                 u16 ext=m68k_rom_word(program+pc+2u);
	mov.l	@r2,r2	! program,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:87:     u16 last_ir=cpu.ir;
	mov.l	r0,@(12,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:86:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	@(0,r1),r13	! cpu.pc, pc
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:88:     unsigned retired=0,last_valid=cpu.fault_pc_valid;
	mov.b	@(2,r6),r0	!,, cpu.fault_pc_valid
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:86:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	r3,@(20,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:88:     unsigned retired=0,last_valid=cpu.fault_pc_valid;
	extu.b	r0,r6	! cpu.fault_pc_valid, last_valid
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:248:                 u16 ext=m68k_rom_word(program+pc+2u);
	mov.l	r2,@(28,r15)	!, %sfp
.L21:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:94:         if(kind>=HOT_MOVE){
	mov	#6,r2	!, tmp799
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:91:         u32 next=pc+2u,next_fault=fault;
	mov	r13,r14	! pc, target
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:94:         if(kind>=HOT_MOVE){
	cmp/hi	r2,r5	! tmp799, kind
	bt.s	.L753		!
	add	#2,r14	!, target
	bra	.L24	!
	mov	r5,r0	! kind,
.L753:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:95:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
	mov	r4,r0	! opcode, tmp800
	shlr2	r0	!, tmp800
	shlr	r0		! tmp800
	mov	#7,r11	!, _154
	and	r0,r11	! tmp800, _154
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:97:             if(kind==HOT_MOVE){
	mov	r5,r0	! kind,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:95:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
	mov	#7,r2	!, reg
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:97:             if(kind==HOT_MOVE){
	cmp/eq	#7,r0	!,
	bf.s	.L752		!
	and	r4,r2	! opcode, reg
	bra	.L402	!
	mov	r4,r7	! opcode, tmp805
.L752:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:107:                 if(mode==1u || (mode==7u && reg!=1u))break;
	mov	r11,r0	! _154,
	cmp/eq	#1,r0	!,
	bt	.L560		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:107:                 if(mode==1u || (mode==7u && reg!=1u))break;
	cmp/eq	#7,r0	!, tmp1772
	bf.s	.L211		!
	mov	r2,r0	! reg,
	cmp/eq	#1,r0	!,
	bf	.L560		!
.L211:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:108:                 if(kind==HOT_BTST){
	mov	r5,r0	! kind,
	cmp/eq	#8,r0	!,
	bf	.L750		!
	bra	.L403	!
	tst	r11,r11	! _154
.L750:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:116:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov	r4,r0	! opcode, tmp876
	shlr2	r0	!, tmp876
	shlr2	r0	!, tmp876
	shlr2	r0	!, tmp876
	mov	#3,r3	!, _405
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:116:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	tst	#3,r0	!, tmp876
	bf.s	.L749		!
	and	r0,r3	! tmp876, _405
	bra	.L182	!
	mov	#1,r0	!,
.L749:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:116:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov	r3,r0	! _405,
	cmp/eq	#1,r0	!,
	bf	.L748		!
	bra	.L404	!
	mov	#2,r0	!,
.L748:
	mov	#4,r0	!,
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:117:                     unsigned bytes=size==4u?4u:2u;
	mov	#4,r7	!, _240
.L41:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r14,r0	! target,
	tst	#1,r0	!,
	bf	.L560		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L458,r3	!, tmp881
	sub	r7,r3	! _240, tmp881
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	cmp/hi	r3,r14	! tmp881, target
	bt.s	.L560		!
	mov.l	@(28,r15),r0	! %sfp, _23
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:119:                     source=m68k_rom_word(program+next);
	add	r14,r0	! target, _23
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _23
	bf	.L747		!
	bra	.L405	!
	mov.w	@r0,r3	! MEM[(const M68kRomWord * {ref-all})_23],
.L747:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r3	! MEM[(const u8 *)_23],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _23, MEM[(const u8 *)_23 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r3,r3	! MEM[(const u8 *)_23], tmp1763
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_23 + 1B], MEM[(const u8 *)_23 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r3,r3	! tmp1763, tmp1764
	or	r0,r3		! MEM[(const u8 *)_23 + 1B], _373
.L43:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:120:                     if(size==4u)source=(source<<16)|m68k_rom_word(program+next+2u);
	mov.l	@(24,r15),r0	! %sfp,
	add	r7,r14	! _240, target
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:119:                     source=m68k_rom_word(program+next);
	mov.l	r3,@(36,r15)	! _373, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:120:                     if(size==4u)source=(source<<16)|m68k_rom_word(program+next+2u);
	cmp/eq	#4,r0	!,
	bt.s	.L406		!
	mov	#8,r7	!, cost
.L32:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:124:             if(mode==0u)value=cpu.d_regs[reg].l;
	tst	r11,r11	! _154
.L763:
	bt.s	.L776		!
	mov	r2,r0	! reg, tmp904
.L49:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:126:             else if(mode==7u && reg==4u){
	mov	r11,r0	! _154,
	cmp/eq	#7,r0	!,
	movt	r3		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:126:             else if(mode==7u && reg==4u){
	mov	r2,r0	! reg, tmp1773
	cmp/eq	#4,r0	!, tmp1773
	bf.s	.L565		!
	mov.l	r3,@(40,r15)	!, %sfp
	tst	r3,r3	!
	bf	.L746		!
.L565:
	bra	.L51	!
	mov	r11,r0	! _154,
.L746:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:127:                 unsigned bytes=size==4u?4u:2u;
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	bf	.L745		!
	bra	.L187	!
	mov	#4,r3	!,
.L745:
	mov	#2,r2	!,
	mov.l	r2,@(32,r15)	!, %sfp
.L52:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r14,r0	! target,
	tst	#1,r0	!,
	bf.s	.L560		!
	mov.l	@(32,r15),r3	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L458,r2	!, tmp918
	sub	r3,r2	!, tmp918
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	cmp/hs	r14,r2	! target, tmp918
	bt	.L592		!
.L560:
	bra	.L755	!
	mov	r10,r11	! retired, retired
.L592:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:129:                 value=m68k_rom_word(program+next);
	mov.l	@(28,r15),r3	! %sfp, _35
	add	r14,r3	! target, _35
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	mov	r3,r0	! _35,
	tst	#1,r0	!,
	bf	.L744		!
	bra	.L407	!
	mov.w	@r3,r2	! MEM[(const M68kRomWord * {ref-all})_35],
.L744:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r3,r2	! MEM[(const u8 *)_35],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r3),r0	!, _35,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_35], tmp1757
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r3	! MEM[(const u8 *)_35 + 1B], MEM[(const u8 *)_35 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1757, tmp1758
	or	r3,r2		! MEM[(const u8 *)_35 + 1B], _324
.L54:
	mov.l	@(32,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:129:                 value=m68k_rom_word(program+next);
	mov	r2,r3	! _324, high
	add	r14,r0	! target,
	mov.l	r0,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:130:                 if(size==4u)value=(value<<16)|m68k_rom_word(program+next+2u);
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	bf.s	.L743		!
	mov	#4,r0	!, _244
	bra	.L408	!
	mov.l	@(28,r15),r3	! %sfp,
.L743:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:131:                 next+=bytes;cost+=size==4u?8:4;
	add	r0,r7	! _244, cost
	bra	.L48	!
	mov.l	@(32,r15),r14	! %sfp, target
	.align 1
.L401:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:326:         !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
	mov.l	.L459,r1	!, tmp774
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:325:     return execution_is_unobserved() && cpu.int_ack==interrupt_ack &&
	mov.l	@(12,r1),r2	! cpu.reset_cb, cpu.reset_cb
	tst	r2,r2	! cpu.reset_cb
	bf	.L569		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:326:         !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
	mov.l	@(16,r1),r2	! cpu.tas_cb, cpu.tas_cb
	tst	r2,r2	! cpu.tas_cb
	bf	.L569		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:326:         !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
	mov.l	@(20,r1),r1	! cpu.illg_cb, cpu.illg_cb
	tst	r1,r1	! cpu.illg_cb
	bf	.L569		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:327:         !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	mov.l	.L460,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:326:         !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
	mov.b	@(7,r1),r0	!,, cpu.operand_program_space
	tst	r0,r0	! cpu.operand_program_space
	bt.s	.L577		!
	mov.l	r1,@(16,r15)	!, %sfp
.L569:
	bra	.L756	!
	mov	#0,r0	!, <retval>
.L577:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:323:             !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	bra	.L757	!
	mov.l	@(16,r15),r7	! %sfp,
.L461:
	.align 2
.L450:
	.long	_cpu+188
.L451:
	.long	_cpu
.L452:
	.long	_native_slice_callbacks_trusted.lto_priv.215
.L453:
	.long	_execution_is_unobserved.lto_priv.227
.L454:
	.long	_interrupt_ack.lto_priv.183
.L455:
	.long	_cpu+64
.L456:
	.long	_program.lto_priv.219
.L458:
	.long	786432
.L459:
	.long	_cpu+252
.L460:
	.long	_cpu+128
	.align 1
.L406:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:120:                     if(size==4u)source=(source<<16)|m68k_rom_word(program+next+2u);
	mov.l	@(28,r15),r7	! %sfp,
	mov	r13,r0	! pc, tmp893
	add	#4,r0	!, tmp893
	add	r7,r0	!, _26
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _26
	bf.s	.L741		!
	shll16	r3	!, _24
	bra	.L409	!
	mov.w	@r0,r7	! MEM[(const M68kRomWord * {ref-all})_26],
.L741:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r7	! MEM[(const u8 *)_26],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _26, MEM[(const u8 *)_26 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r7,r7	! MEM[(const u8 *)_26], tmp1761
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_26 + 1B], MEM[(const u8 *)_26 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r7,r7	! tmp1761, tmp1762
	or	r0,r7		! MEM[(const u8 *)_26 + 1B], _348
.L46:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:120:                     if(size==4u)source=(source<<16)|m68k_rom_word(program+next+2u);
	or	r3,r7		! _24, _348
	mov.l	r7,@(36,r15)	! _348, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:121:                     next+=bytes;cost=(size==4u?8:4)+(size==4u && mode==0u?6:4);
	tst	r11,r11	! _154
	bt.s	.L40		!
	mov	#14,r7	!, cost
	bra	.L410	!
	mov	#12,r7	!, cost
.L40:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:124:             if(mode==0u)value=cpu.d_regs[reg].l;
	mov	r2,r0	! reg, tmp904
.L776:
	shll2	r0	!, tmp904
	mov.l	@(r0,r12),r3	! cpu.d_regs[reg_286].l, high
.L48:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:156:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#1,r0	!,
	bt	.L739		!
	bra	.L758	!
	cmp/eq	#2,r0	!,
.L739:
	extu.b	r3,r2	! high,
	mov	#0,r0	!,
	mov.l	r2,@(32,r15)	!, %sfp
	mov.l	@(20,r15),r2	! %sfp,
	mov.l	r0,@(48,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:157:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.w	.L462,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:156:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	r2,@(40,r15)	!, %sfp
	mov.w	.L463,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:157:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.l	r0,@(44,r15)	!, %sfp
.L77:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:159:             if(kind==HOT_MOVE){
	mov	r5,r0	! kind,
	cmp/eq	#7,r0	!,
	bf	.L738		!
	bra	.L411	!
	mov	r4,r3	! opcode, tmp1065
.L738:
	mov.w	@(8,r1),r0	!, tmp1651, cpu.sr
	extu.w	r0,r0	! cpu.sr,
	mov.l	r0,@(8,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:181:             }else if(kind==HOT_BTST){
	mov	r5,r0	! kind,
	cmp/eq	#8,r0	!,
	bf.s	.L737		!
	mov.l	@(32,r15),r0	! %sfp,
	bra	.L412	!
	mov.l	@(8,r15),r6	! %sfp, _89
.L737:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:190:                 source&=mask;u32 result=(value-source)&mask;
	mov.l	@(36,r15),r6	! %sfp, source
	and	r2,r6	! _1226, source
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:190:                 source&=mask;u32 result=(value-source)&mask;
	mov.l	@(32,r15),r11	! %sfp, _94
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:191:                 unsigned flags=(source>value?1u:0u)|
	cmp/hi	r0,r6	!, source
	movt	r0		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:190:                 source&=mask;u32 result=(value-source)&mask;
	sub	r6,r11	! source, _94
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:192:                     (((source^value)&(result^value)&sign)?2u:0u)|
	mov.l	@(36,r15),r6	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:190:                 source&=mask;u32 result=(value-source)&mask;
	mov	r11,r5	! _94, result
	and	r2,r5	! _1226, result
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:192:                     (((source^value)&(result^value)&sign)?2u:0u)|
	xor	r3,r6	! high,
	mov.l	r6,@(20,r15)	!, %sfp
	xor	r11,r3	! _94, tmp1213
	mov.l	@(44,r15),r6	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:191:                 unsigned flags=(source>value?1u:0u)|
	mov.l	r0,@(12,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:192:                     (((source^value)&(result^value)&sign)?2u:0u)|
	and	r6,r2	!, tmp1211
	mov.l	@(20,r15),r6	! %sfp,
	and	r6,r2	!, tmp1212
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:192:                     (((source^value)&(result^value)&sign)?2u:0u)|
	tst	r3,r2	! tmp1213, tmp1212
	bt.s	.L777		!
	tst	r5,r5	! result
	or	#2,r0		!, _855
.L777:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:193:                     (result?0u:4u)|((result&sign)?8u:0u);
	bf.s	.L736		!
	mov.l	@(44,r15),r2	! %sfp,
	bra	.L116	!
	or	#4,r0		!, _855
.L736:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:193:                     (result?0u:4u)|((result&sign)?8u:0u);
	tst	r5,r2	! result,
	bt.s	.L767		!
	mov.l	@(8,r15),r3	! %sfp,
	or	#8,r0		!, _855
.L767:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:194:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	mov	#-16,r2	!, tmp1219
	and	r3,r2	!, tmp1218
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:194:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	or	r2,r0		! tmp1218, tmp1222
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:194:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	mov.l	@(40,r15),r5	! %sfp,
.L762:
	mov.l	@(48,r15),r6	! %sfp, last_valid
	mov.w	r0,@(8,r1)	! tmp1222,, tmp1651
	mov.l	r5,@(20,r15)	!, %sfp
.L93:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:284:         pc=next;remaining-=cost;++retired;
	sub	r7,r8	! cost, remaining
.L768:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:287:         if(remaining<=0 || native_dispatch_entry(pc) || !native_hot_rom(pc,2))break;
	cmp/pl	r8	! remaining
	bf.s	.L205		!
	add	#1,r10	!, retired
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:208:     if(pc>=0x46038u)return 0;
	mov.l	.L464,r2	!, tmp1472
	cmp/hi	r2,r14	! tmp1472, target
	bt.s	.L778		!
	mov	r14,r2	! target, tmp1702
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:209:     unsigned page=native_dispatch_pages[pc>>8];
	mov.l	.L465,r2	!, tmp1474
	mov	r14,r0	! target, tmp1475
	shlr8	r0	!, tmp1475
	mov.b	@(r0,r2),r2	! native_dispatch_pages,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r14,r0	! target, tmp1478
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	extu.b	r2,r3	!, tmp1480
	mov.l	.L466,r2	!, tmp1473
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r0	!, tmp1478
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shll2	r3	!, tmp1480
	shll2	r3	!, tmp1480
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r0	!, tmp1478
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	and	#15,r0	!, tmp1479
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	add	r3,r2	! tmp1480, tmp1481
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov.b	@(r0,r2),r3	! native_dispatch_entries, tmp1704
	mov	r14,r0	! target, tmp1484
	mov.l	.L467,r2	!, tmp1483
	and	#15,r0	!, tmp1484
	mov.b	@(r0,r2),r2	! bit, tmp1703
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:287:         if(remaining<=0 || native_dispatch_entry(pc) || !native_hot_rom(pc,2))break;
	tst	r2,r3	! tmp1703, tmp1704
	bf.s	.L205		!
	mov	r14,r2	! target, tmp1702
.L778:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	shlr	r2		! tmp1702
	bt	.L205		!
	mov.l	.L468,r2	!,
	cmp/hs	r14,r2	! target,
	bf	.L205		!
	bra	.L413	!
	mov.l	@(28,r15),r0	! %sfp, _179
.L205:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:19:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	mov.l	r4,@(12,r15)	! opcode, %sfp
.L760:
	mov	r10,r11	! retired, retired
	mov.l	r13,@(8,r15)	! pc, %sfp
	mov	r14,r13	! target, pc
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:291:     if(!retired)return 0;
	tst	r11,r11	! retired
.L759:
	bf.s	.L742		!
	mov.l	@(16,r15),r3	! %sfp,
	bra	.L756	!
	mov	#0,r0	!, <retval>
.L742:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	@(12,r15),r0	! %sfp,
	mov.w	r0,@(10,r1)	!,, tmp1651
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	mov	r6,r0	! last_valid, tmp1580
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	mov.l	@(20,r15),r2	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	and	#1,r0	!, tmp1580
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	@(8,r15),r7	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	mov.b	r0,@(2,r3)	! tmp1580,,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	mov	#0,r0	!, tmp1583
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	r13,@(0,r1)	! pc, cpu.pc
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	mov.l	r2,@(56,r1)	!, cpu.fault_pc
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	mov.l	r0,@(40,r1)	! tmp1583, cpu.exception_thrown
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	r7,@(4,r1)	!, cpu.ppc
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:17:     cpu.fault_program_access=false;cpu.fault_valid=false;cpu.group0_fault=false;
	mov.l	.L469,r1	!, tmp1585
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	r8,@(52,r9)	! remaining, cpu.cycles_remaining
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	mov	r1,r2	! tmp1585, tmp1593
	add	#-30,r2	!, tmp1593
	mov.w	r0,@(16,r2)	! tmp1583,, tmp1593
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	add	#-14,r1	!, tmp1597
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:293:     board_native_hot_control_instructions+=retired;
	mov.l	.L470,r2	!, tmp1600
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:17:     cpu.fault_program_access=false;cpu.fault_valid=false;cpu.group0_fault=false;
	mov.w	r0,@(16,r1)	! tmp1583,, tmp1597
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:17:     cpu.fault_program_access=false;cpu.fault_valid=false;cpu.group0_fault=false;
	mov.w	r0,@(24,r1)	! tmp1583,, tmp1597
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	mov.b	r0,@(2,r1)	! tmp1586,, tmp1597
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:294:     return 1;
	mov	#1,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:293:     board_native_hot_control_instructions+=retired;
	mov.l	@r2,r1	! board_native_hot_control_instructions, board_native_hot_control_instructions
	add	r11,r1	! retired, tmp1602
	mov.l	r1,@r2	! tmp1602, board_native_hot_control_instructions
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:295: }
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
.L408:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:130:                 if(size==4u)value=(value<<16)|m68k_rom_word(program+next+2u);
	mov	r14,r0	! target, tmp930
	add	#2,r0	!, tmp930
	add	r3,r0	!, _38
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _38
	bf.s	.L734		!
	shll16	r2	!, _36
	bra	.L414	!
	mov.w	@r0,r3	! MEM[(const M68kRomWord * {ref-all})_38],
.L734:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r3	! MEM[(const u8 *)_38],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _38, MEM[(const u8 *)_38 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r3,r3	! MEM[(const u8 *)_38], tmp1755
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_38 + 1B], MEM[(const u8 *)_38 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r3,r3	! tmp1755, tmp1756
	or	r0,r3		! MEM[(const u8 *)_38 + 1B], _303
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:130:                 if(size==4u)value=(value<<16)|m68k_rom_word(program+next+2u);
	or	r2,r3		! _36, high
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:131:                 next+=bytes;cost+=size==4u?8:4;
	mov	#8,r0	!, _244
.L447:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:131:                 next+=bytes;cost+=size==4u?8:4;
	add	r0,r7	! _244, cost
	bra	.L48	!
	mov.l	@(32,r15),r14	! %sfp, target
	.align 1
.L402:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:98:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr8	r7	!, tmp805
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:98:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	mov	r4,r0	! opcode, tmp806
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:98:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr2	r7	!, tmp805
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:98:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr2	r0	!, tmp806
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:98:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr2	r7	!, tmp805
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:98:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr2	r0	!, tmp806
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:98:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	extu.w	r7,r7	! tmp805,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:98:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr2	r0	!, tmp806
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:98:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	and	#7,r0	!, tmp806
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:98:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	mov.l	r7,@(24,r15)	!, %sfp
	mov	#2,r3	!, tmp811
	cmp/hi	r3,r0	! tmp811, tmp806
	movt	r7		! tmp810
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:98:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	mov.l	r0,@(32,r15)	! tmp806, %sfp
	cmp/eq	#5,r0	!, tmp806
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:99:                 size=top==1u?1u:top==3u?2u:4u;
	mov.l	@(24,r15),r0	! %sfp,
	mov	#-1,r3	!, tmp1768
	negc	r3,r3	! tmp1768, tmp813
	cmp/eq	#1,r0	!,
	bf.s	.L733		!
	and	r7,r3	! tmp810, _888
	bra	.L26	!
	tst	r3,r3	! _888
.L733:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:99:                 size=top==1u?1u:top==3u?2u:4u;
	cmp/eq	#3,r0	!,
	bf	.L732		!
	bra	.L27	!
	mov	#2,r0	!,
.L732:
	mov	#4,r0	!,
	mov.l	r0,@(24,r15)	!, %sfp
.L28:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:103:                 if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
	tst	r3,r3	! _888
	bt.s	.L779		!
	tst	r11,r11	! _154
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:103:                 if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
	mov.l	@(32,r15),r0	! %sfp,
	cmp/eq	#7,r0	!,
	bf.s	.L396		!
	mov	r4,r0	! opcode, tmp825
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:104:                     !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
	shlr8	r0	!, tmp825
	shlr	r0		! tmp825
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:104:                     !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
	and	#7,r0	!, tmp828
	cmp/eq	#1,r0	!, tmp828
	bt	.L31		!
	.align 2
.L396:
	mov	r10,r11	! retired, retired
	.align 2
.L755:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:291:     if(!retired)return 0;
	bra	.L759	!
	tst	r11,r11	! retired
	.align 1
.L462:
	.short	128
.L463:
	.short	255
.L471:
	.align 2
.L464:
	.long	286775
.L465:
	.long	_native_dispatch_pages
.L466:
	.long	_native_dispatch_entries
.L467:
	.long	_bit.6600
.L468:
	.long	786430
.L469:
	.long	_cpu+126
.L470:
	.long	_board_native_hot_control_instructions
	.align 1
.L24:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:196:         }else if(kind==HOT_MOVEQ){
	cmp/eq	#2,r0	!,
	bt.s	.L415		!
	cmp/eq	#3,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:200:         }else if(kind==HOT_RTS){
	bf.s	.L731		!
	cmp/eq	#1,r0	!, tmp1778
	bra	.L416	!
	mov.l	@(60,r12),r5	! cpu.a_regs[7].l, sp
.L731:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:207:         }else if(kind==HOT_BRANCH || kind==HOT_DBCC){
	bt.s	.L583		!
	cmp/eq	#6,r0	!, tmp1779
	bf.s	.L730		!
	cmp/eq	#5,r0	!,
.L583:
	bra	.L213	!
	mov	r4,r0	! opcode, tmp1272
.L730:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:238:         }else if(kind==HOT_CONTROL){
	bf.s	.L729		!
	cmp/eq	#4,r0	!,
	bra	.L417	!
	mov	r4,r0	! opcode, tmp1356
.L729:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:281:         }else if(kind!=HOT_NOP)break;
	bf	.L396		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:93:         int cost=4;
	mov	#4,r7	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:92:         unsigned valid=0;
	bra	.L93	!
	mov	#0,r6	!, last_valid
	.align 1
.L31:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:124:             if(mode==0u)value=cpu.d_regs[reg].l;
	tst	r11,r11	! _154
	.align 1
.L779:
	bt	.L728		!
	bra	.L47	!
	mov	r11,r0	! _154,
.L728:
	mov	#0,r0	!,
	mov.l	r0,@(36,r15)	!, %sfp
	bra	.L40	!
	mov	#4,r7	!, cost
	.align 1
.L415:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:198:             cpu.d_regs[(opcode>>9)&7u].l=value;
	mov	r4,r0	! opcode, tmp1225
	shlr8	r0	!, tmp1225
	shlr	r0		! tmp1225
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:198:             cpu.d_regs[(opcode>>9)&7u].l=value;
	and	#7,r0	!, tmp1229
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:197:             u32 value=(u32)(s32)(s8)opcode;
	exts.b	r4,r2	! opcode, _105
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:198:             cpu.d_regs[(opcode>>9)&7u].l=value;
	shll2	r0	!, tmp1229
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	mov.l	.L472,r3	!, tmp1234
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	tst	r2,r2	! _105
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:198:             cpu.d_regs[(opcode>>9)&7u].l=value;
	mov.l	r2,@(r0,r12)	! _105, cpu.d_regs[_107].l
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	mov.w	@(8,r1),r0	!, tmp1651, cpu.sr
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	bf.s	.L727		!
	and	r3,r0	! tmp1234, prephitmp_164
	bra	.L119	!
	or	#4,r0		!, prephitmp_164
.L727:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	cmp/pz	r2	! _105
	bt	.L120		!
	or	#8,r0		!, prephitmp_164
.L120:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	mov.w	r0,@(8,r1)	! prephitmp_164,, tmp1651
.L761:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:93:         int cost=4;
	mov	#4,r7	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:92:         unsigned valid=0;
	bra	.L93	!
	mov	#0,r6	!, last_valid
	.align 1
.L413:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:288:         opcode=m68k_rom_word(program+pc);kind=native_hot_kind(opcode);
	add	r14,r0	! target, _179
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _179
	bf	.L726		!
	bra	.L418	!
	mov.w	@r0,r2	! MEM[(const M68kRomWord * {ref-all})_179],
.L726:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r2	! MEM[(const u8 *)_179],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _179, MEM[(const u8 *)_179 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_179], tmp1700
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_179 + 1B], MEM[(const u8 *)_179 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1700, tmp1701
	or	r0,r2		! MEM[(const u8 *)_179 + 1B], opcode
.L156:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:12:     switch(opcode>>12){
	mov	r2,r3	! opcode, tmp1509
	shlr8	r3	!, tmp1509
	shlr2	r3	!, tmp1509
	shlr2	r3	!, tmp1509
	mov	#7,r7	!, tmp1511
	cmp/hi	r7,r3	! tmp1511, tmp1509
	bt	.L588		!
	mova	.L158,r0	!
	mov.b	@(r0,r3),r3	! tmp1509, tmp1513
	extu.b	r3,r3	! tmp1513
	braf	r3
	nop	! tmp1513
.L159:
.L473:
	.align 2
.L472:
	.long	65520
	.align 2
.L158:
	.byte	.L162-.L159
	.byte	.L22-.L159
	.byte	.L22-.L159
	.byte	.L22-.L159
	.byte	.L161-.L159
	.byte	.L160-.L159
	.byte	.L200-.L159
	.byte	.L157-.L159
	.align 1
.L200:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:18:     case 6:return HOT_BRANCH;
	mov	#1,r5	!, kind
.L23:
	mov.l	r13,@(8,r15)	! pc, %sfp
.L772:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:25:            (opcode&0xf1c0u)==0x41c0u)return HOT_CONTROL;
	mov	r14,r13	! target, pc
	mov.l	r4,@(12,r15)	! opcode, %sfp
	bra	.L21	!
	mov	r2,r4	! opcode, opcode
	.align 1
.L160:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:20:     case 5:return (opcode&0xf0f8u)==0x50c8u?HOT_DBCC:HOT_NONE;
	mov.w	.L474,r3	!,
	mov.w	.L475,r7	!,
	and	r2,r3	! opcode, tmp1547
	cmp/eq	r7,r3	! tmp1546, tmp1547
	bf.s	.L588		!
	mov	#6,r5	!, kind
	bra	.L772	!
	mov.l	r13,@(8,r15)	! pc, %sfp
	.align 1
.L161:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:22:         if(opcode==0x4e75u)return HOT_RTS;
	mov.w	.L476,r3	!,
	cmp/eq	r3,r2	! tmp1550, opcode
	bf	.L724		!
	bra	.L207	!
	mov	#3,r5	!, kind
.L724:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:23:         if(opcode==0x4e71u)return HOT_NOP;
	add	#-4,r3	!, tmp1553
	cmp/eq	r3,r2	! tmp1553, opcode
	bf	.L723		!
	bra	.L208	!
	mov	#4,r5	!, kind
.L723:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:24:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L477,r0	!,
	mov	#-128,r3	!, tmp1556
	and	r2,r3	! opcode, tmp1559
	cmp/eq	r0,r3	!, tmp1559
	bt.s	.L23		!
	mov	#5,r5	!, kind
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:24:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L481,r3	!,
	mov.w	.L479,r5	!,
	and	r2,r3	! opcode, tmp1565
	cmp/eq	r5,r3	!, tmp1565
	bf.s	.L588		!
	mov	#5,r5	!, kind
	bra	.L772	!
	mov.l	r13,@(8,r15)	! pc, %sfp
	.align 1
.L22:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:13:     case 1:case 2:case 3:return HOT_MOVE;
	bra	.L23	!
	mov	#7,r5	!, kind
	.align 1
.L162:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:15:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	mov.w	.L480,r5	!,
	mov	#-64,r3	!, tmp1517
	and	r2,r3	! opcode, tmp1520
	cmp/eq	r5,r3	!, tmp1520
	bt	.L591		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:15:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	mov.w	.L481,r7	!,
	mov.w	.L494,r3	!,
	and	r2,r7	! opcode, tmp1526
	cmp/eq	r3,r7	! tmp1525, tmp1526
	bf	.L722		!
.L591:
	bra	.L202	!
	mov	#8,r5	!, kind
.L722:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:16:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	mov.w	.L483,r3	!,
	mov.w	.L484,r7	!,
	and	r2,r3	! opcode, tmp1532
	cmp/eq	r7,r3	! tmp1531, tmp1532
	bf.s	.L588		!
	mov	r2,r0	! opcode, tmp1537
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:16:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	mov.w	.L485,r3	!,
	and	#192,r0	!, tmp1537
	cmp/eq	r3,r0	! tmp1536, tmp1537
	bt.s	.L588		!
	mov	#9,r5	!, kind
	bra	.L772	!
	mov.l	r13,@(8,r15)	! pc, %sfp
	.align 1
.L157:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:19:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	mov.w	.L494,r7	!,
	tst	r7,r2	!, opcode
	bt	.L725		!
.L588:
	bra	.L760	!
	mov.l	r4,@(12,r15)	! opcode, %sfp
.L725:
	bra	.L23	!
	mov	#2,r5	!, kind
	.align 1
.L416:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:33: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov	r5,r0	! sp,
	tst	#1,r0	!,
	bf	.L593		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:33: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.l	.L487,r2	!, _488
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:33: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.w	.L488,r7	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:33: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	add	r5,r2	! sp, _488
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:33: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	cmp/hi	r7,r2	!, _488
	bt	.L593		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:203:             const u16 *word=&board.ram[(sp-0x184000u)>>1];
	mov.w	.L489,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:203:             const u16 *word=&board.ram[(sp-0x184000u)>>1];
	shlr	r2		! _108
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:204:             next=((u32)word[0]<<16)|word[1];
	mov.l	.L490,r7	!, tmp1245
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:203:             const u16 *word=&board.ram[(sp-0x184000u)>>1];
	add	r0,r2	!, tmp1242
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:204:             next=((u32)word[0]<<16)|word[1];
	add	r2,r2	! tmp1243
	add	r7,r2	! tmp1245, tmp1244
	mov.w	@(2,r2),r0	!, tmp1244,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:204:             next=((u32)word[0]<<16)|word[1];
	mov.w	@r2,r2	! MEM[(const u16 *)&board].ram,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:204:             next=((u32)word[0]<<16)|word[1];
	extu.w	r0,r14	!, MEM[(const u16 *)word_365 + 2B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:204:             next=((u32)word[0]<<16)|word[1];
	shll16	r2	!, tmp1254
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:204:             next=((u32)word[0]<<16)|word[1];
	or	r2,r14		! tmp1254, target
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L493,r2	!,
	cmp/hs	r14,r2	! target,
	bf	.L593		!
	mov	r14,r2	! target, tmp1723
	shlr	r2		! tmp1723
	bt	.L593		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:206:             cpu.a_regs[7].l=sp+4u;cost=16;
	add	#4,r5	!, sp
	mov.l	r5,@(60,r12)	! sp, cpu.a_regs[7].l
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:92:         unsigned valid=0;
	mov	#0,r6	!, last_valid
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:206:             cpu.a_regs[7].l=sp+4u;cost=16;
	bra	.L93	!
	mov	#16,r7	!, cost
	.align 1
.L213:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:208:             unsigned condition=(opcode>>8)&15u;
	shlr8	r0	!, tmp1272
	mov	#15,r11	!, _414
	and	r0,r11	! tmp1272, _414
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:209:             unsigned wide=kind==HOT_DBCC || !(opcode&255u);
	mov	r5,r0	! kind,
	cmp/eq	#6,r0	!,
	bt.s	.L594		!
	extu.b	r4,r2	! opcode, opcode
	tst	r2,r2	! opcode
	bf.s	.L721		!
	exts.b	r4,r2	! opcode, displacement
.L594:
	bra	.L124
	nop	!
.L721:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:91:         u32 next=pc+2u,next_fault=fault;
	mov	r14,r3	! target, next
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:209:             unsigned wide=kind==HOT_DBCC || !(opcode&255u);
	mov	#0,r5	!, _1080
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:227:             }else if(condition==1u){
	mov	r11,r0	! _414,
.L770:
	cmp/eq	#1,r0	!,
	bf	.L720		!
	bra	.L419	!
	add	r2,r14	! displacement, target
.L720:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:80:     return truth[condition][cpu.sr&15u];
	mov.w	@(8,r1),r0	!, tmp1651,
	mov	r0,r7	!, cpu.sr
	mov	#15,r0	!,
	and	r0,r7	!, tmp1340
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:80:     return truth[condition][cpu.sr&15u];
	mov	r11,r0	! _414, tmp1341
	mov.l	.L492,r11	!, tmp1335
	shll2	r0	!, tmp1341
	shll2	r0	!, tmp1341
	add	r11,r0	! tmp1335, tmp1342
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:233:             }else if(native_hot_condition(condition)){
	mov.b	@(r0,r7),r7	! truth, tmp1344
	tst	r7,r7	! tmp1344
	bf	.L719		!
	bra	.L131	!
	tst	r5,r5	! _1080
.L719:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:234:                 next=pc+2u+(u32)displacement;
	add	r2,r14	! displacement, target
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r14,r2	! target, tmp1719
	shlr	r2		! tmp1719
	bt	.L593		!
	mov.l	.L493,r3	!, tmp1780
	cmp/hs	r14,r3	! tmp1781, tmp1780
	bt	.L604		!
.L593:
	bra	.L755	!
	mov	r10,r11	! retired, retired
.L604:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:236:                 cost=10;
	mov	#10,r7	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:92:         unsigned valid=0;
	bra	.L93	!
	mov	#0,r6	!, last_valid
	.align 1
.L403:
	mov.w	.L494,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:109:                     size=mode==0u?4u:1u;
	bt.s	.L718		!
	and	r4,r3	! opcode, _975
	bra	.L35	!
	tst	r3,r3	! _975
.L718:
	mov	#4,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:110:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	tst	r3,r3	! _975
	bf.s	.L717		!
	mov.l	r0,@(24,r15)	!, %sfp
	bra	.L36
	nop	!
.L717:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:110:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov	r4,r0	! opcode, tmp848
	shlr8	r0	!, tmp848
	shlr	r0		! tmp848
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:110:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	and	#7,r0	!, tmp852
	shll2	r0	!, tmp852
	mov.l	@(r0,r12),r0	! cpu.d_regs[_18].l,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:110:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov	#6,r7	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:110:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov.l	r0,@(36,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:124:             if(mode==0u)value=cpu.d_regs[reg].l;
	mov	r2,r0	! reg, tmp855
	mov.l	@(20,r15),r2	! %sfp,
	shll2	r0	!, tmp855
	mov.l	@(r0,r12),r3	! cpu.d_regs[reg_286].l, high
	mov	#0,r0	!,
	mov.l	r0,@(48,r15)	!, %sfp
	mov.l	r2,@(40,r15)	!, %sfp
.L37:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:156:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov	#-1,r2	!, _1226
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:157:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.l	.L495,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:125:             else if(mode==1u)value=cpu.a_regs[reg].l;
	mov.l	r3,@(32,r15)	! high, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:157:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	bra	.L77	!
	mov.l	r0,@(44,r15)	!, %sfp
	.align 1
.L474:
	.short	-3848
.L475:
	.short	20680
.L476:
	.short	20085
.L477:
	.short	20096
.L481:
	.short	-3648
.L479:
	.short	16832
.L480:
	.short	2048
.L494:
	.short	256
.L483:
	.short	-256
.L484:
	.short	3072
.L485:
	.short	192
.L488:
	.short	16380
.L489:
	.short	16400
.L496:
	.align 2
.L487:
	.long	-1589248
.L490:
	.long	_board
.L493:
	.long	786430
.L492:
	.long	_truth.6653
.L495:
	.long	-2147483648
	.align 1
.L47:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:125:             else if(mode==1u)value=cpu.a_regs[reg].l;
	cmp/eq	#1,r0	!,
	bt	.L716		!
	bra	.L186	!
	mov	#0,r3	!,
.L716:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:125:             else if(mode==1u)value=cpu.a_regs[reg].l;
	shll2	r2	!, tmp1759
	add	r12,r2	! tmp1649, tmp1760
	mov.l	@(32,r2),r3	! cpu.a_regs[reg_286].l, high
	mov	#0,r2	!,
	mov.l	r2,@(36,r15)	!, %sfp
	mov	#4,r7	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:156:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#2,r0	!,
.L758:
	bf.s	.L715		!
	mov	#0,r0	!,
	bra	.L87	!
	extu.w	r3,r2	! high,
.L715:
	mov.l	@(20,r15),r2	! %sfp,
	mov.l	r0,@(48,r15)	!, %sfp
	bra	.L37	!
	mov.l	r2,@(40,r15)	!, %sfp
	.align 1
.L182:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:116:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:117:                     unsigned bytes=size==4u?4u:2u;
	bra	.L41	!
	mov	#2,r7	!, _240
	.align 1
.L119:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	bra	.L761	!
	mov.w	r0,@(8,r1)	! prephitmp_164,, tmp1651
	.align 1
.L411:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:160:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	mov	r4,r0	! opcode, tmp1068
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:160:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	shlr2	r3	!, tmp1065
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:160:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	shlr8	r0	!, tmp1068
	shlr	r0		! tmp1068
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:160:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	shlr2	r3	!, tmp1065
	shlr2	r3	!, tmp1065
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:160:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	and	#7,r0	!, tmp1068
	mov.l	r0,@(36,r15)	! tmp1068, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:161:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov	r3,r0	! tmp1065,
	mov	#7,r5	!, _433
	tst	#7,r0	!,
	bt.s	.L714		!
	and	r3,r5	! tmp1065, _433
	bra	.L89	!
	mov	r5,r0	! _433,
.L714:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:161:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov.l	@(36,r15),r0	! %sfp, tmp1072
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:161:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	not	r2,r2	! _1226, tmp1077
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:161:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	shll2	r0	!, tmp1072
	add	r12,r0	! tmp1649, tmp1073
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:161:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov.l	@r0,r3	! cpu.d_regs[dreg_335].l, cpu.d_regs[dreg_335].l
	and	r3,r2	! cpu.d_regs[dreg_335].l, tmp1078
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:161:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov.l	@(32,r15),r3	! %sfp,
	or	r3,r2		!, tmp1080
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:161:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov.l	r2,@r0	! tmp1080, cpu.d_regs[dreg_335].l
.L90:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:180:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	mov.l	.L497,r2	!, tmp1187
	mov.w	@(8,r1),r0	!, tmp1651, cpu.sr
	and	r2,r0	! tmp1187, prephitmp_893
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:180:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	mov.l	@(32,r15),r2	! %sfp,
	tst	r2,r2	!
	bf	.L713		!
	bra	.L110	!
	or	#4,r0		!, prephitmp_893
.L713:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:180:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	mov.l	@(44,r15),r3	! %sfp,
	tst	r2,r3	!,
	bt	.L603		!
	or	#8,r0		!, prephitmp_893
.L603:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:194:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	bra	.L762	!
	mov.l	@(40,r15),r5	! %sfp,
	.align 1
.L26:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:103:                 if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
	bt.s	.L780		!
	mov.l	@(32,r15),r0	! %sfp, tmp1770
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:103:                 if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
	cmp/eq	#7,r0	!,
	bf.s	.L605		!
	mov	r4,r3	! opcode, tmp819
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:104:                     !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
	shlr8	r3	!, tmp819
	shlr	r3		! tmp819
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:104:                     !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
	mov	r3,r0	! tmp822,
	and	#7,r0	!,
	cmp/eq	#1,r0	!,
	bf.s	.L605		!
	mov.l	@(32,r15),r0	! %sfp, tmp1770
.L780:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:105:                    (size==1u && (dmode==1u || mode==1u)))break;
	cmp/eq	#1,r0	!, tmp1770
	bt.s	.L605		!
	mov	r11,r0	! _154, tmp1771
	cmp/eq	#1,r0	!, tmp1771
	bt.s	.L605		!
	mov	#0,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:99:                 size=top==1u?1u:top==3u?2u:4u;
	mov	#1,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:96:             u32 source=0,value;
	mov.l	r3,@(36,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:93:         int cost=4;
	mov	#4,r7	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:99:                 size=top==1u?1u:top==3u?2u:4u;
	mov.l	r0,@(24,r15)	!, %sfp
.L612:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:124:             if(mode==0u)value=cpu.d_regs[reg].l;
	bra	.L763	!
	tst	r11,r11	! _154
	.align 1
.L124:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L504,r2	!,
	cmp/hs	r13,r2	! pc,
	bf	.L605		!
	mov	r13,r2	! pc, tmp1698
	shlr	r2		! tmp1698
	bt.s	.L605		!
	mov.l	@(28,r15),r3	! %sfp, _121
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:213:                 displacement=(s16)m68k_rom_word(program+pc+2u);next=pc+4u;
	add	r14,r3	! target, _121
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	mov	r3,r0	! _121,
	tst	#1,r0	!,
	bf	.L712		!
	bra	.L420	!
	mov.w	@r3,r2	! MEM[(const M68kRomWord * {ref-all})_121], prephitmp_166
.L712:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r3,r2	! MEM[(const u8 *)_121],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r3),r0	!, _121,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_121], tmp1721
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r3	! MEM[(const u8 *)_121 + 1B], MEM[(const u8 *)_121 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1721, tmp1722
	or	r3,r2		! MEM[(const u8 *)_121 + 1B], tmp1286
	exts.w	r2,r2	! tmp1286, prephitmp_166
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:215:             if(kind==HOT_DBCC){
	mov	r5,r0	! kind,
.L771:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:213:                 displacement=(s16)m68k_rom_word(program+pc+2u);next=pc+4u;
	mov	r13,r3	! pc, next
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:215:             if(kind==HOT_DBCC){
	cmp/eq	#6,r0	!,
	bt.s	.L711		!
	add	#4,r3	!, next
	bra	.L128	!
	mov	#1,r5	!, _1080
.L711:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:80:     return truth[condition][cpu.sr&15u];
	mov.w	@(8,r1),r0	!, tmp1651,
	mov	#15,r7	!,
	mov	r0,r5	!, cpu.sr
	and	r7,r5	!, tmp1293
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:80:     return truth[condition][cpu.sr&15u];
	mov	r11,r0	! _414, tmp1294
	mov.l	.L499,r7	!, tmp1288
	shll2	r0	!, tmp1294
	shll2	r0	!, tmp1294
	add	r7,r0	! tmp1288, tmp1295
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:216:                 if(native_hot_condition(condition))cost=12;
	mov.b	@(r0,r5),r7	! truth, tmp1297
	tst	r7,r7	! tmp1297
	bt	.L710		!
	bra	.L191	!
	mov	r3,r14	! next, target
.L710:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:219:                     u16 count=(u16)(cpu.d_regs[reg].w-1u);
	mov	r4,r0	! opcode,
	and	#7,r0	!,
	shll2	r0	!,
	mov	r12,r7	! tmp1649, tmp1302
	add	r0,r7	! tmp1650, tmp1302
	mov	r0,r11	!, tmp1650
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:219:                     u16 count=(u16)(cpu.d_regs[reg].w-1u);
	mov.w	@(2,r7),r0	!, tmp1302,
	mov	r0,r7	!, cpu.d_regs[reg_377].D.1500.w
	add	#-1,r7	!, tmp1305
	extu.w	r7,r5	! tmp1305, count
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:220:                     if(count!=0xffffu){
	mov.l	.L511,r7	!,
	cmp/eq	r7,r5	!, count
	bf	.L709		!
	bra	.L192	!
	mov	#14,r7	!, cost
.L709:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:221:                         next=pc+2u+(u32)displacement;
	mov	r2,r3	! prephitmp_166, next
	add	r14,r3	! target, next
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r3,r2	! next, tmp1720
	shlr	r2		! tmp1720
	bt	.L605		!
	mov.l	.L502,r0	!,
	cmp/hs	r3,r0	! next,
	bf	.L605		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:223:                         cost=10;
	mov	#10,r7	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:225:                     cpu.d_regs[reg].w=count;
	add	r12,r11	! tmp1649, tmp1318
.L773:
	mov	r5,r0	!,
	mov.w	r0,@(2,r11)	!,, tmp1318
	mov	r3,r14	! next, target
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:92:         unsigned valid=0;
	bra	.L93	!
	mov	#0,r6	!, last_valid
	.align 1
.L35:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:110:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	bt	.L708		!
	bra	.L178	!
	mov	r4,r0	! opcode, tmp1637
.L708:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:109:                     size=mode==0u?4u:1u;
	mov	#1,r0	!,
	mov.l	r0,@(24,r15)	!, %sfp
.L36:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L502,r3	!,
	cmp/hs	r14,r3	! target,
	bf.s	.L605		!
	mov	r14,r3	! target, tmp1767
	shlr	r3		! tmp1767
	bf	.L615		!
.L605:
	bra	.L755	!
	mov	r10,r11	! retired, retired
.L615:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:113:                         source=m68k_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov.l	@(28,r15),r0	! %sfp, _20
	add	r14,r0	! target, _20
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _20
	bf	.L707		!
	bra	.L421	!
	mov.w	@r0,r3	! MEM[(const M68kRomWord * {ref-all})_20],
.L707:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r3	! MEM[(const u8 *)_20],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _20, MEM[(const u8 *)_20 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r3,r3	! MEM[(const u8 *)_20], tmp1765
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r7	! MEM[(const u8 *)_20 + 1B], MEM[(const u8 *)_20 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r3,r3	! tmp1765, tmp1766
	or	r7,r3		! MEM[(const u8 *)_20 + 1B], _399
.L39:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:113:                         source=m68k_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	extu.b	r3,r3	! _399,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:113:                         source=m68k_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov	r13,r14	! pc, target
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:113:                         source=m68k_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov.l	r3,@(36,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:113:                         source=m68k_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	tst	r11,r11	! _154
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:113:                         source=m68k_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	add	#4,r14	!, target
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:113:                         source=m68k_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	bf.s	.L612		!
	mov	#8,r7	!, cost
	bra	.L40	!
	mov	#10,r7	!, cost
	.align 1
.L412:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:188:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov	#-5,r0	!, tmp1198
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:188:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	tst	r11,r11	! _154
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:188:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	and	r0,r6	! tmp1198, _89
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:188:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	bt.s	.L113		!
	mov	#31,r3	!, _253
	mov	#7,r3	!, _253
.L113:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:188:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov.l	@(36,r15),r2	! %sfp,
	and	r2,r3	!, tmp1200
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:188:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov.l	.L503,r2	!, tmp1199
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:188:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	shll2	r3	!, tmp1201
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:188:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov	r3,r0	! tmp1201,
	mov.l	@(r0,r2),r2	! bits, tmp1204
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:188:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov.l	@(32,r15),r3	! %sfp,
	tst	r2,r3	! tmp1204,
	bf	.L114		!
	mov	#4,r5	!,
	or	r5,r6		!, _89
.L114:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:188:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov.l	@(40,r15),r2	! %sfp,
	mov	r6,r0	!,
	mov.w	r0,@(8,r1)	!,, tmp1651
	mov.l	@(48,r15),r6	! %sfp, last_valid
	bra	.L93	!
	mov.l	r2,@(20,r15)	!, %sfp
	.align 1
.L51:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:135:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	cmp/eq	#2,r0	!,
	bf.s	.L706		!
	mov	#1,r0	!,
	bra	.L422	!
	shll2	r2	!, tmp1753
.L706:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:136:                 else if(mode==5u || mode==6u){
	mov	r11,r3	! _154,
	add	#-5,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:136:                 else if(mode==5u || mode==6u){
	cmp/hi	r0,r3	!,
	bt	.L705		!
	bra	.L423	!
	mov	r14,r3	! target, tmp1752
.L705:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:147:                 }else if(mode==7u && reg==1u){
	mov	r2,r0	! reg, tmp1774
	cmp/eq	#1,r0	!, tmp1774
	bf	.L616		!
	mov.l	@(40,r15),r2	! %sfp,
	tst	r2,r2	!
	bt	.L616		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r14,r2	! target, tmp1745
	shlr	r2		! tmp1745
	bt	.L616		!
	mov.l	.L504,r3	!,
	cmp/hs	r14,r3	! target,
	bf.s	.L616		!
	mov.l	@(28,r15),r0	! %sfp, _54
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:149:                     address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	add	r14,r0	! target, _54
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _54
	bf	.L704		!
	bra	.L424	!
	mov.w	@r0,r2	! MEM[(const M68kRomWord * {ref-all})_54],
.L704:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r2	! MEM[(const u8 *)_54],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _54, MEM[(const u8 *)_54 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_54], tmp1743
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_54 + 1B], MEM[(const u8 *)_54 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1743, tmp1744
	or	r0,r2		! MEM[(const u8 *)_54 + 1B], _456
.L68:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:149:                     address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	mov	r2,r3	! _456, _56
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:149:                     address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	mov.l	@(28,r15),r2	! %sfp,
	mov	r14,r0	! target, tmp1006
	add	#2,r0	!, tmp1006
	add	r2,r0	!, _58
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _58
	bf.s	.L703		!
	shll16	r3	!, _56
	bra	.L425	!
	mov.w	@r0,r2	! MEM[(const M68kRomWord * {ref-all})_58],
.L703:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r2	! MEM[(const u8 *)_58],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _58, MEM[(const u8 *)_58 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_58], tmp1741
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_58 + 1B], MEM[(const u8 *)_58 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1741, tmp1742
	or	r0,r2		! MEM[(const u8 *)_58 + 1B], _451
.L70:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:149:                     address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	or	r3,r2		! _56, _451
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:150:                     next+=4u;next_fault+=4u;cost+=12;
	add	#4,r14	!, target
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:149:                     address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	mov.l	r2,@(32,r15)	! _451, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:150:                     next+=4u;next_fault+=4u;cost+=12;
	add	#12,r7	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:150:                     next+=4u;next_fault+=4u;cost+=12;
	mov.l	r14,@(44,r15)	! target, %sfp
	.align 2
.L59:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:152:                 if(size==4u)cost+=4;
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	bf.s	.L702		!
	cmp/eq	#1,r0	!,
	bra	.L426	!
	add	#4,r7	!, cost
.L702:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:36:     return (size==1u || !(address&1u)) &&
	bt	.L701		!
	bra	.L764	!
	mov.l	@(32,r15),r0	! %sfp,
.L701:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L505,r2	!, tmp1635
	mov.l	@(32,r15),r0	! %sfp,
	cmp/hi	r2,r0	! tmp1635,
	bt	.L646		!
	bra	.L765	!
	mov.l	@(28,r15),r2	! %sfp,
.L646:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L506,r3	!, _849
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.w	.L507,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	add	r0,r3	!, _849
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	cmp/hi	r2,r3	! tmp1647, _849
	bf	.L75		!
.L616:
	bra	.L755	!
	mov	r10,r11	! retired, retired
.L75:
	mov.w	.L508,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:46:     const u16 *word=&board.ram[(address-0x184000u)>>1];
	shlr	r3		! _711
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:47:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	mov.l	@(24,r15),r0	! %sfp,
	add	r3,r2	! _711, tmp1047
	mov.l	.L509,r3	!, tmp1046
	add	r2,r2	! tmp1048
	cmp/eq	#1,r0	!,
	add	r3,r2	! tmp1046, tmp1049
	mov.w	@r2,r3	! MEM[(const u16 *)&board].ram,
	bf.s	.L785		!
	extu.w	r3,r3	! tmp1050, pretmp_1054
	bra	.L427	!
	mov.l	@(32,r15),r0	! %sfp,
.L785:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:48:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	cmp/eq	#2,r0	!,
	bf	.L649		!
	bra	.L766	!
	mov	#1,r0	!,
.L649:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:48:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	mov.w	@(2,r2),r0	!, tmp1049,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:48:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	shll16	r3	!, tmp1061
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:48:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	extu.w	r0,r2	!, MEM[(const u16 *)word_712 + 2B]
.L399:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:99:                 size=top==1u?1u:top==3u?2u:4u;
	mov	#1,r0	!,
	mov.l	r14,@(40,r15)	! target, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:48:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	or	r2,r3		! MEM[(const u16 *)word_712 + 2B], high
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:99:                 size=top==1u?1u:top==3u?2u:4u;
	mov.l	@(44,r15),r14	! %sfp, target
	bra	.L37	!
	mov.l	r0,@(48,r15)	!, %sfp
	.align 1
.L116:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:194:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	bra	.L767	!
	mov.l	@(8,r15),r3	! %sfp,
	.align 1
.L87:
	mov.l	r2,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:156:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov	#0,r0	!,
	mov.l	@(20,r15),r2	! %sfp,
	mov.l	r0,@(48,r15)	!, %sfp
	mov.l	r2,@(40,r15)	!, %sfp
.L175:
	mov	#2,r0	!,
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:157:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.l	.L510,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:156:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	.L511,r2	!, _1226
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:157:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	bra	.L77	!
	mov.l	r0,@(44,r15)	!, %sfp
	.align 1
.L418:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L156	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_179], opcode
	.align 1
.L27:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:99:                 size=top==1u?1u:top==3u?2u:4u;
	bra	.L28	!
	mov.l	r0,@(24,r15)	!, %sfp
	.align 1
.L507:
	.short	16383
.L508:
	.short	16400
.L512:
	.align 2
.L497:
	.long	65520
.L504:
	.long	786428
.L499:
	.long	_truth.6653
.L511:
	.long	65535
.L502:
	.long	786430
.L503:
	.long	_bits.6689
.L505:
	.long	786431
.L506:
	.long	-1589248
.L509:
	.long	_board
.L510:
	.long	32768
	.align 1
.L417:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:239:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u;
	shlr2	r0	!, tmp1356
	shlr	r0		! tmp1356
	mov	#7,r2	!, _278
	and	r0,r2	! tmp1356, _278
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:243:             if(mode==2u){address=cpu.a_regs[reg].l;index=0;}
	mov	r2,r0	! _278,
	mov	#7,r11	!, _283
	cmp/eq	#2,r0	!,
	bf.s	.L697		!
	and	r4,r11	! opcode, _283
	bra	.L428	!
	mov	r11,r3	! _283, tmp1717
.L697:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:245:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	mov	r2,r7	! _278, tmp1365
	add	#-5,r7	!, tmp1365
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:245:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	mov	#2,r3	!, tmp1223
	cmp/hi	r3,r7	! tmp1223, tmp1365
	bt	.L626		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:245:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	cmp/eq	#7,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:245:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	mov	#3,r7	!, tmp1239
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:245:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	movt	r3		! _137
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:245:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	cmp/hi	r7,r11	! tmp1239, _283
	bf.s	.L214		!
	tst	r3,r3	! _137
	bf	.L626		!
.L214:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:246:                 unsigned bytes=mode==7u && reg==1u?6u:4u;
	mov	r11,r0	! _283,
	cmp/eq	#1,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:246:                 unsigned bytes=mode==7u && reg==1u?6u:4u;
	movt	r7		! tmp1716
	mov	r3,r0	! _137,
	and	r7,r0	! tmp1716,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:246:                 unsigned bytes=mode==7u && reg==1u?6u:4u;
	tst	r7,r3	! tmp1716, _137
	mov	#6,r7	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:246:                 unsigned bytes=mode==7u && reg==1u?6u:4u;
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:246:                 unsigned bytes=mode==7u && reg==1u?6u:4u;
	bf.s	.L137		!
	mov.l	r7,@(40,r15)	!, %sfp
	mov	#4,r0	!,
	mov.l	r0,@(40,r15)	!, %sfp
.L137:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r13,r0	! pc,
	tst	#1,r0	!,
	bf	.L626		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L513,r0	!, tmp1377
	mov.l	@(40,r15),r7	! %sfp,
	sub	r7,r0	!, tmp1377
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	cmp/hi	r0,r13	! tmp1377, pc
	bt.s	.L626		!
	mov.l	@(28,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:248:                 u16 ext=m68k_rom_word(program+pc+2u);
	add	r14,r0	! target,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!,
	bf.s	.L696		!
	mov.l	r0,@(36,r15)	!, %sfp
	bra	.L429	!
	mov.w	@r0,r0	! MEM[(const M68kRomWord * {ref-all})_143],
.L696:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.l	@(36,r15),r7	! %sfp,
	mov.b	@r7,r0	! MEM[(const u8 *)_143],
	mov	#32,r7	!,
	add	r15,r7	!,
	mov.b	r0,@r7	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.l	@(36,r15),r7	! %sfp,
	mov.b	@(1,r7),r0	!,, MEM[(const u8 *)_143 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov	#32,r7	!,
	add	r15,r7	!,
	mov.b	@r7,r7	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_143 + 1B], MEM[(const u8 *)_143 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r7,r7	!,
	mov.l	r7,@(32,r15)	!, %sfp
	swap.b	r7,r7	!,
	or	r0,r7		! MEM[(const u8 *)_143 + 1B],
	mov.l	r7,@(36,r15)	!, %sfp
.L139:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:249:                 next=pc+bytes;
	mov.l	@(40,r15),r0	! %sfp,
	add	r13,r0	! pc,
	mov.l	r0,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:250:                 if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	mov	r2,r0	! _278,
	cmp/eq	#5,r0	!,
	bf.s	.L695		!
	tst	r11,r11	! _283
	bra	.L430	!
	mov.l	@(36,r15),r5	! %sfp,
.L695:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:251:                 else if(mode==7u && reg==0u){address=(u32)(s32)(s16)ext;index=3;}
	bf.s	.L629		!
	tst	r3,r3	! _137
	bf	.L694		!
.L629:
	bra	.L141	!
	mov.l	@(24,r15),r0	! %sfp,
.L694:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:251:                 else if(mode==7u && reg==0u){address=(u32)(s32)(s16)ext;index=3;}
	mov.l	@(36,r15),r7	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:251:                 else if(mode==7u && reg==0u){address=(u32)(s32)(s16)ext;index=3;}
	mov	#3,r5	!, kind
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:251:                 else if(mode==7u && reg==0u){address=(u32)(s32)(s16)ext;index=3;}
	exts.w	r7,r7	!,
	mov.l	r7,@(40,r15)	!, %sfp
	.align 2
.L135:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:265:             if(!lea){
	mov.w	.L514,r0	!,
	mov.w	.L515,r3	!,
	and	r4,r0	! opcode, tmp1432
	extu.w	r0,r0	! tmp1432, tmp1436
	cmp/eq	r3,r0	!, tmp1436
	bf	.L693		!
	bra	.L150	!
	mov	r4,r0	! opcode, tmp1626
.L693:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L516,r7	!,
	mov.l	@(40,r15),r3	! %sfp,
	cmp/hs	r3,r7	!,
	bf.s	.L626		!
	mov	r3,r0	!, tmp1705
	shlr	r0		! tmp1705
	bf	.L635		!
.L626:
	bra	.L755	!
	mov	r10,r11	! retired, retired
.L635:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:267:                 if(call){
	mov.l	.L517,r0	!, tmp1447
	mov.w	.L518,r7	!,
	and	r4,r0	! opcode, tmp1451
	cmp/eq	r7,r0	!, tmp1451
	bf	.L692		!
	bra	.L431	!
	mov.l	@(60,r12),r0	! cpu.a_regs[7].l,
.L692:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:278:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.l	.L519,r7	!, tmp1644
	mov	r5,r0	! kind,
	mov.b	@(r0,r7),r7	! jump_cost,
	extu.b	r7,r7	! tmp1645, cost
.L174:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:279:             next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	mov	r2,r0	! _278,
	cmp/eq	#7,r0	!,
	bf	.L152		!
	bra	.L432	!
	tst	r11,r11	! _283
.L152:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:279:             next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	mov.l	r14,@(20,r15)	! target, %sfp
.L774:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:280:             valid=1;
	mov	#1,r6	!, last_valid
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:279:             next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	mov.l	@(40,r15),r14	! %sfp, target
.L642:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:284:         pc=next;remaining-=cost;++retired;
	bra	.L768	!
	sub	r7,r8	! cost, remaining
	.align 1
.L89:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:162:                 else if(dmode==1u)cpu.a_regs[dreg].l=size==2u?(u32)(s32)(s16)value:value;
	cmp/eq	#1,r0	!,
	bf.s	.L690		!
	cmp/eq	#7,r0	!,
	bra	.L433	!
	mov.l	@(24,r15),r0	! %sfp,
.L690:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:165:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	bf	.L634		!
	mov	#1,r2	!, tmp1776
	cmp/hs	r11,r2	! tmp1777, tmp1776
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:165:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	mov	r14,r2	! target,
	add	#4,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:165:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	bt.s	.L98		!
	mov.l	r2,@(40,r15)	!, %sfp
.L634:
	bra	.L212	!
	mov	r14,r3	! target,
.L98:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L520,r0	!,
	cmp/hs	r14,r0	! target,
	bf	.L636		!
	mov	r14,r2	! target, tmp1728
	shlr	r2		! tmp1728
	bt.s	.L636		!
	mov.l	@(28,r15),r0	! %sfp, _77
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:173:                         address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	add	r14,r0	! target, _77
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _77
	bf	.L688		!
	bra	.L434	!
	mov.w	@r0,r2	! MEM[(const M68kRomWord * {ref-all})_77],
.L688:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r2	! MEM[(const u8 *)_77],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _77, MEM[(const u8 *)_77 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_77], tmp1726
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_77 + 1B], MEM[(const u8 *)_77 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1726, tmp1727
	or	r0,r2		! MEM[(const u8 *)_77 + 1B], _477
.L102:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:173:                         address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	mov	r2,r3	! _477, _79
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:173:                         address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	mov.l	@(28,r15),r2	! %sfp,
	mov	r14,r0	! target, tmp1139
	add	#2,r0	!, tmp1139
	add	r2,r0	!, _81
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _81
	bf.s	.L687		!
	shll16	r3	!, _79
	bra	.L435	!
	mov.w	@r0,r2	! MEM[(const M68kRomWord * {ref-all})_81],
.L687:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r2	! MEM[(const u8 *)_81],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _81, MEM[(const u8 *)_81 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_81], tmp1724
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_81 + 1B], MEM[(const u8 *)_81 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1724, tmp1725
	or	r0,r2		! MEM[(const u8 *)_81 + 1B], _472
.L104:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:173:                         address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	or	r3,r2		! _79, _472
	mov.l	r2,@(36,r15)	! _472, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:174:                         next+=4u;cost+=12;
	add	#4,r14	!, target
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:174:                         next+=4u;cost+=12;
	add	#12,r7	!, cost
.L97:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:176:                     if(size==4u)cost+=4;
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	bf.s	.L686		!
	cmp/eq	#1,r0	!,
	bra	.L436	!
	add	#4,r7	!, cost
.L686:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:36:     return (size==1u || !(address&1u)) &&
	bt	.L685		!
	bra	.L769	!
	mov.l	@(36,r15),r0	! %sfp,
.L685:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	@(36,r15),r0	! %sfp,
	mov.l	.L521,r2	!, _1120
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.w	.L522,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	add	r0,r2	!, _1120
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	cmp/hi	r3,r2	! tmp1612, _1120
	bf	.L643		!
.L636:
	bra	.L755	!
	mov	r10,r11	! retired, retired
.L643:
	mov.w	.L523,r6	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:222:     u16 *word=&board.ram[(address-0x184000u)>>1];
	shlr	r2		! _1118
	mov.l	@(32,r15),r0	! %sfp,
	add	r6,r2	!, tmp1607
	mov.l	.L524,r6	!, tmp1609
	add	r2,r2	! tmp1608
	extu.w	r0,r11	!, _890
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	mov.l	@(36,r15),r0	! %sfp,
	add	r2,r6	! tmp1608, tmp1609
	mov.w	@r6,r2	! MEM[(u16 *)&board].ram,
	tst	#1,r0	!,
	bf.s	.L684		!
	extu.w	r2,r3	! tmp1610, pretmp_891
	bra	.L437	!
	extu.b	r3,r2	! pretmp_891, pretmp_891
.L684:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	mov.w	.L525,r2	!,
	and	r3,r2	! pretmp_891, tmp1156
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	extu.b	r11,r3	! _890, _890
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	or	r3,r2		! _890, tmp1161
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	mov.w	r2,@r6	! tmp1161, MEM[(u16 *)&board].ram
.L109:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:180:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	mov	r5,r0	! _433,
	mov.l	@(40,r15),r2	! %sfp,
	cmp/eq	#1,r0	!,
	mov	#1,r6	!, last_valid
	bt.s	.L642		!
	mov.l	r2,@(20,r15)	!, %sfp
	mov	#1,r0	!,
	bra	.L90	!
	mov.l	r0,@(48,r15)	!, %sfp
	.align 1
.L404:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:116:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:117:                     unsigned bytes=size==4u?4u:2u;
	bra	.L41	!
	mov	#2,r7	!, _240
	.align 1
.L178:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:110:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	shlr8	r0	!, tmp1637
	shlr	r0		! tmp1637
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:110:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	and	#7,r0	!, tmp1641
	shll2	r0	!, tmp1641
	mov.l	@(r0,r12),r0	! cpu.d_regs[_1168].l,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:110:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov	#4,r7	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:110:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov.l	r0,@(36,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:109:                     size=mode==0u?4u:1u;
	mov	#1,r0	!,
	bra	.L32	!
	mov.l	r0,@(24,r15)	!, %sfp
	.align 1
.L405:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L43	!
	extu.w	r3,r3	! MEM[(const M68kRomWord * {ref-all})_23], _373
	.align 1
.L110:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:194:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	bra	.L762	!
	mov.l	@(40,r15),r5	! %sfp,
	.align 1
.L514:
	.short	-3648
.L515:
	.short	16832
.L518:
	.short	20096
.L522:
	.short	16383
.L523:
	.short	16400
.L525:
	.short	-256
.L526:
	.align 2
.L513:
	.long	786432
.L516:
	.long	786430
.L517:
	.long	65472
.L519:
	.long	_jump_cost.6714
.L520:
	.long	786428
.L521:
	.long	-1589248
.L524:
	.long	_board
	.align 1
.L422:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:135:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	add	r12,r2	! tmp1649, tmp1754
	mov.l	@(32,r2),r2	! cpu.a_regs[reg_286].l,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:135:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	add	#4,r7	!, cost
	mov.l	r14,@(44,r15)	! target, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:135:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	bra	.L59	!
	mov.l	r2,@(32,r15)	!, %sfp
	.align 1
.L187:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:127:                 unsigned bytes=size==4u?4u:2u;
	bra	.L52	!
	mov.l	r3,@(32,r15)	!, %sfp
	.align 1
.L426:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:36:     return (size==1u || !(address&1u)) &&
	mov.l	@(32,r15),r0	! %sfp,
.L764:
	tst	#1,r0	!,
	bf.s	.L644		!
	mov.l	@(24,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L527,r2	!, tmp1019
	sub	r0,r2	!, tmp1019
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	@(32,r15),r0	! %sfp,
	cmp/hi	r2,r0	! tmp1019,
	bf.s	.L781		!
	mov.l	@(28,r15),r3	! %sfp, _987
	bra	.L438
	nop	!
.L775:
	mov.l	@(28,r15),r3	! %sfp, _987
.L781:
	add	r0,r3	!, _987
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:42:         if(size==1u)return program[address];
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#1,r0	!,
	bf	.L700		!
	bra	.L176	!
	mov.l	@(32,r15),r0	! %sfp,
.L700:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	mov	r3,r0	! _987,
	tst	#1,r0	!,
	bf	.L682		!
	bra	.L439	!
	mov.w	@r3,r2	! MEM[(const M68kRomWord * {ref-all})_987],
.L682:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r3,r2	! MEM[(const u8 *)_987],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r3),r0	!, _987, MEM[(const u8 *)_987 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_987], tmp1739
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_987 + 1B], MEM[(const u8 *)_987 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1739, tmp1740
	or	r0,r2		! MEM[(const u8 *)_987 + 1B], _698
.L79:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:44:         return size==2u?high:(high<<16)|m68k_rom_word(program+address+2u);
	mov.l	@(24,r15),r0	! %sfp,
	cmp/eq	#2,r0	!,
	bf.s	.L698		!
	mov	r2,r3	! _698, high
	bra	.L80	!
	mov	#1,r0	!,
.L698:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:44:         return size==2u?high:(high<<16)|m68k_rom_word(program+address+2u);
	mov.l	@(32,r15),r2	! %sfp, tmp1036
	mov.l	@(28,r15),r0	! %sfp, _702
	add	#2,r2	!, tmp1036
	add	r2,r0	! tmp1036, _702
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _702
	bf.s	.L681		!
	shll16	r3	!, _700
	bra	.L440	!
	mov.w	@r0,r2	! MEM[(const M68kRomWord * {ref-all})_702],
.L681:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r2	! MEM[(const u8 *)_702],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _702, MEM[(const u8 *)_702 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_702], tmp1737
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_702 + 1B], MEM[(const u8 *)_702 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1737, tmp1738
	bra	.L399	!
	or	r0,r2		! MEM[(const u8 *)_702 + 1B], _707
	.align 1
.L419:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L533,r2	!,
	cmp/hi	r2,r14	!, target
	bt.s	.L644		!
	mov	r14,r0	! target, tmp1323
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:228:                 u32 target=pc+2u+(u32)displacement,sp=cpu.a_regs[7].l-4u;
	mov.l	@(60,r12),r2	! cpu.a_regs[7].l, _128
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:228:                 u32 target=pc+2u+(u32)displacement,sp=cpu.a_regs[7].l-4u;
	mov	r2,r7	! _128, sp
	add	#-4,r7	!, sp
	or	r7,r0		! sp, tmp1323
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:33: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	tst	#1,r0	!, tmp1323
	bf	.L644		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:33: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.l	.L529,r5	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:33: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.w	.L530,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:33: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	add	r5,r2	!, _503
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:33: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	cmp/hi	r0,r2	!, _503
	bt.s	.L644		!
	mov	r3,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:231:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	.L537,r5	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:230:                 u16 *word=&board.ram[(sp-0x184000u)>>1];
	shlr	r2		! _129
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:231:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	r7,@(60,r12)	! sp, cpu.a_regs[7].l
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:231:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	add	r5,r2	!, tmp1327
	mov.l	.L538,r7	!, tmp1326
	add	r2,r2	! tmp1328
	add	r7,r2	! tmp1326, tmp1329
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:231:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov	r3,r7	! next, tmp1330
	shlr16	r7	!, tmp1330
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:231:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	r7,@r2	! tmp1330, MEM[(u16 *)&board].ram
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:92:         unsigned valid=0;
	mov	#0,r6	!, last_valid
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:231:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	r0,@(2,r2)	!,, tmp1329
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:232:                 next=target;cost=18;
	bra	.L93	!
	mov	#18,r7	!, cost
	.align 1
.L131:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:237:             }else cost=wide?12:8;
	bt.s	.L680		!
	mov	r3,r14	! next, target
	bra	.L194	!
	mov	#12,r7	!, cost
.L680:
	mov	#8,r7	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:92:         unsigned valid=0;
	bra	.L93	!
	mov	#0,r6	!, last_valid
	.align 1
.L212:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:165:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	add	#2,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:166:                     if(dmode==2u){address=cpu.a_regs[dreg].l;cost+=4;}
	mov	r5,r0	! _433,
	cmp/eq	#2,r0	!,
	bt.s	.L679		!
	mov.l	r3,@(40,r15)	!, %sfp
	bra	.L96	!
	mov	r14,r0	! target,
.L679:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:166:                     if(dmode==2u){address=cpu.a_regs[dreg].l;cost+=4;}
	mov.l	@(36,r15),r0	! %sfp, tmp1733
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:166:                     if(dmode==2u){address=cpu.a_regs[dreg].l;cost+=4;}
	add	#4,r7	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:166:                     if(dmode==2u){address=cpu.a_regs[dreg].l;cost+=4;}
	shll2	r0	!, tmp1733
	add	r12,r0	! tmp1649, tmp1734
	mov.l	@(32,r0),r0	! cpu.a_regs[dreg_335].l,
	bra	.L97	!
	mov.l	r0,@(36,r15)	!, %sfp
	.align 1
.L423:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	shlr	r3		! tmp1752
	bt	.L644		!
	mov.l	.L533,r3	!,
	cmp/hs	r14,r3	! target,
	bt	.L657		!
.L644:
	bra	.L755	!
	mov	r10,r11	! retired, retired
.L657:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:138:                     u16 ext=m68k_rom_word(program+next);next+=2u;
	mov.l	@(28,r15),r0	! %sfp, _42
	add	r14,r0	! target, _42
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _42
	bf	.L678		!
	bra	.L441	!
	mov.w	@r0,r3	! MEM[(const M68kRomWord * {ref-all})_42],
.L678:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r3	! MEM[(const u8 *)_42],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _42, MEM[(const u8 *)_42 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r3,r3	! MEM[(const u8 *)_42], tmp1750
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_42 + 1B], MEM[(const u8 *)_42 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r3,r3	! tmp1750, tmp1751
	or	r0,r3		! MEM[(const u8 *)_42 + 1B], tmp964
	exts.w	r3,r3	! tmp964, _667
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.w	r3,r0	! _667,
	mov.l	r0,@(40,r15)	!, %sfp
.L62:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:139:                     address=cpu.a_regs[reg].l;
	shll2	r2	!, tmp1748
	add	r12,r2	! tmp1649, tmp1749
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:138:                     u16 ext=m68k_rom_word(program+next);next+=2u;
	mov	r14,r0	! target,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:139:                     address=cpu.a_regs[reg].l;
	mov.l	@(32,r2),r2	! cpu.a_regs[reg_286].l,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:138:                     u16 ext=m68k_rom_word(program+next);next+=2u;
	add	#2,r0	!,
	mov.l	r0,@(44,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:140:                     if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
	mov	r11,r0	! _154,
	cmp/eq	#5,r0	!,
	bf.s	.L677		!
	mov.l	r2,@(32,r15)	!, %sfp
	bra	.L442	!
	add	r3,r2	! _667,
.L677:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:142:                         unsigned xr=(ext>>12)&7u;
	mov.l	@(40,r15),r0	! %sfp, tmp970
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:143:                         u32 index=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	cmp/pz	r3	! _667
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:142:                         unsigned xr=(ext>>12)&7u;
	shlr8	r0	!, tmp970
	shlr2	r0	!, tmp970
	shlr2	r0	!, tmp970
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:143:                         u32 index=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	bt.s	.L676		!
	and	#7,r0	!, xr
	bra	.L443	!
	mov	r0,r2	! xr, tmp1746
.L676:
	shll2	r0	!, tmp978
	mov.l	@(r0,r12),r3	! cpu.d_regs[xr_317].l, index
.L65:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:144:                         if(!(ext&0x800u))index=(u32)(s32)(s16)index;
	mov.l	@(40,r15),r2	! %sfp,
	mov.w	.L534,r0	!,
	tst	r0,r2	!,
	bf.s	.L782		!
	mov.l	@(40,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:144:                         if(!(ext&0x800u))index=(u32)(s32)(s16)index;
	exts.w	r3,r3	! index, index
.L782:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:145:                         address+=index+(u32)(s32)(s8)ext;cost+=10;
	add	#10,r7	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:145:                         address+=index+(u32)(s32)(s8)ext;cost+=10;
	exts.b	r0,r2	!, _445
	mov.l	@(32,r15),r0	! %sfp,
	add	r0,r2	!, _1177
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:145:                         address+=index+(u32)(s32)(s8)ext;cost+=10;
	add	r2,r3	! _1177, index
	bra	.L59	!
	mov.l	r3,@(32,r15)	! index, %sfp
	.align 1
.L428:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:243:             if(mode==2u){address=cpu.a_regs[reg].l;index=0;}
	shll2	r3	!, tmp1717
	add	r12,r3	! tmp1649, tmp1718
	mov.l	@(32,r3),r3	! cpu.a_regs[reg_393].l,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:243:             if(mode==2u){address=cpu.a_regs[reg].l;index=0;}
	mov	#0,r5	!, kind
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:91:         u32 next=pc+2u,next_fault=fault;
	mov.l	r14,@(32,r15)	! target, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:243:             if(mode==2u){address=cpu.a_regs[reg].l;index=0;}
	bra	.L135	!
	mov.l	r3,@(40,r15)	!, %sfp
	.align 1
.L433:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:162:                 else if(dmode==1u)cpu.a_regs[dreg].l=size==2u?(u32)(s32)(s16)value:value;
	cmp/eq	#2,r0	!,
	bf	.L92		!
	mov.l	@(32,r15),r2	! %sfp,
	exts.w	r2,r2	!,
	mov.l	r2,@(32,r15)	!, %sfp
.L92:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:162:                 else if(dmode==1u)cpu.a_regs[dreg].l=size==2u?(u32)(s32)(s16)value:value;
	mov.l	@(36,r15),r0	! %sfp, tmp1735
	mov.l	@(32,r15),r3	! %sfp,
	shll2	r0	!, tmp1735
	mov.l	@(40,r15),r5	! %sfp,
	add	r12,r0	! tmp1649, tmp1736
	mov.l	r3,@(32,r0)	!, cpu.a_regs[dreg_335].l
	mov.l	@(48,r15),r6	! %sfp, last_valid
	bra	.L93	!
	mov.l	r5,@(20,r15)	!, %sfp
	.align 1
.L191:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:216:                 if(native_hot_condition(condition))cost=12;
	mov	#12,r7	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:92:         unsigned valid=0;
	bra	.L93	!
	mov	#0,r6	!, last_valid
	.align 1
.L128:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:227:             }else if(condition==1u){
	bra	.L770	!
	mov	r11,r0	! _414,
	.align 1
.L436:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:36:     return (size==1u || !(address&1u)) &&
	mov.l	@(36,r15),r0	! %sfp,
.L769:
	tst	#1,r0	!,
	bf.s	.L658		!
	mov.l	@(36,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L535,r3	!, _1124
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.w	.L536,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	add	r0,r3	!, _1124
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	@(24,r15),r0	! %sfp,
	sub	r0,r2	!, tmp1614
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	cmp/hi	r2,r3	! tmp1614, _1124
	bt	.L658		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:222:     u16 *word=&board.ram[(address-0x184000u)>>1];
	shlr	r3		! _1122
	mov.l	@(32,r15),r2	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:226:     }else if(size==2u)*word=(u16)value;
	cmp/eq	#2,r0	!,
	bf.s	.L675		!
	extu.w	r2,r6	!, _892
	bra	.L444
	nop	!
.L675:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	mov.w	.L537,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	mov	r6,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	add	r3,r2	! _1122, tmp1175
	mov.l	.L538,r3	!, tmp1174
	add	r2,r2	! tmp1176
	add	r3,r2	! tmp1174, tmp1177
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	mov.l	@(32,r15),r3	! %sfp, tmp1178
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	mov.w	r0,@(2,r2)	!,, tmp1177
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	shlr16	r3	!, tmp1178
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	bra	.L109	!
	mov.w	r3,@r2	! tmp1178, MEM[(u16 *)&board].ram
	.align 1
.L194:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:92:         unsigned valid=0;
	bra	.L93	!
	mov	#0,r6	!, last_valid
	.align 1
.L186:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:125:             else if(mode==1u)value=cpu.a_regs[reg].l;
	mov.l	r3,@(36,r15)	!, %sfp
	bra	.L49	!
	mov	#4,r7	!, cost
	.align 1
.L530:
	.short	16380
.L537:
	.short	16400
.L534:
	.short	2048
.L536:
	.short	16384
.L539:
	.align 2
.L527:
	.long	786432
.L533:
	.long	786430
.L529:
	.long	-1589252
.L538:
	.long	_board
.L535:
	.long	-1589248
	.align 1
.L409:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L46	!
	extu.w	r7,r7	! MEM[(const M68kRomWord * {ref-all})_26], _348
	.align 1
.L96:
	tst	#1,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:167:                     else if(dmode==5u){
	mov	r5,r0	! _433,
	movt	r2		! _889
	cmp/eq	#5,r0	!,
	bt	.L674		!
	bra	.L98
	nop	!
.L674:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L540,r3	!,
	cmp/hs	r14,r3	! target,
	bf	.L658		!
	tst	r2,r2	! _889
	bf	.L664		!
.L658:
	bra	.L755	!
	mov	r10,r11	! retired, retired
.L664:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:169:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)m68k_rom_word(program+next);
	mov.l	@(36,r15),r0	! %sfp, tmp1731
	shll2	r0	!, tmp1731
	mov	r0,r2	! tmp1731, tmp1732
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:169:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)m68k_rom_word(program+next);
	mov.l	@(28,r15),r0	! %sfp, _73
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:169:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)m68k_rom_word(program+next);
	add	r12,r2	! tmp1649, tmp1732
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:169:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)m68k_rom_word(program+next);
	add	r14,r0	! target, _73
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _73
	bf.s	.L673		!
	mov.l	@(32,r2),r3	! cpu.a_regs[dreg_335].l, _71
	bra	.L445	!
	mov.w	@r0,r2	! MEM[(const M68kRomWord * {ref-all})_73],
.L673:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r2	! MEM[(const u8 *)_73],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _73, MEM[(const u8 *)_73 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_73], tmp1729
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_73 + 1B], MEM[(const u8 *)_73 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1729, tmp1730
	or	r0,r2		! MEM[(const u8 *)_73 + 1B], _466
.L100:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:169:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)m68k_rom_word(program+next);
	exts.w	r2,r2	! _466, _466
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:169:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)m68k_rom_word(program+next);
	add	r3,r2	! _71, _466
	mov.l	r2,@(36,r15)	! _466, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:170:                         next+=2u;cost+=8;
	add	#8,r7	!, cost
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:170:                         next+=2u;cost+=8;
	bra	.L97	!
	mov.l	@(40,r15),r14	! %sfp, target
	.align 1
.L421:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L39	!
	extu.w	r3,r3	! MEM[(const M68kRomWord * {ref-all})_20], _399
	.align 1
.L420:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:215:             if(kind==HOT_DBCC){
	bra	.L771	!
	mov	r5,r0	! kind,
	.align 1
.L407:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L54	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_35], _324
	.align 1
.L202:
	bra	.L772	!
	mov.l	r13,@(8,r15)	! pc, %sfp
	.align 1
.L192:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:225:                     cpu.d_regs[reg].w=count;
	bra	.L773	!
	add	r12,r11	! tmp1649, tmp1318
	.align 1
.L432:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:279:             next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	bf	.L153		!
	mov	r13,r14	! pc, target
	add	#4,r14	!, target
.L667:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:279:             next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	bra	.L774	!
	mov.l	r14,@(20,r15)	! target, %sfp
	.align 1
.L80:
	.align 1
.L766:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:156:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	r14,@(40,r15)	! target, %sfp
	mov.l	r3,@(32,r15)	! high, %sfp
	mov.l	@(44,r15),r14	! %sfp, target
	bra	.L175	!
	mov.l	r0,@(48,r15)	!, %sfp
	.align 1
.L150:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:276:             if(lea)cpu.a_regs[(opcode>>9)&7u].l=address;
	shlr8	r0	!, tmp1626
	shlr	r0		! tmp1626
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:276:             if(lea)cpu.a_regs[(opcode>>9)&7u].l=address;
	mov.l	@(40,r15),r3	! %sfp,
	and	#7,r0	!, tmp1630
	shll2	r0	!, tmp1630
	add	#32,r0	!, tmp1631
	mov.l	r3,@(r0,r12)	!, cpu.a_regs[_173].l
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:278:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov	r5,r0	! kind,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:278:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.l	.L541,r3	!, tmp1633
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:278:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.b	@(r0,r3),r3	! lea_cost,
	mov.l	@(32,r15),r0	! %sfp,
	extu.b	r3,r7	! tmp1634, cost
	bra	.L174	!
	mov.l	r0,@(40,r15)	!, %sfp
	.align 1
.L207:
	bra	.L772	!
	mov.l	r13,@(8,r15)	! pc, %sfp
	.align 1
.L141:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:252:                 else if(mode==7u && reg==1u){
	tst	r0,r0	!
	bf.s	.L672		!
	mov.l	@(36,r15),r7	! %sfp, _151
	bra	.L142	!
	mov.l	@(36,r15),r0	! %sfp,
.L672:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:253:                     address=((u32)ext<<16)|m68k_rom_word(program+pc+4u);index=4;
	mov.l	@(28,r15),r3	! %sfp,
	mov	r13,r5	! pc, tmp1398
	add	#4,r5	!, tmp1398
	add	r3,r5	!, _153
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	mov	r5,r0	! _153,
	tst	#1,r0	!,
	bf.s	.L671		!
	shll16	r7	!, _151
	bra	.L446	!
	mov.w	@r5,r3	! MEM[(const M68kRomWord * {ref-all})_153],
.L671:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r5,r3	! MEM[(const u8 *)_153],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r5),r0	!, _153,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r3,r3	! MEM[(const u8 *)_153], tmp1710
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r5	! MEM[(const u8 *)_153 + 1B], MEM[(const u8 *)_153 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r3,r3	! tmp1710, tmp1711
	or	r5,r3		! MEM[(const u8 *)_153 + 1B], _520
.L144:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:253:                     address=((u32)ext<<16)|m68k_rom_word(program+pc+4u);index=4;
	or	r7,r3		! _151, _520
	mov.l	r3,@(40,r15)	! _520, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:253:                     address=((u32)ext<<16)|m68k_rom_word(program+pc+4u);index=4;
	bra	.L135	!
	mov	#4,r5	!, kind
	.align 1
.L430:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:250:                 if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	exts.w	r5,r3	!, _515
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:250:                 if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	mov	r11,r5	! _283, tmp1712
	shll2	r5	!, tmp1712
	add	r12,r5	! tmp1649, tmp1713
	mov.l	@(32,r5),r5	! cpu.a_regs[reg_393].l, cpu.a_regs[reg_393].l
	add	r5,r3	! cpu.a_regs[reg_393].l, _515
	mov.l	r3,@(40,r15)	! _515, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:250:                 if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	bra	.L135	!
	mov	#1,r5	!, kind
	.align 1
.L429:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	extu.w	r0,r0	! MEM[(const M68kRomWord * {ref-all})_143],
	bra	.L139	!
	mov.l	r0,@(36,r15)	!, %sfp
	.align 1
.L176:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:42:         if(size==1u)return program[address];
	mov.l	@(28,r15),r2	! %sfp,
	.align 1
.L765:
	mov.l	r14,@(40,r15)	! target, %sfp
	mov.b	@(r0,r2),r3	! *_689,
	mov	#1,r0	!,
	extu.b	r3,r3	! *_689, high
	mov.l	r0,@(24,r15)	!, %sfp
	mov.l	r0,@(48,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:157:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	add	#127,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:42:         if(size==1u)return program[address];
	mov.l	@(44,r15),r14	! %sfp, target
	mov.l	r3,@(32,r15)	! high, %sfp
	mov.w	.L547,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:157:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	bra	.L77	!
	mov.l	r0,@(44,r15)	!, %sfp
	.align 1
.L438:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L543,r3	!, _849
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.w	.L544,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	add	r0,r3	!, _849
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	@(24,r15),r0	! %sfp,
	sub	r0,r2	!, tmp1021
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:37:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	cmp/hi	r2,r3	! tmp1021, _849
	bt.s	.L665		!
	mov.l	@(32,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:41:     if(address<CN_PROGRAM_BYTES){
	mov.l	.L545,r2	!, tmp1023
	cmp/hi	r2,r0	! tmp1023,
	bf	.L670		!
	bra	.L75
	nop	!
.L670:
	bra	.L775	!
	mov.l	@(32,r15),r0	! %sfp,
	.align 1
.L208:
	bra	.L772	!
	mov.l	r13,@(8,r15)	! pc, %sfp
	.align 1
.L153:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:279:             next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	mov	r11,r0	! _283,
	cmp/eq	#1,r0	!,
	bf	.L667		!
	mov	r13,r14	! pc, target
	bra	.L152	!
	add	#6,r14	!, target
	.align 1
.L425:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L70	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_58], _451
	.align 1
.L424:
	bra	.L68	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_54], _456
	.align 1
.L427:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:47:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	and	#1,r0	!,
	mov.l	r0,@(48,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:47:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	mov.l	@(32,r15),r0	! %sfp,
	tst	#1,r0	!,
	bf.s	.L669		!
	mov.l	@(48,r15),r0	! %sfp,
	bra	.L85	!
	shlr8	r3	!, high
.L669:
	extu.b	r3,r3	! pretmp_1054, high
	mov.l	r3,@(32,r15)	! high, %sfp
	mov.l	r0,@(24,r15)	!, %sfp
.L397:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:157:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.w	.L546,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:47:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	mov.l	r14,@(40,r15)	! target, %sfp
	mov.w	.L547,r2	!,
	mov.l	@(44,r15),r14	! %sfp, target
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:157:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	bra	.L77	!
	mov.l	r0,@(44,r15)	!, %sfp
	.align 1
.L439:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L79	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_987], _698
	.align 1
.L414:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:131:                 next+=bytes;cost+=size==4u?8:4;
	mov	#8,r0	!, _244
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	extu.w	r3,r3	! MEM[(const M68kRomWord * {ref-all})_38], _303
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:130:                 if(size==4u)value=(value<<16)|m68k_rom_word(program+next+2u);
	bra	.L447	!
	or	r2,r3		! _36, high
	.align 1
.L441:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	extu.w	r3,r0	! MEM[(const M68kRomWord * {ref-all})_42],
	mov.l	r0,@(40,r15)	!, %sfp
	bra	.L62	!
	exts.w	r3,r3	! MEM[(const M68kRomWord * {ref-all})_42], _667
	.align 1
.L442:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:140:                     if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
	mov.l	r2,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:140:                     if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
	bra	.L59	!
	add	#8,r7	!, cost
	.align 1
.L431:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:268:                     u32 sp=cpu.a_regs[7].l-4u;
	mov.l	r0,@(24,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:268:                     u32 sp=cpu.a_regs[7].l-4u;
	add	#-4,r0	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:33: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	tst	#1,r0	!,
	bf.s	.L665		!
	mov.l	r0,@(36,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:33: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.l	@(24,r15),r0	! %sfp,
	mov.l	.L548,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:33: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.w	.L549,r7	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:33: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	add	r0,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:33: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	cmp/hi	r7,r3	!,
	bf.s	.L751		!
	mov.l	r3,@(24,r15)	!, %sfp
.L665:
	bra	.L755	!
	mov	r10,r11	! retired, retired
.L751:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:271:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	.L553,r6	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:270:                     u16 *word=&board.ram[(sp-0x184000u)>>1];
	mov	r3,r0	!, _168
	shlr	r0		! _168
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:271:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	add	r0,r6	! tmp1458,
	mov.l	.L554,r0	!, tmp1457
	add	r6,r6	! tmp1459
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:278:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.l	.L552,r7	!, tmp1466
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:271:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	add	r0,r6	! tmp1457, tmp1460
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:271:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	@(32,r15),r0	! %sfp, tmp1461
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:271:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	@(36,r15),r3	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:271:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	shlr16	r0	!, tmp1461
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:271:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	r0,@r6	! tmp1461, MEM[(u16 *)&board].ram
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:271:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	@(32,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:271:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	r3,@(60,r12)	!, cpu.a_regs[7].l
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:271:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	r0,@(2,r6)	!,, tmp1460
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:278:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov	r5,r0	! kind,
	mov.b	@(r0,r7),r7	! jump_cost,
	extu.b	r7,r7	! tmp1468, tmp1467
	bra	.L174	!
	add	#8,r7	!, cost
	.align 1
.L435:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L104	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_81], _472
	.align 1
.L434:
	bra	.L102	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_77], _477
	.align 1
.L142:
	exts.w	r0,r7	!, _417
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:254:                 }else if(mode==7u && reg==2u){address=pc+2u+(u32)(s32)(s16)ext;index=5;}
	mov	r11,r0	! _283,
	cmp/eq	#2,r0	!,
	bf.s	.L145		!
	tst	r3,r3	! _137
	bt.s	.L783		!
	mov.l	@(36,r15),r3	! %sfp, tmp1411
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:254:                 }else if(mode==7u && reg==2u){address=pc+2u+(u32)(s32)(s16)ext;index=5;}
	add	r14,r7	! target, _417
	bra	.L135	!
	mov.l	r7,@(40,r15)	! _417, %sfp
	.align 1
.L444:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:226:     }else if(size==2u)*word=(u16)value;
	mov.w	.L553,r2	!,
	add	r2,r3	!, tmp1171
	mov.l	.L554,r2	!, tmp1170
	mov	r3,r0	! tmp1171, tmp1172
	add	r0,r0	! tmp1172
	bra	.L109	!
	mov.w	r6,@(r0,r2)	! _892, MEM[(u16 *)&board].ram
	.align 1
.L443:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:143:                         u32 index=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	shll2	r2	!, tmp1746
	add	r12,r2	! tmp1649, tmp1747
	bra	.L65	!
	mov.l	@(32,r2),r3	! cpu.a_regs[xr_317].l, index
	.align 1
.L440:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L399	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_702], _707
	.align 1
.L547:
	.short	255
.L544:
	.short	16384
.L546:
	.short	128
.L549:
	.short	16380
.L553:
	.short	16400
.L555:
	.align 2
.L540:
	.long	786430
.L541:
	.long	_lea_cost.6713
.L543:
	.long	-1589248
.L545:
	.long	786431
.L548:
	.long	-1589252
.L554:
	.long	_board
.L552:
	.long	_jump_cost.6714
	.align 1
.L437:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:225:         else *word=(u16)((*word&255u)|((value&255u)<<8));
	mov	r11,r3	!, tmp1167
	shll8	r3	!, tmp1167
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:225:         else *word=(u16)((*word&255u)|((value&255u)<<8));
	or	r3,r2		! tmp1167, tmp1169
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:225:         else *word=(u16)((*word&255u)|((value&255u)<<8));
	bra	.L109	!
	mov.w	r2,@r6	! tmp1169, MEM[(u16 *)&board].ram
	.align 1
.L85:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:47:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	mov	#1,r0	!,
	mov.l	r3,@(32,r15)	! high, %sfp
	bra	.L397	!
	mov.l	r0,@(48,r15)	!, %sfp
	.align 1
.L445:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L100	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_73], _466
	.align 1
.L145:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:256:                     unsigned xr=(ext>>12)&7u;
	mov.l	@(36,r15),r3	! %sfp, tmp1411
	.align 1
.L783:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:256:                     unsigned xr=(ext>>12)&7u;
	mov	#7,r5	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:257:                     u32 value=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	cmp/pz	r7	! _417
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:256:                     unsigned xr=(ext>>12)&7u;
	shlr8	r3	!, tmp1411
	shlr2	r3	!, tmp1411
	shlr2	r3	!, tmp1411
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:256:                     unsigned xr=(ext>>12)&7u;
	and	r5,r3	!, xr
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:257:                     u32 value=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	bf.s	.L448		!
	shll2	r3	!, tmp1708
	mov	r3,r0	! tmp1419,
	mov.l	@(r0,r12),r3	! cpu.d_regs[xr_411].l, value
.L147:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:258:                     if(!(ext&0x800u))value=(u32)(s32)(s16)value;
	mov.l	@(36,r15),r5	! %sfp,
	mov.w	.L556,r7	!,
	tst	r7,r5	!,
	bf.s	.L784		!
	mov.l	@(36,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:258:                     if(!(ext&0x800u))value=(u32)(s32)(s16)value;
	exts.w	r3,r3	! value, value
.L784:
	exts.b	r0,r7	!, _176
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:259:                     address=(mode==6u?cpu.a_regs[reg].l:pc+2u)+value+(u32)(s32)(s8)ext;
	mov	r2,r0	! _278,
	cmp/eq	#6,r0	!,
	bt.s	.L449		!
	mov	r7,r0	! _176, tmp1646
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:259:                     address=(mode==6u?cpu.a_regs[reg].l:pc+2u)+value+(u32)(s32)(s8)ext;
	add	r14,r0	! target, tmp1646
	add	r0,r3	! tmp1646, value
	mov.l	r3,@(40,r15)	! value, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:260:                     index=mode==6u?2u:6u;
	bra	.L135	!
	mov	#6,r5	!, kind
	.align 1
.L446:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L144	!
	extu.w	r3,r3	! MEM[(const M68kRomWord * {ref-all})_153], _520
	.align 1
.L448:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:257:                     u32 value=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	add	r12,r3	! tmp1649, tmp1709
	bra	.L147	!
	mov.l	@(32,r3),r3	! cpu.a_regs[xr_411].l, value
	.align 1
.L449:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:259:                     address=(mode==6u?cpu.a_regs[reg].l:pc+2u)+value+(u32)(s32)(s8)ext;
	mov	r11,r5	! _283, tmp1706
	shll2	r5	!, tmp1706
	add	r12,r5	! tmp1649, tmp1707
	mov.l	@(32,r5),r5	! cpu.a_regs[reg_393].l, cpu.a_regs[reg_393].l
	add	r5,r0	! cpu.a_regs[reg_393].l, tmp1430
	add	r0,r3	! tmp1430, value
	mov.l	r3,@(40,r15)	! value, %sfp
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:260:                     index=mode==6u?2u:6u;
	bra	.L135	!
	mov	#2,r5	!, kind
	.align 1
.L410:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:124:             if(mode==0u)value=cpu.d_regs[reg].l;
	bra	.L763	!
	tst	r11,r11	! _154
	.align 1
.L556:
	.short	2048
	.size	_native_hot_run, .-_native_hot_run
