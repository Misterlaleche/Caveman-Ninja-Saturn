_board_fuse_step.lto_priv.172:
	mov.l	r8,@-r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:460:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	mov.l	.L2796,r8	!, tmp464
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:208:     if(pc>=0x46038u)return 0;
	mov.l	.L2797,r1	!, tmp254
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:460:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	mov.l	@(0,r8),r7	! cpu.pc, _1
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:208:     if(pc>=0x46038u)return 0;
	cmp/hi	r1,r7	! tmp254, _1
	bt.s	.L2716		!
	sts.l	pr,@-r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:209:     unsigned page=native_dispatch_pages[pc>>8];
	mov.l	.L2798,r2	!, tmp259
	mov	r7,r1	! _1, tmp260
	shlr8	r1	!, tmp260
	mov	r1,r0	! tmp260,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r7,r1	! _1, tmp263
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:209:     unsigned page=native_dispatch_pages[pc>>8];
	mov.b	@(r0,r2),r2	! native_dispatch_pages,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp263
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp263
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	and	r3,r1	!, tmp264
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	extu.b	r2,r3	!, tmp265
	mov.l	.L2799,r2	!, tmp258
	shll2	r3	!, tmp265
	shll2	r3	!, tmp265
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r1,r0	! tmp264,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	add	r3,r2	! tmp265, tmp266
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r1	!, tmp269
	mov.l	.L2800,r3	!, tmp268
	and	r7,r1	! _1, tmp269
	mov.b	@(r0,r2),r2	! native_dispatch_entries, tmp472
	mov	r1,r0	! tmp269,
	mov.b	@(r0,r3),r1	! bit, tmp471
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:460:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	tst	r1,r2	! tmp471, tmp472
	bt.s	.L2716		!
	extu.b	r7,r1	! _1, _1
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:473:     if(entry_low_byte[cpu.pc&255u]){
	mov.l	.L2801,r2	!, tmp275
	mov	r1,r0	! _1,
	mov.b	@(r0,r2),r1	! entry_low_byte, tmp277
	tst	r1,r1	! tmp277
	bf.s	.L2785		!
	mov	#37,r1	!, tmp280
.L2717:
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	mov.w	.L2802,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	mov.w	.L2803,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	add	r7,r1	! _1, tmp366
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	cmp/hi	r2,r1	! tmp370, tmp366
	bf.s	.L2762		!
	mov	#107,r2	!, tmp375
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	mov.l	.L2804,r1	!, tmp371
	add	r7,r1	! _1, tmp371
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	cmp/hi	r2,r1	! tmp375, tmp371
	bf	.L2762		!
	mov.l	.L2819,r1	!, tmp377
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L2806,r3	!, tmp379
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.w	.L2807,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	add	r7,r3	! _1, tmp379
	mov.b	@r1,r1	! native_bodies_enabled,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	cmp/hi	r2,r3	! tmp380, tmp379
	bt.s	.L2900		!
	extu.b	r1,r1	! native_bodies_enabled, pretmp_151
	bra	.L2786	!
	tst	r1,r1	! pretmp_151
.L2900:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.l	.L2808,r3	!, tmp383
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.w	.L2809,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	add	r7,r3	! _1, tmp383
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	cmp/hi	r2,r3	! tmp384, tmp383
	bt	.L2899		!
	bra	.L2787	!
	tst	r1,r1	! pretmp_151
.L2899:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:68:     if(native_bodies_enabled &&
	tst	r1,r1	! pretmp_151
	bt	.L2716		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_objects.inc:256: return pc<0x45400u && pages[pc>>8];
	mov.l	.L2810,r1	!, tmp386
	cmp/hi	r1,r7	! tmp386, _1
	bt.s	.L2738		!
	mov	r7,r1	! _1, tmp388
	mov.l	.L2811,r2	!, tmp387
	shlr8	r1	!, tmp388
	mov	r1,r0	! tmp388,
	mov.b	@(r0,r2),r1	! pages, tmp389
	tst	r1,r1	! tmp389
	bf	.L2865		!
.L2738:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.l	.L2812,r2	!, tmp391
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.w	.L2813,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	add	r7,r2	! _1, tmp391
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	cmp/hi	r1,r2	! tmp392, tmp391
	bt	.L2878		!
.L2865:
	bra	.L2737
	nop	!
.L2878:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:70:         cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
	mov.l	.L2814,r0	!, tmp393
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.w	.L2815,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:70:         cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
	add	r7,r0	! _1, tmp393
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	cmp/hi	r1,r0	! tmp394, tmp393
	bf	.L2737		!
	.align 2
.L2716:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:165:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L2816,r1	!, tmp255
	mov.b	@r1,r1	! native_slice_callbacks_trusted, native_slice_callbacks_trusted
	tst	r1,r1	! native_slice_callbacks_trusted
	bt	.L2752		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:165:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L2817,r1	!, tmp395
	mov.b	@r1,r1	! native_routines_enabled, native_routines_enabled
	tst	r1,r1	! native_routines_enabled
	bt	.L2752		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:165:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L2818,r1	!, tmp398
	mov.b	@r1,r1	! native_functions_enabled, native_functions_enabled
	tst	r1,r1	! native_functions_enabled
	bt.s	.L2901		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:166:        !native_functions_enabled || !native_bodies_enabled ||
	mov.l	.L2819,r1	!, tmp401
	mov.b	@r1,r1	! native_bodies_enabled, native_bodies_enabled
	tst	r1,r1	! native_bodies_enabled
	bt	.L2901		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:167:        !native_hot_rom(cpu.pc,2))return 0;
	mov.l	@(0,r8),r0	! cpu.pc, _103
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:25: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r0,r1	! _103, tmp468
	shlr	r1		! tmp468
	bt	.L2752		!
	mov.l	.L2820,r1	!, tmp414
	cmp/hi	r1,r0	! tmp414, _103
	bt	.L2752		!
	bra	.L2788
	nop	!
	.align 2
.L2752:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:170:     return kind?native_hot_run(opcode,kind):0;
	mov	#0,r0	!, <retval>
.L2712:
	.align 2
.L2901:
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:502: }
	lds.l	@r15+,pr	!,
	rts		
	mov.l	@r15+,r8	!,
	.align 1
.L2762:
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:495:         if(fuse_native_routines())return 1;
	mov.l	.L2821,r0	!, tmp376
	jsr	@r0
	nop	! tmp376
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:495:         if(fuse_native_routines())return 1;
	tst	r0,r0	! _25
	bt	.L2716		!
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:475:     if(fuse_native_kernels())return 1;
	mov	#1,r0	!, <retval>
.L2794:
.L2902:
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:502: }
	lds.l	@r15+,pr	!,
	rts		
	mov.l	@r15+,r8	!,
	.align 1
.L2785:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov.w	.L2822,r2	!,
	add	r7,r2	! _1, tmp279
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	cmp/hi	r1,r2	! tmp280, tmp279
	bt	.L2896		!
	bra	.L2789
	nop	!
.L2896:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.l	.L2823,r1	!, tmp282
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.w	.L2824,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	add	r7,r1	! _1, tmp282
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	cmp/hi	r2,r1	! tmp286, tmp282
	bf	.L2868		!
	mov.l	.L2825,r1	!, tmp288
	cmp/eq	r1,r7	! tmp288, _1
	bf	.L2895		!
.L2868:
	bra	.L2760
	nop	!
.L2895:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:35:     if(cpu.pc==0x1145au)return fuse_native_tile_query();
	mov.l	.L2826,r1	!, tmp292
	cmp/eq	r1,r7	! tmp292, _1
	bf	.L2722		!
	bra	.L2790
	nop	!
.L2722:
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.l	.L2827,r2	!, tmp296
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.w	.L2828,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	add	r7,r2	! _1, tmp296
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	cmp/hi	r1,r2	! tmp297, tmp296
	bt	.L2724		!
	bra	.L2791
	nop	!
.L2724:
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.w	.L2829,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.w	.L2830,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	add	r7,r2	! _1, tmp301
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	cmp/hi	r1,r2	! tmp302, tmp301
	bt	.L2726		!
	bra	.L2792
	nop	!
.L2726:
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:480:     if(cpu.pc==0x1148u || cpu.pc==0x115cu){
	mov.w	.L2831,r1	!,
	cmp/eq	r1,r7	! tmp474, tmp473
	bt.s	.L2872		!
	add	#20,r1	!, tmp311
	cmp/eq	r1,r7	! tmp311, _1
	bf	.L2891		!
.L2872:
	bra	.L2761
	nop	!
.L2891:
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:486:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L2832,r1	!,
	cmp/eq	r1,r7	! tmp316, _1
	add	#6,r1	!, tmp319
	movt	r2		! tmp317
	cmp/eq	r1,r7	! tmp319, _1
	movt	r1		! tmp470
	or	r2,r1		! tmp317, tmp321
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:486:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L2833,r2	!,
	cmp/eq	r2,r7	! tmp323, _1
	movt	r2		! tmp324
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r1,r2		! tmp321, tmp326
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:486:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L2834,r1	!,
	cmp/eq	r1,r7	! tmp328, _1
	movt	r1		! tmp329
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r1,r2		! tmp329, tmp331
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:486:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.l	.L2835,r1	!, tmp333
	cmp/eq	r1,r7	! tmp333, _1
	movt	r1		! tmp334
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r2,r1		! tmp331, tmp338
	tst	r1,r1	! tmp338
	bf	.L2729		!
	mov.l	.L2836,r1	!, tmp476
	cmp/eq	r1,r7	! tmp476, tmp475
	bt	.L2729		!
	bra	.L2793	!
	mov	#-9,r1	!, tmp344
.L2729:
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:490:        if(fuse_native_iterations())return 1;
	mov.l	.L2837,r0	!, tmp363
	jsr	@r0
	nop	! tmp363
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:490:        if(fuse_native_iterations())return 1;
	tst	r0,r0	! _19
	bf.s	.L2902		!
	mov	#1,r0	!, <retval>
	bra	.L2717	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L2786:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	bt	.L2734		!
.L2737:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L2838,r0	!, tmp381
	jsr	@r0
	nop	! tmp381
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:496:     }else if(fuse_native_functions())return 1;
	tst	r0,r0	! _84
	bt	.L2874		!
.L2783:
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:475:     if(fuse_native_kernels())return 1;
	bra	.L2794	!
	mov	#1,r0	!, <retval>
	.align 1
.L2802:
	.short	-12568
.L2803:
	.short	743
.L2807:
	.short	1661
.L2809:
	.short	707
.L2813:
	.short	353
.L2815:
	.short	3371
.L2822:
	.short	-4424
.L2824:
	.short	291
.L2828:
	.short	247
.L2829:
	.short	-12604
.L2830:
	.short	581
.L2831:
	.short	4424
.L2832:
	.short	1156
.L2833:
	.short	1168
.L2834:
	.short	1174
.L2839:
	.align 2
.L2796:
	.long	_cpu+64
.L2797:
	.long	286775
.L2798:
	.long	_native_dispatch_pages
.L2799:
	.long	_native_dispatch_entries
.L2800:
	.long	_bit.6600
.L2801:
	.long	_entry_low_byte.6681
.L2804:
	.long	-154892
.L2819:
	.long	_native_bodies_enabled.lto_priv.218
.L2806:
	.long	-69126
.L2808:
	.long	-73248
.L2810:
	.long	283647
.L2811:
	.long	_pages.4328
.L2812:
	.long	-141880
.L2814:
	.long	-283404
.L2816:
	.long	_native_slice_callbacks_trusted.lto_priv.215
.L2817:
	.long	_native_routines_enabled.lto_priv.216
.L2818:
	.long	_native_functions_enabled.lto_priv.217
.L2820:
	.long	786430
.L2821:
	.long	_fuse_native_routines.lto_priv.227
.L2823:
	.long	-210250
.L2825:
	.long	73284
.L2826:
	.long	70746
.L2827:
	.long	-140730
.L2835:
	.long	73236
.L2836:
	.long	154916
.L2837:
	.long	_fuse_native_iterations.lto_priv.228
.L2838:
	.long	_fuse_native_bodies
	.align 1
.L2788:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:168:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	.L2840,r1	!, tmp415
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:168:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	@r1,r1	! program, program
	add	r1,r0	! program, _106
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _106
	bf	.L2889		!
	bra	.L2795	!
	mov.w	@r0,r4	! MEM[(const M68kRomWord * {ref-all})_106],
.L2889:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r1	! MEM[(const u8 *)_106],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _106, MEM[(const u8 *)_106 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r1,r1	! MEM[(const u8 *)_106], tmp466
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r4	! MEM[(const u8 *)_106 + 1B], MEM[(const u8 *)_106 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r1,r1	! tmp466, tmp467
	or	r1,r4		! tmp467, _111
.L2740:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:11:     switch(opcode>>12){
	mov	r4,r1	! _111, tmp427
	shlr8	r1	!, tmp427
	shlr2	r1	!, tmp427
	shlr2	r1	!, tmp427
	add	#-4,r1	!, tmp430
	mov	#3,r2	!, tmp429
	cmp/hi	r2,r1	! tmp429, tmp430
	bt	.L2876		!
	mova	.L2742,r0	!
	mov.b	@(r0,r1),r1	! tmp430, tmp431
	braf	r1
	nop	! tmp431
.L2743:
.L2841:
	.align 2
.L2840:
	.long	_program.lto_priv.219
	.align 2
.L2742:
	.byte	.L2746-.L2743
	.byte	.L2745-.L2743
	.byte	.L2753-.L2743
	.byte	.L2741-.L2743
	.align 1
.L2734:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L2842,r0	!, tmp382
	jsr	@r0
	nop	! tmp382
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:496:     }else if(fuse_native_functions())return 1;
	tst	r0,r0	! _84
	bf	.L2783		!
.L2874:
	bra	.L2716
	nop	!
	.align 1
.L2753:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:12:     case 6:return HOT_BRANCH;
	mov	#1,r5	!, _144
.L2744:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:170:     return kind?native_hot_run(opcode,kind):0;
	mov.l	.L2843,r0	!, tmp462
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:502: }
	lds.l	@r15+,pr	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:170:     return kind?native_hot_run(opcode,kind):0;
	jmp	@r0	! tmp462
	mov.l	@r15+,r8	!,
	.align 1
.L2745:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:14:     case 5:return (opcode&0xf0f8u)==0x50c8u?HOT_DBCC:HOT_NONE;
	mov.w	.L2844,r1	!,
	mov.w	.L2845,r2	!,
	and	r4,r1	! _111, tmp442
	cmp/eq	r2,r1	! tmp441, tmp442
	bt	.L2888		!
.L2876:
	bra	.L2901	!
	mov	#0,r0	!, <retval>
.L2888:
	bra	.L2744	!
	mov	#6,r5	!, _144
	.align 1
.L2746:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:16:         if(opcode==0x4e75u)return HOT_RTS;
	mov.w	.L2846,r1	!,
	cmp/eq	r1,r4	! tmp445, _111
	bt.s	.L2756		!
	add	#-4,r1	!, tmp448
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:17:         if(opcode==0x4e71u)return HOT_NOP;
	cmp/eq	r1,r4	! tmp448, _111
	bt.s	.L2757		!
	mov	#-128,r1	!, tmp451
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L2847,r2	!,
	and	r4,r1	! _111, tmp454
	cmp/eq	r2,r1	! tmp453, tmp454
	bt.s	.L2744		!
	mov	#5,r5	!, _144
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L2848,r1	!,
	mov.w	.L2849,r2	!,
	and	r4,r1	! _111, tmp460
	cmp/eq	r2,r1	! tmp459, tmp460
	bf.s	.L2877		!
	mov	#0,r0	!, <retval>
	bra	.L2744
	nop	!
	.align 1
.L2741:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:13:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	mov.w	.L2850,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:167:        !native_hot_rom(cpu.pc,2))return 0;
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:13:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	tst	r1,r4	!, _111
	bt.s	.L2887		!
	mov	#2,r5	!, _144
.L2877:
	bra	.L2712
	nop	!
.L2887:
	bra	.L2744
	nop	!
	.align 1
.L2787:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	bt	.L2898		!
	bra	.L2737
	nop	!
.L2898:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.l	.L2851,r0	!, tmp385
	jsr	@r0
	nop	! tmp385
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:496:     }else if(fuse_native_functions())return 1;
	tst	r0,r0	! _84
	bt	.L2882		!
	bra	.L2783
	nop	!
.L2882:
	bra	.L2716
	nop	!
	.align 1
.L2791:
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.l	.L2852,r0	!, tmp298
	jsr	@r0
	nop	! tmp298
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	tst	r0,r0	! _7
	bf	.L2881		!
	bra	.L2724	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L2789:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov.l	.L2853,r0	!, tmp281
	jsr	@r0
	nop	! tmp281
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:475:     if(fuse_native_kernels())return 1;
	tst	r0,r0	! _73
.L2903:
	bf	.L2881		!
	bra	.L2722	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L2792:
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.l	.L2854,r0	!, tmp303
	jsr	@r0
	nop	! tmp303
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	tst	r0,r0	! _10
	bt	.L2885		!
.L2881:
	bra	.L2902	!
	mov	#1,r0	!, <retval>
.L2885:
	bra	.L2726	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L2761:
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:481:         if(fuse_poll_iterations())return 1;
	mov.l	.L2855,r0	!, tmp314
	jsr	@r0
	nop	! tmp314
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:481:         if(fuse_poll_iterations())return 1;
	tst	r0,r0	! _14
	bt	.L2882		!
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:475:     if(fuse_native_kernels())return 1;
	bra	.L2794	!
	mov	#1,r0	!, <retval>
	.align 1
.L2760:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.l	.L2856,r0	!, tmp291
	jsr	@r0
	nop	! tmp291
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:475:     if(fuse_native_kernels())return 1;
	bra	.L2903	!
	tst	r0,r0	! _73
	.align 1
.L2795:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L2740	!
	extu.w	r4,r4	! MEM[(const M68kRomWord * {ref-all})_106], _111
	.align 1
.L2790:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_kernels.inc:35:     if(cpu.pc==0x1145au)return fuse_native_tile_query();
	mov.l	.L2857,r0	!, tmp293
	jsr	@r0
	nop	! tmp293
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:475:     if(fuse_native_kernels())return 1;
	bra	.L2903	!
	tst	r0,r0	! _73
	.align 1
.L2793:
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	mov.w	.L2858,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	and	r7,r1	! _1, tmp343
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	cmp/eq	r2,r1	! tmp346, tmp343
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	mov.w	.L2859,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	movt	r1		! tmp347
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	cmp/eq	r2,r7	! tmp349, _1
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	movt	r2		! tmp469
	or	r1,r2		! tmp347, tmp351
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	mov.w	.L2860,r1	!,
	cmp/eq	r1,r7	! tmp353, _1
	movt	r1		! tmp354
! /workspace/scratch/2e50c771c446/host_tools/r15-hot-control/assembly-shared-tail/board-shared-tail.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	or	r2,r1		! tmp351, tmp356
	tst	r1,r1	! tmp358
	bf	.L2883		!
	mov.w	.L2861,r1	!,
	cmp/eq	r1,r7	! tmp360, _1
	bf	.L2884		!
.L2883:
	bra	.L2729
	nop	!
.L2884:
	bra	.L2717
	nop	!
	.align 1
.L2756:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:16:         if(opcode==0x4e75u)return HOT_RTS;
	bra	.L2744	!
	mov	#3,r5	!, _144
	.align 1
.L2757:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-hot-control/generated_source/src/native_hot_control.inc:17:         if(opcode==0x4e71u)return HOT_NOP;
	bra	.L2744	!
	mov	#4,r5	!, _144
	.align 1
.L2844:
	.short	-3848
.L2845:
	.short	20680
.L2846:
	.short	20085
.L2847:
	.short	20096
.L2848:
	.short	-3648
.L2849:
	.short	16832
.L2850:
	.short	256
.L2858:
	.short	1094
.L2859:
	.short	12948
.L2860:
	.short	13040
.L2861:
	.short	12634
.L2862:
	.align 2
.L2842:
	.long	_fuse_native_movement.lto_priv.233
.L2843:
	.long	_native_hot_run
.L2851:
	.long	_fuse_native_collision.lto_priv.232
.L2852:
	.long	_fuse_native_title_wait.lto_priv.231
.L2853:
	.long	_fuse_native_polls.lto_priv.236
.L2854:
	.long	_fuse_native_sprite_driver.lto_priv.230
.L2855:
	.long	_fuse_poll_iterations.lto_priv.229
.L2856:
	.long	_fuse_native_object_walk.lto_priv.235
.L2857:
	.long	_fuse_native_tile_query.lto_priv.234
	.size	_board_fuse_step.lto_priv.172, .-_board_fuse_step.lto_priv.172
