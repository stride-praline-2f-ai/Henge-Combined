"""Isolated classification and synthetic plist checks. Never opens a guest image."""
from pathlib import Path
import subprocess, sys, tempfile
lev, blk = sys.argv[1:]
def source(repo,rev,path):
    return subprocess.check_output(['git','-C',repo,'show',rev+':'+path])
with tempfile.TemporaryDirectory() as root:
    d=Path(root)
    d.joinpath('gl.h').write_bytes(source(lev,'20e5530f185f1b93286802edb37079c588176ead','devices/gl_personality.h'))
    for name in ('amx.c','amx.h'):
        d.joinpath(name).write_bytes(source(blk,'9b585f8f8f318eb38f30d5a60b1392f30bb032f9','core/'+name))
    d.joinpath('check.c').write_text(r'''
#include <assert.h>
#include <stdio.h>
#include "amx.h"
#include "gl.h"
int main(void) {
    unsigned allowed = 0;
    for (unsigned i=0;i<4096;i++) {
        unsigned insn=0x00201000u+i;
        assert(!!hv_amx_copyable(insn)==(i==0x220 || i==0x221));
        allowed+=hv_amx_copyable(insn);
    }
    assert(allowed==2);
    uint8_t sample[]="guard<dict>\n<string>AppleParavirtGPU</string>\n"
        "                                                                                           "
        "<string>paravirtualizedgraphics,gpu</string></dict>guard";
    size_t n=sizeof sample-1;
    for (size_t j=0;j<n-5;j++) {
        uint8_t copy[sizeof sample]; memcpy(copy,sample,sizeof copy);
        assert(hv_gl_personality_patch(copy,j)==HV_GL_NOT_FOUND);
        assert(!memcmp(copy,sample,sizeof copy));
    }
    uint8_t shortDict[]="x<dict><string>AppleParavirtGPU</string><string>paravirtualizedgraphics,gpu</string></dict>";
    assert(hv_gl_personality_patch(shortDict,sizeof shortDict-1)==HV_GL_NO_ROOM);
    assert(hv_gl_personality_patch(sample,n)==HV_GL_PATCHED);
    assert(!memcmp(sample,"guard",5) && !memcmp(sample+n-5,"guard",5));
    assert(hv_gl_personality_patch(sample,n)==HV_GL_PRESENT);
    puts("4096 AMX encodings, synthetic GL metadata bounds and repeat passed");
}
''')
    subprocess.run(['cc','-D_GNU_SOURCE','-std=c11','-Wall','-O1','-fsanitize=address,undefined','-fno-sanitize-recover=all',*(['-no-pie'] if sys.platform=='linux' else []),'check.c','amx.c','-o','check'],cwd=d,check=True)
    subprocess.run(['./check'],cwd=d,check=True,timeout=10)
