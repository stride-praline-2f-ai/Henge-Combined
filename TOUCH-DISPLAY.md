# Touch Display for iDream Efficiency M4

This experiment extends Efficiency M4 at `521c420`. Its six original patches stay intact. Apply `touch-display.patch` last to iDream `ce54699322b49cb532c6ab3801e3179d02cc35b4` after those six patches. The touchscreen, helper and tests are adapted from the Henge Combined native touch implementation, with a direct USB path shared with the build 277 experiment. This branch retains the M4 trackpad, pointer drag delay, physical mouse cursor handoff and performance settings.

**Before installing, fully shut down macOS in the old build and back up the VM folder.** The fifth port changes the saved USB controller layout. Never resume a suspended M4 session from the four-port build in this one. Use a separate test VM when possible. The app identifier is unchanged.

1. Start a trusted macOS 27.2 or newer guest. Open Terminal inside it.
2. In **Session Details → Touch input**, turn on **Native Touch** and **Touch Display (experimental)**.
3. Under **Clipboard & Folder Sharing**, choose the setup or update command, even if an older helper shows Active. Review the command in Terminal, then press Return. The iDream helper also provides the existing shared folder, clipboard sync and guest location integration. Only install it in a guest you trust.
4. Close Details. The toolbar shows the negotiated input mode. A connection only verifies device setup. Use the tests below to check macOS behaviour. For older guests or a failed connection, use the existing Direct Touch Pointer or trackpad.
5. To roll back, switch off Native Touch, fully shut down macOS and return to the earlier build. Reinstall its original helper before use.

## What a touchscreen Mac does differently

Apple documents [direct gestures](https://support.apple.com/guide/macbook-pro-proled-xdr/use-touch-gestures-wv2xzgrweunx/mac) and [Touch Display settings](https://support.apple.com/guide/mac-help/change-touch-display-settings-mchlp1226tds/mac) for the PROLED XDR MacBook Pro. The regular keyboard and trackpad stay available. A one-finger stroke can scroll a document, move a title bar or resize a window, depending on where it starts. The guest needs the positions and lifetimes of the individual fingers to make that decision.

[AppKit gesture recognizers](https://developer.apple.com/documentation/appkit/adopting-gesture-recognizers-in-your-app) receive direct contacts. AppKit can generate mouse events for older controls. [Hands-on comparison](https://www.macworld.com/article/3276314) shows wider menu spacing and larger window controls in response to touch. A cursor click alone cannot demonstrate that macOS took the direct-input path.

## How the experiment works

The helper connects the emulated digitizer on USB port 5 and associates it with the main display. It must acknowledge the mapping and report readiness. The host can then submit a 32-byte report directly to the virtual controller. In this mode the guest helper receives empty contact lists and keeps its setup and health checks. The host rejects competing report writers. The original relay remains selectable by turning off Touch Display while leaving Native Touch on.

The new path keeps the actual positions from first contact, including short pinches. It preserves the first and latest positions when the guest falls behind, tracks up to five contacts, and separates lift reports from removal. The 8 ms pacing floor and 60 ms retirement interval are implementation choices. They do not measure latency or establish a refresh rate. The controller accepts only one outstanding direct report at a time. Lost input or a stalled reader triggers fallback. The physical keyboard and mouse keep their own routes. When a lower pad is visible it operates as a trackpad.

## On-device comparison

Use the same guest and display size for the original pointer mode, Native Touch with relay, and Touch Display. Keep host controls visible for the four-finger tests. A four-finger tap is reserved to reveal hidden controls. iPadOS can also intercept gestures at the screen edge.

| Test | Evidence to look for |
| --- | --- |
| Tap a Finder window control, then use the trackpad | Larger touch controls followed by the usual pointer presentation |
| Open a menu by touch, then by mouse | Increased item spacing for the finger |
| Scroll Safari and drag a title bar with one finger | Scroll without selecting text, then move the window without scrolling |
| Hold a file, drag it, then try a stationary hold | Drag and drop, then a shortcut menu |
| Pinch and rotate a photo starting with fingers far apart | Stable centre and direction from the first movement |
| Three fingers up, down and sideways | Mission Control, App Exposé and Spaces, subject to gesture settings |
| Four fingers pinch or spread | Apps or desktop, if the host passes through the gesture |
| Lift one of two contacts, rotate the device, then pause or disconnect | No stuck finger, accidental click or persistent loss of pointer input |

The USB tests exercise transport and report ordering. They cannot prove that WindowServer trusts the USB device as an integrated display, that an app receives direct events, or that Apple exposes the Touch Display pane. No claim is made for Dynamic Island hardware, OLED, XDR luminance, Pencil identity, or Apple-equivalent latency.
