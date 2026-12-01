#include <jo/jo.h>
#include <internal/fs.h>
#include <stddef.h>
#include <string.h>
#include "board.h"
#include "disc.h"

/* Isolated adapter to the verified Jo Engine2026.3 sector interface. Unlike
   jo_fs_open(), it neither preloads the file prefix nor allocates a read buffer.
   The SDK itself is unmodified; internal/fs.h is included in build provenance.
   read_sectors keeps Jo's music-service callback and coherent DMA path. */
volatile CnDiscStats cn_disc_stats;
volatile CnDiscCacheStats cn_disc_cache_stats;
volatile CnDiscIoStats cn_disc_io_stats;
volatile CnDiscMemoryStats cn_disc_memory_stats;
volatile CnDiscRecoveryStats cn_disc_recovery_stats;
static void *graphics_handle;
static unsigned next_sector;
enum { PAGE_BYTES=2048, BLOCK_PAGES=4, CACHE_BLOCKS=31,
       BLOCK_BYTES=PAGE_BYTES*BLOCK_PAGES, GUARD_WORDS=4,
       CACHE_MEMORY_BASE=0x002c0000, LOW_RAM_END=0x00300000,
       GUARD_HEAD=0x434e4c30, GUARD_TAIL=0x434e4c31,
       READ_RETRIES=10, READ_SPIN_WAIT=16 };
typedef struct {
    volatile uint32_t head[GUARD_WORDS];
    unsigned char data[CACHE_BLOCKS][BLOCK_BYTES];
    volatile uint32_t tail[GUARD_WORDS];
} DiscCacheMemory;
_Static_assert(sizeof(CnDiscMemoryStats)==40, "disc memory telemetry ABI");
_Static_assert(CACHE_BLOCKS<256, "LRU ranks fit in a byte");
_Static_assert(CACHE_MEMORY_BASE==0x00200000u+CN_PROGRAM_BYTES,
               "disc cache must follow immutable MAIN");
_Static_assert(offsetof(DiscCacheMemory,data)==16, "leading guard extent");
_Static_assert(offsetof(DiscCacheMemory,tail)==16+CACHE_BLOCKS*BLOCK_BYTES,
               "trailing guard extent");
_Static_assert(sizeof(DiscCacheMemory)==32+CACHE_BLOCKS*BLOCK_BYTES,
               "guarded disc allocation extent");
_Static_assert((CACHE_MEMORY_BASE+offsetof(DiscCacheMemory,data))%16==0,
               "CD CPU-DMA destination alignment");
_Static_assert(CACHE_MEMORY_BASE+sizeof(DiscCacheMemory)<=LOW_RAM_END,
               "disc cache must stay inside Low Work RAM");
#ifdef CN_SATURN
/* SDK fs.c uses __jo_dma_read_port32: SH2 DMAC channel 0, not SCU DMA.
   It preserves the music callback and purges cache before/after the transfer.
   This allocation ends at 0x002fe020, leaving 8160 bytes before Low RAM ends. */
static DiscCacheMemory *const cache_memory=(DiscCacheMemory *)(uintptr_t)CACHE_MEMORY_BASE;
#else
static DiscCacheMemory host_cache_memory __attribute__((aligned(16)));
static DiscCacheMemory *const cache_memory=&host_cache_memory;
#endif
#define block_cache (cache_memory->data)
/* Zero is invalid; each tag is an absolute block-start sector plus one.
   Ranks form a bounded LRU permutation, without a wrapping timestamp. */
static unsigned block_tags[CACHE_BLOCKS];
static unsigned char block_rank[CACHE_BLOCKS];

static uint32_t native_address(const volatile void *address)
{
#ifdef CN_SATURN
    return (uint32_t)(uintptr_t)address;
#else
    (void)address;
    return 0;
#endif
}

static void memory_reset(void)
{
    for(unsigned i=0;i<GUARD_WORDS;++i) {
        cache_memory->head[i]=GUARD_HEAD;
        cache_memory->tail[i]=GUARD_TAIL;
    }
    cn_disc_memory_stats=(CnDiscMemoryStats){
        0x434e444d,1,native_address(cache_memory),sizeof(*cache_memory),
        native_address(block_cache),sizeof(block_cache),
        native_address(cache_memory->head),native_address(cache_memory->tail),0,0
    };
}

static bool memory_valid(void)
{
    ++cn_disc_memory_stats.guard_checks;
    for(unsigned i=0;i<GUARD_WORDS;++i)
        if(cache_memory->head[i]!=GUARD_HEAD || cache_memory->tail[i]!=GUARD_TAIL) {
            ++cn_disc_memory_stats.guard_failures;
            return false;
        }
    return true;
}

void cn_disc_graphics_close(void)
{
    void *handle=graphics_handle;
    graphics_handle=0; /* A closed SDK slot may immediately be reused by music. */
    if(handle) __jo_fs_close(handle);
    cn_disc_stats.ready=0;
}

static bool io_failed(enum CnDiscFailure reason)
{
    cn_disc_recovery_stats.terminal_error=(uint32_t)reason;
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
    cn_disc_recovery_stats=(CnDiscRecoveryStats){0};
    memory_reset();
    next_sector=0;
    for(unsigned i=0;i<CACHE_BLOCKS;++i) {
        block_tags[i]=0;block_rank[i]=(unsigned char)i;
    }
    int id=__jo_fs_get_file_id("GRAPH.BIN");
    if(id<0 || !(graphics_handle=__jo_fs_open(id)))
        return io_failed(CN_DISC_FAILURE_OPEN);
    int length=__jo_fs_get_file_size(graphics_handle);
    if(length<PAGE_BYTES || (length&(PAGE_BYTES-1)))
        return io_failed(CN_DISC_FAILURE_SIZE);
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
    if(!memory_valid()) return io_failed(CN_DISC_FAILURE_GUARD);
    if(!graphics_handle || __jo_fs_get_file_size(graphics_handle)!=(int)size)
        return io_failed(CN_DISC_FAILURE_HANDLE);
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
    unsigned sectors=size/PAGE_BYTES-first;
    if(sectors>BLOCK_PAGES) sectors=BLOCK_PAGES;
    unsigned fill_bytes=sectors*PAGE_BYTES;
    /* Equal count/capacity is essential: Jo advances the opaque cursor by the
       sector count even when a caller supplies a smaller destination. Keep the
       EOF clip and re-seek for every attempt, including after a short read.
       The public Jo file reader allows ten retries; our raw GRAPH path needs
       the same bounded recovery. Never retry guard/handle/seek failures or
       publish a partial block to either the cache or the caller. */
    cn_disc_recovery_stats.last_expected_bytes=fill_bytes;
    unsigned retry=0;
    for(;;++retry) {
        if(retry) {
            jo_spin_wait(READ_SPIN_WAIT);
            ++cn_disc_recovery_stats.retries;
        }
        if(!__jo_fs_seek_sector(graphics_handle,(int)first))
            return io_failed(CN_DISC_FAILURE_SEEK);
        ++cn_disc_io_stats.seeks;
        cn_disc_stats.seek_bytes+=(first>next_sector ? first-next_sector : next_sector-first)*PAGE_BYTES;
        ++cn_disc_recovery_stats.attempts;
        int received=__jo_fs_read_sectors(graphics_handle,(int)sectors,block_cache[slot],(int)fill_bytes);
        cn_disc_recovery_stats.last_read_result=received;
        if(!memory_valid()) return io_failed(CN_DISC_FAILURE_GUARD);
        if(received==(int)fill_bytes) break;
        ++cn_disc_recovery_stats.failed_reads;
        if(retry==READ_RETRIES) return io_failed(CN_DISC_FAILURE_READ);
    }
    if(retry) ++cn_disc_recovery_stats.recovered_reads;
    next_sector=first+sectors;
    block_tags[slot]=first+1;
    touch(slot);
    ++cn_disc_stats.reads;
    cn_disc_io_stats.sectors+=sectors;
    if(sectors>cn_disc_io_stats.max_burst_sectors) cn_disc_io_stats.max_burst_sectors=sectors;
    memcpy(destination,block_cache[slot]+in_block,PAGE_BYTES);
    return true;
}
