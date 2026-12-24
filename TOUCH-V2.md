# iDream Efficiency M4 · Touch Display V2

V2 is based on the working [V1 revision](https://github.com/stride-praline-2f-ai/Henge-Combined/commit/2cb6e0d0ad1081eb3f5ff6f86fdb1884e6c8a8fd). The workflow applies the original seven patches byte for byte and then applies `touch-v2.patch`, `touch-reliability.patch`, `touch-restore.patch`, `touch-priority.patch`, `helper-recovery.patch`, `touch-idle.patch` and `session-start.patch`. The app and JIT helper are version 0.0.2, build 9. The bundle identifier and signing requirements stay the same.

**Fully shut down macOS and back up your VM folder before installing or rolling back.** The virtual USB controller has a new memory layout. Suspended sessions are incompatible across versions. Keep the working V1 IPA. Replacing the app can affect the existing local VM, and deleting it can remove local files. Use the same signing identity and ordinary JIT setup.

The Xcode 26 compatibility build also applies `sdk26.patch`. It uses the same touch and Efficiency M4 code. Xcode 26 cannot compile the iOS 27 external screen accessory or query the newer NSScreen touch capability diagnostic. Use the Xcode 27 build for those features. The local iPad display, helper association and direct AppKit tap check remain available in both builds.

## Build 9 · automatic touch and session recovery

**Tap halfway down the right edge** to show controls. The toolbar starts hidden on every boot. The transparent button occupies 44 × 44 points just inside the right safe area. It has a VoiceOver label. Four-finger gestures on iPad still go to the Mac. The optional Spotlight pull now starts on the visible toolbar. System controls belong to iPadOS.

Native Touch, USB Touch Display and Enhanced V2 start enabled on a fresh configuration. Existing choices take priority. Direct Pointer is the default while waiting for the signed-in guest. After the companion connects, the host checks the display association and actual USB reader before switching. A returned companion can interrupt the timeout delay. A new boot retries the requested profile even if the previous boot needed the five-contact fallback.

Keep a working Build 6 or 8 helper installed. For a new user or broken installation, open Terminal in the trusted Mac and choose **Session Details → Clipboard & Folder Sharing → Type Setup or Repair in Terminal**. Review the command, then press Return. This installs both components or restarts the matching pair. Allow Local Network if prompted and keep the background item enabled. Offline recovery can restart already-installed files. Guest login and permission prompts remain user-controlled.

### Apple Account verification

This branch uses [iDream main at ce54699](https://github.com/JacobSalih/iDream/tree/ce54699322b49cb532c6ab3801e3179d02cc35b4). The installer saves one identity for the catalog and portable manifest. Keep the existing VM, disk and auxiliary storage together. Switching a profile no longer regenerates the board serial. Do not clear account storage or rotate identifiers to troubleshoot verification.

For “Unable to verify”, enable automatic time in the Mac. Open Terminal and use **Session Details → Apple Account → Type date and HTTPS checks in Terminal**. Review and press Return. The command prints UTC and requests only public headers from account.apple.com and idmsa.apple.com, without credentials. Compare the server dates against UTC. HTTP errors such as 403 still confirm a response. A 000 with a curl error points to a failed request. Check for DNS errors, a timeout or certificate validation errors. The session DNS counter covers every app. After eight consecutive failures, the resolver now falls back for 30 seconds and retries automatically. An explicit DNS proxy opt-out is preserved.

Connectivity checks cannot confirm sign-in. [Apple documents iCloud support](https://developer.apple.com/documentation/virtualization/using-icloud-with-macos-virtual-machines) for eligible VMs created on a Mac using the Virtualization framework. If the Mac reports an unsupported device, [iCloud.com](https://www.icloud.com/) provides web access to supported services.

## Build 8 · first press after idle

This touch-only build uses the same guest helper as Build 6. If both components were updated from Build 6, leave them installed. As with any build change, shut down the virtual Mac fully and keep a backup first.

Enhanced Touch V2 now sends a zero-contact report after half a second with no outstanding contacts, releases or transfers. It pauses these checks while parked. This keeps the 16-bit scan clock advancing and checks the actual guest USB reader before the next gesture. A missed read after 600 ms triggers same-port verification even when helper acknowledgments are arriving. No failed touch is replayed. The separate graphics experiment is excluded.

In Session Details → Touch input, look at the counters before and after waiting ten seconds and tapping once. A finger start without a gesture sent points to filtering, layout or an interrupted gesture. A sent gesture with no matching first-press read points to USB delivery. If both advance and the app still ignores the tap, try the explicit AppKit test and repeat the idle interval within its window. Idle checks alone cannot prove an app received a direct touch. These counts contain no positions and reset on a fresh connection.

## Build 6 · keeping the digitiser connected

Update the guest helper **once per guest user** from this build. Setup stages and checks both signed components before replacing the login job. It reuses an identical pair and rolls back a failed registration. The login job supervises the companion. Keep the background item enabled and allow Local Network if prompted. If the job is unloaded, **Restart Installed Helper in Terminal** reuses the installed files without downloading anything. Open Terminal first, review the typed command, then press Return.

The verified V2 panel is owned by the running VM. A clipboard timeout, network silence or companion restart alone no longer unplugs it. A restarted companion checks the existing provider UUID, device identity and associated HID service before reusing them. An interrupted gesture is released and its unsent moves discarded. A same-session return can resume through a consumed neutral USB report after half a second without a helper response. This requires a previously verified display in the same VM. A disk restore still requires fresh guest evidence. A disconnected controller, a failed reader check or an invalid display binding still requires recovery. Input pauses while saving.

## Returning to iDream

On iPad, the session requests every screen edge even in trackpad mode, during setup and while reconnecting. Tap the middle of the right edge to restore hidden controls. To stop Home and App Switcher taking over a pinch, turn off **Four & Five Finger App Switching** in **iPad Settings → Multitasking & Gestures**. This affects all apps. [Apple’s iPad guide](https://support.apple.com/guide/ipad/ipad2q9j404h2/ipados) describes the setting. Apps can request screen edges, but cannot change this switch.

The native screen forwards contacts directly when ready. Without a native panel, iDream sends four fingers to the emulated USB trackpad until lift. Check **Trackpad** settings for fallback gestures and **Touch Display** for native gestures. Releasing a finger retires the four-finger chord without a toolbar toggle. Check pinch, spread and app switching both before and after connecting the helper.

During a background save, wait for “Resuming Mac…” to clear. A verified V2 reader can keep handling touches during a helper delay without a fixed HTTP deadline. Lost mapping, a frozen reader and a stalled contact sender still have separate checks. A pending association can resume without restarting the whole setup. Test the first tap after a longer save, then a stationary hold and a four-finger spread. Stop testing if the device gets hot.

## First run

1. Start macOS 27.2 or later. Use the trackpad or pointer to sign in. The user-session helper handles the display association.
2. In Session Details → Touch input, check that Native Touch, Touch Display and Enhanced Touch V2 are enabled if you previously turned them off. Keep Try integrated digitiser on initially. Update the bundled helper from Clipboard & Folder Sharing inside a trusted VM as described in the [setup guide](TOUCH-DISPLAY.md). The helper also provides clipboard and file sharing.
3. Choose **Test direct touch in macOS** and tap inside the test window within 30 seconds. Reopen Details to read the AppKit result. Opening Details during a ready V2 session releases touches while keeping the virtual device attached. Running the probe starts a fresh association.
4. V2 requests priority at all four edges even with the toolbar visible or while the helper reconnects. Tap halfway down the right edge to restore the toolbar. Use full screen with a trackpad. iPadOS can still retain system gestures.
5. For a 120 Hz guest, select 120 Hz in the existing display refresh preference on a compatible device and cold boot. Input pacing and guest display refresh are separate. Low Power Mode, thermal limits, frame scheduling and guest load can reduce throughput.
6. Disable Enhanced Touch V2 for the original five-contact pipeline. Two device setup errors trigger a five-contact retry. Switch off Touch Display to test the original relay, or disable Native Touch for pointer input. For a complete rollback, shut down fully, sign and reinstall V1 and update its helper from that build.

## Loading a save and recovering frozen input

Use only a save created in the same installed build with the same VM settings. The app checks snapshot compatibility before loading. Never delete an incompatible save to upgrade. First use the old build to resume and fully shut down the guest. Keep your backup.

On disk restore, iDream starts a fresh host session before vCPUs run. For a compatible local V2 device, the guest helper can retain its panel after checking the live service and display UUID. A missing helper, mismatched settings or rejected association takes the normal reconnect path. Touch stays blocked during verification. The hardware pointer is available when the VM is running.

On first attachment or disk restore a current helper must acknowledge the challenge and the guest USB reader must consume a neutral report before direct V2 input opens. Look for “reader verified” in the session log. If the activation report stalls for two seconds the host retires the attempt and retries. This tests transport, not whether an application acted on the touch. An old helper without challenge support cannot provide the same checks.

To check disk restore separately from app switching, use a backed-up test VM and an existing valid save from this exact build. Check for “start=resume”, then “verifying saved panel” and “reader verified” or a fresh attachment. Verify a first tap, pinch, scroll and hardware pointer response. Do not interrupt a save to test this.

## Helper recovery

**Install both updated guest components once**, even if the previous app showed Active. Open Terminal in macOS, then choose the setup or update command in Clipboard & Folder Sharing and press Return in Terminal. The parent supervisor and touch companion travel together. An older helper can still connect using the previous protocol, with a fresh attachment on return.

The guest can rejoin a live connection after a helper restart. The host waits for pending releases and checks for an actual guest read before accepting new touches. The supervisor retries child launches with a delay of one to eight seconds and restarts a silent child after thirty idle polls. Hardware pointer input remains available while a running VM reconnects. Use **Reconnect touch helper** only to explicitly force a new handshake. Permission and OS version errors still require user action.

To check it, switch away while idle and return after the save completes. Look for “Touch Display reader reverified” in the log. Repeat while dragging and verify the contact is released. Quit the touch companion inside a test guest and check that it returns. Also test a long background stay, a clipboard paste and rapid app switches. If iPadOS terminates the whole host, restarting from a compatible snapshot or cold boot is still required.

## Reliability checks for build 4

Update the guest helper from this build after shutdown, backup and installation. The host owns direct reports, including releases. The companion checks the live display UUID and HID service on return, when the display changes, after transport errors and every ten seconds during direct operation. Eight missed direct mapping checks trigger recovery. A guest resolution change with the same valid association should preserve the panel.

The controller now waits up to 750 ms of running time before answering the report-rate query on the next board poll even if the mapper is late. This limit is provisional. A rate answer alone cannot enable touch. Check the log for “feature wait limit reached” and confirm integrated properties and a direct tap, especially on a busy cold boot.

1. Start with the working VM identity. Check the boot revision, then record the epoch at “direct USB ready”. During activation, move the hardware pointer and check continuing guest animation and keyboard response. Distinguish a moving guest with lost touch from a whole-session stall. Do not count an intentional VM pause or snapshot save as activation time.
2. Open and dismiss Details and cancel the shutdown dialog. Controls must remain reachable, contacts must release, and a healthy panel should keep the same epoch. Try all edges with controls shown and hidden, away from the controls themselves. Check the top-right corner, and pinch and spread four fingers with the keyboard attached.
3. Switch apps twice quickly during a drag. Expect “parked USB”, “verifying USB” and “direct USB ready” at the same epoch for a retained mapping. Verify no stuck drag, stray click or repeated helper report conflicts. Test a new tap immediately after ready. An actual detach or failed verification should give a diagnostic and a fresh epoch.
4. Stop if input sticks, the guest freezes or thermal state rises to Fair. Keep a short session log around the first failure and compare with the timestamped guest helper log. Do not infer physical gesture recognition, heat or latency from the automated tests.

## Changes and evidence

- The high-speed USB touchscreen on port 5 can now use an 84-byte input report. Ten 8-byte records follow the report ID, then the contact count and a 16-bit scan time in 100 microsecond units. Width and height estimate contact diameter in each guest axis from UIKit's major radius and the mapped display rectangle. This is a radius estimate. Finger pressure is never fabricated. Pencil force keeps its original six-bit path.
- The host consumes up to eight [coalesced samples](https://developer.apple.com/documentation/uikit/uievent/coalescedtouches(for:)) per moving touch per event. Equal timestamps form one snapshot. Motion between contact transitions is replaceable under backpressure. One report can be outstanding. A lift has its own retirement report. Only that ID has a 60 ms reuse delay. Rolling IDs let a new contact start without waiting for the old ID.
- The optional broad-contact filter applies at touch-down when the lower estimate of the radius is at least 45 points. Pencil bypasses this heuristic. Disable it for missed touches. Live contacts re-anchor on image layout changes. A new guest epoch still cancels stale input.
- A [display link](https://developer.apple.com/documentation/quartzcore/cadisplaylink/preferredframeraterange) runs only while touching. The HID feature reports the negotiated maximum of 60 or 120 Hz. The motion target adapts to actual display intervals and power or thermal constraints. The existing M4 performance preferences stay in force.
- **Measure touch timing** is opt-in. Close Details, use touch, then reopen it to see sample-to-USB-read and sample-to-next-[Metal presentation](https://developer.apple.com/documentation/metal/mtldrawable/presentedtime) means and maxima. The latter uses the newest consumed sample per frame. Neither metric proves that frame contains the guest's response. Use a high-speed camera for actual finger-to-visible-response measurements.
- The virtual device still uses USB. No physical XDR descriptor was available to establish the internal bus, matching rules or true contact limit. Ten is the virtual capacity. Hardware and iPadOS decide how many contacts arrive. The optional pull on the visible toolbar is a Spotlight shortcut. It cannot provide the hardware Dynamic Island, Live Activities, pre-login touch or wake from a suspended VM.

## Comparison checklist

Run the following command in the guest after updating the helper. For a physical comparison use the same read-only inspection mode on the reference Mac. Compare the reported built-in and integrated flags, grouping, main-display association, report rate, size and descriptor bytes where published. The dump is limited to the first 4096 bytes per visible touchscreen descriptor. Missing fields mean unavailable. The inspection does not register or reconfigure a device.

```sh
"$HOME/Library/Application Support/Henge/Henge Touch Agent.app/Contents/MacOS/henge-touch-agent" --inspect
```

| Test | Expected behaviour to check on device |
| --- | --- |
| Finder, Safari and Preview | Compare menu spacing and traffic lights after touch and trackpad input. Try long press, text selection, pinch and rotation. |
| Window management | Drag title bars, resize from a corner, flick to tile and reveal the menu bar in full screen. |
| Multitouch | Swipe three fingers for Mission Control, App Exposé and Spaces. Use four fingers to pinch or spread. Lift one finger and keep dragging another. |
| Edges | Test Dock, Notification Centre and Control Centre. Repeat with the toolbar hidden. |
| Keyboard and mouse | Hold Shift while selecting, alternate physical pointer movement with taps and verify that no mouse button or modifier sticks. |
| Lifecycle | Repeat the direct tap test after changing orientation, opening Details, locking and unlocking, guest display changes and host background/return. A new session waits for the guest helper. |
| Accessibility | Check System Settings → Touch Display and Accessibility → Touch. Try hold duration, ignore repeat and Ignore Touch Gestures with a working pointer available. Restore the settings after testing. |

Apple's references cover [PROLED XDR gestures](https://support.apple.com/guide/macbook-pro-proled-xdr/use-touch-gestures-wv2xzgrweunx/mac), [Touch Display](https://support.apple.com/guide/mac-help/change-touch-display-settings-mchlp1226tds/mac) and [Touch Accommodations](https://support.apple.com/guide/mac-help/use-touch-accommodations-h1jq0r998tz6/mac). The guest interprets these contacts and owns its menus and settings. Automated tests exercise transport and policy. Physical behaviour needs a running guest and reference hardware.
