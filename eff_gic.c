#include <assert.h>
#include <stdio.h>
static unsigned scans;
#include "measured_gic.h"
static HvMachine vm;
static HvCpu cores[HV_MAX_CPUS];
static unsigned wakes[HV_MAX_CPUS];
void hv_cpu_wake(HvCpu *cpu) { wakes[cpu->index]++; }
int hv_machine_add_mmio(HvMachine *m, uint64_t pa, uint64_t size, void *opaque,
                        uint64_t (*read)(void *, uint64_t, unsigned),
                        void (*write)(void *, uint64_t, uint64_t, unsigned), const char *name) {
    m->nmmio++;(void)pa;(void)size;(void)opaque;(void)read;(void)write;(void)name;
    return 0;
}
static void check_lines(HvGic *g) {
    int irq[8],fiq[8];
    unsigned before[8];
    for (int c=0;c<vm.ncpus;c++) {
        irq[c]=vm.percpu[c].irq_line;
        fiq[c]=vm.percpu[c].fiq_line;
        before[c]=wakes[c];
    }
    hv_gicv3_update(g);
    for (int c=0;c<vm.ncpus;c++) {
        assert(irq[c]==vm.percpu[c].irq_line && fiq[c]==vm.percpu[c].fiq_line);
        assert(before[c]==wakes[c]);
    }
}
static void run(int n) {
    memset(&vm,0,sizeof vm);
    memset(wakes,0,sizeof wakes);
    vm.ncpus=n;
    HvGic *g=hv_gicv3_create(&vm,0,0);
    g->ctlr=3;
    for (int c=0;c<n;c++) {
        cores[c].index=cores[c].mpidr=c;
        vm.cpus[c]=&cores[c];
        HvGicCpu *k=&g->cpu[c];
        k->pmr=255;
        k->igrpen0=k->igrpen1=1;
        for (int i=0;i<32;i++) {
            k->enabled[i]=1;
            k->group[i]=i&1;
            k->priority[i]=50+i;
        }
    }
    scans=0;
    for (int j=0;j<1000;j++) {
        int c=j%n;
        hv_gicv3_set_ppi(g,c,27,1);
        assert(vm.percpu[c].irq_line);
        assert(icc_read(&vm,&cores[c],R(3,0,12,12,0))==27);
        hv_gicv3_set_ppi(g,c,27,0);
        icc_write(&vm,&cores[c],R(3,0,12,12,1),27);
        assert(!vm.percpu[c].irq_line);
    }
    unsigned total=0;
    for(int c=0;c<n;c++) total+=wakes[c];
    assert(total==(n==1?0:1000));
    printf("GIC cpus=%d timer_cycles=1000 priority_scans=%u wake_calls=%u block_bytes=%zu\n",n,scans,total,sizeof(HvBlock));
#ifdef ORIGINAL
    assert(scans==1000u*(5*n+1));
    assert(sizeof(HvBlock)==80);
#else
    assert(scans==5000 && sizeof(HvBlock)==64);
    hv_gicv3_set_ppi(g,-1,27,1);
    hv_gicv3_set_ppi(g,HV_MAX_CPUS,27,1);
#endif
    /* A split EOI keeps the interrupt active until a private DIR. Re-enable
       a pending PPI through the target's redistributor and change PMR. */
    scans=0;
    for (int j=0;j<1000;j++) {
        int c=j%n;
        uint64_t addr=((uint64_t)c<<17)+0x10000;
        HvCpu *cpu=&cores[c];
        icc_write(&vm,cpu,R(3,0,12,12,4),2);
        redist_write(g,addr+0x180,1u<<27,4);
        hv_gicv3_set_ppi(g,c,27,1);
        assert(!vm.percpu[c].irq_line);
        redist_write(g,addr+0x100,1u<<27,4);
        assert(vm.percpu[c].irq_line);
        icc_write(&vm,cpu,R(3,0,4,6,0),0);
        assert(!vm.percpu[c].irq_line);
        icc_write(&vm,cpu,R(3,0,4,6,0),255);
        assert(vm.percpu[c].irq_line);
        assert(icc_read(&vm,cpu,R(3,0,12,12,0))==27);
        icc_write(&vm,cpu,R(3,0,12,12,1),27);
        assert(g->cpu[c].active[27] && !vm.percpu[c].irq_line);
        icc_write(&vm,cpu,R(3,0,12,11,1),27);
        assert(!g->cpu[c].active[27] && vm.percpu[c].irq_line);
        hv_gicv3_set_ppi(g,c,27,0);
        icc_write(&vm,cpu,R(3,0,12,12,4),0);
        assert(!vm.percpu[c].irq_line);
    }
    printf("GIC cpus=%d split_cycles=1000 priority_scans=%u\n",n,scans);
#if !defined(ORIGINAL) && !defined(DRAFT)
    assert(scans==12000);
#endif
    for (int i=32;i<40;i++) {
        g->group[i]=i&1;
        g->priority[i]=24+i;
        g->enabled[i]=1;
        g->spi_on[0]|=1ull<<i;
    }
    hv_gicv3_set_irq(g,33,1);
    assert(vm.percpu[0].irq_line);
    uint64_t reg=0x6000+8*33;
    dist_write(g,reg,n-1,4);
#ifdef ORIGINAL
    hv_gicv3_update(g);
#else
    assert(vm.percpu[n-1].irq_line && vm.percpu[0].irq_line==(n==1));
    check_lines(g);
    dist_write(g,reg+4,42,4);
    assert(dist_read(g,reg,8)==((42ull<<32)|(n-1)));
    dist_write(g,reg,1ull<<31,8);
    assert(vm.percpu[0].irq_line);
    check_lines(g);
    uint64_t end=0x6000+8*HV_GIC_NUM_IRQS;
    dist_write(g,end-8,43,8);
    assert(dist_read(g,end-8,8)==43);
    dist_write(g,end,1,8);
    assert(dist_read(g,end,8)==0);
#endif
    hv_gicv3_set_irq(g,33,0);
    /* A shared interrupt acknowledged before rerouting must become visible
       on the new target only when the original CPU deactivates it. */
    icc_write(&vm,&cores[0],R(3,0,12,12,4),2);
    dist_write(g,reg,0,8);
    hv_gicv3_set_irq(g,33,1);
    assert(icc_read(&vm,&cores[0],R(3,0,12,12,0))==33);
    icc_write(&vm,&cores[0],R(3,0,12,12,1),33);
    dist_write(g,reg,n-1,8);
    assert(!vm.percpu[n-1].irq_line);
    icc_write(&vm,&cores[0],R(3,0,12,11,1),33);
    assert(vm.percpu[n-1].irq_line);
    hv_gicv3_set_irq(g,33,0);
    icc_write(&vm,&cores[0],R(3,0,12,12,4),0);
    icc_write(&vm,&cores[0],R(3,0,12,11,5),(1ull<<40)|(3ull<<24));
    for(int i=0;i<n;i++) assert(vm.percpu[i].irq_line==(i!=0));
    check_lines(g);
    uint32_t seed=17;
    for(int j=0;j<50000;j++) {
        seed=seed*1664525u+1013904223u;
        int c=(seed>>9)%n, id=32+((seed>>12)&7), level=(seed>>20)&1;
        HvCpu *cpu=&cores[c];
        switch ((seed>>24)%11) {
        case 0: case 1: hv_gicv3_set_ppi(g,c,16+((seed>>14)&15),level); break;
        case 2: hv_gicv3_set_irq(g,id,level); break;
        case 3: hv_gicv3_pend(g,id); break;
        case 4: dist_write(g,0x6000+8*id,c,8);
#ifdef ORIGINAL
            hv_gicv3_update(g);
#endif
            break;
        case 5: icc_write(&vm,cpu,R(3,0,4,6,0),seed&255); break;
        case 6: icc_write(&vm,cpu,R(3,0,12,11,5),((uint64_t)(seed&15)<<24)|((seed>>5)&255)); break;
        case 7: icc_write(&vm,cpu,R(3,0,12,12,4),2*level); break;
        case 8: redist_write(g,((uint64_t)c<<17)+0x10000+(level?0x100:0x180),1u<<(seed&31),4); break;
        case 9: icc_write(&vm,cpu,R(3,0,12,11,1),seed%40); break;
        default: {
            int fiq=vm.percpu[c].fiq_line;
            unsigned got=icc_read(&vm,cpu,fiq?R(3,0,12,8,0):R(3,0,12,12,0));
            check_lines(g);
            if (got!=SPURIOUS) icc_write(&vm,cpu,fiq?R(3,0,12,8,1):R(3,0,12,12,1),got);
            break;
        }}
        check_lines(g);
    }
    pthread_mutex_destroy(&g->mu);
    free(g);
}
int main(void) {
    run(1); run(4); run(8);
    puts("GIC 150000 mixed actions vs full refresh OK");
}
