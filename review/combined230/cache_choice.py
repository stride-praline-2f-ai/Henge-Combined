"""Run original and patched EngineTuning against two synthetic Macs, in separate processes."""
from pathlib import Path
import os,sys,subprocess,tempfile
test=r'''
enum HengeLog { static func log(_ area: String,_ text: String) {} }
let a=UUID(), b=UUID()
func run(_ id: UUID) -> String {
    EngineTuning.apply()
    EngineTuning.setTransCache(for:id)
    return String(cString:getenv("HV_TRANS_CACHE")!)
}
let path=URL(fileURLWithPath:CommandLine.arguments[1]).appendingPathComponent("henge-env.txt")
let one=run(a), two=run(b)
try "HV_TRANS_CACHE=/file-choice".write(to:path,atomically:true,encoding:.utf8)
precondition(run(a)=="/file-choice")
try FileManager.default.removeItem(at:path)
let three=run(b)
let switched=one.hasSuffix(a.uuidString+".cache") && two.hasSuffix(b.uuidString+".cache")
let restored=three.hasSuffix(b.uuidString+".cache")
print("per-VM selection:", switched, "file override: true, removal:", restored)
if CommandLine.arguments[2]=="patched" {
    precondition(switched && restored)
    UserDefaults.standard.set("HV_TRANS_CACHE=/settings-choice",forKey: EngineTuning.extraKey)
    precondition(run(a)=="/settings-choice")
    UserDefaults.standard.removeObject(forKey: EngineTuning.extraKey)
    precondition(run(b)==two)
    precondition(run(a)==one)
}
'''
with tempfile.TemporaryDirectory() as tmp:
    base=Path(tmp)
    for name,src in zip(['original','patched'],sys.argv[1:],strict=True):
        text=(Path(src)/'ios/Henge/EngineTuning.swift').read_text()
        old='FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]'
        assert text.count(old)==2
        swift=base/'main.swift'
        swift.write_text(text.replace(old,'URL(fileURLWithPath:CommandLine.arguments[1])')+test)
        exe=base/name
        subprocess.run(['swiftc',*(['-static-stdlib'] if sys.platform=='linux' else []),swift,'-o',exe],check=True)
        env=os.environ.copy()
        env.pop('HV_TRANS_CACHE',None)
        subprocess.run([exe,base,name],check=True,env=env)
