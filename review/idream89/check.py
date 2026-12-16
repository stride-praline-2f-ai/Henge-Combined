"""Run against the reconstructed 229 source after applying combined.patch."""
from pathlib import Path
import sys, tempfile, subprocess
root = Path(sys.argv[1]) / "ios/Henge"
subprocess.run(["swiftc","-frontend","-parse", *[root/p for p in ("Installer.swift","SettingsView.swift","JIT/JITBootstrap.swift")]],check=True)
jit=(root/"JIT/JITBootstrap.swift").read_text()
policy=jit[jit.index("    static let defaultCodeCacheMB"):jit.index("    /// True once the region")]
policy=policy.replace("static let","let").replace("ProcessInfo.processInfo.physicalMemory >> 20","physical").replace("Entitlements.memoryLimitAtLaunch","limit << 20").replace("UserDefaults.standard.object(forKey: codeCacheKey) as? Int","saved").replace("Bundle.main.bundleIdentifier","bundle")
installer=(root/"Installer.swift").read_text()
branch=installer[installer.index("                if attempt == 1 &&"):installer.index("                try Task.checkCancellation()",installer.index("                if attempt == 1 &&"))]
src="""
import Foundation
enum HengeLog { static func log(_ key:String, _ text:String) {} }
func cache(_ physical:Int, _ limit:Int, _ saved:Int?, _ isLiveContainer:Bool = false, _ bundle:String? = nil) -> Int {
""" + policy + """
return jitBytes >> 20
}
struct MachineStorageSafety { static func isRegularFile(_ file:Bool, within root:Int) -> Bool {file} }
struct RestoreImageValidation {
    static let shared = RestoreImageValidation()
    func validatedSize(of part:Bool, expectedBuild:Bool) -> Int? {expectedBuild ? 32 : nil}
}
class Download {var ran = false
    func run() async throws {ran = true}
}
func attemptDownload(_ attempt:Int, _ part:Bool, _ valid:Bool) async throws -> Bool {
let approvedRoot = 1, r = (id:valid, name:"sample"), d = Download()
""" + branch + """
return d.ran
}
@main struct Check {
static func main() async throws {
for size in stride(from:512,through:1792,by:256) {
    precondition(cache(15416,16380,size) == size)
    precondition(cache(7644,6000,size) == min(size,1024))
}
precondition(cache(15416,16380,nil) == 1536)
precondition(cache(15416,16380,nil,true) == 1024)
precondition(cache(15416,16380,nil,false,"org.LiveContainer") == 1024)
precondition(cache(15416,3499,nil) == 512)
precondition(cache(15416,5500,nil) == 1536)
precondition(cache(15416,5499,nil) == 1024)
precondition(cache(15416,16380,999) == 512)
for attempt in [1,2] { for regular in [true,false] { for valid in [true,false] {
    let ran = try await attemptDownload(attempt,regular,valid)
    precondition(ran == (attempt != 1 || !regular || !valid))
}}}
print("19 cache checks and 8 download decisions passed")
}}
"""
with tempfile.TemporaryDirectory() as tmp:
    path=Path(tmp)/"Check.swift"
    path.write_text(src)
    subprocess.run(["swiftc",*(["-static-stdlib"] if sys.platform.startswith("linux") else []),"-parse-as-library",path,"-o",path.with_suffix("")],check=True)
    subprocess.run([path.with_suffix("")],check=True)
