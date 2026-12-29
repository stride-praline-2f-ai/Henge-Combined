#include "machine.h"
#include <stdio.h>
#include <assert.h>
#include <stdatomic.h>

static HvMachine machine;
static atomic_int finish;
static HvBlock survivor;
static void *lookup_reader(void *unused) {
    (void)unused;
    do {
        assert(hv_block_find(&machine, 0, 42, 12, 1, 7) == &survivor);
    } while (!atomic_load(&finish));
    return NULL;
}
int main(void) {
    uint32_t gens[2] = {7, 3};
    HvRam ram = {.page_gen = gens};
    HvBlock end = {.ram = &ram, .pg = 1, .gen = 2};
    survivor = (HvBlock){.ram=&ram, .va=42, .pa=12, .flags=1, .gen=7, .next=&end};
    HvBlock stale = {.ram=&ram, .pg=1, .gen=1, .next=&survivor};
    HvBlock live = {.ram=&ram, .pg=1, .gen=3, .next=&stale};
    HvBlock first = {.ram=&ram, .pg=1, .gen=2, .next=&live};
    machine.hash[0] = &first;
    pthread_t thread;
    assert(!pthread_create(&thread, NULL, lookup_reader, NULL));
    assert(hv_block_publish_lookup(&machine.hash[0], 42, 12, 1, 7) == &survivor);
    assert(machine.hash[0] == &live && live.next == &survivor && !survivor.next);
    assert(first.next == &live && stale.next == &survivor);
    assert(!hv_block_publish_lookup(&machine.hash[0], 42, 12, 0, 7));
    static HvBlock blocks[4096];
    for (int i=0;i<4096;i++) {
        blocks[i]=(HvBlock){.ram=&ram,.pg=1,.gen=2,.next=&live};
        __atomic_store_n(&machine.hash[0], &blocks[i], __ATOMIC_RELEASE);
        assert(hv_block_publish_lookup(&machine.hash[0], 42, 12, 1, 7) == &survivor);
    }
    atomic_store(&finish, 1);
    assert(!pthread_join(thread, NULL));
    puts("Local 37 stale, live and duplicate translations, concurrent reader passed");
}
