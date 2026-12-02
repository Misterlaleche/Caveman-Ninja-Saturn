/* Application-only diagnostic. The interrupt handler follows the Jo Engine
 * 2026.3 profile.c ABI; the original BSD license is in SDK-PROFILE-LICENSE.txt.
 * The SDK source and its fixed 16-byte sampler are not modified or called. */
#include <internal/core.h>
#ifdef JO_COMPILE_WITH_DUAL_CPU_SUPPORT
#error "The private diagnostic is for the master-only validated build"
#endif
enum { CN_COARSE_BINS=2048, CN_COARSE_BIN_BYTES=256, CN_COARSE_STAT_WORDS=24 };
enum {
    CR_MAGIC,CR_VERSION,CR_FIRST,CR_LAST,CR_PHASE,CR_GUARD,CR_RESTORE,
    CR_ADDRESS,CR_BYTES,CR_BIN_BYTES,CR_BINS,CR_START_COST,CR_STOP_COST,
    CR_VBR,CR_OLD_VECTOR,CR_OLD_TIER,CR_OLD_VCRC,CR_OLD_IPRB,CR_OLD_TOCR,
    CR_OLD_OCRA,CR_OLD_TCR,CR_ACTIVE_TIER,CR_FINAL_VECTOR,CR_FINAL_TIER,
    CR_FINAL_VCRC,CR_FINAL_IPRB,CR_FINAL_TOCR,CR_FINAL_OCRA,CR_FINAL_TCR,
    CR_BEGIN_STATS,CR_END_STATS=CR_BEGIN_STATS+CN_COARSE_STAT_WORDS,
    CN_COARSE_RECORD_WORDS=CR_END_STATS+CN_COARSE_STAT_WORDS
};
typedef struct {
    uint32_t head[4];
    uint16_t histogram[CN_COARSE_BINS];
    uint32_t tail[4];
} CnCoarseBuffer;
volatile unsigned cn_coarse_mode=@MODE@u;
CnCoarseBuffer cn_coarse_buffer __attribute__((used,externally_visible,aligned(16)));
volatile uint32_t cn_coarse_record[CN_COARSE_RECORD_WORDS]
    __attribute__((used,externally_visible));
uint16_t *cn_coarse_histogram __attribute__((used,externally_visible));
volatile uint32_t cn_coarse_overflow __attribute__((used,externally_visible));
_Static_assert(sizeof(cn_coarse_buffer)+sizeof(cn_coarse_record)+sizeof(cn_coarse_histogram)+sizeof(cn_coarse_overflow)<=5u*1024u,
               "Application profiler BSS exceeds its5KiB cap");

/* Hardware has pushed PC/SR. Only R0..R2 and the T bit are used; RTE restores
 * the interrupted SR. The histogram index is unsigned, so PCs below code
 * also clamp to the final outside-range bin. No C call occurs in the IRQ. */
__asm__(
"    .text\n"
"    .align 2\n"
"    .global _cn_coarse_handler\n"
"    .type _cn_coarse_handler,@function\n"
"_cn_coarse_handler:\n"
"    mov.l r0,@-r15\n"
"    mov.l r1,@-r15\n"
"    mov.l r2,@-r15\n"
"    mov.l @(12,r15),r0\n"
"    mov.l 1f,r1\n"
"    sub r1,r0\n"
"    shlr8 r0\n"
"    mov.l 2f,r1\n"
"    cmp/hi r1,r0\n"
"    bf 0f\n"
"    mov r1,r0\n"
"0:  shll r0\n"
"    mov.l 3f,r1\n"
"    mov.l @r1,r1\n"
"    add r1,r0\n"
"    mov.w @r0,r2\n"
"    extu.w r2,r2\n"
"    mov #-1,r1\n"
"    extu.w r1,r1\n"
"    cmp/eq r1,r2\n"
"    bt 5f\n"
"    add #1,r2\n"
"    mov.w r2,@r0\n"
"    bra 6f\n"
"    nop\n"
"5:  mov.l 7f,r1\n"
"    mov #1,r0\n"
"    mov.l r0,@r1\n"
"6:  mov.l 4f,r1\n"
"    mov.b @(2,r1),r0\n"
"    extu.b r0,r2\n"
"    shll8 r2\n"
"    mov.b @(3,r1),r0\n"
"    extu.b r0,r0\n"
"    or r0,r2\n"
"    mov.l 8f,r0\n"
"    add r0,r2\n"
"    swap.b r2,r0\n"
"    mov.b r0,@(4,r1)\n"
"    mov r2,r0\n"
"    mov.b r0,@(5,r1)\n"
"    mov.b @(1,r1),r0\n"
"    and #0xF7,r0\n"
"    mov.b r0,@(1,r1)\n"
"    mov.l @r15+,r2\n"
"    mov.l @r15+,r1\n"
"    mov.l @r15+,r0\n"
"    rte\n"
"    nop\n"
"    .align 2\n"
"1:  .long 0x06004000\n"
"2:  .long 2047\n"
"3:  .long _cn_coarse_histogram\n"
"4:  .long 0xFFFFFE10\n"
"7:  .long _cn_coarse_overflow\n"
"8:  .long 512\n"
"    .size _cn_coarse_handler,.-_cn_coarse_handler\n"
);
extern void cn_coarse_handler(void);

static unsigned cn_coarse_vbr(void)
{
    unsigned value;
    __asm__ volatile("stc vbr,%0":"=r"(value));
    return value;
}
static void cn_coarse_stats(volatile uint32_t *out)
{
    out[0]=board.ticks;out[1]=cn_sound_stats.enabled;out[2]=cn_sound_stats.ready;
    out[3]=cn_sound_stats.error;out[4]=cn_sound_stats.commands;out[5]=cn_sound_stats.effects;
    out[6]=cn_sound_stats.music_starts;out[7]=cn_sound_stats.load_failures;
    out[8]=cn_sound_stats.underruns_total;out[9]=cn_sound_stats.unknown;
    out[10]=cn_fx_cache_stats.hits;out[11]=cn_fx_cache_stats.misses;
    out[12]=cn_fx_cache_stats.evictions;out[13]=cn_fx_cache_stats.loads;
    out[14]=cn_fx_cache_stats.failures;out[15]=cn_fx_cache_stats.prime_failures;
    out[16]=cn_fx_cache_stats.current_bytes;out[17]=cn_fx_cache_stats.peak_bytes;
    out[18]=cn_fx_cache_stats.max_asset_bytes;out[19]=cn_fx_cache_stats.read_bytes;
    out[20]=cn_fx_cache_stats.capacity_bytes;
    out[21]=(unsigned)jo_memory_usage_percent();out[22]=(unsigned)jo_memory_fragmentation();
    out[23]=cn_audio_timing[1];
}
static unsigned cn_coarse_guards(void)
{
    unsigned errors=0;
    for(unsigned i=0;i<4;i++){
        errors+=cn_coarse_buffer.head[i]!=0x434e4830u;
        errors+=cn_coarse_buffer.tail[i]!=0x434e4831u;
    }
    return errors;
}
static void cn_coarse_after_capture(void)
{
    if(board.ticks!=600u || cn_coarse_record[CR_PHASE])return;
    unsigned before=jo_get_ticks(),address=(unsigned)cn_coarse_buffer.histogram;
    cn_coarse_record[CR_MAGIC]=0x434e4832u;cn_coarse_record[CR_VERSION]=1;
    cn_coarse_record[CR_FIRST]=600u;cn_coarse_record[CR_LAST]=1200u;
    cn_coarse_record[CR_ADDRESS]=address;cn_coarse_record[CR_BYTES]=sizeof(cn_coarse_buffer.histogram);
    cn_coarse_record[CR_BIN_BYTES]=CN_COARSE_BIN_BYTES;cn_coarse_record[CR_BINS]=CN_COARSE_BINS;
    if(address<0x06004010u || address>0x060fbbf0u-sizeof(cn_coarse_buffer.histogram)){
        cn_coarse_record[CR_GUARD]=0xffffffffu;cn_coarse_record[CR_PHASE]=3;return;
    }
    for(unsigned i=0;i<4;i++){
        cn_coarse_buffer.head[i]=0x434e4830u;cn_coarse_buffer.tail[i]=0x434e4831u;
    }
    jo_memset(cn_coarse_buffer.histogram,0,sizeof(cn_coarse_buffer.histogram));
    cn_coarse_histogram=cn_coarse_buffer.histogram;
    cn_coarse_overflow=0;
    cn_coarse_stats(cn_coarse_record+CR_BEGIN_STATS);
    unsigned sr=__jo_core_disable_interrupts(),vbr=cn_coarse_vbr();
    unsigned tier=JO_SH2_FRT_TIER;
    /* Reject another active OCA/OCB/overflow owner. Input capture is unused
     * in the required master-only configuration, as in the public sampler. */
    if(vbr<0x06000000u || vbr>0x06003e64u || (tier&0x0eu)){
        cn_coarse_record[CR_RESTORE]=0xffffffffu;cn_coarse_record[CR_PHASE]=3;
        __jo_core_restore_interrupts(sr);return;
    }
    cn_coarse_record[CR_VBR]=vbr;
    cn_coarse_record[CR_OLD_VECTOR]=*(volatile unsigned *)(vbr+0x66u*4u);
    cn_coarse_record[CR_OLD_TIER]=tier;
    cn_coarse_record[CR_OLD_VCRC]=JO_SH2_VCRC;cn_coarse_record[CR_OLD_IPRB]=JO_SH2_IPRB;
    cn_coarse_record[CR_OLD_TOCR]=JO_SH2_FRT_TOCR;
    cn_coarse_record[CR_OLD_TCR]=jo_time_peek_byte(RegisterTCR);
    JO_SH2_FRT_TIER=JO_SH2_FRT_TIER_NO_INTERRUPT;
    JO_SH2_FRT_TOCR=JO_SH2_FRT_TOCR_OCRA;
    cn_coarse_record[CR_OLD_OCRA]=((unsigned)JO_SH2_FRT_OCRAH<<8)|JO_SH2_FRT_OCRAL;
    JO_SH2_VCRC=(JO_SH2_VCRC&0xff00u)|0x66u;
    JO_SH2_IPRB=(JO_SH2_IPRB&0xf0ffu)|0x0f00u;
    __jo_core_set_interrupt_handler(0x66u,cn_coarse_handler);
    unsigned frc=(unsigned)jo_time_get_frc()+512u;
    JO_SH2_FRT_OCRAH=(unsigned char)(frc>>8);JO_SH2_FRT_OCRAL=(unsigned char)frc;
    JO_SH2_FRT_FTCSR=JO_SH2_FRT_FTCSR&~JO_SH2_FRT_FTCSR_OCFA;
    tier=JO_SH2_FRT_TIER_NO_INTERRUPT|(cn_coarse_mode==1u?JO_SH2_FRT_TIER_OCIAE:0u);
    JO_SH2_FRT_TIER=(unsigned char)tier;cn_coarse_record[CR_ACTIVE_TIER]=tier;
    __jo_core_restore_interrupts(sr);
    cn_coarse_record[CR_START_COST]=jo_get_ticks()-before;
    cn_coarse_record[CR_PHASE]=1;
}
static void cn_coarse_before_capture(void)
{
    if(board.ticks!=1200u || cn_coarse_record[CR_PHASE]!=1)return;
    unsigned before=jo_get_ticks(),sr=__jo_core_disable_interrupts();
    JO_SH2_FRT_TIER=JO_SH2_FRT_TIER_NO_INTERRUPT;
    JO_SH2_FRT_FTCSR=JO_SH2_FRT_FTCSR&~JO_SH2_FRT_FTCSR_OCFA;
    JO_SH2_FRT_TOCR=JO_SH2_FRT_TOCR_OCRA;
    unsigned ocra=cn_coarse_record[CR_OLD_OCRA];
    JO_SH2_FRT_OCRAH=(unsigned char)(ocra>>8);JO_SH2_FRT_OCRAL=(unsigned char)ocra;
    cn_coarse_record[CR_FINAL_OCRA]=((unsigned)JO_SH2_FRT_OCRAH<<8)|JO_SH2_FRT_OCRAL;
    JO_SH2_FRT_TOCR=(unsigned char)cn_coarse_record[CR_OLD_TOCR];
    __jo_core_set_interrupt_handler(0x66u,(jo_interrupt_handler)cn_coarse_record[CR_OLD_VECTOR]);
    JO_SH2_VCRC=(unsigned short)cn_coarse_record[CR_OLD_VCRC];
    JO_SH2_IPRB=(unsigned short)cn_coarse_record[CR_OLD_IPRB];
    JO_SH2_FRT_TIER=(unsigned char)cn_coarse_record[CR_OLD_TIER];
    cn_coarse_record[CR_FINAL_VECTOR]=*(volatile unsigned *)(cn_coarse_vbr()+0x66u*4u);
    cn_coarse_record[CR_FINAL_TIER]=JO_SH2_FRT_TIER;cn_coarse_record[CR_FINAL_VCRC]=JO_SH2_VCRC;
    cn_coarse_record[CR_FINAL_IPRB]=JO_SH2_IPRB;cn_coarse_record[CR_FINAL_TOCR]=JO_SH2_FRT_TOCR;
    cn_coarse_record[CR_FINAL_TCR]=jo_time_peek_byte(RegisterTCR);
    unsigned errors=0;
    for(unsigned i=0;i<7;i++)errors+=cn_coarse_record[CR_OLD_VECTOR+i]!=cn_coarse_record[CR_FINAL_VECTOR+i];
    errors+=cn_coarse_vbr()!=cn_coarse_record[CR_VBR];
    cn_coarse_record[CR_RESTORE]=errors;
    __jo_core_restore_interrupts(sr);
    cn_coarse_record[CR_GUARD]=cn_coarse_guards();
    cn_coarse_stats(cn_coarse_record+CR_END_STATS);
    cn_coarse_record[CR_STOP_COST]=jo_get_ticks()-before;
    cn_coarse_record[CR_PHASE]=2;
}
