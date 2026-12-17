// SPDX-License-Identifier: GPL-2.0-or-later
// Uses the same assembly programs and register seed across the four engines.
// Reset before each workload, never inside the steady-state timed loop.
#include "harness.h"
#include <assert.h>
#include <stdlib.h>
#include <time.h>
DECLARE_PROGRAM(bench_calls);
DECLARE_PROGRAM(bench_mem);
DECLARE_PROGRAM(bench_dispatch);
DECLARE_PROGRAM(bench_loop);
DECLARE_PROGRAM(bench_adjacent);
extern const char bench_programs_begin[], bench_programs_finish[];
static const TestProgram programs[] = {
    TEST_PROGRAM(bench_calls), TEST_PROGRAM(bench_mem), TEST_PROGRAM(bench_dispatch), TEST_PROGRAM(bench_loop), TEST_PROGRAM(bench_adjacent)
};
extern unsigned long long study_words;
static HvMachine m;
static HvCpu init, native, jit;
static void user(HvCpu *c) { c->el=0; c->spsel=0; }
int main(void) {
    assert(!hv_machine_init(&m, 4 << 20));
    m.chain=1;
    uint8_t *stack=aligned_alloc(16384,65536);
    assert(stack && !hv_machine_add_ram(&m,(uintptr_t)bench_programs_begin,
             bench_programs_finish-bench_programs_begin,(void *)bench_programs_begin,1));
    assert(!hv_machine_add_ram(&m,(uintptr_t)stack,65536,stack,0));
    for (unsigned i=0;i<5;i++) {
        const TestProgram *p=&programs[i];
        memset(&init,0,sizeof init);
        seed_cpu(&init,i+1,(uintptr_t)stack+32768);
        native=init;
        memset(stack,0,65536);
        hv_native_run(&native,p->native);
        memset(stack,0,65536);
        uint64_t previous = study_words;
        assert(!run_jit(&m,p,&init,&jit,user));
        assert(jit.x[0]==native.x[0] && jit.x[5]==native.x[5]);
        uint64_t n0=m.stats.translations, ready=study_words;
        const unsigned batch=192;
        uint64_t c=clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID);
        uint64_t t=clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW);
        for(unsigned r=0;r<batch;r++){
            memset(stack,0,65536);
            memcpy(jit.x,init.x,sizeof jit.x);
            memcpy(jit.v,init.v,sizeof jit.v);
            jit.sp=init.sp; jit.nzcv=init.nzcv; jit.fpcr=init.fpcr; jit.fpsr=init.fpsr;
            jit.pc=(uintptr_t)p->start;
            assert(hv_run(&jit)==HV_EXIT_HALT);
            assert(jit.x[0]==native.x[0] && jit.x[5]==native.x[5]);
        }
        t=clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)-t;
        c=clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID)-c;
        assert(c && t && m.stats.translations==n0 && study_words==ready && ready > previous);
        printf("{\"workload\":\"%s\",\"ns\":%.2f,\"thread_ns\":%.2f,\"words\":%llu}\n",p->name,(double)t/batch,(double)c/batch,(unsigned long long)(study_words - previous));
    }
    hv_machine_free(&m); free(stack);
    return 0;
}
