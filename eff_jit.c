/* Use the current branch's MMU, JIT execution, fast paths and reset helpers. */
#define main original_memory_tests
#include "test_mem.c"
#undef main
#include <assert.h>
#include "translate.h"
extern unsigned measured_words(void);
static HvMachine machine;
static HvCpu guest;
static uint8_t expected[DATA_SIZE];
static unsigned offset_for(unsigned off) {
    return off < 16384 ? off : off + 16384; /* second VA page skips a PA page */
}
int main(void) {
    const uint32_t loads[]={0x39400003,0x79400003,0xb9400003,0xf9400003,0xa9401003};
    uint32_t cbz=0xb4000003;
    assert(hv_branch_retarget(&cbz,-262144) && ((cbz>>5)&0x7ffff)==262144);
    assert(!hv_branch_retarget(&cbz,-262145) && !hv_branch_retarget(&cbz,262144));
    assert(!hv_machine_init(&machine, 8<<20));
    data=aligned_alloc(16384, DATA_SIZE);
    pt=aligned_alloc(16384, PT_SIZE);
    uint32_t *code=aligned_alloc(16384, 16384);
    assert(data && pt && code);
    memset(code,0,16384);
    for (unsigned i=0; i<5; i++) {
        code[2*i]=loads[i];
        code[2*i+1]=loads[i] & ~(1u<<22); /* STR or STP */
    }
    assert(!hv_machine_add_ram(&machine,0x100000,16384,code,1));
    assert(!hv_machine_add_ram(&machine,DATA_PA,DATA_SIZE,data,0));
    assert(!hv_machine_add_ram(&machine,PT_PA,PT_SIZE,pt,0));
    ttbr0=pt_alloc();
    map_page(0x100000,0x100000);
    map_page(0x2000000,DATA_PA);
    map_page(0x2004000,DATA_PA+32768);
    hv_cpu_reset(&guest,&machine);
    mmu_on(&guest);
    unsigned cases=0, words=0;
    for(unsigned k=0;k<10;k++) {
        unsigned bytes=1u<<(k/2);
        uint64_t pc=0x100000+4*k;
        machine.stop_pc=pc+4;
        for(unsigned round=0;round<2;round++) {
            hv_tlb_flush(&guest);
            for(unsigned tail=20;tail>0;tail--) {
                unsigned base=16384-tail;
                for (unsigned i=0;i<DATA_SIZE;i++) expected[i]=(uint8_t)(i*7+31+round+(i>>14));
                memcpy(data,expected,DATA_SIZE);
                guest.pc=pc;
                guest.x[0]=0x2000000+base;
                guest.x[3]=0xdceba9876543210full;
                guest.x[4]=0x1122334455667788ull;
                uint64_t values[2]={0,0};
                if (k&1) memcpy(values,&guest.x[3],16);
                for (unsigned j=0;j<bytes;j++) {
                    unsigned idx=offset_for(base+j);
                    if (k&1) expected[idx]=((uint8_t *)values)[j];
                    else ((uint8_t *)values)[j]=expected[idx];
                }
                int exit_code=hv_run(&guest);
                assert(exit_code==HV_EXIT_HALT && guest.pc==machine.stop_pc);
                assert(guest.x[3]==values[0] && (bytes<16 || guest.x[4]==values[1]));
                assert(!memcmp(expected,data,DATA_SIZE));
                if (!round && tail==20) words+=measured_words();
                cases++;
            }
        }
    }
    assert(cases==400 && words && machine.nblocks>=10);
    assert(machine.compact_jit_metadata == atoi(getenv("HV_COMPACT_JIT_METADATA")));
    if (machine.direct_enabled) {
        assert(guest.dm && guest.dm_slots && !guest.dm->failures);
        assert(guest.dm_mask+1 == machine.direct_start*DM_MIB);
    }
    printf("JIT window=%u compact=%d direct=%d late=%d recheck=%d tlbt=%d cases=%u words=%u\n",
        machine.direct_start,machine.compact_jit_metadata,machine.direct_enabled,machine.direct_late,hv_knob[HV_K_RECHECK],hv_knob[HV_K_TLBT],cases,words);
#ifdef EFFICIENCY_BUILD
    /* Two failed reservations before one stop-the-world flush constitute
       a single overflow. An ordinary coherency reset counts separately. */
    assert(!machine.jit_overflows);
    hv_flush_blocks(&machine);
    assert(!machine.jit_overflows && !machine.nblocks);
    machine.jit.limit=16;
    assert(hv_jit_reserve(&machine.jit,16));
    assert(!hv_jit_reserve(&machine.jit,2));
    assert(!hv_jit_reserve(&machine.jit,2));
    hv_flush_blocks(&machine);
    assert(machine.jit_overflows==1 && !machine.jit.used);
    hv_flush_blocks(&machine);
    assert(machine.jit_overflows==1);
    guest.pc=0x100000;
    machine.stop_pc=guest.pc+4;
    guest.x[0]=0x2000000+16383;
    assert(hv_run(&guest)==HV_EXIT_HALT && guest.pc==machine.stop_pc && guest.x[3]==data[16383]);
#endif
    hv_machine_free(&machine);
    free(data);free(pt);free(code);
    return 0;
}
