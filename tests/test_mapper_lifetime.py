"""Compile a trusted iDream checkout's actual unmap and ACK logic against a mock GPU queue."""
from pathlib import Path
import os
import subprocess
import sys
import tempfile

source = (Path(sys.argv[1]) / 'devices/pvg_lite.c').read_text()
start = source.index('static void do_mapper(')
end = source.index('/* Device work no doorbell', start)
definitions = r"""
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <stdatomic.h>

typedef struct { unsigned ncpus, wakes; } HvMachine;
typedef struct { uint32_t unmapped[4]; uint64_t fences[5]; unsigned retired, pending; } HvPvgMetal;
typedef struct {
    HvMachine *m;
    _Atomic(HvPvgMetal *) metal;
    uint64_t io_regs[8], mapper_seen;
    uint32_t mapper_waiting;
    int tally, *gic, iosfc_irq;
} HvPvgLite;
static uint32_t ring[4][4];
static void *hv_phys_ptr(HvMachine *m, uint64_t pa, uint64_t length) {
    (void)m;
    assert(pa >= 4096 && pa < 4096 + sizeof ring && length == 16);
    return ring[(pa-4096)/16];
}
static void hv_pvg_metal_unmap(HvPvgMetal *metal, uint32_t id) {
    assert(metal->retired < 4);
    metal->unmapped[metal->retired++] = id;
}
static void hv_pvg_metal_after_gpu(HvPvgMetal *metal, HvPvgLite *p, uint64_t want) {
    assert(metal->pending < 5 && p->mapper_waiting);
    metal->fences[metal->pending++] = want;
}
static void hv_gicv3_pend(int *irq, int num) { assert(num == 17); ++*irq; }
static void hv_machine_wake(HvMachine *m) { m->wakes++; }
"""
checks = r"""
static void exercise(unsigned cpus) {
    HvMachine m = {.ncpus = cpus};
    HvPvgMetal gpu = {0};
    int irq = 0;
    HvPvgLite p = {.m = &m, .gic = &irq, .iosfc_irq = 17, .io_regs = {4096,4}};
    ring[0][0] = 1;
    ring[1][0] = 2; ring[1][1] = 72;
    ring[2][0] = 1;
    ring[3][0] = 2; ring[3][1] = 84;
    p.io_regs[3] = 1;
    do_mapper(&p);
    assert(irq == 1 && p.io_regs[4] == 1);
    atomic_store(&p.metal, &gpu);
    p.io_regs[3] = 2;
    do_mapper(&p);
    p.io_regs[3] = 3;
    do_mapper(&p);
    assert(gpu.retired == 1 && gpu.unmapped[0] == 72 && gpu.pending == 2);
    assert(irq == 1 && p.io_regs[4] == 1 && p.mapper_waiting == 2);
    hv_pvg_lite_mapper_done(&p, gpu.fences[0]);
    assert(irq == 2 && p.io_regs[4] == 2);
    ring[0][0] = 2; ring[0][1] = 96;
    p.io_regs[3] = 5;
    do_mapper(&p);
    assert(gpu.retired == 3 && gpu.unmapped[1] == 84 && gpu.unmapped[2] == 96);
    assert(p.io_regs[4] == 2 && gpu.pending == 3 && p.mapper_waiting == 2);
    hv_pvg_lite_mapper_done(&p, gpu.fences[2]);
    hv_pvg_lite_mapper_done(&p, gpu.fences[1]); /* late completion cannot rewind */
    assert(irq == 4 && p.io_regs[4] == 5 && !p.mapper_waiting);
    assert(m.wakes == (cpus == 1 ? 3 : 0));
    ring[1][0] = 1;
    p.io_regs[3] = 6;
    do_mapper(&p);
    assert(irq == 5 && p.io_regs[4] == 6 && gpu.pending == 3);
    p.io_regs[4] = 0; p.io_regs[3] = 1;
    do_mapper(&p);
    assert(irq == 5 && p.io_regs[4] == 0 && gpu.retired == 4);
    hv_pvg_lite_mapper_done(&p, gpu.fences[3]);
    assert(irq == 6 && p.io_regs[4] == 1 && !p.mapper_waiting);
}
int main(void) {
    exercise(1);
    exercise(2);
    puts("PASS mapper: deferred ACK, no replay, wrap, reset, late completion and CPU wake");
}
"""
with tempfile.TemporaryDirectory() as tmp:
    main = Path(tmp) / 'mapper.c'
    main.write_text(definitions + source[start:end] + checks)
    binary = Path(tmp) / 'test'
    subprocess.run([os.environ.get('CC', 'cc'), '-std=c11', '-Wall', '-Wextra', '-Werror',
                    '-fsanitize=address,undefined', '-fno-sanitize-recover=all',
                    str(main), '-o', str(binary)], check=True)
    subprocess.run([str(binary)], check=True)
