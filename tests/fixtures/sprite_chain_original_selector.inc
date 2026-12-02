/* Frozen from2f1e6b377479ac601d1cbddf447ee55d2efc4466 src/board.c.
 * Exact original route/priority and slice owner; bodies are unchanged.
 */
static int frozen_board_fuse_step(M68kCpu *unused)
{
    (void)unused;
#if CN_NATIVE_BLOCKS && !CN_NATIVE_ROUTINES
    if(!native_dispatch_entry(cpu.pc) && !native_sort_tail_entry(cpu.pc))goto hot_fallback;
#else
    if(!native_dispatch_entry(cpu.pc))goto hot_fallback;
#endif
    /* One small selector rejects ordinary PCs before any kernel guards.
     * R10 completes polls; the existing bulk fusions keep priority over
     * the broader R09 translations and R11 active function bodies. */
    static const unsigned char entry_low_byte[256]={
        [0x48]=1,[0x50]=1,[0x58]=1,[0x5c]=1,[0x64]=1,[0x6c]=1,
        [0x4a]=1,[0x9a]=1,[0xe2]=1,[0x24]=1,[0x44]=1,[0x5a]=1,
        [0x84]=1,[0x14]=1,[0x46]=1,[0x4e]=1,[0x94]=1,[0xf0]=1,
        [0xba]=1,[0xc2]=1,[0xca]=1,[0xd2]=1,[0x4c]=1,[0x54]=1,[0xae]=1,
        [0x8a]=1,[0x90]=1,[0x96]=1,
        [0x72]=1,[0x76]=1,[0x7a]=1,[0x80]=1,[0x86]=1,[0x8c]=1,
        [0x3c]=1,[0x68]=1,[0xee]=1,
    };
    if(entry_low_byte[cpu.pc&255u]){
#if CN_NATIVE_ROUTINES
    if(fuse_native_kernels())return 1;
    if(cpu.pc-0x225bau<0xf8u && fuse_native_title_wait())return 1;
    if(cpu.pc-0x313cu<0x246u && fuse_native_sprite_driver())return 1;
#endif
#if CN_FAST_POLLS
    if(cpu.pc==0x1148u || cpu.pc==0x115cu){
        if(fuse_poll_iterations())return 1;
        goto hot_fallback;
    }
#endif
#if CN_NATIVE_BLOCKS
    if(cpu.pc==0x484u || cpu.pc==0x48au || cpu.pc==0x490u || cpu.pc==0x496u ||
       cpu.pc==0x11e14u || cpu.pc==0x25d24u || cpu.pc==0x59au ||
       (cpu.pc&~8u)==0x446u || cpu.pc==0x3294u || cpu.pc==0x32f0u ||
       cpu.pc==0x315au)
       if(fuse_native_iterations())return 1;
#endif
    }
#if CN_NATIVE_BLOCKS
    if(cpu.pc-0x25d24u<=0x50u && fuse_native_sort_tail())return 1;
#endif
#if CN_NATIVE_ROUTINES
    if(cpu.pc-0x3118u<0x2e8u || cpu.pc-0x25d0cu<0x6cu){
        if(fuse_native_routines())return 1;
    }else if(fuse_native_functions())return 1;
#endif
hot_fallback:
    /* One shared tail keeps eligibility/fetch/decode out of every native
     * return path, while each old family retains its original first refusal. */
    return fuse_native_hot_control();
}

void frozen_board_execute_cycles(int cycles)
{
#if CN_SLICE_EXEC && (CN_FAST_POLLS || CN_NATIVE_BLOCKS || CN_NATIVE_ROUTINES)
    unsigned char previous_trust=native_slice_callbacks_trusted;
    native_slice_callbacks_trusted=0;
#endif
#if CN_SLICE_EXEC
    if(slice_exec_enabled){
        if(slice_callbacks_are_trusted()){
            ++board_slice_executions;
#if CN_FAST_POLLS || CN_NATIVE_BLOCKS || CN_NATIVE_ROUTINES
            M68kSliceCallback fuse=frozen_board_fuse_step;
            native_slice_callbacks_trusted=1;
#else
            M68kSliceCallback fuse=0;
#endif
            if(rom_bus_enabled){
                const M68kPlainRam ram={board.ram,0x184000u,sizeof(board.ram)};
                m68k_execute_sliced_mapped_bus(&cpu,cycles,fuse,program,CN_PROGRAM_BYTES,
                                               &ram,&board_rom_bus_fetches);
            }
            else m68k_execute_sliced_rom(&cpu,cycles,fuse,program,CN_PROGRAM_BYTES);
            goto finished;
        }
        ++board_slice_fallbacks;
    }
#endif
#if CN_FAST_POLLS || CN_NATIVE_BLOCKS || CN_NATIVE_ROUTINES
    if(0
#if CN_FAST_POLLS
       || fast_polls_enabled
#endif
#if CN_NATIVE_BLOCKS
       || native_blocks_enabled
#endif
#if CN_NATIVE_ROUTINES
       || native_routines_enabled
#endif
    ){
        m68k_modify_timeslice(&cpu,cycles);
        while(cpu.cycles_remaining>0){
            if(frozen_board_fuse_step(&cpu))continue;
            m68k_step(&cpu);
        }
        goto finished;
    }
#endif
    m68k_execute(&cpu,cycles);
#if CN_SLICE_EXEC || CN_FAST_POLLS || CN_NATIVE_BLOCKS || CN_NATIVE_ROUTINES
finished:
#if CN_SLICE_EXEC && (CN_FAST_POLLS || CN_NATIVE_BLOCKS || CN_NATIVE_ROUTINES)
    native_slice_callbacks_trusted=previous_trust;
#endif
    return;
#endif
}
