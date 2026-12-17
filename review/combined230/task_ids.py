"""Check the exact DeleteTask ID expression against #133 without a Metal host."""
import subprocess, tempfile, sys, re
from pathlib import Path
sha='75f050accbf679dd63c907d261310d5e8292ee11'
patch=Path(__file__).resolve().with_name('delete-task.patch')
with tempfile.TemporaryDirectory() as tmp:
    root=Path(tmp)
    source=root/'devices/pvg_metal.m'
    source.parent.mkdir()
    source.write_bytes(subprocess.check_output(['git','-C',sys.argv[1],'show',sha+':devices/pvg_metal.m']))
    for adapted in (False,True):
        if adapted: subprocess.run(['git','apply',patch],cwd=root,check=True)
        expressions=re.findall(r'op == 0x20 && n >= 4\) \{[^{}]*?\[r removeTask:(.+?)\];',source.read_text())
        assert len(expressions)==1
        c="""#include <stdint.h>
#include <stdio.h>
int main(void) {
    unsigned misses=0;
    for (uint32_t id=1;id<=65535;id++) {
        const uint32_t args[]={id};
        uint32_t removed = """ + expressions[0] + """;
        if (removed!=id) ++misses;
    }
    printf("%u",misses);
}
"""
        (root/'ids.c').write_text(c)
        subprocess.run(['cc','-std=c11','-Wall','-Werror','ids.c','-o','ids'],cwd=root,check=True)
        misses=int(subprocess.check_output(['./ids'],cwd=root))
        print(expressions[0],misses,'mismatches across IDs 1 through 65535')
        assert misses==(0 if adapted else 65535)
