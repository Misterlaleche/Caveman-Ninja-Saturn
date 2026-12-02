	.type	_command, @function
_command:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:383:     if (emit.used >= emit.room) {
	mov.l	.L2131,r1	!, tmp202
	mov.l	@(12,r1),r6	! emit.used, _1
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:383:     if (emit.used >= emit.room) {
	mov.l	@(8,r1),r2	! emit.room, emit.room
	cmp/hs	r2,r6	! emit.room, _1
	bt.s	.L2130		!
	mov	r6,r2	! _1, tmp186
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:387:     unsigned int index = emit.used++;
	add	#1,r2	!, tmp186
! /workspace/scratch/2e50c771c446/host_tools/sdk/joengine-2026.3/jo_engine/internal/vdp1_command_pipeline.h:107:     key = JO_FIXED_TO_INT(z) + __jo_vdp1_depth_bias;
	exts.w	r4,r4	! depth, tmp191
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:387:     unsigned int index = emit.used++;
	mov.l	r2,@(12,r1)	! tmp186, emit.used
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:388:     emit.keys[index] = __jo_vdp1_sort_key((jo_fixed)(depth * 65536));
	cmp/pz	r4	! tmp191
	mov.l	@(4,r1),r3	! emit.keys, emit.keys
	mov	r6,r2	! _1, tmp189
	add	r2,r2	! tmp189
	subc	r7,r7	! tmp205
	mov	r2,r0	! tmp189,
	and	r7,r4	! tmp205, tmp191
	mov.w	r4,@(r0,r3)	! tmp191, *_9
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:389:     jo_vdp1_command *result = emit.commands + index;
	mov	r6,r0	! _1, tmp195
	shll2	r0	!, tmp195
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:389:     jo_vdp1_command *result = emit.commands + index;
	mov.l	@r1,r1	! emit.commands, emit.commands
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:389:     jo_vdp1_command *result = emit.commands + index;
	add	r0,r0	! tmp195
	shll2	r0	!, tmp195
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:389:     jo_vdp1_command *result = emit.commands + index;
	mov	r0,r2	! tmp195, <retval>
	add	r1,r2	! emit.commands, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:390:     result->link = result->grda = 0;
	mov	#0,r1	!, tmp198
	mov	r1,r0	!,
	mov.w	r0,@(28,r2)	!,, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:390:     result->link = result->grda = 0;
	mov.w	r0,@(2,r2)	!,, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:392: }
	rts		
	mov	r2,r0	! <retval>,
	.align 1
.L2130:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:384:         ++cn_video_stats.command_drops;
	mov.l	.L2132,r2	!, tmp181
	mov.l	@(24,r2),r1	! cn_video_stats.command_drops, cn_video_stats.command_drops
	add	#1,r1	!, tmp183
	mov.l	r1,@(24,r2)	! tmp183, cn_video_stats.command_drops
	mov	#0,r2	!, <retval>
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:392: }
	rts		
	mov	r2,r0	! <retval>,
.L2133:
	.align 2
.L2131:
	.long	_emit
.L2132:
	.long	_cn_video_stats
	.size	_command, .-_command
	.align 1
	.align 2
	.type	_sprite_rectangle, @function
_sprite_rectangle:
	mov.l	r8,@-r15	!,
	mov.l	r9,@-r15	!,
	sts.l	pr,@-r15	!,
	add	#-12,r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:407: {
	mov.l	@(24,r15),r9	! source, source
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:408:     if (source < 0 || x >= 320 || x + (int)width <= 0 || y >= 240 || y + (int)height <= 0)
	cmp/pz	r9	! source
	bf.s	.L2134		!
	mov	r4,r8	! x, x
	mov.w	.L2142,r1	!,
	cmp/gt	r1,r4	! tmp197, x
	bt.s	.L2134		!
	movt	r1		! tmp199
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:408:     if (source < 0 || x >= 320 || x + (int)width <= 0 || y >= 240 || y + (int)height <= 0)
	mov	r6,r2	! width, tmp204
	add	r4,r2	! x, tmp204
	cmp/gt	r1,r2	! tmp199, tmp204
	bf	.L2134		!
	mov.w	.L2143,r1	!,
	cmp/gt	r1,r5	! tmp219, tmp218
	bt.s	.L2134		!
	mov	r7,r1	! height, tmp209
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:408:     if (source < 0 || x >= 320 || x + (int)width <= 0 || y >= 240 || y + (int)height <= 0)
	add	r5,r1	! y, tmp209
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:408:     if (source < 0 || x >= 320 || x + (int)width <= 0 || y >= 240 || y + (int)height <= 0)
	cmp/pl	r1	! tmp209
	bf	.L2134		!
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:410:     jo_vdp1_command *c = command(depth);
	mov.l	.L2144,r0	!, tmp210
	mov.l	r5,@(8,r15)	!,
	mov.l	r6,@(4,r15)	!,
	mov.l	r7,@r15	!,
	jsr	@r0	! tmp210
	mov.l	@(36,r15),r4	! depth,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:411:     if (!c)
	tst	r0,r0	! c
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:410:     jo_vdp1_command *c = command(depth);
	mov	r0,r2	!, c
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:411:     if (!c)
	mov.l	@(8,r15),r5	!,
	mov.l	@(4,r15),r6	!,
	bt.s	.L2134		!
	mov.l	@r15,r7	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:413:     c->ctrl = (unsigned short)(flip << 4);
	mov.l	@(32,r15),r1	! flip, flip
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:417:     c->size = (unsigned short)(((width / 8) << 8) | height);
	shlr2	r6	!, tmp214
	shlr	r6		! tmp214
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:413:     c->ctrl = (unsigned short)(flip << 4);
	shll2	r1	!, tmp211
	shll2	r1	!, tmp211
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:413:     c->ctrl = (unsigned short)(flip << 4);
	mov.w	r1,@r0	! tmp211, c_20->ctrl
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:417:     c->size = (unsigned short)(((width / 8) << 8) | height);
	shll8	r6	!, tmp215
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:414:     c->pmod = JO_VDP1_END_CODE_DISABLE | JO_VDP1_COLOR_MODE_16_BANK;
	mov.w	.L2145,r1	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:417:     c->size = (unsigned short)(((width / 8) << 8) | height);
	or	r7,r6		! height, tmp217
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:414:     c->pmod = JO_VDP1_END_CODE_DISABLE | JO_VDP1_COLOR_MODE_16_BANK;
	mov	r1,r0	!,
	mov.w	r0,@(4,r2)	!,, c
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:415:     c->colr = (unsigned short)palette;
	mov.l	@(28,r15),r0	! palette,
	mov.w	r0,@(6,r2)	!,, c
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:416:     c->srca = (unsigned short)source;
	mov	r9,r0	!,
	mov.w	r0,@(8,r2)	!,, c
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:417:     c->size = (unsigned short)(((width / 8) << 8) | height);
	mov	r6,r0	!,
	mov.w	r0,@(10,r2)	!,, c
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:418:     c->xa = (short)x;
	mov	r8,r0	!,
	mov.w	r0,@(12,r2)	!,, c
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:419:     c->ya = (short)y;
	mov	r5,r0	!,
	mov.w	r0,@(14,r2)	!,, c
.L2134:
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-palette-integrated/generated_source/src/video.c:420: }
	add	#12,r15	!,
	lds.l	@r15+,pr	!,
	mov.l	@r15+,r9	!,
	rts		
	mov.l	@r15+,r8	!,
	.align 1
.L2142:
	.short	319
.L2143:
	.short	239
.L2145:
	.short	128
.L2146:
	.align 2
.L2144:
	.long	_command
	.size	_sprite_rectangle, .-_sprite_rectangle
	.align 1
	.align 2
