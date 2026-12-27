"""Standalone Apple Compression + GCD snapshot RAM integration fixture for macOS."""
import hashlib, sys, tempfile, subprocess as sp
from pathlib import Path
lab=Path(__file__).resolve().parent
root=Path(sys.argv[1]).resolve()
def take(s,a,b):
    i=s.index(a)
    return s[i:s.index(b,i)]
with tempfile.TemporaryDirectory() as folder:
    tmp=Path(folder)
    (tmp/'host').mkdir()
    for name,digest in [('snapshot.c','3e350c8c764c641b03ee135735996c4cbfa63593d94069c7301128371ab15ec6'),
                        ('pack26.h','82dbd23a7ad9ee996aa5890bd4202627ec8ffcf122d00b09daf3547a1344c5fc')]:
        data=(root/'host'/name).read_bytes()
        if hashlib.sha256(data).hexdigest()!=digest:
            sys.exit('Unexpected assembled B28 host/'+name)
        (tmp/'host'/name).write_bytes(data)
    path=tmp/'host/snapshot.c'
    old=path.read_text()
    sp.run(['git','apply','--whitespace=error',str(lab/'B28-snapshot.patch')],cwd=tmp,check=True)
    for v,src in enumerate([old,path.read_text()]):
        code='#include <stdint.h>\n#include <assert.h>\n'+take(src,'#include <compression.h>','#include "pvg_lite.h"')
        code+=take(src,'#define PAGE','typedef struct SnapHeader')+take(src,'typedef struct SecHdr','/* A CPU')
        code+='typedef struct {uint64_t pa,size; uint8_t *host;} HvRam;\n'
        code+=take(src,'typedef struct W {','static void w_section')+take(src,'typedef struct R {','static int r_section_any')
        code+=take(src,'static int page_zero','/* ---- devices')
        code+=(lab/'pipeline.c').read_text().replace('VERSION',str(v))
        (tmp/f'v{v}.c').write_text(code)
    flags=['-DHV_SNAPSHOT_SAMPLE_RAW=1'] if '--sample' in sys.argv else []
    sp.run(['clang',*flags,'-std=gnu11','-fblocks','-O2','-Ihost','v0.c','v1.c','-lcompression','-o','pipeline'],cwd=tmp,check=True)
    sp.run(['./pipeline'],cwd=tmp,check=True)
