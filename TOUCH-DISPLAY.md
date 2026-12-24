# Touch Display for iDream Efficiency M4

This experiment extends Efficiency M4 at `521c420`. Its six original patches stay intact. Apply `touch-display.patch` last to iDream `ce54699322b49cb532c6ab3801e3179d02cc35b4` after those six patches. The touchscreen, helper and tests are adapted from the Henge Combined native touch implementation, with a direct USB path shared with the build 277 experiment. This branch retains the M4 trackpad, pointer drag delay, physical mouse cursor handoff and performance settings.

**Before installing, fully shut down macOS in the old build and back up the VM folder.** The fifth port changes the saved USB controller layout. Never resume a suspended M4 session from the four-port build or a previous digitiser revision in this one. Use a separate test VM when possible. The app identifier is unchanged.

1. Start a trusted macOS 27.2 or newer guest. Open Terminal inside it.
2. In **Session Details → Touch input**, turn on **Native Touch** and **Touch Display (experimental)**. Leave **Try integrated digitiser** enabled for the first test.
3. Under **Clipboard & Folder Sharing**, choose the setup or update command, even if an older helper shows Active. Review the command in Terminal, then press Return. The iDream helper also provides the existing shared folder, clipboard sync and guest location integration. Only install it in a guest you trust.
4. Choose **Test direct touch in macOS**. The sheet closes. Once the guest test window appears, tap its centre with a finger within 30 seconds. A trackpad click should leave the prompt unchanged. Check Session Details for the result. The toolbar only shows the negotiated input mode. Use the tests below to check macOS behaviour. For older guests or a failed connection, use the existing Direct Touch Pointer or trackpad.
5. To roll back, switch off Native Touch, fully shut down macOS and return to the earlier build. Reinstall its original helper before use.

## What a touchscreen Mac does differently

Apple documents [direct gestures](https://support.apple.com/guide/macbook-pro-proled-xdr/use-touch-gestures-wv2xzgrweunx/mac) and [Touch Display settings](https://support.apple.com/guide/mac-help/change-touch-display-settings-mchlp1226tds/mac) for the PROLED XDR MacBook Pro. The regular keyboard and trackpad stay available. A one-finger stroke can scroll a document, move a title bar or resize a window, depending on where it starts. The guest needs the positions and lifetimes of the individual fingers to make that decision.

[AppKit gesture recognizers](https://developer.apple.com/documentation/appkit/adopting-gesture-recognizers-in-your-app) receive direct contacts. AppKit can generate mouse events for older controls. [Hands-on comparison](https://www.macworld.com/article/3276314) shows wider menu spacing and larger window controls in response to touch. A cursor click alone cannot demonstrate that macOS took the direct-input path.

## How the experiment works

The helper connects the emulated digitizer on USB port 5 and associates it with the main display. It must acknowledge the mapping and report readiness. The host can then submit a 32-byte report directly to the virtual controller. In this mode the guest helper receives empty contact lists and keeps its setup and health checks. The host rejects competing report writers. The original relay remains selectable by turning off Touch Display while leaving Native Touch on.

The new path keeps the actual positions from first contact, including short pinches. It preserves the first and latest positions when the guest falls behind, tracks up to five contacts, and separates lift reports from removal. The 8 ms pacing floor and 60 ms retirement interval are implementation choices. They do not measure latency or establish a refresh rate. The controller accepts only one outstanding direct report at a time. Lost input or a stalled reader triggers fallback. The physical keyboard and mouse keep their own routes. When a lower pad is visible it operates as a trackpad.

## What determines native touch

The HID device, the event service, AppKit and System Settings answer different questions. Apple has not publicly specified a complete XDR panel matching algorithm. This implementation tests observable conditions. No physical XDR registry dump was available for this change.

| Layer | Evidence and implementation |
| --- | --- |
| Device | The USB application collection advertises Digitizers / Touch Screen (0x0D / 0x04). The physical X and Y ranges in millimetres now come from the same configuration as the virtual display. Each of five finger slots has a seven-bit contact ID and a separate Untouch bit. Both interrupt input and GET_REPORT carry the lift bit. |
| Grouping | Apple's published [IOHIDEventDriver](https://github.com/apple-oss-distributions/IOHIDFamily/blob/777ccd9698845aadf711e32d843c8c9b777431d9/IOHIDFamily/IOHIDEventDriver.cpp#L1976) enables grouped dispatch when parsing Untouch. It also [checks a provider property and publishes collectionDispatch](https://github.com/apple-oss-distributions/IOHIDFamily/blob/777ccd9698845aadf711e32d843c8c9b777431d9/IOHIDFamily/IOHIDEventDriver.cpp#L1123). This is historical source, so the helper records what the running guest actually publishes. |
| Panel identity | [IOHIDEventService](https://github.com/apple-oss-distributions/IOHIDFamily/blob/777ccd9698845aadf711e32d843c8c9b777431d9/IOHIDFamily/IOHIDEventService.cpp#L782) can derive DisplayIntegrated from the touchscreen usage. A [third-party tablet driver on macOS 27.3](https://github.com/yzddmr6/onepluspad-2pro-macos/issues/453) reports using DisplayIntegrated, Built-In, DigitizerCollectionDispatch and displayUUID together. The optional profile requests those properties on the new Henge device while its report-rate query is held. It retains the USB transport and existing Henge identity. |
| Display association | [Driver observations](https://unixnu.com/devices/sheng-dlc16) tie WindowServer pairing to the framebuffer UUID. The helper uses the main Core Graphics display UUID. It checks for the new Henge provider in the service ancestry, the touchscreen usage and a service-local displayUUID. It attempts to supply a missing UUID and leaves a conflicting association alone. The virtual framebuffer may still report an external display or expose a different UUID. |
| Actual input | [AppKit direct gesture recognition](https://developer.apple.com/documentation/appkit/nsclickgesturerecognizer/buttonmask) tests delivery to the window. The test sets buttonMask to zero and allows direct touches only. Disconnect Sidecar and other touch sources for attribution. Screen capability flags alone are inconclusive. |
| Native UI | A [standard HID touchscreen report](https://community.folivora.ai/t/support-standard-hid-touch-screens-in-touch-display-triggers/48449) describes Touch Display settings on macOS 27.3. It is a single user report. Verify the settings pane, menu spacing and title-bar controls independently. Nothing here draws replacement controls or alters macOS preferences. |

The integrated attempt requires a matching service-local UUID and both Built-In and DisplayIntegrated on that service. If it fails, the helper disconnects and retries once with a fresh standard USB attachment. That path allows a parent-only UUID for compatibility and labels it explicitly. A missing flag may mean the guest does not expose it. If the integrated attempt attaches but taps fail, switch off **Try integrated digitiser** and run the same test. The helper cannot infer desktop acceptance from registry properties. Check **System Settings → Accessibility → Touch → Ignore Touch Gestures** if the guest exposes it.

### Compare a reference Mac and the VM

Run the following with the new companion on each Mac. On a reference machine, the app bundle can be run directly from its extracted location with the same argument. No helper installation or pairing is required for inspection. In the guest, leave the session running while inspecting because opening Details detaches the device.

```sh
"$HOME/Library/Application Support/Henge/Henge Touch Agent.app/Contents/MacOS/henge-touch-agent" --inspect
```

This read-only command prints the OS version, main panel size and built-in state, touchscreen classes, transport, grouped dispatch and whether visible UUIDs match the main display. It omits serial numbers and raw UUIDs. Missing entries can also reflect registry visibility. Compare the same macOS build and use the target display as the main screen. The guest log at `~/Library/Application Support/Henge/helper.log` gives the attempted profile, write results and display ID. Review that log before sharing it.

| Helper evidence bit | Meaning |
| --- | --- |
| 1 | Current touchscreen service belongs to the mapped device |
| 2 / 4 / 8 | Built-In / DisplayIntegrated / grouped dispatch observed on the service |
| 16 | The event service has the matching UUID locally |
| 32 / 64 / 128 | Direct tap received / test waiting / test ended without confirmation |

## On-device comparison

Use the same guest and display size for the original pointer mode, Native Touch with relay, and Touch Display. Keep host controls visible for the four-finger tests. A four-finger tap is reserved to reveal hidden controls. iPadOS can also intercept gestures at the screen edge.

| Test | Evidence to look for |
| --- | --- |
| Open System Settings while the touchscreen is connected | Touch Display appears in the sidebar and gesture choices work |
| Tap a Finder window control, then use the trackpad | Larger touch controls followed by the usual pointer presentation |
| Open a menu by touch, then by mouse | Increased item spacing for the finger |
| Scroll Safari and drag a title bar with one finger | Scroll without selecting text, then move the window without scrolling |
| Hold a file, drag it, then try a stationary hold | Drag and drop, then a shortcut menu |
| Pinch and rotate a photo starting with fingers far apart | Stable centre and direction from the first movement |
| Three fingers up, down and sideways | Mission Control, App Exposé and Spaces, subject to gesture settings |
| Four fingers pinch or spread | Apps or desktop, if the host passes through the gesture |
| Lift one of two contacts, rotate the device, then pause or disconnect | No stuck finger, accidental click or persistent loss of pointer input |

The Linux tests exercise USB transfers with simulated RAM, interrupt and wake functions. The Apple Silicon job builds the guest helper and exercises the controller with the full engine. These tests cover transport and report ordering. They cannot prove that WindowServer trusts the USB device as an integrated display, that an app receives direct events, or that Apple exposes the Touch Display pane. No claim is made for Dynamic Island hardware, OLED, XDR luminance, Pencil identity, or Apple-equivalent latency.
