/* R06 negative diagnostic: runtime/catalogue are unchanged; F22 is absent. */
static const struct { unsigned delay_ms,count; unsigned char commands[4]; } failure_probe_schedule[] = {
PROBE_SCHEDULE
};
#define CN_FAILURE_PROBE_COUNT (sizeof(failure_probe_schedule)/sizeof(failure_probe_schedule[0]))
#define CN_FAILURE_PROBE_MAGIC 0x43464636u
typedef struct {
    unsigned step,tick,before_ms,after_ms,command_count,command_word;
    unsigned before_music,after_music,before_fx,after_fx,underruns,failures,error;
    unsigned graph_reads,graph_sectors,cache_bytes,cache_peak,cache_hits;
    unsigned cache_misses,cache_evictions,cache_loads,cache_failures,payload_bytes,allocator_bytes;
} CnFailureProbeEvent;
_Static_assert(sizeof(CnFailureProbeEvent)==96,"Failure probe row ABI");
volatile struct {
    unsigned magic,count,complete;
    char binding[68];
    CnFailureProbeEvent rows[CN_FAILURE_PROBE_COUNT];
} cn_audio_failure_probe = {.magic=CN_FAILURE_PROBE_MAGIC,.binding="PROBE_BINDING"};
volatile unsigned cn_audio_prime_window[2];
static int cn_failure_probe_init(void)
{
    cn_audio_prime_window[0]=jo_get_ticks();
    int ok=sound_init();
    cn_audio_prime_window[1]=jo_get_ticks();
    return ok;
}
static void cn_failure_probe_step(unsigned tick)
{
    static unsigned previous;
    unsigned i=cn_audio_failure_probe.count,now=jo_get_ticks();
    if (i==CN_FAILURE_PROBE_COUNT || now-previous<failure_probe_schedule[i].delay_ms) {
        sound_consume(0,0,tick);return;
    }
    sound_service();
    volatile CnFailureProbeEvent *r=&cn_audio_failure_probe.rows[i];
    r->step=i;r->tick=tick;r->before_ms=now;
    r->command_count=failure_probe_schedule[i].count;r->command_word=0;
    for (unsigned n=0;n<r->command_count;++n)
        r->command_word|=(unsigned)failure_probe_schedule[i].commands[n]<<(24-8*n);
    r->before_music=cn_sound_stats.active_music;r->before_fx=cn_sound_stats.active_fx;
    sound_consume(failure_probe_schedule[i].commands,failure_probe_schedule[i].count,tick);
    previous=jo_get_ticks();r->after_ms=previous;
    r->after_music=cn_sound_stats.active_music;r->after_fx=cn_sound_stats.active_fx;
    r->underruns=cn_sound_stats.underruns_total;r->failures=cn_sound_stats.load_failures;r->error=cn_sound_stats.error;
    r->graph_reads=cn_disc_stats.reads;r->graph_sectors=cn_disc_io_stats.sectors;
    r->cache_bytes=cn_fx_cache_stats.current_bytes;r->cache_peak=cn_fx_cache_stats.peak_bytes;
    r->cache_hits=cn_fx_cache_stats.hits;r->cache_misses=cn_fx_cache_stats.misses;
    r->cache_evictions=cn_fx_cache_stats.evictions;r->cache_loads=cn_fx_cache_stats.loads;
    r->cache_failures=cn_fx_cache_stats.failures;r->payload_bytes=cn_fx_cache_stats.payload_bytes;
    r->allocator_bytes=cn_fx_cache_stats.allocator_bytes;
    cn_audio_failure_probe.count=i+1;
    if (i+1==CN_FAILURE_PROBE_COUNT)cn_audio_failure_probe.complete=CN_FAILURE_PROBE_MAGIC;
}
