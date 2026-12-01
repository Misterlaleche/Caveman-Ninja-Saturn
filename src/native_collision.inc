/* R11 original-ROM collision functions. Each transaction ends at an original
 * instruction boundary. Geometry is evaluated once per pair; response writes
 * are staged until operands, stack, and the final-instruction budget pass. */
static u8 native_collision_valid;
static void prepare_native_collision(void)
{
    static const u8 bytes[]={
        0x3e,0x08,0x08,0x39,0x00,0x00,0x00,0x18,0x4d,0x27,0x67,0x08,0x08,0x07,0x00,0x07,
        0x66,0x0a,0x4e,0x75,0x08,0x07,0x00,0x07,0x67,0x02,0x4e,0x75,0x43,0xf9,0x00,0x18,
        0x4e,0x16,0x74,0x09,0x08,0x11,0x00,0x07,0x67,0x32,0x08,0x28,0x00,0x07,0x00,0x25,
        0x66,0x2a,0x08,0x29,0x00,0x07,0x00,0x25,0x66,0x22,0x08,0x28,0x00,0x07,0x00,0x21,
        0x67,0x1a,0x08,0x29,0x00,0x07,0x00,0x21,0x67,0x12,0x4a,0x68,0x00,0x34,0x66,0x16,
        0x4a,0x69,0x00,0x34,0x66,0x26,0x4e,0xba,0x01,0x42,0x4e,0x71,0x43,0xe9,0x00,0x80,
        0x51,0xca,0xff,0xc2,0x4e,0x75,0x08,0xe8,0x00,0x06,0x00,0x25,0x67,0x02,0x60,0xe0,
        0x55,0x68,0x00,0x34,0x6a,0x04,0x42,0x68,0x00,0x34,0x60,0xd4,0x08,0xe9,0x00,0x06,
        0x00,0x25,0x67,0x02,0x60,0xd0,0x55,0x69,0x00,0x34,0x6a,0x04,0x42,0x69,0x00,0x34,
        0x60,0xc4,0x4e,0xba,0x00,0x42,0x4e,0x71,0x65,0x02,0x4e,0x75,0x70,0x00,0x72,0x00,
        0x10,0x2a,0x00,0x01,0x12,0x2b,0x00,0x01,0x28,0x4b,0x54,0x8a,0x54,0x8b,0x4e,0xba,
        0x00,0x5a,0x4e,0x71,0x64,0x02,0x4e,0x75,0x47,0xeb,0x00,0x0a,0x51,0xc9,0xff,0xf0,
        0x47,0xec,0x00,0x02,0x72,0x00,0x12,0x2c,0x00,0x01,0x45,0xea,0x00,0x0a,0x51,0xc8,
        0xff,0xde,0x70,0x00,0x4e,0x75,0x4b,0xf9,0x00,0x0a,0x30,0x62,0x38,0x29,0x00,0x0a,
        0x98,0x68,0x00,0x0a,0x6a,0x02,0x44,0x44,0x26,0x4d,0xd7,0xe9,0x00,0x3c,0x26,0x53,
        0x7a,0x00,0x1a,0x13,0x67,0x12,0x24,0x4d,0xd5,0xe8,0x00,0x3c,0x24,0x52,0x7c,0x00,
        0x1c,0x12,0x67,0x04,0xda,0x46,0x98,0x45,0x4e,0x75,0x36,0x12,0x38,0x13,0x3a,0x04,
        0xe0,0x4c,0xe1,0x4d,0x1a,0x04,0xca,0x43,0x66,0x02,0x4e,0x75,0x38,0x28,0x00,0x0a,
        0x36,0x2a,0x00,0x04,0x08,0x10,0x00,0x06,0x67,0x02,0x44,0x43,0xd6,0x44,0x3a,0x29,
        0x00,0x0a,0x38,0x2b,0x00,0x04,0x08,0x11,0x00,0x06,0x67,0x02,0x44,0x44,0xd8,0x45,
        0x7a,0x00,0x7c,0x00,0x1a,0x2a,0x00,0x08,0x1c,0x2b,0x00,0x08,0xb8,0x43,0x65,0x0c,
        0xd6,0x45,0x98,0x46,0xb8,0x43,0x64,0x00,0x00,0x40,0x60,0x0a,0x96,0x45,0xd8,0x46,
        0xb6,0x44,0x64,0x00,0x00,0x34,0x38,0x28,0x00,0x12,0x36,0x2a,0x00,0x06,0xd6,0x44,
        0x3a,0x29,0x00,0x12,0x38,0x2b,0x00,0x06,0xd8,0x45,0x7a,0x00,0x7c,0x00,0x1a,0x2a,
        0x00,0x09,0x1c,0x2b,0x00,0x09,0xb8,0x43,0x65,0x08,0xd6,0x45,0x98,0x46,0xb8,0x43,
        0x60,0x06,0x96,0x45,0xd8,0x46,0xb6,0x44,0x4e,0x75,0x4e,0xba,0xfe,0xf6,0x65,0x02,
        0x4e,0x75,0x36,0x12,0x38,0x13,0x3a,0x04,0xe0,0x4c,0xe1,0x4d,0x1a,0x04,0xca,0x43,
        0x67,0x00,0x00,0xc0,0x1c,0x05,0x4e,0xba,0x00,0xdc,0x4e,0x71,0x11,0x47,0x00,0x27,
        0x13,0x47,0x00,0x26,0xe0,0x4d,0x3c,0x05,0x4e,0xba,0x00,0xca,0x4e,0x71,0x11,0x47,
        0x00,0x26,0x13,0x47,0x00,0x27,0x08,0xe9,0x00,0x07,0x00,0x25,0x08,0xe8,0x00,0x07,
        0x00,0x25,0x13,0x68,0x00,0x03,0x00,0x24,0x11,0x69,0x00,0x03,0x00,0x24,0x3e,0x28,
        0x00,0x0a,0x9e,0x69,0x00,0x0a,0x02,0x47,0x80,0x00,0xe3,0x5f,0x8f,0x28,0x00,0x25,
        0x08,0x47,0x00,0x00,0x8f,0x29,0x00,0x25,0x4a,0x69,0x00,0x34,0x67,0x10,0x42,0x29,
        0x00,0x26,0x4a,0x68,0x00,0x34,0x67,0x5c,0x42,0x28,0x00,0x26,0x60,0x54,0x4a,0x68,
        0x00,0x34,0x67,0x06,0x42,0x28,0x00,0x26,0x60,0x16,0x08,0x28,0x00,0x00,0x00,0x26,
        0x67,0x0e,0x3c,0x2b,0x00,0x02,0x9d,0x68,0x00,0x36,0x6a,0x04,0x42,0x68,0x00,0x36,
        0x08,0x29,0x00,0x00,0x00,0x26,0x67,0x2a,0x3e,0x2a,0x00,0x02,0x67,0x24,0x4d,0xfa,
        0x00,0x3c,0x4e,0x71,0x3c,0x39,0x00,0x18,0x4d,0x68,0x3c,0x36,0x60,0x00,0xde,0x46,
        0x0c,0x47,0x00,0x01,0x6c,0x02,0x7e,0x01,0x9f,0x69,0x00,0x36,0x6a,0x04,0x42,0x69,
        0x00,0x36,0x4e,0x75,0x08,0x28,0x00,0x00,0x00,0x26,0x67,0xc4,0x3c,0x2b,0x00,0x02,
        0x9d,0x68,0x00,0x36,0x6a,0xba,0x42,0x68,0x00,0x36,0x4e,0x75,0x00,0x00,0xff,0xff,
        0x00,0x01,0x00,0x02,0x02,0x46,0x00,0xff,0x67,0x26,0x02,0x46,0x00,0x0f,0xe3,0x4e,
        0x4d,0xfa,0x00,0x22,0x4e,0x71,0x3e,0x36,0x60,0x00,0x66,0x12,0x3c,0x05,0x02,0x46,
        0x00,0xf0,0xe6,0x4e,0x4d,0xfa,0x00,0x1a,0x4e,0x71,0x3e,0x36,0x60,0x00,0x4e,0x75,
        0x7e,0x00,0x4e,0x75,
    };
    native_collision_valid=memcmp(program+0x11e20u,bytes,sizeof(bytes))==0;
}

typedef struct {u32 address,value;unsigned size;} CollisionWrite;
typedef struct {
    M68kRegister d[8],a[8];
    u16 sr,ir;
    u32 pc,ppc,fault;
    int valid,cycles,last;
    unsigned retired,entries,writes,rejected;
    CollisionWrite write[16];
} CollisionPhase;

static inline void collision_logic(CollisionPhase *p,u32 value,u32 sign)
{
    p->sr=(u16)((p->sr&~15u)|(value?0u:4u)|((value&sign)?8u:0u));
}
static inline void collision_word_flags(CollisionPhase *p,u16 source,u16 dest,
                                       u16 result,int subtract,int keepx)
{
    unsigned carry=subtract?(source>dest):(result<dest);
    unsigned overflow=((subtract?(source^dest):~(source^dest))&
                       (result^dest)&0x8000u)!=0;
    unsigned flags=(carry?1u:0u)|(overflow?2u:0u)|
        (result?0u:4u)|((result&0x8000u)?8u:0u);
    p->sr=(u16)((p->sr&~(keepx?15u:31u))|flags|(!keepx&&carry?16u:0u));
}
static inline void collision_bit(CollisionPhase *p,u32 value,u32 bit)
{p->sr=(u16)((p->sr&~4u)|((value&bit)?0u:4u));}
static inline void collision_charge(CollisionPhase *p,unsigned instructions,int cycles)
{p->retired+=instructions;p->cycles+=cycles;}
static inline void collision_end(CollisionPhase *p,u32 pc,u32 ppc,u16 ir,
                                 u32 fault,int valid,int last)
{p->pc=pc;p->ppc=ppc;p->ir=ir;p->fault=fault;p->valid=valid;p->last=last;}
static inline int collision_record(u32 address)
{return !(address&1u) && address-0x184000u<=0x4000u-0x40u;}
static inline int collision_objects(const CollisionPhase *p,int separate)
{
    u32 a=p->a[0].l,b=p->a[1].l;
    return collision_record(a) && collision_record(b) &&
        (!separate || a+0x40u<=b || b+0x40u<=a);
}
static inline int collision_rom(u32 address,unsigned size)
{return !(address&1u) && address<=CN_PROGRAM_BYTES-size;}
static inline int collision_stack(const CollisionPhase *p)
{
    u32 s=p->a[7].l-4u;
    if((s&1u) || s-0x184000u>0x4000u-8u)return 0;
    for(unsigned i=0;i<2;i++){
        u32 a=p->a[i].l;
        if(a<s+8u && s<a+0x40u)return 0;
    }
    return 1;
}
static inline void collision_store(CollisionPhase *p,u32 address,unsigned size,u32 value)
{
    /* The longest publish/damage path uses twelve entries. Keep the bound
     * checked so future response changes cannot turn preflight into a write. */
    if(p->writes==sizeof(p->write)/sizeof(*p->write)){p->rejected=1;return;}
    p->write[p->writes++]=(CollisionWrite){address,value,size};
}
/* A response can read a fixed RAM field that aliases a previous object write.
 * Overlay the tiny ordered write set instead of hoisting those reads. */
static u32 collision_load(const CollisionPhase *p,u32 address,unsigned size)
{
    u32 value=native_read(address,size);
    for(unsigned i=0;i<p->writes;i++){
        const CollisionWrite *w=&p->write[i];
        if(address>=w->address+w->size || w->address>=address+size)continue;
        for(unsigned j=0;j<size;j++){
            u32 byte=address+j;
            if(byte>=w->address && byte<w->address+w->size){
                unsigned shift=(size-1u-j)*8u;
                unsigned source=(w->size-1u-(byte-w->address))*8u;
                value=(value&~(255u<<shift))|(((w->value>>source)&255u)<<shift);
            }
        }
    }
    return value;
}
static int collision_return(CollisionPhase *p,u32 rts)
{
    u32 s=p->a[7].l;
    if(!native_memory_ok(s,4,0))return 0;
    u32 target=collision_load(p,s,4);
    if(target&1u)return 0;
    p->a[7].l=s+4u;collision_charge(p,1,16);
    collision_end(p,target,rts,0x4e75u,p->fault,0,16);
    return 1;
}
static int collision_call(CollisionPhase *p,u32 call,u32 target)
{
    u32 s=p->a[7].l-4u;
    if(!native_memory_ok(s,4,1))return 0;
    collision_store(p,s,4,call+4u);p->a[7].l=s;
    collision_charge(p,1,18);
    collision_end(p,target,call,0x4ebau,call+2u,1,18);
    return 1;
}

/* Full 0x11ef6 broad-phase body, including its logical final RTS. A caller
 * fusing the JSR retains A7 and stages its physical return-address write. */
static int collision_broad(CollisionPhase *p)
{
    if(!collision_objects(p,0))return 0;
    u16 x0=(u16)native_read(p->a[0].l+10u,2);
    u16 x1=(u16)native_read(p->a[1].l+10u,2);
    u16 distance=(u16)(x1-x0);
    unsigned negative=(distance&0x8000u)!=0;
    u32 offset=native_read(p->a[1].l+0x3cu,4);
    if(offset>CN_PROGRAM_BYTES-4u-0xa3062u || (offset&1u))return 0;
    u32 box1=native_read(0xa3062u+offset,4);
    if(box1>=CN_PROGRAM_BYTES)return 0;
    u32 radius1=native_read(box1,1),box0=0,radius0=0;
    if(radius1){
        offset=native_read(p->a[0].l+0x3cu,4);
        if(offset>CN_PROGRAM_BYTES-4u-0xa3062u || (offset&1u))return 0;
        box0=native_read(0xa3062u+offset,4);
        if(box0>=CN_PROGRAM_BYTES)return 0;
        radius0=native_read(box0,1);
    }
    collision_word_flags(p,x0,x1,distance,1,0);
    if(negative){u16 before=distance;distance=(u16)-distance;
        collision_word_flags(p,before,0,distance,1,0);}
    p->a[5].l=0xa3062u;p->a[3].l=box1;
    p->d[4].w=distance;p->d[5].l=radius1;
    unsigned count=11u+negative;int cost=118+2*(int)negative;
    u32 fault=0x11f14u;
    collision_logic(p,radius1,0x80u);
    if(radius1){
        p->a[2].l=box0;p->d[6].l=radius0;
        count+=6;cost+=54;fault=0x11f22u;
        collision_logic(p,radius0,0x80u);
        if(radius0){
            p->d[5].w=(u16)(radius1+radius0);
            p->d[4].w=(u16)(distance-p->d[5].w);
            collision_word_flags(p,p->d[5].w,distance,p->d[4].w,1,0);
            count+=2;cost+=6;
        }
    }
    collision_charge(p,count,cost);++p->entries;
    collision_end(p,0,0x11f28u,0x4e75u,fault,0,16);
    return 1;
}

/* Strict wrapped-word overlap. Preserve both scratch-register high halves
 * and the X from the final bound construction, independently of final CMP. */
static int collision_box(CollisionPhase *p)
{
    if(!collision_objects(p,0) || !collision_rom(p->a[2].l,10) ||
       !collision_rom(p->a[3].l,10))return 0;
    u32 b0=p->a[2].l,b1=p->a[3].l,a0=p->a[0].l,a1=p->a[1].l;
    u16 m0=(u16)native_read(b0,2),m1=(u16)native_read(b1,2);
    u16 mask=(u16)(((m1>>8)|(m1<<8))&m0);
    p->d[3].w=m0;p->d[4].w=m1>>8;p->d[5].w=mask;
    p->sr=(u16)((p->sr&~16u)|((m1&0x100u)?16u:0u));
    collision_logic(p,mask,0x8000u);
    ++p->entries;
    if(!mask){
        collision_charge(p,9,96);
        collision_end(p,0,0x11f3au,0x4e75u,0x11f2eu,0,16);return 1;
    }
    u16 off0=(u16)native_read(b0+4u,2),off1=(u16)native_read(b1+4u,2);
    unsigned facing0=(native_read(a0,1)&0x40u)!=0;
    unsigned facing1=(native_read(a1,1)&0x40u)!=0;
    if(facing0)off0=(u16)-off0;
    if(facing1)off1=(u16)-off1;
    u16 c0=(u16)(native_read(a0+10u,2)+off0);
    u16 c1=(u16)(native_read(a1+10u,2)+off1);
    u16 w0=(u16)native_read(b0+8u,1),w1=(u16)native_read(b1+8u,1);
    int xlow=c1<c0;
    u16 d3=(u16)(xlow?c0-w0:c0+w0);
    u16 d4=(u16)(xlow?c1+w1:c1-w1);
    collision_word_flags(p,w1,c1,d4,!xlow,0);
    collision_word_flags(p,xlow?d4:d3,xlow?d3:d4,
                         (u16)(xlow?d3-d4:d4-d3),1,1);
    p->d[3].w=d3;p->d[4].w=d4;p->d[5].l=w0;p->d[6].l=w1;
    unsigned faces=facing0+facing1;
    if(!(p->sr&1u)){
        collision_charge(p,29u+faces,264+2*xlow+2*(int)faces);
        collision_end(p,0,0x11fb8u,0x4e75u,0x11f6au,0,16);return 1;
    }
    c0=(u16)(native_read(a0+18u,2)+native_read(b0+6u,2));
    c1=(u16)(native_read(a1+18u,2)+native_read(b1+6u,2));
    w0=(u16)native_read(b0+9u,1);w1=(u16)native_read(b1+9u,1);
    int ylow=c1<c0;
    d3=(u16)(ylow?c0-w0:c0+w0);d4=(u16)(ylow?c1+w1:c1-w1);
    collision_word_flags(p,w1,c1,d4,!ylow,0);
    collision_word_flags(p,ylow?d4:d3,ylow?d3:d4,
                         (u16)(ylow?d3-d4:d4-d3),1,1);
    p->d[3].w=d3;p->d[4].w=d4;p->d[5].l=w0;p->d[6].l=w1;
    collision_charge(p,46u+faces-(unsigned)xlow-(unsigned)ylow,
                     398-8*xlow-8*ylow+2*(int)faces);
    collision_end(p,0,0x11fb8u,0x4e75u,0x11fa4u,0,16);
    return 1;
}

static void collision_mask_response(CollisionPhase *p)
{
    u16 input=p->d[6].w&255u;p->d[6].w=input;
    ++p->entries;
    if(!input){
        p->d[7].l=0;collision_logic(p,0,0x8000u);
        collision_charge(p,4,38);
        collision_end(p,0,0x120e2u,0x4e75u,p->fault,0,16);return;
    }
    p->d[6].w=(u16)((input&15u)<<1);p->a[6].l=0x120e4u;
    p->d[7].w=(u16)native_read(p->a[6].l+p->d[6].w,2);
    p->sr&=(u16)~16u;collision_logic(p,p->d[7].w,0x8000u);
    if(p->d[7].w){
        collision_charge(p,9,84);
        collision_end(p,0,0x120deu,0x4e75u,0x120c8u,0,16);return;
    }
    p->d[6].w=(p->d[5].w&0xf0u)>>3;p->a[6].l=0x120f0u;
    p->d[7].w=(u16)native_read(p->a[6].l+p->d[6].w,2);
    collision_logic(p,p->d[7].w,0x8000u);
    collision_charge(p,15,132);
    collision_end(p,0,0x120deu,0x4e75u,0x120dcu,0,16);
}

static int collision_leaf(CollisionPhase *p,unsigned which)
{
    u32 stack=p->a[7].l;
    if(!native_memory_ok(stack,4,0))return 0;
    u32 target=native_read(stack,4);
    if(target&1u)return 0;
    if(which==0){if(!collision_broad(p))return 0;}
    else if(which==1){if(!collision_box(p))return 0;}
    else collision_mask_response(p);
    p->a[7].l+=4u;p->pc=target;return 1;
}

static int collision_pairs(CollisionPhase *p,u32 entry)
{
    switch(entry){
    case 0x11eb2u:
        if(!collision_stack(p))return 0;
        collision_store(p,p->a[7].l-4u,4,0x11eb6u);
        collision_charge(p,1,18);++p->entries;
        if(!collision_broad(p))return 0;
        /* fall through */
    case 0x11eb6u:collision_charge(p,1,4);goto broad_branch;
    case 0x11eb8u:goto broad_branch;
    case 0x11ebcu:goto headers;
    case 0x11eceu:
        if(!collision_stack(p))return 0;
        collision_store(p,p->a[7].l-4u,4,0x11ed2u);
        collision_charge(p,1,18);
        if(!collision_box(p))return 0;
        /* fall through */
    case 0x11ed2u:collision_charge(p,1,4);goto pair_branch;
    case 0x11ed4u:goto pair_branch;
    case 0x11ed8u:goto next_box;
    case 0x11edcu:goto column_counter;
    case 0x11ee0u:goto next_row;
    case 0x11eeeu:goto row_counter;
    default:return 0;
    }
broad_branch:
    collision_charge(p,1,(p->sr&1u)?10:8);
    if(!(p->sr&1u))return collision_return(p,0x11ebau);
headers:
    if(!collision_rom(p->a[2].l,2) || !collision_rom(p->a[3].l,2))return 0;
    p->d[0].l=native_read(p->a[2].l+1u,1);
    p->d[1].l=native_read(p->a[3].l+1u,1);
    p->a[4].l=p->a[3].l;p->a[2].l+=2;p->a[3].l+=2;
    collision_logic(p,p->d[1].l,0x80u);collision_charge(p,7,52);
    collision_end(p,0x11eceu,0x11eccu,0x548bu,0x11ec6u,0,8);return 1;
pair_branch:
    collision_charge(p,1,(p->sr&1u)?8:10);
    if(p->sr&1u)return collision_return(p,0x11ed6u);
next_box:
    p->a[3].l+=10u;collision_charge(p,1,8);p->fault=0x11edau;
column_counter:
    --p->d[1].w;
    collision_charge(p,1,p->d[1].w==0xffffu?14:10);
    if(p->d[1].w!=0xffffu){
        collision_end(p,0x11eceu,0x11edcu,0x51c9u,p->fault,0,10);return 1;
    }
next_row:
    if(!collision_rom(p->a[4].l,2))return 0;
    p->a[3].l=p->a[4].l+2u;p->d[1].l=native_read(p->a[4].l+1u,1);
    p->a[2].l+=10u;collision_logic(p,p->d[1].l,0x80u);
    collision_charge(p,4,32);p->fault=0x11eecu;
row_counter:
    --p->d[0].w;collision_charge(p,1,p->d[0].w==0xffffu?14:10);
    if(p->d[0].w!=0xffffu){
        collision_end(p,0x11eceu,0x11eeeu,0x51c8u,p->fault,0,10);return 1;
    }
    p->d[0].l=0;collision_logic(p,0,0x80000000u);collision_charge(p,1,4);
    return collision_return(p,0x11ef4u);
}

static int collision_outer(CollisionPhase *p,u32 entry)
{
    u32 a0=p->a[0].l,a1=p->a[1].l;
    if(entry==0x11e20u){
        unsigned bit=(a0&0x80u)!=0;
        unsigned alternate=native_read(0x184d27u,1)&1u;
        p->d[7].w=(u16)a0;collision_logic(p,p->d[7].w,0x8000u);
        collision_bit(p,bit,1);++p->entries;
        collision_charge(p,5,4+20+(alternate?8:10)+10+((bit==alternate)?10:8));
        p->fault=0x11e2au;
        if(bit!=alternate)return collision_return(p,alternate?0x11e32u:0x11e3au);
        p->a[1].l=0x184e16u;p->d[2].l=9;
        collision_logic(p,9,0x80000000u);collision_charge(p,2,16);
        collision_end(p,0x11e44u,0x11e42u,0x7409u,0x11e42u,0,4);return 1;
    }
    if(entry==0x11e7au){collision_charge(p,1,4);goto advance;}
    if(entry==0x11e7cu)goto advance;
    if(entry==0x11e80u)goto counter;
    if(entry==0x11e84u)return collision_return(p,entry);
    if(!collision_objects(p,1))return 0;
    switch(entry){
    case 0x11e44u:
        if(!(native_read(a1,1)&0x80u))return 0; /* R10 owns inactive slots. */
        collision_bit(p,0x80u,0x80u);collision_charge(p,2,20);
        /* fall through */
    case 0x11e4au:
        collision_bit(p,collision_load(p,a0+0x25u,1),0x80u);
        collision_charge(p,2,(p->sr&4u)?24:26);p->fault=0x11e4eu;
        if(!(p->sr&4u))goto advance;
        /* fall through */
    case 0x11e52u:
        collision_bit(p,collision_load(p,a1+0x25u,1),0x80u);
        collision_charge(p,2,(p->sr&4u)?24:26);p->fault=0x11e56u;
        if(!(p->sr&4u))goto advance;
        /* fall through */
    case 0x11e5au:
        collision_bit(p,collision_load(p,a0+0x21u,1),0x80u);
        collision_charge(p,2,(p->sr&4u)?26:24);p->fault=0x11e5eu;
        if(p->sr&4u)goto advance;
        /* fall through */
    case 0x11e62u:
        collision_bit(p,collision_load(p,a1+0x21u,1),0x80u);
        collision_charge(p,2,(p->sr&4u)?26:24);p->fault=0x11e66u;
        if(p->sr&4u)goto advance;
        /* fall through */
    case 0x11e6au:goto timer0;
    case 0x11e70u:goto timer1;
    case 0x11e76u:goto response;
    case 0x11e86u:goto decay0;
    case 0x11e9cu:goto decay1;
    default:return 0;
    }
timer0:
    collision_logic(p,collision_load(p,a0+0x34u,2),0x8000u);
    collision_charge(p,2,(p->sr&4u)?20:22);p->fault=0x11e6cu;
    if(p->sr&4u)goto timer1;
decay0:;
    u32 mark0=collision_load(p,a0+0x25u,1);
    collision_store(p,a0+0x25u,1,mark0|0x40u);collision_bit(p,mark0,0x40u);
    if(mark0&0x40u)collision_charge(p,3,38);
    else{
        u16 old=(u16)collision_load(p,a0+0x34u,2),value=(u16)(old-2u);
        collision_word_flags(p,2,old,value,1,0);
        collision_store(p,a0+0x34u,2,value);collision_charge(p,5,66);
        if(value&0x8000u){
            collision_store(p,a0+0x34u,2,0);collision_logic(p,0,0x8000u);
            collision_charge(p,1,14);
        }
        p->fault=(value&0x8000u)?0x11e98u:0x11e92u;
    }
timer1:
    collision_logic(p,collision_load(p,a1+0x34u,2),0x8000u);
    collision_charge(p,2,(p->sr&4u)?20:22);p->fault=0x11e72u;
    if(p->sr&4u)goto response;
decay1:;
    u32 mark1=collision_load(p,a1+0x25u,1);
    collision_store(p,a1+0x25u,1,mark1|0x40u);collision_bit(p,mark1,0x40u);
    if(mark1&0x40u)collision_charge(p,3,38);
    else{
        u16 old=(u16)collision_load(p,a1+0x34u,2),value=(u16)(old-2u);
        collision_word_flags(p,2,old,value,1,0);
        collision_store(p,a1+0x34u,2,value);collision_charge(p,5,66);
        if(value&0x8000u){
            collision_store(p,a1+0x34u,2,0);collision_logic(p,0,0x8000u);
            collision_charge(p,1,14);
        }
        p->fault=(value&0x8000u)?0x11eaeu:0x11ea8u;
    }
response:
    if(!collision_stack(p))return 0;
    return collision_call(p,0x11e76u,0x11fbau);
advance:
    p->a[1].l+=128u;collision_charge(p,1,8);p->fault=0x11e7eu;
counter:
    --p->d[2].w;collision_charge(p,1,p->d[2].w==0xffffu?14:10);
    if(p->d[2].w==0xffffu)return collision_return(p,0x11e84u);
    collision_end(p,0x11e44u,0x11e80u,0x51cau,p->fault,0,10);return 1;
}

static int collision_contact(CollisionPhase *p,u32 entry)
{
    u32 a0=p->a[0].l,a1=p->a[1].l;
    if(entry==0x11fbau){++p->entries;return collision_call(p,entry,0x11eb2u);}
    if(entry==0x11fbeu){
        collision_charge(p,1,(p->sr&1u)?10:8);
        if(!(p->sr&1u))return collision_return(p,0x11fc0u);
        entry=0x11fc2u;
    }
    if(entry==0x12092u || entry==0x120aau)return collision_return(p,entry);
    if(!collision_objects(p,1) || !collision_stack(p))return 0;
    switch(entry){
    case 0x11fc2u:{
        if(!collision_rom(p->a[2].l,2) || !collision_rom(p->a[3].l,2))return 0;
        u16 m0=(u16)native_read(p->a[2].l,2),m1=(u16)native_read(p->a[3].l,2);
        p->d[3].w=m0;p->d[4].w=m1>>8;
        p->d[5].w=(u16)(((m1>>8)|(m1<<8))&m0);
        p->sr=(u16)((p->sr&~16u)|((m1&0x100u)?16u:0u));
        collision_logic(p,p->d[5].w,0x8000u);
        collision_charge(p,8,p->d[5].w?84:82);p->fault=0x11fc6u;
        if(!p->d[5].w)return collision_return(p,0x12092u);
    }
        /* fall through */
    case 0x11fd4u:
        p->d[6].l=(p->d[6].l&~255u)|(p->d[5].l&255u);collision_charge(p,1,4);
        /* fall through */
    case 0x11fd6u:
        collision_store(p,p->a[7].l-4u,4,0x11fdau);collision_charge(p,1,18);
        p->fault=0x11fd8u;collision_mask_response(p);
        /* fall through */
    case 0x11fdau:
        collision_charge(p,1,4);
        collision_store(p,a0+0x27u,1,(p->d[7].l&255u));
        collision_store(p,a1+0x26u,1,(p->d[7].l&255u));
        collision_logic(p,(p->d[7].l&255u),0x80u);collision_charge(p,2,24);
        collision_end(p,0x11fe4u,0x11fe0u,0x1347u,0x11fe4u,1,12);return 1;
    case 0x11fe4u:{
        unsigned carry=(p->d[5].w>>7)&1u;p->d[5].w>>=8;
        p->sr=(u16)((p->sr&~31u)|(carry?17u:0u)|(p->d[5].w?0u:4u));
        collision_charge(p,1,22);
    }
        /* fall through */
    case 0x11fe6u:
        p->d[6].w=p->d[5].w;collision_logic(p,p->d[6].w,0x8000u);
        collision_charge(p,1,4);
        /* fall through */
    case 0x11fe8u:
        collision_store(p,p->a[7].l-4u,4,0x11fecu);collision_charge(p,1,18);
        p->fault=0x11feau;collision_mask_response(p);collision_charge(p,1,4);
        collision_end(p,0x11feeu,0x11fecu,0x4e71u,p->fault,0,4);return 1;
    case 0x11fecu:collision_charge(p,1,4);goto publish;
    case 0x11feeu:goto publish;
    case 0x12028u:goto timers;
    case 0x1203eu:goto timer0;
    case 0x1204au:goto damage0;
    case 0x12060u:goto damage1;
    case 0x12094u:goto special_damage0;
    default:return 0;
    }
publish:
    collision_store(p,a0+0x26u,1,(p->d[7].l&255u));
    collision_store(p,a1+0x27u,1,(p->d[7].l&255u));
    collision_store(p,a1+0x25u,1,collision_load(p,a1+0x25u,1)|0x80u);
    collision_store(p,a0+0x25u,1,collision_load(p,a0+0x25u,1)|0x80u);
    collision_store(p,a1+0x24u,1,collision_load(p,a0+3u,1));
    collision_store(p,a0+0x24u,1,collision_load(p,a1+3u,1));
    {
        u16 x0=(u16)collision_load(p,a0+10u,2),x1=(u16)collision_load(p,a1+10u,2);
        u16 delta=(u16)(x0-x1);collision_word_flags(p,x1,x0,delta,1,0);
        p->d[7].w=(delta>>15)&1u;
        collision_store(p,a0+0x25u,1,collision_load(p,a0+0x25u,1)|(p->d[7].l&255u));
        p->d[7].l^=1u;
        u32 flags=collision_load(p,a1+0x25u,1)|(p->d[7].l&255u);
        collision_store(p,a1+0x25u,1,flags);collision_logic(p,flags,0x80u);
    }
    collision_charge(p,13,186);p->fault=0x12026u;
timers:
    collision_logic(p,collision_load(p,a1+0x34u,2),0x8000u);
    collision_charge(p,2,(p->sr&4u)?22:20);p->fault=0x1202au;
    if(p->sr&4u)goto timer0;
    collision_store(p,a1+0x26u,1,0);
    collision_logic(p,collision_load(p,a0+0x34u,2),0x8000u);
    collision_charge(p,3,(p->sr&4u)?38:36);p->fault=0x12034u;
    if(p->sr&4u)goto special_damage0;
    collision_store(p,a0+0x26u,1,0);collision_logic(p,0,0x80u);
    collision_charge(p,2,26);p->fault=0x1203au;
    return collision_return(p,0x12092u);
timer0:
    collision_logic(p,collision_load(p,a0+0x34u,2),0x8000u);
    collision_charge(p,2,(p->sr&4u)?22:20);p->fault=0x12040u;
    if(p->sr&4u)goto damage0;
    collision_store(p,a0+0x26u,1,0);collision_logic(p,0,0x80u);
    collision_charge(p,2,26);p->fault=0x12046u;goto damage1;
damage0:
    collision_bit(p,collision_load(p,a0+0x26u,1),1);
    collision_charge(p,2,(p->sr&4u)?26:24);p->fault=0x1204eu;
    if(p->sr&4u)goto damage1;
    if(!collision_rom(p->a[3].l,4))return 0;
    p->d[6].w=(u16)native_read(p->a[3].l+2u,2);
    {
        u16 health=(u16)collision_load(p,a0+0x36u,2),value=(u16)(health-p->d[6].w);
        collision_word_flags(p,p->d[6].w,health,value,1,0);
        collision_store(p,a0+0x36u,2,value);collision_charge(p,3,38);p->fault=0x12058u;
        if(value&0x8000u){collision_store(p,a0+0x36u,2,0);
            collision_logic(p,0,0x8000u);collision_charge(p,1,14);p->fault=0x1205eu;}
    }
    goto damage1;
special_damage0:
    collision_bit(p,collision_load(p,a0+0x26u,1),1);
    collision_charge(p,2,(p->sr&4u)?26:24);p->fault=0x12098u;
    if(p->sr&4u)goto damage1;
    if(!collision_rom(p->a[3].l,4))return 0;
    p->d[6].w=(u16)native_read(p->a[3].l+2u,2);
    {
        u16 health=(u16)collision_load(p,a0+0x36u,2),value=(u16)(health-p->d[6].w);
        collision_word_flags(p,p->d[6].w,health,value,1,0);
        collision_store(p,a0+0x36u,2,value);collision_charge(p,3,38);p->fault=0x120a2u;
        if(value&0x8000u){collision_store(p,a0+0x36u,2,0);
            collision_logic(p,0,0x8000u);collision_charge(p,1,14);p->fault=0x120a8u;
            return collision_return(p,0x120aau);}
    }
damage1:
    collision_bit(p,collision_load(p,a1+0x26u,1),1);
    collision_charge(p,2,(p->sr&4u)?26:24);p->fault=0x12064u;
    if(p->sr&4u)return collision_return(p,0x12092u);
    if(!collision_rom(p->a[2].l,4))return 0;
    p->d[7].w=(u16)native_read(p->a[2].l+2u,2);
    collision_logic(p,p->d[7].w,0x8000u);
    collision_charge(p,2,p->d[7].w?20:22);p->fault=0x1206au;
    if(!p->d[7].w)return collision_return(p,0x12092u);
    {
        u16 difficulty=(u16)collision_load(p,0x184d68u,2);
        u32 table=0x120acu+(u32)(s32)(s16)difficulty;
        if(!collision_rom(table,2))return 0;
        p->a[6].l=0x120acu;p->d[6].w=(u16)native_read(table,2);
        u16 damage=p->d[7].w;
        p->d[7].w=(u16)(damage+p->d[6].w);
        collision_word_flags(p,p->d[6].w,damage,p->d[7].w,0,0);
        collision_word_flags(p,1,p->d[7].w,(u16)(p->d[7].w-1u),1,1);
        collision_charge(p,7,64);
        if((s16)p->d[7].w<1){
            p->d[7].l=1;collision_logic(p,1,0x80000000u);collision_charge(p,1,2);
        }
        u16 health=(u16)collision_load(p,a1+0x36u,2),value=(u16)(health-p->d[7].w);
        collision_word_flags(p,p->d[7].w,health,value,1,0);
        collision_store(p,a1+0x36u,2,value);collision_charge(p,2,26);p->fault=0x1208au;
        if(value&0x8000u){collision_store(p,a1+0x36u,2,0);
            collision_logic(p,0,0x8000u);collision_charge(p,1,14);p->fault=0x12090u;}
    }
    return collision_return(p,0x12092u);
}

static CN_FUSION_NOINLINE int fuse_native_collision(void)
{
    u32 entry=cpu.pc;
    if(entry<0x11e20u || entry>=0x120e4u || !native_collision_valid ||
       !native_function_allowed())return 0;
    CollisionPhase p;
    memcpy(p.d,cpu.d_regs,sizeof(p.d));memcpy(p.a,cpu.a_regs,sizeof(p.a));
    p.sr=cpu.sr;p.fault=cpu.fault_pc;p.cycles=0;
    p.retired=p.entries=p.writes=p.rejected=0;
    int accepted;
    if(entry<0x11eb2u)accepted=collision_outer(&p,entry);
    else if(entry<0x11ef6u)accepted=collision_pairs(&p,entry);
    else if(entry==0x11ef6u)accepted=collision_leaf(&p,0);
    else if(entry==0x11f2au)accepted=collision_leaf(&p,1);
    else if(entry==0x120b4u)accepted=collision_leaf(&p,2);
    else accepted=collision_contact(&p,entry);
    if(!accepted || p.rejected || cpu.cycles_remaining<=p.cycles-p.last)return 0;
    memcpy(cpu.d_regs,p.d,sizeof(p.d));memcpy(cpu.a_regs,p.a,sizeof(p.a));cpu.sr=p.sr;
    for(unsigned i=0;i<p.writes;i++)native_write(p.write[i].address,p.write[i].size,p.write[i].value);
    native_kernel_finish(p.pc,p.ppc,p.ir,p.fault,p.valid,cpu.cycles_remaining-p.cycles);
    board_native_function_instructions[CN_FUNCTION_COLLISION]+=p.retired;
    board_native_function_entries[CN_FUNCTION_COLLISION]+=p.entries;
    return 1;
}
