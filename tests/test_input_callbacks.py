"""Run the production wheel and microphone request logic with controlled Swift callbacks.
No hardware, user preferences or iOS recording permission are accessed.
"""
from pathlib import Path
import subprocess
import sys
import tempfile


def between(text, start, end):
    first = text.index(start)
    return text[first:text.index(end, first)]


src = Path(sys.argv[1]) / 'ios' / 'Henge'
wheel = (src / 'Hardware.swift').read_text()
mic = between((src / 'Sharing.swift').read_text(), 'final class MicForwarder', 'final class CameraForwarder')
swift = """
final class UserDefaults {
    static let standard = UserDefaults()
    var flags: Set<String> = []
    func bool(forKey key: String) -> Bool { flags.contains(key) }
}
final class Wheel {
    static let traceInput = false
    struct Session { let scrollScale: Float = 1 }
    let session = Session()
    var time = 1.0
    var events: [[Int32]] = []
    var scrollsLogged = 0
    typealias CFTimeInterval = Double
    func CACurrentMediaTime() -> Double { time }
    enum HengeLog { static func log(_ k: String, _ v: String) {} }
    func henge_vm_mouse_scroll(_ x: Int32, _ y: Int32) { events.append([x,y]) }
    func send(_ x: Float, _ y: Float) { scrolled(x, y) }
"""
for key in ('static let reverseKey', 'static let disableWheelKey', 'private var lastScrollX',
            'private var scrollRestX', 'private var lastScrollTime'):
    swift += between(wheel, key, '\n') + '\n'
swift += between(wheel, '    private func scrolled(', '\n}') + '\n}\n'
swift += """
let w = Wheel(), prefs = UserDefaults.standard
w.send(0, 0.6)
prefs.flags.insert(Wheel.disableWheelKey)
w.send(5, 2)
prefs.flags.remove(Wheel.disableWheelKey)
w.send(0, 0.6)
w.send(.nan, .infinity)
precondition(w.events.isEmpty)
w.send(0, 0.5)
w.send(4, 0.1)
prefs.flags.insert(Wheel.reverseKey)
w.send(0, 9)
precondition(w.events == [[0,1],[4,0],[0,-8]])
w.send(0.4,0)
w.time += 1
w.send(0.6,0)
precondition(w.events.count == 3)
print("Hardware wheel disable, re-enable, reversal, invalid values and remnant expiry passed")

final class AVAudioSession {
    static let instance = AVAudioSession()
    static func sharedInstance() -> AVAudioSession { instance }
    var pending: [(Bool) -> Void] = []
    func requestRecordPermission(_ done: @escaping (Bool) -> Void) { pending.append(done) }
}
final class Queue {
    var work: [() -> Void] = []
    func async(_ task: @escaping () -> Void) { work.append(task) }
    func drain() { while !work.isEmpty { work.removeFirst()() } }
}
final class TestMic {
    let queue = Queue()
    var registered = true
    var requestID: UInt64 = 0
    var activeFormat: (UInt32, UInt32, UInt32)?
    var starts: [UInt32] = []
    func route() { refreshRoute() }
    func startLocked(channels: UInt32, format: UInt32, rateHz: UInt32) {
        stopLocked()
        starts.append(rateHz)
        activeFormat = (channels, format, rateHz)
    }
"""
swift += between(mic, '    private func refreshRoute()', '    private func startLocked(')
swift += between(mic, '    private func stopLocked()', '        if let eng = engine')
swift += """
    }
}
let m = TestMic(), av = AVAudioSession.instance
func ask(_ rate: UInt32) { m.start(channels: 2, format: 5, rateHz: rate); m.queue.drain() }
ask(22050)
m.stop()
av.pending.removeFirst()(true)
m.queue.drain()
precondition(m.starts.isEmpty)
ask(32000)
ask(44100)
av.pending.removeLast()(true)
av.pending.removeFirst()(true)
m.queue.drain()
precondition(m.starts == [44100])
m.route()
m.queue.drain()
precondition(m.starts == [44100,44100])
ask(48000)
av.pending.removeFirst()(false)
m.route()
m.queue.drain()
ask(32000)
m.registered = false
av.pending.removeFirst()(true)
m.queue.drain()
precondition(m.activeFormat == nil && m.starts.count == 2 && av.pending.isEmpty)
print("Microphone stop before grant, supersession, route restart, denial and unregistration passed")
"""
with tempfile.TemporaryDirectory() as d:
    p = Path(d) / 'probe.swift'
    p.write_text(swift)
    subprocess.run(['swiftc', '-warnings-as-errors', '-lm', p, '-o', p.with_suffix('')], check=True)
    subprocess.run([p.with_suffix('')], check=True)
