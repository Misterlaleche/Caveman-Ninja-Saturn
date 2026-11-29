#include "sound.h"
#include <assert.h>
#include <stdio.h>
#include <string.h>

static struct { char kind; unsigned value; } events[512];
static unsigned event_count,index_command[256],owned[256],busy[4],loaded,fail_load,unloaded;
static unsigned playing,underruns,fail_music,volume=127;
static void event(char kind,unsigned value)
{ assert(event_count<512);events[event_count].kind=kind;events[event_count++].value=value; }
static int load(unsigned index,unsigned command,const char *name,unsigned rate,unsigned bits,unsigned frames,unsigned bytes)
{
    assert(index<256 && name[0]=='F' && rate>=8000 && rate<=44100);
    assert(bits==8 || bits==16);
    assert(frames>0 && frames<=65535 && bytes==frames*bits/8);
    index_command[index]=command; ++loaded;
    assert(!owned[index]);
    owned[index]=command!=fail_load;
    return owned[index];
}
static void effect(unsigned index,unsigned channel)
{ assert(channel<4 && !busy[channel]);busy[channel]=1;event('F',index_command[index]); }
static int channel_playing(unsigned channel) { return busy[channel]!=0; }
static void stop_channel(unsigned channel) { busy[channel]=0;event('S',channel); }
static int music(const char *name,int loop)
{
    unsigned code=0; assert(sscanf(name,"M%x.WAV",&code)==1);
    assert(loop==(code!=0x0a && code!=0x0b));
    event('M',code);underruns=0;playing=!fail_music;return playing;
}
static void stop_music(void) { playing=0;event('X',0); }
static unsigned get_underruns(void) { return underruns; }
static int music_playing(void) { return playing!=0; }
static void unload(unsigned index) { assert(owned[index]);owned[index]=0;++unloaded; }
static void set_volume(unsigned value) { volume=value;event('V',value); }
static const CnSoundTestBackend backend={load,effect,channel_playing,stop_channel,music,stop_music,get_underruns,music_playing,unload,set_volume};

static void reset(void)
{
    memset(events,0,sizeof(events));memset(busy,0,sizeof(busy));
    event_count=loaded=fail_load=playing=underruns=fail_music=0;
    sound_test_backend(&backend);assert(sound_init());assert(loaded==0);
    assert(cn_sound_stats.resident_bytes==0 && cn_sound_stats.enabled==1);
    assert(volume==127 && !playing && cn_fx_cache_stats.music_ring_primed==1);
    assert(cn_sound_stats.commands==0 && cn_sound_stats.music_starts==0);
    assert(event_count>=4);
    assert(events[event_count-4].kind=='V' && events[event_count-4].value==0);
    assert(events[event_count-3].kind=='M' && events[event_count-3].value==4);
    assert(events[event_count-2].kind=='X');
    assert(events[event_count-1].kind=='V' && events[event_count-1].value==127);
    event_count=unloaded=0;
}
static void feed(unsigned tick,const unsigned char *commands,unsigned count)
{ sound_consume(commands,count,tick); }
int main(void)
{
    reset();
    const unsigned char ordered[]={0x1e,0x04,1,0x05,0x14,0x18};
    feed(1,ordered,sizeof(ordered));
    /* Stop-all is executed between music 04 and 05; overlapping 18 replaces14. */
    const char kinds[]={'F','M','S','X','M','F','S','F'};
    const unsigned values[]={0x1e,4,0,0,5,0x14,0,0x18};
    assert(event_count==sizeof(kinds));
    for(unsigned i=0;i<event_count;++i) assert(events[i].kind==kinds[i] && events[i].value==values[i]);
    assert(cn_sound_stats.commands==6 && cn_sound_stats.effects==3 && cn_sound_stats.music_starts==2);
    assert(cn_sound_stats.active_music==5 && cn_sound_stats.active_fx==1);
    unsigned hash=cn_sound_stats.command_hash;
    feed(1,ordered,sizeof(ordered));assert(cn_sound_stats.commands==6 && cn_sound_stats.command_hash==hash);
    assert(cn_sound_stats.duplicate_batches==1);

    const unsigned char controls[]={0x02,0x1e,0x03,0xff,0x80,0xa1,0xc2,0xca,0x7c,0x16};
    feed(2,controls,sizeof(controls));
    assert(cn_sound_stats.active_music==0 && cn_sound_stats.active_fx==1);
    assert(cn_sound_stats.unsupported_controls==6 && cn_sound_stats.unknown==1);
    assert(cn_sound_stats.control_27==0x7c && cn_sound_stats.control_28==0xff);
    assert(cn_sound_stats.control_29==0xfb && cn_sound_stats.control_2a==0x85 && cn_sound_stats.control_2b==0x85);
    assert(cn_sound_stats.command_counts[0xff]==1 && cn_sound_stats.last_unsupported==0x16);
    for(unsigned i=0;i<sizeof(controls);++i) assert(cn_sound_stats.recent[6+i]==controls[i]);

    const unsigned char music5[]={5};feed(3,music5,1);
    underruns=2;sound_service();sound_service();assert(cn_sound_stats.underruns_total==2);
    const unsigned char music6[]={6};feed(4,music6,1);
    underruns=3;sound_service();assert(cn_sound_stats.underruns_total==5);
    fail_music=1;feed(5,music5,1);assert(cn_sound_stats.load_failures==1 && cn_sound_stats.active_music==0);

    reset();
    const unsigned char multi[]={0x14,0x1d,0x1e,0x48};feed(1,multi,sizeof(multi));
    assert(cn_sound_stats.active_fx==2); /* foods replaces both 2000 and4000, coin remains. */
    const unsigned char alias_off[]={0x4b};feed(2,alias_off,1);assert(cn_sound_stats.active_fx==0);
    const unsigned char native_route_regression[]={0x24,0x45,0x49,0x2d};feed(3,native_route_regression,4);
    assert(cn_sound_stats.unknown==0 && cn_sound_stats.effects==8 && cn_sound_stats.active_fx==2);
    assert(cn_sound_stats.command_counts[0x2d]==1);
    const unsigned char retail_route_regression[]={0x1b};feed(4,retail_route_regression,1);
    assert(cn_sound_stats.unknown==0 && cn_sound_stats.effects==9 && cn_sound_stats.command_counts[0x1b]==1);
    /* A repeated FX hits the cache but still follows original mask replacement. */
    unsigned before=loaded,hits=cn_fx_cache_stats.hits;
    feed(5,retail_route_regression,1);
    assert(loaded==before && cn_fx_cache_stats.hits==hits+1);
    /* Cold failure does not clear an existing matching 2000 voice. */
    const unsigned char keep[]={0x14};feed(6,keep,1);
    unsigned active=cn_sound_stats.active_fx,stops=event_count;
    fail_load=0x12;const unsigned char failed[]={0x12};feed(7,failed,1);
    assert(cn_sound_stats.ready==1 && cn_sound_stats.error==0x10012);
    assert(cn_sound_stats.active_fx==active && event_count==stops);
    assert(cn_fx_cache_stats.failures==1 && cn_sound_stats.load_failures==1);

    reset();
    const unsigned char newly_observed[]={0x17,0x21,0x22,0x23,0x27,0x2a,0x2e,0x34,0x36,0x37,0x38,
        0x3a,0x3b,0x3e,0x3f,0x46,0x4a,0x4c,0x4e,0x51,0x56,0x58,
        0x1f,0x26,0x29,0x30,0x3c,0x3d,0x43,0x52,0x53,0x54,0x5a,0x5b,0x5d,0x5e,0x5f,0x60,0x63,0x64};
    for(unsigned i=0;i<sizeof(newly_observed);++i) {
        feed(i+1,newly_observed+i,1);
        assert(cn_sound_stats.active_fx<=4 && cn_sound_stats.unknown==0);
        assert(cn_fx_cache_stats.current_bytes==cn_fx_cache_stats.payload_bytes+cn_fx_cache_stats.allocator_bytes);
        assert(cn_fx_cache_stats.allocator_bytes==8*cn_fx_cache_stats.cached_assets);
        assert(cn_fx_cache_stats.current_bytes+cn_fx_cache_stats.allocator_bytes<=131072);
    }
    assert(cn_sound_stats.effects==sizeof(newly_observed) && cn_fx_cache_stats.evictions>0 && unloaded>0);
    assert(cn_fx_cache_stats.loads==sizeof(newly_observed) && cn_fx_cache_stats.failures==0);
    assert(cn_fx_cache_stats.max_asset_bytes==105288 && cn_fx_cache_stats.peak_bytes<=131072);
    /* Priming failure leaves a disabled-ready state, restored volume and no PCM. */
    fail_music=1;assert(!sound_init());
    assert(!cn_sound_stats.ready && cn_sound_stats.error==0x60004 && !playing && volume==127);
    assert(cn_fx_cache_stats.prime_failures==1 && cn_fx_cache_stats.current_bytes==0);
    puts("sound: lazy load, silent priming, ordered commands, LRU, bounded accounting, mask replacement and failure scope PASS");
    return 0;
}
