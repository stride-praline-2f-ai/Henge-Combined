"""Exercise Henge's live paravirtual display page against a synthetic guest.
Run this on a trusted checkout of the reconstructed Henge source.
"""
import os
from pathlib import Path
import subprocess
import sys
import tempfile

source = (Path(sys.argv[1]) / "devices" / "pvg_lite.c").read_text()
start = source.index("static uint32_t display_w =")
end = source.index("static int task_read(", start)
preamble = r"""
#include <assert.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

#include <stdatomic.h>
#include <pthread.h>

typedef struct {
    uint8_t *m;
    uint64_t display_pa, announced;
    pthread_mutex_t mode_lock;
    uint32_t sequence, display_bits;
    _Atomic uint64_t requested, accepted;
    int *gic;
    unsigned gfx_irq;
} HvPvgLite;

static void os_unfair_lock_lock(pthread_mutex_t *lock) { assert(!pthread_mutex_lock(lock)); }
static void os_unfair_lock_unlock(pthread_mutex_t *lock) { assert(!pthread_mutex_unlock(lock)); }
static void hv_gicv3_pend(int *count, unsigned irq) {
    assert(irq == 23);
    ++*count;
}
static uint8_t *hv_phys_ptr(uint8_t *m, uint64_t pa, size_t size) {
    return pa == 0x4000 && size == 0x4000 ? m : NULL;
}
"""
checks = r"""
static uint32_t u32(uint8_t *p) {
    uint32_t word;
    memcpy(&word, p, sizeof word);
    return word;
}
static void check_mode(uint32_t width, uint32_t height, uint32_t mm_w, uint32_t mm_h) {
    uint8_t *page = calloc(1, 0x4000);
    assert(page);
    int interrupts = 0;
    HvPvgLite display = {.m = page, .gic = &interrupts, .gfx_irq = 23,
                         .mode_lock = PTHREAD_MUTEX_INITIALIZER};
    hv_pvg_lite_set_mode(width, height);
    hv_pvg_lite_set_size_mm(mm_w, mm_h);
    display_set_page(&display, 0x8000);
    assert(!display.display_pa && !u32(page));
    display_set_page(&display, 0x4000);
    assert(display.display_pa == 0x4000);
    assert(u32(page+0x208) == 1);
    assert(u32(page+0x210) == (height << 16 | width));
    if (!mm_w) { mm_w = 400; mm_h = 400 * height / width; }
    assert(u32(page+0x14) == (mm_h << 16 | mm_w));
    assert(u32(page+0x200) == 1 && page[0xfa9] && u32(page+0xfc0) == 1);
    display_ack(&display, 1);
    assert(!page[0xfa9] && u32(page+0xfbc) == 1 && u32(page+0xfc0) == 2);
    uint64_t original = (uint64_t)width << 32 | height;
    assert(atomic_load(&display.accepted) == original);
    assert(!hv_pvg_lite_resize(NULL, 800, 600));
    for (int i = 0; i < 4; ++i) {
        const uint32_t w[] = {639, 640, 5121, 5120}, h[] = {480, 479, 3200, 3201};
        assert(hv_pvg_lite_resize(&display, w[i], h[i]) == original);
        display_follow(&display);
        assert(!atomic_load(&display.requested) && display.sequence == 1);
    }
    *(uint32_t *)(page + 0x104) = 4;
    assert(hv_pvg_lite_resize(&display, 5120, 3200) == original);
    display_follow(&display);
    assert(display.sequence == 2 && page[0xfa9] && interrupts == 1);
    assert(display.display_bits == 1 && u32(page+0x210) == (3200u << 16 | 5120u));
    display_ack(&display, 1); // stale ACK cannot change pointer mapping
    assert(page[0xfa9] && hv_pvg_lite_resize(&display, 800, 600) == original);
    assert(hv_pvg_lite_resize(&display, 640, 480) == original);
    display_follow(&display);
    assert(display.sequence == 2 && interrupts == 1);
    display_ack(&display, 2);
    uint64_t large = (uint64_t)5120 << 32 | 3200;
    assert(atomic_load(&display.accepted) == large);
    *(uint32_t *)(page + 0x104) = 0;
    display_follow(&display); // apply only the latest queued request, IRQ masked
    assert(display.sequence == 3 && interrupts == 1 && page[0xfa9]);
    assert(u32(page+0x210) == (480u << 16 | 640u));
    assert(atomic_load(&display.accepted) == large);
    display_ack(&display, 3);
    assert(hv_pvg_lite_resize(&display, 640, 480) == ((uint64_t)640 << 32 | 480));
    display_follow(&display);
    assert(display.sequence == 3 && !page[0xfa9]);
    assert(!pthread_mutex_destroy(&display.mode_lock));
    free(page);
}
int main(void) {
    check_mode(2560, 1920, 246, 185);
    check_mode(2560, 1800, 246, 173);
    check_mode(2560, 1182, 246, 114);
    check_mode(2752, 2064, 265, 199);
    check_mode(1920, 1080, 0, 0);
    puts("PASS display page: five modes, dimensions, invalid mapping, guest acknowledgement, queued resize and IRQ mask");
    return 0;
}
"""
with tempfile.TemporaryDirectory() as temp:
    main = Path(temp) / "display.c"
    main.write_text(preamble + source[start:end] + checks)
    exe = Path(temp) / "check"
    subprocess.run([os.environ.get("CC", "cc"), "-std=c11", "-Wall", "-Wextra", "-Werror",
                    "-fsanitize=address,undefined", "-fno-sanitize-recover=all",
                    "-pthread", str(main), "-o", str(exe)], check=True)
    subprocess.run([str(exe)], check=True)
