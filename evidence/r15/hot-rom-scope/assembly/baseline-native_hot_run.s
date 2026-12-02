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
	mov.l	r5,@r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:346:         !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	tst	r0,r0	! _592
	bt.s	.L18		!
	mov.l	@r15,r5	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:344:     return execution_is_unobserved() && cpu.int_ack==interrupt_ack &&
	mov.l	@(60,r9),r2	! cpu.int_ack, cpu.int_ack
	mov.l	.L452,r1	!, tmp775
	cmp/eq	r1,r2	! tmp775, cpu.int_ack
	bf.s	.L760		!
	mov	#0,r0	!, <retval>
	bra	.L401
	nop	!
.L18:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:88:     if(cpu.cycles_remaining<=0 || !native_routine_execution_is_unobserved())return 0;
	mov	#0,r0	!, <retval>
.L760:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:298: }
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
.L400:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov.l	@(32,r9),r1	! cpu.model, cpu.model
	tst	r1,r1	! cpu.model
	bf.s	.L760		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:316:     return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
	mov	r10,r2	! tmp1658, tmp742
	add	#96,r2	!, tmp742
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:316:     return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
	mov.b	@(4,r2),r0	!, tmp742,
	tst	r0,r0	! cpu.stopped
	bf.s	.L760		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:316:     return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
	mov.b	@(5,r2),r0	!, tmp742, cpu.trace_pending
	tst	r0,r0	! cpu.trace_pending
	bf.s	.L760		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov	r10,r2	! tmp1658, tmp750
	add	#64,r2	!, tmp750
	mov.w	@(8,r2),r0	!, tmp750, tmp1779
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:316:     return cpu.model==M68K_MODEL_68000 && !cpu.stopped && !cpu.trace_pending &&
	cmp/pz	r0	! tmp1779
	bf.s	.L18		!
	extu.w	r0,r1	!, _608
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov	r10,r0	! tmp1658, tmp754
	add	#80,r0	!, tmp754
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov.b	@(8,r0),r0	!, tmp754, cpu.nmi_pending
	tst	r0,r0	! cpu.nmi_pending
	bf.s	.L760		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:318:        cpu.irq_level<=(int)((cpu.sr>>8)&7u);
	mov	r1,r0	! _608, tmp759
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	mov.l	@(20,r2),r1	! cpu.irq_level, cpu.irq_level
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:318:        cpu.irq_level<=(int)((cpu.sr>>8)&7u);
	shlr8	r0	!, tmp759
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:318:        cpu.irq_level<=(int)((cpu.sr>>8)&7u);
	and	#7,r0	!, tmp762
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:317:        !(cpu.sr&0x8000u) && !cpu.nmi_pending &&
	cmp/gt	r0,r1	! tmp762, cpu.irq_level
	bt.s	.L760		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:342:             !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	mov	r2,r6	!,
	add	#64,r6	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:341:         return native_cpu_state_is_unobserved() &&
	mov.b	@(7,r6),r0	!,, cpu.operand_program_space
	tst	r0,r0	! cpu.operand_program_space
	bf.s	.L18		!
	mov.l	r6,@(12,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:342:             !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	mov.l	@(12,r15),r7	! %sfp,
.L761:
	mov.b	@(6,r7),r0	!,, cpu.fault_bus_word_valid
	tst	r0,r0	! cpu.fault_bus_word_valid
	bf.s	.L760		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:89:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	.L453,r1	!, tmp1660
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:91:     unsigned retired=0,last_valid=cpu.fault_pc_valid;
	mov	#0,r11	!, retired
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:91:     unsigned retired=0,last_valid=cpu.fault_pc_valid;
	mov.l	@(12,r15),r6	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:89:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	@(4,r1),r2	! cpu.ppc,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:90:     u16 last_ir=cpu.ir;
	mov.w	@(10,r1),r0	!, tmp1660, cpu.ir
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:89:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	r2,@(4,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:90:     u16 last_ir=cpu.ir;
	extu.w	r0,r0	! cpu.ir,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:251:                 u16 ext=m68k_rom_word(program+pc+2u);
	mov.l	.L454,r2	!, tmp802
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:89:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	@(56,r1),r3	! cpu.fault_pc,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:251:                 u16 ext=m68k_rom_word(program+pc+2u);
	mov.l	@r2,r2	! program,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:90:     u16 last_ir=cpu.ir;
	mov.l	r0,@(8,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:89:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	@(0,r1),r13	! cpu.pc, pc
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:91:     unsigned retired=0,last_valid=cpu.fault_pc_valid;
	mov.b	@(2,r6),r0	!,, cpu.fault_pc_valid
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:89:     u32 pc=cpu.pc,last=cpu.ppc,fault=cpu.fault_pc;
	mov.l	r3,@(20,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:91:     unsigned retired=0,last_valid=cpu.fault_pc_valid;
	extu.b	r0,r4	! cpu.fault_pc_valid, last_valid
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:251:                 u16 ext=m68k_rom_word(program+pc+2u);
	mov.l	r2,@(24,r15)	!, %sfp
.L21:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:97:         if(kind>=HOT_MOVE){
	mov	#6,r2	!, tmp803
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:94:         u32 next=pc+2u,next_fault=fault;
	mov	r13,r14	! pc, target
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:97:         if(kind>=HOT_MOVE){
	cmp/hi	r2,r5	! tmp803, kind
	bt.s	.L755		!
	add	#2,r14	!, target
	bra	.L23	!
	mov	r5,r0	! kind,
.L755:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:98:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
	mov	r12,r0	! opcode, tmp804
	shlr2	r0	!, tmp804
	shlr	r0		! tmp804
	and	#7,r0	!, tmp804
	mov.l	r0,@(16,r15)	! tmp804, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:100:             if(kind==HOT_MOVE){
	mov	r5,r0	! kind,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:98:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u,size;
	mov	#7,r2	!, reg
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:100:             if(kind==HOT_MOVE){
	cmp/eq	#7,r0	!,
	bf.s	.L754		!
	and	r12,r2	! opcode, reg
	bra	.L402	!
	mov	r12,r0	! opcode, tmp810
.L754:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:110:                 if(mode==1u || (mode==7u && reg!=1u))break;
	mov.l	@(16,r15),r0	! %sfp,
	cmp/eq	#1,r0	!,
	bt	.L559		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:110:                 if(mode==1u || (mode==7u && reg!=1u))break;
	cmp/eq	#7,r0	!, tmp1782
	bf.s	.L212		!
	mov	r2,r0	! reg,
	cmp/eq	#1,r0	!,
	bf	.L559		!
.L212:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:111:                 if(kind==HOT_BTST){
	mov	r5,r0	! kind,
	cmp/eq	#8,r0	!,
	bf	.L752		!
	bra	.L403	!
	mov.l	@(16,r15),r0	! %sfp,
.L752:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:119:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov	r12,r0	! opcode, tmp880
	shlr2	r0	!, tmp880
	shlr2	r0	!, tmp880
	shlr2	r0	!, tmp880
	mov	#3,r3	!, _405
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:119:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	tst	#3,r0	!, tmp880
	bf.s	.L751		!
	and	r0,r3	! tmp880, _405
	bra	.L182	!
	mov	#1,r0	!,
.L751:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:119:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov	r3,r0	! _405,
	cmp/eq	#1,r0	!,
	bf	.L750		!
	bra	.L404	!
	mov	#2,r0	!,
.L750:
	mov	#4,r0	!,
	mov.l	r0,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:120:                     unsigned bytes=size==4u?4u:2u;
	mov	#4,r7	!, _240
.L40:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r14,r0	! target,
	tst	#1,r0	!,
	bf	.L559		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L456,r3	!, tmp885
	sub	r7,r3	! _240, tmp885
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	cmp/hi	r3,r14	! tmp885, target
	bf.s	.L580		!
	mov.l	@(24,r15),r0	! %sfp, _23
.L559:
	bra	.L757	!
	tst	r11,r11	! retired
.L580:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:122:                     source=m68k_rom_word(program+next);
	add	r14,r0	! target, _23
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _23
	bf	.L749		!
	bra	.L405	!
	mov.w	@r0,r3	! MEM[(const M68kRomWord * {ref-all})_23],
.L749:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r6	! MEM[(const u8 *)_23],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _23, MEM[(const u8 *)_23 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r6,r3	! MEM[(const u8 *)_23], tmp1773
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_23 + 1B], MEM[(const u8 *)_23 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r3,r3	! tmp1773, tmp1774
	or	r0,r3		! MEM[(const u8 *)_23 + 1B], _373
.L42:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:123:                     if(size==4u)source=(source<<16)|m68k_rom_word(program+next+2u);
	mov.l	@(28,r15),r0	! %sfp,
	add	r7,r14	! _240, target
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:122:                     source=m68k_rom_word(program+next);
	mov.l	r3,@(32,r15)	! _373, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:123:                     if(size==4u)source=(source<<16)|m68k_rom_word(program+next+2u);
	cmp/eq	#4,r0	!,
	bf.s	.L31		!
	mov	#8,r7	!, cost
	bra	.L406	!
	mov.l	@(24,r15),r6	! %sfp,
.L31:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:127:             if(mode==0u)value=cpu.d_regs[reg].l;
	mov.l	@(16,r15),r0	! %sfp,
.L764:
	tst	r0,r0	!
	bf	.L48		!
	bra	.L758	!
	mov	r2,r0	! reg, tmp908
.L48:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:129:             else if(mode==7u && reg==4u){
	mov.l	@(16,r15),r0	! %sfp,
	cmp/eq	#7,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:129:             else if(mode==7u && reg==4u){
	mov	r2,r0	! reg, tmp1783
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:129:             else if(mode==7u && reg==4u){
	movt	r3		! _31
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:129:             else if(mode==7u && reg==4u){
	cmp/eq	#4,r0	!, tmp1783
	bf.s	.L566		!
	tst	r3,r3	! _31
	bf	.L746		!
.L566:
	bra	.L50	!
	mov.l	@(16,r15),r0	! %sfp,
.L746:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:130:                 unsigned bytes=size==4u?4u:2u;
	mov.l	@(28,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	bf	.L745		!
	bra	.L187	!
	mov	#4,r6	!, _243
.L745:
	mov	#2,r6	!, _243
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r14,r0	! target,
.L772:
	tst	#1,r0	!,
	bt.s	.LF100
	tst	r11,r11	! retired
	bra	.L757		!
	nop
.LF100:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L456,r2	!, tmp922
	sub	r6,r2	! _243, tmp922
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	cmp/hs	r14,r2	! target, tmp922
	bf.s	.L757		!
	tst	r11,r11	! retired
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:132:                 value=m68k_rom_word(program+next);
	mov.l	@(24,r15),r0	! %sfp, _35
	add	r14,r0	! target, _35
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _35
	bf	.L744		!
	bra	.L407	!
	mov.w	@r0,r2	! MEM[(const M68kRomWord * {ref-all})_35],
.L744:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r2	! MEM[(const u8 *)_35],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _35, MEM[(const u8 *)_35 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_35], tmp1767
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r3	! MEM[(const u8 *)_35 + 1B], MEM[(const u8 *)_35 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1767, tmp1768
	or	r3,r2		! MEM[(const u8 *)_35 + 1B], _324
.L53:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:133:                 if(size==4u)value=(value<<16)|m68k_rom_word(program+next+2u);
	mov.l	@(28,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:132:                 value=m68k_rom_word(program+next);
	mov	r2,r3	! _324, high
	add	r14,r6	! target, _901
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:133:                 if(size==4u)value=(value<<16)|m68k_rom_word(program+next+2u);
	cmp/eq	#4,r0	!,
	bf.s	.L54		!
	mov	#4,r0	!, _244
	bra	.L408	!
	mov.l	@(24,r15),r3	! %sfp,
.L54:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:134:                 next+=bytes;cost+=size==4u?8:4;
	add	r0,r7	! _244, cost
	mov	r6,r14	! _901, target
	.align 2
.L47:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:159:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	@(28,r15),r0	! %sfp,
	cmp/eq	#1,r0	!,
	bt.s	.L742		!
	mov.l	@(20,r15),r2	! %sfp,
	bra	.L759	!
	cmp/eq	#2,r0	!,
.L742:
	mov	#0,r0	!,
	mov.l	r0,@(44,r15)	!, %sfp
	extu.b	r3,r6	! high, prephitmp_1095
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:160:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.w	.L457,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:159:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	r2,@(36,r15)	!, %sfp
	mov.w	.L458,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:160:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.l	r0,@(40,r15)	!, %sfp
.L76:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:162:             if(kind==HOT_MOVE){
	mov	r5,r0	! kind,
	cmp/eq	#7,r0	!,
	bf	.L741		!
	bra	.L409	!
	mov	r12,r3	! opcode, tmp1069
.L741:
	mov.w	@(8,r1),r0	!, tmp1660, cpu.sr
	extu.w	r0,r4	! cpu.sr, pretmp_1094
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:184:             }else if(kind==HOT_BTST){
	mov	r5,r0	! kind,
	cmp/eq	#8,r0	!,
	bf	.L740		!
	bra	.L410	!
	mov	#-5,r0	!, tmp1202
.L740:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:193:                 source&=mask;u32 result=(value-source)&mask;
	mov.l	@(32,r15),r0	! %sfp, source
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:193:                 source&=mask;u32 result=(value-source)&mask;
	mov	r6,r5	! prephitmp_1095,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:193:                 source&=mask;u32 result=(value-source)&mask;
	and	r2,r0	! _1238, source
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:193:                 source&=mask;u32 result=(value-source)&mask;
	sub	r0,r5	! source,
	mov.l	r5,@(16,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:193:                 source&=mask;u32 result=(value-source)&mask;
	and	r2,r5	! _1238,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:194:                 unsigned flags=(source>value?1u:0u)|
	cmp/hi	r6,r0	! prephitmp_1095, source
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:193:                 source&=mask;u32 result=(value-source)&mask;
	mov.l	r5,@(4,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:194:                 unsigned flags=(source>value?1u:0u)|
	movt	r0		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:195:                     (((source^value)&(result^value)&sign)?2u:0u)|
	mov.l	@(32,r15),r6	! %sfp, tmp1214
	mov.l	@(40,r15),r5	! %sfp,
	xor	r3,r6	! high, tmp1214
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:194:                 unsigned flags=(source>value?1u:0u)|
	mov.l	r0,@(8,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:195:                     (((source^value)&(result^value)&sign)?2u:0u)|
	and	r5,r2	!, tmp1215
	and	r6,r2	! tmp1214, tmp1216
	mov.l	@(16,r15),r6	! %sfp,
	xor	r6,r3	!, tmp1217
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:195:                     (((source^value)&(result^value)&sign)?2u:0u)|
	tst	r3,r2	! tmp1217, tmp1216
	bt.s	.L779		!
	mov.l	@(4,r15),r2	! %sfp,
	or	#2,r0		!, prephitmp_946
.L779:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:196:                     (result?0u:4u)|((result&sign)?8u:0u);
	tst	r2,r2	!
	bf	.L739		!
	bra	.L115	!
	or	#4,r0		!, prephitmp_946
.L739:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:196:                     (result?0u:4u)|((result&sign)?8u:0u);
	mov.l	@(40,r15),r3	! %sfp,
	tst	r2,r3	!,
	bt.s	.L768		!
	mov	#-16,r2	!, tmp1223
	or	#8,r0		!, prephitmp_946
.L768:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:197:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	mov.l	@(36,r15),r5	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:197:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	and	r2,r4	! tmp1223, tmp1222
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:197:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	or	r4,r0		! tmp1222, tmp1226
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:197:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	mov.l	@(44,r15),r4	! %sfp, last_valid
	mov.w	r0,@(8,r1)	! tmp1226,, tmp1660
	mov.l	r5,@(20,r15)	!, %sfp
	.align 2
.L92:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:287:         pc=next;remaining-=cost;++retired;
	sub	r7,r8	! cost, remaining
	.align 2
.L769:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:290:         if(remaining<=0 || native_dispatch_entry(pc) || !native_hot_rom(pc,2))break;
	cmp/pl	r8	! remaining
	bf.s	.L206		!
	add	#1,r11	!, retired
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:212:     if(pc>=0x46038u)return 0;
	mov.l	.L459,r2	!, tmp1476
	cmp/hi	r2,r14	! tmp1476, target
	bt	.L153		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:213:     unsigned page=native_dispatch_pages[pc>>8];
	mov.l	.L460,r2	!, tmp1478
	mov	r14,r0	! target, tmp1479
	shlr8	r0	!, tmp1479
	mov.b	@(r0,r2),r2	! native_dispatch_pages,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r14,r0	! target, tmp1482
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	extu.b	r2,r3	!, tmp1484
	mov.l	.L461,r2	!, tmp1477
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r0	!, tmp1482
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shll2	r3	!, tmp1484
	shll2	r3	!, tmp1484
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r0	!, tmp1482
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	and	#15,r0	!, tmp1483
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	add	r3,r2	! tmp1484, tmp1485
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov.b	@(r0,r2),r3	! native_dispatch_entries, tmp1714
	mov	r14,r0	! target, tmp1488
	mov.l	.L462,r2	!, tmp1487
	and	#15,r0	!, tmp1488
	mov.b	@(r0,r2),r2	! bit, tmp1713
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:290:         if(remaining<=0 || native_dispatch_entry(pc) || !native_hot_rom(pc,2))break;
	tst	r2,r3	! tmp1713, tmp1714
	bf	.L206		!
.L153:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L463,r2	!,
	cmp/hs	r14,r2	! target,
	bf.s	.L206		!
	mov	r14,r2	! target, tmp1712
	shlr	r2		! tmp1712
	bt	.L206		!
	bra	.L411	!
	mov.l	@(24,r15),r0	! %sfp, _179
.L206:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:22:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	mov.l	r12,@(8,r15)	! opcode, %sfp
.L762:
	mov.l	r13,@(4,r15)	! pc, %sfp
	mov	r14,r13	! target, pc
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:294:     if(!retired)return 0;
	tst	r11,r11	! retired
.L757:
	bt.s	.L575		!
	mov.l	@(4,r15),r2	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	@(8,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	mov.l	@(12,r15),r3	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.w	r0,@(10,r1)	!,, tmp1660
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	mov	r4,r0	! last_valid, tmp1590
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	r2,@(4,r1)	!, cpu.ppc
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	and	#1,r0	!, tmp1590
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	mov.l	@(20,r15),r2	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	mov.b	r0,@(2,r3)	! tmp1590,,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	mov	#0,r0	!, tmp1593
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	r13,@(0,r1)	! pc, cpu.pc
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:15:     cpu.fault_pc=fault_pc;cpu.fault_pc_valid=fault_pc_valid!=0;
	mov.l	r2,@(56,r1)	!, cpu.fault_pc
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	mov.l	r0,@(40,r1)	! tmp1593, cpu.exception_thrown
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:17:     cpu.fault_program_access=false;cpu.fault_valid=false;cpu.group0_fault=false;
	mov.l	.L464,r1	!, tmp1595
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:14:     cpu.pc=pc;cpu.ppc=ppc;cpu.ir=ir;cpu.cycles_remaining=remaining;
	mov.l	r8,@(52,r9)	! remaining, cpu.cycles_remaining
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	mov	r1,r2	! tmp1595, tmp1603
	add	#-30,r2	!, tmp1603
	mov.w	r0,@(16,r2)	! tmp1593,, tmp1603
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	add	#-14,r1	!, tmp1607
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:296:     board_native_hot_control_instructions+=retired;
	mov.l	.L465,r2	!, tmp1610
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:17:     cpu.fault_program_access=false;cpu.fault_valid=false;cpu.group0_fault=false;
	mov.w	r0,@(16,r1)	! tmp1593,, tmp1607
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:17:     cpu.fault_program_access=false;cpu.fault_valid=false;cpu.group0_fault=false;
	mov.w	r0,@(24,r1)	! tmp1593,, tmp1607
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_kernels.inc:16:     cpu.exception_thrown=0;cpu.in_address_error=false;cpu.in_bus_error=false;
	mov.b	r0,@(2,r1)	! tmp1596,, tmp1607
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:297:     return 1;
	mov	#1,r0	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:296:     board_native_hot_control_instructions+=retired;
	mov.l	@r2,r1	! board_native_hot_control_instructions, board_native_hot_control_instructions
	add	r11,r1	! retired, tmp1612
	mov.l	r1,@r2	! tmp1612, board_native_hot_control_instructions
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:298: }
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
.L457:
	.short	128
.L458:
	.short	255
.L466:
	.align 2
.L448:
	.long	_cpu+188
.L449:
	.long	_cpu
.L450:
	.long	_native_slice_callbacks_trusted.lto_priv.215
.L451:
	.long	_execution_is_unobserved.lto_priv.227
.L452:
	.long	_interrupt_ack.lto_priv.183
.L453:
	.long	_cpu+64
.L454:
	.long	_program.lto_priv.219
.L456:
	.long	786432
.L459:
	.long	286775
.L460:
	.long	_native_dispatch_pages
.L461:
	.long	_native_dispatch_entries
.L462:
	.long	_bit.6780
.L463:
	.long	786430
.L464:
	.long	_cpu+126
.L465:
	.long	_board_native_hot_control_instructions
	.align 1
.L401:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:345:         !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
	mov.l	.L467,r1	!, tmp778
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:344:     return execution_is_unobserved() && cpu.int_ack==interrupt_ack &&
	mov.l	@(12,r1),r2	! cpu.reset_cb, cpu.reset_cb
	tst	r2,r2	! cpu.reset_cb
	bf	.L575		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:345:         !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
	mov.l	@(16,r1),r2	! cpu.tas_cb, cpu.tas_cb
	tst	r2,r2	! cpu.tas_cb
	bf	.L575		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:345:         !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
	mov.l	@(20,r1),r1	! cpu.illg_cb, cpu.illg_cb
	tst	r1,r1	! cpu.illg_cb
	bf	.L575		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:346:         !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	mov.l	.L468,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:345:         !cpu.reset_cb && !cpu.tas_cb && !cpu.illg_cb &&
	mov.b	@(7,r1),r0	!,, cpu.operand_program_space
	tst	r0,r0	! cpu.operand_program_space
	bt.s	.L737		!
	mov.l	r1,@(12,r15)	!, %sfp
.L575:
	bra	.L760	!
	mov	#0,r0	!, <retval>
.L737:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:342:             !cpu.operand_program_space && !cpu.fault_bus_word_valid;
	bra	.L761	!
	mov.l	@(12,r15),r7	! %sfp,
	.align 1
.L408:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:133:                 if(size==4u)value=(value<<16)|m68k_rom_word(program+next+2u);
	mov	r14,r0	! target, tmp934
	add	#2,r0	!, tmp934
	add	r3,r0	!, _38
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _38
	bf.s	.L736		!
	shll16	r2	!, _36
	bra	.L412	!
	mov.w	@r0,r3	! MEM[(const M68kRomWord * {ref-all})_38],
.L736:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r3	! MEM[(const u8 *)_38],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _38, MEM[(const u8 *)_38 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r3,r3	! MEM[(const u8 *)_38], tmp1765
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_38 + 1B], MEM[(const u8 *)_38 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r3,r3	! tmp1765, tmp1766
	or	r0,r3		! MEM[(const u8 *)_38 + 1B], _303
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:133:                 if(size==4u)value=(value<<16)|m68k_rom_word(program+next+2u);
	or	r2,r3		! _36, high
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:134:                 next+=bytes;cost+=size==4u?8:4;
	bra	.L54	!
	mov	#8,r0	!, _244
	.align 1
.L23:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:199:         }else if(kind==HOT_MOVEQ){
	cmp/eq	#2,r0	!,
	bt.s	.L413		!
	cmp/eq	#3,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:203:         }else if(kind==HOT_RTS){
	bf.s	.L735		!
	cmp/eq	#1,r0	!, tmp1788
	bra	.L414	!
	mov.l	@(60,r10),r6	! cpu.a_regs[7].l, sp
.L735:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:210:         }else if(kind==HOT_BRANCH || kind==HOT_DBCC){
	bt.s	.L578		!
	cmp/eq	#6,r0	!, tmp1789
	bf.s	.L734		!
	cmp/eq	#5,r0	!,
.L578:
	bra	.L214	!
	mov	r12,r0	! opcode, tmp1276
.L734:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:241:         }else if(kind==HOT_CONTROL){
	bf.s	.L733		!
	cmp/eq	#4,r0	!,
	bra	.L415	!
	mov	r12,r0	! opcode, tmp1360
.L733:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:284:         }else if(kind!=HOT_NOP)break;
	bf	.L581		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:96:         int cost=4;
	mov	#4,r7	!, cost
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:95:         unsigned valid=0;
	bra	.L92	!
	mov	#0,r4	!, last_valid
	.align 1
.L402:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:101:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr2	r0	!, tmp810
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:101:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	mov	r12,r7	! opcode, tmp809
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:101:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr2	r0	!, tmp810
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:101:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr8	r7	!, tmp809
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:101:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr2	r0	!, tmp810
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:101:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	and	#7,r0	!, tmp810
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:101:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	shlr2	r7	!, tmp809
	cmp/eq	#5,r0	!, tmp810
	shlr2	r7	!, tmp809
	mov	#-1,r3	!, tmp815
	negc	r3,r3	! tmp815, tmp814
	mov	#2,r6	!, tmp818
	extu.w	r7,r7	! tmp809, _5
	cmp/hi	r6,r0	! tmp818, tmp810
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:101:                 unsigned top=opcode>>12,dmode=(opcode>>6)&7u;
	mov.l	r0,@(32,r15)	! tmp810, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:102:                 size=top==1u?1u:top==3u?2u:4u;
	mov	r7,r0	! _5,
	movt	r6		! tmp1778
	cmp/eq	#1,r0	!,
	bf.s	.L732		!
	and	r6,r3	! tmp1778, _898
	bra	.L25	!
	tst	r3,r3	! _898
.L732:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:102:                 size=top==1u?1u:top==3u?2u:4u;
	cmp/eq	#3,r0	!,
	bf	.L731		!
	bra	.L26	!
	mov	#2,r0	!,
.L731:
	mov	#4,r0	!,
	mov.l	r0,@(28,r15)	!, %sfp
.L27:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:106:                 if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
	tst	r3,r3	! _898
	bt.s	.L780		!
	mov.l	@(16,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:106:                 if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
	mov.l	@(32,r15),r0	! %sfp,
	cmp/eq	#7,r0	!,
	bf.s	.L581		!
	mov	r12,r0	! opcode, tmp829
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:107:                     !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
	shlr8	r0	!, tmp829
	shlr	r0		! tmp829
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:107:                     !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
	and	#7,r0	!, tmp832
	cmp/eq	#1,r0	!, tmp832
	bt.s	.L30		!
	mov.l	@(16,r15),r0	! %sfp,
.L581:
	bra	.L757	!
	tst	r11,r11	! retired
.L30:
.L780:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:127:             if(mode==0u)value=cpu.d_regs[reg].l;
	tst	r0,r0	!
	bt.s	.L730		!
	mov	#0,r3	!,
	bra	.L46	!
	cmp/eq	#1,r0	!,
.L730:
	mov.l	r3,@(32,r15)	!, %sfp
	mov	#4,r7	!, cost
.L39:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:127:             if(mode==0u)value=cpu.d_regs[reg].l;
	mov	r2,r0	! reg, tmp908
.L758:
	shll2	r0	!, tmp908
	bra	.L47	!
	mov.l	@(r0,r10),r3	! cpu.d_regs[reg_286].l, high
	.align 1
.L413:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:201:             cpu.d_regs[(opcode>>9)&7u].l=value;
	mov	r12,r0	! opcode, tmp1229
	shlr8	r0	!, tmp1229
	shlr	r0		! tmp1229
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:201:             cpu.d_regs[(opcode>>9)&7u].l=value;
	and	#7,r0	!, tmp1233
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:200:             u32 value=(u32)(s32)(s8)opcode;
	exts.b	r12,r2	! opcode, _105
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:201:             cpu.d_regs[(opcode>>9)&7u].l=value;
	shll2	r0	!, tmp1233
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	mov.l	.L469,r3	!, tmp1238
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	tst	r2,r2	! _105
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:201:             cpu.d_regs[(opcode>>9)&7u].l=value;
	mov.l	r2,@(r0,r10)	! _105, cpu.d_regs[_107].l
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	mov.w	@(8,r1),r0	!, tmp1660, cpu.sr
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	bf.s	.L729		!
	and	r3,r0	! tmp1238, prephitmp_164
	bra	.L118	!
	or	#4,r0		!, prephitmp_164
.L729:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	cmp/pz	r2	! _105
	bt	.L119		!
	or	#8,r0		!, prephitmp_164
.L119:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	mov.w	r0,@(8,r1)	! prephitmp_164,, tmp1660
.L763:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:96:         int cost=4;
	mov	#4,r7	!, cost
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:95:         unsigned valid=0;
	bra	.L92	!
	mov	#0,r4	!, last_valid
	.align 1
.L411:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:291:         opcode=m68k_rom_word(program+pc);kind=native_hot_kind(opcode);
	add	r14,r0	! target, _179
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _179
	bf	.L728		!
	bra	.L416	!
	mov.w	@r0,r2	! MEM[(const M68kRomWord * {ref-all})_179],
.L728:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r2	! MEM[(const u8 *)_179],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _179, MEM[(const u8 *)_179 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_179], tmp1710
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_179 + 1B], MEM[(const u8 *)_179 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1710, tmp1711
	or	r0,r2		! MEM[(const u8 *)_179 + 1B], opcode
.L155:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:12:     switch(opcode>>12){
	mov	r2,r3	! opcode, tmp1513
	shlr8	r3	!, tmp1513
	shlr2	r3	!, tmp1513
	shlr2	r3	!, tmp1513
	mov	#7,r7	!, tmp1515
	cmp/hi	r7,r3	! tmp1515, tmp1513
	bt	.L587		!
	mova	.L157,r0	!
	mov.b	@(r0,r3),r3	! tmp1513, tmp1517
	extu.b	r3,r3	! tmp1517
	braf	r3
	nop	! tmp1517
.L158:
.L470:
	.align 2
.L467:
	.long	_cpu+252
.L468:
	.long	_cpu+128
.L469:
	.long	65520
	.align 2
.L157:
	.byte	.L162-.L158
	.byte	.L161-.L158
	.byte	.L161-.L158
	.byte	.L161-.L158
	.byte	.L160-.L158
	.byte	.L159-.L158
	.byte	.L200-.L158
	.byte	.L156-.L158
	.align 1
.L200:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:21:     case 6:return HOT_BRANCH;
	mov	#1,r5	!, kind
.L22:
	mov.l	r13,@(4,r15)	! pc, %sfp
.L776:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:28:            (opcode&0xf1c0u)==0x41c0u)return HOT_CONTROL;
	mov	r14,r13	! target, pc
	mov.l	r12,@(8,r15)	! opcode, %sfp
	bra	.L21	!
	mov	r2,r12	! opcode, opcode
	.align 1
.L159:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:23:     case 5:return (opcode&0xf0f8u)==0x50c8u?HOT_DBCC:HOT_NONE;
	mov.w	.L471,r3	!,
	mov.w	.L472,r7	!,
	and	r2,r3	! opcode, tmp1557
	cmp/eq	r7,r3	! tmp1556, tmp1557
	bf	.L587		!
	bra	.L22	!
	mov	#6,r5	!, kind
	.align 1
.L160:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:25:         if(opcode==0x4e75u)return HOT_RTS;
	mov.w	.L473,r3	!,
	cmp/eq	r3,r2	! tmp1560, opcode
	bf	.L726		!
	bra	.L208	!
	mov	#3,r5	!, kind
.L726:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:26:         if(opcode==0x4e71u)return HOT_NOP;
	add	#-4,r3	!, tmp1563
	cmp/eq	r3,r2	! tmp1563, opcode
	bf	.L725		!
	bra	.L209	!
	mov	#4,r5	!, kind
.L725:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:27:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L474,r7	!,
	mov	#-128,r3	!, tmp1566
	and	r2,r3	! opcode, tmp1569
	cmp/eq	r7,r3	!, tmp1569
	bt	.L211		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:27:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L479,r3	!,
	mov.w	.L476,r0	!,
	and	r2,r3	! opcode, tmp1575
	cmp/eq	r0,r3	!, tmp1575
	bf	.L587		!
.L211:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:28:            (opcode&0xf1c0u)==0x41c0u)return HOT_CONTROL;
	bra	.L22	!
	mov	#5,r5	!, kind
	.align 1
.L161:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:16:         return (((opcode>>6)&7u)-3u<=1u)?HOT_NONE:HOT_MOVE;
	mov	r2,r0	! opcode, tmp1520
	shlr2	r0	!, tmp1520
	shlr2	r0	!, tmp1520
	shlr2	r0	!, tmp1520
	and	#7,r0	!, tmp1523
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:16:         return (((opcode>>6)&7u)-3u<=1u)?HOT_NONE:HOT_MOVE;
	add	#-3,r0	!, tmp1524
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:16:         return (((opcode>>6)&7u)-3u<=1u)?HOT_NONE:HOT_MOVE;
	mov	#1,r3	!, tmp1525
	cmp/hi	r3,r0	! tmp1525, tmp1524
	bf	.L587		!
	bra	.L22	!
	mov	#7,r5	!, kind
	.align 1
.L156:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:22:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	mov.w	.L480,r6	!,
	tst	r6,r2	!, opcode
	bf	.L587		!
	bra	.L22	!
	mov	#2,r5	!, kind
	.align 1
.L162:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	mov.w	.L478,r5	!,
	mov	#-64,r3	!, tmp1527
	and	r2,r3	! opcode, tmp1530
	cmp/eq	r5,r3	!, tmp1530
	bt	.L590		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	mov.w	.L479,r7	!,
	mov.w	.L480,r3	!,
	and	r2,r7	! opcode, tmp1536
	cmp/eq	r3,r7	! tmp1535, tmp1536
	bf	.L724		!
.L590:
	bra	.L203	!
	mov	#8,r5	!, kind
.L724:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:19:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	mov.w	.L481,r3	!,
	mov.w	.L482,r7	!,
	and	r2,r3	! opcode, tmp1542
	cmp/eq	r7,r3	! tmp1541, tmp1542
	bf.s	.L587		!
	mov	r2,r0	! opcode, tmp1547
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:19:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	mov.w	.L483,r3	!,
	and	#192,r0	!, tmp1547
	cmp/eq	r3,r0	! tmp1546, tmp1547
	bf	.L727		!
.L587:
	bra	.L762	!
	mov.l	r12,@(8,r15)	! opcode, %sfp
.L727:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:19:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	bra	.L22	!
	mov	#9,r5	!, kind
	.align 1
.L414:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov	r6,r0	! sp,
	tst	#1,r0	!,
	bf	.L592		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.l	.L484,r2	!, _488
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.w	.L485,r5	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	add	r6,r2	! sp, _488
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	cmp/hi	r5,r2	!, _488
	bt	.L592		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:206:             const u16 *word=&board.ram[(sp-0x184000u)>>1];
	mov.w	.L486,r7	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:206:             const u16 *word=&board.ram[(sp-0x184000u)>>1];
	shlr	r2		! _108
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:206:             const u16 *word=&board.ram[(sp-0x184000u)>>1];
	add	r7,r2	!, tmp1246
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:207:             next=((u32)word[0]<<16)|word[1];
	mov.l	.L487,r7	!, tmp1249
	add	r2,r2	! tmp1247
	add	r7,r2	! tmp1249, tmp1248
	mov.w	@(2,r2),r0	!, tmp1248,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:207:             next=((u32)word[0]<<16)|word[1];
	mov.w	@r2,r2	! MEM[(const u16 *)&board].ram,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:207:             next=((u32)word[0]<<16)|word[1];
	extu.w	r0,r14	!, MEM[(const u16 *)word_365 + 2B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:207:             next=((u32)word[0]<<16)|word[1];
	shll16	r2	!, tmp1258
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:207:             next=((u32)word[0]<<16)|word[1];
	or	r2,r14		! tmp1258, target
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L490,r2	!,
	cmp/hs	r14,r2	! target,
	bf	.L592		!
	mov	r14,r2	! target, tmp1733
	shlr	r2		! tmp1733
	bt	.L592		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:209:             cpu.a_regs[7].l=sp+4u;cost=16;
	add	#4,r6	!, sp
	mov.l	r6,@(60,r10)	! sp, cpu.a_regs[7].l
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:95:         unsigned valid=0;
	mov	#0,r4	!, last_valid
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:209:             cpu.a_regs[7].l=sp+4u;cost=16;
	bra	.L92	!
	mov	#16,r7	!, cost
	.align 1
.L214:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:211:             unsigned condition=(opcode>>8)&15u;
	shlr8	r0	!, tmp1276
	and	#15,r0	!, tmp1276
	mov.l	r0,@(16,r15)	! tmp1276, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:212:             unsigned wide=kind==HOT_DBCC || !(opcode&255u);
	mov	r5,r0	! kind,
	cmp/eq	#6,r0	!,
	bt.s	.L593		!
	extu.b	r12,r2	! opcode, opcode
	tst	r2,r2	! opcode
	bf.s	.L723		!
	exts.b	r12,r2	! opcode, displacement
.L593:
	bra	.L123
	nop	!
.L723:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:94:         u32 next=pc+2u,next_fault=fault;
	mov	r14,r3	! target, next
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:212:             unsigned wide=kind==HOT_DBCC || !(opcode&255u);
	mov	#0,r6	!, _1099
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:230:             }else if(condition==1u){
	mov.l	@(16,r15),r0	! %sfp,
.L773:
	cmp/eq	#1,r0	!,
	bf	.L722		!
	bra	.L417	!
	add	r2,r14	! displacement, target
.L722:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:83:     return truth[condition][cpu.sr&15u];
	mov.w	@(8,r1),r0	!, tmp1660,
	mov	#15,r5	!,
	mov	r0,r7	!, cpu.sr
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:83:     return truth[condition][cpu.sr&15u];
	mov.l	@(16,r15),r0	! %sfp, tmp1345
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:83:     return truth[condition][cpu.sr&15u];
	and	r5,r7	!, tmp1344
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:83:     return truth[condition][cpu.sr&15u];
	mov.l	.L489,r5	!, tmp1339
	shll2	r0	!, tmp1345
	shll2	r0	!, tmp1345
	add	r5,r0	! tmp1339, tmp1346
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:236:             }else if(native_hot_condition(condition)){
	mov.b	@(r0,r7),r7	! truth, tmp1348
	tst	r7,r7	! tmp1348
	bf	.L721		!
	bra	.L130	!
	tst	r6,r6	! _1099
.L721:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:237:                 next=pc+2u+(u32)displacement;
	add	r2,r14	! displacement, target
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r14,r2	! target, tmp1729
	shlr	r2		! tmp1729
	bt	.L592		!
	mov.l	.L490,r3	!, tmp1790
	cmp/hs	r14,r3	! tmp1791, tmp1790
	bt	.L602		!
.L592:
	bra	.L757	!
	tst	r11,r11	! retired
.L602:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:239:                 cost=10;
	mov	#10,r7	!, cost
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:95:         unsigned valid=0;
	bra	.L92	!
	mov	#0,r4	!, last_valid
	.align 1
.L471:
	.short	-3848
.L472:
	.short	20680
.L473:
	.short	20085
.L474:
	.short	20096
.L479:
	.short	-3648
.L476:
	.short	16832
.L480:
	.short	256
.L478:
	.short	2048
.L481:
	.short	-256
.L482:
	.short	3072
.L483:
	.short	192
.L485:
	.short	16380
.L486:
	.short	16400
.L491:
	.align 2
.L484:
	.long	-1589248
.L487:
	.long	_board
.L490:
	.long	786430
.L489:
	.long	_truth.6833
	.align 1
.L403:
	mov.w	.L492,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:112:                     size=mode==0u?4u:1u;
	tst	r0,r0	!
	bt.s	.L720		!
	and	r12,r3	! opcode, _1075
	bra	.L34	!
	tst	r3,r3	! _1075
.L720:
	mov	#4,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:113:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	tst	r3,r3	! _1075
	bf.s	.L719		!
	mov.l	r0,@(28,r15)	!, %sfp
	bra	.L35
	nop	!
.L719:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:113:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov	r12,r0	! opcode, tmp852
	shlr8	r0	!, tmp852
	shlr	r0		! tmp852
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:113:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	and	#7,r0	!, tmp856
	shll2	r0	!, tmp856
	mov.l	@(r0,r10),r0	! cpu.d_regs[_18].l,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:113:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov	#6,r7	!, cost
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:113:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov.l	r0,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:127:             if(mode==0u)value=cpu.d_regs[reg].l;
	mov	r2,r0	! reg, tmp859
	mov.l	@(20,r15),r2	! %sfp,
	shll2	r0	!, tmp859
	mov.l	@(r0,r10),r3	! cpu.d_regs[reg_286].l, high
	mov	#0,r0	!,
	mov.l	r0,@(44,r15)	!, %sfp
	mov.l	r2,@(36,r15)	!, %sfp
.L36:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:128:             else if(mode==1u)value=cpu.a_regs[reg].l;
	mov	r3,r6	! high, prephitmp_1095
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:160:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.l	.L493,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:159:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov	#-1,r2	!, _1238
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:160:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	bra	.L76	!
	mov.l	r0,@(40,r15)	!, %sfp
	.align 1
.L46:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:128:             else if(mode==1u)value=cpu.a_regs[reg].l;
	bt	.L718		!
	bra	.L186	!
	mov	#0,r3	!,
.L718:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:128:             else if(mode==1u)value=cpu.a_regs[reg].l;
	shll2	r2	!, tmp1769
	add	r10,r2	! tmp1658, tmp1770
	mov.l	@(32,r2),r3	! cpu.a_regs[reg_286].l, high
	mov	#0,r2	!,
	mov.l	r2,@(32,r15)	!, %sfp
	mov	#4,r7	!, cost
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:159:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	@(28,r15),r0	! %sfp,
	cmp/eq	#2,r0	!,
.L759:
	bf.s	.L717		!
	mov	#0,r0	!,
	bra	.L86	!
	mov.l	@(20,r15),r2	! %sfp,
.L717:
	mov.l	@(20,r15),r2	! %sfp,
	mov.l	r0,@(44,r15)	!, %sfp
	bra	.L36	!
	mov.l	r2,@(36,r15)	!, %sfp
	.align 1
.L182:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:119:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov.l	r0,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:120:                     unsigned bytes=size==4u?4u:2u;
	bra	.L40	!
	mov	#2,r7	!, _240
	.align 1
.L118:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_routines.inc:45:     cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
	bra	.L763	!
	mov.w	r0,@(8,r1)	! prephitmp_164,, tmp1660
	.align 1
.L409:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:163:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	mov	r12,r0	! opcode, tmp1072
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:163:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	shlr2	r3	!, tmp1069
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:163:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	shlr8	r0	!, tmp1072
	shlr	r0		! tmp1072
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:163:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	shlr2	r3	!, tmp1069
	shlr2	r3	!, tmp1069
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:163:                 unsigned dmode=(opcode>>6)&7u,dreg=(opcode>>9)&7u;
	and	#7,r0	!, tmp1072
	mov.l	r0,@(32,r15)	! tmp1072, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:164:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov	r3,r0	! tmp1069,
	mov	#7,r5	!, _433
	tst	#7,r0	!,
	bt.s	.L716		!
	and	r3,r5	! tmp1069, _433
	bra	.L88	!
	mov	r5,r0	! _433,
.L716:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:164:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov.l	@(32,r15),r0	! %sfp, tmp1076
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:164:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	not	r2,r2	! _1238, tmp1081
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:164:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	shll2	r0	!, tmp1076
	add	r10,r0	! tmp1658, tmp1077
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:164:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov.l	@r0,r3	! cpu.d_regs[dreg_335].l, cpu.d_regs[dreg_335].l
	and	r3,r2	! cpu.d_regs[dreg_335].l, tmp1082
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:164:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	or	r6,r2		! prephitmp_1095, tmp1084
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:164:                 if(dmode==0u)cpu.d_regs[dreg].l=(cpu.d_regs[dreg].l&~mask)|value;
	mov.l	r2,@r0	! tmp1084, cpu.d_regs[dreg_335].l
.L89:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:183:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	tst	r6,r6	! prephitmp_1095
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:183:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	mov.l	.L494,r2	!, tmp1191
	mov.w	@(8,r1),r0	!, tmp1660, cpu.sr
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:183:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	bf.s	.L715		!
	and	r2,r0	! tmp1191, prephitmp_947
	bra	.L109	!
	or	#4,r0		!, prephitmp_947
.L715:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:183:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	mov.l	@(40,r15),r2	! %sfp,
	tst	r6,r2	! prephitmp_1095,
	bt	.L110		!
	or	#8,r0		!, prephitmp_947
.L110:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:183:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	mov.l	@(36,r15),r3	! %sfp,
.L771:
	mov.w	r0,@(8,r1)	! prephitmp_947,, tmp1660
	mov.l	@(44,r15),r4	! %sfp, last_valid
	bra	.L92	!
	mov.l	r3,@(20,r15)	!, %sfp
	.align 1
.L25:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:106:                 if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
	bt.s	.L781		!
	mov.l	@(32,r15),r0	! %sfp, tmp1780
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:106:                 if((dmode!=0u && dmode!=1u && dmode!=2u && dmode!=5u &&
	cmp/eq	#7,r0	!,
	bf	.L603		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:107:                     !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
	mov	r12,r3	! opcode, tmp823
	shlr8	r3	!, tmp823
	shlr	r3		! tmp823
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:107:                     !(dmode==7u && ((opcode>>9)&7u)==1u)) ||
	mov	r3,r0	! tmp826,
	and	#7,r0	!,
	cmp/eq	#1,r0	!,
	bf.s	.L603		!
	mov.l	@(32,r15),r0	! %sfp, tmp1780
.L781:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:108:                    (size==1u && (dmode==1u || mode==1u)))break;
	cmp/eq	#1,r0	!, tmp1780
	bt.s	.L603		!
	mov.l	@(16,r15),r0	! %sfp, tmp1781
	cmp/eq	#1,r0	!, tmp1781
	bt.s	.L603		!
	mov	#1,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:99:             u32 source=0,value;
	mov	#0,r3	!,
	mov.l	r3,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:96:         int cost=4;
	mov	#4,r7	!, cost
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:102:                 size=top==1u?1u:top==3u?2u:4u;
	mov.l	r0,@(28,r15)	!, %sfp
.L610:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:127:             if(mode==0u)value=cpu.d_regs[reg].l;
	bra	.L764	!
	mov.l	@(16,r15),r0	! %sfp,
	.align 1
.L492:
	.short	256
.L495:
	.align 2
.L493:
	.long	-2147483648
.L494:
	.long	65520
	.align 1
.L123:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L502,r2	!,
	cmp/hs	r13,r2	! pc,
	bf	.L603		!
	mov	r13,r2	! pc, tmp1708
	shlr	r2		! tmp1708
	bt	.L603		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:216:                 displacement=(s16)m68k_rom_word(program+pc+2u);next=pc+4u;
	mov.l	@(24,r15),r3	! %sfp, _121
	add	r14,r3	! target, _121
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	mov	r3,r0	! _121,
	tst	#1,r0	!,
	bf	.L714		!
	bra	.L418	!
	mov.w	@r3,r2	! MEM[(const M68kRomWord * {ref-all})_121], prephitmp_166
.L714:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r3,r2	! MEM[(const u8 *)_121],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r3),r0	!, _121,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_121], tmp1731
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r3	! MEM[(const u8 *)_121 + 1B], MEM[(const u8 *)_121 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1731, tmp1732
	or	r3,r2		! MEM[(const u8 *)_121 + 1B], tmp1290
	exts.w	r2,r2	! tmp1290, prephitmp_166
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:218:             if(kind==HOT_DBCC){
	mov	r5,r0	! kind,
.L774:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:216:                 displacement=(s16)m68k_rom_word(program+pc+2u);next=pc+4u;
	mov	r13,r3	! pc, next
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:218:             if(kind==HOT_DBCC){
	cmp/eq	#6,r0	!,
	bt.s	.L713		!
	add	#4,r3	!, next
	bra	.L127	!
	mov	#1,r6	!, _1099
.L713:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:83:     return truth[condition][cpu.sr&15u];
	mov.w	@(8,r1),r0	!, tmp1660,
	mov	#15,r5	!,
	mov	r0,r6	!, cpu.sr
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:83:     return truth[condition][cpu.sr&15u];
	mov.l	@(16,r15),r0	! %sfp, tmp1298
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:83:     return truth[condition][cpu.sr&15u];
	and	r5,r6	!, tmp1297
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:83:     return truth[condition][cpu.sr&15u];
	mov.l	.L497,r7	!, tmp1292
	shll2	r0	!, tmp1298
	shll2	r0	!, tmp1298
	add	r7,r0	! tmp1292, tmp1299
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:219:                 if(native_hot_condition(condition))cost=12;
	mov.b	@(r0,r6),r7	! truth, tmp1301
	tst	r7,r7	! tmp1301
	bt	.L712		!
	bra	.L191	!
	mov	r3,r14	! next, target
.L712:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:222:                     u16 count=(u16)(cpu.d_regs[reg].w-1u);
	mov	r12,r0	! opcode,
	and	#7,r0	!,
	shll2	r0	!,
	mov	r10,r7	! tmp1658, tmp1306
	add	r0,r7	! tmp1659, tmp1306
	mov	r0,r5	!, tmp1659
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:222:                     u16 count=(u16)(cpu.d_regs[reg].w-1u);
	mov.w	@(2,r7),r0	!, tmp1306,
	mov	r0,r7	!, cpu.d_regs[reg_377].D.1500.w
	add	#-1,r7	!, tmp1309
	extu.w	r7,r6	! tmp1309, count
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:223:                     if(count!=0xffffu){
	mov.l	.L509,r7	!,
	cmp/eq	r7,r6	!, count
	bf	.L711		!
	bra	.L192	!
	mov	#14,r7	!, cost
.L711:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:224:                         next=pc+2u+(u32)displacement;
	mov	r2,r3	! prephitmp_166, next
	add	r14,r3	! target, next
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r3,r2	! next, tmp1730
	shlr	r2		! tmp1730
	bt	.L603		!
	mov.l	.L500,r0	!,
	cmp/hs	r3,r0	! next,
	bf	.L603		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:226:                         cost=10;
	mov	#10,r7	!, cost
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:228:                     cpu.d_regs[reg].w=count;
	add	r10,r5	! tmp1658, tmp1322
.L775:
	mov	r6,r0	!,
	mov.w	r0,@(2,r5)	!,, tmp1322
	mov	r3,r14	! next, target
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:95:         unsigned valid=0;
	bra	.L92	!
	mov	#0,r4	!, last_valid
	.align 1
.L34:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:113:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	bt	.L710		!
	bra	.L178	!
	mov	r12,r0	! opcode, tmp1647
.L710:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:112:                     size=mode==0u?4u:1u;
	mov	#1,r0	!,
	mov.l	r0,@(28,r15)	!, %sfp
.L35:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L500,r3	!,
	cmp/hs	r14,r3	! target,
	bf	.L603		!
	mov	r14,r3	! target, tmp1777
	shlr	r3		! tmp1777
	bf	.L614		!
.L603:
	bra	.L757	!
	tst	r11,r11	! retired
.L614:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:116:                         source=m68k_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov.l	@(24,r15),r0	! %sfp, _20
	add	r14,r0	! target, _20
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _20
	bf	.L709		!
	bra	.L419	!
	mov.w	@r0,r3	! MEM[(const M68kRomWord * {ref-all})_20],
.L709:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r3	! MEM[(const u8 *)_20],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _20, MEM[(const u8 *)_20 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r3,r3	! MEM[(const u8 *)_20], tmp1775
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r7	! MEM[(const u8 *)_20 + 1B], MEM[(const u8 *)_20 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r3,r3	! tmp1775, tmp1776
	or	r7,r3		! MEM[(const u8 *)_20 + 1B], _399
.L38:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:116:                         source=m68k_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov.l	@(16,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:116:                         source=m68k_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	extu.b	r3,r3	! _399,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:116:                         source=m68k_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov	r13,r14	! pc, target
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:116:                         source=m68k_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	mov.l	r3,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:116:                         source=m68k_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	tst	r0,r0	!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:116:                         source=m68k_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	add	#4,r14	!, target
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:116:                         source=m68k_rom_word(program+next)&255u;next+=2u;cost=mode==0u?10:8;
	bf.s	.L610		!
	mov	#8,r7	!, cost
	bra	.L39	!
	mov	#10,r7	!, cost
	.align 1
.L410:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:191:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	and	r0,r4	! tmp1202, _89
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:191:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov.l	@(16,r15),r0	! %sfp,
	tst	r0,r0	!
	bt.s	.L112		!
	mov	#31,r3	!, _253
	mov	#7,r3	!, _253
.L112:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:191:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov.l	@(32,r15),r2	! %sfp,
	and	r2,r3	!, tmp1204
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:191:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov.l	.L501,r2	!, tmp1203
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:191:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	shll2	r3	!, tmp1205
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:191:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov	r3,r0	! tmp1205,
	mov.l	@(r0,r2),r2	! bits, tmp1208
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:191:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	tst	r2,r6	! tmp1208, prephitmp_1095
	bf	.L113		!
	mov	#4,r2	!,
	or	r2,r4		!, _89
.L113:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:191:                 cpu.sr=(u16)((cpu.sr&~4u)|((value&bits[source&(mode==0u?31u:7u)])?0u:4u));
	mov.l	@(36,r15),r2	! %sfp,
	mov	r4,r0	!,
	mov.w	r0,@(8,r1)	!,, tmp1660
	mov.l	@(44,r15),r4	! %sfp, last_valid
	bra	.L92	!
	mov.l	r2,@(20,r15)	!, %sfp
	.align 1
.L50:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:138:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	cmp/eq	#2,r0	!,
	bf.s	.L708		!
	mov	#1,r0	!, tmp950
	bra	.L420	!
	shll2	r2	!, tmp1763
.L708:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:139:                 else if(mode==5u || mode==6u){
	mov.l	@(16,r15),r6	! %sfp, tmp949
	add	#-5,r6	!, tmp949
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:139:                 else if(mode==5u || mode==6u){
	cmp/hi	r0,r6	! tmp950, tmp949
	bt	.L707		!
	bra	.L421	!
	mov	r14,r3	! target, tmp1762
.L707:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:150:                 }else if(mode==7u && reg==1u){
	mov	r2,r0	! reg, tmp1784
	cmp/eq	#1,r0	!, tmp1784
	bf	.L615		!
	tst	r3,r3	! _31
	bt	.L615		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r14,r2	! target, tmp1755
	shlr	r2		! tmp1755
	bt	.L615		!
	mov.l	.L502,r0	!,
	cmp/hs	r14,r0	! target,
	bf.s	.L615		!
	mov.l	@(24,r15),r0	! %sfp, _54
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:152:                     address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	add	r14,r0	! target, _54
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _54
	bf	.L706		!
	bra	.L422	!
	mov.w	@r0,r2	! MEM[(const M68kRomWord * {ref-all})_54],
.L706:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r2	! MEM[(const u8 *)_54],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _54, MEM[(const u8 *)_54 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_54], tmp1753
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_54 + 1B], MEM[(const u8 *)_54 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1753, tmp1754
	or	r0,r2		! MEM[(const u8 *)_54 + 1B], _456
.L67:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:152:                     address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	mov	r2,r3	! _456, _56
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:152:                     address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	mov.l	@(24,r15),r2	! %sfp,
	mov	r14,r0	! target, tmp1010
	add	#2,r0	!, tmp1010
	add	r2,r0	!, _58
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _58
	bf.s	.L705		!
	shll16	r3	!, _56
	bra	.L423	!
	mov.w	@r0,r2	! MEM[(const M68kRomWord * {ref-all})_58],
.L705:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r2	! MEM[(const u8 *)_58],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _58, MEM[(const u8 *)_58 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_58], tmp1751
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_58 + 1B], MEM[(const u8 *)_58 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1751, tmp1752
	or	r0,r2		! MEM[(const u8 *)_58 + 1B], _451
.L69:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:153:                     next+=4u;next_fault+=4u;cost+=12;
	add	#4,r14	!, target
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:152:                     address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	mov	r2,r6	! _451, address
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:153:                     next+=4u;next_fault+=4u;cost+=12;
	mov.l	r14,@(40,r15)	! target, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:152:                     address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	or	r3,r6		! _56, address
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:153:                     next+=4u;next_fault+=4u;cost+=12;
	add	#12,r7	!, cost
	.align 2
.L58:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:155:                 if(size==4u)cost+=4;
	mov.l	@(28,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	bf.s	.L704		!
	cmp/eq	#1,r0	!,
	bra	.L424	!
	add	#4,r7	!, cost
.L704:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:39:     return (size==1u || !(address&1u)) &&
	bt	.L703		!
	bra	.L765	!
	mov	r6,r0	! address,
.L703:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L503,r2	!, tmp1645
	cmp/hi	r2,r6	! tmp1645, address
	bt	.L647		!
	bra	.L766	!
	mov.l	@(24,r15),r0	! %sfp,
.L647:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L504,r3	!, _851
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.w	.L505,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	add	r6,r3	! address, _851
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	cmp/hi	r2,r3	! tmp1657, _851
	bf	.L74		!
.L615:
	bra	.L757	!
	tst	r11,r11	! retired
.L74:
	mov.w	.L506,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:49:     const u16 *word=&board.ram[(address-0x184000u)>>1];
	shlr	r3		! _711
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:50:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	mov.l	@(28,r15),r0	! %sfp,
	add	r3,r2	! _711, tmp1051
	mov.l	.L507,r3	!, tmp1050
	add	r2,r2	! tmp1052
	cmp/eq	#1,r0	!,
	add	r3,r2	! tmp1050, tmp1053
	mov.w	@r2,r3	! MEM[(const u16 *)&board].ram,
	bf.s	.L784		!
	extu.w	r3,r3	! tmp1054, pretmp_897
	bra	.L425	!
	mov	r6,r0	! address,
.L784:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:51:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	cmp/eq	#2,r0	!,
	bf	.L650		!
	bra	.L767	!
	mov	#1,r0	!,
.L650:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:51:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	mov.w	@(2,r2),r0	!, tmp1053,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:51:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	shll16	r3	!, tmp1065
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:51:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	extu.w	r0,r2	!, MEM[(const u16 *)word_712 + 2B]
.L399:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:102:                 size=top==1u?1u:top==3u?2u:4u;
	mov	#1,r0	!,
	mov.l	r14,@(36,r15)	! target, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:51:     return size==2u?word[0]:((u32)word[0]<<16)|word[1];
	or	r2,r3		! MEM[(const u16 *)word_712 + 2B], high
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:102:                 size=top==1u?1u:top==3u?2u:4u;
	mov.l	@(40,r15),r14	! %sfp, target
	bra	.L36	!
	mov.l	r0,@(44,r15)	!, %sfp
	.align 1
.L115:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:197:                 cpu.sr=(u16)((cpu.sr&~15u)|flags);
	bra	.L768	!
	mov	#-16,r2	!, tmp1223
	.align 1
.L86:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:159:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov	#0,r0	!,
	mov.l	r0,@(44,r15)	!, %sfp
	extu.w	r3,r6	! high, prephitmp_1095
	mov.l	r2,@(36,r15)	!, %sfp
.L175:
	mov	#2,r0	!,
	mov.l	r0,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:160:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.l	.L508,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:159:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	.L509,r2	!, _1238
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:160:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	bra	.L76	!
	mov.l	r0,@(40,r15)	!, %sfp
	.align 1
.L416:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L155	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_179], opcode
	.align 1
.L26:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:102:                 size=top==1u?1u:top==3u?2u:4u;
	bra	.L27	!
	mov.l	r0,@(28,r15)	!, %sfp
	.align 1
.L505:
	.short	16383
.L506:
	.short	16400
.L510:
	.align 2
.L502:
	.long	786428
.L497:
	.long	_truth.6833
.L509:
	.long	65535
.L500:
	.long	786430
.L501:
	.long	_bits.6869
.L503:
	.long	786431
.L504:
	.long	-1589248
.L507:
	.long	_board
.L508:
	.long	32768
	.align 1
.L415:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:242:             unsigned mode=(opcode>>3)&7u,reg=opcode&7u;
	shlr2	r0	!, tmp1360
	shlr	r0		! tmp1360
	mov	#7,r2	!, _278
	and	r0,r2	! tmp1360, _278
	mov	r12,r0	! opcode,
	and	#7,r0	!,
	mov.l	r0,@(16,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:246:             if(mode==2u){address=cpu.a_regs[reg].l;index=0;}
	mov	r2,r0	! _278,
	cmp/eq	#2,r0	!,
	bf.s	.L699		!
	mov	r2,r7	! _278, tmp1369
	bra	.L426	!
	mov.l	@(16,r15),r3	! %sfp, tmp1727
.L699:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:248:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	add	#-5,r7	!, tmp1369
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:248:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	mov	#2,r3	!, tmp1227
	cmp/hi	r3,r7	! tmp1227, tmp1369
	bt	.L625		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:248:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	cmp/eq	#7,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:248:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	mov.l	@(16,r15),r0	! %sfp,
	mov	#3,r7	!, tmp1243
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:248:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	movt	r3		! _137
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:248:                 if((mode!=5u && mode!=6u && mode!=7u) || (mode==7u && reg>3u))break;
	cmp/hi	r7,r0	! tmp1243,
	bf.s	.L785		!
	tst	r3,r3	! _137
	bf	.L625		!
.L785:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:249:                 unsigned bytes=mode==7u && reg==1u?6u:4u;
	mov	r3,r6	! _137,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:249:                 unsigned bytes=mode==7u && reg==1u?6u:4u;
	cmp/eq	#1,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:249:                 unsigned bytes=mode==7u && reg==1u?6u:4u;
	movt	r7		! tmp1726
	and	r7,r6	! tmp1726,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:249:                 unsigned bytes=mode==7u && reg==1u?6u:4u;
	tst	r7,r3	! tmp1726, _137
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:249:                 unsigned bytes=mode==7u && reg==1u?6u:4u;
	mov.l	r6,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:249:                 unsigned bytes=mode==7u && reg==1u?6u:4u;
	bf.s	.L136		!
	mov	#6,r7	!, _259
	mov	#4,r7	!, _259
.L136:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r13,r0	! pc,
	tst	#1,r0	!,
	bf	.L625		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L511,r6	!, tmp1381
	sub	r7,r6	! _259, tmp1381
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	cmp/hi	r6,r13	! tmp1381, pc
	bt	.L625		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:251:                 u16 ext=m68k_rom_word(program+pc+2u);
	mov.l	@(24,r15),r6	! %sfp,
	add	r14,r6	! target,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	mov	r6,r0	!,
	tst	#1,r0	!,
	bf.s	.L698		!
	mov.l	r6,@(36,r15)	!, %sfp
	bra	.L427	!
	mov.w	@r6,r6	! MEM[(const M68kRomWord * {ref-all})_143],
.L698:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.l	@(36,r15),r6	! %sfp,
	mov.b	@r6,r0	! MEM[(const u8 *)_143],
	mov	#32,r6	!,
	add	r15,r6	!,
	mov.b	r0,@r6	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov	#36,r6	!,
	mov.l	@(36,r15),r0	! %sfp,
	add	r15,r6	!,
	mov.b	@(1,r0),r0	!,,
	mov.b	r0,@r6	!, %sfp
	mov	#38,r6	!,
	extu.b	r0,r0	!,
	add	r15,r6	!,
	mov.w	r0,@r6	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov	#32,r0	!,
	mov.b	@(r0,r15),r6	! %sfp,
	extu.b	r6,r0	!, tmp1724
	swap.b	r0,r6	! tmp1724, tmp1725
	mov	#38,r0	!,
	mov.w	@(r0,r15),r0	! %sfp,
	or	r0,r6		!, _515
.L138:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:252:                 next=pc+bytes;
	add	r13,r7	! pc, _259
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:253:                 if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	mov	r2,r0	! _278,
	cmp/eq	#5,r0	!,
	bf.s	.L697		!
	mov.l	r7,@(32,r15)	! _259, %sfp
	bra	.L428	!
	exts.w	r6,r3	! _515, _515
.L697:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:254:                 else if(mode==7u && reg==0u){address=(u32)(s32)(s16)ext;index=3;}
	mov.l	@(16,r15),r0	! %sfp,
	tst	r0,r0	!
	bf.s	.L628		!
	tst	r3,r3	! _137
	bf	.L696		!
.L628:
	bra	.L140	!
	mov.l	@(28,r15),r7	! %sfp,
.L696:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:254:                 else if(mode==7u && reg==0u){address=(u32)(s32)(s16)ext;index=3;}
	exts.w	r6,r3	! _515, address
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:254:                 else if(mode==7u && reg==0u){address=(u32)(s32)(s16)ext;index=3;}
	mov	#3,r5	!, kind
	.align 2
.L134:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:268:             if(!lea){
	mov.w	.L512,r6	!,
	mov.w	.L513,r7	!,
	and	r12,r6	! opcode, tmp1436
	extu.w	r6,r6	! tmp1436, tmp1440
	cmp/eq	r7,r6	!, tmp1440
	bf	.L695		!
	bra	.L149	!
	mov	r12,r0	! opcode, tmp1636
.L695:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r3,r6	! address, tmp1715
	shlr	r6		! tmp1715
	bt	.L625		!
	mov.l	.L514,r0	!,
	cmp/hs	r3,r0	! address,
	bt	.L634		!
.L625:
	bra	.L757	!
	tst	r11,r11	! retired
.L634:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:270:                 if(call){
	mov.l	.L515,r6	!, tmp1451
	mov.w	.L516,r7	!,
	and	r12,r6	! opcode, tmp1455
	cmp/eq	r7,r6	!, tmp1455
	bf.s	.L694		!
	mov	r5,r0	! kind,
	bra	.L429	!
	mov.l	@(60,r10),r6	! cpu.a_regs[7].l, _167
.L694:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:281:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.l	.L517,r7	!, tmp1654
	mov.b	@(r0,r7),r7	! jump_cost,
	extu.b	r7,r7	! tmp1655, cost
.L174:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:282:             next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	mov	r2,r0	! _278,
	cmp/eq	#7,r0	!,
	bf	.L151		!
	bra	.L430	!
	mov.l	@(16,r15),r0	! %sfp,
.L151:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:282:             next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	mov.l	r14,@(20,r15)	! target, %sfp
.L777:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:283:             valid=1;
	mov	#1,r4	!, last_valid
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:282:             next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	mov	r3,r14	! address, target
.L641:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:287:         pc=next;remaining-=cost;++retired;
	bra	.L769	!
	sub	r7,r8	! cost, remaining
	.align 1
.L88:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:165:                 else if(dmode==1u)cpu.a_regs[dreg].l=size==2u?(u32)(s32)(s16)value:value;
	cmp/eq	#1,r0	!,
	bf.s	.L692		!
	cmp/eq	#7,r0	!,
	bra	.L431	!
	mov.l	@(28,r15),r0	! %sfp,
.L692:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:168:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	bf	.L633		!
	mov.l	@(16,r15),r3	! %sfp, tmp1787
	mov	#1,r2	!, tmp1786
	cmp/hs	r3,r2	! tmp1787, tmp1786
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:168:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	mov	r14,r2	! target,
	add	#4,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:168:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	bt.s	.L97		!
	mov.l	r2,@(36,r15)	!, %sfp
.L633:
	bra	.L213	!
	mov	r14,r3	! target,
.L97:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L518,r0	!,
	cmp/hs	r14,r0	! target,
	bf	.L635		!
	mov	r14,r2	! target, tmp1738
	shlr	r2		! tmp1738
	bt.s	.L635		!
	mov.l	@(24,r15),r0	! %sfp, _77
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:176:                         address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	add	r14,r0	! target, _77
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _77
	bf	.L690		!
	bra	.L432	!
	mov.w	@r0,r2	! MEM[(const M68kRomWord * {ref-all})_77],
.L690:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r2	! MEM[(const u8 *)_77],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _77, MEM[(const u8 *)_77 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_77], tmp1736
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_77 + 1B], MEM[(const u8 *)_77 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1736, tmp1737
	or	r0,r2		! MEM[(const u8 *)_77 + 1B], _477
.L101:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:176:                         address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	mov	r2,r3	! _477, _79
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:176:                         address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	mov.l	@(24,r15),r2	! %sfp,
	mov	r14,r0	! target, tmp1143
	add	#2,r0	!, tmp1143
	add	r2,r0	!, _81
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _81
	bf.s	.L689		!
	shll16	r3	!, _79
	bra	.L433	!
	mov.w	@r0,r2	! MEM[(const M68kRomWord * {ref-all})_81],
.L689:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r2	! MEM[(const u8 *)_81],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _81, MEM[(const u8 *)_81 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_81], tmp1734
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_81 + 1B], MEM[(const u8 *)_81 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1734, tmp1735
	or	r0,r2		! MEM[(const u8 *)_81 + 1B], _472
.L103:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:176:                         address=((u32)m68k_rom_word(program+next)<<16)|m68k_rom_word(program+next+2u);
	or	r3,r2		! _79, _472
	mov.l	r2,@(16,r15)	! _472, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:177:                         next+=4u;cost+=12;
	add	#4,r14	!, target
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:177:                         next+=4u;cost+=12;
	add	#12,r7	!, cost
.L96:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:179:                     if(size==4u)cost+=4;
	mov.l	@(28,r15),r0	! %sfp,
	cmp/eq	#4,r0	!,
	bf.s	.L688		!
	cmp/eq	#1,r0	!,
	bra	.L434	!
	add	#4,r7	!, cost
.L688:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:39:     return (size==1u || !(address&1u)) &&
	bt	.L687		!
	bra	.L770	!
	mov.l	@(16,r15),r0	! %sfp,
.L687:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	@(16,r15),r0	! %sfp,
	mov.l	.L519,r2	!, _1132
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.w	.L520,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	add	r0,r2	!, _1132
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	cmp/hi	r3,r2	! tmp1622, _1132
	bf	.L644		!
.L635:
	bra	.L757	!
	tst	r11,r11	! retired
.L644:
	mov.w	.L521,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:222:     u16 *word=&board.ram[(address-0x184000u)>>1];
	shlr	r2		! _1130
	mov.l	.L522,r4	!, tmp1619
	add	r0,r2	!, tmp1617
	add	r2,r2	! tmp1618
	add	r2,r4	! tmp1618, tmp1619
	mov.w	@r4,r2	! MEM[(u16 *)&board].ram,
	extu.w	r6,r3	! prephitmp_1095, _1076
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	mov.l	@(16,r15),r0	! %sfp,
	extu.w	r2,r2	! tmp1620,
	tst	#1,r0	!,
	bf.s	.L686		!
	mov.l	r2,@(4,r15)	!, %sfp
	bra	.L435	!
	mov.l	@(4,r15),r0	! %sfp,
.L686:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	mov.w	.L523,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	extu.b	r3,r3	! _1076, _1076
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	mov.l	@(4,r15),r0	! %sfp,
	and	r0,r2	!, tmp1160
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	or	r3,r2		! _1076, tmp1165
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:224:         if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
	mov.w	r2,@r4	! tmp1165, MEM[(u16 *)&board].ram
.L108:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:183:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	mov	r5,r0	! _433,
	mov.l	@(36,r15),r2	! %sfp,
	cmp/eq	#1,r0	!,
	mov	#1,r4	!, last_valid
	bt.s	.L641		!
	mov.l	r2,@(20,r15)	!, %sfp
	mov	#1,r0	!,
	bra	.L89	!
	mov.l	r0,@(44,r15)	!, %sfp
	.align 1
.L404:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:119:                     unsigned bits=(opcode>>6)&3u;size=bits==0u?1u:bits==1u?2u:4u;
	mov.l	r0,@(28,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:120:                     unsigned bytes=size==4u?4u:2u;
	bra	.L40	!
	mov	#2,r7	!, _240
	.align 1
.L178:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:113:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	shlr8	r0	!, tmp1647
	shlr	r0		! tmp1647
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:113:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	and	#7,r0	!, tmp1651
	shll2	r0	!, tmp1651
	mov.l	@(r0,r10),r0	! cpu.d_regs[_866].l,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:113:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov	#4,r7	!, cost
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:113:                     if(opcode&0x100u){source=cpu.d_regs[(opcode>>9)&7u].l;cost=mode==0u?6:4;}
	mov.l	r0,@(32,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:112:                     size=mode==0u?4u:1u;
	mov	#1,r0	!,
	bra	.L31	!
	mov.l	r0,@(28,r15)	!, %sfp
	.align 1
.L512:
	.short	-3648
.L513:
	.short	16832
.L516:
	.short	20096
.L520:
	.short	16383
.L521:
	.short	16400
.L523:
	.short	-256
.L524:
	.align 2
.L511:
	.long	786432
.L514:
	.long	786430
.L515:
	.long	65472
.L517:
	.long	_jump_cost.6894
.L518:
	.long	786428
.L519:
	.long	-1589248
.L522:
	.long	_board
	.align 1
.L406:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:123:                     if(size==4u)source=(source<<16)|m68k_rom_word(program+next+2u);
	mov	r13,r0	! pc, tmp897
	add	#4,r0	!, tmp897
	add	r6,r0	!, _26
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _26
	bf.s	.L685		!
	shll16	r3	!, _24
	bra	.L436	!
	mov.w	@r0,r6	! MEM[(const M68kRomWord * {ref-all})_26],
.L685:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r7	! MEM[(const u8 *)_26],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _26, MEM[(const u8 *)_26 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r7,r7	! MEM[(const u8 *)_26], tmp1771
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r6	! MEM[(const u8 *)_26 + 1B], MEM[(const u8 *)_26 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r7,r7	! tmp1771, tmp1772
	or	r7,r6		! tmp1772, _348
.L45:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:124:                     next+=bytes;cost=(size==4u?8:4)+(size==4u && mode==0u?6:4);
	mov.l	@(16,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:123:                     if(size==4u)source=(source<<16)|m68k_rom_word(program+next+2u);
	or	r3,r6		! _24, _348
	mov.l	r6,@(32,r15)	! _348, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:124:                     next+=bytes;cost=(size==4u?8:4)+(size==4u && mode==0u?6:4);
	tst	r0,r0	!
	bf.s	.L747		!
	mov	#14,r7	!, cost
	bra	.L758	!
	mov	r2,r0	! reg, tmp908
.L747:
	bra	.L31	!
	mov	#12,r7	!, cost
	.align 1
.L405:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L42	!
	extu.w	r3,r3	! MEM[(const M68kRomWord * {ref-all})_23], _373
	.align 1
.L109:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:183:                 if(dmode!=1u)cpu.sr=(u16)((cpu.sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
	bra	.L771	!
	mov.l	@(36,r15),r3	! %sfp,
	.align 1
.L187:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	bra	.L772	!
	mov	r14,r0	! target,
	.align 1
.L420:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:138:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	add	r10,r2	! tmp1658, tmp1764
	mov.l	@(32,r2),r6	! cpu.a_regs[reg_286].l, address
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:138:                 if(mode==2u){address=cpu.a_regs[reg].l;cost+=4;}
	add	#4,r7	!, cost
	bra	.L58	!
	mov.l	r14,@(40,r15)	! target, %sfp
	.align 1
.L424:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:39:     return (size==1u || !(address&1u)) &&
	mov	r6,r0	! address,
.L765:
	tst	#1,r0	!,
	bf.s	.L645		!
	mov.l	@(28,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L525,r2	!, tmp1023
	sub	r0,r2	!, tmp1023
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	cmp/hi	r2,r6	! tmp1023, address
	bf.s	.L782		!
	mov.l	@(24,r15),r3	! %sfp, _1072
	bra	.L437
	nop	!
.L778:
	mov.l	@(24,r15),r3	! %sfp, _1072
.L782:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:45:         if(size==1u)return program[address];
	cmp/eq	#1,r0	!,
	bf.s	.L702		!
	add	r6,r3	! address, _1072
	bra	.L176	!
	mov.l	@(24,r15),r0	! %sfp,
.L702:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	mov	r3,r0	! _1072,
	tst	#1,r0	!,
	bf	.L683		!
	bra	.L438	!
	mov.w	@r3,r2	! MEM[(const M68kRomWord * {ref-all})_1072],
.L683:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r3,r2	! MEM[(const u8 *)_1072],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r3),r0	!, _1072, MEM[(const u8 *)_1072 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_1072], tmp1749
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_1072 + 1B], MEM[(const u8 *)_1072 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1749, tmp1750
	or	r0,r2		! MEM[(const u8 *)_1072 + 1B], _698
.L78:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:47:         return size==2u?high:(high<<16)|m68k_rom_word(program+address+2u);
	mov.l	@(28,r15),r0	! %sfp,
	cmp/eq	#2,r0	!,
	bf.s	.L700		!
	mov	r2,r3	! _698, high
	bra	.L79	!
	mov	#1,r0	!,
.L700:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:47:         return size==2u?high:(high<<16)|m68k_rom_word(program+address+2u);
	mov.l	@(24,r15),r0	! %sfp, _702
	mov	r6,r2	! address, tmp1040
	add	#2,r2	!, tmp1040
	add	r2,r0	! tmp1040, _702
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _702
	bf.s	.L682		!
	shll16	r3	!, _700
	bra	.L439	!
	mov.w	@r0,r2	! MEM[(const M68kRomWord * {ref-all})_702],
.L682:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r2	! MEM[(const u8 *)_702],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _702, MEM[(const u8 *)_702 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_702], tmp1747
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_702 + 1B], MEM[(const u8 *)_702 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1747, tmp1748
	bra	.L399	!
	or	r0,r2		! MEM[(const u8 *)_702 + 1B], _707
	.align 1
.L417:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L531,r2	!,
	cmp/hi	r2,r14	!, target
	bt.s	.L645		!
	mov	r14,r0	! target, tmp1327
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:231:                 u32 target=pc+2u+(u32)displacement,sp=cpu.a_regs[7].l-4u;
	mov.l	@(60,r10),r2	! cpu.a_regs[7].l, _128
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:231:                 u32 target=pc+2u+(u32)displacement,sp=cpu.a_regs[7].l-4u;
	mov	r2,r7	! _128, sp
	add	#-4,r7	!, sp
	or	r7,r0		! sp, tmp1327
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	tst	#1,r0	!, tmp1327
	bf	.L645		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.l	.L527,r5	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.w	.L528,r6	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	add	r5,r2	!, _503
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	cmp/hi	r6,r2	!, _503
	bt.s	.L645		!
	mov	r3,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:234:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	r7,@(60,r10)	! sp, cpu.a_regs[7].l
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:233:                 u16 *word=&board.ram[(sp-0x184000u)>>1];
	shlr	r2		! _129
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:234:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	.L535,r7	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:95:         unsigned valid=0;
	mov	#0,r4	!, last_valid
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:234:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	add	r7,r2	!, tmp1331
	mov.l	.L536,r7	!, tmp1330
	add	r2,r2	! tmp1332
	add	r7,r2	! tmp1330, tmp1333
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:234:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov	r3,r7	! next, tmp1334
	shlr16	r7	!, tmp1334
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:234:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	r7,@r2	! tmp1334, MEM[(u16 *)&board].ram
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:235:                 next=target;cost=18;
	mov	#18,r7	!, cost
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:234:                 cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	bra	.L92	!
	mov.w	r0,@(2,r2)	!,, tmp1333
	.align 1
.L130:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:240:             }else cost=wide?12:8;
	bt.s	.L681		!
	mov	r3,r14	! next, target
	bra	.L194	!
	mov	#12,r7	!, cost
.L681:
	mov	#8,r7	!, cost
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:95:         unsigned valid=0;
	bra	.L92	!
	mov	#0,r4	!, last_valid
	.align 1
.L213:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:168:                     next_fault=next+2u+(dmode==7u && mode<=1u?2u:0u);valid=1;
	add	#2,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:169:                     if(dmode==2u){address=cpu.a_regs[dreg].l;cost+=4;}
	mov	r5,r0	! _433,
	cmp/eq	#2,r0	!,
	bt.s	.L680		!
	mov.l	r3,@(36,r15)	!, %sfp
	bra	.L95	!
	mov	r14,r0	! target,
.L680:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:169:                     if(dmode==2u){address=cpu.a_regs[dreg].l;cost+=4;}
	mov.l	@(32,r15),r0	! %sfp, tmp1743
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:169:                     if(dmode==2u){address=cpu.a_regs[dreg].l;cost+=4;}
	add	#4,r7	!, cost
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:169:                     if(dmode==2u){address=cpu.a_regs[dreg].l;cost+=4;}
	shll2	r0	!, tmp1743
	add	r10,r0	! tmp1658, tmp1744
	mov.l	@(32,r0),r0	! cpu.a_regs[dreg_335].l,
	bra	.L96	!
	mov.l	r0,@(16,r15)	!, %sfp
	.align 1
.L421:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	shlr	r3		! tmp1762
	bt	.L645		!
	mov.l	.L531,r3	!,
	cmp/hs	r14,r3	! target,
	bt	.L658		!
.L645:
	bra	.L757	!
	tst	r11,r11	! retired
.L658:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:141:                     u16 ext=m68k_rom_word(program+next);next+=2u;
	mov.l	@(24,r15),r0	! %sfp, _42
	add	r14,r0	! target, _42
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _42
	bf	.L679		!
	bra	.L440	!
	mov.w	@r0,r3	! MEM[(const M68kRomWord * {ref-all})_42],
.L679:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r3	! MEM[(const u8 *)_42],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _42, MEM[(const u8 *)_42 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r3,r3	! MEM[(const u8 *)_42], tmp1760
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_42 + 1B], MEM[(const u8 *)_42 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r3,r3	! tmp1760, tmp1761
	or	r0,r3		! MEM[(const u8 *)_42 + 1B], tmp968
	exts.w	r3,r3	! tmp968, _667
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.w	r3,r6	! _667, _445
.L61:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:141:                     u16 ext=m68k_rom_word(program+next);next+=2u;
	mov	r14,r0	! target,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:142:                     address=cpu.a_regs[reg].l;
	shll2	r2	!, tmp1758
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:141:                     u16 ext=m68k_rom_word(program+next);next+=2u;
	add	#2,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:142:                     address=cpu.a_regs[reg].l;
	add	r10,r2	! tmp1658, tmp1759
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:141:                     u16 ext=m68k_rom_word(program+next);next+=2u;
	mov.l	r0,@(40,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:142:                     address=cpu.a_regs[reg].l;
	mov.l	@(32,r2),r2	! cpu.a_regs[reg_286].l,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:143:                     if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
	mov.l	@(16,r15),r0	! %sfp,
	cmp/eq	#5,r0	!,
	bf.s	.L678		!
	mov.l	r2,@(36,r15)	!, %sfp
	bra	.L441	!
	mov	r2,r6	!, address
.L678:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:145:                         unsigned xr=(ext>>12)&7u;
	mov	r6,r0	! _445, tmp974
	shlr8	r0	!, tmp974
	shlr2	r0	!, tmp974
	shlr2	r0	!, tmp974
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:146:                         u32 index=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	cmp/pz	r3	! _667
	bt.s	.L677		!
	and	#7,r0	!, xr
	bra	.L442	!
	mov	r0,r2	! xr, tmp1756
.L677:
	shll2	r0	!, tmp982
	mov.l	@(r0,r10),r3	! cpu.d_regs[xr_317].l, index
.L64:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:147:                         if(!(ext&0x800u))index=(u32)(s32)(s16)index;
	mov.w	.L532,r2	!,
	tst	r2,r6	!, _445
	bf	.L65		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:147:                         if(!(ext&0x800u))index=(u32)(s32)(s16)index;
	exts.w	r3,r3	! index, index
.L65:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:148:                         address+=index+(u32)(s32)(s8)ext;cost+=10;
	exts.b	r6,r2	! _445, _445
	mov.l	@(36,r15),r6	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:148:                         address+=index+(u32)(s32)(s8)ext;cost+=10;
	add	#10,r7	!, cost
	add	r6,r2	!, _871
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:148:                         address+=index+(u32)(s32)(s8)ext;cost+=10;
	mov	r3,r6	! index, address
	bra	.L58	!
	add	r2,r6	! _871, address
	.align 1
.L426:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:246:             if(mode==2u){address=cpu.a_regs[reg].l;index=0;}
	mov	#0,r5	!, kind
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:94:         u32 next=pc+2u,next_fault=fault;
	mov.l	r14,@(32,r15)	! target, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:246:             if(mode==2u){address=cpu.a_regs[reg].l;index=0;}
	shll2	r3	!, tmp1727
	add	r10,r3	! tmp1658, tmp1728
	bra	.L134	!
	mov.l	@(32,r3),r3	! cpu.a_regs[reg_393].l, address
	.align 1
.L431:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:165:                 else if(dmode==1u)cpu.a_regs[dreg].l=size==2u?(u32)(s32)(s16)value:value;
	cmp/eq	#2,r0	!,
	bf	.L91		!
	exts.w	r6,r6	! prephitmp_1095, prephitmp_1095
.L91:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:165:                 else if(dmode==1u)cpu.a_regs[dreg].l=size==2u?(u32)(s32)(s16)value:value;
	mov.l	@(32,r15),r0	! %sfp, tmp1745
	mov.l	@(36,r15),r2	! %sfp,
	shll2	r0	!, tmp1745
	add	r10,r0	! tmp1658, tmp1746
	mov.l	r6,@(32,r0)	! prephitmp_1095, cpu.a_regs[dreg_335].l
	mov.l	@(44,r15),r4	! %sfp, last_valid
	bra	.L92	!
	mov.l	r2,@(20,r15)	!, %sfp
	.align 1
.L191:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:219:                 if(native_hot_condition(condition))cost=12;
	mov	#12,r7	!, cost
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:95:         unsigned valid=0;
	bra	.L92	!
	mov	#0,r4	!, last_valid
	.align 1
.L127:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:230:             }else if(condition==1u){
	bra	.L773	!
	mov.l	@(16,r15),r0	! %sfp,
	.align 1
.L434:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:39:     return (size==1u || !(address&1u)) &&
	mov.l	@(16,r15),r0	! %sfp,
.L770:
	tst	#1,r0	!,
	bf.s	.L659		!
	mov.l	@(16,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L533,r3	!, _1136
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.w	.L534,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	add	r0,r3	!, _1136
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	@(28,r15),r0	! %sfp,
	sub	r0,r2	!, tmp1624
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	cmp/hi	r2,r3	! tmp1624, _1136
	bt	.L659		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:222:     u16 *word=&board.ram[(address-0x184000u)>>1];
	shlr	r3		! _1134
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:226:     }else if(size==2u)*word=(u16)value;
	cmp/eq	#2,r0	!,
	bf.s	.L676		!
	extu.w	r6,r4	! prephitmp_1095, _943
	bra	.L443
	nop	!
.L676:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	mov.w	.L535,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	mov	r4,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	add	r3,r2	! _1134, tmp1179
	mov.l	.L536,r3	!, tmp1178
	add	r2,r2	! tmp1180
	add	r3,r2	! tmp1178, tmp1181
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	mov	r6,r3	! prephitmp_1095, tmp1182
	shlr16	r3	!, tmp1182
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	mov.w	r3,@r2	! tmp1182, MEM[(u16 *)&board].ram
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:227:     else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
	bra	.L108	!
	mov.w	r0,@(2,r2)	!,, tmp1181
	.align 1
.L194:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:95:         unsigned valid=0;
	bra	.L92	!
	mov	#0,r4	!, last_valid
	.align 1
.L186:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:128:             else if(mode==1u)value=cpu.a_regs[reg].l;
	mov.l	r3,@(32,r15)	!, %sfp
	bra	.L48	!
	mov	#4,r7	!, cost
	.align 1
.L436:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L45	!
	extu.w	r6,r6	! MEM[(const M68kRomWord * {ref-all})_26], _348
	.align 1
.L528:
	.short	16380
.L535:
	.short	16400
.L532:
	.short	2048
.L534:
	.short	16384
.L537:
	.align 2
.L525:
	.long	786432
.L531:
	.long	786430
.L527:
	.long	-1589252
.L536:
	.long	_board
.L533:
	.long	-1589248
	.align 1
.L95:
	tst	#1,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:170:                     else if(dmode==5u){
	mov	r5,r0	! _433,
	movt	r2		! _919
	cmp/eq	#5,r0	!,
	bt	.L675		!
	bra	.L97
	nop	!
.L675:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L538,r3	!,
	cmp/hs	r14,r3	! target,
	bf	.L659		!
	tst	r2,r2	! _919
	bf	.L665		!
.L659:
	bra	.L757	!
	tst	r11,r11	! retired
.L665:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:172:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)m68k_rom_word(program+next);
	mov.l	@(32,r15),r0	! %sfp, tmp1741
	shll2	r0	!, tmp1741
	mov	r0,r2	! tmp1741, tmp1742
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:172:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)m68k_rom_word(program+next);
	mov.l	@(24,r15),r0	! %sfp, _73
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:172:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)m68k_rom_word(program+next);
	add	r10,r2	! tmp1658, tmp1742
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:172:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)m68k_rom_word(program+next);
	add	r14,r0	! target, _73
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _73
	bf.s	.L674		!
	mov.l	@(32,r2),r3	! cpu.a_regs[dreg_335].l, _71
	bra	.L444	!
	mov.w	@r0,r2	! MEM[(const M68kRomWord * {ref-all})_73],
.L674:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r2	! MEM[(const u8 *)_73],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _73, MEM[(const u8 *)_73 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_73], tmp1739
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r0	! MEM[(const u8 *)_73 + 1B], MEM[(const u8 *)_73 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r2	! tmp1739, tmp1740
	or	r0,r2		! MEM[(const u8 *)_73 + 1B], _466
.L99:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:172:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)m68k_rom_word(program+next);
	exts.w	r2,r2	! _466, _466
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:172:                         address=cpu.a_regs[dreg].l+(u32)(s32)(s16)m68k_rom_word(program+next);
	add	r3,r2	! _71, _466
	mov.l	r2,@(16,r15)	! _466, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:173:                         next+=2u;cost+=8;
	add	#8,r7	!, cost
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:173:                         next+=2u;cost+=8;
	bra	.L96	!
	mov.l	@(36,r15),r14	! %sfp, target
	.align 1
.L418:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:218:             if(kind==HOT_DBCC){
	bra	.L774	!
	mov	r5,r0	! kind,
	.align 1
.L419:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L38	!
	extu.w	r3,r3	! MEM[(const M68kRomWord * {ref-all})_20], _399
	.align 1
.L192:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:228:                     cpu.d_regs[reg].w=count;
	bra	.L775	!
	add	r10,r5	! tmp1658, tmp1322
	.align 1
.L203:
	bra	.L776	!
	mov.l	r13,@(4,r15)	! pc, %sfp
	.align 1
.L407:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L53	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_35], _324
	.align 1
.L430:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:282:             next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	tst	r0,r0	!
	bf	.L152		!
	mov	r13,r14	! pc, target
	add	#4,r14	!, target
.L668:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:282:             next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	bra	.L777	!
	mov.l	r14,@(20,r15)	! target, %sfp
	.align 1
.L149:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:279:             if(lea)cpu.a_regs[(opcode>>9)&7u].l=address;
	shlr8	r0	!, tmp1636
	shlr	r0		! tmp1636
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:279:             if(lea)cpu.a_regs[(opcode>>9)&7u].l=address;
	and	#7,r0	!, tmp1640
	shll2	r0	!, tmp1640
	add	#32,r0	!, tmp1641
	mov.l	r3,@(r0,r10)	! address, cpu.a_regs[_173].l
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:281:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov	r5,r0	! kind,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:281:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.l	.L539,r3	!, tmp1643
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:281:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.b	@(r0,r3),r3	! lea_cost,
	extu.b	r3,r7	! tmp1644, cost
	bra	.L174	!
	mov.l	@(32,r15),r3	! %sfp, address
	.align 1
.L79:
	.align 1
.L767:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:159:             u32 mask=size==1u?0xffu:size==2u?0xffffu:0xffffffffu;
	mov.l	r14,@(36,r15)	! target, %sfp
	mov	r3,r6	! high, prephitmp_1095
	mov.l	@(40,r15),r14	! %sfp, target
	bra	.L175	!
	mov.l	r0,@(44,r15)	!, %sfp
	.align 1
.L208:
	bra	.L776	!
	mov.l	r13,@(4,r15)	! pc, %sfp
	.align 1
.L176:
	.align 1
.L766:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:45:         if(size==1u)return program[address];
	mov.l	r14,@(36,r15)	! target, %sfp
	mov.b	@(r0,r6),r3	! *_689,
	mov	#1,r0	!,
	extu.b	r3,r3	! *_689, high
	mov.l	r0,@(28,r15)	!, %sfp
	mov	r3,r6	! high, prephitmp_1095
	mov.l	r0,@(44,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:160:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	add	#127,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:45:         if(size==1u)return program[address];
	mov.l	@(40,r15),r14	! %sfp, target
	mov.w	.L545,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:160:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	bra	.L76	!
	mov.l	r0,@(40,r15)	!, %sfp
	.align 1
.L428:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:253:                 if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	mov.l	@(16,r15),r6	! %sfp, tmp1722
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:253:                 if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	mov	#1,r5	!, kind
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:253:                 if(mode==5u){address=cpu.a_regs[reg].l+(u32)(s32)(s16)ext;index=1;}
	shll2	r6	!, tmp1722
	add	r10,r6	! tmp1658, tmp1723
	mov.l	@(32,r6),r6	! cpu.a_regs[reg_393].l, cpu.a_regs[reg_393].l
	bra	.L134	!
	add	r6,r3	! cpu.a_regs[reg_393].l, address
	.align 1
.L427:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L138	!
	extu.w	r6,r6	! MEM[(const M68kRomWord * {ref-all})_143], _515
	.align 1
.L140:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:255:                 else if(mode==7u && reg==1u){
	tst	r7,r7	!
	bf	.L673		!
	bra	.L141	!
	mov.l	@(16,r15),r0	! %sfp, tmp1792
.L673:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:256:                     address=((u32)ext<<16)|m68k_rom_word(program+pc+4u);index=4;
	mov.l	@(24,r15),r3	! %sfp,
	mov	r13,r0	! pc, tmp1402
	add	#4,r0	!, tmp1402
	add	r3,r0	!, _153
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _153
	bf.s	.L672		!
	shll16	r6	!, _151
	bra	.L445	!
	mov.w	@r0,r3	! MEM[(const M68kRomWord * {ref-all})_153],
.L672:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r3	! MEM[(const u8 *)_153],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _153, MEM[(const u8 *)_153 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r3,r3	! MEM[(const u8 *)_153], tmp1720
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r5	! MEM[(const u8 *)_153 + 1B], MEM[(const u8 *)_153 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r3,r3	! tmp1720, tmp1721
	or	r5,r3		! MEM[(const u8 *)_153 + 1B], _520
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:256:                     address=((u32)ext<<16)|m68k_rom_word(program+pc+4u);index=4;
	or	r6,r3		! _151, address
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:256:                     address=((u32)ext<<16)|m68k_rom_word(program+pc+4u);index=4;
	bra	.L134	!
	mov	#4,r5	!, kind
	.align 1
.L209:
	bra	.L776	!
	mov.l	r13,@(4,r15)	! pc, %sfp
	.align 1
.L437:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.l	.L541,r3	!, _851
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	mov.w	.L542,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	add	r6,r3	! address, _851
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	sub	r0,r2	!, tmp1025
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:40:         ((!writing && address<=CN_PROGRAM_BYTES-size) || address-0x184000u<=0x4000u-size);
	cmp/hi	r2,r3	! tmp1025, _851
	bt	.L666		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:44:     if(address<CN_PROGRAM_BYTES){
	mov.l	.L543,r2	!, tmp1027
	cmp/hi	r2,r6	! tmp1027, address
	bf	.L671		!
	bra	.L74
	nop	!
.L671:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:45:         if(size==1u)return program[address];
	bra	.L778	!
	mov.l	@(28,r15),r0	! %sfp,
	.align 1
.L423:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L69	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_58], _451
	.align 1
.L422:
	bra	.L67	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_54], _456
	.align 1
.L152:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:282:             next_fault=pc+2u+(mode==7u?(reg==0u?2u:reg==1u?4u:0u):0u);
	mov.l	@(16,r15),r0	! %sfp,
	cmp/eq	#1,r0	!,
	bf	.L668		!
	mov	r13,r14	! pc, target
	bra	.L151	!
	add	#6,r14	!, target
	.align 1
.L425:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:50:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	and	#1,r0	!,
	mov.l	r0,@(44,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:50:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	mov	r6,r0	! address,
	tst	#1,r0	!,
	bf.s	.L670		!
	mov.l	@(44,r15),r0	! %sfp,
	bra	.L84	!
	shlr8	r3	!, high
.L670:
	extu.b	r3,r3	! pretmp_897, high
	mov	r3,r6	! high, prephitmp_1095
	mov.l	r0,@(28,r15)	!, %sfp
.L398:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:160:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	mov.w	.L544,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:50:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	mov.l	r14,@(36,r15)	! target, %sfp
	mov.w	.L545,r2	!,
	mov.l	@(40,r15),r14	! %sfp, target
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:160:             u32 sign=size==1u?0x80u:size==2u?0x8000u:0x80000000u;
	bra	.L76	!
	mov.l	r0,@(40,r15)	!, %sfp
	.align 1
.L412:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:134:                 next+=bytes;cost+=size==4u?8:4;
	mov	#8,r0	!, _244
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	extu.w	r3,r3	! MEM[(const M68kRomWord * {ref-all})_38], _303
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:133:                 if(size==4u)value=(value<<16)|m68k_rom_word(program+next+2u);
	bra	.L54	!
	or	r2,r3		! _36, high
	.align 1
.L438:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L78	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_1072], _698
	.align 1
.L441:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:143:                     if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
	add	r3,r6	! _667, address
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:143:                     if(mode==5u){address+=(u32)(s32)(s16)ext;cost+=8;}
	bra	.L58	!
	add	#8,r7	!, cost
	.align 1
.L440:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	extu.w	r3,r6	! MEM[(const M68kRomWord * {ref-all})_42], _445
	bra	.L61	!
	exts.w	r3,r3	! MEM[(const M68kRomWord * {ref-all})_42], _667
	.align 1
.L429:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:271:                     u32 sp=cpu.a_regs[7].l-4u;
	mov	r6,r0	! _167, sp
	add	#-4,r0	!, sp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	tst	#1,r0	!, sp
	bf	.L666		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.l	.L546,r7	!,
	add	r7,r6	!, _524
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:36: {return !(address&1u) && address-0x184000u<=0x3ffcu;}
	mov.w	.L547,r7	!,
	cmp/hi	r7,r6	!, _524
	bf	.L753		!
.L666:
	bra	.L757	!
	tst	r11,r11	! retired
.L753:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:274:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	r0,@(60,r10)	! sp, cpu.a_regs[7].l
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:273:                     u16 *word=&board.ram[(sp-0x184000u)>>1];
	shlr	r6		! _168
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:274:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	.L548,r0	!,
	mov.l	.L549,r4	!, tmp1461
	add	r0,r6	!, tmp1462
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:274:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	@(32,r15),r0	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:274:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	add	r6,r6	! tmp1463
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:281:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.l	.L550,r7	!, tmp1470
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:274:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	add	r4,r6	! tmp1461, tmp1464
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:274:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	r0,@(2,r6)	!,, tmp1464
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:281:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov	r5,r0	! kind,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:274:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.l	@(32,r15),r4	! %sfp, tmp1465
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:281:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	mov.b	@(r0,r7),r7	! jump_cost,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:274:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	shlr16	r4	!, tmp1465
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:281:             cost=lea?lea_cost[index]:jump_cost[index]+(call?8:0);
	extu.b	r7,r7	! tmp1472, tmp1471
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:274:                     cpu.a_regs[7].l=sp;word[0]=(u16)(next>>16);word[1]=(u16)next;
	mov.w	r4,@r6	! tmp1465, MEM[(u16 *)&board].ram
	bra	.L174	!
	add	#8,r7	!, cost
	.align 1
.L433:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L103	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_81], _472
	.align 1
.L432:
	bra	.L101	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_77], _477
	.align 1
.L545:
	.short	255
.L542:
	.short	16384
.L544:
	.short	128
.L547:
	.short	16380
.L548:
	.short	16400
.L551:
	.align 2
.L538:
	.long	786430
.L539:
	.long	_lea_cost.6893
.L541:
	.long	-1589248
.L543:
	.long	786431
.L546:
	.long	-1589252
.L549:
	.long	_board
.L550:
	.long	_jump_cost.6894
	.align 1
.L443:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:226:     }else if(size==2u)*word=(u16)value;
	mov.w	.L552,r2	!,
	add	r2,r3	!, tmp1175
	mov.l	.L553,r2	!, tmp1174
	mov	r3,r0	! tmp1175, tmp1176
	add	r0,r0	! tmp1176
	bra	.L108	!
	mov.w	r4,@(r0,r2)	! _943, MEM[(u16 *)&board].ram
	.align 1
.L141:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:257:                 }else if(mode==7u && reg==2u){address=pc+2u+(u32)(s32)(s16)ext;index=5;}
	cmp/eq	#2,r0	!, tmp1792
	bf.s	.L144		!
	exts.w	r6,r7	! _515, _417
	tst	r3,r3	! _137
	bt.s	.L144		!
	mov	r7,r3	! _417, address
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:257:                 }else if(mode==7u && reg==2u){address=pc+2u+(u32)(s32)(s16)ext;index=5;}
	bra	.L134	!
	add	r14,r3	! target, address
	.align 1
.L442:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:146:                         u32 index=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	shll2	r2	!, tmp1756
	add	r10,r2	! tmp1658, tmp1757
	bra	.L64	!
	mov.l	@(32,r2),r3	! cpu.a_regs[xr_317].l, index
	.align 1
.L439:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L399	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_702], _707
	.align 1
.L435:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:225:         else *word=(u16)((*word&255u)|((value&255u)<<8));
	shll8	r3	!, tmp1171
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:225:         else *word=(u16)((*word&255u)|((value&255u)<<8));
	extu.b	r0,r2	!, pretmp_944
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:225:         else *word=(u16)((*word&255u)|((value&255u)<<8));
	or	r3,r2		! tmp1171, tmp1173
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_objects.inc:225:         else *word=(u16)((*word&255u)|((value&255u)<<8));
	bra	.L108	!
	mov.w	r2,@r4	! tmp1173, MEM[(u16 *)&board].ram
	.align 1
.L144:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:259:                     unsigned xr=(ext>>12)&7u;
	mov	r6,r0	! _515, tmp1415
	shlr8	r0	!, tmp1415
	shlr2	r0	!, tmp1415
	shlr2	r0	!, tmp1415
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:260:                     u32 value=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	cmp/pz	r7	! _417
	bf.s	.L446		!
	and	#7,r0	!, xr
	shll2	r0	!, tmp1423
	mov.l	@(r0,r10),r3	! cpu.d_regs[xr_411].l, value
.L146:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:261:                     if(!(ext&0x800u))value=(u32)(s32)(s16)value;
	mov.w	.L554,r5	!,
	tst	r5,r6	!, _515
	bf.s	.L783		!
	mov	r2,r0	! _278,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:261:                     if(!(ext&0x800u))value=(u32)(s32)(s16)value;
	exts.w	r3,r3	! value, value
.L783:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:262:                     address=(mode==6u?cpu.a_regs[reg].l:pc+2u)+value+(u32)(s32)(s8)ext;
	cmp/eq	#6,r0	!,
	bt.s	.L447		!
	exts.b	r6,r6	! _515, _176
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:262:                     address=(mode==6u?cpu.a_regs[reg].l:pc+2u)+value+(u32)(s32)(s8)ext;
	add	r14,r6	! target, tmp1656
	add	r6,r3	! tmp1656, address
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:263:                     index=mode==6u?2u:6u;
	bra	.L134	!
	mov	#6,r5	!, kind
	.align 1
.L444:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L99	!
	extu.w	r2,r2	! MEM[(const M68kRomWord * {ref-all})_73], _466
	.align 1
.L84:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:50:     if(size==1u)return address&1u?word[0]&255u:word[0]>>8;
	mov	#1,r0	!,
	mov	r3,r6	! high, prephitmp_1095
	bra	.L398	!
	mov.l	r0,@(44,r15)	!, %sfp
	.align 1
.L445:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:256:                     address=((u32)ext<<16)|m68k_rom_word(program+pc+4u);index=4;
	mov	#4,r5	!, kind
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	extu.w	r3,r3	! MEM[(const M68kRomWord * {ref-all})_153], _520
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:256:                     address=((u32)ext<<16)|m68k_rom_word(program+pc+4u);index=4;
	bra	.L134	!
	or	r6,r3		! _151, address
	.align 1
.L446:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:260:                     u32 value=ext&0x8000u?cpu.a_regs[xr].l:cpu.d_regs[xr].l;
	mov	r0,r3	! xr, tmp1718
	shll2	r3	!, tmp1718
	add	r10,r3	! tmp1658, tmp1719
	bra	.L146	!
	mov.l	@(32,r3),r3	! cpu.a_regs[xr_411].l, value
	.align 1
.L447:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:262:                     address=(mode==6u?cpu.a_regs[reg].l:pc+2u)+value+(u32)(s32)(s8)ext;
	mov.l	@(16,r15),r5	! %sfp, tmp1716
	shll2	r5	!, tmp1716
	add	r10,r5	! tmp1658, tmp1717
	mov.l	@(32,r5),r5	! cpu.a_regs[reg_393].l, cpu.a_regs[reg_393].l
	add	r5,r6	! cpu.a_regs[reg_393].l, tmp1434
	add	r6,r3	! tmp1434, address
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_hot_control.inc:263:                     index=mode==6u?2u:6u;
	bra	.L134	!
	mov	#2,r5	!, kind
	.align 1
.L552:
	.short	16400
.L554:
	.short	2048
.L555:
	.align 2
.L553:
	.long	_board
	.size	_native_hot_run, .-_native_hot_run
