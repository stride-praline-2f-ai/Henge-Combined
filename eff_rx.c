/* Real virtqueue and RX device. Substitute RAM and count PCI INTx requests. */
#include <assert.h>
#include <stdio.h>
#include <pthread.h>
#include <sched.h>
#include <stdlib.h>
#include <string.h>
#include "virtio_net.h"
static HvVirtioNet dev;
static unsigned requests;
static _Alignas(16) uint8_t ram[1200000];
void *hv_phys_ptr(HvMachine *m, uint64_t addr, uint64_t len) {
    (void)m;
    assert(addr <= sizeof ram && len <= sizeof ram - addr);
    return ram + addr;
}
void hv_pci_set_intx(HvPciDev *d, int level) {
    assert(d == &dev.vio.pci && level == 1);
    requests++;
}
#ifdef ORIGINAL
#define QUEUE 512
#include "original_queue.h"
static Queue to_guest;
static HvVirtioNet *net = &dev;
static uint64_t hv_net_rx_frames;
#include "original_poll.h"
static void poll_rx(unsigned limit) { (void)limit; hv_net_poll(); }
#else
#include "net_rx.h"
static Queue to_guest;
static uint64_t hv_net_rx_frames;
static void poll_rx(unsigned limit) { drain_rx(&to_guest, &dev, &hv_net_rx_frames, limit); }
#endif

static uint16_t *avail, *used;
static void setup(void) {
    memset(&dev, 0, sizeof dev);
    memset(ram, 0, sizeof ram);
    hv_net_rx_frames = requests = 0;
    to_guest.head = to_guest.tail = UINT32_MAX - 11;
    dev.vio.status = 4;
    dev.vio.q[0] = (HvVirtq){.enabled=1, .size=512, .desc=0, .avail=8192, .used=10240, .last_avail=65521};
    avail = (void *)(ram + 8192);
    used = (void *)(ram + 10240);
    used[1] = avail[1] = 65521;
}
static void post(unsigned i, unsigned capacity) {
    struct { uint64_t addr; uint32_t len; uint16_t flags, next; } d = {16384 + i*2048, capacity, 2, 0};
    memcpy(ram + 16*i, &d, 16);
    avail[2 + avail[1] % 512] = i;
    avail[1]++;
}
static void burst(unsigned n, unsigned limit, unsigned split, int small) {
    setup();
    uint8_t payload[1500];
    for (unsigned i=0; i<n; i++) {
        memset(payload, (i*29+7)&255, sizeof payload);
        assert(push(&to_guest, payload, sizeof payload));
    }
    if (n == QUEUE) assert(!push(&to_guest, payload, 10));
    poll_rx(limit);
    assert(!requests && !hv_net_rx_frames);
    for (unsigned i=0; i<split; i++) post(i, small && i==3 ? 10 : 2048);
    dev.vio.status = 0;
    poll_rx(limit);
    dev.vio.status = 4;
    dev.vio.q[0].enabled = 0;
    poll_rx(limit);
    dev.vio.q[0].enabled = 1;
    assert(!requests && !hv_net_rx_frames);
    poll_rx(limit);
    assert(hv_net_rx_frames == split && to_guest.tail-to_guest.head == n-split);
    assert(requests == (split+limit-1)/limit || n > 480);
    for (unsigned i=split; i<n; i++) post(i, small && i==3 ? 10 : 2048);
    poll_rx(limit);
    assert(used[1] == (uint16_t)(65521+n) && hv_net_rx_frames == n);
    assert(dev.rx_dropped == (unsigned)small && dev.rx_frames == n-small);
    assert(to_guest.head == to_guest.tail && !!(dev.vio.isr&1) == !!n);
    for (unsigned i=0; i<n; i++) {
        uint32_t idlen[2];
        memcpy(idlen, ram+10244+8*((65521+i)%512), 8);
        assert(idlen[0] == i && !dev.vio.q[0].out[i]);
        if (small && i == 3) { assert(!idlen[1]); continue; }
        assert(idlen[1] == 1512);
        uint8_t *p = ram + 16384 + 2048*i;
        for (unsigned j=0; j<12; j++) assert(p[j] == (j==10));
        for (unsigned j=12; j<1512; j++) assert(p[j] == ((i*29+7)&255));
    }
    if (n==32 && n==split) printf("RX limit=%u frames=%u notification_calls=%u\n",limit,n,requests);
}
static void *produce(void *arg) {
    (void)arg;
    for (uint32_t i=0; i<20000; i++)
        while (!push(&to_guest, (uint8_t *)&i, sizeof i)) sched_yield();
    return NULL;
}
int main(void) {
    assert(!pthread_mutex_init(&to_guest.mu, NULL));
    unsigned sizes[] = {0,1,2,31,32,33,65,480,512};
    for (unsigned b=1; b<=32; b*=32) {
        for (unsigned j=0; j<sizeof sizes/sizeof sizes[0]; j++) {
            unsigned n=sizes[j];
            burst(n,b,n,0);
            if (n>=5) burst(n,b,5,1);
        }
#ifdef ORIGINAL
        break;
#endif
    }
    setup();
    pthread_t producer;
    assert(!pthread_create(&producer,NULL,produce,NULL));
    for (uint32_t i=0; i<20000;) {
        unsigned count = 20000-i < 47 ? 20000-i : 47;
        for (unsigned j=0; j<count; j++) post(j,2048);
        while (hv_net_rx_frames < i+count) { poll_rx(32); sched_yield(); }
        assert(hv_net_rx_frames == i+count);
        for (unsigned j=0; j<count; j++) {
            uint32_t value;
            memcpy(&value,ram+16384+2048*j+12,4);
            assert(value == i+j);
        }
        i+=count;
    }
    assert(!pthread_join(producer,NULL));
    assert(dev.rx_frames==20000 && !dev.rx_dropped && to_guest.head==to_guest.tail);
#ifdef INLINE_FRAME
    setup();
    assert(!to_guest.allocated);
    uint8_t large[1900];
    memset(large,42,sizeof large);
    uint64_t wakes=to_guest.notifications;
    for (int k=0;k<32;k++) {
        assert(push_notify(&to_guest,large,k==17?1900:1500)==(k==0));
        post(k,2048);
    }
    poll_rx(32);
    assert(to_guest.allocated==1 && to_guest.notifications==wakes+1 && dev.rx_frames==32);
    assert(!memcmp(ram+16384+2048*17+12,large,sizeof large));
    puts("B25 mixed MTU burst and single wake OK");
#endif
    pthread_mutex_destroy(&to_guest.mu);
    puts("RX concurrent FIFO 20000 OK");
}
/* The test sets up a split queue directly. Do not instantiate a PCI bus. */
void hv_pci_init(HvPciDev *d, uint16_t v, uint16_t id, uint32_t rev, uint16_t sv, uint16_t sid) { abort(); }
void hv_pci_add_bar(HvPciDev *d,int bar,uint64_t size,int wide) { abort(); }
int hv_pcie_attach(HvPcie *p,HvPciDev *d) { abort(); }
/* RX harness substitutes RAM. A dedicated test checks DMA notification order. */
void hv_dma_written(HvMachine *m, uint64_t pa, uint64_t len) {
    (void)m;
    assert(len && pa < sizeof ram && len <= sizeof ram - pa);
}
