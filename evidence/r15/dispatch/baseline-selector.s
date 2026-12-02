_board_fuse_step.lto_priv.163:
	mov.l	r8,@-r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:436:     if(entry_low_byte[cpu.pc&255u]){
	mov.l	.L3186,r8	!, tmp335
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:436:     if(entry_low_byte[cpu.pc&255u]){
	mov.l	.L3187,r2	!, tmp214
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:436:     if(entry_low_byte[cpu.pc&255u]){
	mov.l	@(0,r8),r1	! cpu.pc, _1
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:436:     if(entry_low_byte[cpu.pc&255u]){
	extu.b	r1,r0	! _1, _1
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:436:     if(entry_low_byte[cpu.pc&255u]){
	mov.b	@(r0,r2),r2	! entry_low_byte, tmp216
	tst	r2,r2	! tmp216
	bf.s	.L3178		!
	sts.l	pr,@-r15	!,
.L3145:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:454:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	mov.w	.L3188,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:454:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	mov.w	.L3189,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:454:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	add	r1,r2	! _1, tmp305
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:454:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	cmp/hi	r3,r2	! tmp309, tmp305
	bf.s	.L3170		!
	mov	#107,r3	!, tmp314
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:454:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	mov.l	.L3190,r2	!, tmp310
	add	r1,r2	! _1, tmp310
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:454:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	cmp/hi	r3,r2	! tmp314, tmp310
	bf	.L3170		!
	mov.l	.L3191,r2	!, tmp316
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:68:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L3192,r7	!, tmp318
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:68:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.w	.L3193,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:68:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	add	r1,r7	! _1, tmp318
	mov.b	@r2,r2	! native_bodies_enabled,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:68:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	cmp/hi	r3,r7	! tmp319, tmp318
	bf.s	.L3179		!
	extu.b	r2,r2	! native_bodies_enabled, pretmp_120
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:69:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.l	.L3194,r7	!, tmp322
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:69:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.w	.L3195,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:69:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	add	r1,r7	! _1, tmp322
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:69:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	cmp/hi	r3,r7	! tmp323, tmp322
	bt	.L3243		!
	bra	.L3180	!
	tst	r2,r2	! pretmp_120
.L3243:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:70:     if(native_bodies_enabled &&
	tst	r2,r2	! pretmp_120
	bt	.L3167		!
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_objects.inc:256: return pc<0x45400u && pages[pc>>8];
	mov.l	.L3196,r2	!, tmp325
	cmp/hi	r2,r1	! tmp325, _1
	bt	.L3166		!
	mov.l	.L3197,r2	!, tmp326
	mov	r1,r0	! _1, tmp327
	shlr8	r0	!, tmp327
	mov.b	@(r0,r2),r2	! pages, tmp328
	tst	r2,r2	! tmp328
	bf	.L3165		!
.L3166:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:71:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.l	.L3198,r3	!, tmp330
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:71:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.w	.L3199,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:71:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	add	r1,r3	! _1, tmp330
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:71:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	cmp/hi	r2,r3	! tmp331, tmp330
	bf	.L3165		!
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:72:         cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
	mov.l	.L3200,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:71:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.w	.L3201,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:72:         cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
	add	r3,r1	!, tmp332
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:71:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	cmp/hi	r2,r1	! tmp333, tmp332
	bf	.L3165		!
.L3167:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:73:     return 0;
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:459: }
	lds.l	@r15+,pr	!,
	rts		
	mov.l	@r15+,r8	!,
	.align 1
.L3178:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_kernels.inc:35:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov.w	.L3202,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_kernels.inc:35:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov	#37,r2	!, tmp219
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_kernels.inc:35:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	add	r1,r3	! _1, tmp218
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_kernels.inc:35:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	cmp/hi	r2,r3	! tmp219, tmp218
	bf	.L3181		!
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_kernels.inc:36:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.l	.L3203,r2	!, tmp221
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_kernels.inc:36:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.w	.L3204,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_kernels.inc:36:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	add	r1,r2	! _1, tmp221
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_kernels.inc:36:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	cmp/hi	r3,r2	! tmp225, tmp221
	bf	.L3235		!
	mov.l	.L3205,r2	!, tmp227
	cmp/eq	r2,r1	! tmp227, _1
	bf	.L3242		!
.L3235:
	bra	.L3168
	nop	!
.L3242:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_kernels.inc:37:     if(cpu.pc==0x1145au)return fuse_native_tile_query();
	mov.l	.L3206,r2	!, tmp231
	cmp/eq	r2,r1	! tmp231, _1
	bt	.L3182		!
.L3150:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:439:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.l	.L3207,r3	!, tmp235
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:439:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.w	.L3208,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:439:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	add	r1,r3	! _1, tmp235
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:439:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	cmp/hi	r2,r3	! tmp236, tmp235
	bf	.L3183		!
.L3153:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:440:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.w	.L3209,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:440:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.w	.L3210,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:440:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	add	r1,r3	! _1, tmp240
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:440:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	cmp/hi	r2,r3	! tmp241, tmp240
	bf	.L3184		!
.L3155:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:443:     if(cpu.pc==0x1148u || cpu.pc==0x115cu)return fuse_poll_iterations();
	mov.w	.L3211,r2	!,
	cmp/eq	r2,r1	! tmp339, tmp338
	bt.s	.L3236		!
	add	#20,r2	!, tmp250
	cmp/eq	r2,r1	! tmp250, _1
	bf	.L3241		!
.L3236:
	bra	.L3169
	nop	!
.L3241:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:446:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L3212,r2	!,
	cmp/eq	r2,r1	! tmp255, _1
	add	#6,r2	!, tmp258
	movt	r3		! tmp256
	cmp/eq	r2,r1	! tmp258, _1
	movt	r2		! tmp337
	or	r3,r2		! tmp256, tmp260
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:446:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L3213,r3	!,
	cmp/eq	r3,r1	! tmp262, _1
	movt	r3		! tmp263
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:447:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r2,r3		! tmp260, tmp265
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:446:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L3214,r2	!,
	cmp/eq	r2,r1	! tmp267, _1
	movt	r2		! tmp268
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:447:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r2,r3		! tmp268, tmp270
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:446:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.l	.L3215,r2	!, tmp272
	cmp/eq	r2,r1	! tmp272, _1
	movt	r2		! tmp273
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:447:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r3,r2		! tmp270, tmp277
	tst	r2,r2	! tmp277
	bf	.L3158		!
	mov.l	.L3216,r2	!, tmp341
	cmp/eq	r2,r1	! tmp341, tmp340
	bt	.L3158		!
	bra	.L3185	!
	mov	#-9,r2	!, tmp283
.L3158:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:450:        if(fuse_native_iterations())return 1;
	mov.l	.L3217,r0	!, tmp302
	jsr	@r0
	nop	! tmp302
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:450:        if(fuse_native_iterations())return 1;
	tst	r0,r0	! _18
	bf.s	.L3245		!
	mov	#1,r0	!, <retval>
	bra	.L3145	!
	mov.l	@(0,r8),r1	! cpu.pc, _1
	.align 1
.L3170:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:455:         return fuse_native_routines();
	mov.l	.L3218,r0	!, tmp315
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:459: }
	lds.l	@r15+,pr	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:455:         return fuse_native_routines();
	jmp	@r0	! tmp315
	mov.l	@r15+,r8	!,
	.align 1
.L3179:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:68:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	tst	r2,r2	! pretmp_120
	bf	.L3165		!
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:68:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L3219,r0	!, tmp321
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:459: }
	lds.l	@r15+,pr	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:68:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	jmp	@r0	! tmp321
	mov.l	@r15+,r8	!,
	.align 1
.L3183:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:439:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.l	.L3220,r0	!, tmp237
	jsr	@r0
	nop	! tmp237
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:439:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	tst	r0,r0	! _7
	bf	.L3154		!
	bra	.L3153	!
	mov.l	@(0,r8),r1	! cpu.pc, _1
	.align 1
.L3165:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:68:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L3221,r0	!, tmp320
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:459: }
	lds.l	@r15+,pr	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:68:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	jmp	@r0	! tmp320
	mov.l	@r15+,r8	!,
	.align 1
.L3182:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_kernels.inc:37:     if(cpu.pc==0x1145au)return fuse_native_tile_query();
	mov.l	.L3222,r0	!, tmp232
	jsr	@r0
	nop	! tmp232
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:438:     if(fuse_native_kernels())return 1;
	tst	r0,r0	! _56
	bt	.L3151		!
.L3154:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:438:     if(fuse_native_kernels())return 1;
	mov	#1,r0	!, <retval>
.L3245:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:459: }
	lds.l	@r15+,pr	!,
	rts		
	mov.l	@r15+,r8	!,
	.align 1
.L3180:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:69:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	bf	.L3165		!
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:69:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.l	.L3223,r0	!, tmp324
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:459: }
	lds.l	@r15+,pr	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_functions.inc:69:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	jmp	@r0	! tmp324
	mov.l	@r15+,r8	!,
	.align 1
.L3181:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_kernels.inc:35:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov.l	.L3224,r0	!, tmp220
	jsr	@r0
	nop	! tmp220
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:438:     if(fuse_native_kernels())return 1;
	tst	r0,r0	! _56
	bf	.L3154		!
	bra	.L3244	!
	mov.l	@(0,r8),r1	! cpu.pc, _1
	.align 1
.L3184:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:440:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.l	.L3225,r0	!, tmp242
	jsr	@r0
	nop	! tmp242
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:440:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	tst	r0,r0	! _10
	bf	.L3154		!
	bra	.L3155	!
	mov.l	@(0,r8),r1	! cpu.pc, _1
	.align 1
.L3188:
	.short	-12568
.L3189:
	.short	743
.L3193:
	.short	1661
.L3195:
	.short	707
.L3199:
	.short	353
.L3201:
	.short	3371
.L3202:
	.short	-4424
.L3204:
	.short	291
.L3208:
	.short	247
.L3209:
	.short	-12604
.L3210:
	.short	581
.L3211:
	.short	4424
.L3212:
	.short	1156
.L3213:
	.short	1168
.L3214:
	.short	1174
.L3226:
	.align 2
.L3186:
	.long	_cpu+64
.L3187:
	.long	_entry_low_byte.6575
.L3190:
	.long	-154892
.L3191:
	.long	_native_bodies_enabled.lto_priv.269
.L3192:
	.long	-69126
.L3194:
	.long	-73248
.L3196:
	.long	283647
.L3197:
	.long	_pages.4305
.L3198:
	.long	-141880
.L3200:
	.long	-283404
.L3203:
	.long	-210250
.L3205:
	.long	73284
.L3206:
	.long	70746
.L3207:
	.long	-140730
.L3215:
	.long	73236
.L3216:
	.long	154916
.L3217:
	.long	_fuse_native_iterations.lto_priv.285
.L3218:
	.long	_fuse_native_routines.lto_priv.284
.L3219:
	.long	_fuse_native_movement.lto_priv.291
.L3220:
	.long	_fuse_native_title_wait.lto_priv.288
.L3221:
	.long	_fuse_native_bodies
.L3222:
	.long	_fuse_native_tile_query.lto_priv.292
.L3223:
	.long	_fuse_native_collision.lto_priv.290
.L3224:
	.long	_fuse_native_polls.lto_priv.294
.L3225:
	.long	_fuse_native_sprite_driver.lto_priv.287
	.align 1
.L3168:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/native_kernels.inc:36:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.l	.L3227,r0	!, tmp230
	jsr	@r0
	nop	! tmp230
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:438:     if(fuse_native_kernels())return 1;
	tst	r0,r0	! _56
	bf	.L3154		!
.L3151:
	mov.l	@(0,r8),r1	! cpu.pc, _1
.L3244:
	bra	.L3150
	nop	!
	.align 1
.L3169:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:443:     if(cpu.pc==0x1148u || cpu.pc==0x115cu)return fuse_poll_iterations();
	mov.l	.L3228,r0	!, tmp253
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:459: }
	lds.l	@r15+,pr	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:443:     if(cpu.pc==0x1148u || cpu.pc==0x115cu)return fuse_poll_iterations();
	jmp	@r0	! tmp253
	mov.l	@r15+,r8	!,
	.align 1
.L3185:
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:447:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	mov.w	.L3229,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:448:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	and	r1,r2	! _1, tmp282
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:447:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	cmp/eq	r3,r2	! tmp285, tmp282
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:448:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	mov.w	.L3230,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:447:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	movt	r2		! tmp286
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:448:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	cmp/eq	r3,r1	! tmp288, _1
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:448:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	movt	r3		! tmp336
	or	r2,r3		! tmp286, tmp290
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:448:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	mov.w	.L3231,r2	!,
	cmp/eq	r2,r1	! tmp292, _1
	movt	r2		! tmp293
! /workspace/scratch/2e50c771c446/host_tools/r14-windows-integrated/generated_source/src/board.c:448:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	or	r3,r2		! tmp290, tmp295
	tst	r2,r2	! tmp297
	bf	.L3238		!
	mov.w	.L3232,r2	!,
	cmp/eq	r2,r1	! tmp299, _1
	bf	.L3239		!
.L3238:
	bra	.L3158
	nop	!
.L3239:
	bra	.L3145
	nop	!
	.align 1
.L3229:
	.short	1094
.L3230:
	.short	12948
.L3231:
	.short	13040
.L3232:
	.short	12634
.L3233:
	.align 2
.L3227:
	.long	_fuse_native_object_walk.lto_priv.293
.L3228:
	.long	_fuse_poll_iterations.lto_priv.286
