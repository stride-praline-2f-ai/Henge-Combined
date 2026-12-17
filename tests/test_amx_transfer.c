// SPDX-License-Identifier: GPL-2.0-or-later
// Compare synthetic discontiguous guest RAM against a pinned software model.
#include <assert.h>
#include <stdio.h>
#include "../review/compatibility/amx_transfer.h"
#include "emulate.h"
uint32_t AMX_VER;
#define ENTRY(name) extern void emulate_AMX_##name(amx_state *, uint64_t)
ENTRY(LDX); ENTRY(LDY); ENTRY(STX); ENTRY(STY);
ENTRY(LDZ); ENTRY(STZ); ENTRY(LDZI); ENTRY(STZI);
static void (*const model[])(amx_state *, uint64_t) = {
    emulate_AMX_LDX, emulate_AMX_LDY, emulate_AMX_STX, emulate_AMX_STY,
    emulate_AMX_LDZ, emulate_AMX_STZ, emulate_AMX_LDZI, emulate_AMX_STZI
};
static uint8_t backing[2][65536];
static unsigned page, denied;
static int writing;
static uint8_t *resolve(void *unused, uint64_t va, unsigned len, int store) {
    (void)unused;
    assert(store == writing && len && va < 2*page && va%page + len <= page);
    return va >= page && denied ? NULL : backing[1-va/page] + va%page;
}
int main(void) {
    _Static_assert(sizeof(amx_state)==sizeof(MatrixRegisters), "model register layout");
    MatrixRegisters regs, before;
    amx_state ref;
    _Alignas(256) uint8_t bytes[256];
    unsigned ok=0, faults=0;
    for (unsigned i=0; i<sizeof before; ++i)
        ((uint8_t *)&before)[i]=(uint8_t)(i*43 + i/64*17 + i/16);
    for (page=4096; page<=65536; page*=4)
    for (AMX_VER=1; AMX_VER<=4; ++AMX_VER)
    for (unsigned op=0; op<8; ++op)
    for (unsigned ctrl=0; ctrl<256; ++ctrl) {
        writing = op==2 || op==3 || op==5 || op==7;
        unsigned left = op<6 && (ctrl&64) ? 128 : 31;
        uint64_t arg = ((uint64_t)ctrl<<56) | (page-left);
        for (unsigned i=0;i<256;++i) bytes[i]=(uint8_t)(i*71+ctrl);
        memcpy(backing[1]+page-left,bytes,left);
        memcpy(backing[0],bytes+left,256-left);
        regs = before;
        memcpy(&ref,&before,sizeof ref);
        denied=1;
        if (left==31 || (op<2 && AMX_VER>=2 && (ctrl&16))) {
            assert(matrix_transfer(&regs,AMX_VER,op,arg,page,resolve,NULL)==MATRIX_MAPPING);
            assert(!memcmp(&regs,&before,sizeof regs) && !memcmp(backing[1]+page-left,bytes,left));
            assert(!memcmp(backing[0],bytes+left,256-left));
            ++faults;
        }
        denied=0;
        assert(matrix_transfer(&regs,AMX_VER,op,arg,page,resolve,NULL)==MATRIX_OK);
        model[op](&ref, ((uint64_t)ctrl<<56) | (uintptr_t)bytes);
        assert(!memcmp(&regs,&ref,sizeof regs) && !memcmp(backing[1]+page-left,bytes,left));
        assert(!memcmp(backing[0],bytes+left,256-left));
        ++ok;
    }
    assert(matrix_transfer(&regs,4,0,(1ull<<62)|1,4096,resolve,NULL)==MATRIX_ALIGNMENT);
    assert(matrix_transfer(&regs,4,0,(1ull<<56)-1,4096,resolve,NULL)==MATRIX_OPERAND);
    assert(matrix_transfer(&regs,4,8,0,4096,resolve,NULL)==MATRIX_OPERAND);
    printf("AMX software transfers matched %u cases with %u second-page rejections\n",ok,faults);
}
