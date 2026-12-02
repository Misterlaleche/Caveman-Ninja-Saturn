_draw_sprites:
	mov.l	r8,@-r15	!,
	mov	#92,r0	!,
	mov.l	r9,@-r15	!,
	tst	r4,r4	! tmp1
	mov.l	r10,@-r15	!,
	mov.l	r11,@-r15	!,
	mov.l	r12,@-r15	!,
	mov.l	r13,@-r15	!,
	mov.l	r14,@-r15	!,
	mov	#-16,r14	!, tmp260
	sts.l	pr,@-r15	!,
	add	#-96,r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:475: {
	mov.l	r4,@(r0,r15)	! mirror, %sfp
	bt.s	.L2851		!
	mov.l	r5,@(44,r15)	! demand_only, %sfp
	mov	#16,r14	!, tmp260
.L2851:
	mov.l	.L2886,r3	!,
	mov	#64,r2	!,
	add	r15,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:480:     for (unsigned int index = 0; index < 1024; index += 4) {
	mov	#0,r6	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:476:     unsigned int decoded = 0;
	mov	#0,r1	!,
	mov.l	r3,@(20,r2)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:480:     for (unsigned int index = 0; index < 1024; index += 4) {
	mov.l	r6,@(24,r2)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:476:     unsigned int decoded = 0;
	bra	.L2865	!
	mov.l	r1,@(40,r15)	!, %sfp
	.align 1
.L2853:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:480:     for (unsigned int index = 0; index < 1024; index += 4) {
	add	r15,r1	!,
	mov	#88,r0	!,
	mov.l	@(r0,r15),r2	! %sfp,
	mov.l	@(20,r1),r3	! %sfp,
	add	#4,r2	!,
	mov.l	r2,@(24,r1)	!, %sfp
	add	#8,r3	!,
	mov.l	r3,@(20,r1)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:480:     for (unsigned int index = 0; index < 1024; index += 4) {
	mov	r2,r0	!,
	mov.w	.L2887,r1	!,
	cmp/eq	r1,r0	! tmp340,
	bf.s	.L2928		!
	mov	#84,r0	!,
	bra	.L2882
	nop	!
.L2865:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:481:         unsigned int yw = board.display[index], code = board.display[index + 1];
	mov	#84,r0	!,
.L2928:
	mov.l	@(r0,r15),r2	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:483:         if ((yw & 0x1000u) && (board.ticks & 1u))
	mov.w	.L2888,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:481:         unsigned int yw = board.display[index], code = board.display[index + 1];
	mov.w	@r2,r7	! MEM[base: _182, offset: 0B],
	extu.w	r7,r7	! MEM[base: _182, offset: 0B], _1
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:483:         if ((yw & 0x1000u) && (board.ticks & 1u))
	tst	r3,r7	!, _1
	bt.s	.L2930		!
	mov	#84,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:483:         if ((yw & 0x1000u) && (board.ticks & 1u))
	mov.l	.L2889,r1	!, tmp267
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:483:         if ((yw & 0x1000u) && (board.ticks & 1u))
	mov.l	@(44,r1),r0	! board.ticks, board.ticks
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:483:         if ((yw & 0x1000u) && (board.ticks & 1u))
	tst	#1,r0	!, board.ticks
	bf.s	.L2853		!
	mov	#64,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:482:         unsigned int xw = board.display[index + 2];
	mov	#84,r0	!,
.L2930:
	mov.l	@(r0,r15),r6	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:485:         unsigned int count = 1u << ((yw >> 9) & 3u);
	mov	#1,r4	!,
	mov.l	.L2890,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:482:         unsigned int xw = board.display[index + 2];
	mov.w	@(4,r6),r0	!,, MEM[base: _182, offset: 4B]
	extu.w	r0,r2	! MEM[base: _182, offset: 4B], _5
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:485:         unsigned int count = 1u << ((yw >> 9) & 3u);
	mov	r7,r0	! _1, tmp271
	shlr8	r0	!, tmp271
	shlr	r0		! tmp271
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:487:         int x = xw & 511, y = yw & 511;
	mov.w	.L2891,r6	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:485:         unsigned int count = 1u << ((yw >> 9) & 3u);
	and	#3,r0	!, tmp271
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:488:         if (x >= 256) x -= 512;
	mov.w	.L2894,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:487:         int x = xw & 511, y = yw & 511;
	mov	r2,r13	! _5, x
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette/generated_source/src/video.c:485:         unsigned int count = 1u << ((yw >> 9) & 3u);
	jsr	@r1	!
	mov.l	r0,@(36,r15)	! tmp271, %sfp
	mov	r0,r9	! tmp271, count
