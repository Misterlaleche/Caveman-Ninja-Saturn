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
	mov	#-16,r14	!, tmp264
	sts.l	pr,@-r15	!,
	add	#-96,r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:475: {
	mov.l	r4,@(r0,r15)	! mirror, %sfp
	bt.s	.L2851		!
	mov.l	r5,@(44,r15)	! demand_only, %sfp
	mov	#16,r14	!, tmp264
.L2851:
	mov.l	.L2886,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:480:     for (unsigned int index = 0; index < 1024; index += 4) {
	mov	#0,r5	!,
	mov	#64,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:476:     unsigned int decoded = 0;
	mov	#0,r1	!,
	mov.l	r2,@(60,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:480:     for (unsigned int index = 0; index < 1024; index += 4) {
	mov.l	r5,@(r0,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:476:     unsigned int decoded = 0;
	bra	.L2865	!
	mov.l	r1,@(40,r15)	!, %sfp
	.align 1
.L2853:
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:480:     for (unsigned int index = 0; index < 1024; index += 4) {
	mov	#64,r0	!,
	.align 1
.L2934:
	mov.l	@(r0,r15),r2	! %sfp,
	mov.l	@(60,r15),r3	! %sfp,
	add	#4,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:480:     for (unsigned int index = 0; index < 1024; index += 4) {
	mov.w	.L2887,r1	!,
	add	#8,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:480:     for (unsigned int index = 0; index < 1024; index += 4) {
	mov.l	r2,@(r0,r15)	!, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:480:     for (unsigned int index = 0; index < 1024; index += 4) {
	mov	r2,r0	!,
	cmp/eq	r1,r0	! tmp348,
	bf.s	.L2865		!
	mov.l	r3,@(60,r15)	!, %sfp
	bra	.L2882
	nop	!
.L2865:
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:481:         unsigned int yw = board.display[index], code = board.display[index + 1];
	mov.l	@(60,r15),r2	! %sfp,
.L2932:
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:483:         if ((yw & 0x1000u) && (board.ticks & 1u))
	mov.w	.L2888,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:481:         unsigned int yw = board.display[index], code = board.display[index + 1];
	mov.w	@r2,r1	! MEM[base: _186, offset: 0B],
	extu.w	r1,r1	! MEM[base: _186, offset: 0B], _1
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:483:         if ((yw & 0x1000u) && (board.ticks & 1u))
	tst	r3,r1	!, _1
	bt	.L2852		!
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:483:         if ((yw & 0x1000u) && (board.ticks & 1u))
	mov.l	.L2889,r2	!, tmp271
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:483:         if ((yw & 0x1000u) && (board.ticks & 1u))
	mov.l	@(44,r2),r0	! board.ticks, board.ticks
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:483:         if ((yw & 0x1000u) && (board.ticks & 1u))
	tst	#1,r0	!, board.ticks
	bf.s	.L2934		!
	mov	#64,r0	!,
.L2852:
	mov.w	.L2890,r11	!,
	mov	r1,r7	! _1, _78
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:489:         if (((yw & 511u) - 248u) <= 144u || ((xw & 511u) - 256u) <= 192u)
	mov.w	.L2891,r6	!,
	and	r11,r7	! tmp275, _78
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:489:         if (((yw & 511u) - 248u) <= 144u || ((xw & 511u) - 256u) <= 192u)
	mov.w	.L2892,r2	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:489:         if (((yw & 511u) - 248u) <= 144u || ((xw & 511u) - 256u) <= 192u)
	add	r7,r6	! _78, tmp276
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:489:         if (((yw & 511u) - 248u) <= 144u || ((xw & 511u) - 256u) <= 192u)
	cmp/hi	r2,r6	! tmp277, tmp276
	bf.s	.L2853		!
	mov.l	@(60,r15),r2	! %sfp,
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:489:         if (((yw & 511u) - 248u) <= 144u || ((xw & 511u) - 256u) <= 192u)
	mov.w	.L2893,r5	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:482:         unsigned int xw = board.display[index + 2];
	mov.w	@(4,r2),r0	!,, MEM[base: _186, offset: 4B]
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:489:         if (((yw & 511u) - 248u) <= 144u || ((xw & 511u) - 256u) <= 192u)
	mov.w	.L2894,r6	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:482:         unsigned int xw = board.display[index + 2];
	extu.w	r0,r2	! MEM[base: _186, offset: 4B], _5
	and	r2,r11	! _5, _95
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:489:         if (((yw & 511u) - 248u) <= 144u || ((xw & 511u) - 256u) <= 192u)
	add	r11,r5	! _95, tmp281
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:489:         if (((yw & 511u) - 248u) <= 144u || ((xw & 511u) - 256u) <= 192u)
	cmp/hi	r6,r5	! tmp282, tmp281
	bf.s	.L2934		!
	mov	#64,r0	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:491:         unsigned int count = 1u << ((yw >> 9) & 3u);
	mov	r1,r0	! _1, tmp283
	shlr8	r0	!, tmp283
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:491:         unsigned int count = 1u << ((yw >> 9) & 3u);
	mov.l	.L2895,r5	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:491:         unsigned int count = 1u << ((yw >> 9) & 3u);
	shlr	r0		! tmp283
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:491:         unsigned int count = 1u << ((yw >> 9) & 3u);
	and	#3,r0	!, tmp283
	mov.l	r0,@(36,r15)	! tmp283, %sfp
! /workspace/scratch/2e50c771c446/host_tools/r15-render-work-audit/assembly-cull/video.c:491:         unsigned int count = 1u << ((yw >> 9) & 3u);
	jsr	@r5	!
	mov	#1,r4	!,
	mov	r0,r8	! tmp283, count
