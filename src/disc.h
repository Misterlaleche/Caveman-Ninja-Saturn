#ifndef CNINJA_DISC_H
#define CNINJA_DISC_H
#include <stdbool.h>

typedef struct {
    unsigned ready, file_bytes, reads, reopens, seek_bytes;
    unsigned io_errors, bad_requests, last_offset;
} CnDiscStats;
extern volatile CnDiscStats cn_disc_stats;
typedef struct { unsigned hits, bytes; } CnDiscCacheStats;
extern volatile CnDiscCacheStats cn_disc_cache_stats;
typedef struct { unsigned sectors, seeks, max_burst_sectors; } CnDiscIoStats;
extern volatile CnDiscIoStats cn_disc_io_stats;

bool cn_disc_graphics_open(unsigned *size);
void cn_disc_graphics_close(void);
/* Exact 2048-byte aligned pages, matching CnAssetRead. Context is unused. */
bool cn_disc_graphics_read(void *context, unsigned offset, void *destination,
                           unsigned bytes);
#endif
