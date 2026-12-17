# Henge Combined · Build 250

This community prerelease continues iDream 0.0.3 from Combined 231. It keeps native Metal, Desktop Retina, pause, Save & Close, optional reopen and encrypted Remote. It preserves the existing CPU layout and manual Mac settings. MetalFX is excluded.

**Before installing**, resume every saved Mac in the build that created the save. Shut down macOS normally, wait for disk activity to finish, then back up the complete Mac folder with its disk, auxiliary storage, ROM and configuration together. Keep your original installation. Saves are build-specific. If a save cannot be resumed, stay on the original build.

1. Compare the download with SHA256SUMS.txt before signing. Use the same signing identity and bundle ID as the existing installation. Personally re-sign StikJIT, the JIT helper extension and app together with compatible provisioning. Keep debugger attachment and the required extension relationship. The ad-hoc signatures need replacing. Do not uninstall the old app or change containers.
2. Leave the working M4 Mac at four vCPUs, Auto-adapt off and its current 8,248 or 12,288 MiB. Keep its existing guest OS. Test a disposable copy first. Do not grow the disk or install a new guest for this update.
3. In **Settings → Guest access**, enable only the services you want on the next Mac start. Folder and guest helper access, copying Mac text, device location, Bonjour, microphone and camera start disabled. Remote has its own controls. Share only with a trusted guest.
4. In **Settings → Performance & Engine Tuning**, check **Next Mac start**. Battery requests 30 Hz, removes boost and idle spin and permits sleeping during long waits. Automatic uses Low Power Mode at startup. Standard preserves preferences. Enabled file overrides can take priority. Leave experimental options off for ordinary use.

## Changes since 231

* Linear texture copies respect the final row, alpha and padding. Compute dispatch selects compatible Metal pipelines for blur and shadow workloads. Temporary command allocation failure preserves queue order and retries with a delay.
* A 30-second thermal recovery interval limits repeated switching. Diagnostics include available app memory, memory pressure, Metal allocation and translated code usage. Network receive work runs in bounded batches. The timer sleep experiment, screen pipeline archive and acknowledged balloon relief require explicit opt-in.
* Installers are rechecked after promotion. Disk expansion checks saved state, checksums and partition bounds before growth. Keep backups. A larger virtual disk still needs separate filesystem expansion inside macOS.
* Shared app discovery runs on request. The standalone loader and VM serialize JIT ownership. Interruption releases sticky keys and cancels touches. Physical mouse scrolling can be disabled. Microphone route changes and stale permission callbacks receive separate handling. Remote respects a manual brightness change during blackout.

## What the evidence covers

[Build and session checks](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50055264852) · [Additional native checks](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50056855842) · [Independent audit](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50057752258) · [Device test protocol](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/release/DEVICE-VALIDATION.md) · [Item-by-item status and rollback](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/DEVELOPMENT_STATUS.md)

The ARM64 host tests use synthetic guests, native Metal and hosted WebKit. They cannot establish Safari behaviour in a real Mac, physical Focus wake or pairing, device JIT attachment, Apple Account eligibility, battery life, sustained thermals or the behaviour of either target on 27.2.1. The timer CPU results varied. No battery saving is claimed.

Live guest resizing, native five-port touch and Pencil, segmented translation, persistent plans, spill, speculative memory aliases and expanded guest CPU or graphics compatibility remain outside this IPA. Guest display acknowledgement and save compatibility need evidence first. No automatic NVRAM repair, installer purge, disk repair or guest update is included. Supply your own licensed guest software. Apple firmware, installers and personal signing material are excluded.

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

[Setup](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/README.md) · [Controls and privacy](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/release/REMOTE.md) · [Development record](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/DEVELOPMENT_STATUS.md) · [Build](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50055264852)

The source archive contains app source, dependencies, checks, logs and licenses. Desktop sizing adapted from [henge-](https://github.com/stride-praline-2f-ai/henge-/blob/380d80766f4f86841656609ce09a28c0f0b7a024/henge-build/audit-repairs.patch#L19246-L19265). Graphics work adapted from Oliver Ames ([#187](https://github.com/Leviidev/Henge/pull/187)) and Luo Hanjun ([#207](https://github.com/Leviidev/Henge/pull/207)). Credit to JacobSalih, Leviidev and the Henge, iDream, Husk, StikJIT and StosSign contributors. Distributed under GPLv3 with individual third-party terms retained. No warranty.

Additional work draws on Hartl’s timer experiment, sundf’s [linear texture](https://github.com/Leviidev/Henge/pull/241) and [compute](https://github.com/Leviidev/Henge/pull/242) changes, plus the BlkDev9 command retry experiment. Source pins, patch history and isolated comparisons are in the companion archive.
