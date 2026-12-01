#ifndef CN_DISC_TEST_JO_H
#define CN_DISC_TEST_JO_H
#include <stdbool.h>
#include <stdio.h>
/* Hardware boundary shim: the production reader uses only these SDK fields. */
typedef struct { FILE *handle; int size, read; } jo_file;
bool jo_fs_open(jo_file *, const char *);
void jo_fs_close(jo_file *);
bool jo_fs_seek_forward(jo_file *, unsigned);
int jo_fs_read_next_bytes(jo_file *, char *, unsigned);
void jo_spin_wait(int);
#endif
