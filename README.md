# Build 38 · Henge Remote on Build 37

Based on `codex/idream-performance37` at `3215682`. The build applies `remote38.patch` after the original `performance37.patch`. The app retains the Build 37 launch helper, read-ahead, CPU waits, and adaptive frame pacing. Remote encodes a separate SDR video stream, including when the host uses the wide-color Metal output. The streaming, pairing and media code is adapted from Henge Combined build 276.

## Three-minute standby

Install the same build on both devices. First resume any older snapshot with its own build, shut down macOS normally and back up the Mac folder. Snapshots are specific to the app build, Mac, disk and settings.

1. On the iPad, open **Settings → Henge Remote → Host**. Create a pairing key. Turn on **Save & Close After Disconnect** and **Stay Available After Saving**. Optionally enable **Black Out Host During Remote Use**. Start the Mac once. Leave the iPad plugged in with Henge in the foreground.
2. On the Duo, select **Client**, save the pairing key and turn on **Connect on Activation**. Allow local network access. Connect over Wi-Fi first. For access away from home, see the private VPN instructions below.
3. Set **Save after disconnect** on the iPad or tap the timer icon on the connected Duo. The iPad stores the choice across launches. Choose immediately, 30 seconds, 1, 3, 5, 10 or 30 minutes, a custom number of seconds up to 86400, or Never. Never disables the automatic countdown. The phone can change this setting only when the host enables disconnect saving.
4. Tap ×, switch apps or lock the phone. The countdown runs on the iPad from detected disconnect. An abrupt network loss can take about 12–15 seconds to detect. Reconnecting cancels the timer. **Keep Open** cancels it locally for this disconnect.
5. At expiry the host pauses, writes, verifies and closes the VM. A returning phone waits if the save is underway. After the session closes, an authenticated connection requests a restore of exactly that Mac. The host checks availability, JIT and snapshot compatibility again. It never substitutes another Mac or starts a fresh boot on a missing save. If the phone leaves during restore, the disconnect timer starts again once the Mac runs.

Double-tap the black screen to reveal the iPad. **Stop Hosting** ends standby and returns to My Macs. The blackout is visual only. Keep the iPad secure. Locking it or taking Henge out of the foreground can end standby. Manual Save & Close, low-battery and thermal saves end hosting. Failed saves or restores may need attention on the iPad. If the save fails, check free space and resume the paused Mac locally.

## Where the work runs

The iPad runs one virtual Mac. The phone receives its guest display and optionally the guest speaker output. It sends pointer and keyboard events. No disk, snapshot, pairing record for JIT, camera or microphone data is transferred by this protocol. Anything already visible or audible in the guest can be shared. Host mode covers any running Mac in this app. Local mode opens no Remote listener.

Streaming requires a foreground host with a working Metal guest display and a hardware HEVC encoder on iPadOS 17.4 or later. The phone waits up to about five minutes while the host opens. It retries briefly after a lost connection. The iPad saves using the same verified Save & Close operation as the manual control. Automatic disconnect saving is opt-in. Saving may fail due to storage, a device interruption or an incompatible session. Wait for My Macs before manually locking the host. Background state freezing is a separate feature.

With Stay Available off, a save releases the idle timer and shuts down the listener. Build 36 silent background mode remains separate. It does not keep Remote listening when the iPad is locked or Henge is in the background.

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
3. Set 30 seconds from the phone. Close the app and wait for standby. Check that the host stays awake with the VM stopped. Open Henge on the phone and verify the same unsaved document and cursor position return. Repeat with a connection during the save and a disconnect during restore.
4. Exercise immediate, Never, custom and the default 180 seconds. Check loss of connectivity, incorrect keys, Stop Hosting, low space, missing disk, a held JIT region and a full overnight standby before relying on remote access. Repeat over cellular with the private network configured. Check local silent background behavior separately with Remote off.

## Low battery while streaming

On the **Host**, turn on **Save & Close at 10% While Streaming** to request a save when the foreground iPad is unplugged and reaches 10% or less during a connection. This is off by default. The host checks the battery on the existing session timer. A missing reading or a plugged-in host does not trigger it. It disconnects the client before requesting one save for that VM run. Charging the phone has no effect on this decision.

Keep enough free space on the host for the save. If it fails, the Mac stays open for local attention and hosting stays stopped. Connect power and save locally before leaving it unattended. The setting cannot wake a powered-off device or guarantee completion before iPadOS suspends the app.

To measure standby separately from streaming, record the iPad charge over matched unplugged intervals with the same radios, room temperature, screen brightness and accessories. Compare the running host with blackout, the locked iPad after Save & Close and an ordinary locked idle iPad. A reported battery drop for the whole device cannot isolate the app's draw.

# Build 37 · App launches, motion and CPU efficiency

Derived from the Silent Background branch at d45c72c. Keep the original IPA and back up the disk and auxiliary storage. Resume a suspended Mac in its original build and shut it down normally before switching versions.

- Open Performance & Engine Tuning and choose Adaptive on a 120 Hz panel. Smooth desktop motion follows incoming desktop swaps for up to six seconds from deliberate input. Pointer-only updates cannot sustain it. Adaptive falls back under Low Power Mode, serious heat or repeated late presentations. The presenter keeps the latest dirty image while two display commands are outstanding. Guest commands and input remain ordered. Duo Cool retains its lower limits.
- Sleep during long CPU waits preserves the initial spin and existing thermal policy. With the default sync mode, an extended wait can park even at nominal temperature. An explicit sync mode of zero still opts out.
- Update the guest helper once via Session Details → Clipboard & Folder Sharing → Type Setup or Repair in Terminal. The existing touch companion still works without new launch notifications. A temporary random token labels app launches and switches, with the identity mapping held only by the guest helper. The host can briefly suspend idle pacing around user-initiated launches at nominal temperature. It does not renice macOS processes or change the saved CPU boost setting.
- Enable read-ahead for learning. After two matching launches the worker can advise up to 4 MiB of recurring root disk ranges on another early launch. The worker yields to demand I/O and stops on pressure, heat, background, pause or teardown. Profiles are rebuilt in memory for each VM instance. No extra save or disk index is written. File-backed guest RAM disables launch hints.
- Use the four switches independently, then restart the virtual Mac. With diagnostics on, check launch and backpressure totals on shutdown. A read following a hint does not establish a cache hit.

On the iPad, compare repeated launches after quitting, already-running app switches, a local page with trackpad momentum, mouse hover and native touch after idle, return and resume. Alternate settings with the same workload, VM RAM, display mode, brightness and initial temperature. Measure first usable window, actual presented intervals and energy per action separately. The automated tests check policy and integration only. They cannot guarantee a particular frame rate, power draw or speedup.

# Build 36 · Silent background mode

Based on the Build 35 Duo Cool development branch at `4d42f04`. This is a separate build series from the Build 276 release on main. Resume any saved Mac in its original build, shut it down normally and back up the disk and auxiliary storage before changing builds.

Turn on **Keep Mac Running Silently** in **Settings → Background & Instant Resume** or **Session Details → Saved session**. It is off by default. No guest helper update is required.

- On switching apps or locking the screen, iDream tries to play a loop of digital silence. It mutes the Mac, suspends microphone forwarding and releases held input. It leaves system volume alone.
- The running Mac skips automatic pause and saving for that trip away. If playback cannot start, the existing Auto-Save setting applies. Manual Pause and Save & Close still take priority. Turn the option off to restore normal background behavior.
- iOS restricts Metal in the background. CPU and network work can continue, but graphics submissions wait for the foreground. A guest task waiting on the GPU may stall. Returning restores audio and refreshes the display.
- **Save important work first.** Background audio offers no guarantee of continued execution. Calls, audio interruptions, power or memory pressure and system suspension can stop progress or lose unsaved work. Keeping the VM running can increase heat and battery drain. This experimental option is intended for personal device testing. Silent playback solely for background execution may fail App Store review.

## Verify on a device

1. With the option off, check your normal auto-save and resume behavior. Enable the option and start a disposable test in Terminal inside the Mac. Run `for i in {1..180}; do date +%s; sleep 1; done > ~/henge-background-test.txt` in zsh.
2. Switch apps for a minute, then return. Check for one timestamp per second during the interval. Repeat with the screen locked. In the iDream log, compare the time away with the guest block count and periodic performance samples. A positive total alone cannot prove continuous execution.
3. Repeat with the Mac playing audio and another app playing music. Check for silence from the Mac, uninterrupted music, no microphone capture and normal sound and display on return. Try a call, a route change and rapid switches. Verify that a manually paused Mac stays paused, Save & Close completes and shutdown ends playback.

The workflow applies `silent36.patch` after `duo35.patch` to pinned iDream `ce54699`. Run `python3 tests/test_silent36.py` in the assembled engine with Swift, Python and a C compiler. The portable tests exercise the playback controller with stand-ins, the generated samples, the real render callback and GPU synchronization. Actual scheduling requires an iOS or iPadOS device.

# Build 23 · Native OLED

Based on the verified Build 21 CPU branch. IO22 is independent. The new display mode is opt-in. Leave Native OLED off to keep the original controls.

1. Back up and shut down the VM completely. Install iDream-B23-OLED.ipa using your normal signing and JIT method. Do not move a suspended VM between versions.
2. After boot, open Terminal in macOS. Use Session Details → Clipboard & Folder Sharing → Type Setup or Repair in Terminal to update the guest helper. Review the command and press Return. The helper reports a standard color-space code and EDR availability, without screenshots or ICC files.
3. Open Session Details → Display, enable Native OLED and leave Mac color profile on Automatic. Check Guest report and Metal output. On a P3 screen with a recognized profile the output is Linear P3 · 16F. With an older helper, choose the exact profile shown in macOS Displays manually. Unknown or custom profiles in Automatic use sRGB compatibility. Use 100% virtual brightness for comparison.
4. If the guest offers Display P3, select it there and confirm the reported profile. Do not force a mismatched profile. Compare research/oled/chart.html in native and guest Safari, including the neutral ramp. If the two strips already match inside the guest surface, the renderer cannot recover missing primaries.
5. Allow HDR highlights is experimental and off by default. It requires the helper to report active guest EDR with matching primaries, a floating-point surface and host headroom. Ordinary SDR white remains 1.0. No synthetic HDR is added. Disable it if the guest has already tone mapped highlights. External displays use their own gamut and headroom.
6. Toggle Native OLED off at any time to compare against Build 21. Check cursor edges, a stationary desktop after a profile change, sleep and resume, external display switching, thin text and sustained thermal behavior. The half-float path uses about 65 MiB more for three full-size 2752 × 2064 drawables. Actual bandwidth, color accuracy and sustained brightness need device testing.

The final overlay is oled23.patch, applied after cpu21.patch. The optional developer color probe keeps the v2 SDR preview and writes separate linear P3 half-float raw and JSON files for the float path. Use the linear files and post_check for wide output. The older v2 expected-byte comparison is for compatibility mode only. Captures include desktop pixels and should be kept private. See research/oled for the precursor study and test chart.

# Build 20 · Scrolling, touch recovery and iDream keyboard

Includes the Build 19 keyboard changes below. Turn off automatic keyboard opening, shut down and back up the VM. Install Build 20 with the usual signing and JIT setup. In macOS open Terminal, choose Session Details → Clipboard & Folder Sharing → Type Setup or Repair in Terminal, review the command and press Return. Restart the guest and turn automatic opening back on. Check Accessibility for iDream Keyboard if prompted.

Start with Scroll Speed at 0.30. The minimum sends one tenth of the old minimum synthetic movement. Two-finger trackpad scrolling now scales both contacts together. Native touchscreen and physical mouse speeds are unchanged. Cursor taps and mouse buttons are silent. Guest apps can still play their own sounds.

The companion keeps its direct device through control response errors, checks the display association every two seconds and retries sooner after transient failures while connected. On an idle verified V2 reader, Test direct touch in macOS now checks the existing USB connection. Tap the test window within 30 seconds. If no window appears, update the guest helper. An unconfirmed test switches to pointer input until reconnect or retest. A successful test confirms that window only.

Test a long Safari page with native touch disabled at 0.10 and 0.30, then enable native touch and check the first tap after sleep, changing app and changing display size. Compare real scroll distances on each device. Host tests measure input events and cannot predict the browser's acceleration.

# Build 19 · Keyboard focus and key previews

iDream is the default automatic keyboard for this build. To use the system keyboard instead, select iOS in Session Details → On-screen keyboard. The same section lets you switch off enlarged key previews. Previews show the pressed character even in password fields. The focus helper receives no keystrokes.

For a clean helper upgrade, turn off automatic keyboard opening before fully shutting down and backing up the VM. Install Build 19. In macOS open Terminal and use Session Details → Clipboard & Folder Sharing → Type Setup or Repair in Terminal. Review the command and press Return. If the previous keyboard app was already running, restart the guest after setup. Enable automatic opening and confirm that iDream Keyboard is allowed in macOS Accessibility. If necessary re-add the updated copy from ~/Applications.

The helper rechecks missing accessibility elements before reporting blur. The host briefly protects the keyboard while typing. A new touch on the Mac or trackpad clears that protection. Fallback sampling runs every 125 ms with host checks every 25 ms. Actual response time depends on guest load. Manual presentation, toolbar independence and physical keyboard suppression remain.

Test the first letter in a fresh Safari field, type quickly, switch fields and tap a non-editable control. Verify uppercase and shifted previews and hide the toolbar with the manual keyboard open.

# Build 18 · iDream Keyboard.app

The keyboard helper now has its own macOS application identity. Only iDream Keyboard needs Accessibility. The clipboard and touch helpers work separately.

1. Back up the VM, fully shut down macOS and install Build 18 with the same signing and JIT setup.
2. Open Terminal in the guest. In Session Details → On-screen keyboard enable automatic opening, select Type Setup or Repair in Terminal, review the command and press Return. Wait for Finder to reveal iDream Keyboard.app.
3. Allow local network access if asked. In macOS System Settings → Privacy & Security → Accessibility enable iDream Keyboard. If missing, choose + and press Shift-Command-G to enter ~/Applications/ then select iDream Keyboard.app. Its keyboard menu bar icon also opens Accessibility settings or locates the app in Finder.
4. Confirm Session Details shows Focus helper connected. Test two Safari fields and manual dismissal with the physical keyboard disconnected. Then connect a keyboard and check that automatic opening stops.

The app is ad-hoc signed for this guest. After replacing an earlier copy macOS may require you to remove its old Accessibility entry and add the current copy. The status icon indicates permission. Session Details separately confirms the connection. Disabling automatic opening stops focus monitoring after the next exchange.

# Build 17 · Automatic keyboard

Based on Build 16, commit 1755fd9. Shut down the guest and back up the VM before upgrading. Use the existing signing and JIT process.

1. Open Terminal inside macOS. In Session Details → Clipboard & Folder Sharing, choose Type Setup or Repair in Terminal. Review and run the command to install the paired helpers.
2. In Session Details → On-screen keyboard enable Open automatically in text fields. Choose System or Sill.
3. On the virtual Mac allow iDream Keyboard in System Settings → Privacy & Security → Accessibility. If necessary use Restart Installed Helper in Terminal under Offline recovery. The keyboard helper in Build 18 is ~/Applications/iDream Keyboard.app.

The macOS login helper uses Interactive scheduling because its input requests arrive over pipes and local HTTP. KeepAlive restarts the job after exit. The touch companion requests user-initiated activity while input is enabled, releasing it on disable, exit or prolonged host silence. Idle system sleep remains available. The installer updates the job for the current guest user only.

The focus worker runs independently of native touch. It uses macOS Accessibility notifications with periodic checks for app switches and missing notifications. It sends only a session identifier, state and field counter. No text values, passwords or window titles are requested by the focus worker. Automatic opening is off by default and suppressed for external displays and detected hardware keyboards.

Test with Safari’s address field, a Notes editor and a website form. Tap a non-editable control to leave the field. Dismiss the keyboard and wait on the same field, then focus a different field. Open the keyboard manually and hide the toolbar with the eye icon. The keyboard should remain open until dismissed. On Duo use the four-finger tap to reveal the toolbar again. The landscape layout fits the unzoomed guest around a docked system keyboard or the automatic Sill deck. Some custom controls may not expose focus, and tapping blank space may leave the same field focused.

# Build 16 · Touch recovery

Based on Duo Build 15. Shut down and back up the Mac before updating. Install the IPA using your existing signing and JIT process. In the guest open Terminal, then use Session Details → Clipboard & Folder Sharing → Type Setup or Repair in Terminal. Review and run the command to update both guest helpers.

The companion retries delayed display properties, checks the event service more frequently and rejects loss of a previously verified service UUID. The host allows longer for login, restore and USB setup. Temporary UUID and network failures no longer immediately force the five-contact mode. Session diagnostics separate polling, USB reads and AppKit test results.

For a delivery check, select Test direct touch in macOS and tap the guest test window within 30 seconds. If the test ends without confirmation, pointer controls remain available until reconnect or retest. This test starts a fresh connection and verifies only the test window. A USB read alone cannot establish that an app processed a tap.

# Build 15 · iPhone Duo

Based on Build 14 (3d4295e), including power monitoring, touch recovery and Shift-L. Shut down the guest fully and back up the VM before updating. Use the same signing and JIT setup.

On iPhone19,4 choose macOS 27 and the Mac17,13 profile. In Mac settings → Display select iPhone Duo (Unfolded) → 100% (2670 × 1878) and enable Dynamic Island (Experimental). Manual presets require Portable SSD Auto-Adapt off. Cold boot and check Session Details → Dynamic Island. macOS controls whether the Island appears. The 13-inch M4 iPad retains its original 2752 × 2064 mode.

Tap once with four fingers together on the Duo session to show the toolbar, including in Touch V2. Repeat while visible to keep it open. Use the eye button to hide it. Check with native touch connected and with the fallback trackpad. The edge button and Shift-L remain available.

# Build 13 · M4 display identity and diagnostics

This revision adds `panel13.patch` after Build 12, preserving the 2752 × 2064 mode. With Dynamic Island enabled on a compatible Mac17,13 guest, the emulator supplies the K114sAP board, Apple M5 Pro label, built-in panel dimensions and DisplayID 0xa06e. The panel fix writes only existing property slots. It removes the prior missing-property insertion because moving adjacent tree nodes during boot can cause a panic. See the [upstream change](https://github.com/BlkDev9/Henge/commit/c4303c8).

Use a cold boot of a test copy with macOS 27 on a 13-inch iPad Pro M4. In Mac settings select the Mac17,13 profile, 100% resolution and Dynamic Island (Experimental). The display is guest-rendered. Check Session Details → Dynamic Island for board, cutout and display observations after login. Never move suspended sessions between app versions. Turn the feature off for the usual Build 10 display.

# iDream M4 Build 10

This candidate keeps [Build 9](https://github.com/stride-praline-2f-ai/Henge-Combined/tree/4ee196e35674f96f67276878c2ed66e3937e1d3f) and applies `build10.patch` last. Use the original signing and JIT procedure. Fully shut down and back up your virtual Mac before changing builds. Use a copy for testing. Do not carry a suspended session across versions.

* On 16 GB iPad Pro M4 models use Settings → Performance & Engine Tuning → 16 GB M4 FastMem preset. This opt-in preset uses Hybrid, TLB first, automatic window sizing, 256 KiB batches and counters off. Turn it off to restore the previous settings. Fully shut the virtual Mac down and start again after changes. Explicit henge-env.txt overrides still win.
* Graphics and DMA fixes follow [BlkDev9/Henge](https://github.com/BlkDev9/Henge/tree/a2e307953a8a4428d5648c5f5063f64c2f834fef), Elvis-Luo's GPU work and the Stride 207 port at c8dc58f. The display and USB configuration stay on Build 9.
* From the power menu choose Pause Mac or Save & Close. Manual saves verify the snapshot header and machine identity before close. The Home Screen shortcut Save & Close Mac uses the same path. Manual saves are available with automatic Instant Resume off.
* Physical keyboard remapping is off by default. Turn on Control-Tab, Control-Q or Control-Space individually in Settings. Thermal and frame diagnostics include process CPU time and wakeups when available.
* Keyboard and quick actions adapted from BlkDev9/Henge. Session controls and counters also draw on earlier Stride ports and Martin Hartl's work. See the upstream projects for authorship and GPL license terms.
* Unchanged defaults include FastMem, 60 Hz display, CPU limits and thermal scheduling. No new signing entitlements. Test on hardware before using a primary disk.

## Build 9 base notes

> [Touch Display V2 setup, tests and rollback](TOUCH-V2.md) · [V1 notes](TOUCH-DISPLAY.md)

# iDream Efficiency M4

**Touch Display V2 Build 9** starts with controls hidden. Tap halfway down the right edge to reveal them. [Automatic touch, helper setup and Apple Account checks](TOUCH-V2.md#build-9--automatic-touch-and-session-recovery).

This branch builds pristine JacobSalih/iDream at ce54699322b49cb532c6ab3801e3179d02cc35b4 with direct.patch, selective.patch, touch.patch, hybrid.patch, sustained.patch, efficiency.patch, touch-display.patch, touch-v2.patch, touch-reliability.patch, touch-restore.patch, touch-priority.patch, helper-recovery.patch, touch-idle.patch and session-start.patch applied in that order. The previous Direct Touch IPA remains on experiment/idream-direct-touch. This branch adds no app entitlements. Sign the IPA as usual and use the normal iDream JIT setup. Back up existing disks and shut down macOS completely before changing builds or strategies. The app identifier stays the same.

## Changes from Sustained M4

The parent is [32db060](https://github.com/stride-praline-2f-ai/Henge-Combined/commit/32db060a7ff49e9f099c9c1a365caa46b0aaab15). CI verifies the original five patch hashes against the Sustained M4 artifact. Use that build to roll back after a clean guest shutdown.

* Adapted from [oliverames, Henge #176](https://github.com/Leviidev/Henge/pull/176) at 2e3b79c. CPU 0 drains up to 32 already waiting RX frames per batch. Single frames need no timer. When fewer than 32 slots are free, the consumer releases each one immediately. The first unaccepted frame stays queued. Set HV_RX_BATCH=1 in Documents/henge-env.txt and restart the VM for per-frame delivery. This is independent of the FastMem batch control. The PCI layer already filters repeated level assertions, so the test counts requests to assert INTx. Socket buffers, compiler flags, Metal retry, TX, DNS and discovery stay as on Sustained.
* Adapted from [Leviidev, Henge #250](https://github.com/Leviidev/Henge/pull/250) at ba06f2a. Private interrupt changes can refresh a single CPU. Shared interrupts retain global refreshes, including an immediate refresh when routing changes. Block records occupy 64 bytes with full generation counters. The narrow page-end recheck uses a single conditional branch. A 16-byte access already has an exact tag test. The late FastMem probe, permission checks, retry targets and CPU ownership rules are preserved.
* Both versions run the same device and memory boundary cases. Test-only code counts priority scans and emitted words. The release adds no default logging. Thermal and frame diagnostics now include a CPU 0 JIT sample when the publication lock is free. Results measure synthetic work. Compare the same web workload, network, settings, charge state and initial thermal state on the device before drawing conclusions. Check for missed input, network stalls, frame pacing and thermal transitions over 20 minutes. Use separate cold starts for each build.

## JIT and interrupt checks for the fork

The exact draft at ba06f2a still refreshed every CPU after private DIR, redistributor and priority-mask writes. The adaptation narrows these writes to the affected CPU. It retains global updates for shared deactivation, rerouting and SGI sends. It performs no wake suppression. The eight-CPU split-mode test includes mask changes, redistributor writes, private timer assertion, acknowledgement, split EOI and deactivation. Per 1,000 synthetic cycles, the local priority scan counts were 97,000 on Sustained, 61,000 on the first port and 12,000 on this version. Scan counts are specific to that workload.

The 64-byte record saves 16 bytes per published block at equal occupancy. The separate Compact JIT metadata preference selects 4 or 8 bytes per entry in each of three exit tables. The workflow runs both settings and two TLB layouts with rechecks on and off, using Hybrid in both orders and a disabled baseline. The page-edge test uses two adjacent virtual pages separated by a guard page in physical RAM and compares every byte after each instruction.

With diagnostics on, compare successive Sustained JIT samples from the same session. The held count is the current record count, published is cumulative, and resets includes all resets. Overflows counts resets where reservations exceeded the effective code limit, once even if several workers ran out at the same time. Multiply reservedWords and capacityWords by four for bytes. Reservations include slack in each worker's chunk and can briefly exceed capacity before a reset. These values do not measure resident RAM. Low overflows with frequent resets suggests investigating other reset causes before changing cache size. Tracing is optional and disabled by default.

## Sustained performance

Use a full guest shutdown when changing builds. Back up your VM first. The guest display supports 60 and 120 Hz with a 60 Hz floor, including legacy preferences and overrides. iPadOS controls actual presentation. The experimental vblank source remains opt-in. The Metal presenter skips motion-only updates for the hidden Direct Touch pointer and still redraws visibility transitions.

Adaptive thermal scheduling defaults on. Unset Faster Idle Wakeup now means no polling. At Fair, Serious and Critical the engine suspends requested CPU boost, suppresses idle polling and allows waits on delayed acknowledgements after the initial spin. Nominal restores requested settings. The underlying timer deadline includes time spent polling. The VM retains its display mode, CPU count, RAM and JIT across thermal transitions. Turning adaptation off reverts to the prior heat threshold and unset idle behaviour. HV_ADAPTIVE_HEAT=0 is also supported.

Hybrid and Cached offsets only now keep track of occupied pages in both lookup orders. The owning vCPU handles possible matches and long ranges. Remote invalidation still uses walk and branch-cache sequence checks. Classic stays unchanged. Use TLB first as the baseline and compare FastMem first separately.

Leave Thermal and frame diagnostics off for scoring. For diagnostics enable that toggle and fully restart the guest. HV_HEAT_TRACE=1 is independent of heavy FastMem counters. Sustained CPU summaries cover approximately ten seconds per running vCPU. The threadNs value is CPU time. syncTicks and idleTicks are elapsed 24 MHz counter ticks, parks counts attempted waits, remote counts peer completions and fallback counts attempted remote invalidations falling back to a post. Metal reports presentation callbacks, invalid or unordered timestamps and inter-presentation gaps rounded up to milliseconds. Value 101 includes all gaps above 100 ms including idle time. Measure continuous animation separately. Long pauses and idle periods skew summary metrics. No network service is needed.

## Controls

Enable Direct FastMem in Performance & Engine Tuning. On a 16 GB device try Hybrid with TLB first, Automatic, a maximum batch of 256 KiB and logging off. Full shutdown and restart applies changes. Try Cached offsets only, Classic mappings or FastMem disabled to compare the same guest. All three strategies retain the same touch controls and 0–420 ms slider in Details → Pointer. Direct touch hides the cursor overlay until mouse use or switching to trackpad mode.

* Hybrid starts eligible pages on a validated offset. It counts consecutive matching admissions after page walks, without adding per-hit recording. Three matching admissions permit promotion. Replacing a backing page delays promotion for three more matching admissions. Adjacent already validated pages with at least two matching admissions can join a batch if their virtual and host addresses, RAM region, permissions and attributes agree. The same alias can be reused only after a new validated walk. Rejected batches fall back to offsets and disable batching on that CPU. Three failed singles stop further promotion attempts.
* Cached offsets only uses the same guarded fast lookup with no Mach mapping or aperture reservation. Classic mappings keeps the previous aperture lookup and mapping policy. In TLB first mode the existing A-B-A admission filter runs before all three strategies.
* Each CPU owns its own 64-byte tag and offset slots and 32-byte auxiliary records in the new strategies. 1 GiB coverage uses about 6 MiB of these records per CPU. Automatic starts at 1 GiB for the new strategies on devices reporting at least 14 GiB physical and at least 3 GiB available at configuration. Otherwise it keeps the previous starting tiers. A virtual reservation does not allocate a second copy of guest RAM. Pressure limits can shrink or drop the window. The guest RAM allocation is unchanged.
* HV_DIRECT_POLICY accepts hybrid, offset or alias. HV_DIRECT_BATCH accepts 1, 4, 16 or 128 pages of 16 KiB. HV_DIRECT_MB accepts 0 (automatic), 64, 256, 512 or 1024. HV_DIRECT_ORDER accepts tlb or direct. HV_DIRECT_STATS=1 enables diagnostics and can affect performance. Documents/henge-env.txt overrides the UI.
* FastMem routes CPU counts admissions by route, promotions, successful batch pages, reuse, backing changes and failures. They count fills and pages, not individual JIT accesses. FastMem CPU maps counts successful VM calls and FastMem costs CPU reports accumulated per-CPU times. Do not sum snapshots or treat CPU sums as wall time.

## Tests

The workflow runs stock tests first. It checks native ARM64 JIT memory operations, both lookup orders, permission and invalidation handling, contiguous and discontiguous pages, pressure changes, promoted aliases and the iOS app package. The Linux sanitizer run also injects rejection of mappings. The Swift test patch aligns outdated keyboard and contact expectations with the pinned source, retaining release, scroll, hold, cancellation and no-stray-click checks.

In remap.csv, policy 0 is Classic, 1 is Hybrid and 2 is Cached offsets only. Stable rows describe 128 adjacent prevalidated pages, batch cap, call count and pages merged. Churn rows give sample, call count and elapsed nanoseconds over 2,048 forced backing changes. stress.txt compares 25,000 seeded TLB collisions per policy in the same order. benchmarks.csv covers a warm translated loop with ordinary and deliberately colliding addresses. switches.csv compares the old M4 and current context switch behaviour. Timings are microbenchmarks on a hosted Mac. Validate on the iPad using repeated matched cold boots, the same power and thermal conditions, with counters off.
