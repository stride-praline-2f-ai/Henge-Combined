# BlkDev9/Henge review · 15 December 2026

[Power and input integration](https://github.com/stride-praline-2f-ai/Henge-Combined/commit/f384b56f8e5ba242c321886be9eaf5af52f50028) · [Native checks](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49584675865) · [Commit inventory](commits.tsv) · [File comparison](files.tsv)

The comparison uses the actual iDream-based Combined build 228 as the control. The [older integration review](../README.md) covers a different engine. The published build and release manifest remain unchanged. The device evidence for Safari remains build 227, four vCPUs and manual RAM of 8,248 or 12,288 MiB. None of this work migrates existing machines or changes their CPU count, memory, display, saved-state format or account settings.

## What changed in the development build

* **Power Mode** in Settings → Performance & Engine Tuning has Automatic, Standard and Battery choices. Automatic samples the host Low Power Mode when starting the virtual Mac. Standard follows the saved tuning settings. Battery requests a 30 Hz guest display, zero idle spin, normal user-initiated priority and parking during long acknowledgement waits even at nominal temperature. This uses the existing engine and preserves the completion check. A lower requested refresh can make animations less fluid. It does not cap all GPU work. There is no live retuning during a running session. A restored display can retain its prior mode. An existing `henge-env.txt` overrides the choices, including Standard.
* The normal idle wakeup setting previously displayed **off** while an unset iOS preference still spun for 20 µs. The development build follows BlkDev9's zero-spin default. An explicit faster-wakeup choice still requests 50 µs in Standard. Thanks to Adam Lovatt for engine tuning and Martin Hartl for [CPU time](https://github.com/BlkDev9/Henge/commit/2974f76) and [task wakeups](https://github.com/BlkDev9/Henge/commit/05ad9a1).
* The existing performance log now reports CPU milliseconds across the app's threads and differences in interrupt and platform-idle wakeups. There is no additional polling timer. Missing counters, counter resets, pauses and sampling gaps over 15 seconds are handled separately. CPU time can exceed wall time on multiple cores. These metrics cannot establish watts, battery life or temperature.
* [Direct Pointer right-click](https://github.com/BlkDev9/Henge/commit/5f7adb8) keeps a staggered second finger from moving a click away from the first target. Simultaneous contacts keep their midpoint because their input order is unspecified. The regression failed against 228. Both lift orders and small movements pass with the change.

## Scope and provenance

The fork's [main branch at 888eb2a](https://github.com/BlkDev9/Henge/tree/888eb2a537f1bdf1b8217f94afbff9141bf94a46) contains 1,092 reachable commits. The [delta from 5d70d3b](https://github.com/BlkDev9/Henge/compare/5d70d3b8f259253e1451439c3aa4b4c48414d725...888eb2a537f1bdf1b8217f94afbff9141bf94a46) is 65 commits including 12 merges, 81 changed paths, 6,857 insertions and 1,346 deletions. The other branch, `freebuff/3eaa5001a8324f9104f47a82` at `16459842ce5e1450117d506e7becf30ef64c00e0`, has zero commits outside main. No fork tags, releases, standalone issues or open PRs were found. The most recent successful [fork package job](https://github.com/BlkDev9/Henge/actions/runs/49488437207) at review time covered `f9b2c840`. The subsequent 14-file loupe and scrolling change and 22-file cache and install change are outside that run.

[All nine PR heads](../prs.tsv) were checked. Eight merged. The closed UI PR [#7](https://github.com/BlkDev9/Henge/pull/7) also has its head in main's ancestry. No second import is needed. [#1](https://github.com/BlkDev9/Henge/pull/1) concerns persistent translation, [#2](https://github.com/BlkDev9/Henge/pull/2) contains a broad branch reconciliation, [#3](https://github.com/BlkDev9/Henge/pull/3) changes resolution controls, [#4](https://github.com/BlkDev9/Henge/pull/4) and [#5](https://github.com/BlkDev9/Henge/pull/5) cover touch and hardware identity, [#6](https://github.com/BlkDev9/Henge/pull/6) handles page-end accesses, and [#8](https://github.com/BlkDev9/Henge/pull/8) and [#9](https://github.com/BlkDev9/Henge/pull/9) cover UI motion and its compilation repair.

Seven PR heads are ancestors of the fork's current main. Two merit separate treatment. PR #1 has 14 commits outside that ancestry, of which four lack a patch-equivalent match in main. Current cache replay includes later relocation and locking work. The GPU allocation and shutdown differences are discussed below. PR #6 was merged into a working branch. Its cross-page fast path at 83afc25 is absent from main. Current [mmu.c](https://github.com/BlkDev9/Henge/blob/5967317/core/mmu.c#L1332) checks the actual length and sends true crossings to the helper. Treating two host-contiguous guest pages as one requires validating permissions, invalidations and faults on both pages. Retain the helper.

The file inventory compares Git object IDs at the same path across 1,560 paths. A dash means absent. Counts measure file identity only. Changed files need separate review. The review used targeted source and test inspection alongside the complete path and commit inventories.

| Source | Revision | Paths | Identical to BlkDev9 |
|---|---|---:|---:|
| BlkDev9/Henge | `888eb2a537f1bdf1b8217f94afbff9141bf94a46` | 1,109 | 1,109 |
| BlkDev9 before refresh | `596731792b88c268c86205c5221893001afc9320` | 1,109 | 1,087 |
| Previous BlkDev9 pin | `5d70d3b8f259253e1451439c3aa4b4c48414d725` | 1,103 | 1,028 |
| Combined 228 reconstructed | `59375e8268ca154a52654a07173c31686e600284` | 1,142 | 892 |
| Power and input experiment | `f374df7138f9c3293c01b159367a83675c4c6c87` | 1,144 | 892 |
| JacobSalih/iDream build 212 | `6c70d830263d7501013c809c4f2661c66c26ddab` | 1,123 | 892 |
| JacobSalih/iDream main | `af0f5f733e982fe6c76b3906c217e0d0282b053f` | 1,141 | 917 |
| Leviidev/Henge | `86c81d05745541f23ee6d1bc8c253d2c689aa5ba` | 1,048 | 913 |
| henge- build 129 reconstructed from `99de47243c6caed1dac14c784b71ce935429571c` | tree `f2bef85405a3e57dabd71a295a8d364c2bf7f6d0` | 1,360 | 854 |

## Other findings

| Area | Evidence and disposition |
|---|---|
| JIT and MMU | **21 of the 26 fork files under core/ match iDream main** after [b42617b](https://github.com/JacobSalih/iDream/commit/b42617b). Only five match the pinned 228 source. Both have segmented code reuse, AMX, page walks and persistent translation plans. Reapplying those engine patches to the newer iDream would duplicate work. Host lifecycle and device glue still differ. |
| Persistent plans | [Fork design](https://github.com/BlkDev9/Henge/blob/5967317/docs/trans-cache.md) and 9ccd168 use a 256 MB arena, a separate spill option and a shared Documents/tmp.cache default. The host may save every 300 seconds, on background entry or at shutdown. Before importing it, measure cold and warm boots, cache invalidation across two Macs, peak memory and disk writes. The development build keeps the pinned engine. |
| Memory correctness | 0b8bdb5, 91f4d4a, 385ac59 and 7fce68a revise the walk cache and when it opens. The fork's iOS settings enable skipping a process-switch flush even though core/machine.c documents a stale user mapping. Keep the original flush behaviour. |
| CPU scheduling | The [fork changelog](https://github.com/BlkDev9/Henge/blob/5967317/CHANGELOG.md) describes CPU demotion during app launch. It disabled that default. Its reported comparison also changed sync waits. It cannot isolate the effect of demotion. Combined keeps priority policy separate from idle waiting. |
| Metal and Stage Manager | f07dec0 added surface pooling, deferred construction and a page-check interval. The current iOS UI enables reuse and requests 50 ms checks. [13bd757](https://github.com/BlkDev9/Henge/commit/13bd757) cancels deferred builds upon unmap and disables async by default after mapping-ID reuse failures. Combined lacks that deferred builder. Keep its current rebind and page checks. No evidence identifies these changes as a fix for the reported Safari case. |
| Apple Account | [1f47c52](https://github.com/JacobSalih/iDream/commit/1f47c52) brings related guest compatibility work into newer iDream. The fork also changed the handling of different OS builds and identity trees in 85d9da4, 5ca0247, 170cbd8 and 2b12bb2. Neither source nor available results establish successful native login after `iCloud_unsupported_device` on an iPad. [Apple documents support on eligible Macs](https://developer.apple.com/documentation/virtualization/using-icloud-with-macos-virtual-machines). No account or identity modifications were made. IPSW import from iCloud Drive is a separate feature. |
| Keyboard, scroll and display | 5967317 adds a typing loupe and changes wheel routing. The fork couples USB pointer, display textures and keyboard geometry. Combined routes scroll through hv_xhci_scroll and has separate Desktop Retina and remote coordinates. Validate an external display, pointer capture and keyboard transitions together before changing them. MetalFX stays out. |
| Guest integration | 0019bc9 and d26622b cover touch reconnection. 2de7450, 93c8072 and 8ad2764 depend on matching guest helper, input method and login components. Preserve consent and fallback to trackpad. A packaging defect in the newer iDream base is documented below. |
| Shutdown and recovery | 28c5479, cf72411 and 6b81b7d add a guest shutdown request, confirmation handling and escape from a stalled shutdown. Keep manual pause, save and stop distinct. Automatically answering a guest dialog could interfere with unsaved documents. |

## Latest update during the review

[888eb2a](https://github.com/BlkDev9/Henge/commit/888eb2a537f1bdf1b8217f94afbff9141bf94a46) arrived during testing. At 5967317 all 26 core files matched iDream main. The update changes dispatch.c, machine.c, trans_cache.c, trans_cache.h and translate.c. It promotes spill hits into memory, memoizes hashes within one lookup, indexes content by guest page and remembers reuse during eviction. Its v6 disk format changes the hash and usage data. Keep that file distinct from v5, and measure cold and warm boots separately. The portable cache tests pass on both pins. Nothing in that result establishes faster guest execution.

Other changes include a catalog lookup for the newest restore image, removal of managed imported images, engine setting undo, sizing startup and error messages to the guest display, and removal of the keyboard accessory row. Retain Combined's controls, restore validation and user-confirmed file handling. The corner animation consults a private screen property and is excluded. No evidence links the tree changes to successful iCloud login on this iPad.

AddressSanitizer found an 18-byte read from a 17-byte literal in the fork's device-tree **test fixture**. The same fixture is in the pinned Combined test source. [The test runner](tree-fixture.sh) pads the fixture to the intended width in a temporary copy. The full suite then passed on both sources with ASan and UBSan. Production files and assertions are unchanged. The fork's updated app Swift files also passed a syntax parse.

## Translation-cache pressure

A [Linux test](cache.c) at 888eb2a filled the fork's real translation cache with distinct synthetic 512-byte plans in a separate process per size, measured the process high-water RSS before and through the dump, reloaded the file, and checked every payload. All round trips passed. The process only exercised the cache library. The test ran without sanitizers for memory measurement.

| Arena | Plans | Peak before dump | Peak through dump | File |
|---:|---:|---:|---:|---:|
| 24 MiB | 49,152 | 27.2 MiB | 55.4 MiB | 25.9 MiB |
| 64 MiB | 131,072 | 71.4 MiB | 146.2 MiB | 69.0 MiB |
| 256 MiB | 524,288 | 283.5 MiB | 583.4 MiB | 276.0 MiB |

The earlier 5967317 run reached 284.6 MiB before the 256 MiB dump and 584.5 MiB through it. The full 256 MiB case added about 300 MiB to the process peak during the dump. `core/trans_cache.c` copies the occupied arena and entries under a lock, then writes them after unlocking. A partially filled arena can cost less. This experiment does not measure a macOS workload, a boot speedup, iPad RSS or flash energy. The fork's own cache correctness suite separately passed under AddressSanitizer and UndefinedBehaviorSanitizer.

## Touch packaging on newer iDream

[22fc07e](https://github.com/JacobSalih/iDream/commit/22fc07e) added native multitouch. At `af0f5f7`, iDream's XcodeGen prebuild makes `henge-touch-agent.tar.gz` and `NativeTouchSession` looks for it in the bundle. The postbuild helper step copies only `henge-agent.gz` and the sample disk. BlkDev9 copies the touch archive as well.

The subsequent [iDream build log](https://github.com/JacobSalih/iDream/actions/runs/49585317866/job/152687586176) also shows that host/vm.c could not resolve the native touch types and functions. The patch adds the missing native_touch.h include used by BlkDev9. The isolated callback and initializer compile check passes with the actual USB declarations. A full newer iDream build remains unverified.

The [staging test](package.py) executes the pinned resource steps in a temporary directory with dummy files. Linux omits macOS cp's extended-attributes option. It reproduced the missing resource in newer iDream, confirmed the fork stages it and verified the [correction for that revision](idream-native-touch.patch) stages it and rejects three cases, a missing archive, corrupt gzip data and an archive lacking the expected executable path. The patch belongs to that later source. Applying it to build 212 would reference a target that does not exist. No guest helper was installed.

The fork's three packaging assertions and Swift session tests passed on Linux, including helper delay, fallback, persistence, timeout and retry. The guest pipe tests passed for out-of-order and unmatched replies, binary bodies, cancellation, timeout and EOF. Linux used a [test adapter](LinuxLines.swift) for Darwin Foundation's asynchronous stdin lines and imported FoundationNetworking. These tests do not exercise a signed helper, USB enumeration on a real Mac or an iPad screen.

## Power and input validation

The development patch changes five Swift app files and two tests over 228. The clean reconstruction produced tree `3a0f2a1de2b4f79d1d16da3833b550aebf2ddcf7`. The VM engine and Metal files were unchanged from 228. GitHub [ARM64 session tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49584675865/job/152685264771) ran with Xcode 27.2 and iPhoneOS SDK 27.2.

* All 268 input checks, 17 tuning checks, 17 startup states, five process-counter checks and 12 profile load/reapply/removal combinations passed.
* Six delayed-acknowledgement samples completed 240 acknowledgements each. In the nominal-temperature mode 1 sample the observer saw the waiter parked on 239 of 240 acknowledgements. The two nominal mode 2 samples observed none. This tests a deliberately delayed peer. It cannot estimate savings in normal use.
* The core, 301 guest memory, 123 storage safety, 32 external target, 12 manual session and VM lifecycle checks passed. Remote loopback, HEVC, audio, standby, launch artwork, auto-resume and Desktop Retina passed.
* The Metal checks passed with 352 × 352 and 704 × 352 paired surfaces. The host WebKit fixture exercised HTML, CSS, JavaScript, SVG and scrolling. Its 35 draws and 35 compute reads matched the RGBA reference. This is separate from Safari inside the user's guest.

### Internal package integrity

[Build job](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49584675865/job/152685265407) and [independent download and verification](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49589139579) passed. The app and JIT helper both identify as 229 and use iPhoneOS SDK 27.2. The ARM64 job checked ad-hoc signatures, entitlements, framework and helper resources. The independent job downloaded the three Actions archives, verified their GitHub digests, matched the source tree to both job receipts and matched the IPA digest to the build log. It checked 52 ZIP entries and 33 resource seals. Deliberate changes to JavaScript, architecture and the revision stamp were rejected. Existing Metal deprecation warnings remain. Installation still needs the signing requirements in the [project README](../../README.md).

* IPA SHA-256 `79598b89027285a6e0bb5a9e66e335405286b2252a028c31c0042f3ce42da038`
* Actions IDs for the internal app, reports with corresponding source, and tests are `16903781357`, `16902777662` and `16900298893`. These artifacts expire. The pinned development source remains reproducible.
* The development build excludes the experimental idle timer, GPU allocation retry, new cache engine and later native touch patch. Build 228 remains the published prerelease.

## Idle timer experiment

The [isolated source and workflow](https://github.com/stride-praline-2f-ai/Henge-Combined/commit/4146332a7938ae4c41e041fdfe6c8214a7a732ba) adapt [Martin Hartl's 3c98155](https://github.com/BlkDev9/Henge/commit/3c981557b9ccd2953a17a8d72bb92cc302debe32) and [Leviidev/Henge #197](https://github.com/Leviidev/Henge/pull/197). The host timer thread may wait while every guest CPU is inactive. On activation a vCPU signals the waiter. Pause, teardown and startup failure signal it too. The waiting flag is published before the predicate is rechecked. The guest's own timed interrupt waits remain intact. This experiment preserves Combined's active CPU 0 and due-timer handling and the existing every-sixteenth-tick fallback. Importing the fork's entire four-tick scheduling loop would change the active path as well.

The [portable comparison](timer.py) compiles both original loops against a four-CPU fixture with a synthetic clock, a stand-in for ARM's event instruction and instrumentation at the 1 ms sleep call. In two 250 ms all-idle intervals, build 228 requested 228 and 232 timed sleeps and the fork requested zero in each. Both handled 256 CPU activations and termination. The fork also passed 256 immediate or parked teardown cycles under address and undefined-behaviour sanitizers. Counts are scheduling-dependent and describe one thread. A real guest can leave idle frequently.

The [initial ARM64 check](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49585372383) failed one assertion on its second pass. The guest progressed through 26 iterations, but the timer thread never observed a sustained active CPU. The guest reentered WFI after only four instructions. The revised test retains the short-wake progress and pause checks and adds a guest that leaves WFI for a sustained increment loop. The reactivation assertion runs against that workload. The timer patch is isolated from the app build and defaults off.

The [revised ARM64 job](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49585643606) passed with Xcode 27.2. With the option on, the sustained-work case recorded five waits and two reactivations on one pass and five waits and one reactivation on the other. Both controls recorded zero waits. The short-wake guest progressed through all four pause/continue cycles in both modes. Both full lifecycle runs, core tests and session power tests passed. The effect on a booted macOS workload and iPad energy use remains unknown.

## GPU allocation failure

Two commits in the history of [PR #1](https://github.com/BlkDev9/Henge/pull/1) merit particular attention. [9424173](https://github.com/BlkDev9/Henge/commit/94241731b6d19aaa31fe9fb624f7722ac503902a) adds allocation handling, and [6441fc7](https://github.com/BlkDev9/Henge/commit/6441fc712958b18583b5c43f89d379621b9b8f77) changes teardown ordering. Both are outside the current fork's ancestry. The current fork and Combined call ring_read after allocating a command buffer without checking malloc. The old allocation fix advanced the stamp on a failed copy. That could let a dependent command consume a result the GPU never produced.

The [isolated correction](command-retry.patch) reserves the copy before changing command state and leaves the command in the ring on failure. It reuses the existing deferred poll, propagating the allocation stall to waiting channels so that a barrier timeout cannot pass an unsubmitted command. A persistent shortage can stall progress and lead to repeated attempts. The patch does not change renderer lifetime. In Combined, MMIO and the display poll normally share the device lock and worker shutdown must still precede destruction. A second submission lock alone cannot guarantee safe teardown across all callbacks.

The [regression](command.py) builds the actual ring reader, drain and retry poll from each pinned source with synthetic RAM and a stand-in for the renderer. It fails allocation at either producer or the dependent consumer for 20,005 polls, including a header wrapping around the ring. Both sources passed under ASan and UBSan with no premature stamp, lost command or duplicate after recovery. This patch needs real Metal and memory-pressure testing before use. No log identifies allocation failure as the cause of the Safari report.

## Reproduction

Use the integration checkout at `f384b56f8e5ba242c321886be9eaf5af52f50028` and the [existing rebuild instructions](../../README.md) to reconstruct the development source from the pinned iDream commit. The resulting history contains the 228 parent as well. Use a full iDream clone with the newer iDream commit also available. Use clean checkouts of the revisions listed above. The 129 tree is the index of the earlier [reconstruction](../README.md). Its hashes agree with the previous file inventory. The scripts use Git, PyYAML, Python 3, GNU/Linux GCC with sanitizers and Swift 6.0.3 with its static standard library. The static Linux Foundation linker warns about mktemp inside FoundationEssentials.

From this directory the following commands reproduce the review. The inventory script regenerates both TSV files. The timer and command tests compile extracted code from the pinned revisions. The packaging check executes only the pinned resource step in scratch directories.

```sh
python3 inventory.py "$BLK" "$IDREAM" "$LEVI" "$BUILD129"
bash check-portable.sh "$BLK"
bash cache.sh "$BLK"
bash tree-fixture.sh "$BLK"
python3 timer.py "$IDREAM" "$BLK"
python3 command.py "$IDREAM" "$BLK"
python3 package.py "$BLK" "$IDREAM"
```

Source and adaptations retain the [project licence](../../LICENSE) and upstream attribution. Thanks to Leviidev, BlkDev9, JacobSalih, Martin Hartl, Adam Lovatt, Buffy and the contributors credited in the linked histories.
