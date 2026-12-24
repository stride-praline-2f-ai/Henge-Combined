# Touch Display for Henge Combined 277

This experimental branch builds on 276. The 276 release download does not contain this change. The reconstructed engine tree is `5d5e225eecfc0f2bbe526880d5dcd7944c835245`. The previous tree is still reproducible with `ci/idream-apply.sh 276`.

Enable **Shared folder and guest helper** in Guest access for a trusted guest and install Henge Helper in macOS 27.2 or newer. Open **Session Details → Touch input**, turn on **Native Touch** and **Touch Display (experimental)**, then close Details. Select **Laptop** for a separate trackpad. Use the toolbar input menu to switch back to Trackpad or Direct Pointer.

The existing iDream session workflow builds the current patch series when dispatched for this branch. Run `make build/test_usb_touchscreen && build/test_usb_touchscreen` in the reconstructed source on the Mac runner. No public release metadata has changed.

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
