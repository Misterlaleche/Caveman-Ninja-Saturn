#define _POSIX_C_SOURCE 200809L
#include <jo/jo.h>
#include <internal/fs.h>
#include "disc.h"
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static unsigned checks, failures, opens, raw_reads, raw_seeks, last_sectors;
static int fail_seek, short_read, negative_read, fail_open, changed_size;
static int damage_tail;
static unsigned char *first_cache_block;
static unsigned char original[513u*2048u];
#define CHECK(test) do { ++checks; if (!(test)) { ++failures; \
 fprintf(stderr,"disc check failed at line %d: %s\n",__LINE__,#test); } } while(0)

void jo_spin_wait(int iterations) { CHECK(iterations>0); }

typedef struct { FILE *file; int size,sector,used; } RawHandle;
static RawHandle slot;
int __jo_fs_get_file_id(const char *name)
{ return !strcmp(name,"GRAPH.BIN") ? 1 : -1; }
void *__jo_fs_open(int id)
{
    if(id!=1 || fail_open || slot.used) return NULL;
    slot.file=fopen("GRAPH.BIN","rb");if(!slot.file)return NULL;
    fseek(slot.file,0,SEEK_END);slot.size=(int)ftell(slot.file);
    rewind(slot.file);slot.sector=0;slot.used=1;++opens;return &slot;
}
void __jo_fs_close(void *handle)
{
    if(!handle)return;
    RawHandle *h=handle;CHECK(h->used);
    if(h->used)fclose(h->file);
    h->used=0;h->file=NULL;
}
int __jo_fs_get_file_size(void *handle)
{ RawHandle *h=handle;return h->size-(changed_size?2048:0); }
bool __jo_fs_seek_sector(void *handle,int sector)
{
    RawHandle *h=handle;++raw_seeks;
    if(fail_seek || sector<0 || sector>(h->size+2047)/2048)return false;
    h->sector=sector;return true;
}
int __jo_fs_read_sectors(void *handle,int sectors,void *out,int bytes)
{
    RawHandle *h=handle;CHECK(h->used && sectors>0);
    CHECK(bytes==sectors*2048 && ((uintptr_t)out&3u)==0);
    if(!first_cache_block)first_cache_block=out;
    CHECK((unsigned)h->sector*2048u+(unsigned)bytes<=(unsigned)h->size);
    ++raw_reads;last_sectors=(unsigned)sectors;
    if(negative_read) { memset(out,0xcc,73);return -1; }
    if(fseek(h->file,(long)h->sector*2048,SEEK_SET))return -1;
    int count=bytes-(short_read?17:0);
    int got=(int)fread(out,1,(unsigned)count,h->file);
    if(damage_tail) {
        /* Called on the final full cache slot, simulating a DMA overrun into
           the final guard word without accessing outside its allocation. */
        CHECK((uintptr_t)out+bytes==(uintptr_t)first_cache_block+253952u);
        *(volatile uint32_t *)((uintptr_t)out+bytes+12u)^=1;
    }
    h->sector+=sectors;return got;
}

/* Keep the former public-buffer boundary for the recorded RED run. It cannot
   satisfy the new single-open/retained-block contract; production now uses the
   opaque sector API declared by the pinned SDK. */
bool jo_fs_open(jo_file *file,const char *name)
{
    memset(file,0,sizeof(*file));if(fail_open)return false;
    file->handle=fopen(name,"rb");if(!file->handle)return false;
    fseek(file->handle,0,SEEK_END);file->size=(int)ftell(file->handle);
    rewind(file->handle);++opens;return true;
}
void jo_fs_close(jo_file *file)
{ if(file->handle)fclose(file->handle);file->handle=NULL; }
bool jo_fs_seek_forward(jo_file *file,unsigned bytes)
{
    if(fail_seek)return false;
    if(bytes>(unsigned)(file->size-file->read))bytes=(unsigned)(file->size-file->read);
    if(fseek(file->handle,(long)bytes,SEEK_CUR))return false;
    file->read+=(int)bytes;return true;
}
int jo_fs_read_next_bytes(jo_file *file,char *out,unsigned bytes)
{
    if(negative_read){memset(out,0xcc,73);return -1;}
    if(short_read && bytes>=17)bytes-=17;
    int got=(int)fread(out,1,bytes,file->handle);file->read+=got;return got;
}
static void reset(unsigned *size)
{
    cn_disc_graphics_close();
    fail_seek=short_read=negative_read=fail_open=changed_size=0;
    damage_tail=0;first_cache_block=NULL;
    opens=raw_reads=raw_seeks=last_sectors=0;
    CHECK(cn_disc_graphics_open(size));
    CHECK(opens==1 && raw_reads==0); /* Opening must not read the file prefix. */
    CHECK(cn_disc_memory_stats.magic==0x434e444du && cn_disc_memory_stats.version==1);
    CHECK(cn_disc_memory_stats.allocation_bytes==253984 && cn_disc_memory_stats.cache_bytes==253952);
    CHECK(!cn_disc_memory_stats.allocation_base && !cn_disc_memory_stats.cache_base &&
          !cn_disc_memory_stats.guard_head_base && !cn_disc_memory_stats.guard_tail_base);
    CHECK(!cn_disc_memory_stats.guard_checks && !cn_disc_memory_stats.guard_failures);
}
static void read_page(unsigned sector,unsigned char *page)
{
    memset(page,0x5a,2048);
    CHECK(cn_disc_graphics_read(NULL,sector*2048u,page,2048));
    CHECK(!memcmp(page,original+sector*2048u,2048));
}
int main(void)
{
    char old[4096],directory[]="/tmp/cn-disc-test-XXXXXX";
    if(!getcwd(old,sizeof(old)) || !mkdtemp(directory) || chdir(directory))return 2;
    for(unsigned i=0;i<sizeof(original);++i)
        original[i]=(unsigned char)((i*37u)^(i>>8)^(i>>11)^(i>>19));
    FILE *f=fopen("GRAPH.BIN","wb");
    if(!f || fwrite(original,1,sizeof(original),f)!=sizeof(original))return 2;
    fclose(f);
    unsigned size=0;unsigned char page[2048];
    reset(&size);CHECK(size==sizeof(original));
    for(unsigned sector=0;sector<16;++sector)read_page(sector,page);
    CHECK(raw_reads>0 && raw_reads<=4); /* Retain adjacent prefetched sectors. */
    CHECK(cn_disc_cache_stats.hits>=12 && cn_disc_cache_stats.bytes<=253952);
    CHECK(cn_disc_stats.io_errors==0 && cn_disc_stats.ready);
    unsigned before=opens;
    CHECK(!cn_disc_graphics_read(NULL,1,page,2048));
    CHECK(!cn_disc_graphics_read(NULL,0,page,2047));
    CHECK(!cn_disc_graphics_read(NULL,sizeof(original),page,2048));
    CHECK(!cn_disc_graphics_read(NULL,0xfffff800u,page,2048));
    CHECK(!cn_disc_graphics_read(NULL,0,NULL,2048));
    CHECK(opens==before && cn_disc_stats.bad_requests==5);

    /* The low-RAM cache must retain 31 complete blocks, including ranks above
       the former 16-slot limit. The next insertion evicts the least recently
       used block while a recently touched block remains available. */
    reset(&size);
    for(unsigned i=0;i<31;++i)read_page(i*4u,page);
    CHECK(raw_reads==31 && cn_disc_cache_stats.bytes==253952);
    before=raw_reads;
    for(unsigned i=0;i<31;++i)read_page(i*4u+3u,page);
    CHECK(raw_reads==before);
    read_page(0,page);read_page(124,page);
    CHECK(raw_reads==before+1);
    read_page(0,page);CHECK(raw_reads==before+1);
    read_page(4,page);CHECK(raw_reads==before+2);

    /* Backward reads and repeated cache turnover must never reread offset0
       merely to reopen the file, or return another block's old pixels. */
    reset(&size);
    for(unsigned round=0;round<3;++round)
        for(unsigned i=0;i<32;++i)read_page(((31-i)*16u+round)&511u,page);
    CHECK(opens==1 && cn_disc_stats.reopens==0);
    CHECK(raw_reads>0 && raw_seeks==raw_reads);

    /* Repeatedly touched hot data survives a stream of cold blocks. */
    reset(&size);read_page(0,page);
    for(unsigned i=1;i<80;++i) { read_page(0,page);read_page(i*4u,page); }
    before=raw_reads;read_page(0,page);CHECK(raw_reads==before);

    /* GRAPH has a partial final cache block. Never ask the SDK past EOF. */
    reset(&size);read_page(512,page);CHECK(last_sectors==1);
    before=raw_reads;read_page(512,page);CHECK(raw_reads==before);
    reset(&size);read_page(0,page);fail_seek=1;
    CHECK(!cn_disc_graphics_read(NULL,512u*2048u,page,2048));
    CHECK(cn_disc_stats.io_errors==1 && !cn_disc_stats.ready);
    CHECK(!cn_disc_graphics_read(NULL,0,page,2048));
    reset(&size);short_read=1;
    CHECK(!cn_disc_graphics_read(NULL,0,page,2048));
    CHECK(cn_disc_stats.io_errors==1 && !cn_disc_stats.ready);
    CHECK(!cn_disc_graphics_read(NULL,0,page,2048));
    reset(&size);read_page(0,page);negative_read=1;
    CHECK(!cn_disc_graphics_read(NULL,512u*2048u,page,2048));
    CHECK(cn_disc_stats.io_errors==1 && !cn_disc_stats.ready);
    CHECK(!cn_disc_graphics_read(NULL,0,page,2048));
    reset(&size);read_page(0,page);changed_size=1;
    CHECK(!cn_disc_graphics_read(NULL,0,page,2048));
    CHECK(cn_disc_stats.io_errors==1 && !cn_disc_stats.ready);

    /* Corruption must be detected even on an otherwise successful cache hit,
       and reopen must reset both guards and the diagnostic failure state. */
    reset(&size);read_page(0,page);before=raw_reads;
    *(volatile uint32_t *)((uintptr_t)first_cache_block-4u)^=1;
    CHECK(!cn_disc_graphics_read(NULL,0,page,2048));
    CHECK(cn_disc_memory_stats.guard_failures==1 && cn_disc_memory_stats.guard_checks>0);
    CHECK(cn_disc_stats.io_errors==1 && !cn_disc_stats.ready && !slot.used);
    CHECK(raw_reads==before);
    CHECK(!cn_disc_graphics_read(NULL,0,page,2048));
    CHECK(cn_disc_memory_stats.guard_failures==1);
    reset(&size);read_page(0,page);CHECK(!cn_disc_memory_stats.guard_failures);

    /* Check the trailing guard after a full or short SDK read, before the
       newly filled block can be published or copied to the caller. */
    for(unsigned truncated=0;truncated<2;++truncated) {
        reset(&size);
        for(unsigned i=0;i<30;++i)read_page(i*4u,page);
        damage_tail=1;short_read=(int)truncated;
        memset(page,0x5a,sizeof(page));
        CHECK(!cn_disc_graphics_read(NULL,120u*2048u,page,2048));
        CHECK(cn_disc_memory_stats.guard_failures==1);
        CHECK(cn_disc_stats.io_errors==1 && !cn_disc_stats.ready && !slot.used);
        CHECK(cn_disc_stats.reads==30 && cn_disc_io_stats.sectors==120);
        for(unsigned i=0;i<sizeof(page);++i)CHECK(page[i]==0x5a);
        CHECK(!cn_disc_graphics_read(NULL,120u*2048u,page,2048));
        reset(&size);read_page(120,page);CHECK(!cn_disc_memory_stats.guard_failures);
    }

    /* A closed opaque slot can be recycled by music. An idempotent close must
       not close that recycled handle through a stale saved pointer. */
    cn_disc_graphics_close();changed_size=0;
    void *music=__jo_fs_open(1);CHECK(music!=NULL);
    cn_disc_graphics_close();CHECK(slot.used);__jo_fs_close(music);
    fail_open=1;CHECK(!cn_disc_graphics_open(&size));CHECK(!cn_disc_stats.ready);
    fail_open=0;
    original[13]^=0x5a;
    f=fopen("GRAPH.BIN","wb");fwrite(original,1,sizeof(original),f);fclose(f);
    reset(&size);read_page(0,page);CHECK(cn_disc_cache_stats.hits==0);
    cn_disc_graphics_close();
    f=fopen("GRAPH.BIN","wb");fwrite(original,1,100,f);fclose(f);
    CHECK(!cn_disc_graphics_open(&size));CHECK(!cn_disc_stats.ready);
    CHECK(!cn_disc_graphics_open(NULL));cn_disc_graphics_close();
    unlink("GRAPH.BIN");chdir(old);rmdir(directory);
    printf("disc: %u checks, %u failures\n",checks,failures);
    return failures?1:0;
}
