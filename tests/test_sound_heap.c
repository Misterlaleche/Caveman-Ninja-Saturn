/* Link this test with the unmodified Jo 2026.3 malloc.c. The heap geometry and
 * sequence reproduce the native v1 failure, including 32 KiB FS and 256 KiB
 * music allocations that the simpler ownership stub intentionally abstracts. */
#include <jo/jo.h>
#include "sound.h"
#include <assert.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

extern void jo_add_memory_zone(unsigned char *,unsigned);
static _Alignas(16) unsigned char zone0[16384],zone1[4304],zone2[450096];
static unsigned tick,busy[4],music_volume=127,opens,closes,fx_allocs,fs_allocs;
static unsigned open_failures,missing_fx,read_fault,allocation_retries;
static void *music_buffer;
static struct { jo_file *file;void *buffer; } readers[2];

void *__real_jo_malloc_with_behaviour(unsigned,jo_malloc_behaviour);
void *__wrap_jo_malloc_with_behaviour(unsigned n,jo_malloc_behaviour behaviour)
{
    void *p=__real_jo_malloc_with_behaviour(n,behaviour);
    if(!p && n!=32768)++allocation_retries;
    return p;
}
void *jo_malloc(unsigned n) { return jo_malloc_with_behaviour(n,JO_FAST_ALLOCATION); }
void jo_memset(void *p,int value,unsigned n) { memset(p,value,n); }
bool jo_fs_open(jo_file *file,const char *name)
{
    unsigned code=0;
    if(name[0]=='F') { assert(sscanf(name,"F%x.PCM",&code)==1);if(code==missing_fx)return false; }
    char path[128];snprintf(path,sizeof(path),"data/audio/disc/%s",name);
    FILE *handle=fopen(path,"rb");if(!handle)return false;
    void *buffer=jo_malloc_with_behaviour(32768,JO_MALLOC_TRY_REUSE_BLOCK);
    if(!buffer) { ++open_failures;fclose(handle);return false; }
    for(unsigned i=0;i<2;++i) if(!readers[i].file) {
        readers[i].file=file;readers[i].buffer=buffer;
        file->handle=handle;assert(!fseek(handle,0,SEEK_END));file->size=(int)ftell(handle);rewind(handle);
        ++opens;++fs_allocs;return true;
    }
    assert(0);return false;
}
int jo_fs_read_next_bytes(jo_file *file,void *out,unsigned size)
{ return read_fault ? -1 : (int)fread(out,1,size,file->handle); }
void jo_fs_close(jo_file *file)
{
    for(unsigned i=0;i<2;++i) if(readers[i].file==file) {
        jo_free(readers[i].buffer);readers[i].file=NULL;--fs_allocs;
        fclose(file->handle);++closes;return;
    }
    assert(0);
}
bool jo_audio_make_resident(jo_sound *sound) { (void)sound;assert(0);return false; }
void jo_audio_free_pcm(jo_sound *sound)
{ if(sound->data)jo_free(sound->data);sound->data=NULL;sound->resident=0; }
void jo_audio_play_sound_on_channel(jo_sound *sound,unsigned char channel)
{ assert(sound->data && channel<4 && !busy[channel] && !sound->resident);busy[channel]=1;++fx_allocs; }
bool jo_audio_is_channel_playing(unsigned char channel) { return busy[channel]!=0; }
void jo_audio_stop_channel(unsigned char channel) { busy[channel]=0; }
bool jo_audio_play_music(const char *name,bool loop)
{
    (void)name;(void)loop;assert(!music_buffer && opens==closes);
    music_buffer=jo_malloc(262144);return music_buffer!=NULL;
}
void jo_audio_stop_music(void) { if(music_buffer)jo_free(music_buffer);music_buffer=NULL; }
void jo_audio_set_music_volume(unsigned char volume) { music_volume=volume; }
unsigned jo_audio_get_music_underruns(void) { return 0; }
bool jo_audio_is_music_playing(void) { return music_buffer!=NULL; }

static void batch(const unsigned char *commands,unsigned count)
{
    sound_consume(commands,count,++tick);
    assert(opens==closes && fs_allocs==0);
    assert(cn_fx_cache_stats.current_bytes+cn_fx_cache_stats.allocator_bytes<=131072);
}
static void cue(unsigned command)
{ unsigned char c=(unsigned char)command;batch(&c,1); }
static void finish_fx(void) { memset(busy,0,sizeof(busy));sound_service(); }

int main(void)
{
    jo_add_memory_zone(zone0,sizeof(zone0));jo_add_memory_zone(zone1,sizeof(zone1));jo_add_memory_zone(zone2,sizeof(zone2));
    for(unsigned i=0;i<3;++i)assert(jo_malloc(12)); /* Three real persistent 20-byte blocks. */
    assert(sound_init() && music_volume==127 && !music_buffer);
    cue(0x1e);finish_fx();
    static const unsigned char isolated[]={0x17,0x21,0x22,0x23,0x27,0x2a,0x2e,0x34,0x36,0x37,0x38,
        0x3a,0x3b,0x3e,0x3f,0x46,0x4a,0x4c,0x4e,0x51,0x56,0x58};
    for(unsigned i=0;i<sizeof(isolated);++i) { cue(isolated[i]);finish_fx(); }
    cue(0x14);cue(0x14);cue(0x14);finish_fx();
    static const unsigned char warm[]={0x17,0x14,0x1e},overlap[]={0x19,0x1e,0x14,0x17};
    static const unsigned char churn_a[]={0x4a,0x4c,0x38},churn_b[]={0x36,0x58,0x3f};
    static const unsigned char churn_slack[]={0x20,0x27,0x3f},churn_c[]={0x22,0x4a,0x4c,0x38};
    batch(warm,sizeof(warm));finish_fx();cue(15);batch(overlap,sizeof(overlap));
    batch(churn_a,sizeof(churn_a));batch(churn_b,sizeof(churn_b));batch(churn_slack,sizeof(churn_slack));batch(churn_c,sizeof(churn_c));
    printf("saved native sequence: failures=%u open_failures=%u music=%u loads=%u evictions=%u\n",
        cn_sound_stats.load_failures,open_failures,music_buffer!=NULL,cn_fx_cache_stats.loads,cn_fx_cache_stats.evictions);
    fflush(stdout);
    assert(cn_sound_stats.load_failures==0 && cn_fx_cache_stats.failures==0 && music_buffer && !open_failures);

    /* Valid catalogue churn with the actual allocator, including fragmented
       free blocks and music changes; existing SCSP voices survive a flush. */
    unsigned random=0x263006u;
    for(unsigned i=0;i<4096;++i) {
        random=random*1664525u+1013904223u;
        if(i%97==0) { unsigned active=cn_sound_stats.active_fx;cue(15);assert(cn_sound_stats.active_fx==active); }
        cue(isolated[(random>>16)%sizeof(isolated)]);
        assert(cn_sound_stats.load_failures==0 && cn_fx_cache_stats.failures==0 && music_buffer && !open_failures);
        if(i%5==0)finish_fx();
    }
    /* Invalid I/O does not become a retry that purges unrelated cache data. */
    finish_fx();cue(15);cue(0x14);cue(0x1e);
    unsigned cached=cn_fx_cache_stats.cached_assets,evictions=cn_fx_cache_stats.evictions;
    missing_fx=0x4e;cue(0x4e);missing_fx=0;
    assert(cn_fx_cache_stats.cached_assets==cached && cn_fx_cache_stats.evictions==evictions && music_buffer);
    read_fault=1;cue(0x4e);read_fault=0;
    assert(cn_fx_cache_stats.cached_assets==cached && cn_fx_cache_stats.evictions==evictions && music_buffer);
    assert(cn_fx_cache_stats.failures==2 && cn_sound_stats.load_failures==2);
    printf("PCM allocation retries observed during bounded churn: %u\n",allocation_retries);
    assert(allocation_retries>0);
    puts("sound shared heap: original SDK allocator, native sequence, 4096 churn operations, music boundaries and I/O separation PASS");
    return 0;
}
