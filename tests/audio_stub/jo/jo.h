#ifndef CN_TEST_AUDIO_JO_H
#define CN_TEST_AUDIO_JO_H
#include <stdbool.h>
#include <stddef.h>
#include <stdio.h>
#define JO_NULL NULL
#define JO_SOUND_MAX_CHANNEL 14
#define JO_MAX_AUDIO_VOLUME 127
typedef enum { JoSoundMono8Bit=0x10,JoSoundMono16Bit=0 } jo_sound_mode;
typedef struct {
    char *data;unsigned data_length;jo_sound_mode mode;
    unsigned char current_playing_channel;unsigned short sample_rate;
    unsigned char volume;char pan;unsigned resident;unsigned char reverb;
} jo_sound;
typedef struct { int size;FILE *handle; } jo_file;
bool jo_fs_open(jo_file *,const char *);
int jo_fs_read_next_bytes(jo_file *,void *,unsigned);
void jo_fs_close(jo_file *);
void *jo_malloc(unsigned);
typedef enum { JO_FAST_ALLOCATION,JO_MALLOC_TRY_REUSE_BLOCK,JO_MALLOC_TRY_REUSE_SAME_BLOCK_SIZE } jo_malloc_behaviour;
void *jo_malloc_with_behaviour(unsigned,jo_malloc_behaviour);
void jo_free(void *);
void jo_memset(void *,int,unsigned);
bool jo_audio_make_resident(jo_sound *);
void jo_audio_free_pcm(jo_sound *);
void jo_audio_play_sound_on_channel(jo_sound *,unsigned char);
bool jo_audio_is_channel_playing(unsigned char);
void jo_audio_stop_channel(unsigned char);
bool jo_audio_play_music(const char *,bool);
void jo_audio_stop_music(void);
unsigned jo_audio_get_music_underruns(void);
bool jo_audio_is_music_playing(void);
void jo_audio_set_music_volume(unsigned char);
#endif
