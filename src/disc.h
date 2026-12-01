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

enum CnDiscFailure {
    CN_DISC_FAILURE_NONE = 0,
    CN_DISC_FAILURE_OPEN = 1,
    CN_DISC_FAILURE_SIZE = 2,
    CN_DISC_FAILURE_GUARD = 3,
    CN_DISC_FAILURE_HANDLE = 4,
    CN_DISC_FAILURE_SEEK = 5,
    CN_DISC_FAILURE_READ = 6
};
/* Kept separate so existing native-state readers retain their original ABI.
   io_errors still counts terminal failures; failed_reads includes recoveries. */
typedef struct {
    uint32_t attempts, retries, recovered_reads, failed_reads, terminal_error;
    int32_t last_read_result;
    uint32_t last_expected_bytes;
} CnDiscRecoveryStats;
extern volatile CnDiscRecoveryStats cn_disc_recovery_stats;

bool cn_disc_graphics_open(unsigned *size);
void cn_disc_graphics_close(void);
/* Exact 2048-byte aligned pages, matching CnAssetRead. Context is unused. */
bool cn_disc_graphics_read(void *context, unsigned offset, void *destination,
                           unsigned bytes);
#endif
