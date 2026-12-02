.L5576:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:415:     unsigned int pin = 1u << current_view;
	mov.l	.L5152,r1	!, tmp3370
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:416:     destination->complete = 0;
	mov.w	.L5153,r5	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:415:     unsigned int pin = 1u << current_view;
	jsr	@r1	! tmp3370
	mov	r6,r0	! _1045,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:416:     destination->complete = 0;
	mov.l	@(36,r10),r1	! %sfp, tmp3374
	mul.l	r5,r6	! tmp3373, _1045
	sts	macl,r6	!, tmp3372
	add	r6,r1	! tmp3372, tmp3374
	mov	#0,r2	!, tmp3376
	mov.l	r2,@(8,r1)	! tmp3376, MEM[(struct CacheView *)&cache_views][_1045].complete
	mul.l	r5,r3	! tmp3373, index
	mov.l	@(36,r10),r1	! %sfp,
	sts	macl,r11	!, tmp3377
	mov.l	.L5154,r4	!, tmp5620
	add	#12,r6	!, tmp3383
	mov.l	.L5155,r5	!, tmp5621
	add	#12,r11	!, tmp3379
	mov	r1,r9	!, ivtmp.1163
	add	r6,r9	! tmp3383, ivtmp.1163
	add	r1,r11	!, ivtmp.1160
	mov	#0,r6	!, ivtmp.1164
	extu.b	r0,r8	! pin, _1355
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:417:     for (unsigned int word = 0; word < sizeof(source->backgrounds) / sizeof(source->backgrounds[0]); ++word) {
	mov	#64,r10	!, tmp5674
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:418:         uint32_t bits = source->backgrounds[word];
	mov.l	@r11+,r2	! MEM[base: _2516, offset: 0B], bits
	.align 2
.L5722:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:419:         destination->backgrounds[word] |= bits;
	mov.l	@r9+,r1	! MEM[base: _2515, offset: 0B], _1052
	mov	r9,r3	! ivtmp.1163, tmp3385
	add	#-64,r3	!, tmp3385
	or	r2,r1		! bits, tmp3386
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:420:         while (bits) {
	tst	r2,r2	! bits
	bf.s	.L3812		!
	mov.l	r1,@(60,r3)	! tmp3386, MEM[base: _2514, offset: 4294967292B]
.L5481:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:417:     for (unsigned int word = 0; word < sizeof(source->backgrounds) / sizeof(source->backgrounds[0]); ++word) {
	bra	.L3813	!
	dt	r10		! tmp5674
	.align 1
.L4570:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:396:     if (!(bits & 0xffffu)) { bits >>= 16; offset = 16; }
	mov	r2,r1	! bits, bits
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:396:     if (!(bits & 0xffffu)) { bits >>= 16; offset = 16; }
	mov.l	r3,@(60,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:396:     if (!(bits & 0xffffu)) { bits >>= 16; offset = 16; }
	shlr16	r1	!, bits
.L3809:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:397:     if (!(bits & 0xffu)) { bits >>= 8; offset += 8; }
	extu.b	r1,r3	! bits, bits
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:397:     if (!(bits & 0xffu)) { bits >>= 8; offset += 8; }
	tst	r3,r3	! bits
	bf.s	.L5765		!
	mov	r1,r0	! bits,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:397:     if (!(bits & 0xffu)) { bits >>= 8; offset += 8; }
	mov.l	@(60,r15),r3	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:397:     if (!(bits & 0xffu)) { bits >>= 8; offset += 8; }
	shlr8	r1	!, bits
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:397:     if (!(bits & 0xffu)) { bits >>= 8; offset += 8; }
	add	#8,r3	!,
	mov.l	r3,@(60,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:398:     if (!(bits & 0xfu)) { bits >>= 4; offset += 4; }
	mov	r1,r0	! bits,
.L5765:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:398:     if (!(bits & 0xfu)) { bits >>= 4; offset += 4; }
	mov	#15,r3	!, _1064
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:398:     if (!(bits & 0xfu)) { bits >>= 4; offset += 4; }
	tst	#15,r0	!,
	bf.s	.L3811		!
	and	r1,r3	! bits, _1064
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:398:     if (!(bits & 0xfu)) { bits >>= 4; offset += 4; }
	mov.l	@(60,r15),r3	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:398:     if (!(bits & 0xfu)) { bits >>= 4; offset += 4; }
	shlr2	r1	!, bits
	shlr2	r1	!, bits
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:398:     if (!(bits & 0xfu)) { bits >>= 4; offset += 4; }
	add	#4,r3	!,
	mov.l	r3,@(60,r15)	!, %sfp
	mov	#15,r3	!, _1064
	and	r1,r3	! bits, _1064
.L3811:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:399:     return offset + nibble[bits & 15u];
	mov	r3,r0	! _1064,
	mov.b	@(r0,r4),r3	! nibble,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:421:             unsigned int slot = word * 32u + first_pin(bits);
	mov.l	@(60,r15),r0	! %sfp, tmp3394
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:399:     return offset + nibble[bits & 15u];
	extu.b	r3,r1	! tmp3393, tmp3392
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:421:             unsigned int slot = word * 32u + first_pin(bits);
	add	r6,r0	! ivtmp.1164, tmp3394
	add	r0,r1	! tmp3394, slot
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:422:             cache[slot].pins |= (unsigned char)pin;
	shll2	r1	!, tmp3396
	add	r5,r1	! tmp5621, tmp3397
	add	#3,r1	!, tmp3398
	mov.b	@r1,r3	! cache[slot_1074].pins,
	or	r8,r3		! _1355, tmp3404
	mov.b	r3,@r1	! tmp3404, cache[slot_1074].pins
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:423:             bits &= bits - 1u;
	mov	r2,r1	! bits, _1078
	add	#-1,r1	!, _1078
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:423:             bits &= bits - 1u;
	and	r1,r2	! _1078, bits
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:420:         while (bits) {
	tst	r1,r2	! _1078, bits
	bt	.L5481		!
.L3812:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:396:     if (!(bits & 0xffffu)) { bits >>= 16; offset = 16; }
	extu.w	r2,r1	! bits, bits
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:396:     if (!(bits & 0xffffu)) { bits >>= 16; offset = 16; }
	tst	r1,r1	! bits
	bt.s	.L4570		!
	mov	#16,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:395:     unsigned int offset = 0;
	mov	#0,r0	!,
	mov.l	r0,@(60,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/assets.c:396:     if (!(bits & 0xffffu)) { bits >>= 16; offset = 16; }
	bra	.L3809	!
	mov	r2,r1	! bits, bits
	.align 1
