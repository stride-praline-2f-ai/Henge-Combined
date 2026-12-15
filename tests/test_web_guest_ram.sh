#!/usr/bin/env bash
# Use a reconstructed iDream source tree. Reserve virtual space but touch
# only the test pages, irrespective of the size of the virtual Mac.
set -euo pipefail
root=${1:?Pass the iDream checkout}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
{
cat <<'SRC'
#define _GNU_SOURCE
#include <assert.h>
#include <stdio.h>
#include <sys/mman.h>
#include "machine.h"
#include "vmapple.h"
#include "pvg_surface.h"
SRC
# Isolate the production lookup routines from the JIT and device threads.
sed -n '/^HvRam \*hv_ram_lookup(/,/^}/p; /^void \*hv_phys_ptr(/,/^}/p' "$root/core/machine.c"
cat <<'SRC'
static const void *read_pa(void *m, uint64_t pa, uint64_t n) {
    return hv_phys_ptr(m, pa, n);
}
static uint32_t leaf(uint64_t pa) {
    assert(!(pa & 0x3fff));
    return (uint32_t)(pa >> 12) | 1;
}
static void check(uint64_t mb) {
    static HvMachine vm;
    const uint64_t size = mb << 20, end = VMAPPLE_MEM + size;
    uint8_t *ram = mmap(NULL, size, PROT_READ | PROT_WRITE,
                        MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    assert(ram != MAP_FAILED);
    vm.nram = 1;
    vm.ram[0] = (HvRam){.pa=VMAPPLE_MEM, .size=size, .host=ram};
    const uint64_t table = end - 2*0x4000;
    uint32_t *entries = hv_phys_ptr(&vm, table, 0x4000);
    assert(entries && (uint8_t *)entries == ram + size - 2*0x4000);
    uint64_t targets[] = {VMAPPLE_MEM, (1ull<<32)-0x4000, 1ull<<32,
                          (1ull<<33)-0x4000, 1ull<<33, end-0x4000,
                          (1ull<<34)-0x4000, 1ull<<34};
    unsigned n = end > (1ull<<34) ? 8 : 6;
    for (unsigned i=0; i<n; i++) entries[i] = leaf(targets[i]);
    uint32_t *pages = hv_pvg_surface_pages(&vm, read_pa, leaf(table), n);
    assert(pages);
    for (unsigned i=0; i<n; i++) {
        uint64_t pa = (uint64_t)(pages[i] & ~1u) << 12;
        uint8_t *p = hv_phys_ptr(&vm, pa, 0x4000);
        assert(p && pa == targets[i] && p == ram + (targets[i]-VMAPPLE_MEM));
        memset(p, i+1, 0x4000);
    }
    for (unsigned i=0; i<n; i++)
        for (unsigned j=0; j<0x4000; j++)
            assert(ram[targets[i]-VMAPPLE_MEM+j] == i+1);
    assert(!hv_phys_ptr(&vm, end-0x4000, 0x4001));
    assert(!hv_phys_ptr(&vm, end, 1));
    assert(!hv_pvg_surface_pages(&vm, read_pa, leaf(end), n));
    free(pages);
    assert(!munmap(ram,size));
    printf("PASS %llu MiB guest, %u distinct physical pages and upper bound\n",
           (unsigned long long)mb,n);
}
int main(void) {
    check(8192);  // exact 8 GB shortcut
    check(8248);  // reported working session
    check(12288); // reported working 12 GB session
    check(15416); // reported blank session
}
SRC
} >"$work/check.c"
"${CC:-cc}" -std=gnu11 -Wall -Wextra -Werror -fsanitize=address,undefined -fno-sanitize-recover=all \
    -I"$root/core" -I"$root/devices" -I"$root/host" "$work/check.c" -o "$work/check"
"$work/check"
