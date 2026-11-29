/* Exercise the actual CN_SATURN loader and Jo calls against real payload bytes.
   This is a contract test, not a claim of SCSP or Saturn emulation. */
#include <jo/jo.h>
#include "sound.h"
#include <assert.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

static unsigned opens,closes,resident_count,allocations,fx_plays,music_plays,game_music_plays;
static unsigned busy[14],playing,bad_size,fail_read,playing_rate,playing_bits;
static unsigned music_fault,music_volume=127,fail_alloc,fail_music,missing_fx;
static unsigned actual_heap,peak_actual_heap,evicted_active,fx_reads[256],effect_code;
static unsigned mutate_code,mutation;
static FILE *music_handle,*effect_handle;
static struct { char *data;unsigned active,bytes,actual,code; } blocks[64];
static struct { const void *data;unsigned bytes,hash; } sdk_cache[64];
static unsigned sdk_next,channel_hash[14];
static const jo_sound *channel_sound[14];
static unsigned hash(const void *ptr,unsigned count)
{
    const unsigned char *p=ptr;unsigned out=2166136261u;
    while(count--)out=(out^*p++)*16777619u;
    return out;
}
bool jo_fs_open(jo_file *file,const char *name)
{
    unsigned code=0;
    if(name[0]=='F') { assert(sscanf(name,"F%x.PCM",&code)==1);if(code==missing_fx)return false; }
    char path[128];snprintf(path,sizeof(path),"data/audio/disc/%s",name);
    file->handle=fopen(path,"rb");if(!file->handle)return false;
    if(name[0]=='M' && music_fault) {
        unsigned char header[60];
        assert(fread(header,1,sizeof(header),file->handle)==sizeof(header));
        assert(!fseek(file->handle,0,SEEK_END));
        long full=ftell(file->handle);
        fclose(file->handle);file->handle=tmpfile();assert(file->handle);
        if(music_fault==2)header[34]=8;      /* Same size, wrong bit depth. */
        if(music_fault==3)header[24]^=1;     /* Same size, wrong sample rate. */
        if(music_fault==4)header[56]^=2;     /* Data length differs from catalog. */
        if(music_fault==5)header[22]=2;      /* Stereo, not the captured mono asset. */
        if(music_fault==6)header[4]^=2;      /* Incorrect RIFF length. */
        if(music_fault==8)header[32]^=4;     /* Wrong block alignment. */
        if(music_fault==9)header[38]^=2;     /* Samples per block. */
        if(music_fault==10)header[48]^=1;    /* fact source frames. */
        if(music_fault==11)header[20]=1;     /* PCM mislabeled as IMA. */
        if(music_fault==12)header[36]^=2;    /* Extension size. */
        if(music_fault==13)header[28]^=1;    /* Average bytes/sec. */
        if(music_fault==14)header[44]^=1;    /* fact chunk length. */
        assert(fwrite(header,1,sizeof(header),file->handle)==sizeof(header));
        assert(!fseek(file->handle,music_fault==1 ? 75 : full-1,SEEK_SET));
        assert(fputc(0,file->handle)!=EOF);   /* A real truncated/same-sized file. */
    }
    assert(!fseek(file->handle,0,SEEK_END));file->size=(int)ftell(file->handle)+(bad_size?1:0);
    if(name[0]=='M')music_handle=file->handle;
    if(name[0]=='F') { effect_handle=file->handle;effect_code=code; }
    assert(opens==closes); /* GRAPH plus this one temporary file: two FS slots. */
    rewind(file->handle);++opens;return true;
}
int jo_fs_read_next_bytes(jo_file *file,void *out,unsigned n)
{
    if(fail_read)return -1;
    if(file->handle==music_handle && music_fault==7 && n)--n;
    int count=(int)fread(out,1,n,file->handle);
    if(file->handle==effect_handle) {
        ++fx_reads[effect_code];
        for(unsigned i=0;i<64;++i) if(blocks[i].data==out)blocks[i].code=effect_code;
        if(effect_code==mutate_code && count>0)((unsigned char *)out)[0]^=(unsigned char)++mutation;
    }
    return count;
}
void jo_fs_close(jo_file *file)
{
    if(file->handle==music_handle)music_handle=NULL;
    if(file->handle==effect_handle)effect_handle=NULL;
    fclose(file->handle);++closes;
}
void *jo_malloc_with_behaviour(unsigned n,jo_malloc_behaviour behaviour)
{
    assert(behaviour==JO_MALLOC_TRY_REUSE_BLOCK && n%32==0);
    if(fail_alloc)return NULL;
    for(unsigned i=0;i<64;++i) if(!blocks[i].active) {
        if(!blocks[i].data) { blocks[i].data=malloc(131072);assert(blocks[i].data); }
        blocks[i].active=1;blocks[i].bytes=n;
        /* Two adjacent blocks can merge with an 8-byte unsplittable remainder:
           e.g. (32+8)+(64+8) versus a new (96+8) request. Model that worst case
           for every allocation, independent of the backend's accounting. */
        blocks[i].actual=n+8+8;
        actual_heap+=blocks[i].actual;
        if(actual_heap>peak_actual_heap)peak_actual_heap=actual_heap;
        assert(actual_heap<=131072);
        ++allocations;return blocks[i].data;
    }
    assert(0);return NULL;
}
void *jo_malloc(unsigned n) { return jo_malloc_with_behaviour(n,JO_MALLOC_TRY_REUSE_BLOCK); }
void jo_free(void *p)
{
    for(unsigned j=0;j<64;++j)assert(sdk_cache[j].data!=p); /* Must forget before address reuse. */
    for(unsigned i=0;i<64;++i) if(blocks[i].data==p) {
        assert(blocks[i].active && allocations);
        blocks[i].active=0;--allocations;actual_heap-=blocks[i].actual;return;
    }
    assert(0);
}
void jo_memset(void *p,int value,unsigned n) { memset(p,value,n); }
bool jo_audio_make_resident(jo_sound *sound)
{
    (void)sound;++resident_count;return false;
}
void jo_audio_free_pcm(jo_sound *sound)
{
    for(unsigned c=0;c<4;++c)if(busy[c] && channel_sound[c]==sound)++evicted_active;
    for(unsigned j=0;j<64;++j)if(sdk_cache[j].data==sound->data)sdk_cache[j].data=NULL;
    if(sound->data)jo_free(sound->data);
    sound->data=NULL;sound->resident=0;
}
void jo_audio_play_sound_on_channel(jo_sound *sound,unsigned char channel)
{
    assert(channel<4 && !busy[channel] && !sound->resident && sound->data);
    assert(cn_fx_cache_stats.music_ring_primed==1 && music_volume==127);
    unsigned samples=sound->data_length/(sound->mode==JoSoundMono8Bit?1u:2u);
    assert(samples<=65535 && sound->volume==127 && sound->pan==0 && sound->reverb==0);
    unsigned aligned=(sound->data_length+31u)&~31u;
    for(unsigned i=sound->data_length;i<aligned;++i)assert(sound->data[i]==0);
    unsigned copied=0;
    for(unsigned j=0;j<64;++j)
        if(sdk_cache[j].data==sound->data && sdk_cache[j].bytes==sound->data_length)copied=sdk_cache[j].hash;
    if(!copied) {
        copied=hash(sound->data,sound->data_length);
        sdk_cache[sdk_next].data=sound->data;sdk_cache[sdk_next].bytes=sound->data_length;
        sdk_cache[sdk_next].hash=copied;sdk_next=(sdk_next+1)%64;
    }
    assert(copied==hash(sound->data,sound->data_length));
    channel_hash[channel]=copied;channel_sound[channel]=sound;
    busy[channel]=1;++fx_plays;playing_rate=sound->sample_rate;playing_bits=sound->mode==JoSoundMono8Bit?8:16;
}
bool jo_audio_is_channel_playing(unsigned char channel) { return busy[channel]!=0; }
void jo_audio_stop_channel(unsigned char channel) { busy[channel]=0; }
bool jo_audio_play_music(const char *name,bool loop)
{
    unsigned code=0;assert(sscanf(name,"M%x.WAV",&code)==1);
    assert(loop==(code!=0x0a && code!=0x0b));
    assert(opens==closes); /* The SDK's own temporary FAD/header handle can fit. */
    ++music_plays;if(music_volume)++game_music_plays;
    playing=!fail_music;return playing!=0;
}
void jo_audio_stop_music(void) { playing=0; }
void jo_audio_set_music_volume(unsigned char volume) { music_volume=volume; }
unsigned jo_audio_get_music_underruns(void) { return 0; }
bool jo_audio_is_music_playing(void) { return playing!=0; }
int main(void)
{
    assert(sizeof(CnFxCacheStats)==80 && cn_fx_cache_stats.magic==0x43465843 && cn_fx_cache_stats.version==1);
    bad_size=1;assert(!sound_init());assert(opens==closes && !allocations && music_volume==127);
    bad_size=0;fail_read=1;assert(!sound_init());assert(opens==closes && !allocations && music_volume==127);
    fail_read=0;fail_music=1;assert(!sound_init());
    assert(cn_fx_cache_stats.prime_failures==1 && !playing && music_volume==127);
    fail_music=0;assert(sound_init());assert(!resident_count && !allocations && !actual_heap);
    assert(opens==closes && !playing && !game_music_plays && cn_fx_cache_stats.music_ring_primed==1);
    assert(cn_sound_stats.commands==0 && cn_sound_stats.music_starts==0);
    unsigned tick=0;
    /* Requested 20/27/3F = 20,200 + 40,616 + 70,248 = 131,064 bytes.
       Three unsplittable 8-byte tails would make 131,088, so 20 must be evicted. */
    const unsigned char slack_boundary[]={0x20,0x27,0x3f};
    sound_consume(slack_boundary,3,++tick);
    assert(cn_fx_cache_stats.evictions==1 && cn_fx_cache_stats.cached_assets==2);
    assert(cn_fx_cache_stats.current_bytes==110864 && actual_heap==110880);
    assert(cn_sound_stats.active_fx==3); /* Evicting 20 did not stop its SCSP copy. */
    assert(sound_init());
    /* FX before the first real music cue; repeat does not reread the file. */
    const unsigned char coin[]={0x1e};sound_consume(coin,1,++tick);
    assert(fx_reads[0x1e]==1 && cn_sound_stats.active_fx==1 && !playing);
    sound_consume(coin,1,++tick);assert(fx_reads[0x1e]==1 && cn_fx_cache_stats.hits==1);
    const unsigned char music[]={5};
    sound_consume(music,1,++tick);assert(playing && game_music_plays==1 && cn_sound_stats.active_fx==1);

    /* Worst disjoint catalogue set: WRAM eviction must leave copied SCSP voices live. */
    const unsigned char all_off[]={1};sound_consume(all_off,1,++tick);
    sound_consume(music,1,++tick);
    const unsigned char a[]={0x4a};sound_consume(a,1,++tick);
    unsigned a_channel=4;
    for(unsigned c=0;c<4;++c)if(busy[c])a_channel=c;
    assert(a_channel<4);unsigned saved_hash=channel_hash[a_channel];
    const unsigned char c[]={0x5a};sound_consume(c,1,++tick);
    assert(playing_rate==16000 && playing_bits==16);
    assert(busy[a_channel] && channel_hash[a_channel]==saved_hash && playing);
    const unsigned char largest[]={0x1f};sound_consume(largest,1,++tick);
    assert(cn_sound_stats.active_fx==3 && busy[a_channel] && channel_hash[a_channel]==saved_hash);
    assert(playing_rate==44100 && playing_bits==16 && evicted_active>0 && playing);

    /* Reused addresses see newly read bytes, not stale SDK cache entries. */
    mutate_code=0x22;const unsigned char mutate[]={0x22};
    sound_consume(mutate,1,++tick);
    unsigned first=0;for(unsigned i=0;i<4;++i)if(busy[i] && channel_sound[i]->sample_rate==44100)first=channel_hash[i];
    sound_consume(largest,1,++tick);sound_consume(mutate,1,++tick);
    unsigned second=0;for(unsigned i=0;i<4;++i)if(busy[i] && channel_sound[i]->sample_rate==44100)second=channel_hash[i];
    assert(first && second && first!=second && mutation==2);mutate_code=0;

    /* All40 R06/R08 additions exercise LRU churn and the actual PCM formats. */
    const unsigned char new_fx[]={0x17,0x21,0x22,0x23,0x27,0x2a,0x2e,0x34,0x36,0x37,0x38,
        0x3a,0x3b,0x3e,0x3f,0x46,0x4a,0x4c,0x4e,0x51,0x56,0x58,
        0x1f,0x26,0x29,0x30,0x3c,0x3d,0x43,0x52,0x53,0x54,0x5a,0x5b,0x5d,0x5e,0x5f,0x60,0x63,0x64};
    for(unsigned i=0;i<sizeof(new_fx);++i) {
        sound_consume(new_fx+i,1,++tick);
        assert(cn_sound_stats.active_fx<=4 && playing);
        assert(cn_fx_cache_stats.current_bytes+cn_fx_cache_stats.allocator_bytes<=131072);
        assert(actual_heap==cn_fx_cache_stats.current_bytes+cn_fx_cache_stats.allocator_bytes);
        assert(cn_fx_cache_stats.cached_assets==allocations);
    }
    assert(cn_fx_cache_stats.evictions>0 && cn_fx_cache_stats.hits>0 && peak_actual_heap<=131072);
    assert(cn_sound_stats.unknown==0 && cn_sound_stats.load_failures==0);

    /* No cold-read failure may stop music or the matching live voice. */
    assert(sound_init());sound_consume(music,1,++tick);sound_consume(a,1,++tick);
    const unsigned char failed[]={0x3f};
    for(unsigned fault=0;fault<4;++fault) {
        fail_read=fault==0;bad_size=fault==1;fail_alloc=fault==2;missing_fx=fault==3?0x3f:0;
        unsigned failures=cn_sound_stats.load_failures;
        sound_consume(failed,1,++tick);
        assert(cn_sound_stats.load_failures==failures+1 && cn_sound_stats.active_fx==1 && playing);
        assert(opens==closes && !allocations && !actual_heap);
    }
    fail_read=bad_size=fail_alloc=missing_fx=0;
    assert(cn_fx_cache_stats.failures==4 && cn_fx_cache_stats.current_bytes==0);

    /* Preserve complete canonical IMA validation and replacement stop behavior. */
    unsigned before_music_plays=music_plays;
    for(music_fault=1;music_fault<=14;++music_fault) {
        unsigned before=cn_sound_stats.load_failures;
        playing=1; /* A rejected replacement must stop the previous cue. */
        sound_consume(music,1,++tick);
        assert(cn_sound_stats.load_failures==before+1);
        assert(cn_sound_stats.error==0x50005 && cn_sound_stats.active_music==0);
        assert(!playing && music_plays==before_music_plays && opens==closes && !allocations);
    }
    music_fault=0;sound_consume(music,1,++tick);
    assert(playing && music_plays==before_music_plays+1 && cn_sound_stats.active_music==5);
    assert(opens==closes && !allocations);
    assert(sound_init());assert(opens==closes && !allocations && !actual_heap && !resident_count);
    for(unsigned i=0;i<64;++i)free(blocks[i].data);
    puts("sound native contract: real payloads, silent priming, copied PCM ownership, active eviction, pointer invalidation, unsplittable-8B bound, failures and canonical IMA PASS");
    return 0;
}
