# Henge Combined · Build 276

This community prerelease is for a **fresh Mac**. No data migration is required. Use a new Mac folder and your own licensed guest software. Apple firmware, installers and signing credentials are excluded.

## Start safely

1. Check the IPA against SHA256SUMS.txt before signing. The download is ad-hoc signed. Use compatible personal provisioning to sign the StikJIT framework, JIT helper extension and app together. Preserve the extension relationship and debugger attachment. Follow the in-app JIT instructions on the host.
2. The bundle ID is `com.henge.app`. Signing with the same identity and ID may replace an installed app. Keep the original installation and files safe. If replacing it, first resume any saves in their original version, shut down macOS normally and back up the whole Mac folder. Do not load an older save in 276. Never uninstall an app that holds the only copy of your data.
3. Create a new Mac. For the 16 GB M4 iPad, the previous working choices were four vCPUs and 8,248 or 12,288 MiB with Auto-adapt off. The phone needs its own memory budget. Leave a working Mac's settings alone.
4. Start with the optional features off. In **Settings → Performance & Engine Tuning**, review **Next Mac start**. Standard uses saved preferences. Battery requests 30 Hz, removes priority boost and idle spin and allows long waits to sleep. Automatic checks Low Power Mode at startup and follows changes during use for local pacing and priority. Enabled file overrides can take priority.

## Changes since 272

**Translation correctness.** With Translation plans enabled, the old engine could execute the previous instruction after the guest changed it. A second failure occurred after flushing the code cache. Both produced 16 when the guest program should have returned 8. Build 276 limits hash reuse to a single lookup, records a stable copy of the translated instructions, clears reused branch slots and rebuilds cross-page guards. It also synchronizes cache admission and avoids allocating the unused plan arena and entry table when plans are off.

Plans remain optional and disabled by default. The first launch with plans enabled rejects incompatible data and translates fresh. Your CPU, memory and display choices have not been changed. Use a fresh Mac, keeping the original safely backed up. Do not load an older running snapshot into this version.

[Audit of all 28 items](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/review/performance/276/ALL-28.md) · [Failures and reproduction](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/review/performance/276/FINDINGS.md)


These changes are active without changing power mode, RAM, vCPU count or display settings. The translator removes an extra arithmetic instruction for ordinary eight-byte reads and writes. It uses the stack pointer directly with nonzero immediate offsets. It can share a check across up to eight consecutive integer accesses using the same base and permission. A failed check falls back to the individual accesses in program order. The extended grouping option also separates reads from writes. The disk cache rejects translation plans built for incompatible data tags.

[Warmed CPU results, code size and limitations](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/review/performance/276/README.md) · [Same-host comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50292329021) · [Reset-inclusive checks](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50292328990)

Two paired, warmed ARM64 tests against 272 reduced elapsed time for the memory loop by 5.9% and 13.0% and for adjacent accesses by 9.0% and 6.3%. The isolated dispatch test took 3.1% longer, while the two warm comparisons went the other way. The adjacent and call tests produced more machine code. No sustained device speed or power improvement is claimed.

## Performance and automatic diagnostics

* The CPU can reuse checked guest RAM translations and avoid writing 6 MiB twice per reset. The dispatcher still checks instruction permission, alignment, valid tags and backing limits. Overlapping memory banks keep ordered lookup.
* **Sleep timer when CPUs are idle** defaults on for the recognized 13-inch M4 and Duo models. Existing choices are retained. Automatic can allow parking while unplugged on these devices. At sustained Fair temperature the Duo reacts after 15 seconds and the tablet after 30. On battery the phone can cap local presentation at 30 fps. Automatic also conserves power at 20% charge or less when unplugged. Remote has separate limits. Standard keeps the startup wait policy.
* Use your Mac normally. If sharing a report, open **Settings → Diagnostic Logs → Share performance and graphics report**. Local history records guest responses, timing and graphics incidents without screenshots or raw guest messages. The [diagnostic guide](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/release/DIAGNOSTICS.md) explains the evidence and its limits.
* The [earlier 272 performance report](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/review/performance/272/README.md) includes all seven controlled workloads against 266 and 267. The four translated workloads include CPU reset cost. These results cannot establish sustained device speed or battery savings.

## Earlier integrated work since 263

* New installations start with **Balanced**. It proposes four virtual CPUs on the 10-core M4 and 8,192 MiB with a 1,536 MiB JIT reservation. This is a conservative estimate. The user previously confirmed 8,248 and 12,288 MiB in a different build. Existing Macs retain their settings. To use the new estimate on an existing Mac, shut it down first and select **Balanced** under Memory. This turns off full-RAM Auto-adapt. The phone estimate has a 6 GiB ceiling and reserves space for JIT and graphics.
* **Automatic** can reduce local display pacing and scheduling priority during a session when Low Power Mode comes on. Removing Low Power Mode releases those requests when heat and memory permit. The guest refresh rate stays fixed. CPU waits adapt to heat, charge and Low Power Mode when enabled. File overrides for refresh and priority take precedence. Remote capture uses its own limit. **Details → Local display and power** shows the requests, process activity and battery points lost during a continuous unplugged interval. This includes the entire device. Reconnecting power, pausing or a long sampling gap starts a fresh interval.
* **Local screen** offers Automatic, Full Screen and Laptop. Laptop uses the top half for macOS and the lower half for input. Small windows fall back to Full Screen. The app responds to window geometry and does not infer a hinge angle. **Fit Standard display to window → Use external monitor pixels** requests the selected display's pixel dimensions within 5120 × 3200. It waits for guest acknowledgement. Native and Desktop Retina retain fixed dimensions.
* In **Henge Remote → Host**, **Save & Close at 10% While Streaming** is optional. On an unplugged host it disconnects the viewer and attempts a single save per Mac session. Keep free space for snapshots. A failed save leaves the Mac open for local attention.
* Standalone apps can find relative resources with different capitalization inside their own bundle. The fallback leaves writes, the host working directory and VM files alone. Standalone OpenGL readback preserves pack and framebuffer state and flips rows with one scratch row. The system paste control is refreshed on return.
* **Processor → Intel app CPU support** is an experiment for a fully stopped Mac. It requires host AFP and FlagM2 and a compatible guest with Apple's own Rosetta runtime. This option adds CPU features only. It disables persistent plans for that Mac. Keep it off for normal use. There is no bundled runtime or claim that any particular Intel app works.

## Earlier changes since 250

* Automatic and Battery can lower CPU priority and limit local presentation to 30 fps under pressure. Remote capture keeps its own pacing. Recovery requires 30 seconds of headroom. Optional controls include **Sleep timer when CPUs are idle**, **Cache display pipelines** and **Allow guest memory relief**. Relief depends on guest acknowledgement. Change it only after shutdown and keep the same setting for a saved session.
* **Fit Standard display to window** waits for macOS to acknowledge a size before changing input mapping. Desktop Retina and Native stay fixed. Leave this experiment off if your display or guest does not respond.
* For **Native Touch (macOS 27.2+)**, enable **Shared folder and guest helper** under **Settings → Guest access** for a trusted guest. Install Henge Helper in that Mac. The trackpad remains available until the helper connects. The camera uses USB port 4 and touch uses port 5. Up to five contacts include Pencil on supported devices. Camera, microphone, clipboard, location and Remote access have separate controls. Folder sharing now checks WebDAV locks and rejects linked paths.
* Save and restore stream memory runs. A stopped local Mac can back up and reset NVRAM, then exchange it with the previous copy to undo. Recovery is manual. Only a newly verified 26C62 download can retire an app-owned 26B123 in the same local folder with matching ownership records. Imports, backups and external downloads stay in place.
* The translator can evict individual segments. **Translation plans** defaults to Off. The 64 MiB per-Mac option can reuse validated plans on later starts. Optional 128 MiB disk spill adds writes. Plan files are disposable. Keep spill off for the first trial.

[Changes from 231 to 250](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/release/BUILD-250.md) include texture and compute fixes, allocation retries, startup checks and guest access controls. Native Metal, pause, Save & Close, automatic reopen and encrypted Remote remain available. MetalFX is excluded.

## Verification and limits

GitHub’s ARM64 runner used Xcode 27.3 and the iPhoneOS 27.3 SDK. The independent audit checked all 53 ZIP entries, 34 resource seals, ARM64 architecture, entitlements, build stamp and matching SHA-256. This is an ad-hoc signed package for personal re-signing.

[Build and session checks](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50292327641) · [Additional native checks](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50292326318) · [Independent audit](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50295264829) · [Device test protocol](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/release/DEVICE-VALIDATION.md) · [Item-by-item status and rollback](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/DEVELOPMENT_STATUS.md)

The ARM64 tests use controlled guests, Metal and hosted WebKit. Physical JIT attachment, 27.2.1 device behaviour, guest Safari and Anki, Focus wake, pairing, display changes, Pencil, external storage, sustained thermals and battery life still need device trials. No Apple Account fix is claimed. Process-switch flushes remain enabled. There are no speculative aliases, general AMX emulation, bundled Rosetta runtime or guest OpenGL kernel modifications. If an Apple Account signs out after a successful login, see [the upstream session warning](https://github.com/JacobSalih/iDream/issues/5) before retrying.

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

[Setup](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/README.md) · [Controls and privacy](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/release/REMOTE.md) · [Development record](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/DEVELOPMENT_STATUS.md) · [Build](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50292327641)

The source archive contains app source, dependencies, checks, logs and licenses. Desktop sizing adapted from [henge-](https://github.com/stride-praline-2f-ai/henge-/blob/380d80766f4f86841656609ce09a28c0f0b7a024/henge-build/audit-repairs.patch#L19246-L19265). Graphics work adapted from Oliver Ames ([#187](https://github.com/Leviidev/Henge/pull/187)) and Luo Hanjun ([#207](https://github.com/Leviidev/Henge/pull/207)). Credit to JacobSalih, Leviidev and the Henge, iDream, Husk, StikJIT and StosSign contributors. Distributed under GPLv3 with individual third-party terms retained. No warranty.

Additional work draws on Hartl’s timer experiment, sundf’s [linear texture](https://github.com/Leviidev/Henge/pull/241) and [compute](https://github.com/Leviidev/Henge/pull/242) changes, plus the BlkDev9 command retry experiment. Source pins, patch history and isolated comparisons are in the companion archive.

Build 263 adapts [BlkDev9's engine](https://github.com/BlkDev9/Henge/commit/9b585f8), iDream's [native input](https://github.com/JacobSalih/iDream/commit/22fc07e) and [follow-up work](https://github.com/JacobSalih/iDream/commit/bb78655), and [display mode work from #135](https://github.com/Leviidev/Henge/pull/135). See the source archive for individual authors, pins and changes.


## Source and attribution for this build

The tested integration is `58e646025fba21c08371cb3e9e4511d4d6519c36`. Reconstructed engine `eb296c7168bafcca69efa4a1ca8da222d837339d` has tree `0c4a3d21b7002098e50dfe8fb32d2b2b6d0d3d0f`. The app uses iDream `6c70d830263d7501013c809c4f2661c66c26ddab` and Husk `a1c8039673101202e96566110d407ff9408cd3a1`. Exact dependencies and logs accompany the IPA.

Thanks to Luo Hanjun (Elvis-Luo) for [#206](https://github.com/Leviidev/Henge/pull/206), Aswin Kumaran Karthikeyan for [#240](https://github.com/Leviidev/Henge/pull/240), the [#226 reporter](https://github.com/Leviidev/Henge/issues/226) and the [iDream bundle work](https://github.com/JacobSalih/iDream/commit/fb405a9). The CPU and file lookup changes have been adapted to this engine.
