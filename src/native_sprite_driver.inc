/* World-v4 active-sprite wrapper: the actual guest stack remains authoritative.
 * One invocation replaces one original MOVEM/JSR/RTS, never its callee body.
 * A slice may end after any instruction, with the original negative debt. */
static unsigned char native_sprite_driver_valid;

static void prepare_native_sprite_driver(void)
{
    static const struct {u32 pc;unsigned char length,bytes[4];} signatures[]={
        {0x3172,4,{0x48,0xe7,0x08,0x10}},
        {0x3176,4,{0x4e,0xba,0xff,0xa0}},
        {0x317a,4,{0x4e,0xba,0x01,0xd4}},
        {0x3180,4,{0x4e,0xba,0x00,0x84}},
        {0x3186,4,{0x4e,0xba,0x00,0xe2}},
        {0x318c,4,{0x4c,0xdf,0x08,0x10}},
        {0x313c,2,{0x4e,0x75}},
        {0x3268,2,{0x4e,0x75}},
        {0x32ee,2,{0x4e,0x75}},
        {0x3380,2,{0x4e,0x75}},
    };
    native_sprite_driver_valid=1;
    for(unsigned i=0;i<sizeof(signatures)/sizeof(*signatures);i++){
        if(memcmp(program+signatures[i].pc,signatures[i].bytes,signatures[i].length)){
            native_sprite_driver_valid=0;break;
        }
    }
}

static inline int native_sprite_stack_ok(u32 address,unsigned bytes)
{
    return !(address&1u) && address-0x184000u<=0x4000u-bytes;
}

static CN_FUSION_NOINLINE int fuse_native_sprite_driver(void)
{
    u32 pc=cpu.pc,target=0,expected_return=0;
    unsigned operation;
    switch(pc){
    case 0x3172:operation=0;break;
    case 0x318c:operation=1;break;
    case 0x3176:operation=2;target=0x3118;break;
    case 0x317a:operation=2;target=0x3350;break;
    case 0x3180:operation=2;target=0x3206;break;
    case 0x3186:operation=2;target=0x326a;break;
    case 0x313c:operation=3;expected_return=0x317a;break;
    case 0x3268:operation=3;expected_return=0x3184;break;
    case 0x32ee:operation=3;expected_return=0x318a;break;
    case 0x3380:operation=3;expected_return=0x317e;break;
    default:return 0;
    }
    if(!native_sprite_driver_valid || !native_kernel_allowed() || cpu.cycles_remaining<=0)return 0;
    u32 sp=cpu.a_regs[7].l,next,fault=cpu.fault_pc;
    unsigned ir,valid=1,cost;
    if(operation==0){
        if(!native_sprite_stack_ok(sp-8u,8u))return 0;
        u16 *word=&board.ram[(sp-8u-0x184000u)>>1];
        u32 a3=cpu.a_regs[3].l,d4=cpu.d_regs[4].l;
        /* Predecrement MOVEM writes A3 then D4, each low word first. */
        word[3]=(u16)a3;word[2]=(u16)(a3>>16);
        word[1]=(u16)d4;word[0]=(u16)(d4>>16);
        cpu.a_regs[7].l=sp-8u;
        next=0x3176;ir=0x48e7;fault=0x3178;cost=24;
    }else if(operation==1){
        if(!native_sprite_stack_ok(sp,8u))return 0;
        /* Read RAM, not cached host copies: a callee may alias these words. */
        cpu.d_regs[4].l=native_read(sp,4u);
        cpu.a_regs[3].l=native_read(sp+4u,4u);
        cpu.a_regs[7].l=sp+8u;
        next=0x3190;ir=0x4cdf;fault=0x3192;cost=28;
    }else if(operation==2){
        if(!native_sprite_stack_ok(sp-4u,4u))return 0;
        /* Each fixed target is even original ROM; the checked JSR bytes
         * bind its displacement. The existing callee code executes next. */
        cpu.a_regs[7].l=sp-4u;
        native_write(sp-4u,4u,pc+4u);
        next=target;ir=0x4eba;fault=pc+2u;cost=18;
    }else{
        if(!native_sprite_stack_ok(sp,4u))return 0;
        target=native_read(sp,4u);
        /* A corrupted/aliased or different caller's return stays interpreted,
         * including odd-target faults. No state was mutated by preflight. */
        if(target!=expected_return)return 0;
        cpu.a_regs[7].l=sp+4u;
        next=target;ir=0x4e75;valid=0;cost=16;
    }
    native_kernel_finish(next,pc,(u16)ir,fault,(int)valid,cpu.cycles_remaining-(int)cost);
    ++board_native_sprite_driver_instructions;
    return 1;
}
