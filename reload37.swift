import Foundation
enum Device {
    static var modelIdentifier = "test"
    static var maxDisplayRefreshHz = 120
}
enum HengeLog { static func log(_ category: String, _ message: String) {} }
@main enum Reload {
    static func main() throws {
        let id = UUID().uuidString
        let d = UserDefaults(suiteName:id)!
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(id)
        try FileManager.default.createDirectory(at:tmp,withIntermediateDirectories:true)
        defer { d.removePersistentDomain(forName:id); try? FileManager.default.removeItem(at:tmp) }
        let file = tmp.appendingPathComponent("henge-env.txt")
        func value(_ key:String) -> String { getenv(key).map { String(cString:$0) } ?? "absent" }
        func apply() {
            EngineTuning.apply(defaults:d,documents:tmp,eligible:false)
            print("RELOAD37",["HV_RANGE_DROP","HV_ALLOW_ALL_CPUS","HV_NO_RAS","HV_HZ","HV_FLUSH"].map { $0+"="+value($0) })
        }
        apply()
        try "HV_RANGE_DROP=128\nHV_ALLOW_ALL_CPUS=1\nHV_NO_RAS=1\nHV_HZ=120\nHV_FLUSH=1".write(to:file,atomically:true,encoding:.utf8)
        apply()
        try FileManager.default.removeItem(at:file)
        apply()
    }
}
