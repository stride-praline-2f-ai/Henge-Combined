"""Run from any directory. Pass a clean, assembled Build 28 source tree as argv[1]."""
import sys, tempfile, subprocess as sp, platform, hashlib
from pathlib import Path
root=Path(sys.argv[1]).resolve()
lab=Path(__file__).resolve().parent
def section(s,a,b):
    start=s.index(a)
    return s[start:s.index(b,start)]
with tempfile.TemporaryDirectory() as folder:
    tmp=Path(folder)
    (tmp/'host').mkdir()
    for name,digest in [('snapshot.c','3e350c8c764c641b03ee135735996c4cbfa63593d94069c7301128371ab15ec6'),
                        ('pack26.h','82dbd23a7ad9ee996aa5890bd4202627ec8ffcf122d00b09daf3547a1344c5fc')]:
        data=(root/'host'/name).read_bytes()
        if hashlib.sha256(data).hexdigest()!=digest:
            sys.exit('Expected unmodified B28 host/'+name+' after all overlays')
        (tmp/'host'/name).write_bytes(data)
    path=tmp/'host/snapshot.c'
    old=path.read_text()
    sp.run(['git','apply','--whitespace=error',str(lab/'B28-snapshot.patch')],cwd=tmp,check=True)
    new=path.read_text()
    assert 'sl[k].h.raw ? (void *)sl[k].raw_source : sl[k].out' in new
    code=section(old,'#define PAGE','#define TAG')+section(old,'typedef struct ChunkHdr','/* A CPU')+section(old,'typedef struct R {','static int r_section(')
    code+=section(new,'static int page_zero','static int slots_alloc')
    code+=section(old,'static void chunk_pack','static double pack_secs').replace('chunk_pack(', 'original_pack(')
    code+=section(old,'static int chunk_unpack','static double read_secs').replace('chunk_unpack(', 'original_unpack(')
    code+=section(new,'/* Lab flag only.','/* Aggregate on the serial')
    code+=section(new,'/* Apple COMPRESSION_LZ4','static double read_secs')
    (tmp/'extract.h').write_text(code)
    flags=['-lcompression'] if platform.system()=='Darwin' else ['-l:liblz4.so.1']
    if '--sample' in sys.argv: flags+=['-DHV_SNAPSHOT_SAMPLE_RAW=1']
    if '--sanitize' in sys.argv: flags+=['-fsanitize=address,undefined','-fno-omit-frame-pointer']
    sp.run(['cc','-std=gnu11','-O2','-Wall','-Wextra','-I'+folder,'-I'+folder+'/host',str(lab/'check.c'),'-o','check',*flags],cwd=tmp,check=True)
    sp.run(['./check'],cwd=tmp,check=True)
