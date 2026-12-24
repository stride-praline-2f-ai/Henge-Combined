> [Experimental Touch Display setup, testing and rollback](TOUCH-DISPLAY.md) · This branch contains source changes. Earlier IPA downloads do not include them.

# Henge Combined Ultimate

**[Download Build 276 · Henge-Combined-Ultimate.ipa](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/idream-0.0.3-session-276/Henge-Combined-Ultimate.ipa)** · [Prerelease, source and checksums](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-276) · [Test results](DEVELOPMENT_STATUS.md)

[Automatic diagnostics](release/DIAGNOSTICS.md) · [Upgrade guide and limits](release/IDREAM.md) · [Earlier changes in 231](release/BUILD-231.md) · [Original 28-item audit](review/combined230/remaining.md)

This community build starts from **iDream v0.0.3 build 212**. Build 276 reduces work in translated 64-bit memory operations and can share a page check across consecutive reads or consecutive writes. It includes Balanced setup, live Low Power Mode response, a laptop layout, monitor pixel sizing and opt-in Intel CPU features. It retains optional native touch and Pencil input, guest-confirmed window sizing, pressure controls, a segmented translation cache, optional per-Mac plans, storage recovery and WebDAV locks. Desktop Retina, manual pause, Save & Close, automatic reopen and optional **Henge Remote** are preserved.

[Upstream comparison and integration decisions](review/combined230/README.md) · 17 December 2026

[Preview the startup screen](review/launch-1280x832.png) · SwiftUI render at 1280 × 832 from the ARM64 test job.

Build 276 fixes stale instruction replay and reused branch targets in the optional plan cache. The earlier builds could produce an incorrect guest result with plans enabled. Plans stay off by default. The memory translation changes apply automatically. See the audit for workload-specific gains and costs.

## New controls

Use **Balanced** at install time or from a stopped Mac’s Memory settings. Keep a working manual configuration in place. **Automatic** under Performance follows Low Power Mode. **Auto-adapt RAM & display** is a separate full-RAM policy. In Session Details, choose **Laptop** to keep a trackpad beneath the Mac. See the [upgrade guide](release/IDREAM.md) for external monitor pixels, battery reserve saving and experimental CPU compatibility.

[Audit of all 28 changes](review/performance/276/ALL-28.md) · [Translation correctness](review/performance/276/FINDINGS.md) · [Warmed ARM64 comparison and limitations](review/performance/276/README.md) · [Earlier ARM64 measurements against 266 and 267](review/performance/272/README.md)

## Testing on a device

Run a fresh Mac as usual. No markers or manual logging are needed. The bounded report records the features actually used, guest responses, engine warnings, timing and resource pressure. To share it privately, open **Settings → Diagnostic Logs → Share performance and graphics report**. The app does not send it automatically.

## Safari page rendering

**Safari worked on the M4 iPad with 4 virtual CPUs and either 12 GB or about 8 GB of guest RAM.** The user reported both results on build 227 with Auto-adapt off. The exact allocations were 12,288 MB and 8,248 MB. Keep the working settings. Auto-adapt can restore the full physical RAM allocation.

The same Mac showed blank pages at 2 virtual CPUs and 15,416 MB on build 227. The separate effects of CPU count and memory remain unknown. Build 228 addresses two other ways the renderer could lose an update. It rechecks which surface a reused texture record points to and refreshes changed page data when a shader binds a texture omitted from the submission’s resource list.

On Apple Silicon, a controlled test made all 123,904 pixels of a tile transparent on 227. The same case passed on 228. The original iDream renderer also failed that synthetic case, despite working on the reported Mac. **Guest Safari on build 228 is still unconfirmed on the M4 iPad.**

**Check the installed build** in iDream Settings, under **External SSD & Hardware → Version** just above Diagnostic Logs. Build 276 shows `0.0.3 (Build 276)`. The IPA filename is the same across releases. This update retains the WebKit and GPU deletion fixes.

**Start with a fresh Mac in its own folder.** No migration is required. If replacing an installed app, first resume any saved session in its original build, shut down macOS normally and back up the virtual disk and auxiliary storage. Use the new download and the same signing identity and bundle ID. Keep the installed app and its data in place.

## Apple Account and memory settings

For native iCloud sync, Apple Account sign-in takes place in **System Settings inside the virtual Mac**. Apple [documents iCloud support for eligible Mac-hosted VMs](https://developer.apple.com/documentation/virtualization/using-icloud-with-macos-virtual-machines). That support does not extend to this iPad-hosted emulator. If you see `iCloud_unsupported_device`, keep the virtual Mac identity and account data intact. There is no verified fix for that error here. [iCloud.com](https://www.icloud.com/) provides browser access to supported services without enabling native sync.

In iDream on iPad, **Settings → Memory Quota → Increased Memory Entitlement** shows the app's memory permission. The separate **Sign In & Unlock Max Memory** form manages that permission only.

## Power and memory

In **Settings → Performance & Engine Tuning**, check **Next Mac start**. Automatic follows iOS Low Power Mode at startup and during use. Battery requests 30 Hz, turns off priority boost and idle spin and lets CPUs sleep during long waits. Standard uses your saved preferences. If a tuning file is present, **Use henge-env.txt overrides** lets you switch it off without deleting it. File entries take priority while enabled.

**Session Details** shows the startup power choice, requested refresh, CPU settings, RAM allocation, heat state and JIT reservation. The preview changes with Low Power Mode. Automatic can also adjust local pacing and CPU priority while running. Guest refresh and CPU count stay fixed. Automatic adapts CPU waits to heat, charge and Low Power Mode when enabled. Battery and temperature need physical measurement.

Keep your working 4 vCPUs and 8 or 12 GB on the M4. The standalone default JIT cache remains 1536 MB on the reported iPad. Additional manual options are 768, 1280 and 1792 MB. The maximum address reservation grows by 256 MiB. Larger caches cost memory and require restarting iDream. This release also fixes staggered two-finger right clicks and reuses verified complete restore downloads after interruption.

See the [build guide](release/IDREAM.md) for optional timer parking, pressure relief, translation plans and live Standard display sizing. Change memory relief only after shutting down the guest.

## Battery profile for existing installs

For builds 227 and 228, first shut down macOS normally. Save [henge-env.txt](https://raw.githubusercontent.com/stride-praline-2f-ai/Henge-Combined/main/release/battery/henge-env.txt) in **Files → On My iPad → iDream**, beside the logs. If the file already exists, keep a backup elsewhere and merge the three settings without duplicating keys. Start the Mac from shutdown. No IPA update is needed.

The file applies to every Mac in this installation and overrides the corresponding settings until removed. It requests a 30 Hz guest display, disables the optional idle spin, and allows a vCPU to sleep during long waits for another vCPU even at nominal temperature. Expect less fluid motion and possibly higher wake latency. It leaves the Mac's RAM, core count, resolution, storage and JIT settings alone. To revert, shut down macOS, remove the file or restore the original and boot again. No battery-life improvement has been measured on device yet.

## Desktop Retina

In **My Macs**, tap the Mac's preview or name. Under **Display → Display Mode**, select **Desktop Retina**. Start macOS from a full shutdown. In a running Mac, open **Details** to check the guest resolution. A saved Mac keeps the display it started with until you shut down macOS and start again.

The 13-inch M4 iPad gets a 2560 × 1920 display targeting a 1280 × 960 workspace at 2×. Stage Manager windows keep the panel's proportions. Desktop Retina is the default for newly installed M4 iPad Macs. Existing Macs keep their settings. **Native Retina** uses the iPad's panel resolution. **Presets & Custom** restores manual sizes, or **Fit to Device** appears when portable auto-adapt is enabled.

A Mac running on a phone uses the current viewport at startup. If the phone is a Remote client, it mirrors the iPad's desktop. For full source detail, set **Settings → Henge Remote → Maximum long edge** on the host to **2560 px** before connecting. The 1920 px default uses less bandwidth.

## Control your iPad Mac from your phone

**Before updating**, resume an old save in its original build, shut down macOS normally and back up its disk and auxiliary storage. Install the same new IPA on both devices. Only the iPad needs the Mac and JIT. Create a fresh save in the new version.

1. **On iPad** open **Settings → Henge Remote → Host**. Choose **Create Pairing Key**. Turn on **Reopen Saved Mac on Activation** and **Save & Close After Disconnect** for unattended use. The black screen and guest audio are separate options. Leave the network field empty on both devices for Wi-Fi.
2. **On the phone** choose **Settings → Henge Remote → Client**, enter the 32-character key, tap **Save Pairing Key** and turn on **Connect on Activation**. Anyone with that key can view and control any Mac run on this host. Keep it private. **Replace Key** on the iPad revokes it.
3. **Test locally first.** Run the Mac on the iPad and tap **Remote** on the phone. Allow Local Network access. Use the same Wi-Fi network without client isolation. Tap to click, hold to drag, use two fingers to scroll or right-click. Tap the laptop icon for a trackpad below the picture. The keyboard button shows the software keyboard. Physical keyboard keys use HID codes.
4. **Use your Focus automation.** Keep Share Across Devices enabled. On iPad, set the personal automation for turning on your chosen Focus to run immediately and open iDream. On the phone, use **Set Focus → On** followed by **Open App → iDream**. Start with the Focus off and switch it off before the next wake. The app does not change Focus. The iPad must have power, network, working JIT and permission to open the app. iPadOS controls whether an unlock is required.
5. **Disconnect** with ×. With automatic saving enabled, the iPad allows 60 seconds to reconnect. A Mac reopened automatically also has a 150-second first-connection timeout. Tap **Keep Open** to cancel a countdown. After a successful save, iPadOS can use its normal Auto-Lock timer. Set a finite Auto-Lock interval. Keep the host app active through the save. A failure may require attention on the iPad.

Local mode is the default. The host stays in the foreground during streaming. Double-tap a blacked-out iPad to reveal it. **Stop** ends hosting for this VM run until manually restarted in Details. Blackout provides no physical access protection. A switched-off iPad cannot receive Focus. This design needs no idle streaming server after Save & Close.

For privacy, network limits, thermal policy and troubleshooting, see the [Remote notes](release/REMOTE.md).

## Pause and reopen a Mac

1. In the running Mac, tap **ⓘ Details**. Choose **Pause Mac** for a break, then **Resume Mac** to continue. Pause alone holds the Mac in RAM.
2. Choose **Save & Close** and wait for My Macs before leaving the app. Allow room for a compressed memory snapshot plus temporary files. Tap **Resume** to reopen it manually.
3. To reopen the last save on the next app launch, turn on **Settings → Instant Resume → Resume Last Saved Mac on Launch**. This is optional. **Auto-Save State on Background** is separate and experimental. Manual saving and launch resume work with background saves off.
4. The loading screen shows a centered white Apple logo and a thin bar near the bottom. The bar advances at startup milestones. While waiting for JIT, tap the screen to reveal **My Macs**, then tap it to cancel. After about ten seconds without JIT the list opens automatically. Enable JIT, then tap **Resume**. Returning from another app does not launch a second Mac.
5. A successful restore consumes its save. Save again before quitting. A changed build, disk, host or VM settings can prevent restore. Keep the original files, reconnect external storage and restore the original settings before retrying. Discarding a snapshot loses its unsaved guest state.

## Install and start

1. Resume saved Macs in the original build, shut down the guest and back up the full Mac folder. The bundle ID is `com.henge.app`. Re-signing with the same ID can replace an earlier installation. Saved sessions are build-specific. Keep the disk and auxiliary storage together.
2. Check `Henge-Combined-Ultimate.ipa` with `shasum -a 256 Henge-Combined-Ultimate.ipa` against the release checksum. The IPA is ad-hoc signed. Use a sideloading method that supports the target OS, a valid personal provisioning identity and compatible signing of the app, its JIT helper extension and embedded framework. Enable Developer Mode if the installation requires it. Preserve the debugger attachment entitlement. Increased memory and extended address space are subject to provisioning. Unsupported private signing privileges cannot be assumed.
3. Choose the JIT method supported by that installation. Built-in StikJIT requires pairing and its helper. External StikDebug needs Henge's script. Follow the in-app connection instructions. LiveContainer has different limits and cannot use the embedded helper in the same way. Keep pairing records private.
4. Obtain the required guest software separately, subject to its license. No Apple boot firmware or macOS installer ships in the IPA. The small sample disk image contains loader test programs. Start with a new test Mac. The app can download a restore image to a selected folder in Files. Keep that drive connected throughout the install. Use local storage for the first test.
5. For file sharing, enable the folder in Settings → Guest access before starting the Mac, then use the guest setup action in session details. To try **Native Touch (macOS 27.2+)**, install Henge Helper in the guest and enable the switch. The trackpad remains available until the helper connects. Clipboard sync in each direction is optional. A guest is a trust boundary. Only share files and sensors with guests and programs you trust.

## Rebuild and verify

Run **iDream manual sessions** on GitHub with the [pinned workflow](.github/workflows/idream-session.yml). It requires an ARM64 macOS runner and iPhoneOS SDK 27.2 or newer. The older Combined workflow uses a different source base. To reconstruct this version from the repository root, use a clean checkout and run

```sh
git clone https://github.com/JacobSalih/iDream.git Henge
git -C Henge switch --detach 6c70d830263d7501013c809c4f2661c66c26ddab
(cd Henge && bash ../ci/idream-apply.sh)
git -C Henge rev-parse 'HEAD^{tree}'
cat ci/idream-tree
```

The hashes must match. The [build record](DEVELOPMENT_STATUS.md) documents the tests, limitations and provenance. The release tag identifies the integration commit. The IPA stamp identifies the reconstructed iDream revision. The companion archive includes the complete app source under `build/reports/henge-source.tar.gz`, integration and Husk archives, dependencies, logs and test results. The workflow stamps the app and extension version at build time.

## Credits and distribution

This is an independent modification of [JacobSalih’s iDream](https://github.com/JacobSalih/iDream), based on Henge by Leviidev and contributors. Thanks to Oliver Ames and Luo Hanjun for upstream GPU memory fixes and to the Henge and iDream communities for the original implementation and upstream work. The [historical review](review/README.md) covers BlkDev9, stride-praline-2f-ai and earlier Combined work. This app is distributed under [GPL version 3](release/COPYING-GPL-3.0.txt), with iDream’s GPL-3.0-or-later notices and upstream files retained. The [original Henge license](LICENSE) also remains in the repository. No warranty is provided. Keep the notices, license and corresponding source available when redistributing. Individual dependencies retain their own terms, including StosSign and its Swift packages. Husk supplies the unmodified [StikJIT 1.9.0](https://github.com/StikDebug/StikJIT/tree/1.9.0) framework under MPL-2.0 (source tag `32287268fa5824f9edce4cb359f5833ce0cf7b00` is included in the release archive), pairing code, and scripts for the GLib, libintl, PCRE2 and libslirp builds.
