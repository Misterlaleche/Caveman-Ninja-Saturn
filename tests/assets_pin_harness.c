/* Host-only invariant checks around the real asset implementation. No test
   fields or callbacks are compiled into the Saturn executable. */
#include <stdint.h>
#define assets_init raw_assets_init
#define assets_stream_init raw_assets_stream_init
#define assets_stream_upload raw_assets_stream_upload
#define assets_view_begin raw_assets_view_begin
#define assets_require raw_assets_require
#define assets_view_resolve raw_assets_view_resolve
#define assets_view_presented raw_assets_view_presented
#define assets_view_reuse_backgrounds raw_assets_view_reuse_backgrounds
#include "../src/assets.c"
#undef assets_init
#undef assets_stream_init
#undef assets_stream_upload
#undef assets_view_begin
#undef assets_require
#undef assets_view_resolve
#undef assets_view_presented
#undef assets_view_reuse_backgrounds

static unsigned pin_failures;
static void check_pins(void)
{
    uint32_t expected[110]={0};
    unsigned counts[2]={0};
    for(unsigned i=0;i<sizeof(cache)/sizeof(cache[0]);++i)
        if(cache[i].pins) {
            expected[i>>5]|=UINT32_C(1)<<(i&31);
            ++counts[i>=CN_ASSETS_BG_SLOTS];
        }
    for(unsigned i=0;i<110;++i)
        if(expected[i]!=active_pins[i])++pin_failures;
    if(counts[0]!=pinned_counts[0] || counts[1]!=pinned_counts[1])++pin_failures;
    for(unsigned view=0;view<CN_ASSETS_VIEW_COUNT;++view)
        if(cache_views[view].valid)
            for(unsigned i=0;i<CN_ASSETS_BG_SLOTS;++i)
                if(!!(cache[i].pins&(1u<<view)) !=
                   !!(cache_views[view].backgrounds[i>>5]&(UINT32_C(1)<<(i&31))))
                    ++pin_failures;
}
unsigned cn_asset_test_pin_failures(void) {return pin_failures;}
unsigned cn_asset_test_pin_count(void) {return pinned_counts[0]+pinned_counts[1];}
unsigned cn_asset_test_bitmap_bytes(void) {return sizeof(active_pins);}
void cn_asset_test_reset_checks(void) {pin_failures=0;}
unsigned cn_asset_test_pin_at(unsigned index)
{return index<sizeof(cache)/sizeof(cache[0]) ? cache[index].pins : 0;}
const void *cn_asset_test_cache_data(void) {return cache;}
const void *cn_asset_test_active_pins_data(void) {return active_pins;}
const void *cn_asset_test_background_data(unsigned view)
{return view<CN_ASSETS_VIEW_COUNT ? cache_views[view].backgrounds : 0;}
void cn_asset_test_set_last_background_word(unsigned view,uint32_t bits)
{
    if(view<CN_ASSETS_VIEW_COUNT)
        cache_views[view].backgrounds[CN_ASSETS_BG_SLOTS/32u]=bits;
}

unsigned cn_asset_test_demand_bytes(void) {return sizeof(demand);}
const unsigned char *cn_asset_test_demand_data(void)
{return (const unsigned char *)&demand;}
const unsigned char *cn_asset_test_page_data(void) {return page;}
void cn_asset_test_poison_demand(void)
{
    unsigned char *bytes=(unsigned char *)&demand;
    for(unsigned i=0;i<sizeof(demand);++i)bytes[i]=(unsigned char)(i*29u+0x5au);
}
#ifdef CN_R15_DEMAND_PROFILE
void cn_asset_test_reset_demand_work(void)
{r15_demand_clear_stores=r15_demand_clear_bytes=0;}
unsigned cn_asset_test_demand_clear_stores(void) {return r15_demand_clear_stores;}
unsigned cn_asset_test_demand_clear_bytes(void) {return r15_demand_clear_bytes;}
#endif
#ifdef CN_R15_PIN_PROFILE
void cn_asset_test_reset_pin_searches(void) {r15_pin_searches=0;}
unsigned cn_asset_test_pin_searches(void) {return r15_pin_searches;}
#endif

bool assets_init(const void *source,unsigned size)
{bool ok=raw_assets_init(source,size);check_pins();return ok;}
bool assets_stream_init(unsigned bytes,CnAssetRead read,void *context)
{bool ok=raw_assets_stream_init(bytes,read,context);check_pins();return ok;}
bool assets_stream_upload(CnAssetUpload upload,void *context)
{bool ok=raw_assets_stream_upload(upload,context);check_pins();return ok;}
bool assets_view_begin(unsigned tag)
{bool ok=raw_assets_view_begin(tag);check_pins();return ok;}
bool assets_require(unsigned kind,unsigned code)
{bool ok=raw_assets_require(kind,code);check_pins();return ok;}
bool assets_view_resolve(void)
{bool ok=raw_assets_view_resolve();check_pins();return ok;}
bool assets_view_presented(unsigned tag)
{bool ok=raw_assets_view_presented(tag);check_pins();return ok;}
bool assets_view_reuse_backgrounds(unsigned tag)
{bool ok=raw_assets_view_reuse_backgrounds(tag);check_pins();return ok;}
