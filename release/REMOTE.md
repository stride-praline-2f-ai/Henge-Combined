# Henge Remote

## Where the work runs

The iPad runs one virtual Mac. The phone receives its guest display and optionally the guest speaker output. It sends pointer and keyboard events. No disk, snapshot, pairing record for JIT, camera or microphone data is transferred by this protocol. Anything already visible or audible in the guest can be shared. Host mode covers any running Mac in this app. Local mode opens no Remote listener.

Streaming requires a foreground host with a working Metal guest display and a hardware HEVC encoder on iPadOS 17.4 or later. The phone waits up to about two minutes while the host opens. It retries briefly after a lost connection. The iPad saves using the same verified Save & Close operation as the manual control. Automatic disconnect saving is opt-in. Saving may fail due to storage, a device interruption or an incompatible session. Wait for My Macs before manually locking the host. Background state freezing is a separate feature.

The Focus trigger is external. There is no persistent phone wake service in the iPad app. After a successful save the host stops the VM and network listener, restores brightness and releases its idle timer override. It cannot force a lock or override passcode requirements. Even with a black screen, the iPad is awake while connected. Double-tap reveals the Mac. Keep both devices physically secure.

## Pairing and network

Pair once on a trusted Wi-Fi network. Each connection uses an ephemeral Curve25519 exchange, HKDF-SHA256 with the 128-bit pairing secret and both public keys, separate directional keys, and AES-GCM with ordered counters. An authenticated readiness message is required before sharing. The Keychain stores the secret with WhenUnlockedThisDeviceOnly. Bonjour advertises a shortened hash of this secret on Wi-Fi. Nearby observers can see that name, timing and packet sizes. Keep the key secret. Rotating the host key invalidates all saved client keys. One viewer can connect at a time. There is no cloud relay or independent security audit.

The default is Wi-Fi discovery on TCP 52731. If discovery fails, confirm Local Network permission, same LAN, a matching host name and an active Mac. Check the host status in Details. A guest network may block local connections. Do not forward this port to the internet.

The experimental address box accepts an existing private overlay address in 100.64.0.0/10. Enter the iPad's overlay IPv4 address on both devices and tap Apply Network on each. The host requests that local address and the client dials it directly. The range alone cannot verify a VPN. Confirm routing and access controls separately. The app does not set up a VPN, and local JIT tools may need a conflicting VPN. Clear and apply the field on both devices to return to Wi-Fi. Off-site access is unverified.

## Display, input and energy

The app repeats the iDream guest and cursor draw commands into a separate BGRA Metal texture only when streaming. This uses the guest GPU output, so the iPad curtain, boot artwork and iPad controls are excluded. GPU completion precedes encoding. Two slots limit in-flight captures. Slow consumers cause skipped captures and a redraw request. Frame delivery uses HEVC, with a 1920-pixel long edge and 30 fps limit by default. The 1280 setting reduces encoding work. Higher limits increase load. These controls do not resize the guest.

Low Power Mode or serious thermal pressure caps capture at 15 fps. Fair thermal pressure caps it at 30. Critical thermal pressure while streaming requests Save & Close even if disconnect saving is off. The guest CPU and local rendering continue to run while connected. No device power, battery, image fidelity, latency or sustained throughput measurements are available.

Guest audio is off by default. Enabling it adds an uncompressed stereo or mono PCM stream and keeps local playback. The client mute affects playback only. Use a hardware keyboard for shortcuts. The software keyboard maps basic US ASCII and sends up to 24 characters per insertion. The remote connection has no clipboard synchronization. The trackpad layout is selected manually. Host and client UI use system orientation and window sizing.

## First two-device check

1. Connect while both devices are awake on the same Wi-Fi. Confirm Safari text, colours, a normal click, two-finger right-click, drag, keyboard shortcuts, rotation, trackpad mode and sound.
2. Enable blackout and double-tap the iPad. Confirm its original brightness returns. Disconnect, then reconnect within a minute and confirm the same session is still running.
3. Disconnect for the full minute. Check the iPad returns to My Macs with a valid Resume action. Wait for Auto-Lock, then trigger the phone Shortcut with Focus initially off.
4. Check the saved Mac returns and reconnects. Repeat with the phone viewer closed to check the 150-second unattended timeout. If wake fails, check Focus propagation, lock state, foreground activation, JIT and the save in that order.

## Low battery while streaming

On the **Host**, turn on **Save & Close at 10% While Streaming** to request a save when the foreground iPad is unplugged and reaches 10% or less during a connection. This is off by default. The host checks the battery on the existing session timer. A missing reading or a plugged-in host does not trigger it. It disconnects the client before requesting one save for that VM run. Charging the phone has no effect on this decision.

Keep enough free space on the host for the save. If it fails, the Mac stays open for local attention and hosting stays stopped. Connect power and save locally before leaving it unattended. The setting cannot wake a powered-off device or guarantee completion before iPadOS suspends the app.

To measure standby separately from streaming, record the iPad charge over matched unplugged intervals with the same radios, room temperature, screen brightness and accessories. Compare the running host with blackout, the locked iPad after Save & Close and an ordinary locked idle iPad. A reported battery drop for the whole device cannot isolate the app's draw. Shutdown includes the cost of rebooting to read the battery and cannot receive a Focus automation.
