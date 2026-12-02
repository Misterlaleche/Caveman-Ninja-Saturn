_board_fuse_step.lto_priv.172:
	mov.l	r8,@-r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:460:     if(!native_dispatch_entry(cpu.pc))return fuse_native_hot_control();
	mov.l	.L2898,r8	!, tmp773
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:208:     if(pc>=0x46038u)return 0;
	mov.l	.L2899,r1	!, tmp343
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:460:     if(!native_dispatch_entry(cpu.pc))return fuse_native_hot_control();
	mov.l	@(0,r8),r7	! cpu.pc, _1
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:458: {
	mov.l	r9,@-r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:208:     if(pc>=0x46038u)return 0;
	cmp/hi	r1,r7	! tmp343, _1
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:208:     if(pc>=0x46038u)return 0;
	bt.s	.L2992		!
	sts.l	pr,@-r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:209:     unsigned page=native_dispatch_pages[pc>>8];
	mov.l	.L2900,r2	!, tmp345
	mov	r7,r1	! _1, tmp346
	shlr8	r1	!, tmp346
	mov	r1,r0	! tmp346,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r7,r1	! _1, tmp349
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:209:     unsigned page=native_dispatch_pages[pc>>8];
	mov.b	@(r0,r2),r2	! native_dispatch_pages,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp349
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp349
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	and	r3,r1	!, tmp350
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	extu.b	r2,r3	!, tmp351
	mov.l	.L2901,r2	!, tmp344
	shll2	r3	!, tmp351
	shll2	r3	!, tmp351
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r1,r0	! tmp350,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	add	r3,r2	! tmp351, tmp352
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r1	!, tmp355
	mov.l	.L2902,r3	!, tmp354
	and	r7,r1	! _1, tmp355
	mov.b	@(r0,r2),r2	! native_dispatch_entries, tmp794
	mov	r1,r0	! tmp355,
	mov.b	@(r0,r3),r1	! bit, tmp793
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:460:     if(!native_dispatch_entry(cpu.pc))return fuse_native_hot_control();
	tst	r1,r2	! tmp793, tmp794
	bf.s	.L3048		!
	extu.b	r7,r1	! _1, _1
.L2992:
	bra	.L2713
	nop	!
.L3048:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:473:     if(entry_low_byte[cpu.pc&255u]){
	mov.l	.L2903,r2	!, tmp430
	mov	r1,r0	! _1,
	mov.b	@(r0,r2),r1	! entry_low_byte, tmp432
	tst	r1,r1	! tmp432
	bt	.L2727		!
	bra	.L2886	!
	mov	#37,r1	!, tmp435
.L2727:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:492:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	mov.w	.L2904,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:492:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	mov.w	.L2905,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:492:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	add	r7,r1	! _1, tmp595
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:492:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	cmp/hi	r2,r1	! tmp599, tmp595
	bf.s	.L2994		!
	mov	#107,r2	!, tmp604
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:492:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	mov.l	.L2906,r1	!, tmp600
	add	r7,r1	! _1, tmp600
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:492:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	cmp/hi	r2,r1	! tmp604, tmp600
	bt	.L3046		!
.L2994:
	bra	.L2798
	nop	!
.L3046:
	mov.l	.L2907,r9	!, tmp774
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L2908,r3	!, tmp682
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.w	.L2909,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	add	r7,r3	! _1, tmp682
	mov.b	@r9,r1	! native_bodies_enabled,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	cmp/hi	r2,r3	! tmp683, tmp682
	bt.s	.L3045		!
	extu.b	r1,r1	! native_bodies_enabled, pretmp_342
	bra	.L2887	!
	tst	r1,r1	! pretmp_342
.L3045:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.l	.L2910,r3	!, tmp686
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.w	.L2911,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	add	r7,r3	! _1, tmp686
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	cmp/hi	r2,r3	! tmp687, tmp686
	bt	.L3044		!
	bra	.L2888	!
	tst	r1,r1	! pretmp_342
.L3044:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:68:     if(native_bodies_enabled &&
	tst	r1,r1	! pretmp_342
	bt	.L2767		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_objects.inc:256: return pc<0x45400u && pages[pc>>8];
	mov.l	.L2912,r1	!, tmp692
	cmp/hi	r1,r7	! tmp692, _1
	bt.s	.L2766		!
	mov	r7,r1	! _1, tmp694
	mov.l	.L2913,r2	!, tmp693
	shlr8	r1	!, tmp694
	mov	r1,r0	! tmp694,
	mov.b	@(r0,r2),r1	! pages, tmp695
	tst	r1,r1	! tmp695
	bf	.L2997		!
.L2766:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.l	.L2914,r2	!, tmp697
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.w	.L2915,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	add	r7,r2	! _1, tmp697
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	cmp/hi	r1,r2	! tmp698, tmp697
	bf	.L2997		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:70:         cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
	mov.l	.L2916,r0	!, tmp699
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.w	.L2917,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:70:         cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
	add	r7,r0	! _1, tmp699
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	cmp/hi	r1,r0	! tmp700, tmp699
	bt	.L2767		!
.L2997:
	bra	.L2763
	nop	!
.L2767:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:165:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L2918,r1	!, tmp689
	mov.b	@r1,r1	! native_slice_callbacks_trusted, native_slice_callbacks_trusted
	tst	r1,r1	! native_slice_callbacks_trusted
	bt.s	.L3049		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:165:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L2919,r1	!, tmp701
	mov.b	@r1,r1	! native_routines_enabled, native_routines_enabled
	tst	r1,r1	! native_routines_enabled
	bt	.L3049		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:165:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L2920,r1	!, tmp704
	mov.b	@r1,r1	! native_functions_enabled, native_functions_enabled
	tst	r1,r1	! native_functions_enabled
	bt	.L3049		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:166:        !native_functions_enabled || !native_bodies_enabled ||
	mov.b	@r9,r1	! native_bodies_enabled, native_bodies_enabled
	tst	r1,r1	! native_bodies_enabled
	bt	.L3049		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:167:        !native_hot_rom(cpu.pc,2))return 0;
	mov.l	@(0,r8),r0	! cpu.pc, _223
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:25: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2921,r1	!, tmp715
	cmp/hi	r1,r0	! tmp715, _223
	bt	.L2720		!
	mov	r0,r1	! _223, tmp778
	shlr	r1		! tmp778
	bt	.L2720		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:168:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	.L2922,r1	!, tmp721
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:168:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	@r1,r1	! program, program
	add	r1,r0	! program, _226
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _226
	bf	.L3042		!
	bra	.L2889	!
	mov.w	@r0,r4	! MEM[(const M68kRomWord * {ref-all})_226],
.L3042:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r1	! MEM[(const u8 *)_226],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _226, MEM[(const u8 *)_226 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r1,r1	! MEM[(const u8 *)_226], tmp776
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r4	! MEM[(const u8 *)_226 + 1B], MEM[(const u8 *)_226 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r1,r1	! tmp776, tmp777
	or	r1,r4		! tmp777, _231
.L2769:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:11:     switch(opcode>>12){
	mov	r4,r1	! _231, tmp733
	shlr8	r1	!, tmp733
	shlr2	r1	!, tmp733
	shlr2	r1	!, tmp733
	add	#-4,r1	!, tmp736
	mov	#3,r2	!, tmp735
	cmp/hi	r2,r1	! tmp735, tmp736
	bt.s	.L3049		!
	mov	#0,r0	!, <retval>
	mova	.L2771,r0	!
	add	r1,r1	! tmp736
	mov.w	@(r0,r1),r1	! tmp736, tmp737
	braf	r1
	nop	! tmp737
.L2772:
	.align 1
.L2904:
	.short	-12568
.L2905:
	.short	743
.L2909:
	.short	1661
.L2911:
	.short	707
.L2915:
	.short	353
.L2917:
	.short	3371
.L2923:
	.align 2
.L2898:
	.long	_cpu+64
.L2899:
	.long	286775
.L2900:
	.long	_native_dispatch_pages
.L2901:
	.long	_native_dispatch_entries
.L2902:
	.long	_bit.6600
.L2903:
	.long	_entry_low_byte.6680
.L2906:
	.long	-154892
.L2907:
	.long	_native_bodies_enabled.lto_priv.218
.L2908:
	.long	-69126
.L2910:
	.long	-73248
.L2912:
	.long	283647
.L2913:
	.long	_pages.4328
.L2914:
	.long	-141880
.L2916:
	.long	-283404
.L2918:
	.long	_native_slice_callbacks_trusted.lto_priv.215
.L2919:
	.long	_native_routines_enabled.lto_priv.216
.L2920:
	.long	_native_functions_enabled.lto_priv.217
.L2921:
	.long	786430
.L2922:
	.long	_program.lto_priv.219
	.align 2
.L2771:
	.word	.L2775-.L2772
	.word	.L2774-.L2772
	.word	.L2791-.L2772
	.word	.L2770-.L2772
	.align 1
.L2713:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:165:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L2951,r1	!, tmp361
	mov.b	@r1,r1	! native_slice_callbacks_trusted, native_slice_callbacks_trusted
	tst	r1,r1	! native_slice_callbacks_trusted
	bt.s	.L3049		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:165:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L2952,r1	!, tmp364
	mov.b	@r1,r1	! native_routines_enabled, native_routines_enabled
	tst	r1,r1	! native_routines_enabled
	bt	.L3049		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:165:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L2953,r1	!, tmp367
	mov.b	@r1,r1	! native_functions_enabled, native_functions_enabled
	tst	r1,r1	! native_functions_enabled
	bt	.L3049		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:166:        !native_functions_enabled || !native_bodies_enabled ||
	mov.l	.L2954,r1	!, tmp370
	mov.b	@r1,r1	! native_bodies_enabled, native_bodies_enabled
	tst	r1,r1	! native_bodies_enabled
	bt	.L3049		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:25: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2955,r1	!, tmp376
	cmp/hi	r1,r7	! tmp376, _1
	bt	.L3049		!
	mov	r7,r1	! _1, tmp792
	shlr	r1		! tmp792
	bt	.L3049		!
	bra	.L2890	!
	mov	r7,r0	! _1, _87
	.align 2
.L2720:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:170:     return kind?native_hot_run(opcode,kind):0;
	mov	#0,r0	!, <retval>
.L2712:
	.align 2
.L3049:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:497: }
	lds.l	@r15+,pr	!,
	mov.l	@r15+,r9	!,
	rts		
	mov.l	@r15+,r8	!,
	.align 1
.L2887:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	bf	.L2763		!
	bra	.L2760
	nop	!
.L2763:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L2929,r0	!, tmp684
	jsr	@r0
	nop	! tmp684
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:494:     return fuse_native_functions() || fuse_native_hot_control();
	tst	r0,r0	! _204
	bf.s	.L3050		!
	mov	#1,r0	!, <retval>
	bra	.L2767
	nop	!
.L2735:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:475:     if(fuse_native_kernels())return 1;
	mov	#1,r0	!, <retval>
.L3050:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:497: }
	lds.l	@r15+,pr	!,
	mov.l	@r15+,r9	!,
	rts		
	mov.l	@r15+,r8	!,
	.align 1
.L2886:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov.w	.L2930,r2	!,
	add	r7,r2	! _1, tmp434
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	cmp/hi	r1,r2	! tmp435, tmp434
	bt	.L3039		!
	bra	.L2891
	nop	!
.L3039:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.l	.L2931,r1	!, tmp437
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.w	.L2932,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	add	r7,r1	! _1, tmp437
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	cmp/hi	r2,r1	! tmp441, tmp437
	bf	.L3003		!
	mov.l	.L2933,r1	!, tmp443
	cmp/eq	r1,r7	! tmp443, _1
	bf	.L3038		!
.L3003:
	bra	.L2796
	nop	!
.L3038:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:35:     if(cpu.pc==0x1145au)return fuse_native_tile_query();
	mov.l	.L2934,r1	!, tmp447
	cmp/eq	r1,r7	! tmp447, _1
	bf	.L2732		!
	bra	.L2892
	nop	!
.L2732:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.l	.L2935,r2	!, tmp451
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.w	.L2936,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	add	r7,r2	! _1, tmp451
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	cmp/hi	r1,r2	! tmp452, tmp451
	bt	.L2734		!
	bra	.L2893
	nop	!
.L2734:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.w	.L2937,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.w	.L2938,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	add	r7,r2	! _1, tmp456
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	cmp/hi	r1,r2	! tmp457, tmp456
	bt	.L2736		!
	bra	.L2894
	nop	!
.L2736:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:480:     if(cpu.pc==0x1148u || cpu.pc==0x115cu)
	mov.w	.L2939,r1	!,
	cmp/eq	r1,r7	! tmp796, tmp795
	bt.s	.L3007		!
	add	#20,r1	!, tmp466
	cmp/eq	r1,r7	! tmp466, _1
	bf	.L3034		!
.L3007:
	bra	.L2797
	nop	!
.L3034:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:484:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L2940,r1	!,
	cmp/eq	r1,r7	! tmp545, _1
	add	#6,r1	!, tmp548
	movt	r2		! tmp546
	cmp/eq	r1,r7	! tmp548, _1
	movt	r1		! tmp784
	or	r2,r1		! tmp546, tmp550
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:484:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L2941,r2	!,
	cmp/eq	r2,r7	! tmp552, _1
	movt	r2		! tmp553
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:485:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r1,r2		! tmp550, tmp555
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:484:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L2942,r1	!,
	cmp/eq	r1,r7	! tmp557, _1
	movt	r1		! tmp558
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:485:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r1,r2		! tmp558, tmp560
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:484:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.l	.L2943,r1	!, tmp562
	cmp/eq	r1,r7	! tmp562, _1
	movt	r1		! tmp563
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:485:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r2,r1		! tmp560, tmp567
	tst	r1,r1	! tmp567
	bf	.L2747		!
	mov.l	.L2944,r1	!, tmp798
	cmp/eq	r1,r7	! tmp798, tmp797
	bt.s	.L2747		!
	mov	#-9,r1	!, tmp573
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:485:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	mov.w	.L2945,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:486:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	and	r7,r1	! _1, tmp572
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:485:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	cmp/eq	r2,r1	! tmp575, tmp572
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:486:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	mov.w	.L2946,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:485:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	movt	r1		! tmp576
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:486:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	cmp/eq	r2,r7	! tmp578, _1
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:486:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	movt	r2		! tmp783
	or	r1,r2		! tmp576, tmp580
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:486:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	mov.w	.L2947,r1	!,
	cmp/eq	r1,r7	! tmp582, _1
	movt	r1		! tmp583
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:486:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	or	r2,r1		! tmp580, tmp585
	tst	r1,r1	! tmp587
	bf	.L2747		!
	mov.w	.L2948,r1	!,
	cmp/eq	r1,r7	! tmp589, _1
	bf	.L3008		!
	.align 2
.L2747:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:488:        if(fuse_native_iterations())return 1;
	mov.l	.L2949,r0	!, tmp592
	jsr	@r0
	nop	! tmp592
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:488:        if(fuse_native_iterations())return 1;
	tst	r0,r0	! _20
	bf	.L2735		!
	mov.l	@(0,r8),r7	! cpu.pc, _1
.L3008:
	bra	.L2727
	nop	!
	.align 1
.L2798:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:493:         return fuse_native_routines() || fuse_native_hot_control();
	mov.l	.L2950,r0	!, tmp605
	jsr	@r0
	nop	! tmp605
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:493:         return fuse_native_routines() || fuse_native_hot_control();
	tst	r0,r0	! _26
	bf	.L2735		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:165:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L2951,r1	!, tmp606
	mov.b	@r1,r1	! native_slice_callbacks_trusted, native_slice_callbacks_trusted
	tst	r1,r1	! native_slice_callbacks_trusted
	bt	.L3009		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:165:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L2952,r1	!, tmp609
	mov.b	@r1,r1	! native_routines_enabled, native_routines_enabled
	tst	r1,r1	! native_routines_enabled
	bt	.L3009		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:165:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L2953,r1	!, tmp612
	mov.b	@r1,r1	! native_functions_enabled, native_functions_enabled
	tst	r1,r1	! native_functions_enabled
	bt	.L3009		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:166:        !native_functions_enabled || !native_bodies_enabled ||
	mov.l	.L2954,r1	!, tmp615
	mov.b	@r1,r1	! native_bodies_enabled, native_bodies_enabled
	tst	r1,r1	! native_bodies_enabled
	bt	.L3009		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:167:        !native_hot_rom(cpu.pc,2))return 0;
	mov.l	@(0,r8),r1	! cpu.pc, _168
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:25: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2955,r2	!, tmp623
	cmp/hi	r2,r1	! tmp623, _168
	bt	.L3009		!
	mov	r1,r2	! _168, tmp782
	shlr	r2		! tmp782
	bt	.L3009		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:168:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	.L2956,r2	!, tmp629
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:168:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	@r2,r2	! program, program
	add	r2,r1	! program, _171
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	mov	r1,r0	! _171,
	tst	#1,r0	!,
	bf	.L3032		!
	bra	.L2895	!
	mov.w	@r1,r4	! MEM[(const M68kRomWord * {ref-all})_171],
.L3032:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r1,r2	! MEM[(const u8 *)_171],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r1),r0	!, _171,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_171], tmp780
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r1	! MEM[(const u8 *)_171 + 1B], MEM[(const u8 *)_171 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r4	! tmp780, _176
	or	r1,r4		! MEM[(const u8 *)_171 + 1B], _176
.L2752:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:11:     switch(opcode>>12){
	mov	r4,r1	! _176, tmp641
	shlr8	r1	!, tmp641
	shlr2	r1	!, tmp641
	shlr2	r1	!, tmp641
	add	#-4,r1	!, tmp644
	mov	#3,r2	!, tmp643
	cmp/hi	r2,r1	! tmp643, tmp644
	bf	.L3014		!
.L3009:
	bra	.L3049	!
	mov	#0,r0	!, <retval>
.L3014:
	mova	.L2754,r0	!
	add	r1,r1	! tmp644
	mov.w	@(r0,r1),r1	! tmp644, tmp645
	braf	r1
	nop	! tmp645
.L2755:
	.align 1
.L2930:
	.short	-4424
.L2932:
	.short	291
.L2936:
	.short	247
.L2937:
	.short	-12604
.L2938:
	.short	581
.L2939:
	.short	4424
.L2940:
	.short	1156
.L2941:
	.short	1168
.L2942:
	.short	1174
.L2945:
	.short	1094
.L2946:
	.short	12948
.L2947:
	.short	13040
.L2948:
	.short	12634
.L2957:
	.align 2
.L2951:
	.long	_native_slice_callbacks_trusted.lto_priv.215
.L2952:
	.long	_native_routines_enabled.lto_priv.216
.L2953:
	.long	_native_functions_enabled.lto_priv.217
.L2954:
	.long	_native_bodies_enabled.lto_priv.218
.L2955:
	.long	786430
.L2929:
	.long	_fuse_native_bodies
.L2931:
	.long	-210250
.L2933:
	.long	73284
.L2934:
	.long	70746
.L2935:
	.long	-140730
.L2943:
	.long	73236
.L2944:
	.long	154916
.L2949:
	.long	_fuse_native_iterations.lto_priv.228
.L2950:
	.long	_fuse_native_routines.lto_priv.227
.L2956:
	.long	_program.lto_priv.219
	.align 2
.L2754:
	.word	.L2775-.L2755
	.word	.L2774-.L2755
	.word	.L2791-.L2755
	.word	.L2770-.L2755
	.align 1
.L2760:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L2958,r0	!, tmp685
	jsr	@r0
	nop	! tmp685
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:494:     return fuse_native_functions() || fuse_native_hot_control();
	tst	r0,r0	! _204
	bt	.L3022		!
	bra	.L3050	!
	mov	#1,r0	!, <retval>
.L3022:
	bra	.L2767
	nop	!
	.align 1
.L2890:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:168:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	.L2959,r1	!, tmp382
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:168:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	@r1,r1	! program, program
	add	r1,r0	! program, _87
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _87
	bf	.L3030		!
	bra	.L2896	!
	mov.w	@r0,r4	! MEM[(const M68kRomWord * {ref-all})_87],
.L3030:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r1	! MEM[(const u8 *)_87],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _87, MEM[(const u8 *)_87 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r1,r1	! MEM[(const u8 *)_87], tmp790
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r4	! MEM[(const u8 *)_87 + 1B], MEM[(const u8 *)_87 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r1,r1	! tmp790, tmp791
	or	r1,r4		! tmp791, _92
.L2719:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:11:     switch(opcode>>12){
	mov	r4,r1	! _92, tmp394
	shlr8	r1	!, tmp394
	shlr2	r1	!, tmp394
	shlr2	r1	!, tmp394
	add	#-4,r1	!, tmp397
	mov	#3,r2	!, tmp396
	cmp/hi	r2,r1	! tmp396, tmp397
	bt	.L3015		!
	mova	.L2722,r0	!
	mov.b	@(r0,r1),r1	! tmp397, tmp398
	braf	r1
	nop	! tmp398
.L2723:
.L2960:
	.align 2
.L2958:
	.long	_fuse_native_movement.lto_priv.233
.L2959:
	.long	_program.lto_priv.219
	.align 2
.L2722:
	.byte	.L2726-.L2723
	.byte	.L2725-.L2723
	.byte	.L2776-.L2723
	.byte	.L2721-.L2723
	.align 1
.L2776:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:12:     case 6:return HOT_BRANCH;
	mov	#1,r5	!, _321
.L2724:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:170:     return kind?native_hot_run(opcode,kind):0;
	mov.l	.L2969,r0	!, tmp429
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:497: }
	lds.l	@r15+,pr	!,
	mov.l	@r15+,r9	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:170:     return kind?native_hot_run(opcode,kind):0;
	jmp	@r0	! tmp429
	mov.l	@r15+,r8	!,
	.align 1
.L2725:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:14:     case 5:return (opcode&0xf0f8u)==0x50c8u?HOT_DBCC:HOT_NONE;
	mov.w	.L2970,r1	!,
	mov.w	.L2971,r2	!,
	and	r4,r1	! _92, tmp409
	cmp/eq	r2,r1	! tmp408, tmp409
	bf	.L3015		!
	bra	.L2724	!
	mov	#6,r5	!, _321
	.align 1
.L2726:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:16:         if(opcode==0x4e75u)return HOT_RTS;
	mov.w	.L2972,r1	!,
	cmp/eq	r1,r4	! tmp412, _92
	bf.s	.L3029		!
	add	#-4,r1	!, tmp415
	bra	.L2724	!
	mov	#3,r5	!, _321
.L3029:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:17:         if(opcode==0x4e71u)return HOT_NOP;
	cmp/eq	r1,r4	! tmp415, _92
	bf.s	.L3028		!
	mov	#-128,r1	!, tmp418
	bra	.L2724	!
	mov	#4,r5	!, _321
.L3028:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L2973,r2	!,
	and	r4,r1	! _92, tmp421
	cmp/eq	r2,r1	! tmp420, tmp421
	bt	.L2780		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L2974,r1	!,
	mov.w	.L2975,r2	!,
	and	r4,r1	! _92, tmp427
	cmp/eq	r2,r1	! tmp426, tmp427
	bf	.L3015		!
.L2780:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:19:            (opcode&0xf1c0u)==0x41c0u)return HOT_CONTROL;
	bra	.L2724	!
	mov	#5,r5	!, _321
	.align 1
.L2721:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:13:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	mov.w	.L2976,r1	!,
	tst	r1,r4	!, _92
	bf.s	.L3015		!
	mov	#2,r5	!, _321
	bra	.L2724
	nop	!
	.align 1
.L2791:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:12:     case 6:return HOT_BRANCH;
	mov	#1,r5	!, _324
.L2773:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:170:     return kind?native_hot_run(opcode,kind):0;
	mov.l	.L2969,r0	!, tmp768
	jsr	@r0
	nop	! tmp768
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:494:     return fuse_native_functions() || fuse_native_hot_control();
	tst	r0,r0	! _234
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:167:        !native_hot_rom(cpu.pc,2))return 0;
	mov	#-1,r0	!, tmp771
	bra	.L2712	!
	negc	r0,r0	! tmp771, <retval>
	.align 1
.L2774:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:14:     case 5:return (opcode&0xf0f8u)==0x50c8u?HOT_DBCC:HOT_NONE;
	mov.w	.L2970,r1	!,
	mov.w	.L2971,r2	!,
	and	r4,r1	! _231, tmp748
	cmp/eq	r2,r1	! tmp747, tmp748
	bf	.L3015		!
	bra	.L2773	!
	mov	#6,r5	!, _324
	.align 1
.L2775:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:16:         if(opcode==0x4e75u)return HOT_RTS;
	mov.w	.L2972,r1	!,
	cmp/eq	r1,r4	! tmp751, _231
	bf	.L3027		!
	bra	.L2773	!
	mov	#3,r5	!, _324
.L3027:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:17:         if(opcode==0x4e71u)return HOT_NOP;
	add	#-4,r1	!, tmp754
	cmp/eq	r1,r4	! tmp754, _231
	bf	.L3026		!
	bra	.L2773	!
	mov	#4,r5	!, _324
.L3026:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L2973,r2	!,
	mov	#-128,r1	!, tmp757
	and	r4,r1	! _231, tmp760
	cmp/eq	r2,r1	! tmp759, tmp760
	bt	.L2795		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L2974,r1	!,
	mov.w	.L2975,r2	!,
	and	r4,r1	! _231, tmp766
	cmp/eq	r2,r1	! tmp765, tmp766
	bf	.L3015		!
.L2795:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:19:            (opcode&0xf1c0u)==0x41c0u)return HOT_CONTROL;
	bra	.L2773	!
	mov	#5,r5	!, _324
	.align 1
.L2770:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:13:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	mov.w	.L2976,r1	!,
	tst	r1,r4	!, _231
	bt.s	.L3024		!
	mov	#2,r5	!, _324
.L3015:
	bra	.L3049	!
	mov	#0,r0	!, <retval>
.L3024:
	bra	.L2773
	nop	!
	.align 1
.L2888:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	bt	.L3043		!
	bra	.L2763
	nop	!
.L3043:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.l	.L2977,r0	!, tmp688
	jsr	@r0
	nop	! tmp688
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:494:     return fuse_native_functions() || fuse_native_hot_control();
	tst	r0,r0	! _204
	bf	.L3023		!
	bra	.L2767
	nop	!
	.align 1
.L2893:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.l	.L2978,r0	!, tmp453
	jsr	@r0
	nop	! tmp453
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	tst	r0,r0	! _7
	bf	.L3023		!
	bra	.L2734	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L2891:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov.l	.L2979,r0	!, tmp436
	jsr	@r0
	nop	! tmp436
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:475:     if(fuse_native_kernels())return 1;
	tst	r0,r0	! _119
.L3051:
	bf	.L3023		!
	bra	.L2732	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L2894:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.l	.L2980,r0	!, tmp458
	jsr	@r0
	nop	! tmp458
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	tst	r0,r0	! _10
	bf	.L3023		!
	bra	.L2736	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L2796:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.l	.L2981,r0	!, tmp446
	jsr	@r0
	nop	! tmp446
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:475:     if(fuse_native_kernels())return 1;
	bra	.L3051	!
	tst	r0,r0	! _119
	.align 1
.L2797:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:481:         return fuse_poll_iterations() || fuse_native_hot_control();
	mov.l	.L2982,r0	!, tmp469
	jsr	@r0
	nop	! tmp469
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:481:         return fuse_poll_iterations() || fuse_native_hot_control();
	tst	r0,r0	! _14
	bt	.L3031		!
.L3023:
	bra	.L3050	!
	mov	#1,r0	!, <retval>
.L3031:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:165:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L2983,r1	!, tmp470
	mov.b	@r1,r1	! native_slice_callbacks_trusted, native_slice_callbacks_trusted
	tst	r1,r1	! native_slice_callbacks_trusted
	bt	.L3025		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:165:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L2984,r1	!, tmp473
	mov.b	@r1,r1	! native_routines_enabled, native_routines_enabled
	tst	r1,r1	! native_routines_enabled
	bt	.L3025		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:165:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L2985,r1	!, tmp476
	mov.b	@r1,r1	! native_functions_enabled, native_functions_enabled
	tst	r1,r1	! native_functions_enabled
	bt	.L3025		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:166:        !native_functions_enabled || !native_bodies_enabled ||
	mov.l	.L2986,r1	!, tmp479
	mov.b	@r1,r1	! native_bodies_enabled, native_bodies_enabled
	tst	r1,r1	! native_bodies_enabled
	bt	.L3025		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:167:        !native_hot_rom(cpu.pc,2))return 0;
	mov.l	@(0,r8),r1	! cpu.pc, _131
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:25: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov.l	.L2987,r2	!, tmp487
	cmp/hi	r2,r1	! tmp487, _131
	bt	.L3025		!
	mov	r1,r2	! _131, tmp788
	shlr	r2		! tmp788
	bt	.L3025		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:168:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	.L2988,r2	!, tmp493
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:168:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	@r2,r0	! program, program
	add	r1,r0	! _131, _134
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _134
	bt	.L2897		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r2	! MEM[(const u8 *)_134],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _134, MEM[(const u8 *)_134 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r2,r2	! MEM[(const u8 *)_134], tmp786
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r1	! MEM[(const u8 *)_134 + 1B], MEM[(const u8 *)_134 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r2,r4	! tmp786, _139
	or	r1,r4		! MEM[(const u8 *)_134 + 1B], _139
.L2740:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:11:     switch(opcode>>12){
	mov	r4,r1	! _139, tmp505
	shlr8	r1	!, tmp505
	shlr2	r1	!, tmp505
	shlr2	r1	!, tmp505
	add	#-4,r1	!, tmp508
	mov	#3,r2	!, tmp507
	cmp/hi	r2,r1	! tmp507, tmp508
	bf	.L3033		!
.L3025:
	bra	.L3049	!
	mov	#0,r0	!, <retval>
.L3033:
	mova	.L2742,r0	!
	add	r1,r1	! tmp508
	mov.w	@(r0,r1),r1	! tmp508, tmp509
	braf	r1
	nop	! tmp509
.L2743:
	.align 1
.L2970:
	.short	-3848
.L2971:
	.short	20680
.L2972:
	.short	20085
.L2973:
	.short	20096
.L2974:
	.short	-3648
.L2975:
	.short	16832
.L2976:
	.short	256
.L2989:
	.align 2
.L2969:
	.long	_native_hot_run
.L2977:
	.long	_fuse_native_collision.lto_priv.232
.L2978:
	.long	_fuse_native_title_wait.lto_priv.231
.L2979:
	.long	_fuse_native_polls.lto_priv.236
.L2980:
	.long	_fuse_native_sprite_driver.lto_priv.230
.L2981:
	.long	_fuse_native_object_walk.lto_priv.235
.L2982:
	.long	_fuse_poll_iterations.lto_priv.229
.L2983:
	.long	_native_slice_callbacks_trusted.lto_priv.215
.L2984:
	.long	_native_routines_enabled.lto_priv.216
.L2985:
	.long	_native_functions_enabled.lto_priv.217
.L2986:
	.long	_native_bodies_enabled.lto_priv.218
.L2987:
	.long	786430
.L2988:
	.long	_program.lto_priv.219
	.align 2
.L2742:
	.word	.L2775-.L2743
	.word	.L2774-.L2743
	.word	.L2791-.L2743
	.word	.L2770-.L2743
	.align 1
.L2892:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:35:     if(cpu.pc==0x1145au)return fuse_native_tile_query();
	mov.l	.L2990,r0	!, tmp448
	jsr	@r0
	nop	! tmp448
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/board.c:475:     if(fuse_native_kernels())return 1;
	bra	.L3051	!
	tst	r0,r0	! _119
	.align 1
.L2896:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L2719	!
	extu.w	r4,r4	! MEM[(const M68kRomWord * {ref-all})_87], _92
	.align 1
.L2889:
	bra	.L2769	!
	extu.w	r4,r4	! MEM[(const M68kRomWord * {ref-all})_226], _231
	bra	.L2724
	nop	!
	.align 1
.L2895:
	bra	.L2752	!
	extu.w	r4,r4	! MEM[(const M68kRomWord * {ref-all})_171], _176
	.align 1
.L2897:
	mov.w	@r0,r4	! MEM[(const M68kRomWord * {ref-all})_134],
	bra	.L2740	!
	extu.w	r4,r4	! MEM[(const M68kRomWord * {ref-all})_134], _139
.L2991:
	.align 2
.L2990:
	.long	_fuse_native_tile_query.lto_priv.234
	.size	_board_fuse_step.lto_priv.172, .-_board_fuse_step.lto_priv.172
