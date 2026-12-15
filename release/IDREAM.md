# WebKit colour and opacity copies · iDream 0.0.3 · Build 227

This community build targets blank Safari pages on the iDream 0.0.3 base. It preserves Desktop Retina without MetalFX, Henge Remote, manual sessions, launch resume and the startup screen.

**Before updating**, resume any previous save in its original build, shut down macOS and back up the virtual disks and auxiliary storage. Snapshots are build-specific. The ad-hoc IPA needs personal re-signing with the app, JIT helper and embedded framework. The bundle ID is com.henge.app. Installing can replace the previous version. Supply your own licensed guest software. No Apple firmware, installation image or personal signing credential is included.

## WebKit colour and opacity copies

The iPad still showed blank Safari tabs on build 226. The last graphics sample recorded zero early handoffs. A direct comparison with official iDream then found three cases in which Combined lost the opacity of an entire tile. The new renderer tracks which surfaces a draw or copy actually changes, even when the guest only requests synchronization. It also copies the colour and opacity of compatible paired XR textures separately, respecting each plane’s row spacing.

All 12 Metal cases passed on a hosted Apple Silicon Mac. A separate shader test checked all 123,904 opacity samples after copying a rectangle to a different position and reopening the tile in another guest task. The guest log cannot identify the exact command that blanked the page. Physical Safari on build 227 remains unverified.

**On your iPad**, start macOS from a full shutdown. Try the same page, scroll and switch tabs. If the page stays blank, paste `data:text/html,%3Ctitle%3EOK%3C/title%3E%3Ch1%3ETEST%3C/h1%3E` into a new Safari tab and press Return. This page needs no network. Check whether the tab title becomes **OK** and whether **TEST** is visible. Pause the Mac to record a final graphics sample. The useful lines in **Settings → Share henge.log** start with `WebKit XR totals`. Redact identifiers before sharing.

## Desktop Retina

In **My Macs**, tap the Mac's preview or name. Under **Display → Display Mode**, select **Desktop Retina**. Start macOS from a full shutdown. In a running Mac, open **Details** to check the guest resolution. A saved Mac keeps the display it started with until you shut down macOS and start again.

The 13-inch M4 iPad gets a 2560 × 1920 display targeting a 1280 × 960 workspace at 2×. Stage Manager windows keep the panel's proportions. Desktop Retina is the default for newly installed M4 iPad Macs. Existing Macs keep their settings. **Native Retina** uses the iPad's panel resolution. **Presets & Custom** restores manual sizes, or **Fit to Device** appears when portable auto-adapt is enabled.

A Mac running on a phone uses the current viewport at startup. If the phone is a Remote client, it mirrors the iPad's desktop. For full source detail, set **Settings → Henge Remote → Maximum long edge** on the host to **2560 px** before connecting. The 1920 px default uses less bandwidth.

## Optional Henge Remote

1. Install the same IPA on both devices. On iPad, open Settings → Henge Remote → Host. Create a private pairing key. Enable Reopen Saved Mac on Activation and Save & Close After Disconnect. Enable the black screen or guest audio if desired. Only the host needs JIT.
2. On the phone, select Client, enter the key and enable Connect on Activation. Allow Local Network access. Use the same Wi-Fi with the network fields blank. Tap Remote while the Mac is running to test pairing.
3. Save a fresh Mac with Details → Save & Close. Keep your existing iPad automation that opens iDream when your shared Focus turns on. On the phone, turn that Focus on and open iDream. Switch Focus off before triggering again.
4. Disconnect with ×. With automatic saving enabled, the host allows 60 seconds for reconnection or 150 seconds after automatic reopen without a viewer. The iPad must stay active during streaming and saving. Normal Auto-Lock can resume after saving. A powered-off iPad cannot wake this way.

Remote is experimental. The ARM64 checks cover authentication, encrypted loopback, input bounds, audio, HEVC packet handling and decoding, launch decisions and VM state transitions. Physical-device wake, JIT, end-to-end streaming, colour, Safari, battery and thermals on this build remain unverified. The optional private VPN mode needs a pre-existing network.

[Setup](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/README.md) · [Controls and privacy](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/release/REMOTE.md) · [Development record](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/DEVELOPMENT_STATUS.md) · [Build](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49433761081)

The source archive contains app source, dependencies, checks, logs and licenses. Desktop sizing adapted from [henge-](https://github.com/stride-praline-2f-ai/henge-/blob/380d80766f4f86841656609ce09a28c0f0b7a024/henge-build/audit-repairs.patch#L19246-L19265). Graphics work adapted from Oliver Ames ([#187](https://github.com/Leviidev/Henge/pull/187)) and Luo Hanjun ([#207](https://github.com/Leviidev/Henge/pull/207)). Credit to JacobSalih, Leviidev and the Henge, iDream, Husk, StikJIT and StosSign contributors. Distributed under GPLv3 with individual third-party terms retained. No warranty.

IPA SHA-256 is `cedcac18c5f3cbba64db44f989db98334c30d2eaa72e3ed0296aa7e56b313e35`.
