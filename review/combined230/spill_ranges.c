// Compile only in a test harness against spill.patch. Redirect VM calls to
// record the host ranges requested without relying on kernel eviction timing.
#include <sys/mman.h>
#include <assert.h>
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
static uintptr_t last, released;
static size_t nbytes, nrelease, calls, page, maxlen;
static int fail;
static int record_sync(void *addr, size_t len, int flags) {
    assert(!((uintptr_t)addr % page));
    if (len > maxlen) maxlen = len;
    if (flags == MS_SYNC) { last = (uintptr_t)addr; nbytes = len; return fail ? -1 : 0; }
    return 0;
}
static int record_advice(void *addr, size_t len, int advice) {
    assert(advice==MADV_DONTNEED && !fail && (uintptr_t)addr==last && len==nbytes);
    released = last; nrelease = len; calls++;
    return 0;
}
#define msync record_sync
#define madvise record_advice
#include "trans_cache.c"
int main(void) {
    assert(!setenv("HV_SPILL_RELEASE_MB","1",1));
    for (page=4096; page<=16384; page*=4) {
        struct HvTransSpill s={.data_off=20480,.page_size=page,.data_end=8<<20};
        assert(!posix_memalign((void **)&s.base,page,s.data_end));
        HvTransCache c={.spill=&s};
        size_t start=8*page+100;
        calls=0;
        for (size_t i=0; i<4; i++) {
            s.sync_lo=start+i*(1<<18);
            s.sync_hi=s.sync_lo+(1<<18);
            spill_sync(&c);
            assert(calls==(i==3));
        }
        assert(released==(uintptr_t)s.base+8*page && nrelease==(1<<20)+100);
        s.sync_lo=s.data_off;
        s.sync_hi=s.sync_lo+(1<<20);
        spill_sync(&c);
        assert(calls==2 && released==(uintptr_t)s.base+(s.data_off+page-1)/page*page);
        fail=1;
        s.sync_lo=start; s.sync_hi=start+(1<<20);
        spill_sync(&c);
        assert(calls==2);
        fail=0;
        maxlen=0;
        s.slots=1024;
        s.at=s.data_end-8;
        s.sync_lo=s.at-page; s.sync_hi=s.at;
        HvTransCacheEntry e={.va=123,.ninsns=1};
        unsigned char blob[20]={0};
        assert(spill_add(&c,&e,blob,sizeof blob)==0);
        spill_sync(&c);
        assert(maxlen <= 2*page && calls==3 && s.at<s.data_off+128);
        free(s.base);
        printf("%zu byte pages: batch, directory boundary, write failure and wrap passed\n",page);
    }
}
