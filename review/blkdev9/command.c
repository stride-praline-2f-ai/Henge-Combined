// SPDX-License-Identifier: GPL-2.0-or-later
// Use the original command ring reader, drain and poll with synthetic memory and renderer.
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdatomic.h>
#include <string.h>
#define MAX_CHANNELS 16
typedef int HvPvgMetal;
typedef struct {
    void *m, *gic;
    int gfx_irq, log;
    _Atomic(HvPvgMetal *) metal;
    unsigned submitted[MAX_CHANNELS], barrier_waits[MAX_CHANNELS], draining, alloc_pending, chan_pending, status;
    unsigned barriers, barrier_drains, barrier_retries, barrier_timeouts;
} HvPvgLite;
static uint32_t ram[7*4096];
static unsigned attempts, fail_at, effects, jobs;
static void *hv_phys_ptr(void *m, uint64_t at, uint32_t size) {
    (void)m;
    assert(at + size <= sizeof ram);
    return (uint8_t *)ram + at;
}
static uint32_t *guest32(HvPvgLite *p, uint64_t at) { return hv_phys_ptr(p->m, at, 4); }
static uint32_t reg(HvPvgLite *p, int r) { (void)p; return r == 0x101c ? 1 : 2; }
static void *allocate(size_t size) { return ++attempts >= fail_at && (size == 12 || fail_at == 3) ? NULL : malloc(size); }
static int hv_pvg_trace_on(void) { return 0; }
static void ensure_metal(HvPvgLite *p) { (void)p; }
#define display_attributes vblank
static void vblank(HvPvgLite *p) { (void)p; }
static void hv_gicv3_pend(void *gic, int irq) { (void)gic; (void)irq; }
static void channel_command(HvPvgLite *p, const uint32_t *t, uint32_t size, uint32_t rd, uint32_t *hdr) {
    (void)p; (void)t; (void)size; (void)rd;
    assert(hdr[2] == ++effects);
}
static void hv_pvg_metal_submit(HvPvgMetal *gpu, HvPvgLite *p, uint32_t ch, uint32_t *copy, uint32_t length) {
    assert(gpu && copy && copy[1] == length && copy[2] == ++jobs && p->submitted[ch] == jobs);
    free(copy);
}
#define malloc allocate
#include "channel.inc"
#undef malloc

int main(void) {
    HvPvgMetal gpu = 1;
    for (unsigned fail = 1; fail <= 3; ++fail) {
        memset(ram, 0, sizeof ram);
        HvPvgLite p = {.metal = &gpu};
        effects = jobs = attempts = 0;
        fail_at = fail;
        uint32_t *first = guest32(&p, 0x4400), *next = first + 5;
        first[4] = 3; next[4] = 4;
        ram[3*4096] = 5; ram[4*4096] = 6;
        // Header straddles the producer ring's end. Channel 2 needs both producer stamps.
        first[1] = 16380; first[0] = 16380 + 24;
        ram[6*4096-1] = 9;
        memcpy(ram+5*4096, (uint32_t[]){12,1,9,12,2}, 20);
        next[0] = 20;
        memcpy(ram+6*4096, (uint32_t[]){0x10009,20,3,1,2}, 20);
        do_channel(&p, 2);
        for (int i=0; i<20005; i++) {
            assert(!p.draining && effects == fail-1 && jobs == effects);
            assert(p.submitted[1] == fail-1 && p.submitted[2] == 0);
            assert(first[1] == 16380 + 12*(fail-1) && next[1] == 0 && !p.status);
            assert(p.chan_pending & (1u<<2));
            hv_pvg_lite_poll(&p);
        }
        fail_at = UINT32_MAX;
        hv_pvg_lite_poll(&p);
        hv_pvg_lite_poll(&p);
        assert(effects == 3 && jobs == 3 && !p.draining && !p.chan_pending && !p.alloc_pending && !p.barrier_timeouts);
        assert(first[1] == first[0] && next[1] == next[0] && p.submitted[2] == 3);
    }
    puts("GPU command retry: ring wrap, first/second producer and dependent consumer, no loss or duplicate");
}
