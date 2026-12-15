// Test-only adapter for Linux Foundation, which lacks FileHandle.bytes.lines.
// GuestConnection only uses this on its dedicated stdin reader task for JSON lines.
import Foundation
import Glibc

extension FileHandle {
    struct StdinLines {
        let lines: AsyncThrowingStream<String, Error>
    }

    var bytes: StdinLines {
        precondition(self === FileHandle.standardInput || fileDescriptor == 0)
        return StdinLines(lines: AsyncThrowingStream { continuation in
            DispatchQueue.global().async {
                var line: [UInt8] = []
                var byte: UInt8 = 0
                while true {
                    let n = Glibc.read(STDIN_FILENO, &byte, 1)
                    if n == 0 { break }
                    if n < 0 {
                        if errno == EINTR { continue }
                        continuation.finish(throwing: POSIXError(.EIO))
                        return
                    }
                    if byte == 10 {
                        if case .terminated = continuation.yield(String(decoding: line, as: UTF8.self)) { return }
                        line.removeAll(keepingCapacity: true)
                    } else {
                        line.append(byte)
                    }
                }
                continuation.finish()
            }
        })
    }
}
