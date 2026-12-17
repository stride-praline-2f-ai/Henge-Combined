import Foundation

enum Device { static let maxDisplayRefreshHz = 120 }
enum HengeLog { static func log(_ category: String, _ message: String) {} }

@main
struct OverrideProbe {
    static func main() throws {
        let suite = UUID().uuidString
        let d = UserDefaults(suiteName: suite)!
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(suite)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer {
            try? FileManager.default.removeItem(at: root)
            d.removePersistentDomain(forName: suite)
        }
        let file = root.appendingPathComponent("henge-env.txt")
        unsetenv("HV_HOIST_CHECK")
        func run() -> String {
            EngineTuning.apply(defaults: d, documents: root, lowPower: false)
            return getenv("HV_HOIST_CHECK").map { String(cString: $0) } ?? "absent"
        }
        let initial = run()
        try "HV_HOIST_CHECK=0\n".write(to: file, atomically: true, encoding: .utf8)
        let forced = run()
        try FileManager.default.removeItem(at: file)
        let after = run()
        print("Loop override initially \(initial), with file \(forced), after removal \(after)")
        precondition(initial == "absent" && forced == "0")
        print(after == initial ? "Restored" : "Stale override reproduced")
    }
}
