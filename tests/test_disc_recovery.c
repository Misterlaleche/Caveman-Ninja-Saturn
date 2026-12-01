/* Real R13 graphics reader; only the opaque SDK/CD boundary is substituted.
   Build: cc -std=c11 -O2 -Wall -Wextra -Werror -Itests/disc_stub -Isrc
             tests/test_disc_recovery.c -o build/r13a-tests/test_disc_recovery
   No ROM, BIOS, emulator, or filesystem fixture is required. */
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <jo/jo.h>
#include <internal/fs.h>

void jo_spin_wait(int iterations);
/* Inclusion exposes only the host cache guards/tags for fault injection and
   checking that a partially filled cache block is never published. */
#include "../src/disc.c"

enum { TEST_PAGE_BYTES=2048, TEST_SECTORS=513, MAX_READ_LOG=64 };
static unsigned char original[TEST_SECTORS*TEST_PAGE_BYTES];
static unsigned checks, failures;
static const char *test_name;
#define CHECK(condition) do { ++checks; if(!(condition)) { ++failures; \
    fprintf(stderr,"FAIL %s:%d: %s\n",test_name,__LINE__,#condition); } } while(0)

typedef struct { int size, sector; bool used; } RawHandle;
static RawHandle raw;
static unsigned opens, closes, reads, seeks, waits;
static unsigned read_start[MAX_READ_LOG], read_count[MAX_READ_LOG];
enum Fault { NO_FAULT, ONE_NEGATIVE, ONE_SHORT, ALWAYS_NEGATIVE, CORRUPT_GUARD };
static enum Fault fault;
static unsigned fault_sector, fault_hits;
static unsigned char *watched_output;
static unsigned char output_before[TEST_PAGE_BYTES];
static unsigned unpublished_tag;

static void check_unpublished(void)
{
    if(!watched_output) return;
    CHECK(memcmp(watched_output,output_before,sizeof(output_before))==0);
    for(unsigned i=0;i<CACHE_BLOCKS;++i)
        CHECK(block_tags[i]!=unpublished_tag);
}

int __jo_fs_get_file_id(const char *name)
{ return strcmp(name,"GRAPH.BIN")==0 ? 1 : -1; }
void *__jo_fs_open(int id)
{
    if(id!=1 || raw.used) return NULL;
    raw=(RawHandle){(int)sizeof(original),0,true};
    ++opens;
    return &raw;
}
void __jo_fs_close(void *handle)
{
    CHECK(handle==&raw && raw.used);
    raw.used=false;
    ++closes;
}
int __jo_fs_get_file_size(void *handle)
{
    CHECK(handle==&raw && raw.used);
    return raw.size;
}
bool __jo_fs_seek_sector(void *handle,int sector)
{
    CHECK(handle==&raw && raw.used);
    ++seeks;
    if(sector<0 || sector>TEST_SECTORS) return false;
    raw.sector=sector;
    return true;
}
int __jo_fs_read_sectors(void *handle,int sectors,void *out,int bytes)
{
    CHECK(handle==&raw && raw.used);
    CHECK(sectors>0 && bytes==sectors*TEST_PAGE_BYTES);
    CHECK(((uintptr_t)out&3u)==0);
    CHECK(raw.sector>=0 && raw.sector+sectors<=TEST_SECTORS);
    check_unpublished();
    if(reads<MAX_READ_LOG) {
        read_start[reads]=(unsigned)raw.sector;
        read_count[reads]=(unsigned)sectors;
    }
    ++reads;
    if(raw.sector<0 || raw.sector+sectors>TEST_SECTORS) return -1;
    if((unsigned)raw.sector==fault_sector && fault!=NO_FAULT &&
       (fault==ALWAYS_NEGATIVE || !fault_hits)) {
        ++fault_hits;
        if(fault==ONE_NEGATIVE || fault==ALWAYS_NEGATIVE) {
            /* The SDK may have transferred bytes before reporting failure;
               its opaque logical cursor remains unchanged on negative. */
            memset(out,0xcc,73);
            return -1;
        }
        if(fault==ONE_SHORT) {
            memset(out,0xcc,(unsigned)bytes-17u);
            /* Match Jo's documented cursor side effect even when the caller
               received fewer bytes than the requested sector count. */
            raw.sector+=sectors;
            return bytes-17;
        }
        if(fault==CORRUPT_GUARD)
            cache_memory->tail[0]^=1u;
    }
    memcpy(out,original+(unsigned)raw.sector*TEST_PAGE_BYTES,(unsigned)bytes);
    raw.sector+=sectors;
    return bytes;
}
void jo_spin_wait(int iterations)
{
    CHECK(iterations>0);
    ++waits;
    check_unpublished();
}

static void begin_case(const char *name)
{
    watched_output=NULL;
    cn_disc_graphics_close();
    test_name=name;
    opens=closes=reads=seeks=waits=fault_hits=0;
    fault=NO_FAULT;
    fault_sector=4;
    memset(read_start,0,sizeof(read_start));
    memset(read_count,0,sizeof(read_count));
    unsigned size=0;
    CHECK(cn_disc_graphics_open(&size));
    CHECK(size==sizeof(original) && opens==1 && reads==0);
}

static bool read_page_checked(unsigned sector,unsigned char *out)
{
    memset(out,0x5a,TEST_PAGE_BYTES);
    bool ok=cn_disc_graphics_read(NULL,sector*TEST_PAGE_BYTES,out,TEST_PAGE_BYTES);
    CHECK(ok);
    if(ok) CHECK(memcmp(out,original+sector*TEST_PAGE_BYTES,TEST_PAGE_BYTES)==0);
    return ok;
}

static void watch_request(unsigned sector,unsigned char *out)
{
    memset(out,0x5a,TEST_PAGE_BYTES);
    memcpy(output_before,out,sizeof(output_before));
    watched_output=out;
    unpublished_tag=(sector&~3u)+1u;
}

static void startup_recovers_one_negative_read(void)
{
    /* A missing retry would abort startup after the first 192 cached glyphs. */
    begin_case("startup transient read");
    unsigned char page_data[TEST_PAGE_BYTES];
    for(unsigned sector=0;sector<4;++sector)
        read_page_checked(sector,page_data);
    CHECK(reads==1 && seeks==1 && cn_disc_cache_stats.hits==3);
    fault=ONE_NEGATIVE;
    watch_request(4,page_data);
    bool ok=cn_disc_graphics_read(NULL,4u*TEST_PAGE_BYTES,page_data,TEST_PAGE_BYTES);
    watched_output=NULL;
    CHECK(ok);
    CHECK(memcmp(page_data,original+4u*TEST_PAGE_BYTES,TEST_PAGE_BYTES)==0);
    CHECK(fault_hits==1 && reads==3 && waits==1);
    CHECK(read_start[1]==4 && read_start[2]==4);
    CHECK(cn_disc_stats.ready && cn_disc_stats.io_errors==0 && closes==0);
    if(ok) {
        unsigned before=reads;
        for(unsigned sector=5;sector<8;++sector)
            read_page_checked(sector,page_data);
        CHECK(reads==before); /* Complete recovery published all four pages. */
    }
}

static void short_read_reseeks_before_recovery(void)
{
    /* Retrying without re-seeking would silently publish sector8 as sector4. */
    begin_case("short read cursor recovery");
    unsigned char page_data[TEST_PAGE_BYTES];
    fault=ONE_SHORT;
    watch_request(4,page_data);
    bool ok=cn_disc_graphics_read(NULL,4u*TEST_PAGE_BYTES,page_data,TEST_PAGE_BYTES);
    watched_output=NULL;
    CHECK(ok);
    CHECK(memcmp(page_data,original+4u*TEST_PAGE_BYTES,TEST_PAGE_BYTES)==0);
    CHECK(fault_hits==1 && reads==2 && waits==1);
    CHECK(read_start[0]==4 && read_start[1]==4);
    CHECK(raw.sector==8 && seeks>=2 && cn_disc_stats.ready);
    if(ok) {
        unsigned before=reads;
        read_page_checked(7,page_data);
        CHECK(reads==before);
    }
}

static void exhausted_retries_leave_no_visible_partial_block(void)
{
    /* An unbounded retry would hang; premature publication exposes poison. */
    begin_case("bounded persistent failure");
    unsigned char page_data[TEST_PAGE_BYTES];
    read_page_checked(0,page_data);
    fault=ALWAYS_NEGATIVE;
    watch_request(4,page_data);
    CHECK(!cn_disc_graphics_read(NULL,4u*TEST_PAGE_BYTES,page_data,TEST_PAGE_BYTES));
    check_unpublished();
    watched_output=NULL;
    CHECK(fault_hits==11 && reads==12 && waits==10);
    for(unsigned i=1;i<reads && i<MAX_READ_LOG;++i) CHECK(read_start[i]==4);
    CHECK(!cn_disc_stats.ready && cn_disc_stats.io_errors==1 && !raw.used && closes==1);
    unsigned before=reads;
    fault=NO_FAULT;
    CHECK(!cn_disc_graphics_read(NULL,4u*TEST_PAGE_BYTES,page_data,TEST_PAGE_BYTES));
    CHECK(reads==before && memcmp(page_data,output_before,sizeof(output_before))==0);
    /* The failed reader must not serve even its previously valid cache. */
    CHECK(!cn_disc_graphics_read(NULL,0,page_data,TEST_PAGE_BYTES));
    cn_disc_graphics_close();
    CHECK(closes==1);
}

static void recovered_eof_block_stays_clipped(void)
{
    /* Repeating a nominal four-sector burst at EOF would overrun the file. */
    begin_case("EOF recovery clipped");
    unsigned char page_data[TEST_PAGE_BYTES];
    fault=ONE_NEGATIVE;
    fault_sector=512;
    watch_request(512,page_data);
    bool ok=cn_disc_graphics_read(NULL,512u*TEST_PAGE_BYTES,page_data,TEST_PAGE_BYTES);
    watched_output=NULL;
    CHECK(ok);
    CHECK(memcmp(page_data,original+512u*TEST_PAGE_BYTES,TEST_PAGE_BYTES)==0);
    CHECK(reads==2 && read_count[0]==1 && read_count[1]==1 && waits==1);
    CHECK(raw.sector==513 && cn_disc_stats.ready);
    if(ok) {
        unsigned before=reads;
        read_page_checked(512,page_data);
        CHECK(reads==before);
    }
}

static void guard_fault_is_fatal_before_io(void)
{
    begin_case("guard fault before I/O");
    unsigned char page_data[TEST_PAGE_BYTES];
    read_page_checked(0,page_data);
    cache_memory->head[0]^=1u;
    watch_request(4,page_data);
    CHECK(!cn_disc_graphics_read(NULL,4u*TEST_PAGE_BYTES,page_data,TEST_PAGE_BYTES));
    check_unpublished();
    watched_output=NULL;
    CHECK(reads==1 && waits==0 && closes==1 && !raw.used);
    CHECK(cn_disc_memory_stats.guard_failures==1 && !cn_disc_stats.ready);
}

static void guard_fault_after_transfer_is_not_retried(void)
{
    /* Retrying guard damage would mask memory corruption as transient I/O. */
    begin_case("guard fault after I/O");
    unsigned char page_data[TEST_PAGE_BYTES];
    fault=CORRUPT_GUARD;
    watch_request(4,page_data);
    CHECK(!cn_disc_graphics_read(NULL,4u*TEST_PAGE_BYTES,page_data,TEST_PAGE_BYTES));
    check_unpublished();
    watched_output=NULL;
    CHECK(reads==1 && waits==0 && closes==1 && !raw.used);
    CHECK(cn_disc_memory_stats.guard_failures==1 && !cn_disc_stats.ready);
}

int main(void)
{
    test_name="setup";
    for(unsigned i=0;i<sizeof(original);++i)
        original[i]=(unsigned char)((i*37u)^(i>>8)^(i>>11)^(i>>19));
    startup_recovers_one_negative_read();
    short_read_reseeks_before_recovery();
    exhausted_retries_leave_no_visible_partial_block();
    recovered_eof_block_stays_clipped();
    guard_fault_is_fatal_before_io();
    guard_fault_after_transfer_is_not_retried();
    cn_disc_graphics_close();
    printf("disc recovery: %u checks, %u failures\n",checks,failures);
    return failures ? 1 : 0;
}
