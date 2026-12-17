"""Reproduce the pinned iDream root selection on generated files, never real app data."""
from pathlib import Path
import sys, subprocess, tempfile
s=(Path(sys.argv[1])/'ios/Henge/Machines.swift').read_text()
body=s.split('nonisolated static let root: URL = {',1)[1].split('    }()',1)[0]
for key, name in [('documentDirectory','docs'), ('applicationSupportDirectory','support')]:
    old=f'fm.urls(for: .{key}, in: .userDomainMask)[0]'
    assert body.count(old)==1
    body=body.replace(old, f'sandbox.appendingPathComponent("{name}")')
assert 'fm.urls(' not in body
with tempfile.TemporaryDirectory() as tmp:
    base=Path(tmp)
    source=base/'Root.swift'
    source.write_text("""import Foundation
func migrate(_ sandbox: URL) -> URL {
""" + body + """
}
print(migrate(URL(fileURLWithPath: CommandLine.arguments[1])).path)
""")
    exe=base/'root'
    subprocess.run(['swiftc',*(['-static-stdlib'] if sys.platform=='linux' else []),source,'-o',exe],check=True)
    for mode in ['clean','same-name','blocked','duplicate-VM']:
        root=base/mode
        src=root/'support/Machines'
        dst=root/'docs/Machines'
        item='test-VM/disk.img' if mode=='duplicate-VM' else 'Restore images/test.ipsw'
        (src/item).parent.mkdir(parents=True)
        (src/item).write_bytes(b'original')
        if mode=='blocked':
            dst.mkdir(parents=True)
            (dst/'Restore images').write_bytes(b'blocked')
        elif mode!='clean':
            (dst/item).parent.mkdir(parents=True)
            (dst/item).write_bytes(b'other')
        result=subprocess.check_output([exe,root],text=True).strip()
        assert result==str(dst)
        def content(path):
            return path.read_text() if path.is_file() else 'absent'
        print(mode, 'previous:',content(src/item),'visible:',content(dst/item))
