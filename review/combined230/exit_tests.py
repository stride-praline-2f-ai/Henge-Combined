"""Add test-only loop fixtures to a throwaway checkout of Combined 230.
Adapted from BlkDev9/Henge 67c39121, with register and bit branches too.
The production translator and default selection are unchanged.
"""
from pathlib import Path
import subprocess
tree=subprocess.check_output(['git','rev-parse','HEAD^{tree}'],text=True).strip()
if tree != '0334a72f46e43b2ada804a69b23314153b38ab13':
    raise SystemExit('expected the reconstructed 230 tree')
subprocess.run(['git','diff','--exit-code','HEAD'],check=True)
asm=Path('tests/jit_programs.S')
c=Path('tests/test_jit.c')
def insert(src, marker, extra):
    if src.count(marker)!=1:
        raise ValueError(marker)
    return src.replace(marker,extra+marker)
cases={'kickflags':'b.ne 1b','kickreg':'cbnz x2, 1b','kickbit':'tbnz x2, #0, 1b'}
blocks=''
for name,branch in cases.items():
    blocks+=f"""
PROGRAM {name}
    mov x2, #30
    mov w4, #1
1:  subs x2, x2, #1
    str w4, [x0, #960]
    {branch}
    mov x0, #0
    mov x4, #0
END {name}
"""
asm.write_text(insert(asm.read_text(),'    .p2align 14\n_jit_programs_finish:',blocks+'\n'))
decl=''.join(f'DECLARE_PROGRAM({n});\n' for n in cases)
decl+='''_Static_assert(offsetof(HvCpu, exit_req) == 960, "fixture offset");
static void self_address(HvCpu *cpu) { cpu->x[0] = (uint64_t)(uintptr_t)cpu; }
static const TestProgram kicks[] = {
''' + ''.join(f'    TEST_PROGRAM({n}),\n' for n in cases) + '};\n'
s=insert(c.read_text(),'DECLARE_PROGRAM(arith);',decl)
s=insert(s,'    /* PAC: compare',r'''    printf("effective hoist = %d\n", hv_knob[HV_K_HOIST]);
    static HvCpu initial, ref;
    static _Alignas(16384) HvCpu translated;
    hv_machine_add_ram(&m, (uint64_t)(uintptr_t)&translated, sizeof translated, &translated, 0);
    for (size_t i = 0; i < sizeof kicks / sizeof kicks[0]; ++i) {
        const TestProgram *p = &kicks[i];
        seed_cpu(&initial, 77 + i, sp);
        ref = initial;
        self_address(&ref);
        hv_native_run(&ref, p->native);
        int bad = run_jit(&m, p, &initial, &translated, self_address);
        if (!bad) bad = compare_cpus(p->name, &ref, &translated);
        if (ref.exit_req != 1 || ref.x[2] != (i == 2 ? 28 : 0)) bad = 1;
        printf("%s exit test %s\n", p->name, bad ? "FAIL" : "ok");
        failed += bad != 0;
    }
''')
c.write_text(s)
