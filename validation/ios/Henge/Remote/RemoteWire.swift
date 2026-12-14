import Foundation
import CryptoKit
import Network

enum HRKind: UInt8 { case ready = 1, video, audio, input, ping, pong, close, refresh }

enum HRWireError: Error { case format, pairing }

struct HRPair {
    static let service = "_henge-vm._tcp"
    static let port: UInt16 = 52731
    let secret: Data
    var code: String { secret.map { String(format: "%02x", $0) }.joined() }
    var name: String { "Henge-" + SHA256.hash(data: secret).prefix(6).map { String(format: "%02x", $0) }.joined() }

    init() { secret = SymmetricKey(size: .bits128).withUnsafeBytes { Data($0) } }
    init?(_ text: String) {
        let bytes = text.utf8.filter { ![32, 9, 10, 13, 45].contains($0) }
        guard bytes.count == 32 else { return nil }
        var key = Data()
        for i in stride(from: 0, to: 32, by: 2) {
            guard let v = UInt8(String(decoding: bytes[i...i+1], as: UTF8.self), radix: 16) else { return nil }
            key.append(v)
        }
        secret = key
    }

    // A direct destination is allowed only for an existing private tailnet.
    static func tailnet(_ address: String) -> Bool {
        guard let ip = IPv4Address(address) else { return false }
        return ip.rawValue[0] == 100 && (64...127).contains(ip.rawValue[1])
    }
}

struct HRHello {
    let key = Curve25519.KeyAgreement.PrivateKey()
    var bytes: Data { Data("HR01".utf8) + key.publicKey.rawRepresentation }
}

struct HRCipher {
    static let maximum = 9 * 1024 * 1024 + 64
    let outgoing: SymmetricKey, incoming: SymmetricKey
    private var tx: UInt64 = 0, rx: UInt64 = 0
    init(host: Bool, pair: HRPair, local: HRHello, peer: Data) throws {
        guard peer.count == 36, peer.prefix(4) == Data("HR01".utf8), peer != local.bytes else { throw HRWireError.format }
        let pub = try Curve25519.KeyAgreement.PublicKey(rawRepresentation: peer.suffix(32))
        let shared = try local.key.sharedSecretFromKeyAgreement(with: pub)
        let transcript = host ? local.bytes + peer : peer + local.bytes
        func derive(_ role: UInt8) -> SymmetricKey {
            shared.hkdfDerivedSymmetricKey(using: SHA256.self, salt: pair.secret,
                sharedInfo: transcript + Data([role]), outputByteCount: 32)
        }
        outgoing = derive(host ? 1 : 2)
        incoming = derive(host ? 2 : 1)
    }
    private func nonce(_ n: UInt64) throws -> AES.GCM.Nonce {
        var big = n.bigEndian
        return try AES.GCM.Nonce(data: Data(repeating: 0, count: 4) + withUnsafeBytes(of: &big) { Data($0) })
    }
    mutating func seal(_ kind: HRKind, _ data: Data) throws -> Data {
        guard data.count <= Self.maximum - 17, tx < UInt64.max else { throw HRWireError.format }
        let box = try AES.GCM.seal(Data([kind.rawValue]) + data, using: outgoing, nonce: nonce(tx))
        tx += 1
        var length = UInt32(box.ciphertext.count + 16).bigEndian
        return withUnsafeBytes(of: &length) { Data($0) } + box.ciphertext + box.tag
    }
    mutating func open(_ body: Data) throws -> (HRKind,Data) {
        guard (17...Self.maximum).contains(body.count), rx < UInt64.max else { throw HRWireError.format }
        let box = try AES.GCM.SealedBox(nonce: nonce(rx), ciphertext: body.dropLast(16), tag: body.suffix(16))
        let clear = try AES.GCM.open(box, using: incoming)
        guard let first = clear.first, let kind = HRKind(rawValue:first) else { throw HRWireError.format }
        rx += 1
        return (kind, Data(clear.dropFirst()))
    }
}

// A fixed-width event allows validation without untrusted object decoding.
struct HRInput: Equatable {
    enum Action: UInt8 { case absolute, move, scroll, key, button, release }
    var action: Action
    var x: Int32
    var y: Int32
    var buttons: UInt8
    init(_ action: Action, _ x: Int32 = 0, _ y: Int32 = 0, _ buttons: UInt8 = 0) {
        self.action = action; self.x = x; self.y = y; self.buttons = buttons
    }
    var packet: Data {
        var d = Data([action.rawValue, buttons])
        for v in [x,y] { var be = v.bigEndian; withUnsafeBytes(of:&be) { d.append(contentsOf:$0) } }
        return d
    }
    init?(_ data: Data) {
        guard data.count == 10, let action = Action(rawValue:data[data.startIndex]) else { return nil }
        let x = data.withUnsafeBytes { Int32(bigEndian:$0.loadUnaligned(fromByteOffset:2,as:Int32.self)) }
        let y = data.withUnsafeBytes { Int32(bigEndian:$0.loadUnaligned(fromByteOffset:6,as:Int32.self)) }
        let b = data[data.startIndex+1]
        switch action {
        case .absolute: guard (0...32767).contains(x), (0...32767).contains(y), b <= 7 else { return nil }
        case .key: guard (4...231).contains(x), (0...1).contains(y) else { return nil }
        case .button: guard (0...2).contains(x), (0...1).contains(y) else { return nil }
        case .move,.scroll: guard (-4096...4096).contains(x), (-4096...4096).contains(y) else { return nil }
        case .release: break
        }
        self.init(action,x,y,b)
    }

    static func point(_ p: CGPoint, in size: CGSize, aspect: CGFloat, buttons: UInt8) -> HRInput? {
        guard size.width > 0, size.height > 0, aspect > 0, aspect.isFinite else { return nil }
        let w = min(size.width, size.height * aspect), h = w / aspect
        let x = (p.x - (size.width-w)/2)/w, y = (p.y - (size.height-h)/2)/h
        guard (0...1).contains(x), (0...1).contains(y) else { return nil }
        return HRInput(.absolute,Int32((x*32767).rounded()),Int32((y*32767).rounded()),buttons)
    }
}

// All NWConnection and cipher state is confined to one serial queue. The next
// packet is requested only after delivery, so a slow UI cannot queue a movie.
final class HRLink {
    let connection: NWConnection
    let host: Bool
    private let queue = DispatchQueue(label:"idream.remote.link",qos:.userInitiated)
    private let hello = HRHello()
    private let pair: HRPair
    private var cipher: HRCipher?
    private var closed = false, authenticated = false
    private var last = ProcessInfo.processInfo.systemUptime
    private var timer: DispatchSourceTimer?
    private var pending = 0
    var onReceive: ((HRKind, Data) -> Void)?
    var onClose: ((String) -> Void)?

    static func parameters(wifi: Bool) -> NWParameters {
        let tcp = NWProtocolTCP.Options()
        tcp.noDelay = true
        let p = NWParameters(tls:nil, tcp:tcp)
        if wifi { p.requiredInterfaceType = .wifi }
        p.allowLocalEndpointReuse = true
        return p
    }
    init(_ connection: NWConnection, host: Bool, pair: HRPair) {
        self.connection=connection; self.host=host; self.pair=pair
    }
    func start() {
        queue.async { [self] in
            guard !closed else { return }
            connection.stateUpdateHandler = { [weak self] state in
                guard let self, !self.closed else { return }
                switch state {
                case .ready: self.handshake()
                case .failed, .cancelled: self.finish("Connection lost")
                default: break
                }
            }
            connection.start(queue:queue)
            let t = DispatchSource.makeTimerSource(queue:queue)
            timer=t
            t.schedule(deadline:.now()+3,repeating:3,leeway:.milliseconds(200))
            t.setEventHandler { [weak self] in
                guard let self else { return }
                if ProcessInfo.processInfo.systemUptime - self.last > (self.authenticated ? 12 : 6) {
                    self.finish("Connection timed out")
                } else if self.authenticated { self.write(.ping,Data(),nil) }
            }
            t.resume()
        }
    }
    func cancel() { queue.async { self.finish("Disconnected") } }
    private func finish(_ reason: String) {
        guard !closed else { return }
        closed=true; timer?.cancel(); timer=nil
        connection.stateUpdateHandler=nil; connection.cancel()
        DispatchQueue.main.async { self.onClose?(reason) }
    }
    private func read(_ n: Int, _ done: @escaping (HRLink, Data)->Void) {
        connection.receive(minimumIncompleteLength:n, maximumLength:n) { [weak self] data,_,_,error in
            guard let self, !self.closed else { return }
            guard error == nil, let data, data.count == n else { self.finish("Disconnected"); return }
            done(self,data)
        }
    }
    private func handshake() {
        connection.send(content:hello.bytes,completion:.contentProcessed { _ in })
        read(36) { link, data in
            do {
                link.cipher = try HRCipher(host:link.host,pair:link.pair,local:link.hello,peer:data)
                link.write(.ready,Data(),nil)
                link.receive()
            } catch { link.finish("Pairing failed") }
        }
    }
    private func receive() {
        guard !closed else { return }
        read(4) { link, header in
            let count = header.reduce(0) { ($0<<8) | Int($1) }
            let bound = !link.authenticated ? 17 : link.host ? 64 : HRCipher.maximum
            guard (17...bound).contains(count) else { link.finish("Invalid frame"); return }
            link.read(count) { peer, data in
                do {
                    guard let (kind,body) = try peer.cipher?.open(data),
                          (kind == .ready) != peer.authenticated,
                          kind != .ready || body.isEmpty else { throw HRWireError.format }
                    peer.last=ProcessInfo.processInfo.systemUptime
                    peer.authenticated=true
                    if kind == .ping { peer.write(.pong,Data(),nil); peer.receive(); return }
                    if kind == .pong { peer.receive(); return }
                    DispatchQueue.main.async {
                        peer.onReceive?(kind,body)
                        peer.queue.async { peer.receive() }
                    }
                } catch { peer.finish("Incorrect code or damaged connection") }
            }
        }
    }
    func send(_ kind: HRKind, _ data: Data = Data(), completion: (() -> Void)? = nil) {
        queue.async { self.write(kind,data,completion) }
    }
    private func write(_ kind: HRKind, _ data: Data, _ done: (() -> Void)?) {
        guard !closed, authenticated || kind == .ready else { done?(); return }
        guard pending < 128 else { done?(); finish("Network congested"); return }
        do {
            guard let packet = try cipher?.seal(kind,data) else { throw HRWireError.format }
            pending+=1
            connection.send(content:packet,completion:.contentProcessed { [weak self] error in
                done?()
                guard let self else { return }
                self.pending-=1
                if error != nil { self.finish("Send failed") }
            })
        } catch { done?(); finish("Frame too large") }
    }
}
