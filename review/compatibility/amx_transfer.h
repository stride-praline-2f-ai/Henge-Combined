// SPDX-License-Identifier: GPL-2.0-or-later
// Experimental software transfer layer. No JIT or host AMX instructions.
// Encoding reference https://github.com/corsix/amx/blob/483714bb051da088d08a66724b22dd08a5db3c99/ldst.md
#pragma once
#include <stdint.h>
#include <string.h>

typedef struct {
    uint8_t x[8][64], y[8][64], z[64][64];
} MatrixRegisters;

enum MatrixResult { MATRIX_OK, MATRIX_OPERAND, MATRIX_ALIGNMENT, MATRIX_MAPPING };
// Caller owns the mapping lock or pins each span until return. Only ordinary
// RAM can be returned, after checking permissions for the requested direction.
// Backings must be stable, disjoint from registers and non-overlapping.
typedef uint8_t *(*MatrixResolve)(void *, uint64_t, unsigned, int);

static inline enum MatrixResult matrix_transfer(MatrixRegisters *regs, unsigned version,
        unsigned op, uint64_t operand, unsigned page, MatrixResolve resolve, void *context) {
    if (!regs || !resolve || version < 1 || version > 4 || op > 7 ||
        !(page == 4096 || page == 16384 || page == 65536)) return MATRIX_OPERAND;
    const uint64_t mask = (1ull << 56) - 1;
    const uint64_t base = operand & mask;
    const unsigned control = operand >> 56;
    const int store = op == 2 || op == 3 || op == 5 || op == 7;
    const unsigned multi = op < 6 && (control & 64);
    const unsigned quad = multi && op < 2 && version >= 2 && (control & 16);
    const unsigned count = quad ? 4 : multi ? 2 : 1;
    const unsigned stride = op < 2 && version >= 3 && (control & 32) ? 8 / count : 1;
    const unsigned bytes = 64 * count;
    if (multi && (base & 127)) return MATRIX_ALIGNMENT;
    if (bytes - 1 > mask - base) return MATRIX_OPERAND;
    unsigned first = page - (base & (page - 1));
    if (first > bytes) first = bytes;
    uint8_t *a = resolve(context, base, first, store);
    if (!a) return MATRIX_MAPPING;
    uint8_t *b = NULL;
    if (first < bytes) {
        b = resolve(context, base + first, bytes - first, store);
        if (!b) return MATRIX_MAPPING;
    }
    uint8_t tmp[256];
    if (!store) {
        memcpy(tmp, a, first);
        if (b) memcpy(tmp + first, b, bytes - first);
    }
    if (op >= 6) {
        // Interleaved Z pairs alternate words between two rows.
        for (unsigned w = 0; w < 16; ++w) {
            uint8_t *word = &regs->z[(control & 62) + (w & 1)][(control & 1) * 32 + (w / 2) * 4];
            if (store) memcpy(tmp + 4*w, word, 4);
            else memcpy(word, tmp + 4*w, 4);
        }
    } else {
        uint8_t (*bank)[64] = op >= 4 ? regs->z : (op & 1) ? regs->y : regs->x;
        for (unsigned i = 0; i < count; ++i) {
            uint8_t *row = bank[(control + i*stride) & (op >= 4 ? 63 : 7)];
            if (store) memcpy(tmp + 64*i, row, 64);
            else memcpy(row, tmp + 64*i, 64);
        }
    }
    if (store) {
        memcpy(a, tmp, first);
        if (b) memcpy(b, tmp + first, bytes - first);
    }
    return MATRIX_OK;
}
