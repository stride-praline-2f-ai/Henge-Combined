"""Run the 17 #241 fixtures against both layout predicates, without a GPU."""
from pathlib import Path
import subprocess,sys,tempfile,re
engine,upstream=sys.argv[1:]
def read(repo,pin,name):
    return subprocess.check_output(['git','-C',repo,'show',pin+':'+name],text=True)
pr='0a4dd8403ffe37961bd891bb0bf330572fbac6cc'
src=read(engine,'75f050accbf679dd63c907d261310d5e8292ee11','devices/pvg_metal.m')
expr=src.split('static BOOL linear_texture_fits(')[1].split('BOOL ok = ')[1].split(';')[0]
expr=expr.replace('t.width','width').replace('t.height','height')
code=read(upstream,pr,'tests/test_pvg_linear_layout.c')
cases=re.findall(r'assert\(hv_pvg_linear_layout\(([^)]+)\) == (HV_PVG_LINEAR_\w+)\);',code)
assert len(cases)==17
with tempfile.TemporaryDirectory() as tmp:
    path=Path(tmp)
    (path/'pvg_linear_layout.h').write_text(read(upstream,pr,'devices/pvg_linear_layout.h'))
    helper="""
static unsigned views,copies,invalid,rejected;
static void classify(int expected,uint64_t width,uint64_t height,uint64_t bpp,
                     uint64_t offset,uint64_t row,uint64_t length,uint64_t align){
    int ok = """ +expr+ """;
    if (expected == HV_PVG_LINEAR_VIEW) { assert(ok); views++; }
    if (expected == HV_PVG_LINEAR_COPY) { assert(!ok); copies++; }
    if (expected == HV_PVG_LINEAR_INVALID) { if (ok) invalid++; else rejected++; }
}
"""
    checks=''.join('    classify('+kind+','+values+');\n' for values,kind in cases)
    checks+='    printf("230 predicate: views %u, missing copies %u, invalid accepted %u, invalid rejected %u\\n",views,copies,invalid,rejected);\n'
    code=code.replace('int main(void)',helper+'int main(void)').replace('    return 0;',checks+'    return 0;')
    (path/'layout.c').write_text(code)
    subprocess.run(['cc','-std=c11','-Wall','-Wextra','-Werror','-fsanitize=undefined','-fno-sanitize-recover=all','layout.c','-o','layout'],cwd=tmp,check=True)
    subprocess.run(['./layout'],cwd=tmp,check=True)
