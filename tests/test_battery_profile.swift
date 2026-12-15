import Foundation

enum Device { static let maxDisplayRefreshHz = 120 }
enum HengeLog { static func log(_ category: String, _ message: String) {} }

@main
struct BatteryProfileTests {
    static func main() throws {
        let id = UUID().uuidString
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(id, isDirectory: true)
        let preferences = UserDefaults(suiteName: id)!
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer {
            try? FileManager.default.removeItem(at: folder)
            preferences.removePersistentDomain(forName: id)
        }
        let source = URL(fileURLWithPath: CommandLine.arguments[1])
        let directives = try String(contentsOf: source, encoding: .utf8)
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && !$0.hasPrefix("#") }
        precondition(directives.sorted() == ["HV_HZ=30", "HV_SYNC_WAIT=1", "HV_WFI_SPIN=0"])
        let file = folder.appendingPathComponent("henge-env.txt")
        let keys = ["HV_HZ", "HV_WFI_SPIN", "HV_SYNC_WAIT"]
        let keep = ["HV_FLUSH", "HV_QOS", "HV_STATS", "HV_COMPACT_JIT_METADATA",
                    "HV_SUPERBLOCKS", "HV_PVG_TRACE_FILE"]
        func read(_ names: [String]) -> [String] {
            names.map { name in getenv(name).map { String(cString: $0) } ?? "<unset>" }
        }
        func apply() {
            EngineTuning.apply(defaults: preferences, documents: folder)
        }
        for hz in [0, 30, 60, 120] {
            for spin in [-1, 0, 1] {
                preferences.removePersistentDomain(forName: id)
                if hz > 0 { preferences.set(hz, forKey: EngineTuning.refreshKey) }
                if spin >= 0 { preferences.set(spin == 1, forKey: EngineTuning.wfiSpinKey) }
                let original = preferences.dictionaryRepresentation() as NSDictionary
                apply()
                let normal = read(keys)
                let untouched = read(keep)
                precondition(normal[0] == String(hz == 0 ? 60 : hz) && normal[2] == "2")
                if spin == 1 { precondition(normal[1] == "50") }
                if spin == 0 { precondition(normal[1] == "0") }
                try FileManager.default.copyItem(at: source, to: file)
                for _ in 0..<2 {
                    apply()
                    precondition(read(keys) == ["30", "0", "1"])
                    precondition(read(keep) == untouched)
                    precondition(original.isEqual(preferences.dictionaryRepresentation() as NSDictionary))
                }
                try FileManager.default.removeItem(at: file)
                apply()
                precondition(read(keys) == normal && read(keep) == untouched)
            }
        }
        print("PASS battery profile load, reapply and removal for 12 preference combinations")
    }
}
