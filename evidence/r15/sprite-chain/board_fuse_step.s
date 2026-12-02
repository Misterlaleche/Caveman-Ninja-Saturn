_board_fuse_step.lto_priv.172:
	mov.l	r8,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:487:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	mov.l	.L3332,r8	!, tmp501
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:212:     if(pc>=0x46038u)return 0;
	mov.l	.L3333,r1	!, tmp262
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:487:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	mov.l	@(0,r8),r7	! cpu.pc, _1
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:212:     if(pc>=0x46038u)return 0;
	cmp/hi	r1,r7	! tmp262, _1
	bt.s	.L3243		!
	sts.l	pr,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:213:     unsigned page=native_dispatch_pages[pc>>8];
	mov.l	.L3334,r2	!, tmp267
	mov	r7,r1	! _1, tmp268
	shlr8	r1	!, tmp268
	mov	r1,r0	! tmp268,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r7,r1	! _1, tmp271
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:213:     unsigned page=native_dispatch_pages[pc>>8];
	mov.b	@(r0,r2),r2	! native_dispatch_pages,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp271
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp271
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	and	r3,r1	!, tmp272
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	extu.b	r2,r3	!, tmp273
	mov.l	.L3335,r2	!, tmp266
	shll2	r3	!, tmp273
	shll2	r3	!, tmp273
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r1,r0	! tmp272,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	add	r3,r2	! tmp273, tmp274
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r1	!, tmp277
	mov.l	.L3336,r3	!, tmp276
	and	r7,r1	! _1, tmp277
	mov.b	@(r0,r2),r2	! native_dispatch_entries, tmp509
	mov	r1,r0	! tmp277,
	mov.b	@(r0,r3),r1	! bit, tmp508
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:487:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	tst	r1,r2	! tmp508, tmp509
	bt	.L3243		!
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:490:     if(cpu.pc-0x3118u<0x2e8u){
	mov.w	.L3337,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:490:     if(cpu.pc-0x3118u<0x2e8u){
	mov.w	.L3338,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:490:     if(cpu.pc-0x3118u<0x2e8u){
	add	r7,r2	! _1, tmp283
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:490:     if(cpu.pc-0x3118u<0x2e8u){
	cmp/hi	r1,r2	! tmp284, tmp283
	bt.s	.L3447		!
	extu.b	r7,r1	! _1, _1
	bra	.L3320
	nop	!
.L3447:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:507:     if(entry_low_byte[cpu.pc&255u]){
	mov.l	.L3339,r2	!, tmp286
	mov	r1,r0	! _1,
	mov.b	@(r0,r2),r1	! entry_low_byte, tmp288
	tst	r1,r1	! tmp288
	bf.s	.L3321		!
	mov	#37,r1	!, tmp291
.L3245:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:527:     if(cpu.pc-0x25d24u<=0x50u && fuse_native_sort_tail())return 1;
	mov.l	.L3340,r2	!, tmp377
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:527:     if(cpu.pc-0x25d24u<=0x50u && fuse_native_sort_tail())return 1;
	mov	#80,r1	!, tmp378
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:527:     if(cpu.pc-0x25d24u<=0x50u && fuse_native_sort_tail())return 1;
	add	r7,r2	! _1, tmp377
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:527:     if(cpu.pc-0x25d24u<=0x50u && fuse_native_sort_tail())return 1;
	cmp/hi	r1,r2	! tmp378, tmp377
	bf	.L3322		!
.L3257:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:530:     if(cpu.pc-0x25d0cu<0x6cu){
	mov.l	.L3341,r2	!, tmp382
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:530:     if(cpu.pc-0x25d0cu<0x6cu){
	mov	#107,r1	!, tmp383
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:530:     if(cpu.pc-0x25d0cu<0x6cu){
	add	r7,r2	! _1, tmp382
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:530:     if(cpu.pc-0x25d0cu<0x6cu){
	cmp/hi	r1,r2	! tmp383, tmp382
	bf	.L3446		!
	bra	.L3258
	nop	!
.L3446:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:531:         if(fuse_native_routines())return 1;
	mov.l	.L3342,r0	!, tmp384
	jsr	@r0
	nop	! tmp384
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:531:         if(fuse_native_routines())return 1;
	tst	r0,r0	! _24
	bt	.L3243		!
	bra	.L3448	!
	mov	#1,r0	!, <retval>
	.align 2
.L3243:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:301:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L3343,r1	!, tmp263
	mov.b	@r1,r1	! native_slice_callbacks_trusted, native_slice_callbacks_trusted
	tst	r1,r1	! native_slice_callbacks_trusted
	bt.s	.L3449		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:301:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L3344,r1	!, tmp403
	mov.b	@r1,r1	! native_routines_enabled, native_routines_enabled
	tst	r1,r1	! native_routines_enabled
	bt	.L3449		!
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:301:     if(!native_slice_callbacks_trusted || !native_routines_enabled ||
	mov.l	.L3345,r1	!, tmp406
	mov.b	@r1,r1	! native_functions_enabled, native_functions_enabled
	tst	r1,r1	! native_functions_enabled
	bt	.L3449		!
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:302:        !native_functions_enabled || !native_bodies_enabled ||
	mov.l	.L3346,r1	!, tmp409
	mov.b	@r1,r1	! native_bodies_enabled, native_bodies_enabled
	tst	r1,r1	! native_bodies_enabled
	bt	.L3449		!
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:303:        !native_hot_rom(cpu.pc,2))return 0;
	mov.l	@(0,r8),r0	! cpu.pc, _103
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:34: {return !(address&1u) && address<=CN_PROGRAM_BYTES-bytes;}
	mov	r0,r1	! _103, tmp505
	shlr	r1		! tmp505
	bt	.L3280		!
	mov.l	.L3347,r1	!, tmp422
	cmp/hi	r1,r0	! tmp422, _103
	bt	.L3280		!
	bra	.L3323
	nop	!
	.align 2
.L3280:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:306:     return kind?native_hot_run(opcode,kind):0;
	mov	#0,r0	!, <retval>
.L3239:
	.align 2
.L3449:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:538: }
	lds.l	@r15+,pr	!,
	rts
	mov.l	@r15+,r8	!,
	.align 1
.L3321:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov.w	.L3348,r2	!,
	add	r7,r2	! _1, tmp290
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	cmp/hi	r1,r2	! tmp291, tmp290
	bt	.L3443		!
	bra	.L3324
	nop	!
.L3443:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.l	.L3349,r1	!, tmp293
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.w	.L3350,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	add	r7,r1	! _1, tmp293
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	cmp/hi	r2,r1	! tmp297, tmp293
	bf	.L3413		!
	mov.l	.L3351,r1	!, tmp299
	cmp/eq	r1,r7	! tmp299, _1
	bf	.L3442		!
.L3413:
	bra	.L3293
	nop	!
.L3442:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_kernels.inc:35:     if(cpu.pc==0x1145au)return fuse_native_tile_query();
	mov.l	.L3352,r1	!, tmp303
	cmp/eq	r1,r7	! tmp303, _1
	bf	.L3250		!
	bra	.L3325
	nop	!
.L3250:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:510:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.l	.L3353,r2	!, tmp307
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:510:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.w	.L3354,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:510:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	add	r7,r2	! _1, tmp307
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:510:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	cmp/hi	r1,r2	! tmp308, tmp307
	bt	.L3252		!
	bra	.L3326
	nop	!
.L3252:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:513:     if(cpu.pc==0x1148u || cpu.pc==0x115cu){
	mov.w	.L3355,r1	!,
	cmp/eq	r1,r7	! tmp511, tmp510
	bt.s	.L3416		!
	add	#20,r1	!, tmp317
	cmp/eq	r1,r7	! tmp317, _1
	bf	.L3439		!
.L3416:
	bra	.L3294
	nop	!
.L3439:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:519:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L3356,r1	!,
	mov.w	.L3357,r2	!,
	cmp/eq	r1,r7	! tmp322, _1
	movt	r1		! tmp323
	cmp/eq	r2,r7	! tmp325, _1
	movt	r2		! tmp507
	or	r2,r1		! tmp507, tmp327
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:519:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L3358,r2	!,
	cmp/eq	r2,r7	! tmp329, _1
	movt	r2		! tmp330
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:520:        cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
	or	r2,r1		! tmp330, tmp332
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:519:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L3359,r2	!,
	cmp/eq	r2,r7	! tmp334, _1
	movt	r2		! tmp335
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:520:        cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
	or	r1,r2		! tmp332, tmp337
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:519:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.l	.L3360,r1	!, tmp339
	cmp/eq	r1,r7	! tmp339, _1
	movt	r1		! tmp340
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:520:        cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
	or	r1,r2		! tmp340, tmp342
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:520:        cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
	mov.l	.L3361,r1	!, tmp344
	cmp/eq	r1,r7	! tmp344, _1
	movt	r1		! tmp345
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:520:        cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
	or	r2,r1		! tmp342, tmp349
	tst	r1,r1	! tmp349
	bf	.L3255		!
	mov.w	.L3362,r1	!,
	cmp/eq	r1,r7	! tmp513, tmp512
	bt	.L3255		!
	bra	.L3327	!
	mov	#-9,r1	!, tmp355
.L3255:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:523:        if(fuse_native_iterations())return 1;
	mov.l	.L3363,r0	!, tmp374
	jsr	@r0
	nop	! tmp374
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:523:        if(fuse_native_iterations())return 1;
	tst	r0,r0	! _18
	bf	.L3251		!
	bra	.L3245	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3322:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:527:     if(cpu.pc-0x25d24u<=0x50u && fuse_native_sort_tail())return 1;
	mov.l	.L3364,r0	!, tmp379
	jsr	@r0
	nop	! tmp379
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:527:     if(cpu.pc-0x25d24u<=0x50u && fuse_native_sort_tail())return 1;
	tst	r0,r0	! _21
	bf	.L3251		!
	bra	.L3257	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3337:
	.short	-12568
.L3338:
	.short	743
.L3348:
	.short	-4424
.L3350:
	.short	291
.L3354:
	.short	247
.L3355:
	.short	4424
.L3356:
	.short	1156
.L3357:
	.short	1162
.L3358:
	.short	1168
.L3359:
	.short	1174
.L3362:
	.short	1434
.L3365:
	.align 2
.L3332:
	.long	_cpu+64
.L3333:
	.long	286775
.L3334:
	.long	_native_dispatch_pages
.L3335:
	.long	_native_dispatch_entries
.L3336:
	.long	_bit.6780
.L3339:
	.long	_entry_low_byte.6928
.L3340:
	.long	-154916
.L3341:
	.long	-154892
.L3342:
	.long	_fuse_native_routines.lto_priv.228
.L3343:
	.long	_native_slice_callbacks_trusted.lto_priv.215
.L3344:
	.long	_native_routines_enabled.lto_priv.216
.L3345:
	.long	_native_functions_enabled.lto_priv.217
.L3346:
	.long	_native_bodies_enabled.lto_priv.218
.L3347:
	.long	786430
.L3349:
	.long	-210250
.L3351:
	.long	73284
.L3352:
	.long	70746
.L3353:
	.long	-140730
.L3360:
	.long	73236
.L3361:
	.long	154916
.L3363:
	.long	_fuse_native_iterations.lto_priv.230
.L3364:
	.long	_fuse_native_sort_tail.lto_priv.229
	.align 1
.L3258:
	mov.l	.L3366,r1	!, tmp385
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L3367,r3	!, tmp387
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.w	.L3368,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	add	r7,r3	! _1, tmp387
	mov.b	@r1,r1	! native_bodies_enabled,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	cmp/hi	r2,r3	! tmp388, tmp387
	bt.s	.L3437		!
	extu.b	r1,r1	! native_bodies_enabled, pretmp_179
	bra	.L3328	!
	tst	r1,r1	! pretmp_179
.L3437:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.l	.L3369,r3	!, tmp391
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.w	.L3370,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	add	r7,r3	! _1, tmp391
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	cmp/hi	r2,r3	! tmp392, tmp391
	bf.s	.L3329		!
	tst	r1,r1	! pretmp_179
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:68:     if(native_bodies_enabled &&
	bt	.L3419		!
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_objects.inc:256: return pc<0x45400u && pages[pc>>8];
	mov.l	.L3371,r1	!, tmp394
	cmp/hi	r1,r7	! tmp394, _1
	bt.s	.L3264		!
	mov	r7,r1	! _1, tmp396
	mov.l	.L3372,r2	!, tmp395
	shlr8	r1	!, tmp396
	mov	r1,r0	! tmp396,
	mov.b	@(r0,r2),r1	! pages, tmp397
	tst	r1,r1	! tmp397
	bf	.L3263		!
.L3264:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.l	.L3373,r2	!, tmp399
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.w	.L3374,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	add	r7,r2	! _1, tmp399
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	cmp/hi	r1,r2	! tmp400, tmp399
	bf	.L3263		!
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:70:         cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
	mov.l	.L3375,r0	!, tmp401
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.w	.L3376,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:70:         cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
	add	r7,r0	! _1, tmp401
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	cmp/hi	r1,r0	! tmp402, tmp401
	bt	.L3419		!
	.align 2
.L3263:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L3377,r0	!, tmp389
	jsr	@r0
	nop	! tmp389
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:491:         if(fuse_native_sprite_chain())return 1;
	tst	r0,r0	! _3
	bt	.L3419		!
	.align 2
.L3251:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:491:         if(fuse_native_sprite_chain())return 1;
	mov	#1,r0	!, <retval>
.L3331:
	.align 2
.L3448:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:538: }
	lds.l	@r15+,pr	!,
	rts
	mov.l	@r15+,r8	!,
	.align 1
.L3320:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:491:         if(fuse_native_sprite_chain())return 1;
	mov.l	.L3378,r0	!, tmp285
	jsr	@r0
	nop	! tmp285
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:491:         if(fuse_native_sprite_chain())return 1;
	tst	r0,r0	! _3
	bf.s	.L3448		!
	mov	#1,r0	!, <retval>
.L3419:
	bra	.L3243
	nop	!
	.align 1
.L3323:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:304:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	.L3379,r1	!, tmp423
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:304:     u16 opcode=m68k_rom_word(program+cpu.pc);
	mov.l	@r1,r1	! program, program
	add	r1,r0	! program, _106
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	tst	#1,r0	!, _106
	bf	.L3436		!
	bra	.L3330	!
	mov.w	@r0,r4	! MEM[(const M68kRomWord * {ref-all})_106],
.L3436:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@r0,r1	! MEM[(const u8 *)_106],
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	mov.b	@(1,r0),r0	!, _106, MEM[(const u8 *)_106 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r1,r1	! MEM[(const u8 *)_106], tmp503
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	extu.b	r0,r4	! MEM[(const u8 *)_106 + 1B], MEM[(const u8 *)_106 + 1B]
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/core/include/m68k.h:42:     return (u16)(((u16)p[0] << 8) | p[1]);
	swap.b	r1,r1	! tmp503, tmp504
	or	r1,r4		! tmp504, _111
.L3266:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:12:     switch(opcode>>12){
	mov	r4,r1	! _111, tmp435
	shlr8	r1	!, tmp435
	shlr2	r1	!, tmp435
	shlr2	r1	!, tmp435
	mov	#7,r2	!, tmp437
	cmp/hi	r2,r1	! tmp437, tmp435
	bt	.L3421		!
	mova	.L3268,r0	!
	mov.b	@(r0,r1),r1	! tmp435, tmp439
	extu.b	r1,r1	! tmp439
	braf	r1
	nop	! tmp439
.L3269:
	.align 1
.L3368:
	.short	1661
.L3370:
	.short	707
.L3374:
	.short	353
.L3376:
	.short	3371
.L3380:
	.align 2
.L3366:
	.long	_native_bodies_enabled.lto_priv.218
.L3367:
	.long	-69126
.L3369:
	.long	-73248
.L3371:
	.long	283647
.L3372:
	.long	_pages.4508
.L3373:
	.long	-141880
.L3375:
	.long	-283404
.L3377:
	.long	_fuse_native_bodies
.L3378:
	.long	_fuse_native_sprite_chain
.L3379:
	.long	_program.lto_priv.219
	.align 2
.L3268:
	.byte	.L3274-.L3269
	.byte	.L3273-.L3269
	.byte	.L3273-.L3269
	.byte	.L3273-.L3269
	.byte	.L3272-.L3269
	.byte	.L3271-.L3269
	.byte	.L3281-.L3269
	.byte	.L3267-.L3269
	.align 1
.L3329:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	bf	.L3263		!
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.l	.L3381,r0	!, tmp393
	jsr	@r0
	nop	! tmp393
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:491:         if(fuse_native_sprite_chain())return 1;
	tst	r0,r0	! _3
	bf.s	.L3448		!
	mov	#1,r0	!, <retval>
.L3422:
	bra	.L3243
	nop	!
	.align 1
.L3326:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:510:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.l	.L3382,r0	!, tmp309
	jsr	@r0
	nop	! tmp309
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:510:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	tst	r0,r0	! _9
	bf.s	.L3448		!
	mov	#1,r0	!, <retval>
	bra	.L3252	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3294:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:514:         if(fuse_poll_iterations())return 1;
	mov.l	.L3383,r0	!, tmp320
	jsr	@r0
	nop	! tmp320
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:514:         if(fuse_poll_iterations())return 1;
	tst	r0,r0	! _13
	bt.s	.L3422		!
	mov	#1,r0	!, <retval>
	bra	.L3331
	nop	!
	.align 1
.L3281:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:21:     case 6:return HOT_BRANCH;
	mov	#1,r5	!, _110
.L3270:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:306:     return kind?native_hot_run(opcode,kind):0;
	mov.l	.L3384,r0	!, tmp499
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:538: }
	lds.l	@r15+,pr	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:306:     return kind?native_hot_run(opcode,kind):0;
	jmp	@r0	! tmp499
	mov.l	@r15+,r8	!,
	.align 1
.L3271:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:23:     case 5:return (opcode&0xf0f8u)==0x50c8u?HOT_DBCC:HOT_NONE;
	mov.w	.L3385,r1	!,
	mov.w	.L3386,r2	!,
	and	r4,r1	! _111, tmp479
	cmp/eq	r2,r1	! tmp478, tmp479
	bt	.L3435		!
.L3421:
	bra	.L3449	!
	mov	#0,r0	!, <retval>
.L3435:
	bra	.L3270	!
	mov	#6,r5	!, _110
	.align 1
.L3272:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:25:         if(opcode==0x4e75u)return HOT_RTS;
	mov.w	.L3387,r1	!,
	cmp/eq	r1,r4	! tmp482, _111
	bf.s	.L3434		!
	add	#-4,r1	!, tmp485
	bra	.L3270	!
	mov	#3,r5	!, _110
.L3434:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:26:         if(opcode==0x4e71u)return HOT_NOP;
	cmp/eq	r1,r4	! tmp485, _111
	bf.s	.L3433		!
	mov	#-128,r1	!, tmp488
	bra	.L3270	!
	mov	#4,r5	!, _110
.L3433:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:27:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L3388,r2	!,
	and	r4,r1	! _111, tmp491
	cmp/eq	r2,r1	! tmp490, tmp491
	bt	.L3291		!
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:27:         if((opcode&0xffc0u)==0x4e80u || (opcode&0xffc0u)==0x4ec0u ||
	mov.w	.L3393,r1	!,
	mov.w	.L3390,r2	!,
	and	r4,r1	! _111, tmp497
	cmp/eq	r2,r1	! tmp496, tmp497
	bf.s	.L3425		!
	mov	#0,r0	!, <retval>
.L3291:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:28:            (opcode&0xf1c0u)==0x41c0u)return HOT_CONTROL;
	bra	.L3270	!
	mov	#5,r5	!, _110
	.align 1
.L3273:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:16:         return (((opcode>>6)&7u)-3u<=1u)?HOT_NONE:HOT_MOVE;
	mov	r4,r0	! _111, tmp442
	shlr2	r0	!, tmp442
	shlr2	r0	!, tmp442
	shlr2	r0	!, tmp442
	and	#7,r0	!, tmp445
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:16:         return (((opcode>>6)&7u)-3u<=1u)?HOT_NONE:HOT_MOVE;
	add	#-3,r0	!, tmp446
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:16:         return (((opcode>>6)&7u)-3u<=1u)?HOT_NONE:HOT_MOVE;
	mov	#1,r1	!, tmp447
	cmp/hi	r1,r0	! tmp447, tmp446
	mov	#7,r5	!, _110
	bf.s	.L3425		!
	mov	#0,r0	!, <retval>
	bra	.L3270
	nop	!
	.align 1
.L3267:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:22:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	mov.w	.L3394,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:303:        !native_hot_rom(cpu.pc,2))return 0;
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:22:     case 7:return (opcode&0x100u)?HOT_NONE:HOT_MOVEQ;
	tst	r1,r4	!, _111
	bf.s	.L3425		!
	mov	#2,r5	!, _110
	bra	.L3270
	nop	!
	.align 1
.L3274:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	mov.w	.L3392,r2	!,
	mov	#-64,r1	!, tmp449
	and	r4,r1	! _111, tmp452
	cmp/eq	r2,r1	! tmp451, tmp452
	bt	.L3284		!
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	mov.w	.L3393,r1	!,
	mov.w	.L3394,r2	!,
	and	r4,r1	! _111, tmp458
	cmp/eq	r2,r1	! tmp457, tmp458
	bt	.L3284		!
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:19:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	mov.w	.L3395,r1	!,
	mov.w	.L3396,r2	!,
	and	r4,r1	! _111, tmp464
	cmp/eq	r2,r1	! tmp463, tmp464
	bf.s	.L3425		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:19:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	mov.w	.L3398,r2	!,
	mov.w	.L3398,r1	!,
	and	r4,r2	! _111, tmp469
	cmp/eq	r1,r2	! tmp468, tmp469
	bf	.L3432		!
.L3425:
	bra	.L3239
	nop	!
.L3432:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:19:         if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)return HOT_CMPI;
	bra	.L3270	!
	mov	#9,r5	!, _110
	.align 1
.L3328:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	bt	.L3431		!
	bra	.L3263
	nop	!
.L3431:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L3399,r0	!, tmp390
	jsr	@r0
	nop	! tmp390
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:491:         if(fuse_native_sprite_chain())return 1;
	tst	r0,r0	! _3
	bf	.L3428		!
	bra	.L3243
	nop	!
	.align 1
.L3324:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov.l	.L3400,r0	!, tmp292
	jsr	@r0
	nop	! tmp292
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:509:     if(fuse_native_kernels())return 1;
	tst	r0,r0	! _73
.L3450:
	bt	.L3445		!
.L3428:
	bra	.L3448	!
	mov	#1,r0	!, <retval>
.L3445:
	bra	.L3250	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L3293:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.l	.L3401,r0	!, tmp302
	jsr	@r0
	nop	! tmp302
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:509:     if(fuse_native_kernels())return 1;
	bra	.L3450	!
	tst	r0,r0	! _73
	.align 1
.L3330:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/core/include/m68k.h:40:     if (!((uintptr_t)p & 1u)) return *(const M68kRomWord *)p;
	bra	.L3266	!
	extu.w	r4,r4	! MEM[(const M68kRomWord * {ref-all})_106], _111
	.align 1
.L3325:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_kernels.inc:35:     if(cpu.pc==0x1145au)return fuse_native_tile_query();
	mov.l	.L3402,r0	!, tmp304
	jsr	@r0
	nop	! tmp304
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:509:     if(fuse_native_kernels())return 1;
	bra	.L3450	!
	tst	r0,r0	! _73
	.align 1
.L3327:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:520:        cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
	mov.w	.L3403,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:521:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	and	r7,r1	! _1, tmp354
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:520:        cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
	cmp/eq	r2,r1	! tmp357, tmp354
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:521:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	mov.w	.L3404,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:520:        cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
	movt	r1		! tmp358
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:521:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	cmp/eq	r2,r7	! tmp360, _1
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:521:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	movt	r2		! tmp506
	or	r1,r2		! tmp358, tmp362
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:521:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	mov.w	.L3405,r1	!,
	cmp/eq	r1,r7	! tmp364, _1
	movt	r1		! tmp365
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/board.c:521:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	or	r2,r1		! tmp362, tmp367
	tst	r1,r1	! tmp369
	bf	.L3429		!
	mov.w	.L3406,r1	!,
	cmp/eq	r1,r7	! tmp371, _1
	bf	.L3430		!
.L3429:
	bra	.L3255
	nop	!
.L3430:
	bra	.L3245
	nop	!
	.align 1
.L3284:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_hot_control.inc:18:         if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)return HOT_BTST;
	bra	.L3270	!
	mov	#8,r5	!, _110
	bra	.L3270
	nop	!
	.align 1
.L3385:
	.short	-3848
.L3386:
	.short	20680
.L3387:
	.short	20085
.L3388:
	.short	20096
.L3393:
	.short	-3648
.L3390:
	.short	16832
.L3394:
	.short	256
.L3392:
	.short	2048
.L3395:
	.short	-256
.L3396:
	.short	3072
.L3398:
	.short	192
.L3403:
	.short	1094
.L3404:
	.short	12948
.L3405:
	.short	13040
.L3406:
	.short	12634
.L3407:
	.align 2
.L3381:
	.long	_fuse_native_collision.lto_priv.233
.L3382:
	.long	_fuse_native_title_wait.lto_priv.232
.L3383:
	.long	_fuse_poll_iterations.lto_priv.231
.L3384:
	.long	_native_hot_run
.L3399:
	.long	_fuse_native_movement.lto_priv.234
.L3400:
	.long	_fuse_native_polls.lto_priv.237
.L3401:
	.long	_fuse_native_object_walk.lto_priv.236
.L3402:
	.long	_fuse_native_tile_query.lto_priv.235
	.size	_board_fuse_step.lto_priv.172, .-_board_fuse_step.lto_priv.172
