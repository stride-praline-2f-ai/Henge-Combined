"""Extend the differential test fixture in an isolated CI checkout only."""
import random
import sys
from pathlib import Path

root = Path(sys.argv[1]) / 'tests'
asm, driver = root / 'segment_mem.S', root / 'test_segment_mem.c'
a, c = asm.read_text(), driver.read_text()
assert a.count('PROGRAM edgewalk') == 1 and c.count('TEST_PROGRAM(edgewalk),') == 1
rng = random.Random(273)
programs = []
# Exclude SP, x0 (data), x1/x2 (bases) and the Darwin platform register.
regs = [x for x in range(3, 31) if x != 18]
for seed in range(48):
    name = 'memory_run_%02d' % seed
    body = ['PROGRAM ' + name, '    add x1, x0, #4, lsl #12', '    sub x1, x1, #128',
            '    add x2, x0, #8, lsl #12', '    sub x2, x2, #128']
    for run in range(12):
        base = rng.choice([1,2])
        direction = rng.choice(['ld','st'])
        length = 2 + (seed + run) % 9
        for i in range(length):
            x,y = rng.sample(regs,2)
            kind, reg, scale = rng.choice([('rb','w',1),('rh','w',2),('r','w',4),('r','x',8),('p','x',8)])
            # Include post-index, zero, page-end, crossing and irregular gaps.
            offset = rng.choice([0, 128-scale, 128, 120, 248, 264, 504, 776, 992])
            offset -= offset % scale
            operands = f'{reg}{x}' + (f', x{y}' if kind == 'p' else '')
            if kind == 'p':
                offset = min(504, offset)
            mode = rng.randrange(6)
            if mode == 0:
                address = f'[x{base}], #{scale}'
            elif mode == 1:
                address = f'[x{base}, #-{scale}]!'
            else:
                address = f'[x{base}, #{offset}]'
            body.append(f'    {direction}{kind} {operands}, {address}')
        if run % 3 == 0:
            body.append('    eor x15, x15, x7')
    body.append('END ' + name)
    programs.append('\n'.join(body))
    c = c.replace('DECLARE_PROGRAM(edgewalk);', f'DECLARE_PROGRAM({name});\nDECLARE_PROGRAM(edgewalk);')
    c = c.replace('TEST_PROGRAM(edgewalk),', f'TEST_PROGRAM({name}), TEST_PROGRAM(edgewalk),')
asm.write_text(a.replace('PROGRAM mmio', '\n\n'.join(programs)+'\n\nPROGRAM mmio'))
driver.write_text(c)
