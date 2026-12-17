# Henge Combined · Build 263

This community prerelease is for a **fresh Mac**. No data migration is required. Use a new Mac folder and your own licensed guest software. Apple firmware, installers and signing credentials are excluded.

## Start safely

1. Check the IPA against SHA256SUMS.txt before signing. The download is ad-hoc signed. Use compatible personal provisioning to sign the StikJIT framework, JIT helper extension and app together. Preserve the extension relationship and debugger attachment. Follow the in-app JIT instructions on the host.
2. The bundle ID is `com.henge.app`. Signing with the same identity and ID may replace an installed app. Keep the original installation and files safe. If replacing it, first resume any saves in their original version, shut down macOS normally and back up the whole Mac folder. Do not load an older save in 263. Never uninstall an app that holds the only copy of your data.
3. Create a new Mac. For the 16 GB M4 iPad, the previous working choices were four vCPUs and 8,248 or 12,288 MiB with Auto-adapt off. The phone needs its own memory budget. Leave a working Mac's settings alone.
4. Start with the optional features off. In **Settings → Performance & Engine Tuning**, review **Next Mac start**. Standard uses saved preferences. Battery requests 30 Hz, removes priority boost and idle spin and allows long waits to sleep. Automatic follows Low Power Mode at startup. Enabled file overrides can take priority.

## Changes since 250

* Automatic and Battery can lower CPU priority and limit local presentation to 30 fps under pressure. Remote capture keeps its own pacing. Recovery requires 30 seconds of headroom. Optional controls include **Park idle timer in Battery mode**, **Cache display pipelines** and **Allow guest memory relief**. Relief depends on guest acknowledgement. Change it only after shutdown and keep the same setting for a saved session.
* **Fit Standard display to window** waits for macOS to acknowledge a size before changing input mapping. Desktop Retina and Native stay fixed. Leave this experiment off if your display or guest does not respond.
* For **Native Touch (macOS 27.2+)**, enable **Shared folder and guest helper** under **Settings → Guest access** for a trusted guest. Install Henge Helper in that Mac. The trackpad remains available until the helper connects. The camera uses USB port 4 and touch uses port 5. Up to five contacts include Pencil on supported devices. Camera, microphone, clipboard, location and Remote access have separate controls. Folder sharing now checks WebDAV locks and rejects linked paths.
* Save and restore stream memory runs. A stopped local Mac can back up and reset NVRAM, then exchange it with the previous copy to undo. Recovery is manual. Only a newly verified 26C62 download can retire an app-owned 26B123 in the same local folder with matching ownership records. Imports, backups and external downloads stay in place.
* The translator can evict individual segments. **Translation plans** defaults to Off. The 64 MiB per-Mac option can reuse validated plans on later starts. Optional 128 MiB disk spill adds writes. Plan files are disposable. Keep spill off for the first trial.

[Changes from 231 to 250](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/release/BUILD-250.md) include texture and compute fixes, allocation retries, startup checks and guest access controls. Native Metal, pause, Save & Close, automatic reopen and encrypted Remote remain available. MetalFX is excluded.

## Verification and limits

[Build and session checks](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50081034874) · [Additional native checks](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50113672466) · [Independent audit](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50112340231) · [Device test protocol](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/release/DEVICE-VALIDATION.md) · [Item-by-item status and rollback](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/DEVELOPMENT_STATUS.md)

The ARM64 tests use controlled guests, Metal and hosted WebKit. Physical JIT attachment, 27.2.1 device behaviour, guest Safari and Anki, Focus wake, pairing, display changes, Pencil, external storage, sustained thermals and battery life still need device trials. No Apple Account fix is claimed. Process-switch flushes remain enabled. There are no speculative aliases, general AMX emulation, new Rosetta support or guest OpenGL kernel modifications.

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

[Setup](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/README.md) · [Controls and privacy](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/release/REMOTE.md) · [Development record](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/DEVELOPMENT_STATUS.md) · [Build](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50081034874)

The source archive contains app source, dependencies, checks, logs and licenses. Desktop sizing adapted from [henge-](https://github.com/stride-praline-2f-ai/henge-/blob/380d80766f4f86841656609ce09a28c0f0b7a024/henge-build/audit-repairs.patch#L19246-L19265). Graphics work adapted from Oliver Ames ([#187](https://github.com/Leviidev/Henge/pull/187)) and Luo Hanjun ([#207](https://github.com/Leviidev/Henge/pull/207)). Credit to JacobSalih, Leviidev and the Henge, iDream, Husk, StikJIT and StosSign contributors. Distributed under GPLv3 with individual third-party terms retained. No warranty.

Additional work draws on Hartl’s timer experiment, sundf’s [linear texture](https://github.com/Leviidev/Henge/pull/241) and [compute](https://github.com/Leviidev/Henge/pull/242) changes, plus the BlkDev9 command retry experiment. Source pins, patch history and isolated comparisons are in the companion archive.

Build 263 adapts [BlkDev9's engine](https://github.com/BlkDev9/Henge/commit/9b585f8), iDream's [native input](https://github.com/JacobSalih/iDream/commit/22fc07e) and [follow-up work](https://github.com/JacobSalih/iDream/commit/bb78655), and [display mode work from #135](https://github.com/Leviidev/Henge/pull/135). See the source archive for individual authors, pins and changes.
