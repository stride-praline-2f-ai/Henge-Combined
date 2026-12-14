import Foundation
import Network
import Security
import UIKit
import Combine

enum HRSettings {
    static let role = "hr.role", automatic = "hr.openClient", curtain = "hr.curtain"
    static let save = "hr.save", sound = "hr.sound", fps = "hr.fps", edge = "hr.edge"
    static let address = "hr.tailnetAddress"
    static var mode: String { UserDefaults.standard.string(forKey:role) ?? "local" }
    static var isHost: Bool { mode == "host" }
    static var isClient: Bool { mode == "client" }
    static var direct: String { UserDefaults.standard.string(forKey:address) ?? "" }
    static var openClient: Bool { isClient && UserDefaults.standard.bool(forKey:automatic) }

    private static func query(_ host: Bool) -> [String:Any] {
        [kSecClass as String:kSecClassGenericPassword,
         kSecAttrService as String:(Bundle.main.bundleIdentifier ?? "iDream") + ".remote.v1",
         kSecAttrAccount as String:host ? "host" : "client"]
    }
    static func read(_ host: Bool) -> HRPair? {
        var q = query(host)
        q[kSecReturnData as String] = true
        var result: CFTypeRef?
        guard SecItemCopyMatching(q as CFDictionary,&result) == errSecSuccess,
              let d = result as? Data else { return nil }
        return HRPair(String(decoding:d,as:UTF8.self))
    }
    static func store(_ pair: HRPair?, host: Bool) -> Bool {
        let q = query(host)
        guard let pair else {
            let status = SecItemDelete(q as CFDictionary)
            return status == errSecSuccess || status == errSecItemNotFound
        }
        let values = [kSecValueData as String:Data(pair.code.utf8) as Any,
                      kSecAttrAccessible as String:kSecAttrAccessibleWhenUnlockedThisDeviceOnly as Any]
        let status = SecItemUpdate(q as CFDictionary, values as CFDictionary)
        if status == errSecItemNotFound {
            return SecItemAdd(q.merging(values){ _,new in new } as CFDictionary,nil) == errSecSuccess
        }
        return status == errSecSuccess
    }
}

@MainActor final class HRHost: ObservableObject {
    static let shared = HRHost()
    @Published private(set) var status = "Offline"
    @Published private(set) var connected = false
    @Published private(set) var hidden = false
    @Published private(set) var remaining = 0
    let requestSave = PassthroughSubject<UInt64,Never>()
    private var listener: NWListener?
    private var link: HRLink?
    private var generation: UInt64 = 0
    private var pressed = Set<UInt8>()
    private var buttons = Set<Int32>()
    private var work: Task<Void,Never>?, grace: Task<Void,Never>?
    private var previousBrightness: CGFloat?
    private var audioPending = 0
    private var nextAttempt = 0.0
    private var sound = false
    private var alive: Bool { generation == henge_vm_generation() && henge_vm_state() == 1 }

    func start() {
        guard HRSettings.isHost, henge_vm_state() == 1 else { return }
        if listener != nil && alive { return }
        stop()
        guard let pair = HRSettings.read(true) else { status="Create a pairing key in Settings"; return }
        let address = HRSettings.direct
        guard address.isEmpty || HRPair.tailnet(address) else { status="Check the private VPN address"; return }
        generation = henge_vm_generation()
        do {
            let params = HRLink.parameters(wifi:address.isEmpty)
            let port = NWEndpoint.Port(rawValue:HRPair.port)!
            if !address.isEmpty { params.requiredLocalEndpoint = .hostPort(host:NWEndpoint.Host(address),port:port) }
            let service = try NWListener(using:params,on:address.isEmpty ? port : .any)
            listener=service
            if address.isEmpty { service.service = NWListener.Service(name:pair.name,type:HRPair.service) }
            status="Starting host…"
            service.stateUpdateHandler = { [weak self, weak service] state in
                guard let self, let service, self.listener === service else { return }
                switch state {
                case .ready: self.status="Waiting for paired device"
                case .failed: self.stop(); self.status="Cannot listen. Check Local Network access or VPN."
                case .waiting: self.status="Waiting for network access"
                default: break
                }
            }
            service.newConnectionHandler = { [weak self, weak service] connection in
                guard let self, let service, self.listener === service, self.link == nil, self.alive,
                      ProcessInfo.processInfo.systemUptime >= self.nextAttempt else { connection.cancel(); return }
                self.accept(connection,pair:pair)
            }
            service.start(queue:.main)
        } catch { status="Unable to start host" }
    }

    private func accept(_ connection: NWConnection, pair: HRPair) {
        let remote = HRLink(connection,host:true,pair:pair)
        link=remote
        remote.onReceive = { [weak self, weak remote] kind, data in
            guard let self, let remote, self.link === remote, self.alive else { return }
            switch kind {
            case .ready: self.begin(remote)
            case .input:
                if self.connected, let event = HRInput(data) { self.apply(event) }
                else { remote.cancel() }
            case .refresh: self.refresh()
            default: remote.cancel()
            }
        }
        remote.onClose = { [weak self, weak remote] reason in
            guard let self, let remote, self.link === remote else { return }
            self.link=nil
            if self.connected {
                self.disconnect()
                self.status="Waiting for reconnection"
                if UserDefaults.standard.bool(forKey:HRSettings.save) { self.startGrace() }
            } else {
                self.nextAttempt=ProcessInfo.processInfo.systemUptime+0.5
                self.status=reason
            }
        }
        remote.start()
    }
    private func begin(_ remote: HRLink) {
        cancelGrace()
        connected=true
        status="Sharing with paired device"
        let prefs = UserDefaults.standard
        sound = prefs.bool(forKey:HRSettings.sound)
        let cap = [1280,1920,2560,3840].contains(prefs.integer(forKey:HRSettings.edge)) ? prefs.integer(forKey:HRSettings.edge) : 1920
        let rate = prefs.integer(forKey:HRSettings.fps) == 60 ? 60 : 30
        hr_begin(Int32(cap),Int32(rate),sound) { [weak remote] data, release in
            guard let remote, let data else { remote?.cancel(); return }
            remote.send(.video,data,completion:release)
        }
        if prefs.bool(forKey:HRSettings.curtain) { darken() }
        refresh()
        work = Task { [weak self,weak remote] in
            var next = 0.0
            while !Task.isCancelled {
                guard let self, let remote, self.link === remote, self.alive else { return }
                if self.sound {
                    for _ in 0..<HRHost.audioBatch {
                        guard let pcm = hr_audio() else { break }
                        if self.audioPending >= 6 { continue }
                        self.audioPending+=1
                        remote.send(.audio,pcm) { [weak self,weak remote] in
                            DispatchQueue.main.async {
                                if let self, let remote, self.link === remote { self.audioPending-=1 }
                            }
                        }
                    }
                }
                let now=ProcessInfo.processInfo.systemUptime
                if now >= next {
                    next=now+0.1
                    let p=ProcessInfo.processInfo
                    let thermal=p.thermalState
                    if thermal == .critical {
                        self.stop()
                        self.requestSave.send(self.generation)
                        return
                    }
                    let limit = thermal == .serious || p.isLowPowerModeEnabled ? 15 : thermal == .fair ? min(30,rate) : rate
                    hr_rate(Int32(limit))
                    if hr_needs_redraw() { self.refresh() }
                }
                do { try await Task.sleep(nanoseconds:self.sound ? 16_000_000 : 100_000_000) } catch { return }
            }
        }
    }
    private static let audioBatch = 8
    private func refresh() {
        guard alive else { return }
        let d=UserDefaults.standard
        henge_vm_set_cursor_style(0,(d.object(forKey:"henge.cursor.sharp") as? Bool ?? true) ? 1 : 0)
    }
    private func apply(_ event: HRInput) {
        switch event.action {
        case .absolute: henge_vm_absolute_pointer(event.x,event.y,Int32(event.buttons))
        case .move: henge_vm_mouse_move(event.x,event.y)
        case .scroll: henge_vm_mouse_scroll(event.x,event.y)
        case .key:
            let key=UInt8(event.x)
            if event.y==1 { pressed.insert(key) } else { pressed.remove(key) }
            henge_vm_key_hid(key,event.y)
        case .button:
            if event.y==1 { buttons.insert(event.x) } else { buttons.remove(event.x) }
            henge_vm_mouse_button(event.x,event.y)
        case .release: releaseInput()
        }
    }
    private func releaseInput() {
        if alive {
            for key in pressed { henge_vm_key_hid(key,0) }
            for b in buttons { henge_vm_mouse_button(b,0) }
            henge_vm_absolute_cancel()
        }
        pressed.removeAll(); buttons.removeAll()
    }
    func darken() {
        guard connected, !hidden else { return }
        previousBrightness=UIScreen.main.brightness
        UIScreen.main.brightness=0
        hidden=true
    }
    func reveal() {
        if let value=previousBrightness { UIScreen.main.brightness=value }
        previousBrightness=nil; hidden=false
    }
    func cancelGrace() {
        grace?.cancel(); grace=nil; remaining=0
    }
    private func startGrace() {
        cancelGrace()
        let gen=generation
        remaining=60
        grace=Task { [weak self] in
            for seconds in (0...59).reversed() {
                do { try await Task.sleep(nanoseconds:1_000_000_000) } catch { return }
                guard let self, !self.connected, self.alive, gen==self.generation else { return }
                self.remaining=seconds
                if seconds==0 {
                    self.stop()
                    self.requestSave.send(gen)
                }
            }
        }
    }
    private func disconnect() {
        work?.cancel(); work=nil
        if connected { hr_end(); releaseInput() }
        reveal()
        connected=false; audioPending=0
    }
    func stop() {
        listener?.cancel(); listener=nil
        link?.cancel(); link=nil
        cancelGrace(); disconnect()
        status="Offline"
    }
}
