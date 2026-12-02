_board_fuse_step.lto_priv.172:
	mov.l	r8,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:460:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	mov.l	.L3282,r8	!, tmp501
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_dispatch.inc:208:     if(pc>=0x46038u)return 0;
	mov.l	.L3283,r1	!, tmp262
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:460:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	mov.l	@(0,r8),r7	! cpu.pc, _1
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_dispatch.inc:208:     if(pc>=0x46038u)return 0;
	cmp/hi	r1,r7	! tmp262, _1
	bt.s	.L3195		!
	sts.l	pr,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_dispatch.inc:209:     unsigned page=native_dispatch_pages[pc>>8];
	mov.l	.L3284,r2	!, tmp267
	mov	r7,r1	! _1, tmp268
	shlr8	r1	!, tmp268
	mov	r1,r0	! tmp268,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r7,r1	! _1, tmp271
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_dispatch.inc:209:     unsigned page=native_dispatch_pages[pc>>8];
	mov.b	@(r0,r2),r2	! native_dispatch_pages,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp271
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp271
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	and	r3,r1	!, tmp272
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	extu.b	r2,r3	!, tmp273
	mov.l	.L3285,r2	!, tmp266
	shll2	r3	!, tmp273
	shll2	r3	!, tmp273
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r1,r0	! tmp272,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	add	r3,r2	! tmp273, tmp274
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r1	!, tmp277
	mov.l	.L3286,r3	!, tmp276
	and	r7,r1	! _1, tmp277
	mov.b	@(r0,r2),r2	! native_dispatch_entries, tmp509
	mov	r1,r0	! tmp277,
	mov.b	@(r0,r3),r1	! bit, tmp508
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:460:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	tst	r1,r2	! tmp508, tmp509
	bt.s	.L3195		!
	extu.b	r7,r1	! _1, _1
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:473:     if(entry_low_byte[cpu.pc&255u]){
	mov.l	.L3287,r2	!, tmp283
	mov	r1,r0	! _1,
	mov.b	@(r0,r2),r1	! entry_low_byte, tmp285
	tst	r1,r1	! tmp285
	bf.s	.L3271		!
	mov	#37,r1	!, tmp288
.L3196:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	mov.w	.L3288,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	mov.w	.L3289,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	add	r7,r1	! _1, tmp374
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	cmp/hi	r2,r1	! tmp378, tmp374
	bf.s	.L3248		!
	mov	#107,r2	!, tmp383
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	mov.l	.L3290,r1	!, tmp379
	add	r7,r1	! _1, tmp379
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	cmp/hi	r2,r1	! tmp383, tmp379
	bf	.L3248		!
	mov.l	.L3305,r1	!, tmp385
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L3292,r3	!, tmp387
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.w	.L3293,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	add	r7,r3	! _1, tmp387
	mov.b	@r1,r1	! native_bodies_enabled,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	cmp/hi	r2,r3	! tmp388, tmp387
	bt.s	.L3397		!
	extu.b	r1,r1	! native_bodies_enabled, pretmp_124
	bra	.L3272	!
	tst	r1,r1	! pretmp_124
.L3397:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.l	.L3294,r3	!, tmp391
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.w	.L3295,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	add	r7,r3	! _1, tmp391
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	cmp/hi	r2,r3	! tmp392, tmp391
	bt	.L3396		!
	bra	.L3273	!
	tst	r1,r1	! pretmp_124
.L3396:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:68:     if(native_bodies_enabled &&
	tst	r1,r1	! pretmp_124
	bt	.L3195		!
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_objects.inc:256: return pc<0x45400u && pages[pc>>8];
	mov.l	.L3296,r1	!, tmp394
	cmp/hi	r1,r7	! tmp394, _1
	bt.s	.L3217		!
	mov	r7,r1	! _1, tmp396
	mov.l	.L3297,r2	!, tmp395
	shlr8	r1	!, tmp396
	mov	r1,r0	! tmp396,
	mov.b	@(r0,r2),r1	! pages, tmp397
	tst	r1,r1	! tmp397
	bf	.L3358		!
.L3217:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.l	.L3298,r2	!, tmp399
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.w	.L3299,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	add	r7,r2	! _1, tmp399
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	cmp/hi	r1,r2	! tmp400, tmp399
	bt	.L3373		!
.L3358:
	bra	.L3216
	nop	!
.L3373:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:70:         cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
	mov.l	.L3300,r0	!, tmp401
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.w	.L3301,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:70:         cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
	add	r7,r0	! _1, tmp401
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	cmp/hi	r1,r0	! tmp402, tmp401
	bf	.L3216		!
	.align 2
.L3195:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:301:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L3302,r1	!, tmp263
	mov.b	@r1,r1	! native_slice_callbacks_trusted, native_slice_callbacks_trusted
	tst	r1,r1	! native_slice_callbacks_trusted
	bt	.L3233		!
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:301:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L3303,r1	!, tmp403
	mov.b	@r1,r1	! native_routines_enabled, native_routines_enabled
	tst	r1,r1	! native_routines_enabled
	bt	.L3233		!
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:301:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L3304,r1	!, tmp406
	mov.b	@r1,r1	! native_functions_enabled, native_functions_enabled
	tst	r1,r1	! native_functions_enabled
	bt.s	.L3398		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:302:        !native_functions_enabled || !native_bodies_enabled ||
	mov.l	.L3305,r1	!, tmp409
	mov.b	@r1,r1	! native_bodies_enabled, native_bodies_enabled
	tst	r1,r1	! native_bodies_enabled
	bt	.L3398		!
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:303:        !native_hot_rom(cpu.pc,2))return 0;
	mov.l	@(0,r8),r0	! cpu.pc, _103
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r0,r1	! _103, tmp505
	shlr	r1		! tmp505
	bt	.L3233		!
	mov.l	.L3306,r1	!, tmp422
	cmp/hi	r1,r0	! tmp422, _103
	bt	.L3233		!
	bra	.L3274
	nop	!
	.align 2
.L3233:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:306:     return kind?native_hot_run(opcode,kind):0;
	mov	#0,r0	!, <retval>
.L3191:
	.align 2
.L3398:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:502: }
	lds.l	@r15+,pr	!,
	rts
	mov.l	@r15+,r8	!,
	.align 1
.L3248:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:495:         if(fuse_native_routines())return 1;
	mov.l	.L3307,r0	!, tmp384
	jsr	@r0
	nop	! tmp384
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:495:         if(fuse_native_routines())return 1;
	tst	r0,r0	! _25
	bt	.L3195		!
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:475:     if(fuse_native_kernels())return 1;
	mov	#1,r0	!, <retval>
.L3280:
.L3399:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:502: }
	lds.l	@r15+,pr	!,
	rts
	mov.l	@r15+,r8	!,
	.align 1
.L3271:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov.w	.L3308,r2	!,
	add	r7,r2	! _1, tmp287
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	cmp/hi	r1,r2	! tmp288, tmp287
	bt	.L3393		!
	bra	.L3275
	nop	!
.L3393:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.l	.L3309,r1	!, tmp290
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.w	.L3310,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	add	r7,r1	! _1, tmp290
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	cmp/hi	r2,r1	! tmp294, tmp290
	bf	.L3361		!
	mov.l	.L3311,r1	!, tmp296
	cmp/eq	r1,r7	! tmp296, _1
	bf	.L3392		!
.L3361:
	bra	.L3246
	nop	!
.L3392:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_kernels.inc:35:     if(cpu.pc==0x1145au)return fuse_native_tile_query();
	mov.l	.L3312,r1	!, tmp300
	cmp/eq	r1,r7	! tmp300, _1
	bf	.L3201		!
	bra	.L3276
	nop	!
.L3201:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.l	.L3313,r2	!, tmp304
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.w	.L3314,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	add	r7,r2	! _1, tmp304
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	cmp/hi	r1,r2	! tmp305, tmp304
	bt	.L3203		!
	bra	.L3277
	nop	!
.L3203:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.w	.L3315,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.w	.L3316,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	add	r7,r2	! _1, tmp309
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	cmp/hi	r1,r2	! tmp310, tmp309
	bt	.L3205		!
	bra	.L3278
	nop	!
.L3205:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:480:     if(cpu.pc==0x1148u || cpu.pc==0x115cu){
	mov.w	.L3317,r1	!,
	cmp/eq	r1,r7	! tmp511, tmp510
	bt.s	.L3365		!
	add	#20,r1	!, tmp319
	cmp/eq	r1,r7	! tmp319, _1
	bf	.L3388		!
.L3365:
	bra	.L3247
	nop	!
.L3388:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:486:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L3318,r1	!,
	cmp/eq	r1,r7	! tmp324, _1
	add	#6,r1	!, tmp327
	movt	r2		! tmp325
	cmp/eq	r1,r7	! tmp327, _1
	movt	r1		! tmp507
	or	r2,r1		! tmp325, tmp329
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:486:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L3319,r2	!,
	cmp/eq	r2,r7	! tmp331, _1
	movt	r2		! tmp332
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r1,r2		! tmp329, tmp334
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:486:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L3320,r1	!,
	cmp/eq	r1,r7	! tmp336, _1
	movt	r1		! tmp337
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r1,r2		! tmp337, tmp339
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:486:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.l	.L3321,r1	!, tmp341
	cmp/eq	r1,r7	! tmp341, _1
	movt	r1		! tmp342
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r2,r1		! tmp339, tmp346
	tst	r1,r1	! tmp346
	bf	.L3208		!
	mov.l	.L3322,r1	!, tmp513
	cmp/eq	r1,r7	! tmp513, tmp512
	bt	.L3208		!
	bra	.L3279	!
	mov	#-9,r1	!, tmp352
.L3208:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:490:        if(fuse_native_iterations())return 1;
	mov.l	.L3323,r0	!, tmp371
	jsr	@r0
	nop	! tmp371
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:490:        if(fuse_native_iterations())return 1;
	tst	r0,r0	! _19
	bf.s	.L3399		!
	mov	#1,r0	!, <retval>
	bra	.L3196	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3272:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	bt	.L3213		!
.L3216:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L3324,r0	!, tmp389
	jsr	@r0
	nop	! tmp389
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:496:     }else if(fuse_native_functions())return 1;
	tst	r0,r0	! _84
	bt	.L3367		!
.L3269:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:475:     if(fuse_native_kernels())return 1;
	bra	.L3280	!
	mov	#1,r0	!, <retval>
	.align 1
.L3288:
	.short	-12568
.L3289:
	.short	743
.L3293:
	.short	1661
.L3295:
	.short	707
.L3299:
	.short	353
.L3301:
	.short	3371
.L3308:
	.short	-4424
.L3310:
	.short	291
.L3314:
	.short	247
.L3315:
	.short	-12604
.L3316:
	.short	581
.L3317:
	.short	4424
.L3318:
	.short	1156
.L3319:
	.short	1168
.L3320:
	.short	1174
.L3325:
	.align 2
.L3282:
	.long	_cpu+64
.L3283:
	.long	286775
.L3284:
	.long	_native_dispatch_pages
.L3285:
	.long	_native_dispatch_entries
.L3286:
	.long	_bit.6600
.L3287:
	.long	_entry_low_byte.6727
.L3290:
	.long	-154892
.L3305:
	.long	_native_bodies_enabled.lto_priv.218
.L3292:
	.long	-69126
.L3294:
	.long	-73248
.L3296:
	.long	283647
.L3297:
	.long	_pages.4328
.L3298:
	.long	-141880
.L3300:
	.long	-283404
.L3302:
	.long	_native_slice_callbacks_trusted.lto_priv.215
.L3303:
	.long	_native_routines_enabled.lto_priv.216
.L3304:
	.long	_native_functions_enabled.lto_priv.217
.L3306:
	.long	786430
.L3307:
	.long	_fuse_native_routines.lto_priv.228
.L3309:
	.long	-210250
.L3311:
	.long	73284
.L3312:
	.long	70746
.L3313:
	.long	-140730
.L3321:
	.long	73236
.L3322:
	.long	154916
.L3323:
	.long	_fuse_native_iterations.lto_priv.229
.L3324:
	.long	_fuse_native_bodies
	.align 1
.L3274:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:304:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	.L3326,r1	!, tmp423
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:304:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	@r1,r1	! program, program
	add	r1,r0	! program, _106
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _106
	bf	.L3386		!
	bra	.L3281	!
	mov.w	@r0,r4	! MEM[(const M68kRomWord * {ref-all})_106],
.L3386:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r1	! MEM[(const u8 *)_106],
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _106, MEM[(const u8 *)_106 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r1,r1	! MEM[(const u8 *)_106], tmp503
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r4	! MEM[(const u8 *)_106 + 1B], MEM[(const u8 *)_106 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r1,r1	! tmp503, tmp504
	or	r1,r4		! tmp504, _111
.L3219:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:12:     switch(opcode>>12){
	mov	r4,r1	! _111, tmp435
	shlr8	r1	!, tmp435
	shlr2	r1	!, tmp435
	shlr2	r1	!, tmp435
	mov	#7,r2	!, tmp437
	cmp/hi	r2,r1	! tmp437, tmp435
	bt	.L3369		!
	mova	.L3221,r0	!
	mov.b	@(r0,r1),r1	! tmp435, tmp439
	extu.b	r1,r1	! tmp439
	braf	r1
	nop	! tmp439
.L3222:
.L3327:
	.align 2
.L3326:
	.long	_program.lto_priv.219
	.align 2
.L3221:
	.byte	.L3227-.L3222
	.byte	.L3226-.L3222
	.byte	.L3226-.L3222
	.byte	.L3226-.L3222
	.byte	.L3225-.L3222
	.byte	.L3224-.L3222
	.byte	.L3234-.L3222
	.byte	.L3220-.L3222
	.align 1
.L3213:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L3328,r0	!, tmp390
	jsr	@r0
	nop	! tmp390
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:496:     }else if(fuse_native_functions())return 1;
	tst	r0,r0	! _84
	bf	.L3269		!
.L3367:
	bra	.L3195
	nop	!
	.align 1
.L3234:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:21:     case 6:return HOT_BRANCH;
	mov	#1,r5	!, _110
.L3223:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:306:     return kind?native_hot_run(opcode,kind):0;
	mov.l	.L3329,r0	!, tmp499
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:502: }
	lds.l	@r15+,pr	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:306:     return kind?native_hot_run(opcode,kind):0;
	jmp	@r0	! tmp499
	mov.l	@r15+,r8	!,
	.align 1
.L3220:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:22:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	mov.w	.L3339,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:303:        !native_hot_rom(cpu.pc,2))return 0;
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:22:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	tst	r1,r4	!, _111
	bf.s	.L3370		!
	mov	#2,r5	!, _110
	bra	.L3223
	nop	!
	.align 1
.L3224:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:23:     case 5:return (opcode&0xf0f8u)==0x50c8u?HOT_DBCC:HOT_NONE;
	mov.w	.L3331,r1	!,
	mov.w	.L3332,r2	!,
	and	r4,r1	! _111, tmp479
	cmp/eq	r2,r1	! tmp478, tmp479
	bt	.L3385		!
.L3369:
	bra	.L3398	!
	mov	#0,r0	!, <retval>
.L3385:
	bra	.L3223	!
	mov	#6,r5	!, _110
	.align 1
.L3225:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:25:         if(opcode==0x4e75u)return HOT_RTS;
	mov.w	.L3333,r1	!,
	cmp/eq	r1,r4	! tmp482, _111
	bf.s	.L3383		!
	add	#-4,r1	!, tmp485
	bra	.L3223	!
	mov	#3,r5	!, _110
.L3383:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:26:         if(opcode==0x4e71u)return HOT_NOP;
	cmp/eq	r1,r4	! tmp485, _111
	bf.s	.L3382		!
	mov	#-128,r1	!, tmp488
	bra	.L3223	!
	mov	#4,r5	!, _110
.L3382:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:27:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L3334,r2	!,
	and	r4,r1	! _111, tmp491
	cmp/eq	r2,r1	! tmp490, tmp491
	bt	.L3244		!
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:27:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L3338,r1	!,
	mov.w	.L3336,r2	!,
	and	r4,r1	! _111, tmp497
	cmp/eq	r2,r1	! tmp496, tmp497
	bf.s	.L3370		!
	mov	#0,r0	!, <retval>
.L3244:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:28:            (opcode&0xf1c0u)==0x41c0u)return HOT_CONTROL;
	bra	.L3223	!
	mov	#5,r5	!, _110
	.align 1
.L3226:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:16:         return (((opcode>>6)&7u)-3u<=1u)?HOT_NONE:HOT_MOVE;
	mov	r4,r0	! _111, tmp442
	shlr2	r0	!, tmp442
	shlr2	r0	!, tmp442
	shlr2	r0	!, tmp442
	and	#7,r0	!, tmp445
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:16:         return (((opcode>>6)&7u)-3u<=1u)?HOT_NONE:HOT_MOVE;
	add	#-3,r0	!, tmp446
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:16:         return (((opcode>>6)&7u)-3u<=1u)?HOT_NONE:HOT_MOVE;
	mov	#1,r1	!, tmp447
	cmp/hi	r1,r0	! tmp447, tmp446
	mov	#7,r5	!, _110
	bf.s	.L3370		!
	mov	#0,r0	!, <retval>
	bra	.L3223
	nop	!
	.align 1
.L3227:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	mov.w	.L3337,r2	!,
	mov	#-64,r1	!, tmp449
	and	r4,r1	! _111, tmp452
	cmp/eq	r2,r1	! tmp451, tmp452
	bt	.L3237		!
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	mov.w	.L3338,r1	!,
	mov.w	.L3339,r2	!,
	and	r4,r1	! _111, tmp458
	cmp/eq	r2,r1	! tmp457, tmp458
	bt	.L3237		!
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:19:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	mov.w	.L3340,r1	!,
	mov.w	.L3341,r2	!,
	and	r4,r1	! _111, tmp464
	cmp/eq	r2,r1	! tmp463, tmp464
	bf.s	.L3370		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:19:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	mov.w	.L3343,r2	!,
	mov.w	.L3343,r1	!,
	and	r4,r2	! _111, tmp469
	cmp/eq	r1,r2	! tmp468, tmp469
	bf	.L3384		!
.L3370:
	bra	.L3191
	nop	!
.L3384:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:19:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	bra	.L3223	!
	mov	#9,r5	!, _110
	.align 1
.L3273:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	bt	.L3395		!
	bra	.L3216
	nop	!
.L3395:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.l	.L3344,r0	!, tmp393
	jsr	@r0
	nop	! tmp393
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:496:     }else if(fuse_native_functions())return 1;
	tst	r0,r0	! _84
	bt	.L3377		!
	bra	.L3269
	nop	!
.L3377:
	bra	.L3195
	nop	!
	.align 1
.L3277:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.l	.L3345,r0	!, tmp306
	jsr	@r0
	nop	! tmp306
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	tst	r0,r0	! _7
	bf	.L3376		!
	bra	.L3203	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3275:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov.l	.L3346,r0	!, tmp289
	jsr	@r0
	nop	! tmp289
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:475:     if(fuse_native_kernels())return 1;
	tst	r0,r0	! _73
.L3400:
	bf	.L3376		!
	bra	.L3201	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3278:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.l	.L3347,r0	!, tmp311
	jsr	@r0
	nop	! tmp311
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	tst	r0,r0	! _10
	bt	.L3380		!
.L3376:
	bra	.L3399	!
	mov	#1,r0	!, <retval>
.L3380:
	bra	.L3205	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3247:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:481:         if(fuse_poll_iterations())return 1;
	mov.l	.L3348,r0	!, tmp322
	jsr	@r0
	nop	! tmp322
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:481:         if(fuse_poll_iterations())return 1;
	tst	r0,r0	! _14
	bt	.L3377		!
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:475:     if(fuse_native_kernels())return 1;
	bra	.L3280	!
	mov	#1,r0	!, <retval>
	.align 1
.L3246:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.l	.L3349,r0	!, tmp299
	jsr	@r0
	nop	! tmp299
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:475:     if(fuse_native_kernels())return 1;
	bra	.L3400	!
	tst	r0,r0	! _73
	.align 1
.L3281:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L3219	!
	extu.w	r4,r4	! MEM[(const M68kRomWord * {ref-all})_106], _111
	.align 1
.L3276:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_kernels.inc:35:     if(cpu.pc==0x1145au)return fuse_native_tile_query();
	mov.l	.L3350,r0	!, tmp301
	jsr	@r0
	nop	! tmp301
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:475:     if(fuse_native_kernels())return 1;
	bra	.L3400	!
	tst	r0,r0	! _73
	.align 1
.L3279:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	mov.w	.L3351,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	and	r7,r1	! _1, tmp351
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	cmp/eq	r2,r1	! tmp354, tmp351
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	mov.w	.L3352,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	movt	r1		! tmp355
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	cmp/eq	r2,r7	! tmp357, _1
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	movt	r2		! tmp506
	or	r1,r2		! tmp355, tmp359
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	mov.w	.L3353,r1	!,
	cmp/eq	r1,r7	! tmp361, _1
	movt	r1		! tmp362
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/board.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	or	r2,r1		! tmp359, tmp364
	tst	r1,r1	! tmp366
	bf	.L3378		!
	mov.w	.L3354,r1	!,
	cmp/eq	r1,r7	! tmp368, _1
	bf	.L3379		!
.L3378:
	bra	.L3208
	nop	!
.L3379:
	bra	.L3196
	nop	!
	.align 1
.L3237:
! /workspace/scratch/2e50c771c446/caveman-r15-data-prefilter/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	bra	.L3223	!
	mov	#8,r5	!, _110
	bra	.L3223
	nop	!
	.align 1
.L3339:
	.short	256
.L3331:
	.short	-3848
.L3332:
	.short	20680
.L3333:
	.short	20085
.L3334:
	.short	20096
.L3338:
	.short	-3648
.L3336:
	.short	16832
.L3337:
	.short	2048
.L3340:
	.short	-256
.L3341:
	.short	3072
.L3343:
	.short	192
.L3351:
	.short	1094
.L3352:
	.short	12948
.L3353:
	.short	13040
.L3354:
	.short	12634
.L3355:
	.align 2
.L3328:
	.long	_fuse_native_movement.lto_priv.234
.L3329:
	.long	_native_hot_run
.L3344:
	.long	_fuse_native_collision.lto_priv.233
.L3345:
	.long	_fuse_native_title_wait.lto_priv.232
.L3346:
	.long	_fuse_native_polls.lto_priv.237
.L3347:
	.long	_fuse_native_sprite_driver.lto_priv.231
.L3348:
	.long	_fuse_poll_iterations.lto_priv.230
.L3349:
	.long	_fuse_native_object_walk.lto_priv.236
.L3350:
	.long	_fuse_native_tile_query.lto_priv.235
	.size	_board_fuse_step.lto_priv.172, .-_board_fuse_step.lto_priv.172
