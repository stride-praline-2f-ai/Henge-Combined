import SwiftUI
import Network
import AVFoundation

@MainActor private final class HRSpeaker {
    private let engine=AVAudioEngine()
    private let player=AVAudioPlayerNode()
    private var format: AVAudioFormat?
    private var queued=0
    private var generation=0

    init() { engine.attach(player) }
    func reset() {
        generation+=1; queued=0
        player.stop(); engine.stop(); format=nil
        engine.disconnectNodeOutput(player)
    }
    func play(_ data: Data) {
        guard data.count > 5, data.count <= 8197, queued < 6 else { return }
        let channels=Int(data[0])
        let rate=data.withUnsafeBytes { UInt32(littleEndian:$0.loadUnaligned(fromByteOffset:1,as:UInt32.self)) }
        guard (1...2).contains(channels), (8000...96000).contains(rate), (data.count-5)%(2*channels)==0 else { return }
        if format?.sampleRate != Double(rate) || format?.channelCount != UInt32(channels) {
            reset()
            guard let f=AVAudioFormat(standardFormatWithSampleRate:Double(rate),channels:UInt32(channels)) else { return }
            engine.connect(player,to:engine.mainMixerNode,format:f)
            do { try engine.start() } catch { reset(); return }
            format=f
            player.play()
        }
        let n=(data.count-5)/(2*channels)
        guard let format, let buf=AVAudioPCMBuffer(pcmFormat:format,frameCapacity:UInt32(n)), let samples=buf.floatChannelData else { return }
        buf.frameLength=UInt32(n)
        data.withUnsafeBytes { src in
            for i in 0..<n {
                for c in 0..<channels {
                    let v=src.loadUnaligned(fromByteOffset:5+2*(i*channels+c),as:Int16.self)
                    samples[c][i]=Float(Int16(littleEndian:v))/32768
                }
            }
        }
        let id=generation
        queued+=1
        player.scheduleBuffer(buf,completionCallbackType:.dataPlayedBack) { [weak self] _ in
            Task { @MainActor in
                if let self, self.generation==id { self.queued-=1 }
            }
        }
    }
}

@MainActor final class HRViewer: ObservableObject {
    @Published var status="Looking for your Mac…"
    @Published var aspect: CGFloat = 0
    @Published var connected=false
    @Published var muted=false { didSet { if muted { speaker.reset() } } }
    let layer=AVSampleBufferDisplayLayer()
    private var decoder=HRDecoder()
    private let speaker=HRSpeaker()
    private var browser: NWBrowser?
    private var link: HRLink?
    private var retry: Task<Void,Never>?
    private var deadline=0.0
    private var waiting=true

    func open() {
        close()
        guard HRSettings.isClient, let pair=HRSettings.read(false) else { status="Enter the iPad pairing key in Settings"; waiting=false; return }
        layer.videoGravity = .resizeAspect
        UIApplication.shared.isIdleTimerDisabled=true
        deadline=ProcessInfo.processInfo.systemUptime+120
        waiting=true
        find(pair)
    }
    private func find(_ pair: HRPair) {
        guard waiting,link==nil else { return }
        guard ProcessInfo.processInfo.systemUptime < deadline else {
            close()
            status="Host unavailable. Check Focus, Wi-Fi, pairing and the running Mac."
            return
        }
        let address=HRSettings.direct
        status="Waiting for "+pair.name+"…"
        if !address.isEmpty {
            guard HRPair.tailnet(address) else { close(); status="Invalid private VPN address"; return }
            dial(.hostPort(host:NWEndpoint.Host(address),port:NWEndpoint.Port(rawValue:HRPair.port)!),pair:pair,wifi:false)
            return
        }
        let params=NWParameters.tcp
        params.requiredInterfaceType = .wifi
        let b=NWBrowser(for:.bonjour(type:HRPair.service,domain:nil),using:params)
        browser=b
        b.browseResultsChangedHandler = { [weak self, weak b] results,_ in
            guard let self, let b, self.browser === b else { return }
            for result in results {
                if case let .service(name,_,_,_)=result.endpoint, name==pair.name {
                    self.dial(result.endpoint,pair:pair,wifi:true)
                    break
                }
            }
        }
        b.stateUpdateHandler = { [weak self, weak b] state in
            guard let self, let b, self.browser === b else { return }
            switch state {
            case .failed, .waiting: self.status="Check Wi-Fi and Local Network permission"
            default: break
            }
        }
        b.start(queue:.main)
        retry=Task { [weak self] in
            do { try await Task.sleep(nanoseconds:10_000_000_000) } catch { return }
            self?.browser?.cancel(); self?.browser=nil
            self?.find(pair)
        }
    }
    private func dial(_ endpoint: NWEndpoint,pair: HRPair,wifi: Bool) {
        browser?.cancel(); browser=nil; retry?.cancel(); retry=nil
        status="Verifying your Mac…"
        let remote=HRLink(NWConnection(to:endpoint,using:HRLink.parameters(wifi:wifi)),host:false,pair:pair)
        link=remote
        remote.onReceive = { [weak self, weak remote] kind,data in
            guard let self, let remote, self.link === remote else { return }
            switch kind {
            case .ready:
                self.connected=true; self.status="Waiting for the Mac display…"
            case .video:
                guard let sample=self.decoder.decode(data), let fmt=CMSampleBufferGetFormatDescription(sample) else { remote.cancel(); return }
                let d=CMVideoFormatDescriptionGetDimensions(fmt)
                let ratio=CGFloat(d.width)/CGFloat(d.height)
                if self.aspect != ratio { self.aspect=ratio }
                if self.layer.status == .failed {
                    self.layer.flushAndRemoveImage()
                    remote.send(.refresh)
                }
                self.layer.enqueue(sample)
            case .audio: if !self.muted { self.speaker.play(data) }
            default: remote.cancel()
            }
        }
        remote.onClose = { [weak self, weak remote] reason in
            guard let self, let remote, self.link === remote else { return }
            self.link=nil
            if self.connected { self.deadline=ProcessInfo.processInfo.systemUptime+55 }
            self.clearDisplay()
            self.status=reason+" · Retrying…"
            self.retry=Task { [weak self] in
                do { try await Task.sleep(nanoseconds:2_000_000_000) } catch { return }
                self?.find(pair)
            }
        }
        remote.start()
    }
    func input(_ event: HRInput) {
        if connected && aspect>0 { link?.send(.input,event.packet) }
    }
    func key(_ code: Int32) {
        input(HRInput(.key,code,1)); input(HRInput(.key,code,0))
    }
    func text(_ string: String) {
        let base=Array("abcdefghijklmnopqrstuvwxyz1234567890")
        let normal=Array(" -=[]\\;'\u{60},./")
        let upper=Array(" _+{}|:\"~<>?")
        let ids:[Int32]=[44,45,46,47,48,49,51,52,53,54,55,56]
        let numbers=Array("!@#$%^&*()")
        for ch in string.prefix(24) where ch.isASCII {
            var shift=false
            let code: Int32
            if ch=="\n" || ch=="\r" { code=40 }
            else if ch=="\t" { code=43 }
            else if let i=base.firstIndex(of:Character(ch.lowercased())) { code=Int32(i+4); shift=ch.isUppercase }
            else if let i=normal.firstIndex(of:ch) { code=ids[i] }
            else if let i=upper.firstIndex(of:ch) { code=ids[i]; shift=true }
            else if let i=numbers.firstIndex(of:ch) { code=Int32(i+30); shift=true }
            else { continue }
            if shift { input(HRInput(.key,225,1)) }
            key(code)
            if shift { input(HRInput(.key,225,0)) }
        }
    }
    private func clearDisplay() {
        aspect=0; connected=false
        layer.flushAndRemoveImage(); decoder=HRDecoder()
        speaker.reset()
    }
    func close() {
        waiting=false; retry?.cancel(); retry=nil
        browser?.cancel(); browser=nil
        link?.cancel(); link=nil
        clearDisplay()
        UIApplication.shared.isIdleTimerDisabled=false
    }
}

private final class HRPad: UIView, UIKeyInput, UIGestureRecognizerDelegate {
    let viewer: HRViewer
    let relative: Bool
    var hasText: Bool { true }
    var autocorrectionType: UITextAutocorrectionType = .no
    var autocapitalizationType: UITextAutocapitalizationType = .none
    var smartQuotesType: UITextSmartQuotesType = .no
    var smartDashesType: UITextSmartDashesType = .no
    var keyboardType: UIKeyboardType = .asciiCapable
    override var canBecomeFirstResponder: Bool { true }
    func insertText(_ text: String) { viewer.text(text) }
    func deleteBackward() { viewer.key(42) }
    private var typing=false
    private let hiddenInput=UIView(frame:.zero)
    override var inputView: UIView? { typing ? nil : hiddenInput }
    func setKeyboard(_ value: Bool) {
        guard value != typing else { return }
        typing=value
        if value { becomeFirstResponder() }
        reloadInputViews()
    }
    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil { becomeFirstResponder() }
    }
    private func keys(_ presses: Set<UIPress>,_ down: Int32) {
        for p in presses {
            if let key=p.key, (4...231).contains(key.keyCode.rawValue) {
                viewer.input(HRInput(.key,Int32(key.keyCode.rawValue),down))
            }
        }
    }
    override func pressesBegan(_ p: Set<UIPress>,with e: UIPressesEvent?) { keys(p,1) }
    override func pressesEnded(_ p: Set<UIPress>,with e: UIPressesEvent?) { keys(p,0) }
    override func pressesCancelled(_ p: Set<UIPress>,with e: UIPressesEvent?) { keys(p,0) }
    init(viewer: HRViewer, relative: Bool) {
        self.viewer=viewer; self.relative=relative
        super.init(frame:.zero)
        isMultipleTouchEnabled=true
        let click=UITapGestureRecognizer(target:self,action:#selector(tap(_:)))
        let right=UITapGestureRecognizer(target:self,action:#selector(tap(_:)))
        right.numberOfTouchesRequired=2
        let secondary=UITapGestureRecognizer(target:self,action:#selector(tap(_:)))
        secondary.buttonMaskRequired = .secondary
        secondary.allowedTouchTypes=[NSNumber(value:UITouch.TouchType.indirectPointer.rawValue)]
        let motion=UIPanGestureRecognizer(target:self,action:#selector(pan(_:)))
        motion.maximumNumberOfTouches=1
        let scroll=UIPanGestureRecognizer(target:self,action:#selector(wheel(_:)))
        scroll.minimumNumberOfTouches=2
        scroll.allowedScrollTypesMask = .all
        let drag=UILongPressGestureRecognizer(target:self,action:#selector(hold(_:)))
        drag.minimumPressDuration=0.35
        motion.require(toFail:drag)
        click.require(toFail:right)
        for g in [click,right,secondary,motion,scroll,drag,UIHoverGestureRecognizer(target:self,action:#selector(hover(_:)))] as [UIGestureRecognizer] {
            addGestureRecognizer(g)
        }
    }
    required init?(coder:NSCoder) { fatalError("Programmatic view") }
    private func point(_ g: UIGestureRecognizer, buttons: UInt8) {
        if let event=HRInput.point(g.location(in:self),in:bounds.size,aspect:viewer.aspect,buttons:buttons) {
            viewer.input(event)
        } else if buttons==0 { viewer.input(HRInput(.release)) }
    }
    @objc private func tap(_ g: UITapGestureRecognizer) {
        let right=g.numberOfTouchesRequired==2 || g.buttonMaskRequired.contains(.secondary)
        if relative {
            viewer.input(HRInput(.button,right ? 1 : 0,1))
            viewer.input(HRInput(.button,right ? 1 : 0,0))
        } else { point(g,buttons:right ? 2 : 1); point(g,buttons:0) }
    }
    private func delta(_ p: CGPoint,_ action: HRInput.Action) {
        let factor: CGFloat=action == .scroll ? 0.35 : 1.7
        func amount(_ x: CGFloat) -> Int32 { Int32(min(4096,max(-4096,(x*factor).rounded()))) }
        let dx=amount(p.x), dy=amount(p.y)
        if dx != 0 || dy != 0 { viewer.input(HRInput(action,dx,dy)) }
    }
    @objc private func pan(_ g: UIPanGestureRecognizer) {
        if relative { delta(g.translation(in:self),.move); g.setTranslation(.zero,in:self) }
        else { point(g,buttons:0) }
    }
    @objc private func wheel(_ g: UIPanGestureRecognizer) {
        delta(g.translation(in:self),.scroll)
        g.setTranslation(.zero,in:self)
    }
    private var prior: CGPoint = .zero
    @objc private func hover(_ g: UIHoverGestureRecognizer) {
        if relative {
            let p=g.location(in:self)
            if g.state == .changed { delta(CGPoint(x:p.x-prior.x,y:p.y-prior.y),.move) }
            prior=p
        } else { point(g,buttons:0) }
    }
    @objc private func hold(_ g: UILongPressGestureRecognizer) {
        let p=g.location(in:self)
        if relative {
            if g.state == .began { viewer.input(HRInput(.button,0,1)) }
            else if g.state == .changed { delta(CGPoint(x:p.x-prior.x,y:p.y-prior.y),.move) }
            else { viewer.input(HRInput(.button,0,0)) }
            prior=p
        } else { point(g,buttons:g.state == .began || g.state == .changed ? 1 : 0) }
    }
}

private struct HRPadView: UIViewRepresentable {
    let viewer: HRViewer
    var relative: Bool, typing: Bool
    func makeUIView(context:Context) -> HRPad { HRPad(viewer:viewer,relative:relative) }
    func updateUIView(_ view: HRPad,context:Context) { view.setKeyboard(typing) }
    static func dismantleUIView(_ view:HRPad,coordinator:()) {
        view.viewer.input(HRInput(.release))
        view.resignFirstResponder()
    }
}

private final class HRDisplay: UIView {
    var video: AVSampleBufferDisplayLayer?
    override func layoutSubviews() {
        super.layoutSubviews()
        CATransaction.begin(); CATransaction.setDisableActions(true)
        video?.frame=bounds
        CATransaction.commit()
    }
}
private struct HRSurface: UIViewRepresentable {
    let viewer: HRViewer
    func makeUIView(context:Context) -> HRDisplay {
        let v=HRDisplay()
        v.layer.addSublayer(viewer.layer); v.video=viewer.layer
        return v
    }
    func updateUIView(_ view: HRDisplay,context:Context) {}
}

struct RemoteViewer: View {
    @StateObject private var viewer=HRViewer()
    @Environment(\.scenePhase) private var phase
    @Environment(\.dismiss) private var dismiss
    @AppStorage("hr.laptop") private var laptop=false
    @State private var keyboard=false
    @State private var controls=true
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black
                VStack(spacing:0) {
                    HRSurface(viewer:viewer)
                        .frame(height:laptop ? geo.size.height*0.55 : geo.size.height)
                        .overlay { if !laptop { HRPadView(viewer:viewer,relative:false,typing:keyboard) } }
                    if laptop {
                        RoundedRectangle(cornerRadius:22).fill(Color(white:0.10))
                            .overlay { Image(systemName:"hand.draw").font(.title).foregroundStyle(.quaternary) }
                            .overlay { HRPadView(viewer:viewer,relative:true,typing:keyboard) }
                            .padding(8)
                    }
                }
                if viewer.aspect==0 {
                    VStack(spacing:18) {
                        Image(systemName:"desktopcomputer").font(.system(size:44))
                        Text(viewer.status).multilineTextAlignment(.center)
                        if !viewer.connected {
                            Text("Open the saved Mac on your iPad using Remote Mac Focus or the host app.")
                                .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                            Button("Try Again") { viewer.open() }.buttonStyle(.bordered)
                        } else { ProgressView() }
                        Button("Disconnect") { dismiss() }
                    }.frame(maxWidth:360).padding()
                }
                VStack {
                    Spacer()
                    HStack(spacing:0) {
                        button(controls ? "chevron.down" : "ellipsis","Controls") { controls.toggle() }
                        if controls {
                            button("keyboard","Keyboard") { keyboard.toggle() }
                            button("escape","Escape") { viewer.key(41) }
                            button(laptop ? "rectangle.expand.vertical":"laptopcomputer","Toggle trackpad layout") {
                                viewer.input(HRInput(.release)); laptop.toggle()
                            }
                            button(viewer.muted ? "speaker.slash":"speaker.wave.2","Mute audio") { viewer.muted.toggle() }
                            button("xmark","Disconnect") { dismiss() }
                        }
                    }.background(.ultraThinMaterial,in:Capsule())
                }.padding(.bottom,max(10,geo.safeAreaInsets.bottom))
            }
        }
        .background(.black).ignoresSafeArea(.container)
        .preferredColorScheme(.dark)
        .statusBarHidden(true)
        .onAppear { if phase == .active { viewer.open() } }
        .onDisappear { viewer.close() }
        .onChange(of:phase) { _,new in
            if new == .active { viewer.open() }
            else { viewer.close() }
        }
    }
    private func button(_ icon:String,_ name:String, _ action:@escaping ()->Void) -> some View {
        Button(action: action) {
            Image(systemName:icon).frame(width:44,height:44).contentShape(Rectangle())
        }.foregroundStyle(.white).accessibilityLabel(Text(name))
    }
}
