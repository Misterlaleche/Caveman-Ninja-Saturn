/* Diagnostic generated main only. At the original ordinary loader, select
 * scene 0x10 and read its round word from the immutable original ROM.
 * These are the only two writes to emulated memory in this hook. */
volatile uint32_t cn_stage10_probe[4]; /* PC, instruction tick, round, writes */
volatile uint32_t cn_stage10_before_native[7]; /* Instrumentation, not guest RAM. */

static void cn_stage10_choose(M68kCpu *context,u32 pc)
{
    if(pc!=0x16b0u)return;
    uint16_t round=context->read16_cb(context,0x33c4eu+0x10u/2u);
    cn_stage10_probe[0]=pc;cn_stage10_probe[1]=board.ticks;cn_stage10_probe[2]=round;
    for(unsigned i=0;i<CN_NATIVE_BLOCK_COUNT&&i<7u;i++)
        cn_stage10_before_native[i]=board_native_iterations[i];
    context->write16_cb(context,0x1bc000u,0x10u);++cn_stage10_probe[3];
    context->write16_cb(context,0x1bc006u,round);++cn_stage10_probe[3];
    context->instr_hook_cb=0;
}

static void cn_stage10_arm(void)
{
    /* The unchanged play-v1 input schedule reaches 0x16b0 in tick 505.
     * Arming at tick 500 leaves initial loading unobserved. */
    if(board.ticks==500u)cpu.instr_hook_cb=cn_stage10_choose;
}
