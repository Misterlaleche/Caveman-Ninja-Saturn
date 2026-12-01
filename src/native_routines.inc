/* Restricted, profiled original-ROM routines. No dynamic opcode decoding.
 * Operand preflight precedes every instruction's first mutation. Only plain
 * ROM, work RAM and sprite RAM are admitted; the interpreter owns exceptions,
 * device accesses, observers, calls and instructions outside this tranche.
 */
static unsigned char native_routines_enabled,native_routines_valid;

static inline int native_memory_ok(u32 address,unsigned size,int writing)
{
    if(size!=1u && size!=2u && size!=4u)return 0;
    if(size>1u && (address&1u))return 0;
    if(!writing && address<=CN_PROGRAM_BYTES-size)return 1;
    if(address-0x184000u<=0x4000u-size)return 1;
    return address-0x1a4000u<=0x800u-size;
}
static inline u32 native_read(u32 address,unsigned size)
{
    if(address<CN_PROGRAM_BYTES){
        if(size==1u)return program[address];
        u32 high=m68k_rom_word(program+address);
        if(size==2u)return high;
        return (high<<16)|m68k_rom_word(program+address+2u);
    }
    const u16 *word=address<0x188000u?
        &board.ram[(address-0x184000u)>>1]:
        &board.sprites[(address-0x1a4000u)>>1];
    if(size==1u)return (address&1u)?(*word&255u):(*word>>8);
    if(size==2u)return *word;
    return ((u32)word[0]<<16)|word[1];
}
static inline void native_write(u32 address,unsigned size,u32 value)
{
    u16 *word=address<0x188000u?
        &board.ram[(address-0x184000u)>>1]:
        &board.sprites[(address-0x1a4000u)>>1];
    if(size==1u){
        if(address&1u)*word=(u16)((*word&0xff00u)|(value&255u));
        else *word=(u16)((*word&255u)|((value&255u)<<8));
    }else if(size==2u)*word=(u16)value;
    else {word[0]=(u16)(value>>16);word[1]=(u16)value;}
}
static inline void native_logic_flags(u32 result,u32 mask,u32 sign)
{
    result&=mask;
    cpu.sr=(u16)((cpu.sr&~15u)|(result?0u:4u)|((result&sign)?8u:0u));
}
static inline void native_arithmetic_flags(u32 source,u32 dest,u32 result,
                                           u32 mask,u32 sign,int sub,int keepx)
{
    source&=mask;dest&=mask;result&=mask;
    unsigned carry=sub?(source>dest):(result<dest);
    unsigned overflow=((sub?(source^dest):~(source^dest))&(result^dest)&sign)!=0;
    unsigned flags=(carry?1u:0u)|(overflow?2u:0u)|
        (result?0u:4u)|((result&sign)?8u:0u);
    cpu.sr=(u16)((cpu.sr&~(keepx?15u:31u))|flags|(!keepx&&carry?16u:0u));
}

#include "native_routines_generated.inc"

static void prepare_native_routines(void)
{
    native_routines_valid=1;
    for(unsigned i=0;i<sizeof(native_routine_signatures)/sizeof(*native_routine_signatures);i++){
        if(memcmp(program+native_routine_signatures[i].pc,
                  native_routine_bytes+native_routine_signatures[i].offset,
                  native_routine_signatures[i].bytes)){
            native_routines_valid=0;break;
        }
    }
}
static CN_FUSION_NOINLINE int fuse_native_routines(void)
{
    if(!native_routines_enabled || !native_routines_valid || !execution_is_unobserved() ||
       cpu.int_ack!=interrupt_ack || cpu.reset_cb || cpu.tas_cb || cpu.illg_cb ||
       cpu.operand_program_space || cpu.fault_bus_word_valid)return 0;
    return native_routines_run();
}
