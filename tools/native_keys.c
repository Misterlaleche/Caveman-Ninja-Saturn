/* Host keyboard-only capture helper, adapted from the project verification tooling.
   It injects ordinary SDL key events, never emulated memory. */

#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdint.h>
#include <string.h>
#include <time.h>
#include <stdlib.h>
#include <fcntl.h>
#include <unistd.h>
#include <stdio.h>
typedef struct { double time; uint32_t type,scan; } Ev;
static Ev events[32768];static unsigned count,next;static double started;
static void add(double t,uint32_t type,uint32_t scan){
 /* Every scheduled edge consumes one slot; check count before any write. */
 if(count>=sizeof(events)/sizeof(events[0])){
  fprintf(stderr,"capture_keys: scheduled event capacity exceeded (limit %zu, attempted %u). Shorten duration or increase snapshot interval.\n",sizeof(events)/sizeof(events[0]),count+1);
  fflush(stderr);_exit(64);
 }
 events[count++]=(Ev){t,type,scan};
}
static void tap(double t,uint32_t scan){add(t,0x300,scan);add(t+0.12,0x301,scan);}
static int cmp(const void *aa,const void *bb){const Ev*a=aa,*b=bb;return a->time<b->time?-1:a->time>b->time;}
int SDL_PollEvent(void *event){
 static int (*real_poll)(void *);
 static int freeze_input;
 static unsigned long long delivery_sequence;
 unsigned audit_id=0;
 if(!real_poll){real_poll=dlsym(RTLD_NEXT,"SDL_PollEvent");
  add(0.5,0x200,0);
  
  
  add(3665.0,0x100,0);qsort(events,count,sizeof(Ev),cmp);
 }
 struct timespec ts;clock_gettime(CLOCK_MONOTONIC,&ts);
 double now=ts.tv_sec+ts.tv_nsec*1e-9;if(!started)started=now;
 Ev incoming;int have=0;
 while(event && next<count && now-started>=events[next].time){
  incoming=events[next++];
  if(freeze_input && (incoming.type==0x300||incoming.type==0x301) && incoming.scan!=62 && incoming.scan!=66)continue;
  have=1;break;
 }
 if(event && !have){
  static int fd=-1;static char line[64];static unsigned used;
  if(fd<0){const char *path=getenv("CN_INPUT_PIPE");if(path)fd=open(path,O_RDONLY|O_NONBLOCK);}
  if(fd>=0){char c;while(read(fd,&c,1)==1){
   if(c=='\n'){line[used]=0;unsigned type,scan,id=0;int fields=sscanf(line,"%u %u %u",&type,&scan,&id);if(fields>=2){incoming=(Ev){0,type,scan};audit_id=id;have=1;}used=0;break;}
   if(used<63)line[used++]=c;
  }}
 }
 if(event && have){
  /* A host-only command suppresses future scripted game keys after FINISHED.
     The caller separately sends key releases and native F9/F5 before SDL_QUIT. */
  if(incoming.type==0x8000){freeze_input=1;return real_poll(event);}
  Ev e=incoming;memset(event,0,56);uint8_t *p=event;uint32_t *w=event;w[0]=e.type;
  if(e.type==0x200)p[12]=12;
  else if(e.type==0x300||e.type==0x301){p[12]=e.type==0x300;w[4]=e.scan;w[5]=e.scan==40?13:0x40000000u|e.scan; static uint16_t mod; if(e.scan==225){if(e.type==0x300)mod|=1;else mod&=~1;} *(uint16_t *)(p+24)=mod;}
  fprintf(stderr,"CN_HOST_DELIVERY {\"id\":%u,\"sequence\":%llu,\"type\":%u,\"scan\":%u,\"host_seconds\":%.6f}\n",audit_id,++delivery_sequence,e.type,e.scan,now-started);
  fflush(stderr);
  return 1;
 }
 int result=real_poll(event);
 if(result && event && (((uint32_t*)event)[0]==0x300 || ((uint32_t*)event)[0]==0x301)){
  fprintf(stderr,"CN_HOST_UNPLANNED_KEY type=%u\n",((uint32_t*)event)[0]);fflush(stderr);
 }
 return result;
}
