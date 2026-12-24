/* Build with the exact same harness against the earlier M4 and revised
   engines. Two user contexts alternate. Exercise an A,B,A TLB collision
   in each address half and check the resulting bytes after every switch. */
#define main direct_suite_main
#include "test_direct.c"
#undef main
#include <time.h>

static uint64_t ticks(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (uint64_t)t.tv_sec * 1000000000 + t.tv_nsec;
}
static void prepare(uint64_t va, int user) {
    map_page(va, user ? 10 : 9, user, 0);
    uint64_t b = va + HV_TLB_SIZE * DM_PAGE;
    unsigned root = user ? 4 : 0;
    pt(root+1)[(b >> 25) & 2047] = (PA + (root+3) * DM_PAGE) | 3;
    pt(root+3)[(b >> 14) & 2047] = (PA + 11 * DM_PAGE) | 3 | (1u << 10) | (user << 6);
}
static int exercise(uint64_t va, int user) {
    unsigned flags = user ? 512 : 514;
    if (probe(&cpu, va, !user, 0)) return 1;
    assert(!hv_tlb_refill(&cpu, va, flags));
    assert(!hv_tlb_refill(&cpu, va + HV_TLB_SIZE * DM_PAGE, flags));
    assert(!hv_tlb_refill(&cpu, va, flags));
    return 0;
}
int main(int argc, char **argv) {
    assert(argc == 2);
    setup();
    configure(&cpu);
    m.direct_late = 1;
    assert(DM_SIZE == 512 * DM_MIB);
    prepare(K, 0);
    prepare(U, 1);
    pt(9)[0] = 42;
    pt(10)[0] = 101;
    for (int s = -1; s < 7; s++) {
        int n = 20000, kept = 0;
        uint64_t begin = ticks();
        for (int i = 0; i < n; i++) {
            uint64_t old = cpu.ttbr0_el1;
            cpu.ttbr0_el1 = old ^ (1ull << 48);
            hv_tlb_switch_user(&cpu, old, cpu.ttbr0_el1);
            assert(!probe(&cpu, U, 0, 0));
            kept += exercise(K, 0);
            exercise(U, 1);
            assert(probe(&cpu, K, 1, 0) && *probe(&cpu, K, 1, 0) == 42);
            assert(probe(&cpu, U, 0, 0) && *probe(&cpu, U, 0, 0) == 101);
        }
        uint64_t elapsed = ticks() - begin;
        if (s >= 0) printf("%s,%d,%d,%d,%llu\n",argv[1],s,n,kept,(unsigned long long)elapsed);
    }
#ifndef __linux__
    hv_machine_free(&m);
    munmap(ram, BYTES);
#endif
    return 0;
}
