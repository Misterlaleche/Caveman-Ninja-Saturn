#ifndef CNINJA_SOUND_H
#define CNINJA_SOUND_H
#include <stdint.h>

/* One ordered command batch per completed board_step().  This backend plays
 * original-driver renders at their recorded tempo; it does not claim to run
 * the HuC6280 in lockstep with the slower 68000 game interpreter. */
typedef struct {
    uint32_t magic, version, ready, error;
    uint32_t batches, commands, effects, music_starts;
    uint32_t controls, unknown, unsupported_controls, duplicate_batches;
    uint32_t load_failures, resident_bytes, active_music, active_fx;
    uint32_t underruns, underruns_total, last_command, last_control;
    uint32_t last_tick, last_unsupported, command_hash, enabled;
    /* Last raw values derived from >=80 controls in the original driver.
       These are not live HuC6280 RAM: the original sequencer can later change
       them. Rendered assets cannot implement these control changes. */
    uint32_t control_27, control_28, control_29, control_2a, control_2b;
    uint32_t recent_count, recent[32], command_counts[256];
} CnSoundStats;
extern volatile CnSoundStats cn_sound_stats;

/* Separate fixed ABI: 20 big-endian uint32_t words on Saturn, 80 bytes.
 * The bounded reservation includes an in-flight PCM load until success or
 * rollback. Peak counters therefore conservatively include attempted loads.
 * payload_bytes is rounded to 32 per buffer; allocator_bytes is 8 per buffer.
 * Jo may retain up to 8 more unsplittable bytes per block. The policy also
 * bounds current_bytes+allocator_bytes by capacity, without claiming exact
 * heap occupancy. Peak part counters need not occur at the same instant.
 * read_bytes counts complete successful FX reads, never music or short reads.
 * Static catalogue/jo_sound/LRU metadata is not part of the allocation cap. */
typedef struct {
    uint32_t magic, version, capacity_bytes, current_bytes;
    uint32_t peak_bytes, payload_bytes, peak_payload_bytes, allocator_bytes;
    uint32_t peak_allocator_bytes, cached_assets, peak_cached_assets, hits;
    uint32_t misses, evictions, loads, failures;
    uint32_t read_bytes, max_asset_bytes, music_ring_primed, prime_failures;
} CnFxCacheStats;
extern volatile CnFxCacheStats cn_fx_cache_stats;

/* Validates metadata and silently reserves the music ring before any PCM FX.
 * Effect files are loaded lazily into a bounded main-RAM cache.
 * With CN_AUDIO=0 this is a successful, disabled backend. */
int sound_init(void);
void sound_consume(const unsigned char *commands, unsigned count, unsigned tick);
/* Main-thread only. No file reads, allocation, or decoding occurs here.
 * Jo Engine installs and services its own music VBlank and CD callbacks. */
void sound_service(void);
const volatile CnSoundStats *sound_get_stats(void);

#ifdef CN_SOUND_TEST
typedef struct {
    int (*load)(unsigned index, unsigned command, const char *filename,
                unsigned rate, unsigned bits, unsigned frames, unsigned bytes);
    void (*play_fx)(unsigned index, unsigned channel);
    int (*channel_playing)(unsigned channel);
    void (*stop_channel)(unsigned channel);
    int (*play_music)(const char *filename, int loop);
    void (*stop_music)(void);
    unsigned (*music_underruns)(void);
    int (*music_playing)(void);
    void (*unload)(unsigned index);
    void (*set_music_volume)(unsigned volume);
} CnSoundTestBackend;
void sound_test_backend(const CnSoundTestBackend *backend);
#endif
#endif
