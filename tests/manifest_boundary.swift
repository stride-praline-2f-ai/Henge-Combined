import Foundation

@main enum ManifestBoundary {
    static func main() async throws {
        let file = URL(fileURLWithPath: CommandLine.arguments[1])
        let over = URL(fileURLWithPath: CommandLine.arguments[2])
        let size = Int64(try file.resourceValues(forKeys: [.fileSizeKey]).fileSize!)
        let arrived = DispatchSemaphore(value: 0)
        let proceed = DispatchSemaphore(value: 0)
        let checker = RestoreImageValidation { url, _ in
            arrived.signal()
            precondition(proceed.wait(timeout: .now()+10) == .success)
            return hv_ipsw_validate(url.path, "26B123") == 0
        }
        let task = Task.detached {
            await checker.verifyPromotion(file, directory: file.deletingLastPathComponent(),
                                          build: "26B123", bytes: size)
        }
        precondition(arrived.wait(timeout: .now()+10) == .success)
        task.cancel()
        proceed.signal()
        let accepted = await task.value
        precondition(!accepted)
        let exact = await RestoreImageValidation.shared.inspect(file, build: "26B123")
        let oversized = await RestoreImageValidation.shared.inspect(over, build: "26B123")
        precondition(exact == size && oversized == nil)
        print("128 MiB manifest with 1024 identities: cancel, reopen and one-byte overflow passed")
    }
}
