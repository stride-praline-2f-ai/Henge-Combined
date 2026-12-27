#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <errno.h>
#include <string.h>
#include <unistd.h>
#include <time.h>
#include "pack26.h"
#ifdef __APPLE__
#include <compression.h>
#include <sys/mman.h>
#else
/* Synthetic, single-block framing for the Linux surrogate. Not an Apple codec test. */
#define MINCORE_INCORE 1
#define MINCORE_PAGED_OUT 2
#define COMPRESSION_LZ4 0
#define mincore(a,b,c) ((void)(a),(void)(b),(void)(c),-1)
extern int LZ4_compress_default(const char*,char*,int,int);
extern int LZ4_decompress_safe(const char*,char*,int,int);
static size_t compression_encode_buffer(uint8_t *d,size_t cap,const uint8_t *p,size_t n,void *scratch,int mode) {
    (void)scratch;(void)mode;
    int z=LZ4_compress_default((const char*)p,(char*)d+12,n,cap-16);
    if (!z) return 0;
    uint32_t count=n;
    memcpy(d,"bv41",4);memcpy(d+4,&count,4);memcpy(d+8,&z,4);memcpy(d+12+z,"bv4$",4);
    return z+16;
}
static size_t compression_decode_buffer(uint8_t *d,size_t cap,const uint8_t *p,size_t n,void *scratch,int mode) {
    (void)scratch;(void)mode;
    int z=LZ4_decompress_safe((const char*)p+12,(char*)d,n-16,cap);
    return z<0 ? 0 : (size_t)z;
}
#endif
#include "extract.h"
static Slot slot(void) {
    Slot s={.stage=malloc(CHUNK_BYTES),.out=malloc(CHUNK_BYTES)};
#ifdef __APPLE__
    size_t a=compression_encode_scratch_buffer_size(COMPRESSION_LZ4);
    size_t b=compression_decode_scratch_buffer_size(COMPRESSION_LZ4);
    s.scratch=malloc(1+(a>b?a:b));
#endif
    assert(s.stage && s.out);
    return s;
}
static void release(Slot s){free(s.out);free(s.stage);free(s.scratch);}
static uint32_t seed=449;
static uint32_t rnd(void){seed^=seed<<13;seed^=seed>>17;seed^=seed<<5;return seed;}
static double ns(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec*1e9+t.tv_nsec;}
static int compare(const void *x,const void *y){double a=*(const double*)x,b=*(const double*)y;return (a>b)-(a<b);}
static int load(int newer, R *r, Slot *s,uint8_t *dst,size_t size,unsigned index){
    if(newer) return read_chunk(r,s,dst,size,index)||chunk_unpack(s,dst);
    if(r_raw(r,&s->h,sizeof s->h)||s->h.index!=index||s->h.bytes>CHUNK_BYTES||
       s->h.stored>CHUNK_PAGES||r_raw(r,s->out,s->h.bytes)) return -1;
    return s->h.stored ? original_unpack(s,dst,size) : 0;
}
static void malformed(uint8_t *dst,Slot *s){
    ChunkHdr h={.index=0,.stored=1,.bytes=PAGE,.raw=1,.bitmap={1}};
    uint8_t *wire=calloc(1,sizeof h+PAGE);
    for(int i=0;i<10;i++){
        ChunkHdr t=h;
        size_t n=sizeof t+PAGE;
        switch(i){
        case 0:t.index=1;break;
        case 1:t.stored=2;break;
        case 2:t.raw=2;break;
        case 3:t.bytes=0;break;
        case 4:t.bitmap[0]=2;break;
        case 5:t.stored=0;t.bitmap[0]=0;break;
        case 6:n--;break;
        case 7:t.bytes=CHUNK_BYTES+1;break;
        case 8:t.raw=0;t.bytes=16;break;
        case 9:t.stored=0;t.bytes=0;t.raw=0;break;
        }
        memcpy(wire,&t,sizeof t);
        R r={.fd=-1,.buf=wire,.len=n,.cap=n};
        assert(load(1,&r,s,dst,PAGE,0)!=0);
    }
    free(wire);
    const uint8_t mixed[]={'b','v','4','-',1,0,0,0,7,'b','v','4','1',9,0,0,0,2,0,0,0,1,2,'b','v','4','$',0};
    assert(frame_fits(mixed,sizeof mixed-1,10));
    assert(!frame_fits(mixed,sizeof mixed,10));
    assert(!frame_fits(mixed,sizeof mixed-1,9));
    for(size_t j=0;j<sizeof mixed-1;j++) assert(!frame_fits(mixed,j,10));
}
int main(void){
    const char *names[]={"dense-raw","dense-LZ4","runs-LZ4","single-run","sparse-raw","empty","tail"};
    uint8_t *src=calloc(2,CHUNK_BYTES),*dst=calloc(2,CHUNK_BYTES),*wire=malloc(CHUNK_BYTES+sizeof(ChunkHdr));
    assert(src&&dst&&wire);
    Slot a=slot(),b=slot(),c=slot();
    malformed(dst,&c);
    puts("median microseconds per chunk, 41 paired samples, in-memory only");
    puts("case         bytes      pack-old pack-new  load-old load-new");
    for(unsigned trial=0;trial<107;trial++){
        unsigned index=trial%2;
        size_t from=index*CHUNK_BYTES;
        unsigned pages=trial==6?93:trial>6?1+rnd()%256:256;
        size_t size=from+pages*PAGE;
        memset(src,0,CHUNK_BYTES*2);
        for(unsigned i=0;i<pages;i++){
            if((trial==2&&i%32>=16)||(trial==3&&(i<31||i>=202))||(trial==4&&i%2)||trial==5||(trial>6&&rnd()%3==0)) continue;
            uint32_t *p=(uint32_t*)(src+from+i*PAGE);
            if(trial==0||trial==4||(trial>6&&rnd()%2))
                for(unsigned j=0;j<PAGE/4;j++)p[j]=rnd();
            else memset(p,1+(i%255),PAGE);
        }
        original_pack(&a,src,size,index,0);chunk_pack(&b,src,size,index,0);
        assert(!memcmp(&a.h,&b.h,sizeof a.h));
        size_t n=sizeof a.h+a.h.bytes;
        const uint8_t *old=a.h.raw?a.stage:a.out,*candidate=b.h.raw?b.raw_source:b.out;
        assert(!memcmp(old,candidate,a.h.bytes));
        memcpy(wire,&a.h,sizeof a.h);memcpy(wire+sizeof a.h,old,a.h.bytes);
        if(trial==0)assert(b.h.raw && b.raw_source==src+from);
        if(trial==1)assert(!b.h.raw);
        for(unsigned ver=0;ver<2;ver++){
            memset(dst,0,CHUNK_BYTES*2);
            R r={.fd=-1,.buf=wire,.len=n,.cap=n};
            assert(!load(ver,&r,&c,dst,size,index)&&r.pos==n);
            assert(!memcmp(src,dst,CHUNK_BYTES*2));
        }
        if(trial>=7)continue;
        FILE *fp=tmpfile();assert(fp&&fwrite(wire,1,n,fp)==n);rewind(fp);
        uint8_t small[3011];
        R r={.fd=fileno(fp),.buf=small,.cap=sizeof small};
        memset(dst,0,CHUNK_BYTES*2);
        assert(!load(1,&r,&c,dst,size,index)&&!memcmp(src,dst,CHUNK_BYTES*2));fclose(fp);
        double results[4][41];
        for(int k=0;k<41;k++)for(int pass=0;pass<2;pass++){
            int ver=pass^(k&1);
            R in={.fd=-1,.buf=wire,.len=n,.cap=n};
            double start=ns();
            if(ver)chunk_pack(&b,src,size,index,0);else original_pack(&a,src,size,index,0);
            double mid=ns();
            int rc=load(ver,&in,&c,dst,size,index);
            double end=ns();
            assert(!rc);
            results[ver][k]=(mid-start)/1000.;results[ver+2][k]=(end-mid)/1000.;
        }
        printf("%-12s %7u  ",names[trial],a.h.bytes);
        for(int i=0;i<4;i++){qsort(results[i],41,sizeof(double),compare);printf(" %8.2f",results[i][20]);}puts("");
    }
    puts("PASS 107 byte comparisons and round trips, 7 small-buffer file reads, 10 invalid chunks and frame boundary checks");
#if HV_SNAPSHOT_SAMPLE_RAW
    /* Counterexample to the size assumption. Only sampled pages have noise. */
    memset(src,9,CHUNK_BYTES);
    for (unsigned i=0;i<8;i++) {
        size_t page=i*32+((i*17)&31);
        uint32_t *q=(uint32_t*)(src+page*PAGE);
        for (unsigned j=0;j<PAGE/4;j++)q[j]=rnd();
    }
    original_pack(&a,src,CHUNK_BYTES,0,0);
    chunk_pack(&b,src,CHUNK_BYTES,0,0);
    printf("RAMLAB adversarial old %u new %u bytes\n",a.h.bytes,b.h.bytes);
    assert(!a.h.raw && b.h.raw);
    memcpy(wire,&b.h,sizeof b.h);memcpy(wire+sizeof b.h,b.raw_source,b.h.bytes);
    size_t n=sizeof b.h+b.h.bytes;
    R r={.fd=-1,.buf=wire,.len=n,.cap=n};
    memset(dst,0,CHUNK_BYTES);
    assert(!load(1,&r,&c,dst,CHUNK_BYTES,0)&&!memcmp(src,dst,CHUNK_BYTES));
#endif
    free(src);free(dst);free(wire);release(a);release(b);release(c);
}
