/* Identical guest programs on the exact B26 and B27 sources. */
#include "dispatch.h"
#include <assert.h>
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdatomic.h>
#include <sched.h>
static HvMachine vm;
static HvCpu workers[6];
static uint64_t ns[6];
static atomic_int ready,go;
static unsigned count, loops;
#define BASE 0x100000ull
static void *task(void *arg) {
    HvCpu *c=arg;
    atomic_fetch_add(&ready,1);
    while (!atomic_load(&go)) sched_yield();
    uint64_t start=clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID);
    for (unsigned i=0;i<count;i++) {
        c->pc=BASE;
        c->x[2]=loops;
        int result=hv_run(c);
        assert(result==HV_EXIT_HALT && c->x[2]==0 && c->pc==vm.stop_pc);
    }
    ns[c->index]=clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID)-start;
    return NULL;
}
int main(int argc,char **argv) {
    assert(argc==2);
    assert(!hv_machine_init(&vm,16<<20));
    uint32_t *code=aligned_alloc(16384,16384);
    assert(code);
    memset(code,0,16384);
    for (int i=0;i<16;i++) code[i]=0x91000463; /* add x3,x3,#1 */
    code[16]=0xf1000442; /* subs x2,x2,#1 */
    code[17]=0x54fffde1; /* b.ne -17 */
    assert(!hv_machine_add_ram(&vm,BASE,16384,code,1));
    vm.stop_pc=BASE+72;
    for (unsigned i=0;i<6;i++) hv_cpu_reset_index(&workers[i],&vm,i);
    HvCpu *first=&workers[0];
    first->pc=BASE+16; first->x[2]=1;
    assert(hv_run(first)==HV_EXIT_HALT && first->x[3]==12);
    first->pc=BASE; first->x[2]=1;
    assert(hv_run(first)==HV_EXIT_HALT && first->x[3]==28);
    unsigned prefix=0;
    for (int i=0;i<vm.nblocks;i++) if (vm.blocks[i].va==BASE) prefix=vm.blocks[i].ninsns;
    fprintf(stderr,"B%s overlapping prefix guest instructions=%u\n",argv[1],prefix);
    if (!strcmp(argv[1],"27")) assert(prefix==4);
    hv_flush_blocks(&vm);
    /* Benchmark a fresh loop. No overlap with the preceding correctness case. */
    for (int i=0;i<6;i++) {
        workers[i].pc=BASE; workers[i].x[2]=10;
        assert(hv_run(&workers[i])==HV_EXIT_HALT);
    }
    for (unsigned n=1;n<=6;n+=5) for (int kind=0;kind<2;kind++) {
        count=kind ? 50000 : 8;
        loops=kind ? 1 : 250000;
        for (int t=0;t<5;t++) {
            pthread_t threads[6];
            atomic_store(&go,0); atomic_store(&ready,0);
            for (unsigned i=0;i<n;i++) {
                workers[i].x[3]=0;
                assert(!pthread_create(threads+i,NULL,task,&workers[i]));
            }
            while ((unsigned)atomic_load(&ready)!=n) sched_yield();
            uint64_t start=clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW);
            atomic_store(&go,1);
            uint64_t total=0;
            for (unsigned i=0;i<n;i++) {
                pthread_join(threads[i],NULL);
                assert(workers[i].x[3]==16ull*count*loops);
                total+=ns[i];
            }
            uint64_t wall=clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)-start;
            printf("%s,%u,%s,%u,%llu,%llu,%llu\n",argv[1],n,kind?"dispatch":"compute",t,
                   16ull*n*count*loops,(unsigned long long)wall,(unsigned long long)total);
        }
    }
    hv_machine_free(&vm);
    free(code);
    return 0;
}
