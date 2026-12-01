#include "sound.h"
#ifndef CN_AUDIO
#define CN_AUDIO 0
#endif

enum { SOUND_FX=1, SOUND_MUSIC=2, SOUND_FX_CHANNELS=4 };
enum { SOUND_FX_CACHE_CAPACITY=131072, SOUND_ALLOCATOR_HEADER=8, SOUND_ALLOCATOR_SLACK=8 };
typedef struct {
    unsigned char command, kind;
    unsigned short mask;
    unsigned char loop, bits;
    unsigned short rate;
    unsigned frames, bytes;
    const char *filename;
    unsigned short block_align;
    unsigned char channels;
} CnSoundAsset;
#include "../data/audio/catalog.inc"
_Static_assert(SOUND_RESIDENT_BYTES==0, "The copied-PCM backend has no resident FX");
_Static_assert(SOUND_COPIED_BOUND_BYTES<=SOUND_COPIED_POOL_BYTES, "Unsafe fragmented SCSP catalogue");
_Static_assert(sizeof(CnFxCacheStats)==80, "Fixed cache telemetry ABI");

volatile CnSoundStats cn_sound_stats = {.magic=0x434e4153u, .version=1};
volatile uint32_t cn_sound_boot_latch_overwrites;
volatile CnFxCacheStats cn_fx_cache_stats = {
    .magic=0x43465843u, .version=1, .capacity_bytes=SOUND_FX_CACHE_CAPACITY
};
static unsigned voice_mask[SOUND_FX_CHANNELS];
static unsigned have_tick;
static unsigned reported_underruns;
/* Oldest to newest; a record and its jo_sound retain their command identity. */
static unsigned cache_order[SOUND_ASSET_COUNT], cache_count;
static void cache_evict(void);

#ifdef CN_SOUND_TEST
static const CnSoundTestBackend *test_backend;
void sound_test_backend(const CnSoundTestBackend *backend) { test_backend=backend; }
#define backend_load(i,a) test_backend->load(i,(a)->command,(a)->filename,(a)->rate,(a)->bits,(a)->frames,(a)->bytes)
#define backend_play_fx(i,c) test_backend->play_fx(i,c)
#define backend_channel_playing(c) test_backend->channel_playing(c)
#define backend_stop_channel(c) test_backend->stop_channel(c)
#define backend_play_music(a) test_backend->play_music((a)->filename,(a)->loop)
#define backend_stop_music() test_backend->stop_music()
#define backend_music_underruns() test_backend->music_underruns()
#define backend_music_playing() test_backend->music_playing()
#define backend_unload(i) test_backend->unload(i)
#define backend_set_music_volume(v) test_backend->set_music_volume(v)
#define backend_set_music_fm_level(v) test_backend->set_music_fm_level(v)
#define SOUND_ENABLED 1
#elif defined(CN_SATURN) && CN_AUDIO
#include <jo/jo.h>
#ifdef JO_COMPILE_WITH_AUDIO_DRIVER_SUPPORT
#error "R13 layer stores require the validated direct SCSP Jo backend"
#endif
enum { SOUND_MUSIC_FM_SLOT=18, SOUND_MUSIC_PERCUSSION_SLOT=19 };
static unsigned music_mix_volume=127, music_fm_level;
static void backend_apply_music_mix(void)
{
    if(!jo_audio_is_music_playing())return;
    /* Jo always starts muted. Both source layers belong in the same mono
       speaker mix; the second channel is percussion, not a stereo pan. */
    unsigned mixer=music_mix_volume?0xe000u:0;
    JO_SCSP_SLOT(SOUND_MUSIC_FM_SLOT,JO_SCSP_SLOT_MIXER)=(unsigned short)mixer;
    JO_SCSP_SLOT(SOUND_MUSIC_PERCUSSION_SLOT,JO_SCSP_SLOT_MIXER)=(unsigned short)mixer;
    unsigned common=2u*(127u-music_mix_volume);
    unsigned fm=common+2u*music_fm_level;
    JO_SCSP_SLOT(SOUND_MUSIC_FM_SLOT,JO_SCSP_SLOT_TOTAL_LEVEL)=(unsigned short)(fm>255u?255u:fm);
    JO_SCSP_SLOT(SOUND_MUSIC_PERCUSSION_SLOT,JO_SCSP_SLOT_TOTAL_LEVEL)=(unsigned short)common;
}
static jo_sound cached_sounds[SOUND_ASSET_COUNT];
static int backend_load(unsigned index,const CnSoundAsset *asset)
{
    jo_file file;
    jo_sound *sound=&cached_sounds[index];
    if (!jo_fs_open(&file,asset->filename)) return 0;
    if (file.size<0 || (unsigned)file.size!=asset->bytes) {
        jo_fs_close(&file); return 0;
    }
    unsigned aligned=(asset->bytes+31u)&~31u;
    sound->data=jo_malloc_with_behaviour(aligned,JO_MALLOC_TRY_REUSE_BLOCK);
    /* The shared heap also contains the music buffer and this file's read
       buffer. Requested-byte headroom does not imply a contiguous PCM block.
       Only an allocation failure may discard more cached WRAM and retry. */
    while (!sound->data && cache_count) {
        cache_evict();
        sound->data=jo_malloc_with_behaviour(aligned,JO_MALLOC_TRY_REUSE_BLOCK);
    }
    if (!sound->data) { jo_fs_close(&file); return 0; }
    jo_memset(sound->data,0,aligned);
    int ok=jo_fs_read_next_bytes(&file,sound->data,asset->bytes)==(int)asset->bytes;
    jo_fs_close(&file);
    if (!ok) { jo_audio_free_pcm(sound); return 0; }
    sound->data_length=asset->bytes;
    sound->mode=asset->bits==8 ? JoSoundMono8Bit : JoSoundMono16Bit;
    sound->sample_rate=(unsigned short)asset->rate;
    sound->volume=JO_MAX_AUDIO_VOLUME;
    sound->pan=0;
    sound->current_playing_channel=JO_SOUND_MAX_CHANNEL;
    sound->resident=0;
    sound->reverb=0;
    return 1;
}
static void backend_play_fx(unsigned index,unsigned channel)
{ jo_audio_play_sound_on_channel(&cached_sounds[index],(unsigned char)channel); }
static void backend_unload(unsigned index)
{ jo_audio_free_pcm(&cached_sounds[index]); }
static int backend_channel_playing(unsigned channel)
{ return jo_audio_is_channel_playing((unsigned char)channel); }
static void backend_stop_channel(unsigned channel)
{ jo_audio_stop_channel((unsigned char)channel); }
static unsigned music_le16(const unsigned char *p)
{ return (unsigned)p[0] | ((unsigned)p[1]<<8); }
static unsigned music_le32(const unsigned char *p)
{ return music_le16(p) | (music_le16(p+2)<<16); }
static int backend_play_music(const CnSoundAsset *asset)
{
    /* Free the old music reader before opening a preflight handle: GRAPH.BIN
       and one temporary/music handle are the two configured FS slots. A bad
       replacement also must not leave the old cue playing with a zero status. */
    jo_audio_stop_music();
    jo_file file;
    if(!jo_fs_open(&file,asset->filename)) return 0;
    unsigned char header[60];
    int ok=file.size>=60 && (unsigned)file.size==asset->bytes &&
           jo_fs_read_next_bytes(&file,(char *)header,sizeof(header))==(int)sizeof(header);
    jo_fs_close(&file);
    if(!ok) return 0;
    /* Jo reads whole IMA blocks and ignores the fact chunk. Validate both
       the original frame count and the maximum audible endpoint padding. */
    unsigned align=asset->block_align;
    if(asset->bits!=4 || asset->channels!=2 || asset->rate!=22050 || !asset->frames ||
       align<16 || align>4096 || align%8 || asset->bytes<=60)
        return 0;
    unsigned samples_per_block=align-7;
    unsigned data_bytes=asset->bytes-60;
    unsigned blocks=(asset->frames-1)/samples_per_block+1;
    if(data_bytes%align || data_bytes/align!=blocks ||
       (samples_per_block-asset->frames%samples_per_block)%samples_per_block>2 ||
       music_le32(header)!=0x46464952u || music_le32(header+4)!=asset->bytes-8 ||
       music_le32(header+8)!=0x45564157u || music_le32(header+12)!=0x20746d66u ||
       music_le32(header+16)!=20 || music_le16(header+20)!=0x11 || music_le16(header+22)!=2 ||
       music_le32(header+24)!=asset->rate || music_le32(header+28)!=asset->rate*align/samples_per_block ||
       music_le16(header+32)!=align || music_le16(header+34)!=4 || music_le16(header+36)!=2 ||
       music_le16(header+38)!=samples_per_block || music_le32(header+40)!=0x74636166u ||
       music_le32(header+44)!=4 || music_le32(header+48)!=asset->frames ||
       music_le32(header+52)!=0x61746164u || music_le32(header+56)!=data_bytes)
        return 0;
    /* Key-on occurs inside Jo before return. Keep its internal volume muted
       for every start, then configure the separate levels and centered pan.
       Ring/file loops do not rewrite these registers in the pinned SDK. */
    jo_audio_set_music_volume(0);
    int playing=jo_audio_play_music(asset->filename,asset->loop!=0);
    if(playing)backend_apply_music_mix();
    return playing;
}
static void backend_stop_music(void) { jo_audio_stop_music(); }
static unsigned backend_music_underruns(void) { return jo_audio_get_music_underruns(); }
static int backend_music_playing(void) { return jo_audio_is_music_playing(); }
static void backend_set_music_volume(unsigned volume)
{
    music_mix_volume=volume>127u?127u:volume;
    jo_audio_set_music_volume(0);
    backend_apply_music_mix();
}
static void backend_set_music_fm_level(unsigned attenuation)
{
    music_fm_level=attenuation;
    /* A delivered9d changes only this register: no restart, pan adjustment,
       percussion write, PCM upload or disc operation. */
    if(jo_audio_is_music_playing() && music_mix_volume) {
        unsigned level=2u*(127u-music_mix_volume+music_fm_level);
        JO_SCSP_SLOT(SOUND_MUSIC_FM_SLOT,JO_SCSP_SLOT_TOTAL_LEVEL)=(unsigned short)(level>255u?255u:level);
    }
}
#define SOUND_ENABLED 1
#else
static int backend_load(unsigned index,const CnSoundAsset *asset) { (void)index;(void)asset;return 1; }
static void backend_play_fx(unsigned index,unsigned channel) { (void)index;(void)channel; }
static int backend_channel_playing(unsigned channel) { (void)channel;return 0; }
static void backend_stop_channel(unsigned channel) { (void)channel; }
static int backend_play_music(const CnSoundAsset *asset) { (void)asset;return 1; }
static void backend_stop_music(void) {}
static unsigned backend_music_underruns(void) { return 0; }
static int backend_music_playing(void) { return 0; }
static void backend_unload(unsigned index) { (void)index; }
static void backend_set_music_volume(unsigned volume) { (void)volume; }
static void backend_set_music_fm_level(unsigned attenuation) { (void)attenuation; }
#define SOUND_ENABLED 0
#endif

static void clear_effects(void)
{
    for (unsigned channel=0;channel<SOUND_FX_CHANNELS;++channel) {
        if (voice_mask[channel]) backend_stop_channel(channel);
        voice_mask[channel]=0;
    }
    cn_sound_stats.active_fx=0;
}

static void collect_underruns(void)
{
    unsigned now=backend_music_underruns();
    if (now>=reported_underruns) cn_sound_stats.underruns_total+=now-reported_underruns;
    cn_sound_stats.underruns=now;
    reported_underruns=now;
}

static void stop_music(void)
{
    collect_underruns();
    backend_stop_music();
    cn_sound_stats.active_music=0;
}

static unsigned cache_payload(unsigned index)
{ return (sound_assets[index].bytes+31u)&~31u; }

static void cache_release_accounting(unsigned index)
{
    unsigned payload=cache_payload(index);
    cn_fx_cache_stats.payload_bytes-=payload;
    cn_fx_cache_stats.allocator_bytes-=SOUND_ALLOCATOR_HEADER;
    cn_fx_cache_stats.current_bytes-=payload+SOUND_ALLOCATOR_HEADER;
    --cn_fx_cache_stats.cached_assets;
}

static void cache_evict(void)
{
    unsigned index=cache_order[0];
    /* Jo forgets the address-keyed cache before freeing WRAM. Its already
       copied SCSP PCM and the stable jo_sound record may still be playing. */
    backend_unload(index);
    cache_release_accounting(index);
    for (unsigned i=1;i<cache_count;++i) cache_order[i-1]=cache_order[i];
    --cache_count;
    ++cn_fx_cache_stats.evictions;
}

static void cache_reserve_accounting(unsigned index)
{
    unsigned payload=cache_payload(index);
    cn_fx_cache_stats.payload_bytes+=payload;
    cn_fx_cache_stats.allocator_bytes+=SOUND_ALLOCATOR_HEADER;
    cn_fx_cache_stats.current_bytes+=payload+SOUND_ALLOCATOR_HEADER;
    ++cn_fx_cache_stats.cached_assets;
    if (cn_fx_cache_stats.current_bytes>cn_fx_cache_stats.peak_bytes)
        cn_fx_cache_stats.peak_bytes=cn_fx_cache_stats.current_bytes;
    if (cn_fx_cache_stats.payload_bytes>cn_fx_cache_stats.peak_payload_bytes)
        cn_fx_cache_stats.peak_payload_bytes=cn_fx_cache_stats.payload_bytes;
    if (cn_fx_cache_stats.allocator_bytes>cn_fx_cache_stats.peak_allocator_bytes)
        cn_fx_cache_stats.peak_allocator_bytes=cn_fx_cache_stats.allocator_bytes;
    if (cn_fx_cache_stats.cached_assets>cn_fx_cache_stats.peak_cached_assets)
        cn_fx_cache_stats.peak_cached_assets=cn_fx_cache_stats.cached_assets;
}

static int cache_ensure(unsigned index)
{
    for (unsigned i=0;i<cache_count;++i) {
        if (cache_order[i]!=index) continue;
        for (unsigned j=i+1;j<cache_count;++j) cache_order[j-1]=cache_order[j];
        cache_order[cache_count-1]=index;
        ++cn_fx_cache_stats.hits;
        return 1;
    }
    ++cn_fx_cache_stats.misses;
    unsigned cost=cache_payload(index)+SOUND_ALLOCATOR_HEADER;
    /* Jo may leave an unsplittable remainder of at most 8 bytes in a reused
       block. Bound this separately from requested payload/header telemetry. */
    while (cache_count && cn_fx_cache_stats.current_bytes+cost+
           SOUND_ALLOCATOR_SLACK*(cn_fx_cache_stats.cached_assets+1)>SOUND_FX_CACHE_CAPACITY)
        cache_evict();
    /* The catalogue was checked at init; reservation also covers a short-read
       or allocation failure until rollback, without understating peak usage. */
    cache_reserve_accounting(index);
    if (!backend_load(index,&sound_assets[index])) {
        cache_release_accounting(index);
        ++cn_fx_cache_stats.failures;
        ++cn_sound_stats.load_failures;
        cn_sound_stats.error=0x10000u|sound_assets[index].command;
        return 0;
    }
    cache_order[cache_count++]=index;
    ++cn_fx_cache_stats.loads;
    cn_fx_cache_stats.read_bytes+=sound_assets[index].bytes;
    return 1;
}

int sound_init(void)
{
    clear_effects();
    while (cache_count) cache_evict();
    volatile unsigned char *bytes=(volatile unsigned char *)&cn_sound_stats;
    for (unsigned i=0;i<sizeof(cn_sound_stats);++i) bytes[i]=0;
    bytes=(volatile unsigned char *)&cn_fx_cache_stats;
    for (unsigned i=0;i<sizeof(cn_fx_cache_stats);++i) bytes[i]=0;
    cn_fx_cache_stats.magic=0x43465843u;
    cn_fx_cache_stats.version=1;
    cn_fx_cache_stats.capacity_bytes=SOUND_FX_CACHE_CAPACITY;
    cn_sound_stats.magic=0x434e4153u;
    cn_sound_stats.version=1;
    cn_sound_stats.command_hash=2166136261u;
    cn_sound_stats.enabled=SOUND_ENABLED;
    have_tick=reported_underruns=0;
    cn_sound_boot_latch_overwrites=0;
    for (unsigned i=0;i<SOUND_FX_CHANNELS;++i) voice_mask[i]=0;
    if (!SOUND_ENABLED) { cn_sound_stats.ready=1; return 1; }
    const CnSoundAsset *prime=0;
    for (unsigned i=0;i<SOUND_ASSET_COUNT;++i) {
        const CnSoundAsset *asset=&sound_assets[i];
        if (asset->kind==SOUND_MUSIC && asset->command==4) prime=asset;
        if (asset->kind!=SOUND_FX) continue;
        if (asset->channels!=1 || !asset->frames || asset->frames>65535 ||
            (asset->bits!=8 && asset->bits!=16) ||
            asset->bytes!=asset->frames*(asset->bits/8u) ||
            asset->rate<8000 || asset->rate>44100 ||
            !asset->mask || (asset->mask&~0xf000u) ||
            cache_payload(i)+SOUND_ALLOCATOR_HEADER+SOUND_ALLOCATOR_SLACK>SOUND_FX_CACHE_CAPACITY) {
            ++cn_sound_stats.load_failures;
            cn_sound_stats.error=0x10000u|asset->command;
            return 0;
        }
        if (asset->bytes>cn_fx_cache_stats.max_asset_bytes)
            cn_fx_cache_stats.max_asset_bytes=asset->bytes;
    }
    /* Jo first reserves its ring on play_music and keeps it after stop. Do
       this silently before any copied FX, so later music cannot displace one.
       No original command or music-start counter is generated by priming. */
    backend_set_music_volume(0);
    backend_set_music_fm_level(0);
    int primed=prime && backend_play_music(prime);
    backend_stop_music();
    backend_set_music_volume(127);
    if (!primed) {
        ++cn_fx_cache_stats.prime_failures;
        ++cn_sound_stats.load_failures;
        cn_sound_stats.error=0x60004u; return 0;
    }
    cn_fx_cache_stats.music_ring_primed=1;
    cn_sound_stats.ready=1;
    return 1;
}

static void play_effect(unsigned index)
{
    const CnSoundAsset *asset=&sound_assets[index];
    /* A failed cold load must not interrupt the effects it would replace. */
    if (!cache_ensure(index)) return;
    unsigned destination=SOUND_FX_CHANNELS;
    /* Original descriptors use the four FX voices at masks 1000..8000.
       A new descriptor replaces an old descriptor sharing one of its voices.
       The supplied FX priority table at B295 permits these replacements. */
    for (unsigned channel=0;channel<SOUND_FX_CHANNELS;++channel) {
        if (voice_mask[channel] && !backend_channel_playing(channel)) voice_mask[channel]=0;
        if (voice_mask[channel]&asset->mask) {
            backend_stop_channel(channel); voice_mask[channel]=0;
        }
        if (!voice_mask[channel] && destination==SOUND_FX_CHANNELS) destination=channel;
    }
    if (destination==SOUND_FX_CHANNELS) {
        /* This cannot occur for the four source FX voice masks. Keep evidence
           if a future catalogue violates the native backend contract. */
        ++cn_sound_stats.load_failures; cn_sound_stats.error=0x30000u|asset->command; return;
    }
    backend_play_fx(index,destination);
    voice_mask[destination]=asset->mask;
    ++cn_sound_stats.effects;
}

static void control(unsigned command)
{
    ++cn_sound_stats.controls;
    cn_sound_stats.last_control=command;
    if (command==0 || command==1) {
        clear_effects(); stop_music();
        /* Original00 jumps to the driver reset; ALL OFF01 preserves $28. */
        if(command==0) {
            cn_sound_stats.control_27=cn_sound_stats.control_28=cn_sound_stats.control_29=0;
            cn_sound_stats.control_2a=cn_sound_stats.control_2b=0;
            backend_set_music_fm_level(0);
        }
        return;
    }
    if (command==2 || command==0x15 || command==0x39 || command==0x4b) { clear_effects(); return; }
    if (command==3 || command==8 || command==0x11) { stop_music(); return; }
    if(command==0x9d) {
        /* $e26d writes8b to$28; the updater consumes its dirty bit and adds
           eleven TL steps only to YM2151 carriers. It is an absolute level. */
        cn_sound_stats.control_28=0x8b;
        backend_set_music_fm_level(11);
        return;
    }
    /* The driver demonstrably changes state for these values. Never map FF
       (or any other high byte) to a fictional no-op or an ER command. */
    if (command>=0xd0) cn_sound_stats.control_27=((command-0xe0u)<<2)&255u;
    else if (command>=0xc8) cn_sound_stats.control_2b=(command-0xc8u)^0x87u;
    else if (command>=0xc0) cn_sound_stats.control_2a=(command-0xc0u)^0x87u;
    else if (command>=0xa0) cn_sound_stats.control_29=(~((command-0xa0u)<<2))&255u;
    else if (command>=0x80) cn_sound_stats.control_28=(~((command-0x80u)<<2))&255u;
    ++cn_sound_stats.unsupported_controls;
    cn_sound_stats.last_unsupported=command;
}

void sound_consume(const unsigned char *commands,unsigned count,unsigned tick)
{
    if (have_tick && cn_sound_stats.last_tick==tick) { ++cn_sound_stats.duplicate_batches; return; }
    unsigned cold_latch=!have_tick && tick==1 && count==2 && commands &&
                        commands[0]==0x9d && commands[1]==1;
    have_tick=1;
    cn_sound_stats.last_tick=tick;
    ++cn_sound_stats.batches;
    if (!commands && count) { cn_sound_stats.error=0x40000u; return; }
    for (unsigned position=0;position<count;++position) {
        unsigned command=commands[position];
        cn_sound_stats.last_command=command;
        cn_sound_stats.recent[cn_sound_stats.recent_count++&31u]=command;
        ++cn_sound_stats.commands;
        ++cn_sound_stats.command_counts[command];
        cn_sound_stats.command_hash=(cn_sound_stats.command_hash^command)*16777619u;
        if (!cn_sound_stats.ready || !SOUND_ENABLED) continue;
        /* The exact cold protection-table write at PC1b8 is overwritten at
           PC1ee before the HuC first reads its one-byte latch. Preserve raw
           write telemetry, but do not execute the superseded9d as a control.
           No other batch or later occurrence is coalesced. */
        if(cold_latch && position==0) { ++cn_sound_boot_latch_overwrites;continue; }
        if (command<=3 || command==8 || command==0x11 || command==0x15 ||
            command==0x39 || command==0x4b || command>=0x7c) {
            control(command); continue;
        }
        unsigned index;
        for (index=0;index<SOUND_ASSET_COUNT;++index)
            if (sound_assets[index].command==command) break;
        if (index==SOUND_ASSET_COUNT) {
            ++cn_sound_stats.unknown;
            cn_sound_stats.last_unsupported=command;
            continue;
        }
        const CnSoundAsset *asset=&sound_assets[index];
        if (asset->kind==SOUND_FX) play_effect(index);
        else {
            /* Start the large music work buffer before the next PCM cache.
               Otherwise it can divide freed FX space into two small holes.
               Only WRAM is released; already copied SCSP voices keep playing. */
            while (cache_count) cache_evict();
            collect_underruns();
            if (backend_play_music(asset)) {
                ++cn_sound_stats.music_starts;
                cn_sound_stats.active_music=command;
                cn_sound_stats.underruns=reported_underruns=0;
            } else {
                ++cn_sound_stats.load_failures;
                cn_sound_stats.active_music=0;
                cn_sound_stats.error=0x50000u|command;
            }
        }
    }
    sound_service();
}

void sound_service(void)
{
    if (!cn_sound_stats.ready || !SOUND_ENABLED) return;
    collect_underruns();
    if (cn_sound_stats.active_music && !backend_music_playing()) cn_sound_stats.active_music=0;
    unsigned active=0;
    for (unsigned channel=0;channel<SOUND_FX_CHANNELS;++channel) {
        if (voice_mask[channel] && !backend_channel_playing(channel)) voice_mask[channel]=0;
        if (voice_mask[channel]) ++active;
    }
    cn_sound_stats.active_fx=active;
}

const volatile CnSoundStats *sound_get_stats(void) { return &cn_sound_stats; }
