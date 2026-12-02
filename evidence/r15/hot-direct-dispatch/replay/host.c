/* Execute original CNinja code from reset; only ordinary active-low inputs
 * are supplied. No saved state, game-RAM patch or program-PC override.
 * Usage: host_runner maincpu.bin frames evidence-directory [attract|play] [quiet]
 */
#define _POSIX_C_SOURCE 200809L
#include "board.h"
#include <errno.h>
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <time.h>

static unsigned char program[CN_PROGRAM_BYTES];
static uint64_t instructions,exceptions[256];
static int instrumented=1;
static unsigned pc_hits[CN_PROGRAM_BYTES/2],last_pcs[128],trace_pos;
static unsigned window_pc_hits[3][CN_PROGRAM_BYTES/2],window_opcodes[3][65536];
static uint64_t window_instructions[3],window_families[3][16];
static unsigned char usage_chars[4096],usage_tiles1[4096],usage_tiles2[8192],usage_sprites[16384];
static struct {unsigned valid,tick,vector,pc,ppc,ir,address,stack;} first_fault;

static void instruction(M68kCpu *c,u32 pc)
{
    (void)c;++instructions;last_pcs[trace_pos++&127u]=pc;
    if(!(pc&1u) && pc<CN_PROGRAM_BYTES)++pc_hits[pc>>1];
    if(board.ticks<1200u){
        unsigned slot=board.ticks<300u?0:board.ticks<600u?1:2;
        ++window_instructions[slot];
        if(!(pc&1u) && pc<CN_PROGRAM_BYTES-1u){
            unsigned opcode=((unsigned)program[pc]<<8)|program[pc+1];
            ++window_pc_hits[slot][pc>>1];++window_opcodes[slot][opcode];
            ++window_families[slot][opcode>>12];
        }
    }
}
static void changed_pc(M68kCpu *c,u32 pc)
{
    if(!c->exception_depth)return;
    unsigned vector=(unsigned)c->exception_thrown;
    if(vector<256)++exceptions[vector];
    if(!first_fault.valid && (vector==2 || vector==3 || vector==4 || vector==8 || vector==10 || vector==11)){
        first_fault.valid=1;first_fault.tick=board.ticks;first_fault.vector=vector;
        first_fault.pc=pc;first_fault.ppc=c->ppc;first_fault.ir=c->ir;
        first_fault.address=c->fault_address;first_fault.stack=c->a_regs[7].l;
    }
}
static void join_path(char *path,size_t cap,const char *dir,const char *file)
{
    int n=snprintf(path,cap,"%s/%s",dir,file);
    if(n<0 || (size_t)n>=cap){fputs("Evidence path too long\n",stderr);exit(2);}
}
static FILE *open_output(const char *dir,const char *file)
{
    char path[4096];join_path(path,sizeof(path),dir,file);
    FILE *f=fopen(path,"w");if(!f){perror(path);exit(2);}return f;
}
static void words(FILE *f,const unsigned short *data,unsigned count)
{
    fputc('[',f);for(unsigned i=0;i<count;i++)fprintf(f,"%s%u",i?",":"",data[i]);fputc(']',f);
}
static void word_matrix(FILE *f,const unsigned short *data,unsigned rows,unsigned columns)
{
    fputc('[',f);for(unsigned i=0;i<rows;i++){if(i)fputc(',',f);words(f,data+i*columns,columns);}fputc(']',f);
}
static void snapshot(const char *dir)
{
    BoardDevices devices;board_get_devices(&devices);
    char name[64];snprintf(name,sizeof(name),"frame_%06u.json",board.ticks);
    FILE *f=open_output(dir,name);
    fprintf(f,"{\n\"format\":\"cninja-board-r01\",\"ticks\":%u,\"dmas\":%u,\"pad\":%u,\"system\":%u,\"dip\":%u,\n",board.ticks,board.dmas,board.pad,board.system,board.dip);
    fprintf(f,"\"cpu\":{\"pc\":%u,\"ppc\":%u,\"sr\":%u,\"ir\":%u,\"usp\":%u,\"ssp\":%u,\"irq_level\":%d,\"cycles_remaining\":%d,\"stopped\":%s,\"instrumented\":%s,\"d\":[",cpu.pc,cpu.ppc,cpu.sr,cpu.ir,cpu.usp,cpu.ssp,cpu.irq_level,cpu.cycles_remaining,cpu.stopped?"true":"false",instrumented?"true":"false");
    for(unsigned i=0;i<8;i++)fprintf(f,"%s%u",i?",":"",cpu.d_regs[i].l);
    fputs("],\"a\":[",f);for(unsigned i=0;i<8;i++)fprintf(f,"%s%u",i?",":"",cpu.a_regs[i].l);
    fprintf(f,"],\"instructions\":%" PRIu64 ",\"exception_counts\":[",instructions);
    for(unsigned i=0;i<256;i++)fprintf(f,"%s%" PRIu64,i?",":"",exceptions[i]);
    fputs("]},\n\"protection\":{\"ram\":",f);word_matrix(f,&devices.ram[0][0],2,128);
    fprintf(f,",\"xor\":%u,\"nand\":%u,\"bank\":%u,\"latch_address\":%u,\"latch_data\":%u,\"latch_valid\":%u},\n",devices.xor_value,devices.nand_value,devices.bank,devices.latch_address,devices.latch_data,devices.latch_valid);
    fprintf(f,"\"irq\":{\"control\":%u,\"raster_line\":%u,\"raster_pending\":%u,\"vblank_pending\":%u,\"in_vblank\":%u,\"line_active\":%u,\"line_start_cycles\":%d},\n\"ctrl\":",devices.irq_control,devices.raster_line,devices.raster_pending,devices.vblank_pending,devices.in_vblank,devices.line_active,devices.line_start_cycles);word_matrix(f,&board.ctrl[0][0],2,8);
    fputs(",\n\"map\":",f);word_matrix(f,&board.map[0][0],4,2048);
    fputs(",\n\"row\":",f);word_matrix(f,&board.row[0][0],4,1024);
    fputs(",\n\"pal\":",f);words(f,board.pal,4096);
    fputs(",\n\"ram\":",f);words(f,board.ram,8192);
    fputs(",\n\"sprites\":",f);words(f,board.sprites,1024);
    fputs(",\n\"display\":",f);words(f,board.display,1024);
    fputs(",\n\"sounds\":[",f);for(unsigned i=0;i<board.sound_count;i++)fprintf(f,"%s%u",i?",":"",board.sounds[i]);
    fputs("]\n}\n",f);if(fclose(f)){perror(name);exit(2);}
}
static void collect_usage(void)
{
    for(unsigned plane=0;plane<4;plane++){
        unsigned chip=plane>>1,half=plane&1u,shift=half*8;
        if(!((board.ctrl[chip][5]>>shift)&0x80u))continue;
        unsigned small=(board.ctrl[chip][6]>>shift)&0x80u,bank=0;
        unsigned char *used=small?usage_chars:chip?usage_tiles2:usage_tiles1;
        if(chip && !small && !((board.ctrl[chip][7]>>shift)&0xf0u))bank=4096;
        for(unsigned i=0;i<2048;i++)used[(board.map[plane][i]&4095u)+bank]=1;
    }
    for(unsigned i=0;i<1024;i+=4){
        unsigned y=board.display[i],code=board.display[i+1],count=1u<<((y>>9)&3u);
        unsigned first=code&~(count-1u);
        for(unsigned col=0;col<=((y>>11)&1u);col++)for(unsigned row=0;row<count;row++)
            usage_sprites[(first-col*count+row)&16383u]=1;
    }
}
static void used_ids(FILE *f,const unsigned char *used,unsigned count)
{
    unsigned comma=0;fputc('[',f);
    for(unsigned i=0;i<count;i++)if(used[i]){fprintf(f,"%s%u",comma?",":"",i);comma=1;}
    fputc(']',f);
}
static void save_usage(const char *dir)
{
    FILE *f=open_output(dir,"usage.json");fprintf(f,"{\"frames\":%u,\"chars\":",board.ticks);
    used_ids(f,usage_chars,4096);fputs(",\"tiles1\":",f);used_ids(f,usage_tiles1,4096);
    fputs(",\"tiles2\":",f);used_ids(f,usage_tiles2,8192);fputs(",\"sprites1\":",f);
    used_ids(f,usage_sprites,16384);fputs("}\n",f);fclose(f);
}
static void save_profile(const char *dir)
{
    if(!instrumented)return;
    FILE *f=open_output(dir,"instruction_profile.json");
    const unsigned begins[3]={0,300,600},ends[3]={300,600,1200};
    fputs("{\"scope\":\"Dynamic original 68000 instructions; counts are not SH2 cycle costs\",\"windows\":[",f);
    for(unsigned slot=0;slot<3;slot++){
        fprintf(f,"%s{\"begin_tick\":%u,\"end_tick_exclusive\":%u,\"instructions\":%" PRIu64 ",\"opcode_high_nibble_counts\":[",slot?",":"",begins[slot],ends[slot],window_instructions[slot]);
        for(unsigned i=0;i<16;i++)fprintf(f,"%s%" PRIu64,i?",":"",window_families[slot][i]);
        fputs("],\"top_pc_counts\":[",f);
        for(unsigned n=0;n<40;n++){
            unsigned best=0;for(unsigned i=1;i<CN_PROGRAM_BYTES/2;i++)if(window_pc_hits[slot][i]>window_pc_hits[slot][best])best=i;
            if(!window_pc_hits[slot][best])break;
            fprintf(f,"%s[%u,%u]",n?",":"",best*2,window_pc_hits[slot][best]);window_pc_hits[slot][best]=0;
        }
        fputs("],\"top_opcode_counts\":[",f);
        for(unsigned n=0;n<40;n++){
            unsigned best=0;for(unsigned i=1;i<65536;i++)if(window_opcodes[slot][i]>window_opcodes[slot][best])best=i;
            if(!window_opcodes[slot][best])break;
            fprintf(f,"%s[%u,%u]",n?",":"",best,window_opcodes[slot][best]);window_opcodes[slot][best]=0;
        }
        fputs("]}",f);
    }
    fputs("]}\n",f);fclose(f);
}
static unsigned digest(void)
{
    BoardDevices devices;board_get_devices(&devices);
    uint32_t h=2166136261u;
#define HASH(v) do{uint32_t n=(uint32_t)(v);for(unsigned b=0;b<4;b++){h^=(n>>(24-8*b))&255u;h*=16777619u;}}while(0)
    for(unsigned i=0;i<8;i++){HASH(cpu.d_regs[i].l);HASH(cpu.a_regs[i].l);}
    HASH(cpu.pc);HASH(cpu.ppc);HASH(cpu.sr);HASH(cpu.ir);HASH(cpu.usp);HASH(cpu.ssp);
    HASH(cpu.irq_level);HASH(cpu.nmi_pending);HASH(cpu.stopped);HASH(cpu.trace_pending);
    HASH(cpu.exception_thrown);HASH(cpu.exception_depth);HASH(cpu.in_address_error);
    HASH(cpu.memory_callback_state);HASH(cpu.in_bus_error);HASH(cpu.fault_address);
    HASH(cpu.fault_pc);HASH(cpu.fault_ir);HASH(cpu.fault_ssw);HASH(cpu.fault_program_access);
    HASH(cpu.fault_valid);HASH(cpu.fault_pc_valid);HASH(cpu.fault_bus_word);
    HASH(cpu.fault_bus_word_valid);HASH(cpu.operand_program_space);HASH(cpu.group0_fault);
    HASH(cpu.fault_trap_active);HASH(cpu.model);HASH(cpu.vbr);HASH(cpu.sfc);HASH(cpu.dfc);
    HASH(cpu.target_cycles);HASH(cpu.cycles_remaining);
    HASH(board.ticks);HASH(board.dmas);HASH(board.wait_pc);HASH(board.pad);HASH(board.system);HASH(board.dip);
    HASH(board.sound_count);for(unsigned i=0;i<32;i++)HASH(board.sounds[i]);
    for(unsigned i=0;i<2;i++)for(unsigned j=0;j<8;j++)HASH(board.ctrl[i][j]);
    for(unsigned i=0;i<4;i++)for(unsigned j=0;j<2048;j++)HASH(board.map[i][j]);
    for(unsigned i=0;i<4;i++)for(unsigned j=0;j<1024;j++)HASH(board.row[i][j]);
    for(unsigned i=0;i<4096;i++)HASH(board.pal[i]);
    for(unsigned i=0;i<8192;i++)HASH(board.ram[i]);
    for(unsigned i=0;i<1024;i++){HASH(board.sprites[i]);HASH(board.display[i]);}
    for(unsigned i=0;i<2;i++)for(unsigned j=0;j<128;j++)HASH(devices.ram[i][j]);
    HASH(devices.xor_value);HASH(devices.nand_value);HASH(devices.bank);
    HASH(devices.latch_address);HASH(devices.latch_data);HASH(devices.latch_valid);
    HASH(devices.raster_line);HASH(devices.irq_control);HASH(devices.raster_pending);
    HASH(devices.vblank_pending);HASH(devices.in_vblank);HASH(devices.line_active);HASH(devices.line_start_cycles);
#undef HASH
    return h;
}
static void inputs(unsigned frame,int play,unsigned short *pad,unsigned short *system)
{
    *pad=0xffff;*system=0xfff7;
    if(!play)return;
    if(frame>=300 && frame<305)*system&=~1u;
    if(frame>=360 && frame<365)*pad&=~128u;
    if(frame>=480 && frame<1500){
        *pad&=~8u;
        if(frame%20<10)*pad&=~16u;
        if(frame%120>=80 && frame%120<90)*pad&=~32u;
    }
}
static void report(const char *dir,const char *scenario,double seconds,unsigned requested)
{
    FILE *f=open_output(dir,"report.json");
    fprintf(f,"{\n\"environment\":\"host C interpreter; timing is not Saturn performance\",\n\"scenario\":\"%s-v1\",\"requested_frames\":%u,\"completed_frames\":%u,\"nominal_68000_cycles\":%" PRIu64 ",\"host_wall_seconds\":%.6f,\n\"pc\":%u,\"sr\":%u,\"instructions\":%" PRIu64 ",\"dmas\":%u,\"final_state_fnv32\":\"%08x\",\n\"first_fault\":",scenario,requested,board.ticks,(uint64_t)board.ticks*CN_CYCLES_PER_FRAME,seconds,cpu.pc,cpu.sr,instructions,board.dmas,digest());
    if(first_fault.valid)fprintf(f,"{\"tick\":%u,\"vector\":%u,\"pc\":%u,\"ppc\":%u,\"ir\":%u,\"address\":%u,\"stack\":%u}",first_fault.tick,first_fault.vector,first_fault.pc,first_fault.ppc,first_fault.ir,first_fault.address,first_fault.stack);
    else fputs("null",f);
    fprintf(f,",\n\"state_digest\":\"fnv1a32-cpu-board-devices-v2\",\n\"instruction_and_exception_monitor\":%s,\"poll_fused_iterations\":%u",instrumented?"true":"false",board_poll_skipped_iterations);
    fputs(",\n\"native_fused_iterations\":[",f);
    /* Separate counters keep the board/snapshot digest ABI unchanged. */
    for(unsigned i=0;i<CN_NATIVE_BLOCK_COUNT;i++)fprintf(f,"%s%u",i?",":"",board_native_iterations[i]);
    fputc(']',f);
    fprintf(f,",\n\"native_routine_instructions\":%u",board_native_routine_instructions);
    fprintf(f,",\n\"slice_execution\":{\"executions\":%u,\"fallbacks\":%u}",
            board_slice_executions,board_slice_fallbacks);
    fputs(",\n\"exception_counts\":{",f);unsigned comma=0;
    for(unsigned i=0;i<256;i++)if(exceptions[i]){fprintf(f,"%s\"%u\":%" PRIu64,comma?",":"",i,exceptions[i]);comma=1;}
    fputs("},\n\"last_instruction_pcs\":[",f);
    unsigned trace_count=trace_pos<128?trace_pos:128;
    for(unsigned i=0;i<trace_count;i++)fprintf(f,"%s%u",i?",":"",last_pcs[(trace_pos-trace_count+i)&127u]);
    fputs("],\n\"hot_pc_counts\":[",f);
    for(unsigned k=0;k<20;k++){
        unsigned best=0;for(unsigned i=1;i<CN_PROGRAM_BYTES/2;i++)if(pc_hits[i]>pc_hits[best])best=i;
        if(!pc_hits[best])break;
        fprintf(f,"%s[%u,%u]",k?",":"",best*2,pc_hits[best]);pc_hits[best]=0;
    }
    fputs("]\n}\n",f);fclose(f);
}
extern unsigned board_native_hot_control_instructions;
static void scope_counters(void)
{
    printf("counter %u board_poll_skipped_iterations %u\n",board.ticks,board_poll_skipped_iterations);
    for(unsigned i=0;i<CN_NATIVE_BLOCK_COUNT;i++)printf("counter %u board_native_iterations[%u] %u\n",board.ticks,i,board_native_iterations[i]);
    printf("counter %u board_native_routine_instructions %u\n",board.ticks,board_native_routine_instructions);
    printf("counter %u board_native_sprite_driver_instructions %u\n",board.ticks,board_native_sprite_driver_instructions);
    for(unsigned i=0;i<CN_KERNEL_COUNT;i++)printf("counter %u board_native_kernel_instructions[%u] %u\n",board.ticks,i,board_native_kernel_instructions[i]);
    for(unsigned i=0;i<CN_FUNCTION_COUNT;i++)printf("counter %u board_native_function_instructions[%u] %u\n",board.ticks,i,board_native_function_instructions[i]);
    for(unsigned i=0;i<CN_FUNCTION_COUNT;i++)printf("counter %u board_native_function_entries[%u] %u\n",board.ticks,i,board_native_function_entries[i]);
    printf("counter %u board_native_objects_instructions %u\n",board.ticks,board_native_objects_instructions);
    printf("counter %u board_native_objects_entries %u\n",board.ticks,board_native_objects_entries);
    printf("counter %u board_native_objects_dispatches %u\n",board.ticks,board_native_objects_dispatches);
    printf("counter %u board_native_maps_instructions %u\n",board.ticks,board_native_maps_instructions);
    printf("counter %u board_native_maps_entries %u\n",board.ticks,board_native_maps_entries);
    printf("counter %u board_native_maps_dispatches %u\n",board.ticks,board_native_maps_dispatches);
    printf("counter %u board_native_velocity_instructions %u\n",board.ticks,board_native_velocity_instructions);
    printf("counter %u board_native_velocity_entries %u\n",board.ticks,board_native_velocity_entries);
    printf("counter %u board_native_velocity_dispatches %u\n",board.ticks,board_native_velocity_dispatches);
    printf("counter %u board_native_body_chains %u\n",board.ticks,board_native_body_chains);
    printf("counter %u board_native_body_links %u\n",board.ticks,board_native_body_links);
    printf("counter %u board_slice_executions %u\n",board.ticks,board_slice_executions);
    printf("counter %u board_slice_fallbacks %u\n",board.ticks,board_slice_fallbacks);
    printf("counter %u board_rom_bus_fetches %u\n",board.ticks,board_rom_bus_fetches);
    printf("counter %u board_native_hot_control_instructions %u\n",board.ticks,board_native_hot_control_instructions);
}
int main(int argc,char **argv)
{
    if(argc<4 || argc>6){fputs("Usage: host_runner maincpu.bin frames new-evidence-directory [attract|play] [quiet]\n",stderr);return 2;}
    char *end;unsigned long count=strtoul(argv[2],&end,10);
    if(*end || count>100000 || !count){fputs("Frames must be 1..100000\n",stderr);return 2;}
    const char *scenario=argc>=5?argv[4]:"play";
    if(strcmp(scenario,"play") && strcmp(scenario,"attract")){fputs("Unknown scenario\n",stderr);return 2;}
    if(argc==6){if(strcmp(argv[5],"quiet")){fputs("Only optional mode quiet is accepted\n",stderr);return 2;}instrumented=0;}
    FILE *rom=fopen(argv[1],"rb");if(!rom){perror(argv[1]);return 2;}
    size_t bytes=fread(program,1,sizeof(program),rom);int extra=fgetc(rom);fclose(rom);
    if(bytes!=sizeof(program) || extra!=EOF){fputs("maincpu.bin must be exactly 786432 bytes\n",stderr);return 2;}
    if(mkdir(argv[3],0777)){perror(argv[3]);return 2;}
    char snapdir[4096];join_path(snapdir,sizeof(snapdir),argv[3],"snapshots");
    if(mkdir(snapdir,0777)){perror(snapdir);return 2;}
    FILE *events=open_output(argv[3],"events.csv");
    fputs("frame,pad,system,pc,sr,cycles_remaining,irq,dmas,sound_commands,state_fnv32\n",events);
    board_reset(program,CN_DEFAULT_DIP);
    scope_counters();
    if(instrumented){cpu.instr_hook_cb=instruction;cpu.pc_changed_cb=changed_pc;}
    snapshot(snapdir);collect_usage();
    struct timespec start,finish;clock_gettime(CLOCK_MONOTONIC,&start);
    for(unsigned frame=0;frame<count;frame++){
        unsigned short pad,system;inputs(frame,!strcmp(scenario,"play"),&pad,&system);board_step(pad,system);collect_usage();
        fprintf(events,"%u,%04x,%04x,%06x,%04x,%d,%d,%u,\"",board.ticks,pad,system,cpu.pc,cpu.sr,cpu.cycles_remaining,cpu.irq_level,board.dmas);
        for(unsigned i=0;i<board.sound_count;i++)fprintf(events,"%s%02x",i?" ":"",board.sounds[i]);
        fprintf(events,"\",%08x\n",digest());
        if(board.ticks%60==0 || board.ticks==count || first_fault.valid)snapshot(snapdir);
        if(board.ticks==300 || board.ticks==360 || board.ticks==600 || board.ticks==1200)scope_counters();
        if(board.ticks%300==0){printf("tick %u PC %06x SR %04x DMA %u instructions %" PRIu64 "\n",board.ticks,cpu.pc,cpu.sr,board.dmas,instructions);fflush(stdout);}
        if(first_fault.valid)break;
    }
    clock_gettime(CLOCK_MONOTONIC,&finish);fclose(events);save_usage(argv[3]);
    double seconds=(double)(finish.tv_sec-start.tv_sec)+(finish.tv_nsec-start.tv_nsec)/1e9;
    report(argv[3],scenario,seconds,(unsigned)count);
    save_profile(argv[3]);
    printf("completed %u ticks; PC %06x SR %04x DMA %u; fault monitor %s, first fault %u; %.3f seconds on host\n",board.ticks,cpu.pc,cpu.sr,board.dmas,instrumented?"enabled":"disabled",first_fault.valid,seconds);
    return first_fault.valid?1:0;
}
