"""Exercise iDream's original paravirtual display page against a synthetic guest.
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

typedef struct { uint8_t *m; uint64_t display_pa; } HvPvgLite;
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
    HvPvgLite display = {page, 0};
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
    free(page);
}
int main(void) {
    check_mode(2560, 1920, 246, 185);
    check_mode(2560, 1800, 246, 173);
    check_mode(2560, 1182, 246, 114);
    check_mode(2752, 2064, 265, 199);
    check_mode(1920, 1080, 0, 0);
    puts("PASS display page: five modes, dimensions, invalid mapping and guest acknowledgement");
    return 0;
}
"""
with tempfile.TemporaryDirectory() as temp:
    main = Path(temp) / "display.c"
    main.write_text(preamble + source[start:end] + checks)
    exe = Path(temp) / "check"
    subprocess.run([os.environ.get("CC", "cc"), "-std=c11", "-Wall", "-Wextra", "-Werror",
                    "-fsanitize=address,undefined", "-fno-sanitize-recover=all",
                    str(main), "-o", str(exe)], check=True)
    subprocess.run([str(exe)], check=True)
