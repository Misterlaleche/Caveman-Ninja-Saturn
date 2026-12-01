#ifndef CNINJA_DISC_H
#define CNINJA_DISC_H
#include <stdbool.h>
#include <stdint.h>

typedef struct {
    unsigned ready, file_bytes, reads, reopens, seek_bytes;
    unsigned io_errors, bad_requests, last_offset;
} CnDiscStats;
extern volatile CnDiscStats cn_disc_stats;
typedef struct { unsigned hits, bytes; } CnDiscCacheStats;
extern volatile CnDiscCacheStats cn_disc_cache_stats;
typedef struct { unsigned sectors, seeks, max_burst_sectors; } CnDiscIoStats;
extern volatile CnDiscIoStats cn_disc_io_stats;

/* The immutable 768 KiB MAIN image occupies 0x00200000..0x002bffff.
   The remaining Low Work RAM belongs to this guarded graphics block cache.
   Keep these fields fixed-width for native savestate verification. Address
   fields are physical Saturn addresses, or zero in portable host builds. */
typedef struct {
    uint32_t magic, version;
    uint32_t allocation_base, allocation_bytes, cache_base, cache_bytes;
    uint32_t guard_head_base, guard_tail_base, guard_checks, guard_failures;
} CnDiscMemoryStats;
extern volatile CnDiscMemoryStats cn_disc_memory_stats;

bool cn_disc_graphics_open(unsigned *size);
void cn_disc_graphics_close(void);
/* Exact 2048-byte aligned pages, matching CnAssetRead. Context is unused. */
bool cn_disc_graphics_read(void *context, unsigned offset, void *destination,
                           unsigned bytes);
#endif
