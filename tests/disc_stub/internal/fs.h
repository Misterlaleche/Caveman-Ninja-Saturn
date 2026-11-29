#ifndef CN_TEST_INTERNAL_FS_H
#define CN_TEST_INTERNAL_FS_H
#include <stdbool.h>
/* Exact opaque sector declarations from the pinned SDK boundary. */
int __jo_fs_get_file_id(const char *);
void *__jo_fs_open(int);
void __jo_fs_close(void *);
int __jo_fs_get_file_size(void *);
bool __jo_fs_seek_sector(void *,int);
int __jo_fs_read_sectors(void *,int,void *,int);
#endif
