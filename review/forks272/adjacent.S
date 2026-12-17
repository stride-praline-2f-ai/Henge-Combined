// Same-page, contiguous reads alternating with paired writes, then fold
// all four registers into the result checked against native execution.
PROGRAM bench_adjacent
    sub x1, sp, #128
    mov x2, #60000
    mov x0, #0
1:  ldr x3, [x1]
    ldr x4, [x1, #8]
    ldr x5, [x1, #16]
    ldr x6, [x1, #24]
    add x3, x3, x2
    add x4, x4, #1
    eor x5, x5, x2
    sub x6, x6, #3
    stp x3, x4, [x1]
    stp x5, x6, [x1, #16]
    eor x0, x0, x3
    add x0, x0, x4
    eor x0, x0, x5
    add x0, x0, x6
    subs x2, x2, #1
    b.ne 1b
END bench_adjacent
