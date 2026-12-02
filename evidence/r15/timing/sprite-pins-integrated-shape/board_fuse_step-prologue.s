_board_fuse_step.lto_priv.172:
	mov.l	r8,@-r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:487:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	mov.l	.L3332,r8	!, tmp501
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:212:     if(pc>=0x46038u)return 0;
	mov.l	.L3333,r1	!, tmp262
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/board.c:487:     if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
	mov.l	@(0,r8),r7	! cpu.pc, _1
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:212:     if(pc>=0x46038u)return 0;
	cmp/hi	r1,r7	! tmp262, _1
	bt.s	.L3243		!
	sts.l	pr,@-r15	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:213:     unsigned page=native_dispatch_pages[pc>>8];
	mov.l	.L3334,r2	!, tmp267
	mov	r7,r1	! _1, tmp268
	shlr8	r1	!, tmp268
	mov	r1,r0	! tmp268,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r7,r1	! _1, tmp271
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:213:     unsigned page=native_dispatch_pages[pc>>8];
	mov.b	@(r0,r2),r2	! native_dispatch_pages,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp271
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r3	!,
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp271
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	and	r3,r1	!, tmp272
! /workspace/scratch/2e50c771c446/host_tools/r15-windows-sprite-pins-integrated/generated_source/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	extu.b	r2,r3	!, tmp273
	mov.l	.L3335,r2	!, tmp266
