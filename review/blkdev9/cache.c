// SPDX-License-Identifier: GPL-2.0-or-later
// Linux memory probe. Only synthetic data is serialized, no code is executed.
#include "trans_cache.h"
#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/stat.h>

static long peak_kib(void) {
    struct rusage r;
    assert(getrusage(RUSAGE_SELF, &r) == 0);
    return r.ru_maxrss;
}

int main(int argc, char **argv) {
    if (argc != 3) return 1;
    unsigned mib = atoi(argv[1]);
    if (mib != 24 && mib != 64 && mib != 256) return 1;
    size_t bytes = (size_t)mib << 20;
    size_t plans = bytes / 512;
    HvTransCache c;
    assert(hv_trans_cache_init(&c, plans < 65536 ? 65536 : plans, bytes) == 0);
    c.fingerprint = hv_trans_cache_fingerprint(NULL, 0, "test", 4);
    uint32_t words[120] = {0};
    HvTransCachePlan p = {.flat = 1, .nhot = 120, .hot = words};
    for (size_t i = 0; i < plans; ++i) {
        HvTransCacheEntry e = {.va = 0x4000 + i * 16, .pa = 0x8000 + i * 16,
                               .ninsns = 4, .hash = 1 + i};
        words[0] = (uint32_t)i;
        assert(hv_trans_cache_add_plan(&c, &e, &p) == 0);
    }
    assert(c.count == plans && c.arena_len == bytes);
    long before = peak_kib();
    assert(hv_trans_cache_dump(&c, argv[2]) == 0);
    long after = peak_kib();
    struct stat sb;
    assert(stat(argv[2], &sb) == 0);
    assert(hv_trans_cache_load(&c, argv[2]) == 0 && c.count == plans);
    for (size_t i = 0; i < plans; ++i) {
        HvTransCachePlan got;
        assert(hv_trans_cache_plan(&c, i, &got) == 0);
        words[0] = (uint32_t)i;
        assert(got.nhot == 120 && !memcmp(got.hot, words, sizeof words));
    }
    hv_trans_cache_free(&c);
    printf("%u MiB: %zu plans, before %.1f MiB, through dump %.1f MiB, file %.1f MiB, verified all plans\n",
           mib, plans, before/1024.0, after/1024.0, sb.st_size/1048576.0);
    return 0;
}
