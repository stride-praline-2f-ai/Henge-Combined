#define main normal_suite
#include "tests/test_direct.c"
#undef main
int main(void) {
    setup();
    configure(&cpu);
    m.direct_late = 1;
    unsigned seed = 99173;
    uint64_t base = K & ~((1ull << 25) - 1);
    uint64_t rival = base + HV_TLB_SIZE * DM_PAGE;
    pt(1)[(rival >> 25) & 2047] = (PA + 3 * DM_PAGE) | 3;
    unsigned hit=0;
    for (unsigned i=0;i<25000;i++) {
        unsigned x=rand_r(&seed);
        unsigned dx=(x>>10)%2048;
        uint64_t a=base + dx*DM_PAGE, b=rival + dx*DM_PAGE;
        unsigned pg=8+rand_r(&seed)%24;
        int ro=(x>>1)&1, device=x%9==0;
        map_page(a,pg,ro?2:0,device);
        pt(3)[dx] = (PA+((pg==8)?9:8)*DM_PAGE) | 3 | 1024;
        hv_tlb_flush_va_page(&cpu,b,-1);
        assert(!hv_tlb_refill(&cpu,a,514));
        assert(!probe(&cpu,a,1,0));
        assert(!hv_tlb_refill(&cpu,b,514));
        assert(!hv_tlb_refill(&cpu,a,514));
        uint64_t *load=probe(&cpu,a,1,0), *write=probe(&cpu,a,1,1);
        assert(!!load == !device);
        assert(!!write == (!device&&!ro));
        if (load) {
            hit++;
            assert(dm_needs_owner(&cpu,a,1));
            assert(dm_needs_owner(&cpu,a-DM_PAGE,2));
            assert(hv_tlbi_drop_remote_va(&cpu,a,-1)==-1);
            if(write) *write=x;
            assert(*(volatile uint64_t*)load == *(volatile uint64_t*)pt(pg));
        }
        if(i%3==0) {
            hv_tlb_flush_small_range(&cpu,a-1,2,-1);
            assert(!probe(&cpu,a,1,0));
        }
        if(i%91==0) {
            hv_tlb_flush(&cpu);
            assert(!dm_needs_owner(&cpu,a,1) && !probe(&cpu,a,1,0));
        }
    }
    printf("TLB first %llu MiB: 25000 conflict tests, hits=%u, maps=%llu, skipped=%llu\n",DM_SIZE/DM_MIB,hit,(unsigned long long)cpu.dm->maps,(unsigned long long)cpu.dm->skipped);
    return 0;
}
