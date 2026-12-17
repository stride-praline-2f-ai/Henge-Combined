# Henge Combined · Build 231

**Build 231** fixes GPU task deletion, removes a legacy display disconnect event and makes power and installer choices easier to check. It keeps the iDream 0.0.3 build 212 engine, Desktop Retina without MetalFX, encrypted Remote, pause, Save & Close and automatic reopen. Your existing Macs keep their CPU, memory and display settings.

**New installs** still recommend macOS 27.2. The optional 27.3 catalog entry is untested and requires explicit selection. Check Installers Again retries an unreadable image without overwriting it. Preflight checks the product, build, archive and payload entries. Apple signing, guest boot and native Apple Account support remain unverified.

[Six changes, sources and test scope](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/release/BUILD-231.md)

**Before updating**, resume any previous save in its original build, shut down macOS and back up the virtual disks and auxiliary storage. Snapshots are build-specific. The ad-hoc IPA needs personal re-signing with the app, JIT helper and embedded framework. The bundle ID is com.henge.app. Installing can replace the previous version. Supply your own licensed guest software. No Apple firmware, installation image or personal signing credential is included.

## Power and memory

In **Settings → Performance & Engine Tuning**, check **Next Mac start**. Automatic follows iOS Low Power Mode when the virtual Mac starts. Battery requests 30 Hz, turns off priority boost and idle spin and lets CPUs sleep during long waits. Standard uses your saved preferences. If a tuning file is present, **Use henge-env.txt overrides** lets you switch it off without deleting it. File entries take priority while enabled.

**Session Details** shows the startup power choice, requested refresh, CPU settings, RAM allocation, heat state and JIT reservation. The preview changes with Low Power Mode. Running CPU settings stay in place until the next Mac start. Battery and temperature need physical measurement.

Keep your working 4 vCPUs and 8 or 12 GB on the M4. The standalone default JIT cache remains 1536 MB on the reported iPad. Additional manual options are 768, 1280 and 1792 MB. The maximum address reservation grows by 256 MiB. Larger caches cost memory and require restarting iDream. This release also fixes staggered two-finger right clicks and reuses verified complete restore downloads after interruption.

## WebKit texture refresh

Safari briefly displayed content before the page went blank on build 227. The iPad recorded no paired copies or surface blits. Build 228 addresses two other ways the renderer could lose an update. It rechecks which surface a reused texture record points to and refreshes changed page data when a shader binds a texture omitted from the submission’s resource list.

On Apple Silicon, a controlled test made all 123,904 pixels of a tile transparent on 227. The same case passed on 228. The original iDream renderer also failed that synthetic case, despite working on the reported Mac. **Guest Safari on the M4 iPad is still unconfirmed.**

After a cold boot, open the same page, scroll, switch tabs and return. If it goes blank, pause once. The two useful lines in **Settings → Share henge.log** contain `WebKit refresh` and `WebKit XR totals`. Share just those lines from the current run. They contain counts without page contents or device identifiers.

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

[Setup](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/README.md) · [Controls and privacy](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/release/REMOTE.md) · [Development record](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/DEVELOPMENT_STATUS.md) · [Build](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50042248676)

The source archive contains app source, dependencies, checks, logs and licenses. Desktop sizing adapted from [henge-](https://github.com/stride-praline-2f-ai/henge-/blob/380d80766f4f86841656609ce09a28c0f0b7a024/henge-build/audit-repairs.patch#L19246-L19265). Graphics work adapted from Oliver Ames ([#187](https://github.com/Leviidev/Henge/pull/187)) and Luo Hanjun ([#207](https://github.com/Leviidev/Henge/pull/207)). Credit to JacobSalih, Leviidev and the Henge, iDream, Husk, StikJIT and StosSign contributors. Distributed under GPLv3 with individual third-party terms retained. No warranty.
