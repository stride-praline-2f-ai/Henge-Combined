// SPDX-License-Identifier: GPL-2.0-or-later
// ROM followed by guest memory, as in vmapple. Measure warmed TLB hits,
// verify every physical result and enforce the final word of each page.
#include "machine.h"
#include "mmu.h"
#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
static HvMachine m;
static HvCpu cpu;
int main(void) {
    const uint64_t start = 0x70000000;
    uint8_t *rom = aligned_alloc(16384, 65536);
    uint8_t *ram = aligned_alloc(16384, 1 << 22);
    assert(rom && ram && hv_machine_init(&m, 4 << 20) == 0);
    assert(hv_machine_add_ram(&m, 0, 65536, rom, 1) == 0);
    assert(hv_machine_add_ram(&m, start, 1 << 22, ram, 0) == 0);
    hv_cpu_reset_index(&cpu, &m, 0);
    cpu.sctlr_el1 &= ~1ull;
    cpu.el = 1;
    const unsigned n = 32000000;
    for (int mode = 0; mode <= 2; mode++) {
        // Fault in host pages and guest translations outside the timed sample.
        for (unsigned i=0;i<256;++i) {
            uint64_t addr=start+16384ull*i+16380, pa;
            uint32_t avail;
            assert(hv_ram_lookup(&m,addr)==&m.ram[1]);
            assert(!hv_mmu_access(&cpu,addr,HV_ACC_READ,1,&pa) && pa==addr);
            assert(hv_mmu_fetch(&cpu,addr,&pa,&avail) && pa==addr && avail==1);
        }
        uint64_t scheduled = clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID);
        uint64_t begin = clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW);
        for (unsigned i = 0; i < n; i++) {
            uint64_t off = ((i * 97u) & 255u) * 16384ull + 16380;
            uint64_t addr = start + off, pa = 0;
            uint32_t avail = 0;
            if (mode == 0) assert(hv_ram_lookup(&m, addr) == &m.ram[1]);
            if (mode == 1) assert(!hv_mmu_access(&cpu, addr, HV_ACC_READ, 1, &pa) && pa == addr);
            if (mode == 2) {
                const uint32_t *code = hv_mmu_fetch(&cpu, addr, &pa, &avail);
                assert(code == (uint32_t *)(ram + off) && pa == addr && avail == 1);
            }
        }
        uint64_t ns = clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW) - begin;
        uint64_t ticks = clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID) - scheduled;
        assert(ticks > 0 && ns > 0);
        printf("{\"workload\":\"%s\",\"ns\":%.4f,\"thread_ns\":%.4f}\n", mode == 0 ? "ram" : mode == 1 ? "load" : "fetch", (double)ns/n,(double)ticks/n);
    }
    hv_machine_free(&m);
    free(rom);
    free(ram);
    return 0;
}
