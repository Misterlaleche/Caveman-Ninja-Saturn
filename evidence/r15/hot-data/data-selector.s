_board_fuse_step.lto_priv.172:
	mov.l	r8,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:460:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	mov.l	.L3281,r8	!, tmp491
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:208:     if(pc>=0x46038u)return 0;
	mov.l	.L3282,r1	!, tmp258
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:460:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	mov.l	@(0,r8),r7	! cpu.pc, _1
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:208:     if(pc>=0x46038u)return 0;
	cmp/hi	r1,r7	! tmp258, _1
	bt.s	.L3195		!
	sts.l	pr,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:209:     unsigned page=native_dispatch_pages[pc>>8];
	mov.l	.L3283,r2	!, tmp263
	mov	r7,r1	! _1, tmp264
	shlr8	r1	!, tmp264
	mov	r1,r0	! tmp264,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r7,r1	! _1, tmp267
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:209:     unsigned page=native_dispatch_pages[pc>>8];
	mov.b	@(r0,r2),r2	! native_dispatch_pages,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp267
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp267
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	and	r3,r1	!, tmp268
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	extu.b	r2,r3	!, tmp269
	mov.l	.L3284,r2	!, tmp262
	shll2	r3	!, tmp269
	shll2	r3	!, tmp269
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r1,r0	! tmp268,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	add	r3,r2	! tmp269, tmp270
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r1	!, tmp273
	mov.l	.L3285,r3	!, tmp272
	and	r7,r1	! _1, tmp273
	mov.b	@(r0,r2),r2	! native_dispatch_entries, tmp499
	mov	r1,r0	! tmp273,
	mov.b	@(r0,r3),r1	! bit, tmp498
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:460:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	tst	r1,r2	! tmp498, tmp499
	bt.s	.L3195		!
	extu.b	r7,r1	! _1, _1
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:473:     if(entry_low_byte[cpu.pc&255u]){
	mov.l	.L3286,r2	!, tmp279
	mov	r1,r0	! _1,
	mov.b	@(r0,r2),r1	! entry_low_byte, tmp281
	tst	r1,r1	! tmp281
	bf.s	.L3270		!
	mov	#37,r1	!, tmp284
.L3196:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	mov.w	.L3287,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	mov.w	.L3288,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	add	r7,r1	! _1, tmp370
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	cmp/hi	r2,r1	! tmp374, tmp370
	bf.s	.L3247		!
	mov	#107,r2	!, tmp379
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	mov.l	.L3289,r1	!, tmp375
	add	r7,r1	! _1, tmp375
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:494:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
	cmp/hi	r2,r1	! tmp379, tmp375
	bf	.L3247		!
	mov.l	.L3304,r1	!, tmp381
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L3291,r3	!, tmp383
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.w	.L3292,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	add	r7,r3	! _1, tmp383
	mov.b	@r1,r1	! native_bodies_enabled,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	cmp/hi	r2,r3	! tmp384, tmp383
	bt.s	.L3394		!
	extu.b	r1,r1	! native_bodies_enabled, pretmp_59
	bra	.L3271	!
	tst	r1,r1	! pretmp_59
.L3394:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.l	.L3293,r3	!, tmp387
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.w	.L3294,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	add	r7,r3	! _1, tmp387
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	cmp/hi	r2,r3	! tmp388, tmp387
	bt	.L3393		!
	bra	.L3272	!
	tst	r1,r1	! pretmp_59
.L3393:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:68:     if(native_bodies_enabled &&
	tst	r1,r1	! pretmp_59
	bt	.L3195		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_objects.inc:256: return pc<0x45400u && pages[pc>>8];
	mov.l	.L3295,r1	!, tmp390
	cmp/hi	r1,r7	! tmp390, _1
	bt.s	.L3217		!
	mov	r7,r1	! _1, tmp392
	mov.l	.L3296,r2	!, tmp391
	shlr8	r1	!, tmp392
	mov	r1,r0	! tmp392,
	mov.b	@(r0,r2),r1	! pages, tmp393
	tst	r1,r1	! tmp393
	bf	.L3357		!
.L3217:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.l	.L3297,r2	!, tmp395
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.w	.L3298,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	add	r7,r2	! _1, tmp395
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	cmp/hi	r1,r2	! tmp396, tmp395
	bt	.L3371		!
.L3357:
	bra	.L3216
	nop	!
.L3371:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:70:         cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
	mov.l	.L3299,r0	!, tmp397
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.w	.L3300,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:70:         cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
	add	r7,r0	! _1, tmp397
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	cmp/hi	r1,r0	! tmp398, tmp397
	bf	.L3216		!
	.align 2
.L3195:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:298:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L3301,r1	!, tmp259
	mov.b	@r1,r1	! native_slice_callbacks_trusted, native_slice_callbacks_trusted
	tst	r1,r1	! native_slice_callbacks_trusted
	bt	.L3233		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:298:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L3302,r1	!, tmp399
	mov.b	@r1,r1	! native_routines_enabled, native_routines_enabled
	tst	r1,r1	! native_routines_enabled
	bt	.L3233		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:298:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L3303,r1	!, tmp402
	mov.b	@r1,r1	! native_functions_enabled, native_functions_enabled
	tst	r1,r1	! native_functions_enabled
	bt.s	.L3395		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:299:        !native_functions_enabled || !native_bodies_enabled ||
	mov.l	.L3304,r1	!, tmp405
	mov.b	@r1,r1	! native_bodies_enabled, native_bodies_enabled
	tst	r1,r1	! native_bodies_enabled
	bt	.L3395		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:300:        !native_hot_rom(cpu.pc,2))return 0;
	mov.l	@(0,r8),r0	! cpu.pc, _103
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:31: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r0,r1	! _103, tmp495
	shlr	r1		! tmp495
	bt	.L3233		!
	mov.l	.L3305,r1	!, tmp418
	cmp/hi	r1,r0	! tmp418, _103
	bt	.L3233		!
	bra	.L3273
	nop	!
	.align 2
.L3233:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:303:     return kind?native_hot_run(opcode,kind):0;
	mov	#0,r0	!, <retval>
.L3191:
	.align 2
.L3395:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:502: }
	lds.l	@r15+,pr	!,
	rts
	mov.l	@r15+,r8	!,
	.align 1
.L3247:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:495:         if(fuse_native_routines())return 1;
	mov.l	.L3306,r0	!, tmp380
	jsr	@r0
	nop	! tmp380
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:495:         if(fuse_native_routines())return 1;
	tst	r0,r0	! _25
	bt	.L3195		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:475:     if(fuse_native_kernels())return 1;
	mov	#1,r0	!, <retval>
.L3279:
.L3396:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:502: }
	lds.l	@r15+,pr	!,
	rts
	mov.l	@r15+,r8	!,
	.align 1
.L3270:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov.w	.L3307,r2	!,
	add	r7,r2	! _1, tmp283
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	cmp/hi	r1,r2	! tmp284, tmp283
	bt	.L3390		!
	bra	.L3274
	nop	!
.L3390:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.l	.L3308,r1	!, tmp286
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.w	.L3309,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	add	r7,r1	! _1, tmp286
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	cmp/hi	r2,r1	! tmp290, tmp286
	bf	.L3360		!
	mov.l	.L3310,r1	!, tmp292
	cmp/eq	r1,r7	! tmp292, _1
	bf	.L3389		!
.L3360:
	bra	.L3245
	nop	!
.L3389:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:35:     if(cpu.pc==0x1145au)return fuse_native_tile_query();
	mov.l	.L3311,r1	!, tmp296
	cmp/eq	r1,r7	! tmp296, _1
	bf	.L3201		!
	bra	.L3275
	nop	!
.L3201:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.l	.L3312,r2	!, tmp300
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.w	.L3313,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	add	r7,r2	! _1, tmp300
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	cmp/hi	r1,r2	! tmp301, tmp300
	bt	.L3203		!
	bra	.L3276
	nop	!
.L3203:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.w	.L3314,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.w	.L3315,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	add	r7,r2	! _1, tmp305
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	cmp/hi	r1,r2	! tmp306, tmp305
	bt	.L3205		!
	bra	.L3277
	nop	!
.L3205:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:480:     if(cpu.pc==0x1148u || cpu.pc==0x115cu){
	mov.w	.L3316,r1	!,
	cmp/eq	r1,r7	! tmp501, tmp500
	bt.s	.L3364		!
	add	#20,r1	!, tmp315
	cmp/eq	r1,r7	! tmp315, _1
	bf	.L3385		!
.L3364:
	bra	.L3246
	nop	!
.L3385:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:486:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L3317,r1	!,
	cmp/eq	r1,r7	! tmp320, _1
	add	#6,r1	!, tmp323
	movt	r2		! tmp321
	cmp/eq	r1,r7	! tmp323, _1
	movt	r1		! tmp497
	or	r2,r1		! tmp321, tmp325
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:486:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L3318,r2	!,
	cmp/eq	r2,r7	! tmp327, _1
	movt	r2		! tmp328
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r1,r2		! tmp325, tmp330
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:486:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L3319,r1	!,
	cmp/eq	r1,r7	! tmp332, _1
	movt	r1		! tmp333
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r1,r2		! tmp333, tmp335
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:486:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.l	.L3320,r1	!, tmp337
	cmp/eq	r1,r7	! tmp337, _1
	movt	r1		! tmp338
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r2,r1		! tmp335, tmp342
	tst	r1,r1	! tmp342
	bf	.L3208		!
	mov.l	.L3321,r1	!, tmp503
	cmp/eq	r1,r7	! tmp503, tmp502
	bt	.L3208		!
	bra	.L3278	!
	mov	#-9,r1	!, tmp348
.L3208:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:490:        if(fuse_native_iterations())return 1;
	mov.l	.L3322,r0	!, tmp367
	jsr	@r0
	nop	! tmp367
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:490:        if(fuse_native_iterations())return 1;
	tst	r0,r0	! _19
	bf.s	.L3396		!
	mov	#1,r0	!, <retval>
	bra	.L3196	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3271:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	bt	.L3213		!
.L3216:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L3323,r0	!, tmp385
	jsr	@r0
	nop	! tmp385
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:496:     }else if(fuse_native_functions())return 1;
	tst	r0,r0	! _84
	bt	.L3366		!
.L3268:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:475:     if(fuse_native_kernels())return 1;
	bra	.L3279	!
	mov	#1,r0	!, <retval>
	.align 1
.L3287:
	.short	-12568
.L3288:
	.short	743
.L3292:
	.short	1661
.L3294:
	.short	707
.L3298:
	.short	353
.L3300:
	.short	3371
.L3307:
	.short	-4424
.L3309:
	.short	291
.L3313:
	.short	247
.L3314:
	.short	-12604
.L3315:
	.short	581
.L3316:
	.short	4424
.L3317:
	.short	1156
.L3318:
	.short	1168
.L3319:
	.short	1174
.L3324:
	.align 2
.L3281:
	.long	_cpu+64
.L3282:
	.long	286775
.L3283:
	.long	_native_dispatch_pages
.L3284:
	.long	_native_dispatch_entries
.L3285:
	.long	_bit.6600
.L3286:
	.long	_entry_low_byte.6727
.L3289:
	.long	-154892
.L3304:
	.long	_native_bodies_enabled.lto_priv.218
.L3291:
	.long	-69126
.L3293:
	.long	-73248
.L3295:
	.long	283647
.L3296:
	.long	_pages.4328
.L3297:
	.long	-141880
.L3299:
	.long	-283404
.L3301:
	.long	_native_slice_callbacks_trusted.lto_priv.215
.L3302:
	.long	_native_routines_enabled.lto_priv.216
.L3303:
	.long	_native_functions_enabled.lto_priv.217
.L3305:
	.long	786430
.L3306:
	.long	_fuse_native_routines.lto_priv.228
.L3308:
	.long	-210250
.L3310:
	.long	73284
.L3311:
	.long	70746
.L3312:
	.long	-140730
.L3320:
	.long	73236
.L3321:
	.long	154916
.L3322:
	.long	_fuse_native_iterations.lto_priv.229
.L3323:
	.long	_fuse_native_bodies
	.align 1
.L3273:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:301:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	.L3325,r1	!, tmp419
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:301:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	@r1,r1	! program, program
	add	r1,r0	! program, _106
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _106
	bf	.L3383		!
	bra	.L3280	!
	mov.w	@r0,r4	! MEM[(const M68kRomWord * {ref-all})_106],
.L3383:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r1	! MEM[(const u8 *)_106],
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _106, MEM[(const u8 *)_106 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r1,r1	! MEM[(const u8 *)_106], tmp493
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r4	! MEM[(const u8 *)_106 + 1B], MEM[(const u8 *)_106 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r1,r1	! tmp493, tmp494
	or	r1,r4		! tmp494, _111
.L3219:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:12:     switch(opcode>>12){
	mov	r4,r1	! _111, tmp431
	shlr8	r1	!, tmp431
	shlr2	r1	!, tmp431
	shlr2	r1	!, tmp431
	mov	#7,r2	!, tmp433
	cmp/hi	r2,r1	! tmp433, tmp431
	bt	.L3368		!
	mova	.L3221,r0	!
	mov.b	@(r0,r1),r1	! tmp431, tmp435
	extu.b	r1,r1	! tmp435
	braf	r1
	nop	! tmp435
.L3222:
.L3326:
	.align 2
.L3325:
	.long	_program.lto_priv.219
	.align 2
.L3221:
	.byte	.L3227-.L3222
	.byte	.L3234-.L3222
	.byte	.L3234-.L3222
	.byte	.L3234-.L3222
	.byte	.L3225-.L3222
	.byte	.L3224-.L3222
	.byte	.L3223-.L3222
	.byte	.L3220-.L3222
	.align 1
.L3213:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L3327,r0	!, tmp386
	jsr	@r0
	nop	! tmp386
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:496:     }else if(fuse_native_functions())return 1;
	tst	r0,r0	! _84
	bf	.L3268		!
.L3366:
	bra	.L3195
	nop	!
	.align 1
.L3234:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:13:     case 1:case 2:case 3:return HOT_MOVE;
	mov	#7,r5	!, _45
.L3226:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:303:     return kind?native_hot_run(opcode,kind):0;
	mov.l	.L3328,r0	!, tmp489
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:502: }
	lds.l	@r15+,pr	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:303:     return kind?native_hot_run(opcode,kind):0;
	jmp	@r0	! tmp489
	mov.l	@r15+,r8	!,
	.align 1
.L3220:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:19:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	mov.w	.L3332,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:300:        !native_hot_rom(cpu.pc,2))return 0;
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:19:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	tst	r1,r4	!, _111
	bf.s	.L3369		!
	mov	#2,r5	!, _45
	bra	.L3226
	nop	!
	.align 1
.L3227:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:15:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	mov.w	.L3330,r2	!,
	mov	#-64,r1	!, tmp439
	and	r4,r1	! _111, tmp442
	cmp/eq	r2,r1	! tmp441, tmp442
	bt	.L3370		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:15:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	mov.w	.L3341,r1	!,
	mov.w	.L3332,r2	!,
	and	r4,r1	! _111, tmp448
	cmp/eq	r2,r1	! tmp447, tmp448
	bf	.L3380		!
.L3370:
	bra	.L3226	!
	mov	#8,r5	!, _45
.L3380:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:16:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	mov.w	.L3333,r1	!,
	mov.w	.L3334,r2	!,
	and	r4,r1	! _111, tmp454
	cmp/eq	r2,r1	! tmp453, tmp454
	bf.s	.L3369		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:16:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	mov.w	.L3336,r2	!,
	mov.w	.L3336,r1	!,
	and	r4,r2	! _111, tmp459
	cmp/eq	r1,r2	! tmp458, tmp459
	bt	.L3369		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:16:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	bra	.L3226	!
	mov	#9,r5	!, _45
	.align 1
.L3224:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:20:     case 5:return (opcode&0xf0f8u)==0x50c8u?HOT_DBCC:HOT_NONE;
	mov.w	.L3337,r1	!,
	mov.w	.L3338,r2	!,
	and	r4,r1	! _111, tmp469
	cmp/eq	r2,r1	! tmp468, tmp469
	bt	.L3382		!
.L3368:
	bra	.L3395	!
	mov	#0,r0	!, <retval>
.L3382:
	bra	.L3226	!
	mov	#6,r5	!, _45
	.align 1
.L3225:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:22:         if(opcode==0x4e75u)return HOT_RTS;
	mov.w	.L3339,r1	!,
	cmp/eq	r1,r4	! tmp472, _111
	bt.s	.L3241		!
	add	#-4,r1	!, tmp475
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:23:         if(opcode==0x4e71u)return HOT_NOP;
	cmp/eq	r1,r4	! tmp475, _111
	bt.s	.L3242		!
	mov	#-128,r1	!, tmp478
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:24:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L3340,r2	!,
	and	r4,r1	! _111, tmp481
	cmp/eq	r2,r1	! tmp480, tmp481
	bt	.L3243		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:24:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L3341,r1	!,
	mov.w	.L3342,r2	!,
	and	r4,r1	! _111, tmp487
	cmp/eq	r2,r1	! tmp486, tmp487
	bt.s	.L3243		!
	mov	#0,r0	!, <retval>
.L3369:
	bra	.L3191
	nop	!
.L3243:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:25:            (opcode&0xf1c0u)==0x41c0u)return HOT_CONTROL;
	bra	.L3226	!
	mov	#5,r5	!, _45
	.align 1
.L3223:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:18:     case 6:return HOT_BRANCH;
	bra	.L3226	!
	mov	#1,r5	!, _45
	.align 1
.L3272:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	bt	.L3392		!
	bra	.L3216
	nop	!
.L3392:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.l	.L3343,r0	!, tmp389
	jsr	@r0
	nop	! tmp389
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:496:     }else if(fuse_native_functions())return 1;
	tst	r0,r0	! _84
	bt	.L3375		!
	bra	.L3268
	nop	!
.L3375:
	bra	.L3195
	nop	!
	.align 1
.L3276:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.l	.L3344,r0	!, tmp302
	jsr	@r0
	nop	! tmp302
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:476:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	tst	r0,r0	! _7
	bf	.L3374		!
	bra	.L3203	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3274:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov.l	.L3345,r0	!, tmp285
	jsr	@r0
	nop	! tmp285
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:475:     if(fuse_native_kernels())return 1;
	tst	r0,r0	! _73
.L3397:
	bf	.L3374		!
	bra	.L3201	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3277:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.l	.L3346,r0	!, tmp307
	jsr	@r0
	nop	! tmp307
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:477:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	tst	r0,r0	! _10
	bt	.L3378		!
.L3374:
	bra	.L3396	!
	mov	#1,r0	!, <retval>
.L3378:
	bra	.L3205	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3246:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:481:         if(fuse_poll_iterations())return 1;
	mov.l	.L3347,r0	!, tmp318
	jsr	@r0
	nop	! tmp318
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:481:         if(fuse_poll_iterations())return 1;
	tst	r0,r0	! _14
	bt	.L3375		!
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:475:     if(fuse_native_kernels())return 1;
	bra	.L3279	!
	mov	#1,r0	!, <retval>
	.align 1
.L3245:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.l	.L3348,r0	!, tmp295
	jsr	@r0
	nop	! tmp295
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:475:     if(fuse_native_kernels())return 1;
	bra	.L3397	!
	tst	r0,r0	! _73
	.align 1
.L3280:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L3219	!
	extu.w	r4,r4	! MEM[(const M68kRomWord * {ref-all})_106], _111
	.align 1
.L3275:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_kernels.inc:35:     if(cpu.pc==0x1145au)return fuse_native_tile_query();
	mov.l	.L3349,r0	!, tmp297
	jsr	@r0
	nop	! tmp297
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:475:     if(fuse_native_kernels())return 1;
	bra	.L3397	!
	tst	r0,r0	! _73
	.align 1
.L3278:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	mov.w	.L3350,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	and	r7,r1	! _1, tmp347
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	cmp/eq	r2,r1	! tmp350, tmp347
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	mov.w	.L3351,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:487:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	movt	r1		! tmp351
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	cmp/eq	r2,r7	! tmp353, _1
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	movt	r2		! tmp496
	or	r1,r2		! tmp351, tmp355
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	mov.w	.L3352,r1	!,
	cmp/eq	r1,r7	! tmp357, _1
	movt	r1		! tmp358
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/board.c:488:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	or	r2,r1		! tmp355, tmp360
	tst	r1,r1	! tmp362
	bf	.L3376		!
	mov.w	.L3353,r1	!,
	cmp/eq	r1,r7	! tmp364, _1
	bf	.L3377		!
.L3376:
	bra	.L3208
	nop	!
.L3377:
	bra	.L3196
	nop	!
	.align 1
.L3241:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:22:         if(opcode==0x4e75u)return HOT_RTS;
	bra	.L3226	!
	mov	#3,r5	!, _45
	.align 1
.L3242:
! /workspace/scratch/2e50c771c446/caveman-r15-data/src/native_hot_control.inc:23:         if(opcode==0x4e71u)return HOT_NOP;
	bra	.L3226	!
	mov	#4,r5	!, _45
	.align 1
.L3332:
	.short	256
.L3330:
	.short	2048
.L3341:
	.short	-3648
.L3333:
	.short	-256
.L3334:
	.short	3072
.L3336:
	.short	192
.L3337:
	.short	-3848
.L3338:
	.short	20680
.L3339:
	.short	20085
.L3340:
	.short	20096
.L3342:
	.short	16832
.L3350:
	.short	1094
.L3351:
	.short	12948
.L3352:
	.short	13040
.L3353:
	.short	12634
.L3354:
	.align 2
.L3327:
	.long	_fuse_native_movement.lto_priv.234
.L3328:
	.long	_native_hot_run
.L3343:
	.long	_fuse_native_collision.lto_priv.233
.L3344:
	.long	_fuse_native_title_wait.lto_priv.232
.L3345:
	.long	_fuse_native_polls.lto_priv.237
.L3346:
	.long	_fuse_native_sprite_driver.lto_priv.231
.L3347:
	.long	_fuse_poll_iterations.lto_priv.230
.L3348:
	.long	_fuse_native_object_walk.lto_priv.236
.L3349:
	.long	_fuse_native_tile_query.lto_priv.235
	.size	_board_fuse_step.lto_priv.172, .-_board_fuse_step.lto_priv.172
