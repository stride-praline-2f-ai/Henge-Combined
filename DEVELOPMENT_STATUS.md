# Henge Combined 272 · Published and verified

**[Download Henge-Combined-Ultimate.ipa](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/idream-0.0.3-session-272/Henge-Combined-Ultimate.ipa)** · [Source and tests](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/idream-0.0.3-session-272/Henge-Combined-Ultimate-source-and-tests.tar.gz) · [SHA-256 manifest](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/idream-0.0.3-session-272/SHA256SUMS.txt) · [Source pins](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/idream-0.0.3-session-272/SOURCE.txt)

The [publisher](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50137692039) passed at 75c43e6. One public prerelease was published. Its tag points to c395ce1. A fresh download from the public URLs passed all three SHA-256 entries. The IPA matched the tested artifact byte for byte and passed ZIP integrity and archive checks again. The extracted engine matched all 1,289 entries from the clean reconstruction including file types, modes and links. The source tarball includes the licence, dependencies, build and verification logs, device report reader and comparison data. No on-device trial was conducted.

## Release checks

The [build and session run](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50134292056), [supplemental ARM64 suite](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50134291258) and [independent audit](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50137380910) passed. Integration `c395ce1719619e1303d391a1e98efeec87196e8f` reconstructs `9c72be365e6f1b52b70e2694209d11e78c5f0dce`, tree `3ad9564c3c5edd502acd98f48824dda1c63b370b`. Xcode 27.3 used the 27.3 iPhoneOS SDK. The 14,169,006-byte ad-hoc IPA has SHA-256 `294c06df4fdca6c1bfec94a4ca3a5a1dadc79dab6ec400b0841ab288e6d1652e`. Before publication the downloaded engine and local reconstruction matched across 1,289 entries. The independent audit verified the host app, extension, 53 ZIP entries and 34 resource seals.

Use a fresh Mac. Follow the [signing and startup guide](release/IDREAM.md). Keep previous VM folders and saves separate. Roll back with the original build and its own files. There is no migration requirement or cross-version snapshot guarantee. The earlier item record remains applicable wherever the updates below do not replace it.

* [Performance measurements](review/performance/272/README.md) cover CPU paths on GitHub-hosted Macs. The original [267 job](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50126000634/job/154560413381) packaged and checked an IPA. Its success did not measure device performance or verify every feature.
* [Automatic diagnostics](release/DIAGNOSTICS.md) separate enablement, requests, outcomes and failures. The report stays local until shared. Use the exact build's source lines and incident context to investigate unexpected rendering. The report cannot determine what the user saw in every case.
* The app retains the 267 energy changes and existing manual choices. A physical M4 and Duo with licensed guest software remain necessary to evaluate sustained speed, heat, battery, real Safari and Anki, Focus wake, Pencil and Remote. [Compatibility limits](review/compatibility/README.md) include guest AMX, OpenGL, hardware video and licensed Intel applications. No Apple Account workaround is included.

# Performance work after 267

The [267 package](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50126000634) and [session checks](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50126000634/job/154560412943) used wrapper 4f0bca7 and engine bc4f388. The [first comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50126476064) showed worse medians on five of seven workloads against the released 266. The separate ARM64 job at e529f83 changed synthetic worker scheduling after a timeout and checked the same production tree.

**268 · Items 7, 17, 25, 27.** Engine 9877c66 preserves live power policy, battery reserve, thermal hysteresis, wait budgets and batched invalidations. Replace dependent main-bank pointer checks with a range set up during registration and disabled by any alias. Preserve the ordered fallback and page limits. CPU reset already refills 4 MiB of TLB tags and clears 2 MiB of returns. Remove the preliminary zeroing of those exact ranges, retain layout assertions and test with poisoned state. Reconstructed the same tree locally. Rerun the 266, 267 and candidate workloads on the same ARM64 host in balanced order. The four translated harnesses include a CPU reset per invocation. Their timings cannot establish sustained guest or battery performance. Roll back this stage with its patch and boundary in ci/idream-apply.sh.

**269 · Automatic diagnostics.** [Native 268](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50129692772) passed both poison and remap layouts. Engine f2a5d68 correlates timing, CPU wakeups, display submissions, completions, attachment/opacity/texture issues, battery, memory and lifecycle in an allowlisted report. No frame copies or new timers. Test rotation, recovery after truncated records, privacy and automatic incident context on macOS. Reconstruct 268 to remove diagnostics.

**270 · Items 7, 16–21, 25–28.** Engine 55c3040 tracks actual wait calls, committed plans, TSO/APF translations, eviction, flushes, touch readiness and fallback, memory requests and guest response, requested and accepted geometry, pause and resume results. Normal rendering now retains ten-tick totals, including completed present commands and peak waits. Use the existing resource tick. The UI skips translation counts on contention. No timing probe in the JIT dispatch loop. Added lifecycle assertions and graphics summary coverage. A translation is evidence of engine use only. Representative applications and physical interaction remain unmeasured. Reconstruct 269 to revert.

**271 · Items 8–10, 12, 15, 21, 23–24.** [270 session checks](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50132256642/job/154582465009) passed on Xcode 27.3. 268's first CPU runner failed acquisition, no measurements produced. Engine 8e0e7c4 preserves initial graphics activity, adds exact warning lines in devices/pvg_metal.m, encode, commit and completion peaks, variant use, archive fallback and retry exhaustion. Separate background save expiry, pause, resume, JIT outcomes and Remote pressure from manual actions. Clear timing history on suspend. The offline reader tests partial and multiple sessions, failure precedence, response latency and all 39 Metal fields against Swift. Reconstruct 270 to revert.

**272 · Items 25 and 27.** [270 CPU comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50132256496) showed 34.4% lower median time for RAM, 4.6% lower for load and 4.7–12.6% lower for the four translated workloads against 266. Instruction fetch still took 13.5% longer. Engine 9c72be3 moves the permission-tag hit path inline, keeps acquire ordering and checks the entire page within the unaliased bank before reuse. Cold walks, short mappings and other banks retain their own bounds and fault checks. Test all 262,144 aligned positions twice, another bank, and a misalignment abort in both metadata layouts. Rerun every workflow for this revision, superseding queued 271 jobs. Add publisher checks for the candidate's own CPU artifact, normalized timing rows, graphics field order and wait results. Local C syntax and wrapper display, mapper and both XR layouts passed. Reconstruct 271 to revert.

**272 · Qualification in progress.** [Session tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50134292056/job/154589554807), [native checks](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50134291258/job/154589563362) and [CPU comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50134292016) passed at c395ce1. Both metadata layouts passed the full aligned and faulting fetch checks, 2,048 same-ASID remaps and 4,096 restricted AMX encodings. Live timer transitions and 200 disable races passed. Both runs showed timer parking only when enabled. Check the [automatic report guide](release/DIAGNOSTICS.md) for signal meanings and limitations. Repeated comparison scheduled separately to estimate noise.

**Item 28 · Isolated software transfers.** The eight AMX memory operations in review/compatibility/amx_transfer.h matched Peter Cawley's pinned software model in 24,576 cases. Another 16,512 second-page denials preserved both RAM and register state. Local address and undefined-behaviour sanitizers passed. Rechecked #126 synthetic bounds and the 4,096-word AMX filter with the pinned upstream sources. The app continues to gate passthrough. See [integration boundaries](review/compatibility/README.md) for specific remaining work on guest AMX, OpenGL, VideoToolbox and Intel apps. This test-only addition has no guest or saved-state effects and can be removed independently.

**272 · Measured performance and power.** All seven elapsed medians improved against 266 on both ARM64 runs. Compared with 267, all four translated workloads, loads and instruction fetches improved on both runs. RAM lookup took 0.9% less time on the first short test and 5.9% more on the repeat. The separate 64-million-operation test found 18.45% lower elapsed time and 17.73% lower scheduled thread time for RAM lookup. Retain every sample and require the four translated workloads on both runs plus the longer memory test in the publisher. [Results and method](review/performance/272/README.md). In the synthetic idle exercise the two enabled controls recorded 83 and 91 timer waits and the disabled ones recorded zero. This does not quantify battery life or establish that every device-level slowdown is fixed.

# Henge Combined 266 · Integration and verification

**[Published 17 December 2026](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-266)** · [IPA](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/idream-0.0.3-session-266/Henge-Combined-Ultimate.ipa) · [Matching source and tests](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/idream-0.0.3-session-266/Henge-Combined-Ultimate-source-and-tests.tar.gz) · [SHA-256 manifest](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/idream-0.0.3-session-266/SHA256SUMS.txt)

The [publisher](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50122415818) at df3bbe2 verified and published one IPA. The Git tag points to the packaged integration 9e63027. An independent public download verified all three SHA-256 entries and the ZIP CRCs. The 14,101,856-byte IPA passed the archive audit again and the verifier rejected altered JavaScript, architecture and revision stamps. All 1,285 engine archive entries matched a clean reconstruction in contents, type, permissions and link targets. The source archive includes the build and test records, licence, dependencies and thermal comparison tool. No M4 or Duo was connected for runtime or battery tests.

This entry updates the item-by-item record for 263 below. The [installation and settings guide](release/IDREAM.md), [Remote guide](release/REMOTE.md) and [physical test protocol](release/DEVICE-VALIDATION.md) apply to this version. Use a new Mac. Save and shut down any existing guest with its original build and keep the full folder backed up. There is no cross-build snapshot guarantee.

## Pinned build

GitHub’s ARM64 runner used Xcode 27.3 and the iPhoneOS 27.3 SDK. The independent audit checked all 53 ZIP entries, 34 resource seals, ARM64 architecture, entitlements, build stamp and matching SHA-256. This is an ad-hoc signed package for personal re-signing.

* [iOS and session tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50119529744) used integration `9e6302700b0760437152a421e46f580b565c151e`, engine `2d7cfc1e09ec2668324a06738a472fd801454868`, tree `bfeba637e892e18f65b65a28be1f8e552fedd466`. The generated IPA SHA-256 is `8ea4502621eb8b7b5ed43edfbf135e423fc4eef0b42a80832c850556f3e2aa6a`.
* [ARM64 tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50119526741) used job 154537674996 at the same integration. [Archive audit](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50122235585) ran at `eea72812ed79f5532920598b279e3d997eda9ce9`. Publication requires all three receipts. The audit and publisher use the original package, with no rebuild.
* Base iDream `6c70d830263d7501013c809c4f2661c66c26ddab`, Husk `a1c8039673101202e96566110d407ff9408cd3a1`. Reconstruct using ci/idream-apply.sh, which checks each stage. Engine changes since 263 begin at `690c0bc26164195c3c63f42d142b63e413fb2dc9`, `04e7bb02b5fe49d891669dc4538a146376ceed4f`, and `2d7cfc1e09ec2668324a06738a472fd801454868`.
* Checkpoint 264 compiled but its power test lacked the CoreGraphics import. The intermediate 265 queue was cancelled to include that fix. The test and all its assertions run in the combined suite.

## Changes and remaining work

* Items 7, 17 and 18. New installations propose four vCPUs and 8 GiB on the 16 GB M4. Phones have a 6 GiB ceiling with memory reserved for iOS, graphics and JIT. Choosing Balanced for an existing stopped Mac is explicit. No more-than-four CPU advantage has been established. The earlier working Safari samples used 8,248 or 12,288 MiB with four vCPUs. This does not establish a single cause for blank pages. Automatic reacts to Low Power Mode during a run, honours manual priority and pacing overrides and keeps thermal and memory limits. Long pauses reset reported activity. The paired trial tool now understands CPU milliseconds, wakeup deltas and cumulative battery reports.
* Items 13–14, 19–21 and 23. Relative read-only resource fallback is confined to the app bundle, with link and traversal rejection. GL readback restores pack and framebuffer state on error. Paste refreshes after activation. Window dimensions drive Full Screen and Laptop layouts. Optional native monitor dimensions preserve orientation, aspect and guest acknowledgement in Standard mode. Desktop Retina remains fixed. Remote can opt in to a single save request at or below 10% while streaming unplugged. The host still needs Focus/Shortcuts or manual activation. An ordinary powered-off iPad cannot receive it.
* Items 25–28. Adapted Luo Hanjun's [#206](https://github.com/Leviidev/Henge/pull/206) at `490a9c363363f71185994927e42f56e5afff1f36` behind a per-Mac opt-in with AFP and FlagM2 host checks. TSO and Apple flags get distinct translation and chaining modes, with ordered accesses, APSTATE, floating-point controls and snapshot state. Persistent plans stay off for these Macs and translated Intel threads avoid grouped memory operations. The host suite covers 16 branch tables, emitted barriers, 40 seeds × 3 programs in two flag modes, 2,048 same-ASID remaps and 4,096 AMX encodings. Native x86 Linux control testing with adapted symbol names compared 50 flag cases and observed zero bad outcomes in 200,000 message-passing trials. This control does not run Rosetta.
* Check results include 311 configuration assertions, 192 packed GL readbacks, five-port USB and touch fallback, resource lookup under sanitizers, WebDAV locking and clipboard consent. The Metal regression checked 123,904 colour and alpha pixels per tile, remapping, 16 two-writer handoffs and hosted WebKit repaint. The standalone desktop fixture now exercises the actual resize state and lock, stale and masked interrupts and a queued mode change. The extra publisher checks run on files inside the source archive. These cannot confirm a Safari session on a real virtual Mac.
* Outstanding evidence still requires a licensed macOS guest and physical hardware. Check real Intel workloads and save/restore, cold and warm JIT, installer interruption, external storage, guest browser and Anki rendering, Pencil, display changes, Remote pairing, low-charge save failures, Focus wake after prolonged idle and sustained energy use. The reported 20 points in 40 minutes is historical. There is no new device power estimate, battery improvement claim or Speedometer result. No hardware hinge angle is assumed. The guest graphics stack, general AMX operands, unverified direct memory aliases, full hardware video decode and Apple Account acceptance remain outside the verified set. Keep the working VM and 263 for rollback.

## Upstream recheck on 17 December 2026

Rechecked all 175 PR heads against [the previous survey](review/prs.tsv). Only #240 changed head. This was a merge of main into the open PR branch. The historical table describes the earlier tree. See [the current revision list](review/latest-heads.tsv). Older integration and fork comparisons remain under review/.

* Leviidev/Henge `86c81d05745541f23ee6d1bc8c253d2c689aa5ba`. Adapted #240 at `0f2b114d8c5d5586e26b1609958da7545bf5c1e9` and addressed the activation case from #226. The M2 Ventura display report in #252 still needs a device reproduction. Keep the existing bounded texture fallback.
* BlkDev9/Henge `efa1a4168ea68dc600468c974b9649c69d5ea1ac`. Keep the integrated engine at 9b585f8 with local changes. The newer decoder handshake does not implement decoding. Avoid the unfinished animation, forced pointer movement and account identity changes. The newest upstream kernel matching implementation already matches host/legacy_vmm.c in this build byte for byte. Retain the current helper name so setup, saved paths and installed helpers agree. The d7102b5 keyboard installer writes guest input preferences, changes the active input source and installs a login agent. Combined leaves this out and keeps manual keyboard control. A safe automatic method needs an explicit guest opt-in, supported registration, reversible activation and validation of focus and secure text behaviour.
* JacobSalih/iDream `e6500264c9a8f6aa3808fd0476b30492bf706268`. Latest release reviewed was v0.0.4. Kept the relevant native touch, setup, file and compatibility changes, removed the retired plan and excluded game-specific simulated service replies, process-wide directory changes and global graphics hooks. See [account persistence issue #5](https://github.com/JacobSalih/iDream/issues/5). No account acceptance workaround is claimed.
* stride-praline-2f-ai/henge- `ce35c30131859ccda32b4a45e7fc171c7b585637`. Retained the Desktop Retina, thermal comparison and compatible earlier adaptations. No MetalFX.

---

# Henge Combined 263 · Fresh Mac

**[Published 17 December 2026](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-263)** · [IPA](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/idream-0.0.3-session-263/Henge-Combined-Ultimate.ipa) · [Source and tests](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/idream-0.0.3-session-263/Henge-Combined-Ultimate-source-and-tests.tar.gz) · [SHA-256 manifest](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/idream-0.0.3-session-263/SHA256SUMS.txt)

The [publisher](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50115078413) at 4153ac7 checked the exact package, session, native and independent audit receipts. The release tag points to d39408716b32d0a7f3e82727672a7b859574e430. The publisher and an independent public download both matched all 14,068,309 bytes of the tested IPA. Its SHA-256 is `b23e1e8fcce9d6fbe3858fbeea51a989f55ea9ec9c4ecb15fa8bfec4ca5cf604`. The public SOURCE.txt matches the packaging job.

Verified every public checksum, then checked the source tarball for dependencies, license, native and audit logs. The extracted public engine matched all 1,280 entries from a clean reconstruction including permissions and link targets. Repeated the 53-entry package audit and all three rejection tests on the public IPA. No device credentials, production guest or physical target were available.

This section supersedes earlier integration decisions for the new guest. All 22 items have a disposition below. Source and host tests cover only the stated paths. Physical validation and unrestricted guest compatibility remain open. Use the [fresh Mac guide](release/IDREAM.md) and [device protocol](release/DEVICE-VALIDATION.md). No old Mac, saved RAM or personal data is needed. Do not mix snapshots across versions.

| Items | Integrated work | Limits and minimum remaining evidence |
|---|---|---|
| 7 | Idle timer parking is optional for Battery and Automatic with Low Power Mode. Keep Standard for comparison. | Repeat audio, I/O, interrupt and long-idle tests while measuring a real guest. Timings vary on hosted Macs. |
| 8–10 | Bounded texture transfers, compatible compute pipelines and ordered allocation retries. | Inspect a real desktop and Safari, monitor live GPU pressure and check recovery after memory exhaustion. |
| 11–12 | Exclusive installer receipts, reopened validation, narrow retirement, stopped NVRAM exchange and startup guards. | Use disposable media for cloud interruptions, real drive loss and recovery boot. Unowned copies stay untouched. |
| 13–16 | Scoped standalone discovery and lookup, scroll and audio controls, optional display pipeline archive, batched RX, service consent and reduced polling. | Removable app homes, translated working directories, Bluetooth, microphone revocation, DNS and actual cold/warm costs need device checks. No process-wide working directory change. |
| 17–18 | Phone and tablet headroom policies, thermal delay, local pacing, priority, pressure trimming, optional acknowledged balloon, sparse snapshot I/O. | Estimates need independent M4 and Duo calibration. Measure writes and compression separately. Keep RAM, balloon and CPU settings fixed across a save. |
| 19–20 | Opt-in live Standard mode with guest acknowledgement. Five-port controller and optional guest agent, retry, trackpad fallback and Pencil event routing. | Verify guest connection, camera coexistence, pressure, hover, pointer mapping, layout changes, Stage Manager and external hot-plug on supported hardware. No assumptions about fold state. |
| 21–22 | Blackout brightness, separate capture pacing, encrypted Remote, disk preflight, session locks and consent. | Physical pairing, Focus after extended idle, actual Finder locks, NAT, IPv6, external identity and APFS growth need a trusted guest and devices. No new inbound ports or automatic filesystem repair. |
| 23–24 | JIT ownership and allocation checks. One detached cursor texture per renderer only with HV_CURSOR_POOL=1. No guest texture or IOSurface pool. | Verify real attachment, signing variants, LiveContainer, standalone selectors, WindowServer timing, first frame and capture before enabling reuse by default. |
| 25–26 | Segmented eviction, private generation-7 plans with integrity checks, optional reserved spill. Keep plans Off for a cold start. HV_JIT_SEGMENTS=1 is the unsegmented control. | Compare sustained guest throughput, abrupt termination, full disks and the save/restore workload on device. Never restore executable addresses. |
| 27 | Single integrated dispatcher and TLB from 9b585f8 with range fixes and retained process-switch flushes. The five separate CPU comparisons are linked in the 250 log. | No speculative direct aliases. Hosted race tests do not establish real multicore guest throughput. |
| 28 | Compatibility assessment only. HV_AMX=1 still requires a successful probe and permits only SET and CLR. Checked all 4,096 encodings and synthetic #126 metadata bounds locally. | Other AMX words require validated address translation and operand sizes. Rosetta needs licensed runtime, CPU, page size, exception and restore evidence. #126 changes guest kernel metadata and lacks validated guest graphics output. No new Rosetta or guest OpenGL support. |

## Development log for 251–263

Build 250 at 7ee9e4b is the rollback release. The new target is a fresh guest. Existing installations, disks and saves must stay intact. Do not load a snapshot from a different engine. Each change maps to the corresponding engine stage in ci/idream-stages, starting with number 20. Reconstruct 250 for comparisons.

**251 · 25–28.** Integrated the full BlkDev9 9b585f8 core with matching JIT regions, entry assembly, GIC and the spill range fix. Retained 250’s two slot representations, bounds, wait gate, snapshot file safety and all baseline tests. The denser block layout now occupies 72 bytes. Keep process-switch flushes mandatory. No speculative aliases. No periodic plan writer. AMX only permits the probed enable/disable pair. Start native differential, wrap and sanitized plan validation before qualifying. Revert the complete engine stage and dependents together to isolate.

**252 · 20.** Ported iDream 22fc07e with five USB ports, separate signed helper and consent, epoch reset, trackpad fallback and Pencil hover and pressure. Test the helper and its presence in both package checks. Turn native input off to remove the touchscreen. Hardware, guest permissions and Pencil feel still need device evidence.

**253 · 7, 17, 20, 25–27.** Run 50074642303 caught reuse of stale JIT reservations on the same worker and a missing thermal API. Restored the per-instance guard and thermal selection. Avoid periodic input callbacks when no fingers are down. Added a per-machine opt-in storage policy, bounded spill, checksums and VM-lifetime plan loading and saving. Disable storage to return to cold translation. Local sanitized cache suite passed. Retesting both metadata modes and restarts.

**254 · 17, 18, 26.** Ported only the first four snapshot changes from 9b585f8. Stream restore to saved runs, skip holes, reject inconsistent counts. Retain file and identity guards. Count live per-CPU progress and wrapped JIT extent correctly. Bumped to plan format 7 with entry and instruction checksum, length and private arena limits. Corruption tests and ASan/UBSan passed locally. Restore or roll back this stage as a unit.

**255 · 7, 15, 17, 18, 24.** Added optional parking, presentation archive and balloon controls. Preserve the balloon setting across save and resume. Use measured available quota, OS pressure, thermal state, JIT resident region when available and Metal bytes. Phone and tablet reserves are conservative estimates. Coalesce only local presentation, lower default priority on the CPU thread and recover after 30 s of headroom. Keep Standard and manual overrides. Drop command scratch and derivative compute states on the worker under pressure. No live guest resizing or changes to saved processor count. Hardware calibration outstanding.

**256 · 27.** ARM64 50076286014 passed 454 metadata checks, both 79-check restarts, all four segmented suites in both modes, isolated spill and native touch helper and USB checks. Original MMU test found 46 failures. Reinstated one stash-generation change per range and non-wrapping page count with the new walk-cache drops. Exercise the fallback full scan for manually seeded entries alongside the separate indexed kernel-fill test. Retesting on ARM64. Revert 251–256 together to return to 250.

[ARM64 256](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50077641335) passed the supplementary suite including 1,849 original MMU cases, both metadata and segmented modes, stream restore and phone/tablet pressure simulations. Session 50076280875 also reproduced the previous MMU failures on 253. Rerun both workflows through 259.

**257 · 12.** Add explicit NVRAM recovery on stopped local Macs with the launch lock, original header, exclusive alternate, atomic exchange and undo. Refuse saved or partial sessions and linked stores. Include the previous copy in moves. Original Mac data has not been touched. Exercise collisions, links, live machine refusal, save refusal and both generations in test_vm_lifecycle.

**258 · 11, 12.** Track local ownership only from an exclusively opened new file through uncached final validation. Allow just the catalog successor 26C62 to retire a managed 26B123 from the same local directory if size, inode, timestamps, device and single-link status still match. No adoption of imports, old files, interrupted downloads or external copies. Add the NVRAM backup to the recognized file list. Test with private disposable fixtures. Roll back 257 and 258 together.

**259 · 19.** Reviewed #87, #103, #108, #135, #190, #216 and #240. Adapted #135 (148b1f5) for an opt-in Standard live mode, debounced scene and external screen, no boot or identity changes. Serialized event 4 and stale-ack rejection. Only acknowledged geometry drives layout, zoom and input. Preserve pending and acknowledged state in this engine's snapshots. Desktop Retina and Native keep fixed sizing. Added board test for coalescing, stale ack, event type and restore. Local retry regression passed. Leave switch off on untested displays.

**260 · 21, 24.** The local presenter also renders Remote. Bypass its pressure cap while capturing. Added HV_CURSOR_POOL=1 for detached, fully rewritten BGRA glyphs only. Per-renderer one-texture limit, exact pitch, size, offset and all physical pages, retain through every completion, epoch retirement on pressure and command error. No reuse of guest views or IOSurfaces. The Metal host test delays completion with a shared event and checks changed pages, reuse and trim. Keep absent for original allocation.

**261 · 25, 27, 28.** Added a native two-thread fixture forcing 2,048 page and range races with the same ASID, alternating physical pages and write access. Verify each peer acknowledgement, block an unsafe switch override and check all 4,096 words in the AMX range. Existing two-segment wrap and per-stage native differential checks retained. No Rosetta entitlement changes or OpenGL guest-kernel patch. Prior #126 assessment and CPU benchmarks remain in the 250 log.

[Native 259](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50078956087) passed the supplementary gates including stopped NVRAM recovery, exclusive local ownership, mode acknowledgement, reconfigure and state restoration. [Session 259](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50078957258) caught a platform-specific UIView reference when compiling the display router on macOS.

**262 · 16, 22.** Implemented bounded per-session WebDAV write locks, 1 h expiry, renewal, conflicting token refusal and clearing on reset. Reject linked path components, root changes and unsafe overwrite destinations. Stage copies before rename. Enforce clipboard and location opt-ins in the host and arm guest pasteboard polling only on consent. Retest the real Unix socket with a disposable folder. The protocol is scoped to the guest, not an externally accessible server. No NAT forwarding change. Confirm Finder and removable-media behaviour on hardware.

**263 · 19, 22, 26.** Read the connected scene on UIKit and the selected layer bounds on the native host. Added external size checks. Manual Paste types when clipboard sharing is disabled. No stream probes through links, and require space reservation for a new Apple spill file. Local cache ASan/UBSan passed. Reconstruct and rerun all checks. Revert 262–263 as a pair to undo WebDAV changes or turn off sharing entirely.

**263 verification.** [Xcode 27.3 package and session tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50081034874) passed on d394087. Reconstructed d2dfc868efd0fe2f95511ab596f3bd794014beac, tree c48674299719cbed1b9b170c60af779197008644. [Independent archive audit](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50112340231) passed on ef1b12d. Downloaded the IPA and test archives independently and compared their GitHub SHA-256 digests. Local verification against another engine reconstruction passed 53 ZIP entries, 34 resource seals, ARM64, entitlements, helper package, engine stamp and rejection of three altered fixtures. Build and helper both report 263. First native job 154401559610 never acquired a runner and had no test output. Retried that same workflow at the same revision. No release until it passes.

The matched wait experiment used six sets of 240 delayed peer replies. Under thermal mode 2 the two heated trials parked 239 and 240 times, spending 12.4 and 13.9 ms of waiting thread CPU. Cool trials parked zero times and spent 622.5 and 575.1 ms. These are synthetic thread timings on a hosted Mac. None of these figures measure an iPad or iPhone battery.

**Source check and queue.** All 1,280 entries in the downloaded engine source match the local reconstruction including modes and link targets. The report archive SHA-256 matched GitHub, all compressed dependencies passed integrity checks and the package source receipt added the pinned Husk revision. Repeated the publisher's 50 session receipt checks including the launch image comparison. The second assignment for 50081036600 had no runner or steps. A new dispatch at the exact same d394087 revision acquired an ARM64 runner in [50113672466](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50113672466). Cancelled only the unassigned duplicate.

**Engine map.** The commits for 251 through 263 in order are 92e195d, a5e1478, 1300b19, 7eedd7a, d06df24, 19eb7c4, 89a0155, 3fe1db1, 1da92dd, d74f30a, ce61a2f, b5cc227 and d2dfc86. The tag identifies the wrapper. Use ci/idream-apply.sh in a clean checkout of the pinned upstream to inspect the exact commits. Pass 250 to reconstruct the prior release. Use only a matching build and disk with each save.

**Local repeat on the clean 263 reconstruction.** Ran tests/test_timer_race.py, tests/test_command_retry.sh, integration tests/test_rx_batch.py, tests/test_pvg_linear_layout.c, tests/test_bundle_path.c, review/combined230/spill_ranges.c and tests/test_trans_cache.c under address and undefined-behaviour sanitizers. Passed 600 timer races, ordered retries, RX pressure, partial rows, case rename, 4 KiB and 16 KiB spill ranges including write failure, and the cache suite. Repeated tests/test_guest_features.py against the isolated source pins and checked that the AMX implementation matches 263. The test never opens a real guest image.

**[ARM64 qualification](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50113672466/job/154517048815)** passed every step on d394087. Both metadata modes each exercised 2,048 concurrent remaps with permission and acknowledgement checks and 4,096 AMX encodings. Each 64 KiB two-segment test forced 122,112 evictions, dropped 61,056 blocks and unchained 128 exits with no full flush. Both restart paths passed 79 checks each, plus 454 JIT metadata and 1,849 MMU checks. Native and translated execution, faults, cache corruption and spill ranges passed. Metal drained 384 completions across six teardowns. All 14 blur outputs matched. Delayed cursor completion, retirement, remaps and trim passed alongside display acknowledgement and restoration. The installer cancelled and reopened at 128 MiB and 1,024 identities, rejected the extra byte and peaked at 143,081,472 bytes resident in the fixture. WebDAV lock lifecycle, clipboard denial and reset, USB reset, watchdog, delayed companion and fallback passed.

The two timer off/on pairs measured 914.8/817.0 and 881.2/967.1 ms elapsed, 871.2/768.6 and 864.1/940.8 ms process CPU. Parking helped in one pair and cost CPU in the other. It remains off by default. Hosted build logs include deprecation warnings for Metal APIs, signed/unsigned comparisons in statistics and an unused prefetch routine. No test was waived. Replayed the publisher receipt checks against all exact downloaded logs before promotion. Candidate SHA-256 is b23e1e8fcce9d6fbe3858fbeea51a989f55ea9ec9c4ecb15fa8bfec4ca5cf604.

# Henge Combined 250 · Published 17 December 2026

**[Download the verified IPA](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/idream-0.0.3-session-250/Henge-Combined-Ultimate.ipa)** · [Release and source](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-250) · [Upgrade and limitations](release/IDREAM.md) · [Public verification](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50058268441)

One public community prerelease. SHA-256 `c21599ec0ecdfc57c93dd94d925cc00ebbb1c94e0b527054bee32588132537da`. The publisher at 5e4429d checked all exact jobs, downloaded the staged assets, checked their hashes and compared the public IPA byte for byte with the tested artifact. An independent second download matched the 13,826,550-byte candidate locally. The release tag points at 88c34e475adfe8d6d4128def1a7203b9fce4ac7a, the exact integration tested. SOURCE.txt matches both engine receipts and the additional pinned Husk commit from packaging. The public engine source matched all 1,248 entries of a fresh reconstruction, including file contents, modes and link targets. All three public SHA-256 entries were checked again locally. The public source tarball includes the release tests, GPL notice, dependencies and native and audit logs.

**Scope and rollback.** The 22-item ledger below distinguishes implementation, experiments and hardware gates. Items 20 and 25–28 remain outside the IPA, with additional parts of other items held for evidence. The host checks do not establish physical device results. Resume each old save on its original build, power down macOS, back up the whole Mac folder and retain the original app. If reverting, shut down the current guest first and use a compatible backup with its matching build. Never load a saved RAM image against a different engine or disk.

# Development after 231

Based on main db34150. The public 231 IPA and SOURCE.txt matched the handoff digest, reconstructed commit and tree. All 55 branch pins and 175 PR heads matched the audit. iDream v0.0.4 remains latest. Checked 231 package, session, native, audit, publisher and isolated timer logs. The release trigger remains unchanged. Each numbered patch is independently identified by the matching tree in ci/idream-stages in application order. To roll back a development patch revert its engine commit, regenerate the series and verify dependent stages. Pass 230 or 231 to ci/idream-apply.sh for an unchanged baseline.

**Baseline** — No physical device or installed guest attached. Build 227 rendered Safari with Auto-adapt off at four CPUs and 8,248 or 12,288 MiB. Two CPUs and 15,416 MiB confounded two variables. Preserve the original. On a disposable clone vary one factor at a time, check a local page, network page, scroll, switch tabs, save and resume. The reported 20 points in 40 minutes lacks matched controls. Record device, guest, display, brightness, charging, LPM, CPU time, wakeups, frame count, pressure, thermal transitions and battery before and after equal desktop, browsing, Remote, blackout and locked/saved intervals. Hosted WebKit and WFI results cannot quantify battery savings.

## Development log

7. Adapted review/combined230/idle.patch (#197, Hartl) after git apply --check. Engine 11532f0. Only an enabled HV_IDLE_TIMER=1 override with Battery or Automatic plus LPM enables parking. Standard remains the control. A 50 ms watchdog supplements WFI's separate 10 ms maximum, interrupt and timer paths. Disable by removing the key. python3 tests/test_timer_race.py passed 600 forced publication, wake and stop interleavings under ASan/UBSan. Native lifecycle and matched CPU reporting added. Physical audio, pending I/O, deadline changes, guest time and Remote during parking remain unproven.

[ARM64 timer run](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50051672129) passed on 36aae01. Off/on wall ms 924/915 and 883/838, process CPU ms 900/859 and 875/849. Both on runs parked 39 times, sustained work resumed. Too few samples for an efficiency claim.

8. Stage 2 adapts sundf #241 and the final-row rule in #137 to the existing XR renderer. Guarded arithmetic, ordered upload and copy-back, remapped parent lookup and scratch reuse. ASan/UBSan layout tests passed locally. Guest icon and alias checks outstanding. Revert stage 2 with dependent renderer patches if needed.

9. Stage 3 adapts sundf #242. Check dimensions and multiply overflow, bound per-object variants and restore the base state. Added decoder and shadow output checks to native CI. Desktop transparency, bandwidth and compiler cost unmeasured. Revert stage 3 to remove variants.

10. Stage 4 adapts review/blkdev9/command-retry.patch. Reserve the worker copy before effects, cool down to one attempt per 63 polls, compact legacy commands in place. bash tests/test_command_retry.sh passed ASan/UBSan with wrap, 20,005 failed polls and dependent recovery. Permanent exhaustion leaves the command pending. Real device OOM still needs testing. Revert stage 4 for the old path.

11. Stage 5 adds uncached final-path validation to Installer and RestoreImageValidation after exclusive promotion. Added three ownership and reopen assertions to test-install-safety. No deletion or migration of existing files. Old copies without provenance, cloud provider, 128 MiB cancellation and removal during I/O remain unresolved. Revert stage 5 to remove the second pass.

12. Stage 6 ports #232 header snapshot and bounded names to iDream and releases sticky keys on interruption. ASan exposed the old 17-byte literal read as 18 in test_dt_fixup. Padded the fixture and passed the entire sanitized suite including wrapped offset and short header. Keep existing scanner join. No NVRAM edits without stopped-state and backup recovery proof. Revert stage 6 together with its tests.

13. Stage 7 adds user-requested Shared discovery, import without overwriting a same-name app, scoped metadata and case lookup. ASan/UBSan test_bundle_path passed. App homes and process directory untouched. External media and translated relative I/O need device validation. Remove stage 7 to restore original discovery.

14. Stage 8 adds a physical wheel switch, serializes microphone permission and route callbacks and prevents delayed reactivation. Reviewed #191, #209, #216, #217 and #236. Keep existing pointer routing until external scaling is verified. Bluetooth, route changes and revocation require hardware. Revert stage 8 or keep wheel enabled.

15. Stage 9 limits the #152/#188 archive approach to native presentation. Explicit HV_PVG_ARCHIVE=1 only. Key includes OS, device, source and layout, 8 MiB cache budget, regular compilation fallback. Guest pipelines excluded. Remove the key for rollback. Cold/warm device timings and invalidation remain open.

16. Stage 10 adapts #176 RX batching alone. Keep the existing drawable cooldown and socket defaults. Added Guest access switches for local helper, clipboard, location, Bonjour, microphone and camera. Default off at next boot. Delay late camera permission callbacks and reduce polling without a helper. tests/test_rx_batch.py exercises partial, empty and wrapped queues. Real DNS, multicast, WebDAV and reconnect overhead require a live guest. Revert stage 10 for old network code.

## Integrated test candidate 249

Reconstructed 7874658555c7c61756ae1eace3101498f1e73b6e, tree 84eaa91926987ae6c5e55ee96877a8913e1da855. Verify with ci/idream-apply.sh, then the ARM64 session and native workflows. The [235 session suite](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50052251086/job/154301404512) passed for 7–10 only. No production receipt transferred.

17. Stages 11 and 18 add 30 seconds of recovery hysteresis to thermal wait policy, measure available app memory, Metal allocation, translated code occupancy and pressure on the existing telemetry tick. No guest resizing or automatic CPU changes. JIT occupancy is not physical commitment. Validate sustained pacing and QoS on the two devices before changing them. Revert 11 and 18 to remove the hold and telemetry.

18. Stage 12 implements bounded automatic relief with HV_BALLOON=0 and HV_AUTO_RELIEF=1 only. 64 MiB increments require guest acknowledgement, cap at one sixteenth of RAM and 256/512 MiB, abandon at 15 seconds without progress and wait 60 seconds for recovery. Keep both keys absent on ordinary Macs. Production snapshots already separate packing, writing and waiting and have no translation dump. Device balloon and GPU pressure recovery unverified.

19. Stage 13 keeps saved guest dimensions, resets host contacts on resize and cancellation, and bounds transient empty layouts. Do not adopt #240 reboot semantics. Mode acknowledgements, external monitor coordinates and Duo hardware remain open. Revert 13 for previous gesture handling.

20. Separate [five-port experiment](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50053941853) compares iDream bb78655 and BlkDev9 9b585f8. The first run exposed three- versus four-argument sharing, a missing signature gate and different mouse wheel APIs. Retest with matching APIs plus the complete fork suite. An enlarged HvXhci changes host/snapshot.c's fingerprint and serialized ranges. Keep the four-port controller until migration, guest companion and Pencil tests pass.

21. Stage 14 avoids overriding a manual brightness adjustment during blackout. Exercise encrypted Remote, click, generation and standby tests in idream-session. No Focus unlock or physical reconnect claims. Revert stage 14 to restore unconditional brightness reset.

22. Stage 15 adds stopped-save, checksum, table range, overlapping partition and media checks before growth. Removes the pre-commit recovery wipe. No automatic filesystem changes, repair or inbound port. Real SSD loss, WebDAV lock continuity, NAT and IPv6 remain unverified. Keep a verified backup and avoid expansion until hardware testing. Revert stage 15 to isolate.

23. Stage 16 reserves standalone JIT ownership under the VM lifecycle lock before modifying mappings. test-tl-glue, sample builds and native JIT checks in CI. Window selectors, LiveContainer and entitlement variants need device evidence. Revert stage 16 as a unit with test stubs.

24. Stage 17 makes fallback frame and cursor allocations fail without replacing valid data. No pooling or asynchronous alias reuse until Metal lifetime and first-frame tests cover guest remapping on hardware. Revert stage 17 for the previous allocation path.

25. BlkDev9 9b585f8 two-segment 32 KiB wrap test passed in the [isolated run](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50053941853/job/154307204856). Integration held for concurrent invalidation and compatibility of the changed CPU and device state. Keep the 231 translator.

26. The same isolated job passed per-machine and spill experiments with the fork's plan format and sanitizers. No spill enabled, no raw executable restore. Pairing and interrupted writes during a real save still need proof.

27. #157, #186, #196, #218 and #250 remain independent alternatives. Native JIT, memory, MMU and exception fixtures passed on the isolated fork. ASID reuse and concurrent remap ordering are not established. Retain current process-switch flushes and no direct aliases.

28. AMX, Rosetta and guest OpenGL #126 remain separate from standalone graphics. Keep the current feature set pending guest feature, page-size, fault and snapshot compatibility. The standalone loader and host Remote HEVC cannot establish guest support.

**250 · Restore failure correction.** The compiler rejected a byte count passed to free in the cursor restore path in [249](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50054520238). Release the allocated copy, check pitch and reject empty dimensions before allocating. The supplemental test runner also needs the package runner’s executable script permissions for restore. Repeat all tests, including the production shadow pipeline selector in place of a direct Metal dispatch outside the guest path. The original 1,024-thread dispatch exceeded the host’s 576-thread pipeline limit in [235](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50052257020).

## Integration evidence for 250

The [session job](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50055264852/job/154311744489) passed against 88c34e4 on ARM64. Two independent clean reconstructions at 6c70d83 produced engine a7bfa4e06365d5f46b98c0e453675729025aec9f, tree edfb8c80822d0369e86f6da3e6dc9a8c3fe6250f and count 250. Historical runs reconstructed 75f050a (230) and c815acc (231). The following IDs are engine commits after applying the series. Use the same base and wrapper for rollback tests, never reverse a patch against a running or suspended Mac.

| Items | Engine revisions in item order | Evidence |
|---|---|---|
| 7–10 | 11532f0, 93308bb, a2066a4, 3f56694 | 12 power cycles, three failed boots and a save round trip. The hosted WebKit suite passed 35 draws and 35 compute reads, 16 two-writer handoffs and 12 synchronized cases. Replay drained at 7.96 µs per submit on this runner. |
| 11–13 | e2d1111, 4db1dce, 10cc719 | 22 IPSW, 36 cache and ownership and 26 ranged download checks. Reopen, failure and isolation assertions passed separately. No cleanup authorized by ambiguous ownership. |
| 14–16 | 7fbb420, 6c01eff, bb372e0 | Input routing, 268 Sill checks and Remote PCM isolation passed. RX ring tests passed under sanitizers. Device permission, route and archive timings still open. |
| 17–19 | ccd1307 plus 7874658, ee7a66b, 5d64c94 | 17 power states, five counter checks, pressure acknowledgement, cap, stall, recovery, Desktop Retina, display routing and external screen plan passed. |
| 21–24 | 517ad27, a29531a, b94311d, 353883e plus a7bfa4e | Remote identity, tamper, replay, click and loopback, HEVC red pixel, 123 storage, 32 external target and 301 Mac and memory checks passed. |

[Native diagnostic run](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50055812367) passed all 14 blur comparisons with 23,040 channels each and zero mismatches. A 27-tap pipeline went from 384 to 1,024 threads in 54.8 ms on first selection. This includes driver compilation. The 16-way JIT ownership test passed twice. Off/on WFI wall time in ms was 1025/833 and 987/937. CPU ms was 578/598 and 884/905. The two CPU comparisons went in the opposite direction to 232, hence parking stays opt-in. A separate Swift disk fixture imported unrelated UI dependencies and failed to compile. Repeat with the exact production growth code, actual drive safety and volume capacity method and disposable images. This run does not qualify for release.

[Original helper comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50054520085) passed five-port contacts, reset and watchdog on the iDream lab branch. The fork timed out when a 250 ms idle poll consumed most of a 300 ms absent interval. Experiment 148d6c5 serves an outstanding command before parking, keeps the original deadline, and runs pinned CPU test suites independently. To roll back experiments omit the separate labs workflow. They make no changes to the shipped engine.

**Installer and guest compatibility checks.** [Boundary run](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50056407749) passed cancelled promotion, subsequent validation at exactly 128 MiB and 1,024 identities, and rejection at one extra byte. Maximum resident size 143,147,008 bytes on this synthetic XML case. The native parser finishes even after cancellation, but the request cannot report success. Other plist structures, cloud files and device memory pressure can differ. Synthetic GPT growth passed two header and table CRCs and retained both recovery copies. Header, table, overlap, shrink and misalignment failures left all bytes unchanged. Real media removal during a write still requires recovery testing. The run was rejected for a non-executable upstream symbol script. Restored the same permission as the iOS job in 65f75b3.

For 27, running tests/test_translation_race.py from 0e6f01b locally passed deterministic publication, flags, generation and reuse. That test substitutes emission and platform helpers. For 28, run python3 tests/test_guest_features.py LEVIIDEV_CHECKOUT BLKDEV9_CHECKOUT with the PR and branch objects available. The Linux sanitizer run passed the 4,096-word AMX filter (9b585f8), and truncated, undersized, repeat and boundary checks on synthetic GL metadata (20e5530). Only SET and CLR are copyable. The fork cannot directly execute guest-address AMX memory operations. #126 changes the in-memory guest driver personality, so a synthetic success cannot justify turning this on. Rosetta ordering, 4 KiB pages and saved state would need real guest execution and fault comparisons. No guest firmware was used or patched.

**Full [native qualification](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50056855842/job/154317218059)** on 65f75b3 passed every step against the same a7bfa4e engine and edfb8c8 tree. The earlier chmod correction had dirtied the JIT test diff in [the initial native run](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50055268474), so apply permissions only when building restore and the standalone shim, after checking both test-only patches. All 231 JIT checks passed, including compact and standard reinitialization. Additional evidence from the successful job follows.

* 600 forced timer interleavings. Off/on wall ms 878/911 and 889/943, CPU ms 873/826 and 849/927. Both enabled trials returned to sustained work. 16 contenders gave one mapping owner and VM reuse was rejected after the claim in both tests.
* Native Metal drained 384 completions over six shutdowns. The partial final row test kept all BGRA bytes and padding through two mappings. All 322,560 blur channel values matched. Ring wrap and dependency checks passed. Screen archive off/create/reopen/off passed with a 26,913-byte file. Setup took 705.4/5.6/0.9 ms in order. The first path also warms driver caches, so this is no estimate of disk-cache savings.
* RX backpressure, bundle paths, device-tree sanitizers, standalone sample output and exit status, GPT checks and installer limits passed again. Peak RSS was 143,048,704 bytes for this particular manifest. This measures validator process memory, not a complete restore.
* Rechecked all publisher session receipts, including byte equality of the 1280×832 launch image, against the downloaded session archive. Checked native log receipts from the exact job independently.

## Archive qualification

[Build 250](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50055264852) passed both jobs, with ARM64 Xcode 27.3 and iPhoneOS SDK 27.3. [Independent audit](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50057752258) at c314279 verified SHA-256 of each stored archive, both engine receipts, source tarball, bundle identifiers and version, SDK, privacy descriptions, resource seals and ARM64 binaries. Strict deep signature validation passed on macOS. The IPA is 13,826,550 bytes, SHA-256 c21599ec0ecdfc57c93dd94d925cc00ebbb1c94e0b527054bee32588132537da. A separate local comparison against a newly reconstructed source archive confirmed the stamp, entitlements, 52 ZIP entries and 33 resource seals. Both auditors rejected the three mutated archives. The app targets 17.0, JIT helper 26.0 and framework 17.4. These deployment settings allow 27.2.1. Signing, entitlement availability and actual device execution remain unmeasured.

For the device-only gates use [the hardware protocol](release/DEVICE-VALIDATION.md) on physical targets with a disposable licensed guest. Keep the current signed installation and original Mac folder backed up. Repeat the reported working build 227 settings on the M4 first. No device battery, temperature, iCloud, Focus, guest Safari or hardware decoder result is inferred from hosted tests. No personal device or guest was accessed.

The wrapper stores a git-format-patch mailbox. Its context lines intentionally preserve patch prefixes and Makefile indentation. The reconstructed engine and all changes outside the mailbox pass git diff --check.

**[Isolated ARM64 results](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50055402827)** at 148d6c5 passed every step. The fork and iDream experiments passed the original helper setup deadlines, delayed retry and fallback, hot-plug, overflow, reset and watchdog checks. A licensed guest and physical Pencil are still required to qualify port coexistence. Fork JIT wrap, exceptions, per-machine choices and spill sanitizers passed. No experimental fork objects are linked into Combined.

[CPU measurements](review/combined230/cpu-250.tsv) give five-run medians in milliseconds after warmup for the JIT, memory, MMU and exception binaries for each of #157, #186, #196, #218 and #250 and its pinned base. All 40 combinations passed. These are suite timings including process launch. In particular, the JIT suites for #186 and #196 add eviction work that the original suites lack. Comparing their totals directly would misstate guest throughput. #196 also passed deterministic publication. None establishes sustained guest gains or safe concurrent mapping changes. Keep existing translation and snapshot behaviour until same-workload guest, concurrent remap, ASID and fault checks pass.

# Henge Combined 231 · 17 December 2026

[User guide and source attribution](release/BUILD-231.md) · [ARM64 build and tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50042248676) · [Original six items](review/combined230/remaining.md)

**Scope.** Items 1–6 cover GPU cleanup, startup overrides, power and memory feedback, regression and timing checks, restore preflight and removal of an unsupported display event. No new translation strategy, idle timer, clock experiment, automatic guest RAM increase or guest upgrade. No user files deleted. The first unshipped test pass in run 50041551822 completed the ARM64 tests. Its queued packaging was cancelled after the SSD retry and CPU details changes.

**Source.** Wrapper f70d4d3d8459d9fb06fefc31e8e9027e70bd96e5 reconstructs engine c815accf5e6d5352d5fbe52872d4e2583f15b5bb with tree 47f9bd593aafd3044509e25ec98b97764851c8ff. The 231 patch applies after the exact 230 tree. A clean reconstruction reproduced both hashes. The script checks the CPU core, snapshot implementation, native layer, Remote, display and the exact reviewed DeleteTask change. The old comparison workflows request 230 explicitly. Rechecked the four upstream HEADs, including Leviidev 86c81d0, BlkDev9 9b585f8, iDream 6082c3e and henge- ce35c30. PR #250 still pointed to ba06f2a and remains separate.

**Local checks.** Swift parsing, ARM64 assembly, 29 tuning checks, 17 startup decisions with the emitted environment, 5 counter cases, 12 battery combinations, 19 JIT cache cases and 8 interrupted download decisions passed. The C tests passed 22 synthetic archive checks and 33 surface checks under address and undefined behaviour sanitizers. Mapper completion and 352×352 and 704×352 XR layout tests passed. The extra JIT availability test initially omitted the low-limit flag in its extracted C harness. The [test-only fix](tests/jit-availability-231.patch) uses the actual declaration and getter and verifies the reset on prewarm. All five local cases passed. The app allocator is unchanged.

**ARM64 session tests.** The [Xcode 27.3 job](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50042248676/job/154267162659) passed. Results include 123 storage safety, 301 memory, 32 external target, 268 input, 36 restore cache/ownership, 26 download and 22 archive checks. All three loop exits matched native execution with the existing optimization on and off. Device-tree teardown, 12 VM power cycles, 3 simulated failed boots and suspend/resume passed. All five DeleteTask fixtures preserved the neighbouring task, and 35 WebKit draws and 35 compute reads matched the reference. Both XR tile sizes, 16 overlapping writes, 8 SwiftUI launch renders, encrypted Remote loopback and HEVC decode passed. The runner measured 7.79 µs per empty submit through GPU completion over 20,000 submits. This measurement covers replay overhead on that runner only.

**Additional ARM64 checks.** [Run 50043138169](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50043138169) passed on the same engine tree. All five sample programs targeted macOS with an iOS parent SDK and the disk image verified. The run passed 454 JIT metadata checks, 79 reinitialization checks in each of two modes, five availability cases, network advice and six GPU teardown cycles with 384 completions. In addition to the missing test state described above, the original network fixture expected Chinese prompts after [iDream translated them](https://github.com/JacobSalih/iDream/commit/fc5562c3a0d7847a3ed1869005b572023e551031). The [updated assertions](tests/jit-advice-231.patch) check the English text and exact retry counts. Production sources remained unchanged. Reproduce these checks with the [supplementary workflow](.github/workflows/231-native.yml), which applies the two test patches.

**Distribution.** The [device job](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50042248676/job/154267162062) used Xcode 27.2 and the iOS 27.2 SDK. The [independent audit](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50046327745) matched the three stored artifacts to their digests and verified 52 ZIP entries, 33 resource seals, build stamp, architecture, entitlements, source identity and 231 app and helper versions. IPA SHA-256 is `28765b66a520903185cfd0ebe257710b2b2a636914dc8cb08b3f85358dfef163`. The [prerelease](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-231) is public. The first publishing attempt stopped before release because the CLI rejected terminal colours in a raw log. After switching to the complete log archive, [the release job](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50046571448) verified all receipts and downloaded the public IPA again. All 13,789,240 bytes matched the tested Actions artifact. No rebuild or test waiver was needed.

**Device limits.** No physical iPad or Duo tests in this run. Verify cold boot, resume, sustained Safari scrolling, external drive reconnect, 27.3 installation on a disposable Mac, Bluetooth input and temperature on hardware. Keep the reported working M4 settings. Measure matched workloads and screen brightness before attributing any change to power policy. This release does not establish an iCloud sign-in fix or a battery savings estimate.

## Historical work

# Build 230 gap audit · 17 December 2026

[28 ranked changes, validation limits and commands](review/combined230/remaining.md) · [175 PR heads](review/combined230/pr-coverage.tsv) · [File inventory](review/combined230/engines.tsv)

This audit used the 230 tree. The JIT loop check already defaults on in that engine. BlkDev9's guest panic report cannot be attributed to Combined from the available evidence. Reproduced a shifted GPU delete-task ID, missing texture copy cases and a stale file override. Tested the ID expression and isolated Swift adaptation. The native timer and cache results below remain separate. [Xcode 27](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50038590634) subsequently passed the native loop and task deletion comparison. Two redundant audit jobs failed to acquire a runner, including [standard macOS](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50038885921).

# Upstream review · 17 December 2026

[Decisions and test evidence](review/combined230/README.md) · [BlkDev9](review/combined230/blkdev9.md) · [iDream](review/combined230/idream.md) · [Release audit](review/combined230/releases.md)

Build 230 was the published app at review time. Reviewed BlkDev9 9b585f8, iDream 6082c3e, all five release records and the four published IPAs against the reconstructed engine below. The [ARM64 comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50035171260) preserved eight upstream failures in 60 targets. Combined and BlkDev9 passed their suites. [Separate Xcode 27.3 tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50036316707) passed for an isolated Combined idle timer and fork cache fixes.

Next, trial the timer in Battery mode and validate installer replacement before deleting superseded managed copies. The storage migration reproduced data loss in temporary folders. Keep VM storage and backups independent. No user files were deleted. The review patches are outside the release build. Physical power savings, guest rendering and Apple Account sign-in remain unverified on a new build.

# Combined 230 · 16 December 2026

[ARM64 package and regression workflow](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49746356049) · [Upgrade and signing](release/IDREAM.md) · [iDream change inventory](review/idream89/README.md) · [Power policy and input changes](review/blkdev9/README.md)

Wrapper e162dceeec3b02ca29908c065b8c991ab422aa28 reconstructs engine 75f050accbf679dd63c907d261310d5e8292ee11 with tree 0334a72f46e43b2ada804a69b23314153b38ab13. The base remains JacobSalih/iDream 6c70d830263d7501013c809c4f2661c66c26ddab. After applying 229 the build checks the exact five-file diff for the iDream 89 adaptation. The display shader and CPU engine stay pinned.

On Xcode 27.2 the session job passed 19 cache and eight simulated download decisions, 17 power states, five CPU counter cases, 268 input checks, 301 guest memory checks, 123 storage checks, Desktop Retina, launch artwork, manual and automatic resume, encrypted Remote loopback, HEVC decode, guest CPU and VM lifecycle, hosted WebKit and synchronized Metal surface tests. These checks do not establish battery or temperature improvement, native iCloud login, real network recovery, guest Safari or Anki rendering on this IPA. Keep the reported working M4 memory and CPU settings. Resume any previous save and shut down macOS in the old build before updating.

[Independent artifact audit](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49748681941) passed. The three Actions archives matched GitHub digests. The ARM64 app and JIT helper are stamped 230 on iPhoneOS 27.2. The audit verified 52 ZIP entries, 33 resource seals, entitlements, source receipts and the package checksum. IPA SHA-256 is `f7c837e67c10b43823e9b0d38fef261086a3d19472942ad389c81dfd6c903fa5`. The release job verifies the public download against the original IPA.

## Previous investigations

## Safari on the M4 iPad · working configurations on build 227

**The user confirmed visible pages with 4 vCPUs at both 8,248 MiB and 12,288 MiB on build 227.** Keep this working installation and its per-Mac settings. The earlier 228 prerelease addresses separate controlled renderer failures. Its effectiveness on the iPad is still unknown.

[Previous investigation](review/status-session-227.md) · [Build and tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49439789434) · [Installation, licensing and rebuild instructions](README.md)

## iDream main and v0.0.4 · 16 December 2026

[Build 89 comparison and isolated port](review/idream89/README.md). Upstream main passed its IPA build on a different source tree from v0.0.4. The Combined 229 adaptation passed 27 portable policy checks. The subsequent Combined build is tracked above. Real address reservation on iPad and interrupted downloads remain device checks.

## Anki in the virtual Mac · 15 December 2026

The user reported a black Anki window with the macOS menu bar still visible, then confirmed Anki was working. The installed Anki version, recovery step and behaviour on a subsequent normal launch are unconfirmed. No Henge graphics or VM settings were changed for this report.

If it recurs, quit Anki and hold Shift while opening it. [Anki 26.11](https://github.com/ankitects/anki/blob/3bd448040c3dd432134fa2e0284dd9a703b0b726/qt/aqt/__init__.py#L728-L736) selects software rendering in safe mode. That mode also skips add-ons and automatic sync, so a successful launch alone cannot isolate the cause. If only safe mode works, try [Anki → Preferences → Video driver → Software](https://docs.ankiweb.net/manual/platform/mac/display-issues) and reopen normally to check whether the window stays visible with add-ons enabled.

## BlkDev9 review and independent integration · 15 December 2026

[Complete review and reproduction](review/blkdev9/README.md) · [Development source](https://github.com/stride-praline-2f-ai/Henge-Combined/commit/f384b56f8e5ba242c321886be9eaf5af52f50028) · [ARM64 build and validation](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49584675865)

Reviewed both branches, all nine PR heads and the 65 commits since the prior fork pin. BlkDev9 at 5967317 matched newer iDream across all 26 core files. The new 888eb2a revision changed five of those files and moved the disk cache from format 5 to 6. Repeated the portable checks at that revision. The device-tree test suite passed under sanitizers after padding an undersized test fixture. The active release base remains iDream 212. The [inventory](review/blkdev9/files.tsv) compares 1,560 paths including reconstructed 129 and 228. No evidence establishes a fix for the native iCloud error.

Development build 229 adds a startup power policy, aligns the idle spin setting with its actual default, logs CPU and wakeup deltas at the existing interval, and corrects staggered right-click placement. Automatic follows iOS Low Power Mode at startup. Existing henge-env.txt settings retain precedence. The session suite passed on ARM64 with Xcode and iPhoneOS SDK 27.2, including 268 input checks, delayed CPU acknowledgements, memory, storage, manual and automatic resume, Remote and both WebKit geometries. No measurements on the user's device establish power savings, real guest Safari behaviour or login success on this candidate.

The internal 229 package completed successfully. [Independent artifact checks](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49589139579) verified all three stored archive digests, matched the IPA to the original build checksum, checked 52 entries and 33 resource seals, and rejected three altered samples. The [report](review/blkdev9/README.md#internal-package-integrity) records the IPA checksum and exact source. The public release stays at 228. For a device comparison, retain the working per-Mac settings and compare identical workloads and brightness with and without the power policy. No energy result has been inferred from CPU tests.

The isolated [idle timer](https://github.com/stride-praline-2f-ai/Henge-Combined/commit/4146332a7938ae4c41e041fdfe6c8214a7a732ba), [GPU allocation recovery](review/blkdev9/command-retry.patch) and [newer iDream native touch repair](review/blkdev9/idream-native-touch.patch) are separate from 229. The [revised ARM64 timer job](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49585643606) passed in both modes. The GPU retry passed two sanitized ring tests with synthetic failures. Native touch received a callback compilation and resource staging test on the newer source. These are separate levels of evidence. None measures a device workload. The fork cache library passed synthetic round trips, but a full 256 MiB arena added about 300 MiB to the Linux test process's peak during saving. That is a reason to evaluate memory pressure alongside speed.

## Guest Apple Account sign-in on build 227

The user clarified that `iCloud_unsupported_device` appeared in **System Settings inside the virtual Mac**. The previous attribution to iDream's memory entitlement screen was incorrect. This is a native guest sign-in failure. The iPad app's memory permission is unrelated.

The attached host logs cover three macOS 27.2 (26B123) boots. All three initialized the guest account compatibility code. Neither log contains the reported error string, an Apple authentication response or a timestamp for the failure. The guest serial, board serial and network address differ between boots one and two and stay consistent between boots two and three. The boot ECID is unchanged. The logs cannot establish whether settings were changed, another VM was opened, or whether this affected sign-in. No identifiers or account data are reproduced here.

The account handling code in 227 matches iDream build 212. The change from 227 to 228 is limited to the Metal renderer. Neither that update nor the battery profile is a demonstrated fix. [Upstream issue 1](https://github.com/JacobSalih/iDream/issues/1) concerns a different verification message on the same macOS build. [Upstream issue 5](https://github.com/JacobSalih/iDream/issues/5) concerns sign-out after a previously successful login. Neither establishes the cause of this error. Preserve VM identity and account state. See [Apple's documented VM support](https://developer.apple.com/documentation/virtualization/using-icloud-with-macos-virtual-machines) and [access options](README.md#apple-account-and-memory-settings).

## Battery drain on the M4 iPad

The user reported a drop of 20 percentage points in 40 minutes, equivalent to about 30 points per hour over that interval. The short 12 GB log has 14 performance intervals totalling 142.90 seconds, 4,009 GPU frame updates, a peak interval averaging 48.7 updates per second and nominal thermal readings throughout. It contains no battery or power samples. It cannot establish where the energy went over 40 minutes.

[Optional profile and rollback](README.md#battery-profile-for-existing-installs) for 227 and 228. The 12 GB run used `HV_HZ=60`, `HV_WFI_SPIN=20`, `HV_SYNC_WAIT=2`. The iOS settings view displays idle boost as off for an unset preference while the engine selects a 20 μs spin window. The file sets 30 Hz and zero spin explicitly. Mode 1 permits the existing acknowledgement wait after 64 spins even at nominal temperature, retaining the completion check, timeout and wake path. The guest refresh mode is a request, not a hard cap on all GPU work. No changes to the installed IPA or guest are required.

The Swift loader is identical in 227 and 228. On Linux with Swift 6.0.3 the 17 existing tuning checks passed. The profile was applied twice and removed for 12 combinations of saved refresh and idle preferences, with the other engine settings and preferences intact. The same tests passed with the iOS conditional branches selected in a temporary copy. This tests configuration behaviour, not iOS hardware. The next native session workflow also runs the existing delayed-acknowledgement benchmark. A fair device comparison needs the same workload, screen brightness and duration. Keep the profile opt-in until physical power and responsiveness have been compared.

## Same-app comparison on the M4 iPad

All three guest boots used **227** (`82a6deb1e2ae063bd459fe0701ac75fa0a4f082a`), the same virtual Mac identity, macOS 27.2, 2752 × 2064 without Retina or Desktop mode, RGBA16Float, manual RAM, backing mode 1 and 1536 MiB JIT. The first two boots were in one app launch. The 12 GB result came from a separate app launch with matching tuning settings. All 508 and 264 native log lines respectively also occur in the corresponding app logs after excluding previous-session blocks. The user supplied the visual results.

| Safari | Guest RAM | vCPUs | Snapshot time in this run | Last XR views / stores / bindings |
| --- | ---: | ---: | --- | --- |
| Blank | 15,416 MiB | 2 | 25.77 s | 5 / 3 / 15 |
| Pages visible | 8,248 MiB | 4 | 5.98 s and 5.27 s | 8 / 4 / 32 |
| Pages visible | 12,288 MiB | 4 | No completed save logged | 7 / 4 / 30 |

All three boots reported zero failed Metal submissions and nominal thermal states at the reporting intervals (24, 12 and 14 performance samples respectively). The 12 GB run logged 36,000 submissions and 218,714 draws at the last periodic report. This short run does not establish sustained thermal performance. The user did not have to install 228 for pages to work.

The second boot used **8,248 MiB** (8.05 GB in the settings formatter). The 8 GB shortcut sets 8,192 MiB. Keep Auto-adapt off since it selects all detected RAM. The source persists manual changes per Mac and freezes effective settings on manual override. Do not migrate saved machines or change the working configuration to conduct an experiment.

Increasing RAM from 8,248 to 12,288 MiB with four vCPUs preserved visible pages. Neither working RAM size was tested with two vCPUs in these reports. The blank run used both more RAM and fewer vCPUs, leaving their individual effects unresolved. The first allocation matched host physical RAM, which triggers the high-risk warning in `GuestRAMBudget`. Virtual allocation does not establish physical exhaustion. No jetsam termination is shown. The second save contained fewer pages with data, so the timing difference is descriptive only. There is no basis for claiming a universal default, a thermal improvement or a fix from installing 228. No further logs are needed.

The first boot recorded paired format 550 views at 352 × 352 (row bytes 1536 and 512) and 704 × 352 (2816 and 768). All three boots show no paired copies or surface blits. These aggregate counts cannot identify specific page contents. The new two-task case exercises the wide geometry with synthetic offsets, aliases and submission order.

The new `tests/test_web_guest_ram.sh` uses the actual RAM lookup and surface list routines shared by 227 and 228. AddressSanitizer and UndefinedBehaviorSanitizer passed on both revisions at 8,192, 8,248, 12,288 and 15,416 MiB, including physical addresses on either side of 16 GiB where accessible. The test uses sparse virtual memory and checks distinct pages and bounds. It does not simulate memory pressure or guest processes. The layout sanitizer tests passed both tile sizes, including opacity, short rows and padding. The mapper lifetime and 33 surface page checks passed.

[Xcode 27](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49574850526) and [macOS 26](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49575397614) ran both geometries on 227. The historical control failed at both sizes, with 123,904 and 247,808 guest opacity errors respectively on the final render. Both 228 jobs were cancelled before running. The new wide case remains unverified on 228. These synthetic tests do not establish the cause of any on-device symptom.

## Build 228 release verification

The public release and the build-specific download returned identical bytes. Both the app and JIT helper specify 228. The app identifies `59375e8268ca` and contains the new refresh reporting code. The checksum matches the release manifest. GitHub titles and the README now lead with the build number, since the IPA filenames are identical across releases. The app version appears above Diagnostic Logs in Settings. Keep the cause open pending isolated evidence. The hosted runner has no access to the affected guest or iPad.

[ARM64 SDK comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49573861781) compiled eight iPhoneOS objects at 212, 222 and 228. Holding source fixed, each object's unlinked Mach-O `__text` section matched between SDKs 27.1 and 27.2. Holding SDK fixed, the six CPU, memory and JIT objects matched across the three builds. These comparisons exclude linked data, driver behaviour and runtime changes. iDream main through `c7b8446afe24f803615ab24bf22c35e2aab5ad40` adds no newer Metal renderer fix.

## Revisions

| Component | Revision |
| --- | --- |
| Integration | `b5bf531d621591a44bddac7f2800dfed6b4c50cb` |
| Reconstructed iDream | `59375e8268ca154a52654a07173c31686e600284` |
| Effective source tree | `88b34c1942f075433a5c49838949b7d23e93238e` |
| Desktop reference from henge- | `380d80766f4f86841656609ce09a28c0f0b7a024` |
| Official iDream 0.0.3 build 212 | `6c70d830263d7501013c809c4f2661c66c26ddab` |
| Husk | `a1c8039673101202e96566110d407ff9408cd3a1` |
| StosSign | `01dd7bc4f5084ade9e2ebbc7e338dc2e3f454d77` |
| StikJIT | `32287268fa5824f9edce4cb359f5833ce0cf7b00` |
| Henge plane layout and directory reference | `6f8d90a284da9ae48cd06721e6998be130873606` |
| Henge page lists | `9bedbd9cdbd4da2352b45d0128dda404fff6b572` |
| Henge unmap fence | `51e102dc76c0e476c83588ad941c2c85499b9ba2` |

## Earlier 227 boot before the settings change

An earlier 227 session booted from cold at 2752 × 2064 with Desktop and Retina off. At pause it had six paired format 550 views, five stores and 30 shader bindings. It reported zero early handoffs, split stores, surface blits, paired copies and native fallbacks. This run did not exercise the paired-copy repair in build 227. The separate 1085 × 701 plane 1 format 30 texture is RG8. Its owner is unknown. The counts cover all processes. The previous session embedded at the top of the log is excluded.

All 129 DNS requests received responses. That leaves transport, page execution, guest process failures and final composition open. The successful JIT self-test and zero reported Metal failures cannot establish whether a page remained visible. No raw device logs are included.

## What changed

* A cached mapped texture can keep its object number and descriptor address after the guest replaces the mapping at that address. The renderer checks the mapping ID before reusing that cached view. It keeps the old surface available to other owners. An unreadable record is rejected.
* A shader can name an XR texture missing from the resource preamble. On first binding, the renderer checks for changed guest bytes if that shared allocation has not been prepared during this submission. Pending GPU writes retain priority. Repeated binds in a submission share the result.
* The new `WebKit refresh` line counts mapping changes, additional checks and actual uploads. The three opacity counts classify bindings with at least one nonzero opacity byte, completely clear opacity, or pending/unknown state. Padding is excluded. These counters omit URLs, pixel values and user identifiers.
* Costs include an extra eight-byte guest read for cached mapped texture lookups, occasional plane hashing and an opacity-presence check during copies. No hardware power or timing claim is made. The CPU engine, display shader, Desktop Retina, optional Remote, manual sessions, startup display and automatic reopening remain as in 227.

## Reproduction and results

[Initial failure on 227](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49439272920) · [Corrected compute reads](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49439493872) · [Full render comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49439773764) · [Official iDream comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49440007269)

The hosted WKWebView loaded local HTML, CSS, JavaScript and SVG, then scrolled. The test converted those frames into XR data in synthetic guest memory. The production Metal renderer received serialized commands and rendered to a separate RGBA target. A compute shader sampled the same source independently. The table counts mismatched pixels per 352 × 352 draw.

| Case | iDream 212 | Combined 227 | Combined 228 |
| --- | ---: | ---: | ---: |
| First frame | 0 | 0 | 0 |
| Declared update | 0 | 0 | 0 |
| Updated bytes, omitted from resource list | 38,721 | 38,721 | 0 |
| Reused slot and address, new mapping while old backing is clear | 123,904 | 123,904 | 0 |
| Same image with descriptor moved | 0 | 0 | 0 |

The previous renderers failed the pixel assertions and their comparison jobs remain red. The corrected renderer passed 35 draws and 35 compute reads, with 30 further changes of frame. The release workflow independently requires the live-frame checks. During development a test referred to counters absent from the older source and an environment check relied on a human-readable display field. Both comparisons were run again after repairing the harness. The portable layout fixture was also updated and checks nonzero padding around fully clear content and an isolated last-byte edit.

[Full viewport run](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49440075282) kept 48 allocations live through the original page, scrolled page and return. Three 2752 × 2064 frames and three 2560 × 1920 frames passed. Each size used 143 mapping changes and 288 shader bindings, with no RGBA mismatches across 31,785,984 source pixels plus edge padding.

[Two-task run](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49440323937) used a producer shader to write the page and submitted the consumer without waiting on the CPU. Its six views, five stores, 30 bindings and zero copies match the device totals. All five GPU writes preserved opacity and the consumer returned the expected pixels. The order, flags and synthetic aliases are test choices. This is not a capture of the guest command stream.

## Comparison with henge-

The user reports working pages across every version they tested. The reviewed build [111](https://github.com/stride-praline-2f-ai/henge-/tree/5f04ca6f04bbe612567c35f277492c83902dfadc), [118](https://github.com/stride-praline-2f-ai/henge-/tree/59176daa6c76ea6adadd5940401bf5f2243a6a22) and [129](https://github.com/stride-praline-2f-ai/henge-/tree/99de47243c6caed1dac14c784b71ce935429571c) patches include a direct path conditional on Apple9 support, layout and successful creation of separate BGR10_XR and R8 views. They share a different GPU codebase from iDream. In 129, the linear format table returns zero bytes per pixel for paired 550. Simply copying the direct-view path would risk an unshared private texture for that format.

[Prior renderer comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49440605316) reconstructed 129, verified its follow-up hashes and checked the final renderer blob `4d4a772afe6a3fc87002645a72a2bfb59f4ba9c6`. The hosted Apple Paravirtual device reported no Apple9 support. Its fallback had the same two mismatches as 212 and 227. This comparison cannot resolve the on-device difference. The user's successful experience in both other apps makes it particularly important to verify whether the affected iPad actually hits either corrected case.

[One mapping per allocation](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49441045228) paired two views of each of three surfaces and used fresh descriptor addresses. Both 227 and 228 matched the reported six views, five stores, 30 bindings and zero copies, with zero shader or guest opacity errors. This counterexample shows why matching the totals alone does not isolate the fault. The iDream and 129 hosted comparison jobs reported guest opacity errors and mismatches on later reads. They remain failed. The first four-way attempt is invalid because the fixture overlapped its last descriptor and command storage. The linked run uses disjoint ranges and asserts their bounds.

## QA status

The ARM64 session job passed all 22 steps, including core, VM lifecycle, storage, display, input, memory, launch, resume, encrypted Remote loopback, HEVC and Metal tests. Separate local sanitizer runs passed the 33 page-list checks, XR layout, padding and opacity boundaries, deferred mapper acknowledgement and five display modes. The 228 change from the 227 engine is confined to `devices/pvg_metal.m`. The iDream main revision reviewed at release `c7d150a0488fb696bd3ebb3722a2b63067e317ea` contains no later edits to that renderer.

[Independent verification](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49441307296) rebuilt the exact 228 tree, ran the refresh and both two-task suites three times each, and repeated the full viewport checks at both sizes. All three short suites also passed with Metal API Validation enabled. Compiler warnings remain for inherited deprecated Metal resource and store-action APIs. No warnings were promoted to test passes or filtered out of the run logs.

## Package

[Actions IPA](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49439789434/artifacts/16833078607) · [Prerelease and corresponding source](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-228)

All 25 package steps passed with Xcode 27.2 and iPhoneOS SDK 27.2. The archive checks covered signature structure, ARM64 slices, bundle identifiers, JIT extension and framework, helper resources, entitlements, permission strings, absence of packaged firmware and the presence of the new diagnostics. The build used ad-hoc signing. IPA SHA-256 is `9e03e034c12f640f1a24d1d3081f846d7ff45a3a24130a4caf80a640ec5ae73c`.

[Publication verification](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49441740867) passed. The publisher re-downloaded the draft assets, verified all checksums, published the prerelease, then downloaded the public IPA independently. The 13,727,684 bytes matched the Actions artifact byte for byte. The IPA, corresponding source and tests, SOURCE.txt and SHA256SUMS.txt are public.

## Next verification

A hosted runner cannot reach the user's iPad, installed guest or live tabs. The release stays a prerelease. To protect the virtual disk, reopen an existing save using its original build and shut down macOS normally. Back up the disk and auxiliary storage before replacing the app. The ad-hoc app, JIT helper and embedded framework need personal re-signing. Follow the [installation guide](README.md). There are no firmware, guest images or personal signing credentials in this distribution.

A future controlled comparison on an independent test Mac should hold the build, display, workload and disk image constant while varying RAM and vCPU count separately. Keep the known working Mac undisturbed. Power, sustained thermal performance, colour and live Safari on 228 remain unverified.

## Reproduction

Use the [source reconstruction instructions](README.md#rebuild-and-verify) with sibling folders named `integration` and `Henge`. Run `bash tests/test_web_guest_ram.sh ../Henge` and `python3 tests/test_web_layout.py ../Henge` from the updated integration checkout. The hosted tests use an Apple Silicon Mac with Metal and WebKit. The additional full-screen and two-task harnesses are included in the outer source archive. The previous record covers the page-list, layout, mapping, handoff and overlap tests.

```sh
cd Henge
make -j4 -f Makefile -f ../integration/tests/web_refresh.mk -f ../integration/tests/web_twotask.mk -f ../integration/tests/web_shared.mk DEFS=-DCOMBINED build/test_web_refresh build/test_web_twotask build/test_web_shared
xcrun clang -fobjc-arc -Wall -Wextra ../integration/tests/capture_page.m -framework AppKit -framework WebKit -framework CoreGraphics -o build/capture_page
build/capture_page
build/test_web_refresh before.rgba after.rgba
build/test_web_twotask before.rgba after.rgba
build/test_web_shared before.rgba after.rgba
```

The [viewport workflow](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/c4a029fc01d84ebb6807daca8027d9a600c6046d/.github/workflows/visible-frame.yml) gives both sets of compile flags. For the earlier test harnesses and all source references, see the [227 investigation](review/status-session-227.md). Refer to [GPLv3](LICENSE), the developer credits in the [README](README.md) and individual dependency licence files.
