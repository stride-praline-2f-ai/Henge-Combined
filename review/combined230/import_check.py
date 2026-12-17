"""Run iDream's ZIP preflight on synthetic archives. No Apple software or device data."""
import sys,tempfile,subprocess,zipfile
from pathlib import Path
src=(Path(sys.argv[1])/'ios/Henge/Installer.swift').read_text()
methods=src[src.index('    fileprivate static func zipProblem'):src.index('    private static func failure(',src.index('    fileprivate static func zipProblem'))]
with tempfile.TemporaryDirectory() as tmp:
    folder=Path(tmp)
    sw=folder/'main.swift'
    sw.write_text('import Foundation\nenum Preflight {\n'+methods+'''\n}
for name in CommandLine.arguments.dropFirst() {
    print(Preflight.zipProblem(URL(fileURLWithPath:name)) == nil ? "passes" : "rejected")
}
''')
    exe=folder/'preflight'
    subprocess.run(['swiftc',*(['-static-stdlib'] if sys.platform=='linux' else []),sw,'-o',exe],check=True)
    expected={'other':'rejected','truncated':'rejected','name-only':'passes','restore-only':'passes','blank':'rejected'}
    for name in expected:
        file=folder/name
        with zipfile.ZipFile(file,'w') as z:
            if name!='blank':
                z.writestr({'other':'note.txt','restore-only':'Restore.plist'}.get(name,'BuildManifest.plist'),'ordinary text')
        if name=='truncated': file.write_bytes(file.read_bytes()[:-12])
    results=subprocess.check_output([exe,*[folder/name for name in expected]],text=True).splitlines()
    for name,actual in zip(expected,results,strict=True):
        print(name,actual)
        assert actual==expected[name]
