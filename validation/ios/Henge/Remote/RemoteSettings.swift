import SwiftUI

struct RemoteSettings: View {
    @AppStorage(HRSettings.role) private var mode="local"
    @AppStorage(HRSettings.automatic) private var autoClient=false
    @AppStorage(HRSettings.curtain) private var curtain=false
    @AppStorage(HRSettings.sound) private var audio=false
    @AppStorage(HRSettings.save) private var save=false
    @AppStorage(HRSettings.fps) private var fps=30
    @AppStorage(HRSettings.edge) private var edge=1920
    @AppStorage(HRSettings.address) private var address=""
    @AppStorage("idream.resumeSavedMacOnLaunch") private var reopen=false
    @State private var code="", message="", network=""
    @State private var error=false, showing=false, paired=false, rotate=false
    @State private var hostKey: HRPair?
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Form {
            Section {
                Picker("This device",selection:$mode) {
                    Text("Local").tag("local")
                    Text("Host").tag("host")
                    Text("Client").tag("client")
                }.pickerStyle(.segmented)
                Text(mode=="host" ? "A paired device can see and control any Mac you run while this app is active. Keep the pairing key private." : mode=="client" ? "Connect to your iPad over Wi-Fi. The client does not need JIT or a copy of the Mac." : "Run a Mac here without advertising or accepting remote connections.")
                    .font(.footnote).foregroundStyle(.secondary)
            } header: { Text("Remote • Experimental") }
            if mode=="host" { hostOptions }
            if mode=="client" { clientOptions }
            if mode != "local" {
                Section {
                    TextField("Optional host VPN address",text:$network).keyboardType(.numbersAndPunctuation)
                    Button("Apply Network") {
                        let a=network.trimmingCharacters(in:.whitespacesAndNewlines)
                        guard a.isEmpty || HRPair.tailnet(a) else { report("Use a 100.64–100.127 private VPN IPv4 address.",true); return }
                        address=a
                        report(a.isEmpty ? "Local Wi-Fi selected." : "Private VPN selected.",false)
                    }
                } header: { Text(address.isEmpty ? "Local Wi-Fi" : "Private VPN • "+address) }
                footer: { Text("Leave blank on both devices for nearby discovery. For an existing private VPN, set the iPad’s 100.x address on both devices. The VPN must already be connected. JIT setup may use a different VPN.") }
            }
            if !message.isEmpty { Text(message).foregroundStyle(error ? Color.red : Color.secondary) }
        }
        .navigationTitle("Henge Remote")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { load() }
        .onChange(of:mode) { _,_ in load() }
        .onChange(of:scenePhase) { _,new in if new != .active { showing=false; code="" } }
        .confirmationDialog("Replace the pairing key? Previous clients will lose access.",isPresented:$rotate,titleVisibility:.visible) {
            Button("Replace Key",role:.destructive) { newKey() }
        }
    }
    private func report(_ text:String,_ failed:Bool) { message=text; error=failed }
    private func load() {
        code=""; message=""; showing=false; network=address
        hostKey=HRSettings.read(true); paired=HRSettings.read(false) != nil
    }
    private func newKey() {
        let new=HRPair()
        guard HRSettings.store(new,host:true) else { report("Unable to store the pairing key. Check signing and Keychain access.",true); return }
        hostKey=new; showing=true
    }
    @ViewBuilder private var hostOptions: some View {
        Section {
            if let hostKey {
                LabeledContent("Name",value:hostKey.name)
                if showing {
                    Text(hostKey.code).font(.system(.body,design:.monospaced)).textSelection(.enabled).privacySensitive()
                }
                Button(showing ? "Hide Pairing Key" : "Show Pairing Key") { showing.toggle() }
                Button("Replace Key",role:.destructive) { rotate=true }
            } else { Button("Create Pairing Key",action:newKey) }
        } header: { Text("Pair your phone") }
        footer: { Text("Enter this key once in Client settings. Anyone with the key can control this Mac, including typing and viewing private content. Replace it to revoke access.") }
        Section {
            Toggle("Reopen Saved Mac on Activation",isOn:$reopen)
            Toggle("Save & Close After Disconnect",isOn:$save)
            Toggle("Black Out Host While Connected",isOn:$curtain)
            Toggle("Share Guest Audio",isOn:$audio)
        } header: { Text("Session") }
        footer: { Text("Use a Focus automation to open this app. Host mode can reopen a saved Mac after returning from the background. Reconnect within 60 seconds to cancel automatic saving. Double-tap the black screen to reveal the Mac. Audio also plays locally.") }
        Section {
            Picker("Maximum long edge",selection:$edge) {
                ForEach([1280,1920,2560,3840],id:\.self) { Text("\($0) px").tag($0) }
            }
            Picker("Frame limit",selection:$fps) {
                Text("30 fps").tag(30)
                Text("60 fps").tag(60)
            }
        } header: { Text("HEVC video") }
        footer: { Text("Frames are sent when the display changes. Low Power Mode or serious heat reduces the limit to 15 fps. Critical heat triggers Save & Close while streaming.") }
    }
    @ViewBuilder private var clientOptions: some View {
        Section {
            if paired, let pair=HRSettings.read(false) { LabeledContent("Paired host",value:pair.name) }
            SecureField("Host pairing key",text:$code).textInputAutocapitalization(.never).autocorrectionDisabled()
            Button("Save Pairing Key") {
                guard let key=HRPair(code) else { report("Enter the 32 hexadecimal characters from your iPad.",true); return }
                guard HRSettings.store(key,host:false) else { report("Unable to store the key. Check Keychain access.",true); return }
                paired=true; code=""; report("Paired with "+key.name,false)
            }
            if paired {
                Toggle("Connect on Activation",isOn:$autoClient)
                Button("Forget Host",role:.destructive) {
                    if HRSettings.store(nil,host:false) { paired=false; autoClient=false; message="" }
                }
            }
        } header: { Text("Connect to a Mac") }
        footer: { Text("Tap Remote in the tab bar to connect. For one-tap use, create a Shortcut that enables Remote Mac Focus and opens iDream. The host must be running the Mac. Touch to click, hold to drag and use two fingers to scroll or right-click.") }
    }
}

struct RemoteHostOverlay: View {
    @ObservedObject private var host=HRHost.shared
    let state: Int32
    let pausedOrBusy: Bool
    let save: () -> Void
    @Environment(\.scenePhase) private var phase
    private var available: Bool { phase == .active && state == 1 && !pausedOrBusy }
    var body: some View {
        ZStack {
            if host.hidden {
                Color.black.ignoresSafeArea().contentShape(Rectangle())
                    .onTapGesture(count:2) { host.reveal() }
                    .accessibilityLabel("Remote Mac active")
                    .accessibilityAction { host.reveal() }
                    .statusBarHidden(true)
                    .persistentSystemOverlays(.hidden)
            } else if host.connected || host.remaining>0 {
                VStack {
                    HStack {
                        if host.remaining>0 {
                            Text("Saving in \(host.remaining)s")
                            Button("Keep Open") { host.cancelGrace() }
                        } else {
                            Image(systemName:"rectangle.connected.to.line.below").foregroundStyle(.green)
                            Text("Remote")
                            Button("Dim") { host.darken() }
                            Button("Stop") { host.stop() }
                        }
                    }.font(.footnote.bold()).padding(10).background(.ultraThinMaterial,in:Capsule())
                    Spacer()
                }.padding(.top,12)
            }
        }
        .onChange(of:available,initial:true) { _,on in
            if on { host.start() } else { host.stop() }
        }
        .onDisappear { host.stop() }
        .onReceive(host.requestSave) { gen in
            if gen==henge_vm_generation() && available && henge_vm_state()==1 { save() }
        }
    }
}

struct RemoteHostDetails: View {
    @ObservedObject private var host=HRHost.shared
    var body: some View {
        Section("Henge Remote") {
            Text(host.status)
            if host.connected { Button("Disconnect and Stop Hosting") { host.stop() } }
            else {
                Button("Start Hosting") { host.start() }
                Button("Stop Hosting") { host.stop() }
            }
        }
    }
}
