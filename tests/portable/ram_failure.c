/* Exercise the real registration code in isolation, with deterministic
   failures at each calloc. The remainder of machine.c requires Darwin. */
#include "machine.h"
#include <assert.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

static int allocation, fail_at;
static void *test_calloc(size_t count, size_t size) {
    if (++allocation == fail_at) return NULL;
    return calloc(count, size);
}

#define calloc test_calloc
#include "ram_registration.inc"
#undef calloc

static HvMachine machine;
static unsigned char primary[16384], extra[32768];

int main(void) {
    HvMachine *m = &machine;
    unsetenv("HV_CODE_CHECK");
    assert(hv_machine_add_ram(m, 0, sizeof primary, primary, 0) == 0);
    const int mandatory = allocation;
    assert(mandatory == 8 && m->nram == 1 && m->main_ram == m->ram);
    assert(m->main_ram_pa_disjoint && m->main_ram_host_disjoint);
    setenv("HV_CODE_CHECK", "1", 1);
    for (int failure = 1; failure <= mandatory; failure++) {
        allocation = 0;
        fail_at = failure;
        assert(hv_machine_add_ram(m, 0, sizeof extra, extra, 0) == -1);
        assert(m->nram == 1 && m->main_ram == m->ram);
        assert(m->main_ram_pa_disjoint && m->main_ram_host_disjoint);
        assert(!m->ram[1].code_pages && !m->ram[1].code_hash);
    }
    fail_at = 0;
    assert(hv_machine_add_ram(m, 0, sizeof extra, extra, 0) == 0);
    assert(m->nram == 2 && m->main_ram == m->ram + 1 && m->ram[1].code_hash);
    assert(!m->main_ram_pa_disjoint && m->main_ram_host_disjoint);
    for (int i = 0; i < m->nram; i++) free_ram_metadata(&m->ram[i]);
    puts("RAM registration: all eight mandatory allocation failures rolled back, retry passed");
}
