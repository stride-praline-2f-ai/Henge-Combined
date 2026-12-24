#define main normal_suite
#include "tests/test_direct.c"
#undef main
int main(void) {
    setup();
    configure(&cpu);
    unsigned randstate=31415;
    for (int i=0;i<25000;i++){
        unsigned r=rand_r(&randstate);
        unsigned index=(r>>4)&2047;
        uint64_t va = (K & ~((1ull<<25)-1)) + index*DM_PAGE;
        unsigned pg=8+rand_r(&randstate)%24;
        unsigned ap=r & 3, device=(r>>16)%8==1;
        int el=(r>>12)&1, pan=(r>>14)&1;
        cpu.pstate_extra=pan?HV_PSTATE_PAN:0;
        map_page(va,pg,ap,device);
        int table=hv_tlb_table(&cpu,el);
        uint64_t pa=0;
        unsigned fsc=hv_mmu_access(&cpu,va,HV_ACC_READ,el,&pa);
        int ok=el?!(pan && (ap & 1)):(ap & 1);
        assert(!fsc==ok);
        uint64_t *load=probe(&cpu,va,table,0);
        uint64_t *store=probe(&cpu,va,table,1);
        assert(!!load == (ok&&!device));
        assert(!!store == (ok&&!device&&!(ap&2)));
        if(store) *store=r;
        if(load) assert(*(volatile uint64_t*)load==*(volatile uint64_t*)pt(pg));
        if (i%3==0) {
            hv_tlb_flush_small_range(&cpu,va-1,2,-1);
            assert(!probe(&cpu,va,table,0));
        }
        if(i%91==0){
            hv_tlb_flush(&cpu);
            for(int j=0;j<cpu.dm->count;j++) for(int l=0;l<3;l++)
                assert(!cpu.dm->slots[j].tag[l][0] && !cpu.dm->slots[j].tag[l][1]);
        }
    }
    printf("25000 randomized remap/permission cases passed, %llu remaps\n",(unsigned long long)cpu.dm->maps);
    return 0;
}
