// SPDX-License-Identifier: GPL-2.0-or-later
// Linux harness for extracted host/vm.c loops. No guest, GPU, GIC or real CPU timers.
#include <assert.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdint.h>
#include <stdio.h>
#include <unistd.h>

enum { cores = 4 };
typedef struct { uint64_t timer_due; int exit_req; } HvCpu;
typedef struct {
    int ncpus, stats_interval, big_lock_on;
    HvCpu *cpus[cores];
    struct { int active; } percpu[cores];
    struct { int kick_src[3]; } stats;
    struct { int on; } qos;
} HvMachine;
static HvCpu cpus[cores];
static HvMachine m = {.ncpus = cores};
static _Atomic int kicker_stopped, requests;
static uint64_t mach_absolute_time(void) { return 100; }
#if FORK
static const int ncpus = cores;
static _Atomic int kicker_waiting;
static pthread_mutex_t kicker_mu = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t kicker_cv = PTHREAD_COND_INITIALIZER;
#define hv_proc_sample_all(machine) assert(0)
#endif
#include "loop.inc"

static void start_cpu(int i) {
    __atomic_store_n(&m.percpu[i].active, 1, __ATOMIC_SEQ_CST);
#if FORK
    wake_kicker();
#endif
}

static void wait_for_exit(int i) {
    while (!__atomic_load_n(&cpus[i].exit_req, __ATOMIC_SEQ_CST)) usleep(100);
}

int main(void) {
    pthread_t thread;
    for (int i = 0; i < cores; ++i) m.cpus[i] = &cpus[i];
    assert(pthread_create(&thread, NULL, kicker_thread, NULL) == 0);
#if FORK
    while (!atomic_load(&kicker_waiting)) usleep(100);
    wake_kicker(); // No CPU became active. Recheck the predicate.
#else
    while (!atomic_load(&requests)) usleep(100);
#endif
    int before = atomic_load(&requests);
    usleep(250000);
    int idle = atomic_load(&requests) - before;
    printf("%s idle 250 ms: %d timer sleep requests\n", FORK ? "BlkDev9" : "228", idle);
    assert(FORK ? idle == 0 : idle > 0);
    for (int n = 0; n < 256; ++n) {
        int i = n % cores;
        __atomic_store_n(&cpus[i].timer_due, 90, __ATOMIC_SEQ_CST);
        __atomic_store_n(&cpus[i].exit_req, 0, __ATOMIC_SEQ_CST);
        start_cpu(i);
        wait_for_exit(i);
        __atomic_store_n(&m.percpu[i].active, 0, __ATOMIC_SEQ_CST);
#if FORK
        while (!atomic_load(&kicker_waiting)) usleep(100);
#endif
    }
#if FORK
    stop_kicker();
#else
    atomic_store(&kicker_stopped, 1);
#endif
    assert(pthread_join(thread, NULL) == 0);
    puts("256 activations and stop passed");
#if FORK
    for (int n = 0; n < 256; ++n) {
        atomic_store(&kicker_stopped, 0);
        assert(pthread_create(&thread, NULL, kicker_thread, NULL) == 0);
        if (n % 2) while (!atomic_load(&kicker_waiting)) usleep(100);
        stop_kicker();
        assert(pthread_join(thread, NULL) == 0);
    }
    puts("256 immediate or parked teardown cycles passed");
#endif
}
