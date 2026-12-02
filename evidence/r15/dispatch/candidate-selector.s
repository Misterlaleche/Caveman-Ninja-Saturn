_board_fuse_step.lto_priv.162:
	mov.l	r8,@-r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:455:     if(!native_dispatch_entry(cpu.pc))return 0;
	mov.l	.L2120,r8	!, tmp362
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_dispatch.inc:208:     if(pc>=0x46038u)return 0;
	mov.l	.L2121,r1	!, tmp223
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:455:     if(!native_dispatch_entry(cpu.pc))return 0;
	mov.l	@(0,r8),r7	! cpu.pc, _1
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_dispatch.inc:208:     if(pc>=0x46038u)return 0;
	cmp/hi	r1,r7	! tmp223, _1
	bt.s	.L2075		!
	sts.l	pr,@-r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_dispatch.inc:209:     unsigned page=native_dispatch_pages[pc>>8];
	mov.l	.L2122,r2	!, tmp225
	mov	r7,r1	! _1, tmp226
	shlr8	r1	!, tmp226
	mov	r1,r0	! tmp226,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r7,r1	! _1, tmp229
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_dispatch.inc:209:     unsigned page=native_dispatch_pages[pc>>8];
	mov.b	@(r0,r2),r2	! native_dispatch_pages,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp229
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp229
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	and	r3,r1	!, tmp230
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	extu.b	r2,r3	!, tmp231
	mov.l	.L2123,r2	!, tmp224
	shll2	r3	!, tmp231
	shll2	r3	!, tmp231
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r1,r0	! tmp230,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	add	r3,r2	! tmp231, tmp232
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_dispatch.inc:210:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r1	!, tmp235
	mov.l	.L2124,r3	!, tmp234
	and	r7,r1	! _1, tmp235
	mov.b	@(r0,r2),r2	! native_dispatch_entries, tmp366
	mov	r1,r0	! tmp235,
	mov.b	@(r0,r3),r1	! bit, tmp365
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:455:     if(!native_dispatch_entry(cpu.pc))return 0;
	tst	r1,r2	! tmp365, tmp366
	bt.s	.L2188		!
	mov	#0,r0	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:468:     if(entry_low_byte[cpu.pc&255u]){
	mov.l	.L2125,r2	!, tmp241
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:468:     if(entry_low_byte[cpu.pc&255u]){
	extu.b	r7,r1	! _1, _1
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:468:     if(entry_low_byte[cpu.pc&255u]){
	mov	r1,r0	! _1,
	mov.b	@(r0,r2),r1	! entry_low_byte, tmp243
	tst	r1,r1	! tmp243
	bf.s	.L2113		!
	mov	#37,r1	!, tmp246
.L2076:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:486:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	mov.w	.L2126,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:486:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	mov.w	.L2127,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:486:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	add	r7,r1	! _1, tmp332
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:486:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	cmp/hi	r2,r1	! tmp336, tmp332
	bf.s	.L2172		!
	mov	#107,r2	!, tmp341
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:486:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	mov.l	.L2128,r1	!, tmp337
	add	r7,r1	! _1, tmp337
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:486:     if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu)
	cmp/hi	r2,r1	! tmp341, tmp337
	bt	.L2186		!
.L2172:
	bra	.L2099
	nop	!
.L2186:
	mov.l	.L2129,r1	!, tmp343
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L2130,r3	!, tmp345
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.w	.L2131,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	add	r7,r3	! _1, tmp345
	mov.b	@r1,r1	! native_bodies_enabled,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	cmp/hi	r2,r3	! tmp346, tmp345
	bf.s	.L2114		!
	extu.b	r1,r1	! native_bodies_enabled, pretmp_129
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.l	.L2132,r3	!, tmp349
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.w	.L2133,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	add	r7,r3	! _1, tmp349
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	cmp/hi	r2,r3	! tmp350, tmp349
	bt	.L2185		!
	bra	.L2115	!
	tst	r1,r1	! pretmp_129
.L2185:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:68:     if(native_bodies_enabled &&
	tst	r1,r1	! pretmp_129
	bt	.L2075		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_objects.inc:256: return pc<0x45400u && pages[pc>>8];
	mov.l	.L2134,r1	!, tmp352
	cmp/hi	r1,r7	! tmp352, _1
	bt.s	.L2096		!
	mov	r7,r1	! _1, tmp354
	mov.l	.L2135,r2	!, tmp353
	shlr8	r1	!, tmp354
	mov	r1,r0	! tmp354,
	mov.b	@(r0,r2),r1	! pages, tmp355
	tst	r1,r1	! tmp355
	bf	.L2095		!
.L2096:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.l	.L2136,r2	!, tmp357
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.w	.L2137,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	add	r7,r2	! _1, tmp357
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	cmp/hi	r1,r2	! tmp358, tmp357
	bf	.L2095		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:70:         cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
	mov.l	.L2138,r0	!, tmp359
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	mov.w	.L2139,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:70:         cpu.pc-0x4530cu<0xd2cu))return fuse_native_bodies();
	add	r7,r0	! _1, tmp359
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:69:        (native_objects_entry(cpu.pc) || cpu.pc-0x22a38u<0x162u ||
	cmp/hi	r1,r0	! tmp360, tmp359
	bf	.L2095		!
	.align 2
.L2075:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:455:     if(!native_dispatch_entry(cpu.pc))return 0;
	mov	#0,r0	!, <retval>
.L2072:
	.align 2
.L2188:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:491: }
	lds.l	@r15+,pr	!,
	rts		
	mov.l	@r15+,r8	!,
	.align 1
.L2114:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	tst	r1,r1	! pretmp_129
	bt	.L2093		!
.L2095:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L2140,r0	!, tmp347
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:491: }
	lds.l	@r15+,pr	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	jmp	@r0	! tmp347
	mov.l	@r15+,r8	!,
	.align 1
.L2113:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov.w	.L2141,r2	!,
	add	r7,r2	! _1, tmp245
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	cmp/hi	r1,r2	! tmp246, tmp245
	bt	.L2184		!
	bra	.L2116
	nop	!
.L2184:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.l	.L2142,r1	!, tmp248
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.w	.L2143,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	add	r7,r1	! _1, tmp248
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	cmp/hi	r2,r1	! tmp252, tmp248
	bf	.L2175		!
	mov.l	.L2144,r1	!, tmp254
	cmp/eq	r1,r7	! tmp254, _1
	bf	.L2183		!
.L2175:
	bra	.L2097
	nop	!
.L2183:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_kernels.inc:35:     if(cpu.pc==0x1145au)return fuse_native_tile_query();
	mov.l	.L2145,r1	!, tmp258
	cmp/eq	r1,r7	! tmp258, _1
	bf	.L2081		!
	bra	.L2117
	nop	!
.L2081:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:471:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.l	.L2146,r2	!, tmp262
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:471:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.w	.L2147,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:471:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	add	r7,r2	! _1, tmp262
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:471:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	cmp/hi	r1,r2	! tmp263, tmp262
	bf	.L2118		!
.L2083:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:472:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.w	.L2148,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:472:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.w	.L2149,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:472:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	add	r7,r2	! _1, tmp267
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:472:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	cmp/hi	r1,r2	! tmp268, tmp267
	bt	.L2085		!
	bra	.L2119
	nop	!
.L2085:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:475:     if(cpu.pc==0x1148u || cpu.pc==0x115cu)return fuse_poll_iterations();
	mov.w	.L2150,r1	!,
	cmp/eq	r1,r7	! tmp368, tmp367
	bt.s	.L2178		!
	add	#20,r1	!, tmp277
	cmp/eq	r1,r7	! tmp277, _1
	bf	.L2180		!
.L2178:
	bra	.L2098
	nop	!
.L2180:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:478:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L2151,r1	!,
	cmp/eq	r1,r7	! tmp282, _1
	add	#6,r1	!, tmp285
	movt	r2		! tmp283
	cmp/eq	r1,r7	! tmp285, _1
	movt	r1		! tmp364
	or	r2,r1		! tmp283, tmp287
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:478:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L2152,r2	!,
	cmp/eq	r2,r7	! tmp289, _1
	movt	r2		! tmp290
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:479:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r1,r2		! tmp287, tmp292
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:478:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.w	.L2153,r1	!,
	cmp/eq	r1,r7	! tmp294, _1
	movt	r1		! tmp295
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:479:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r1,r2		! tmp295, tmp297
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:478:     if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
	mov.l	.L2154,r1	!, tmp299
	cmp/eq	r1,r7	! tmp299, _1
	movt	r1		! tmp300
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:479:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	or	r2,r1		! tmp297, tmp304
	tst	r1,r1	! tmp304
	bf	.L2088		!
	mov.l	.L2155,r1	!, tmp370
	cmp/eq	r1,r7	! tmp370, tmp369
	bt.s	.L2088		!
	mov	#-9,r1	!, tmp310
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:479:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	mov.w	.L2156,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:480:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	and	r7,r1	! _1, tmp309
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:479:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	cmp/eq	r2,r1	! tmp312, tmp309
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:480:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	mov.w	.L2157,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:479:        cpu.pc==0x11e14u || cpu.pc==0x25d24u ||
	movt	r1		! tmp313
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:480:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	cmp/eq	r2,r7	! tmp315, _1
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:480:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	movt	r2		! tmp363
	or	r1,r2		! tmp313, tmp317
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:480:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	mov.w	.L2158,r1	!,
	cmp/eq	r1,r7	! tmp319, _1
	movt	r1		! tmp320
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:480:        (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
	or	r2,r1		! tmp317, tmp322
	tst	r1,r1	! tmp324
	bf	.L2088		!
	mov.w	.L2159,r1	!,
	cmp/eq	r1,r7	! tmp326, _1
	bf	.L2179		!
	.align 2
.L2088:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:482:        if(fuse_native_iterations())return 1;
	mov.l	.L2160,r0	!, tmp329
	jsr	@r0
	nop	! tmp329
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:482:        if(fuse_native_iterations())return 1;
	tst	r0,r0	! _18
	bf	.L2084		!
	mov.l	@(0,r8),r7	! cpu.pc, _1
.L2179:
	bra	.L2076
	nop	!
	.align 1
.L2084:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:470:     if(fuse_native_kernels())return 1;
	bra	.L2072	!
	mov	#1,r0	!, <retval>
	.align 1
.L2099:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:487:         return fuse_native_routines();
	mov.l	.L2161,r0	!, tmp342
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:491: }
	lds.l	@r15+,pr	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:487:         return fuse_native_routines();
	jmp	@r0	! tmp342
	mov.l	@r15+,r8	!,
	.align 1
.L2093:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	mov.l	.L2162,r0	!, tmp348
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:491: }
	lds.l	@r15+,pr	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:66:     if(cpu.pc-0x10e06u<0x67eu)return native_bodies_enabled?fuse_native_bodies():fuse_native_movement();
	jmp	@r0	! tmp348
	mov.l	@r15+,r8	!,
	.align 1
.L2115:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	bf	.L2095		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	mov.l	.L2163,r0	!, tmp351
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:491: }
	lds.l	@r15+,pr	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_functions.inc:67:     if(cpu.pc-0x11e20u<0x2c4u)return native_bodies_enabled?fuse_native_bodies():fuse_native_collision();
	jmp	@r0	! tmp351
	mov.l	@r15+,r8	!,
	.align 1
.L2118:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:471:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	mov.l	.L2164,r0	!, tmp264
	jsr	@r0
	nop	! tmp264
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:471:     if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
	tst	r0,r0	! _7
	bf	.L2084		!
	bra	.L2083	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L2126:
	.short	-12568
.L2127:
	.short	743
.L2131:
	.short	1661
.L2133:
	.short	707
.L2137:
	.short	353
.L2139:
	.short	3371
.L2141:
	.short	-4424
.L2143:
	.short	291
.L2147:
	.short	247
.L2148:
	.short	-12604
.L2149:
	.short	581
.L2150:
	.short	4424
.L2151:
	.short	1156
.L2152:
	.short	1168
.L2153:
	.short	1174
.L2156:
	.short	1094
.L2157:
	.short	12948
.L2158:
	.short	13040
.L2159:
	.short	12634
.L2165:
	.align 2
.L2120:
	.long	_cpu+64
.L2121:
	.long	286775
.L2122:
	.long	_native_dispatch_pages
.L2123:
	.long	_native_dispatch_entries
.L2124:
	.long	_bit.6587
.L2125:
	.long	_entry_low_byte.6592
.L2128:
	.long	-154892
.L2129:
	.long	_native_bodies_enabled.lto_priv.207
.L2130:
	.long	-69126
.L2132:
	.long	-73248
.L2134:
	.long	283647
.L2135:
	.long	_pages.4315
.L2136:
	.long	-141880
.L2138:
	.long	-283404
.L2140:
	.long	_fuse_native_bodies
.L2142:
	.long	-210250
.L2144:
	.long	73284
.L2145:
	.long	70746
.L2146:
	.long	-140730
.L2154:
	.long	73236
.L2155:
	.long	154916
.L2160:
	.long	_fuse_native_iterations.lto_priv.219
.L2161:
	.long	_fuse_native_routines.lto_priv.218
.L2162:
	.long	_fuse_native_movement.lto_priv.224
.L2163:
	.long	_fuse_native_collision.lto_priv.223
.L2164:
	.long	_fuse_native_title_wait.lto_priv.222
	.align 1
.L2116:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_kernels.inc:33:     if(cpu.pc-0x1148u<0x26u)return fuse_native_polls();
	mov.l	.L2166,r0	!, tmp247
	jsr	@r0
	nop	! tmp247
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:470:     if(fuse_native_kernels())return 1;
	tst	r0,r0	! _65
.L2187:
	bf	.L2084		!
	bra	.L2081	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L2119:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:472:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	mov.l	.L2167,r0	!, tmp269
	jsr	@r0
	nop	! tmp269
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:472:     if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
	tst	r0,r0	! _10
	bf	.L2084		!
	bra	.L2085	!
	mov.l	@(0,r8),r7	! cpu.pc, _1
	.align 1
.L2097:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_kernels.inc:34:     if(cpu.pc-0x3354au<0x124u || cpu.pc==0x11e44u)return fuse_native_object_walk();
	mov.l	.L2168,r0	!, tmp257
	jsr	@r0
	nop	! tmp257
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:470:     if(fuse_native_kernels())return 1;
	bra	.L2187	!
	tst	r0,r0	! _65
	.align 1
.L2098:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:475:     if(cpu.pc==0x1148u || cpu.pc==0x115cu)return fuse_poll_iterations();
	mov.l	.L2169,r0	!, tmp280
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:491: }
	lds.l	@r15+,pr	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:475:     if(cpu.pc==0x1148u || cpu.pc==0x115cu)return fuse_poll_iterations();
	jmp	@r0	! tmp280
	mov.l	@r15+,r8	!,
	.align 1
.L2117:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/native_kernels.inc:35:     if(cpu.pc==0x1145au)return fuse_native_tile_query();
	mov.l	.L2170,r0	!, tmp259
	jsr	@r0
	nop	! tmp259
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-dispatch/generated_source/src/board.c:470:     if(fuse_native_kernels())return 1;
	bra	.L2187	!
	tst	r0,r0	! _65
.L2171:
	.align 2
.L2166:
	.long	_fuse_native_polls.lto_priv.227
.L2167:
	.long	_fuse_native_sprite_driver.lto_priv.221
.L2168:
	.long	_fuse_native_object_walk.lto_priv.226
.L2169:
	.long	_fuse_poll_iterations.lto_priv.220
.L2170:
	.long	_fuse_native_tile_query.lto_priv.225
