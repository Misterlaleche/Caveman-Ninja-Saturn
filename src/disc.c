#include <jo/jo.h>
#include <internal/fs.h>
#include <string.h>
#include "disc.h"

/* Isolated adapter to the verified Jo Engine2026.3 sector interface. Unlike
   jo_fs_open(), it neither preloads the file prefix nor allocates a read buffer.
   The SDK itself is unmodified; internal/fs.h is included in build provenance.
   read_sectors keeps Jo's music-service callback and coherent DMA path. */
volatile CnDiscStats cn_disc_stats;
volatile CnDiscCacheStats cn_disc_cache_stats;
volatile CnDiscIoStats cn_disc_io_stats;
static void *graphics_handle;
static unsigned next_sector;
enum { PAGE_BYTES=2048, BLOCK_PAGES=4, CACHE_BLOCKS=16,
       BLOCK_BYTES=PAGE_BYTES*BLOCK_PAGES };
static unsigned char block_cache[CACHE_BLOCKS][BLOCK_BYTES] __attribute__((aligned(4)));
/* Zero is invalid; each tag is an absolute block-start sector plus one.
   Ranks form a bounded LRU permutation, without a wrapping timestamp. */
static unsigned block_tags[CACHE_BLOCKS];
static unsigned char block_rank[CACHE_BLOCKS];

void cn_disc_graphics_close(void)
{
    void *handle=graphics_handle;
    graphics_handle=0; /* A closed SDK slot may immediately be reused by music. */
    if(handle) __jo_fs_close(handle);
    cn_disc_stats.ready=0;
}

static bool io_failed(void)
{
    ++cn_disc_stats.io_errors;
    cn_disc_graphics_close();
    return false;
}

bool cn_disc_graphics_open(unsigned *size)
{
    if(!size) return false;
    *size=0;
    cn_disc_graphics_close();
    cn_disc_stats=(CnDiscStats){0};
    cn_disc_cache_stats=(CnDiscCacheStats){0,sizeof(block_cache)};
    cn_disc_io_stats=(CnDiscIoStats){0};
    next_sector=0;
    for(unsigned i=0;i<CACHE_BLOCKS;++i) {
        block_tags[i]=0;block_rank[i]=(unsigned char)i;
    }
    int id=__jo_fs_get_file_id("GRAPH.BIN");
    if(id<0 || !(graphics_handle=__jo_fs_open(id))) return io_failed();
    int length=__jo_fs_get_file_size(graphics_handle);
    if(length<PAGE_BYTES || (length&(PAGE_BYTES-1))) return io_failed();
    cn_disc_stats.file_bytes=(unsigned)length;
    cn_disc_stats.ready=1;
    *size=(unsigned)length;
    return true;
}

static void touch(unsigned slot)
{
    unsigned rank=block_rank[slot];
    for(unsigned i=0;i<CACHE_BLOCKS;++i)
        if(block_rank[i]<rank) ++block_rank[i];
    block_rank[slot]=0;
}

bool cn_disc_graphics_read(void *context,unsigned offset,void *destination,unsigned bytes)
{
    (void)context;
    const unsigned size=cn_disc_stats.file_bytes;
    if(!destination || bytes!=PAGE_BYTES || (offset&(PAGE_BYTES-1)) ||
       offset>size || bytes>size-offset) {
        ++cn_disc_stats.bad_requests;
        return false;
    }
    if(!cn_disc_stats.ready) return false;
    if(!graphics_handle || __jo_fs_get_file_size(graphics_handle)!=(int)size)
        return io_failed();
    cn_disc_stats.last_offset=offset;
    unsigned sector=offset/PAGE_BYTES;
    unsigned first=sector&~(BLOCK_PAGES-1u);
    unsigned in_block=(sector-first)*PAGE_BYTES;
    for(unsigned i=0;i<CACHE_BLOCKS;++i) {
        if(block_tags[i]==first+1) {
            memcpy(destination,block_cache[i]+in_block,PAGE_BYTES);
            touch(i);++cn_disc_cache_stats.hits;
            return true;
        }
    }
    unsigned slot=0;
    for(unsigned i=0;i<CACHE_BLOCKS;++i) {
        if(!block_tags[i]) { slot=i;break; }
        if(block_rank[i]>block_rank[slot]) slot=i;
    }
    block_tags[slot]=0; /* A partial DMA must not preserve the old valid tag. */
    if(!__jo_fs_seek_sector(graphics_handle,(int)first)) return io_failed();
    ++cn_disc_io_stats.seeks;
    cn_disc_stats.seek_bytes+=(first>next_sector ? first-next_sector : next_sector-first)*PAGE_BYTES;
    unsigned sectors=size/PAGE_BYTES-first;
    if(sectors>BLOCK_PAGES) sectors=BLOCK_PAGES;
    unsigned fill_bytes=sectors*PAGE_BYTES;
    /* Equal count/capacity is essential: Jo advances the opaque cursor by the
       sector count even when a caller supplies a smaller destination. Clip the
       last block to EOF and fail fast on any short/negative result. */
    if(__jo_fs_read_sectors(graphics_handle,(int)sectors,block_cache[slot],(int)fill_bytes)!=(int)fill_bytes)
        return io_failed();
    next_sector=first+sectors;
    block_tags[slot]=first+1;
    touch(slot);
    ++cn_disc_stats.reads;
    cn_disc_io_stats.sectors+=sectors;
    if(sectors>cn_disc_io_stats.max_burst_sectors) cn_disc_io_stats.max_burst_sectors=sectors;
    memcpy(destination,block_cache[slot]+in_block,PAGE_BYTES);
    return true;
}
