.L3807:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/assets.c:418:         uint32_t bits = source->backgrounds[word];
	mov.l	@r12+,r2	! MEM[base: _2525, offset: 0B], bits
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/assets.c:419:         destination->backgrounds[word] |= bits;
	mov.l	@r10+,r1	! MEM[base: _2524, offset: 0B], _1052
	mov	r10,r3	! ivtmp.1167, tmp3397
	add	#-64,r3	!, tmp3397
	or	r2,r1		! bits, tmp3398
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/assets.c:423:         if (bits == UINT32_MAX && word < CN_ASSETS_BG_SLOTS / 32u) {
	mov	r2,r0	! bits,
	cmp/eq	#-1,r0	!,
	bf.s	.L4151		!
	mov.l	r1,@(60,r3)	! tmp3398, MEM[base: _2523, offset: 4294967292B]
	mov	#62,r3	!, tmp5778
	cmp/hs	r9,r3	! tmp5779, tmp5778
	bf.s	.L5781		!
	tst	r2,r2	! bits
	mov	r11,r1	! ivtmp.1172, ivtmp.1160
	add	#-128,r1	!, ivtmp.1160
	mov	#32,r3	!, tmp5693
	.align 2
.L3812:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/assets.c:426:                 entry->pins |= (unsigned char)pin;
	mov.b	@r1,r2	! MEM[base: _2547, offset: 0B],
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/assets.c:428:             } while (entry != end);
	dt	r3		! tmp5693
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/assets.c:426:                 entry->pins |= (unsigned char)pin;
	or	r7,r2		! _380, tmp3408
	mov.b	r2,@r1	! tmp3408, MEM[base: _2547, offset: 0B]
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/assets.c:428:             } while (entry != end);
	bf.s	.L3812		!
	add	#4,r1	!, ivtmp.1160
.L3811:
	mov.w	.L5218,r0	!,
	add	#1,r9	!, ivtmp.1161
	bra	.L3807	!
	add	r0,r11	!, ivtmp.1172
	.align 1
.L4151:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/assets.c:431:         while (bits) {
	tst	r2,r2	! bits
	.align 1
