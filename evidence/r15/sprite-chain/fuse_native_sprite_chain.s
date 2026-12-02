_fuse_native_sprite_chain:
	mov.l	r8,@-r15	!,
	mov.l	r9,@-r15	!,
	mov.l	r10,@-r15	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:6:     unsigned completed=0;
	mov	#0,r10	!, completed
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:5: {
	mov.l	r11,@-r15	!,
	mov.l	r12,@-r15	!,
	mov.l	.L809,r11	!, tmp224
	mov.l	r13,@-r15	!,
	mov.l	r14,@-r15	!,
	mov.l	@(0,r11),r7	! cpu.pc, _3
	mov.w	.L810,r9	!,
	mov.w	.L811,r8	!,
	mov.w	.L812,r14	!,
	mov.w	.L813,r13	!,
	mov.w	.L814,r12	!,
	sts.l	pr,@-r15	!,
	.align 2
.L798:
	cmp/eq	r9,r7	! tmp180, _3
	bt.s	.L787		!
	cmp/hi	r9,r7	! tmp180, _3
	bf.s	.L806		!
	cmp/eq	r8,r7	! tmp225, _3
	bt.s	.L790		!
	cmp/hi	r8,r7	! tmp225, _3
	bf.s	.L807		!
	cmp/eq	r14,r7	! tmp226, _3
	bt.s	.L790		!
	cmp/eq	r13,r7	! tmp227, _3
	bt.s	.L787		!
	cmp/eq	r12,r7	! tmp228, _3
	bt	.L787		!
.L791:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:20:         if(!progressed)progressed=fuse_native_routines();
	mov.l	.L825,r0	!, tmp201
	jsr	@r0
	nop	! tmp201
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:21:         if(!progressed)break;
	tst	r0,r0	! progressed
	bt.s	.L832		!
	mov	r10,r0	! completed, <retval>
.L797:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:25:     }while(cpu.cycles_remaining>0 && cpu.pc-0x3118u<0x2e8u &&
	mov.l	.L816,r1	!, tmp199
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:26:            native_dispatch_entry(cpu.pc));
	mov.l	@(52,r1),r1	! cpu.cycles_remaining, cpu.cycles_remaining
	cmp/pl	r1	! cpu.cycles_remaining
	bf.s	.L833		!
	mov	#1,r0	!, <retval>
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:25:     }while(cpu.cycles_remaining>0 && cpu.pc-0x3118u<0x2e8u &&
	mov.l	@(0,r11),r7	! cpu.pc, _3
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:25:     }while(cpu.cycles_remaining>0 && cpu.pc-0x3118u<0x2e8u &&
	mov.w	.L817,r2	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:25:     }while(cpu.cycles_remaining>0 && cpu.pc-0x3118u<0x2e8u &&
	mov.w	.L818,r1	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:25:     }while(cpu.cycles_remaining>0 && cpu.pc-0x3118u<0x2e8u &&
	add	r7,r2	! _3, tmp204
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:25:     }while(cpu.cycles_remaining>0 && cpu.pc-0x3118u<0x2e8u &&
	cmp/hi	r1,r2	! tmp205, tmp204
	bt.s	.L833		!
	mov	r7,r1	! _3, tmp208
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:213:     unsigned page=native_dispatch_pages[pc>>8];
	mov.l	.L819,r2	!, tmp207
	shlr8	r1	!, tmp208
	mov	r1,r0	! tmp208,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r7,r1	! _3, tmp211
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:213:     unsigned page=native_dispatch_pages[pc>>8];
	mov.b	@(r0,r2),r2	! native_dispatch_pages,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp211
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r3	!,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	shlr2	r1	!, tmp211
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	and	r3,r1	!, tmp212
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	extu.b	r2,r3	!, tmp213
	mov.l	.L820,r2	!, tmp206
	shll2	r3	!, tmp213
	shll2	r3	!, tmp213
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	r1,r0	! tmp212,
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	add	r3,r2	! tmp213, tmp214
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_dispatch.inc:214:     return native_dispatch_entries[page][(pc>>4)&15u]&bit[pc&15u];
	mov	#15,r1	!, tmp217
	mov.l	.L821,r3	!, tmp216
	and	r7,r1	! _3, tmp217
	mov.b	@(r0,r2),r2	! native_dispatch_entries, tmp230
	mov	r1,r0	! tmp217,
	mov.b	@(r0,r3),r1	! bit, tmp229
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:25:     }while(cpu.cycles_remaining>0 && cpu.pc-0x3118u<0x2e8u &&
	tst	r1,r2	! tmp229, tmp230
	bf.s	.L798		!
	mov	#1,r10	!, completed
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:25:     }while(cpu.cycles_remaining>0 && cpu.pc-0x3118u<0x2e8u &&
	mov	#1,r0	!, <retval>
.L833:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:28: }
	lds.l	@r15+,pr	!,
	mov.l	@r15+,r14	!,
	mov.l	@r15+,r13	!,
	mov.l	@r15+,r12	!,
	mov.l	@r15+,r11	!,
	mov.l	@r15+,r10	!,
	mov.l	@r15+,r9	!,
	rts
	mov.l	@r15+,r8	!,
	.align 1
.L807:
	mov.w	.L822,r1	!,
	cmp/eq	r1,r7	! tmp191, _3
	bt	.L787		!
	mov.w	.L823,r1	!,
	cmp/eq	r1,r7	! tmp192, _3
	bf	.L791		!
	.align 2
.L787:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:13:             progressed=fuse_native_sprite_driver();break;
	mov.l	.L829,r0	!, tmp196
	jsr	@r0
	nop	! tmp196
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:20:         if(!progressed)progressed=fuse_native_routines();
	tst	r0,r0	! progressed
.L831:
	bf	.L797		!
.L805:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:20:         if(!progressed)progressed=fuse_native_routines();
	mov.l	.L825,r0	!, tmp201
	jsr	@r0
	nop	! tmp201
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:21:         if(!progressed)break;
	tst	r0,r0	! progressed
	bf.s	.L797		!
	mov	r10,r0	! completed, <retval>
.L832:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:28: }
	lds.l	@r15+,pr	!,
	mov.l	@r15+,r14	!,
	mov.l	@r15+,r13	!,
	mov.l	@r15+,r12	!,
	mov.l	@r15+,r11	!,
	mov.l	@r15+,r10	!,
	mov.l	@r15+,r9	!,
	rts
	mov.l	@r15+,r8	!,
	.align 1
.L806:
	mov.w	.L826,r1	!,
	cmp/eq	r1,r7	! tmp182, _3
	bt.s	.L787		!
	cmp/hi	r1,r7	! tmp182, _3
	bt.s	.L789		!
	add	#-54,r1	!, tmp184
	cmp/eq	r1,r7	! tmp184, _3
	bt.s	.L787		!
	add	#30,r1	!, tmp185
	cmp/eq	r1,r7	! tmp185, _3
	bf	.L791		!
.L790:
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:17:             progressed=fuse_native_iterations();break;
	mov.l	.L827,r0	!, tmp197
	jsr	@r0
	nop	! tmp197
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:20:         if(!progressed)progressed=fuse_native_routines();
	tst	r0,r0	! progressed
	bt	.L805		!
	bra	.L797
	nop	!
	.align 1
.L789:
	mov.w	.L828,r1	!,
	cmp/eq	r1,r7	! tmp186, _3
	bt.s	.L787		!
	add	#6,r1	!, tmp187
	cmp/eq	r1,r7	! tmp187, _3
	bt.s	.L787		!
	add	#-10,r1	!, tmp188
	cmp/eq	r1,r7	! tmp188, _3
	bf	.L791		!
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:13:             progressed=fuse_native_sprite_driver();break;
	mov.l	.L829,r0	!, tmp196
	jsr	@r0
	nop	! tmp196
! /workspace/scratch/2e50c771c446/caveman-r15-sprite-chain/src/native_sprite_chain.inc:20:         if(!progressed)progressed=fuse_native_routines();
	bra	.L831	!
	tst	r0,r0	! progressed
	.align 1
.L810:
	.short	12678
.L811:
	.short	12948
.L812:
	.short	13040
.L813:
	.short	13184
.L814:
	.short	13038
.L817:
	.short	-12568
.L818:
	.short	743
.L822:
	.short	12684
.L823:
	.short	12904
.L826:
	.short	12658
.L828:
	.short	12666
.L830:
	.align 2
.L809:
	.long	_cpu+64
.L825:
	.long	_fuse_native_routines.lto_priv.228
.L816:
	.long	_cpu+188
.L819:
	.long	_native_dispatch_pages
.L820:
	.long	_native_dispatch_entries
.L821:
	.long	_bit.6780
.L829:
	.long	_fuse_native_sprite_driver.lto_priv.238
.L827:
	.long	_fuse_native_iterations.lto_priv.230
	.size	_fuse_native_sprite_chain, .-_fuse_native_sprite_chain
