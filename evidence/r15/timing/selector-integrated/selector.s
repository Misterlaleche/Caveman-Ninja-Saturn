_board_fuse_step.lto_priv.172:
	mov.l	r8,@-r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:484:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	mov.l	.L3283,r8	!, tmp515
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_dispatch.inc:212:     if(pc>=0x46038u)return 0;
	mov.l	.L3284,r1	!, tmp266
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:484:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	mov.l	@(0,r8),r7	! cpu.pc, _1
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_dispatch.inc:212:     if(pc>=0x46038u)return 0;
	cmp/hi	r1,r7	! tmp266, _1
	bt.s	.L3195		!
	sts.l	pr,@-r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_dispatch.inc:213:     unsigned page=native_dispatch_pages[pc>>8];
	mov.l	.L3285,r2	!, tmp271
	mov	r7,r1	! _1, tmp272
	shlr8	r1	!, tmp272
	mov	r1,r0	! tmp272,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r7,r1	! _1, tmp275
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_dispatch.inc:213:     unsigned page=native_dispatch_pages[pc>>8];
	mov.b	@(r0,r2),r2	! native_dispatch_pages,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp275
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp275
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	and	r3,r1	!, tmp276
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	extu.b	r2,r3	!, tmp277
	mov.l	.L3286,r2	!, tmp270
	shll2	r3	!, tmp277
	shll2	r3	!, tmp277
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r1,r0	! tmp276,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	add	r3,r2	! tmp277, tmp278
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r1	!, tmp281
	mov.l	.L3287,r3	!, tmp280
	and	r7,r1	! _1, tmp281
	mov.b	@(r0,r2),r2	! native_dispatch_entries, tmp523
	mov	r1,r0	! tmp281,
	mov.b	@(r0,r3),r1	! bit, tmp522
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:484:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	tst	r1,r2	! tmp522, tmp523
	bt.s	.L3195		!
	extu.b	r7,r1	! _1, _1
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:498:     if(entry_low_byte[cpu.pc&255u]){
	mov.l	.L3288,r2	!, tmp287
	mov	r1,r0	! _1,
	mov.b	@(r0,r2),r1	! entry_low_byte, tmp289
	tst	r1,r1	! tmp289
	bf.s	.L3271		!
	mov	#37,r1	!, tmp292
.L3196:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:519:     if(cpu.pc-0x25d24u<=0x50u && fuse_native_sort_tail())return 1;
	mov.l	.L3289,r2	!, tmp383
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:519:     if(cpu.pc-0x25d24u<=0x50u && fuse_native_sort_tail())return 1;
	mov	#80,r1	!, tmp384
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:519:     if(cpu.pc-0x25d24u<=0x50u && fuse_native_sort_tail())return 1;
	add	r7,r2	! _1, tmp383
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:519:     if(cpu.pc-0x25d24u<=0x50u && fuse_native_sort_tail())return 1;
	cmp/hi	r1,r2	! tmp384, tmp383
	bt	.L3210		!
	bra	.L3272
	nop	!
.L3210:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:522:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	mov.w	.L3290,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:522:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	mov.w	.L3291,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:522:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	add	r7,r1	! _1, tmp388
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:522:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	cmp/hi	r2,r1	! tmp392, tmp388
	bf.s	.L3249		!
	mov	#107,r2	!, tmp397
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:522:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	mov.l	.L3292,r1	!, tmp393
	add	r7,r1	! _1, tmp393
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:522:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	cmp/hi	r2,r1	! tmp397, tmp393
	bf	.L3249		!
	mov.l	.L3309,r1	!, tmp399
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L3294,r3	!, tmp401
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.w	.L3295,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	add	r7,r3	! _1, tmp401
	mov.b	@r1,r1	! native_bodies_enabled,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	cmp/hi	r2,r3	! tmp402, tmp401
	bt.s	.L3400		!
	extu.b	r1,r1	! native_bodies_enabled, pretmp_131
	bra	.L3273	!
	tst	r1,r1	! pretmp_131
.L3400:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.l	.L3296,r3	!, tmp405
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.w	.L3297,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	add	r7,r3	! _1, tmp405
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	cmp/hi	r2,r3	! tmp406, tmp405
	bt	.L3399		!
	bra	.L3274	!
	tst	r1,r1	! pretmp_131
.L3399:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:68:     if(native_bodies_enabled &&
	tst	r1,r1	! pretmp_131
	bt	.L3195		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_objects.inc:256: return pc<0x45400u && pages[pc>>8];
	mov.l	.L3298,r1	!, tmp408
	cmp/hi	r1,r7	! tmp408, _1
	bt.s	.L3218		!
	mov	r7,r1	! _1, tmp410
	mov.l	.L3299,r2	!, tmp409
	shlr8	r1	!, tmp410
	mov	r1,r0	! tmp410,
	mov.b	@(r0,r2),r1	! pages, tmp411
	tst	r1,r1	! tmp411
	bf	.L3217		!
.L3218:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.l	.L3300,r2	!, tmp413
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.w	.L3301,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	add	r7,r2	! _1, tmp413
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	cmp/hi	r1,r2	! tmp414, tmp413
	bf	.L3217		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:70:         cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
	mov.l	.L3302,r0	!, tmp415
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.w	.L3303,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:70:         cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
	add	r7,r0	! _1, tmp415
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	cmp/hi	r1,r0	! tmp416, tmp415
	bt	.L3195		!
	.align 2
.L3217:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L3304,r0	!, tmp403
	jsr	@r0
	nop	! tmp403
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:524:     }else if(fuse_native_functions())return 1;
	tst	r0,r0	! _91
	bt.s	.L3195		!
	mov	#1,r0	!, <retval>
.L3282:
	.align 2
.L3402:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:530: }
	lds.l	@r15+,pr	!,
	rts		
	mov.l	@r15+,r8	!,
	.align 1
.L3249:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:523:         if(fuse_native_routines())return 1;
	mov.l	.L3305,r0	!, tmp398
	jsr	@r0
	nop	! tmp398
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:523:         if(fuse_native_routines())return 1;
	tst	r0,r0	! _28
	bf.s	.L3402		!
	mov	#1,r0	!, <retval>
	.align 2
.L3195:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:301:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L3306,r1	!, tmp267
	mov.b	@r1,r1	! native_slice_callbacks_trusted, native_slice_callbacks_trusted
	tst	r1,r1	! native_slice_callbacks_trusted
	bt.s	.L3403		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:301:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L3307,r1	!, tmp417
	mov.b	@r1,r1	! native_routines_enabled, native_routines_enabled
	tst	r1,r1	! native_routines_enabled
	bt	.L3403		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:301:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L3308,r1	!, tmp420
	mov.b	@r1,r1	! native_functions_enabled, native_functions_enabled
	tst	r1,r1	! native_functions_enabled
	bt	.L3403		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:302:        !native_functions_enabled || !native_bodies_enabled ||
	mov.l	.L3309,r1	!, tmp423
	mov.b	@r1,r1	! native_bodies_enabled, native_bodies_enabled
	tst	r1,r1	! native_bodies_enabled
	bt	.L3403		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:303:        !native_hot_rom(cpu.pc,2))return 0;
	mov.l	@(0,r8),r0	! cpu.pc, _110
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r0,r1	! _110, tmp519
	shlr	r1		! tmp519
	bt	.L3234		!
	mov.l	.L3310,r1	!, tmp436
	cmp/hi	r1,r0	! tmp436, _110
	bt	.L3234		!
	bra	.L3275
	nop	!
	.align 2
.L3234:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:306:     return kind?native_hot_run(opcode,kind):0;
	mov	#0,r0	!, <retval>
.L3191:
	.align 2
.L3403:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:530: }
	lds.l	@r15+,pr	!,
	rts		
	mov.l	@r15+,r8	!,
	.align 1
.L3271:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov.w	.L3311,r2	!,
	add	r7,r2	! _1, tmp291
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	cmp/hi	r1,r2	! tmp292, tmp291
	bt	.L3397		!
	bra	.L3276
	nop	!
.L3397:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.l	.L3312,r1	!, tmp294
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.w	.L3313,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	add	r7,r1	! _1, tmp294
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	cmp/hi	r2,r1	! tmp298, tmp294
	bf	.L3366		!
	mov.l	.L3314,r1	!, tmp300
	cmp/eq	r1,r7	! tmp300, _1
	bf	.L3396		!
.L3366:
	bra	.L3247
	nop	!
.L3396:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_kernels.inc:35:     if(cpu.pc==0x1145au)return fuse_native_tile_query();
	mov.l	.L3315,r1	!, tmp304
	cmp/eq	r1,r7	! tmp304, _1
	bf	.L3201		!
	bra	.L3277
	nop	!
.L3201:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:501:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.l	.L3316,r2	!, tmp308
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:501:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.w	.L3317,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:501:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	add	r7,r2	! _1, tmp308
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:501:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	cmp/hi	r1,r2	! tmp309, tmp308
	bt	.L3203		!
	bra	.L3278
	nop	!
.L3203:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:502:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.w	.L3318,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:502:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.w	.L3319,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:502:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	add	r7,r2	! _1, tmp313
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:502:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	cmp/hi	r1,r2	! tmp314, tmp313
	bt	.L3205		!
	bra	.L3279
	nop	!
.L3205:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:505:     if(cpu.pc==0x1148u || cpu.pc==0x115cu){
	mov.w	.L3320,r1	!,
	cmp/eq	r1,r7	! tmp525, tmp524
	bt.s	.L3370		!
	add	#20,r1	!, tmp323
	cmp/eq	r1,r7	! tmp323, _1
	bf	.L3392		!
.L3370:
	bra	.L3248
	nop	!
.L3392:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:511:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L3321,r1	!,
	mov.w	.L3322,r2	!,
	cmp/eq	r1,r7	! tmp328, _1
	movt	r1		! tmp329
	cmp/eq	r2,r7	! tmp331, _1
	movt	r2		! tmp521
	or	r2,r1		! tmp521, tmp333
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:511:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L3323,r2	!,
	cmp/eq	r2,r7	! tmp335, _1
	movt	r2		! tmp336
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:512:        cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
	or	r2,r1		! tmp336, tmp338
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:511:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L3324,r2	!,
	cmp/eq	r2,r7	! tmp340, _1
	movt	r2		! tmp341
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:512:        cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
	or	r1,r2		! tmp338, tmp343
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:511:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.l	.L3325,r1	!, tmp345
	cmp/eq	r1,r7	! tmp345, _1
	movt	r1		! tmp346
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:512:        cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
	or	r1,r2		! tmp346, tmp348
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:512:        cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
	mov.l	.L3326,r1	!, tmp350
	cmp/eq	r1,r7	! tmp350, _1
	movt	r1		! tmp351
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:512:        cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
	or	r2,r1		! tmp348, tmp355
	tst	r1,r1	! tmp355
	bf	.L3208		!
	mov.w	.L3327,r1	!,
	cmp/eq	r1,r7	! tmp527, tmp526
	bt	.L3208		!
	bra	.L3280	!
	mov	#-9,r1	!, tmp361
.L3208:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:515:        if(fuse_native_iterations())return 1;
	mov.l	.L3328,r0	!, tmp380
	jsr	@r0
	nop	! tmp380
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:515:        if(fuse_native_iterations())return 1;
	tst	r0,r0	! _19
	bf.s	.L3402		!
	mov	#1,r0	!, <retval>
	bra	.L3196	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3272:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:519:     if(cpu.pc-0x25d24u<=0x50u && fuse_native_sort_tail())return 1;
	mov.l	.L3329,r0	!, tmp385
	jsr	@r0
	nop	! tmp385
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:519:     if(cpu.pc-0x25d24u<=0x50u && fuse_native_sort_tail())return 1;
	tst	r0,r0	! _22
	bt	.L3379		!
	bra	.L3402	!
	mov	#1,r0	!, <retval>
.L3379:
	bra	.L3210	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3290:
	.short	-12568
.L3291:
	.short	743
.L3295:
	.short	1661
.L3297:
	.short	707
.L3301:
	.short	353
.L3303:
	.short	3371
.L3311:
	.short	-4424
.L3313:
	.short	291
.L3317:
	.short	247
.L3318:
	.short	-12604
.L3319:
	.short	581
.L3320:
	.short	4424
.L3321:
	.short	1156
.L3322:
	.short	1162
.L3323:
	.short	1168
.L3324:
	.short	1174
.L3327:
	.short	1434
.L3330:
	.align 2
.L3283:
	.long	_cpu+64
.L3284:
	.long	286775
.L3285:
	.long	_native_dispatch_pages
.L3286:
	.long	_native_dispatch_entries
.L3287:
	.long	_bit.6780
.L3288:
	.long	_entry_low_byte.6907
.L3289:
	.long	-154916
.L3292:
	.long	-154892
.L3309:
	.long	_native_bodies_enabled.lto_priv.218
.L3294:
	.long	-69126
.L3296:
	.long	-73248
.L3298:
	.long	283647
.L3299:
	.long	_pages.4508
.L3300:
	.long	-141880
.L3302:
	.long	-283404
.L3304:
	.long	_fuse_native_bodies
.L3305:
	.long	_fuse_native_routines.lto_priv.228
.L3306:
	.long	_native_slice_callbacks_trusted.lto_priv.215
.L3307:
	.long	_native_routines_enabled.lto_priv.216
.L3308:
	.long	_native_functions_enabled.lto_priv.217
.L3310:
	.long	786430
.L3312:
	.long	-210250
.L3314:
	.long	73284
.L3315:
	.long	70746
.L3316:
	.long	-140730
.L3325:
	.long	73236
.L3326:
	.long	154916
.L3328:
	.long	_fuse_native_iterations.lto_priv.230
.L3329:
	.long	_fuse_native_sort_tail.lto_priv.229
	.align 1
.L3275:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:304:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	.L3331,r1	!, tmp437
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:304:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	@r1,r1	! program, program
	add	r1,r0	! program, _113
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _113
	bf	.L3389		!
	bra	.L3281	!
	mov.w	@r0,r4	! MEM[(const M68kRomWord * {ref-all})_113],
.L3389:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r1	! MEM[(const u8 *)_113],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _113, MEM[(const u8 *)_113 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r1,r1	! MEM[(const u8 *)_113], tmp517
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r4	! MEM[(const u8 *)_113 + 1B], MEM[(const u8 *)_113 + 1B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r1,r1	! tmp517, tmp518
	or	r1,r4		! tmp518, _118
.L3220:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:12:     switch(opcode>>12){
	mov	r4,r1	! _118, tmp449
	shlr8	r1	!, tmp449
	shlr2	r1	!, tmp449
	shlr2	r1	!, tmp449
	mov	#7,r2	!, tmp451
	cmp/hi	r2,r1	! tmp451, tmp449
	bt	.L3374		!
	mova	.L3222,r0	!
	mov.b	@(r0,r1),r1	! tmp449, tmp453
	extu.b	r1,r1	! tmp453
	braf	r1
	nop	! tmp453
.L3223:
.L3332:
	.align 2
.L3331:
	.long	_program.lto_priv.219
	.align 2
.L3222:
	.byte	.L3228-.L3223
	.byte	.L3227-.L3223
	.byte	.L3227-.L3223
	.byte	.L3227-.L3223
	.byte	.L3226-.L3223
	.byte	.L3225-.L3223
	.byte	.L3235-.L3223
	.byte	.L3221-.L3223
	.align 1
.L3235:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:21:     case 6:return HOT_BRANCH;
	mov	#1,r5	!, _117
.L3224:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:306:     return kind?native_hot_run(opcode,kind):0;
	mov.l	.L3333,r0	!, tmp513
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:530: }
	lds.l	@r15+,pr	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:306:     return kind?native_hot_run(opcode,kind):0;
	jmp	@r0	! tmp513
	mov.l	@r15+,r8	!,
	.align 1
.L3225:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:23:     case 5:return (opcode&0xf0f8u)==0x50c8u?HOT_DBCC:HOT_NONE;
	mov.w	.L3334,r1	!,
	mov.w	.L3335,r2	!,
	and	r4,r1	! _118, tmp493
	cmp/eq	r2,r1	! tmp492, tmp493
	bt	.L3388		!
.L3374:
	bra	.L3403	!
	mov	#0,r0	!, <retval>
.L3388:
	bra	.L3224	!
	mov	#6,r5	!, _117
	.align 1
.L3226:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:25:         if(opcode==0x4e75u)return HOT_RTS;
	mov.w	.L3336,r1	!,
	cmp/eq	r1,r4	! tmp496, _118
	bf.s	.L3387		!
	add	#-4,r1	!, tmp499
	bra	.L3224	!
	mov	#3,r5	!, _117
.L3387:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:26:         if(opcode==0x4e71u)return HOT_NOP;
	cmp/eq	r1,r4	! tmp499, _118
	bf.s	.L3386		!
	mov	#-128,r1	!, tmp502
	bra	.L3224	!
	mov	#4,r5	!, _117
.L3386:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:27:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L3337,r2	!,
	and	r4,r1	! _118, tmp505
	cmp/eq	r2,r1	! tmp504, tmp505
	bt	.L3245		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:27:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L3342,r1	!,
	mov.w	.L3339,r2	!,
	and	r4,r1	! _118, tmp511
	cmp/eq	r2,r1	! tmp510, tmp511
	bf.s	.L3377		!
	mov	#0,r0	!, <retval>
.L3245:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:28:            (opcode&0xf1c0u)==0x41c0u)return HOT_CONTROL;
	bra	.L3224	!
	mov	#5,r5	!, _117
	.align 1
.L3227:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:16:         return (((opcode>>6)&7u)-3u<=1u)?HOT_NONE:HOT_MOVE;
	mov	r4,r0	! _118, tmp456
	shlr2	r0	!, tmp456
	shlr2	r0	!, tmp456
	shlr2	r0	!, tmp456
	and	#7,r0	!, tmp459
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:16:         return (((opcode>>6)&7u)-3u<=1u)?HOT_NONE:HOT_MOVE;
	add	#-3,r0	!, tmp460
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:16:         return (((opcode>>6)&7u)-3u<=1u)?HOT_NONE:HOT_MOVE;
	mov	#1,r1	!, tmp461
	cmp/hi	r1,r0	! tmp461, tmp460
	mov	#7,r5	!, _117
	bf.s	.L3377		!
	mov	#0,r0	!, <retval>
	bra	.L3224
	nop	!
	.align 1
.L3221:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:22:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	mov.w	.L3343,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:303:        !native_hot_rom(cpu.pc,2))return 0;
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:22:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	tst	r1,r4	!, _118
	bf.s	.L3377		!
	mov	#2,r5	!, _117
	bra	.L3224
	nop	!
	.align 1
.L3228:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	mov.w	.L3341,r2	!,
	mov	#-64,r1	!, tmp463
	and	r4,r1	! _118, tmp466
	cmp/eq	r2,r1	! tmp465, tmp466
	bt	.L3238		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	mov.w	.L3342,r1	!,
	mov.w	.L3343,r2	!,
	and	r4,r1	! _118, tmp472
	cmp/eq	r2,r1	! tmp471, tmp472
	bt	.L3238		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:19:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	mov.w	.L3344,r1	!,
	mov.w	.L3345,r2	!,
	and	r4,r1	! _118, tmp478
	cmp/eq	r2,r1	! tmp477, tmp478
	bf.s	.L3377		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:19:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	mov.w	.L3347,r2	!,
	mov.w	.L3347,r1	!,
	and	r4,r2	! _118, tmp483
	cmp/eq	r1,r2	! tmp482, tmp483
	bf	.L3385		!
.L3377:
	bra	.L3191
	nop	!
.L3385:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:19:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	bra	.L3224	!
	mov	#9,r5	!, _117
	.align 1
.L3273:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	bf	.L3378		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L3348,r0	!, tmp404
	jsr	@r0
	nop	! tmp404
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:524:     }else if(fuse_native_functions())return 1;
	tst	r0,r0	! _91
	bf	.L3380		!
	bra	.L3195
	nop	!
	.align 1
.L3274:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	bt	.L3384		!
.L3378:
	bra	.L3217
	nop	!
.L3384:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.l	.L3349,r0	!, tmp407
	jsr	@r0
	nop	! tmp407
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:524:     }else if(fuse_native_functions())return 1;
	tst	r0,r0	! _91
	bf	.L3380		!
.L3381:
	bra	.L3195
	nop	!
	.align 1
.L3278:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:501:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.l	.L3350,r0	!, tmp310
	jsr	@r0
	nop	! tmp310
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:501:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	tst	r0,r0	! _7
	bf	.L3380		!
	bra	.L3203	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3276:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov.l	.L3351,r0	!, tmp293
	jsr	@r0
	nop	! tmp293
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:500:     if(fuse_native_kernels())return 1;
	tst	r0,r0	! _80
.L3404:
	bf	.L3380		!
	bra	.L3201	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3279:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:502:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.l	.L3352,r0	!, tmp315
	jsr	@r0
	nop	! tmp315
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:502:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	tst	r0,r0	! _10
	bt	.L3390		!
.L3380:
	bra	.L3402	!
	mov	#1,r0	!, <retval>
.L3390:
	bra	.L3205	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3248:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:506:         if(fuse_poll_iterations())return 1;
	mov.l	.L3353,r0	!, tmp326
	jsr	@r0
	nop	! tmp326
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:506:         if(fuse_poll_iterations())return 1;
	tst	r0,r0	! _14
	bt	.L3381		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:500:     if(fuse_native_kernels())return 1;
	bra	.L3282	!
	mov	#1,r0	!, <retval>
	.align 1
.L3247:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.l	.L3354,r0	!, tmp303
	jsr	@r0
	nop	! tmp303
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:500:     if(fuse_native_kernels())return 1;
	bra	.L3404	!
	tst	r0,r0	! _80
	.align 1
.L3281:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L3220	!
	extu.w	r4,r4	! MEM[(const M68kRomWord * {ref-all})_113], _118
	.align 1
.L3277:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_kernels.inc:35:     if(cpu.pc==0x1145au)return fuse_native_tile_query();
	mov.l	.L3355,r0	!, tmp305
	jsr	@r0
	nop	! tmp305
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:500:     if(fuse_native_kernels())return 1;
	bra	.L3404	!
	tst	r0,r0	! _80
	.align 1
.L3280:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:512:        cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
	mov.w	.L3356,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:513:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	and	r7,r1	! _1, tmp360
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:512:        cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
	cmp/eq	r2,r1	! tmp363, tmp360
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:513:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	mov.w	.L3357,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:512:        cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
	movt	r1		! tmp364
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:513:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	cmp/eq	r2,r7	! tmp366, _1
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:513:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	movt	r2		! tmp520
	or	r1,r2		! tmp364, tmp368
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:513:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	mov.w	.L3358,r1	!,
	cmp/eq	r1,r7	! tmp370, _1
	movt	r1		! tmp371
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/board.c:513:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	or	r2,r1		! tmp368, tmp373
	tst	r1,r1	! tmp375
	bf	.L3382		!
	mov.w	.L3359,r1	!,
	cmp/eq	r1,r7	! tmp377, _1
	bf	.L3383		!
.L3382:
	bra	.L3208
	nop	!
.L3383:
	bra	.L3196
	nop	!
	.align 1
.L3238:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	bra	.L3224	!
	mov	#8,r5	!, _117
	bra	.L3224
	nop	!
	.align 1
.L3334:
	.short	-3848
.L3335:
	.short	20680
.L3336:
	.short	20085
.L3337:
	.short	20096
.L3342:
	.short	-3648
.L3339:
	.short	16832
.L3343:
	.short	256
.L3341:
	.short	2048
.L3344:
	.short	-256
.L3345:
	.short	3072
.L3347:
	.short	192
.L3356:
	.short	1094
.L3357:
	.short	12948
.L3358:
	.short	13040
.L3359:
	.short	12634
.L3360:
	.align 2
.L3333:
	.long	_native_hot_run
.L3348:
	.long	_fuse_native_movement.lto_priv.235
.L3349:
	.long	_fuse_native_collision.lto_priv.234
.L3350:
	.long	_fuse_native_title_wait.lto_priv.233
.L3351:
	.long	_fuse_native_polls.lto_priv.238
.L3352:
	.long	_fuse_native_sprite_driver.lto_priv.232
.L3353:
	.long	_fuse_poll_iterations.lto_priv.231
.L3354:
	.long	_fuse_native_object_walk.lto_priv.237
.L3355:
	.long	_fuse_native_tile_query.lto_priv.236
	.size	_board_fuse_step.lto_priv.172, .-_board_fuse_step.lto_priv.172
