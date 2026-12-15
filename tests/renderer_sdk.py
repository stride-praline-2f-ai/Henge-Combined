"""Compare ARM64 instructions in unlinked iPhoneOS object files."""
from collections import defaultdict
from pathlib import Path
import hashlib, os, re, struct, subprocess

def run(*args, **kwargs):
    return subprocess.check_output(args, text=True, **kwargs).strip()

def text_section(path):
    raw = path.read_bytes()
    assert raw[:4]==b'\xcf\xfa\xed\xfe'
    off=32
    for _ in range(struct.unpack_from('<I',raw,16)[0]):
        cmd,length=struct.unpack_from('<II',raw,off)
        if cmd==0x19:
            for j in range(struct.unpack_from('<I',raw,off+64)[0]):
                name,_,addr,n,start=struct.unpack_from('<16s16sQQI',raw,off+72+80*j)
                if name.rstrip(b'\0')==b'__text':
                    assert n>0 and start+n<=len(raw)
                    return raw[start:start+n]
        off+=length
    raise ValueError(path)

sdks={}
for app in sorted(Path('/Applications').glob('Xcode*.app')):
    if not re.match(r'Xcode[_-]?27|Xcode.app',app.name):continue
    dev=str(app/'Contents/Developer')
    env=dict(os.environ,DEVELOPER_DIR=dev)
    if not (Path(dev)/'Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS.sdk').exists():continue
    sdk=run('xcrun','--sdk','iphoneos','--show-sdk-version',env=env)
    print('Found',app,run('xcodebuild','-version',env=env),sdk,flush=True)
    if sdk.startswith('27.'):sdks[sdk]=env
assert sdks
paths=['devices/pvg_metal.o','devices/pvg_lite.o','core/dispatch.o','core/mmu.o','core/translate.o','core/machine.o','core/memop.o','host/jit_region.o']
cases=defaultdict(dict)
for build,sha in [('212','6c70d83'),('222','bb80f0a'),('228','59375e8')]:
    run('git','switch','--detach',sha)
    for sdk,env in sdks.items():
        output=Path('build')/(build+'-'+sdk)
        run('make','-j4','IB='+str(output),*(str(output/p) for p in paths),env=env)
        for obj in paths:
            data=text_section(output/obj)
            cases[obj][build,sdk]=data
            print('Object',build,sdk,obj,len(data),hashlib.sha256(data).hexdigest()[:16],flush=True)
for obj,group in cases.items():
    for sdk in sdks:
        print('Same SDK',sdk,obj,'212=222',group['212',sdk]==group['222',sdk],'212=228',group['212',sdk]==group['228',sdk])
        if obj.startswith(('core/','host/')):
            assert group['212',sdk]==group['222',sdk]==group['228',sdk]
    if '27.1' in sdks and '27.2' in sdks:
        print('Different SDK',obj,{b:group[b,'27.1']==group[b,'27.2'] for b in ('212','222','228')})
