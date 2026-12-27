/* Included after each revision's real save_ram/load_ram definitions. */
#if VERSION
#define save_test save_new
#define load_test load_new
#else
#define save_test save_old
#define load_test load_old
#endif
static const char prefix[] = "offset and trailer";
double save_test(int fd, uint8_t *src, uint64_t bytes) {
    HvRam ram = {.pa=0x40000000, .size=bytes, .host=src};
    W w = {.fd=fd,.cap=CHUNK_BYTES,.buf=malloc(CHUNK_BYTES)};
    uint64_t stored = 0;
    assert(w.buf && !ftruncate(fd,0) && !lseek(fd,0,SEEK_SET));
    double start=mono();
    w_raw(&w,prefix,sizeof prefix);
#if VERSION
    CopyStats stats = {0};
    int rc=save_ram(&w,&ram,&stored,1,&stats);
#else
    int rc=save_ram(&w,&ram,&stored,1);
#endif
    assert(!rc);
    w_raw(&w,prefix,sizeof prefix);
    w_flush(&w);
    assert(!w.err && !fsync(fd));
    double end=mono();
    free(w.buf);
    return 1e3*(end-start);
}
double load_test(int fd, uint8_t *dst, uint64_t bytes) {
    HvRam ram = {.pa=0x40000000, .size=bytes, .host=dst};
    R r = {.fd=fd,.cap=CHUNK_BYTES,.buf=malloc(CHUNK_BYTES)};
    assert(r.buf && !lseek(fd,0,SEEK_SET));
    char tag[sizeof prefix];
    double start=mono();
    assert(!r_raw(&r,tag,sizeof tag) && !memcmp(tag,prefix,sizeof tag));
#if VERSION
    CopyStats stats = {0};
    int rc=load_ram(&r,&ram,&stats);
#else
    int rc=load_ram(&r,&ram);
#endif
    assert(!rc && !r.err);
    assert(!r_raw(&r,tag,sizeof tag) && !memcmp(tag,prefix,sizeof tag));
    double end=mono();
    free(r.buf);
    return 1e3*(end-start);
}
#if VERSION
extern double save_old(int,uint8_t*,uint64_t);
extern double load_old(int,uint8_t*,uint64_t);
static int cmp_d(const void *x,const void *y) { double a=*(const double*)x,b=*(const double*)y; return (a>b)-(a<b); }
int main(void) {
    const size_t size=48*CHUNK_BYTES+53*PAGE;
    const char *modes[]={"dense","raw","mixed"};
    uint32_t rng=2026;
    for(unsigned mode=0;mode<3;mode++) {
        uint8_t *src=calloc(size,1);assert(src);
        for(size_t offset=0;offset<size;offset+=PAGE) {
            size_t page=offset/PAGE, chunk=offset/CHUNK_BYTES;
            if(mode==2 && (chunk%6==0 || (chunk%6==1 && page%16<5)))continue;
            if(mode==1 || (mode==2 && chunk%6>=4)) {
                uint32_t *p=(uint32_t*)(src+offset);
                for(int i=0;i<PAGE/4;i++){rng^=rng<<13;rng^=rng>>17;rng^=rng<<5;p[i]=rng;}
            }else{
                for(size_t i=0;i<PAGE;i+=64)memset(src+offset+i,(page+i/64)%251+1,64);
            }
        }
        double ms[4][7];off_t length=0;
        for(int rep=-1;rep<7;rep++)for(int k=0;k<2;k++) {
            int v=(rep+1+k)%2;
            char path[]="bench.XXXXXX";
            int fd=mkstemp(path); assert(fd>=0);
            assert(!fcntl(fd,F_NOCACHE,1));
            double save=v?save_new(fd,src,size):save_old(fd,src,size);
            off_t bytes=lseek(fd,0,SEEK_END);
            assert(bytes>0 && (!length||length==bytes));length=bytes;
            close(fd);
            fd=open(path,O_RDONLY);assert(fd>=0 && !fcntl(fd,F_NOCACHE,1));
            uint8_t *dst=calloc(size,1);assert(dst);
            int reader=rep<0 ? !v : v;
            double load=reader?load_new(fd,dst,size):load_old(fd,dst,size);
            assert(!memcmp(src,dst,size));free(dst);close(fd);unlink(path);
            if(rep>=0){ms[v][rep]=save;ms[2+v][rep]=load;}
        }
        printf("RAMLAB %s length=%lld 7 pairs, milliseconds save_old save_new load_old load_new",modes[mode],(long long)length);
        for(int i=0;i<4;i++){qsort(ms[i],7,sizeof(double),cmp_d);printf(" %.2f",ms[i][3]);}
        puts("");fflush(stdout);free(src);
    }
    puts("RAMLAB PASS including cross-read between versions, two buffer sets, partial tails and fsync");
}
#endif
