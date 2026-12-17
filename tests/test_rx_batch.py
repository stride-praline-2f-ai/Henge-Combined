"""Exercise the production queue poll with partial acceptance, wrap and a paused guest."""
import subprocess, tempfile
from pathlib import Path
s = Path("host/net_slirp.c").read_text()
source = """
#include <stdlib.h>
#include <stdint.h>
#include <assert.h>
#include <pthread.h>
#include <stdio.h>
#define QUEUE 128
""" + s[s.index("typedef struct Frame"):s.index("typedef struct Timer")] + """
static Queue to_guest = {.mu=PTHREAD_MUTEX_INITIALIZER};
static int net=1, budget, hv_net_rx_frames;
static int hv_virtio_net_receive_batch(int n,const uint8_t *const *f,const uint32_t *l,int count) {
    assert(n && count <= 32);
    int take=count < budget ? count : budget;
    for(int i=0; i<take; i++) assert(l[i]==1 && *f[i]==i+hv_net_rx_frames);
    return take;
}
""" + s[s.index("void hv_net_poll("):s.index("int hv_net_attach(")] + """
int main(void) {
    to_guest.head=to_guest.tail=UINT32_MAX-8;
    for(int i=0;i<91;i++) {
        Frame *f=&to_guest.f[to_guest.tail++ % QUEUE];
        f->data=malloc(1); f->len=1; *f->data=i;
    }
    hv_net_poll(); assert(!hv_net_rx_frames);
    budget=5; hv_net_poll(); assert(hv_net_rx_frames==5);
    budget=32; hv_net_poll(); assert(hv_net_rx_frames==37);
    hv_net_poll(); hv_net_poll(); hv_net_poll();
    assert(hv_net_rx_frames==91 && to_guest.head==to_guest.tail);
    puts("RX ordering, counter rollover, backpressure and empty poll passed");
}
"""
with tempfile.TemporaryDirectory() as d:
    subprocess.run(["cc","-std=c11","-Wall","-Werror","-pthread","-fsanitize=address,undefined","-fno-sanitize-recover=all","-x","c","-","-o",d+"/rx"],input=source,text=True,check=True)
    subprocess.run([d+"/rx"],check=True,timeout=10)
