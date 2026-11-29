/* Generated diagnostic only. Each completed board tick gets exactly one audio batch. */
static const struct { unsigned command, delay_ms; } probe_schedule[] = {
PROBE_SCHEDULE
};
#define CN_PROBE_COUNT (sizeof(probe_schedule) / sizeof(probe_schedule[0]))
#define CN_PROBE_MAGIC 0x434e5035u
typedef struct {
    unsigned command, tick, before_ms, after_ms, before_music, after_music;
    unsigned after_fx, underruns, failures, graph_reads, graph_sectors;
} CnProbeEvent;

volatile struct {
    unsigned magic, count, complete;
    char binding[68];
    CnProbeEvent rows[CN_PROBE_COUNT];
} cn_audio_probe = { CN_PROBE_MAGIC, 0, 0, "PROBE_BINDING" };

static void cn_probe_step(unsigned tick)
{
    static unsigned previous;
    unsigned i=cn_audio_probe.count;
    unsigned now=jo_get_ticks();
    if (i==CN_PROBE_COUNT || now-previous<probe_schedule[i].delay_ms) {
        sound_consume(0,0,tick);
        return;
    }
    sound_service();
    volatile CnProbeEvent *r=&cn_audio_probe.rows[i];
    unsigned command=probe_schedule[i].command;
    unsigned char byte=(unsigned char)command;
    r->command=command;
    r->tick=tick;
    r->before_ms=now;
    r->before_music=cn_sound_stats.active_music;
    sound_consume(&byte,command<256 ? 1 : 0,tick);
    previous=jo_get_ticks();
    r->after_ms=previous;
    r->after_music=cn_sound_stats.active_music;
    r->after_fx=cn_sound_stats.active_fx;
    r->underruns=cn_sound_stats.underruns_total;
    r->failures=cn_sound_stats.load_failures;
    r->graph_reads=cn_disc_stats.reads;
    r->graph_sectors=cn_disc_io_stats.sectors;
    cn_audio_probe.count=i+1;
    if (i+1==CN_PROBE_COUNT)
        cn_audio_probe.complete=CN_PROBE_MAGIC;
}
