# Henge Combined 230 — remaining work, easiest first

17 December 2026 · [Source comparison](README.md) · [Full PR table](pr-coverage.tsv) · [File comparison](engines.tsv) · [Live branches](branches-live.tsv)

**Update · [Build 231](../../release/BUILD-231.md) implements items 1–6. The following is the original build 230 assessment.** Start collecting the power baseline in parallel. Keep 230's saved-session format, Remote, Apple-silicon app mode and Desktop Retina. Separate the large CPU change from graphics and USB changes so a regression can be attributed to one subsystem.

This is an audit of [build 230](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-230). Earlier Combined work used another engine. A feature in an archived branch, an earlier roadmap or a review patch may be absent from this IPA. Every experimental patch linked below is outside the release build. Grades reflect engineering effort and validation risk. A short code change can still need a device test.

## What is already present

* **Power and memory.** Automatic samples Low Power Mode at startup. Battery requests a 30 Hz guest mode, zero idle spin, sleep during long CPU waits and user-initiated scheduling. Standard normally advertises 60 Hz. Serious or critical heat can independently change CPU waiting in mode 2 while running. Refresh selection does not guarantee a frame rate or battery saving. Auto-adapt is separate. It can choose the full physical RAM budget, then the allocation checks can reject it. It does not select the user's known working configuration.
* **CPU.** ARM64 translation, block chaining, superblocks, grouped access paths, selected inline system registers, table-major TLB lookup, range invalidation, acknowledgement waits, code cache sizing and optional compact metadata exist. The current executable region can still flush wholesale. A selectable cache size is separate from segmented eviction and persistent translation plans.
* **Important correction.** The released engine already defaults `HV_HOIST_CHECK` to 1 at both initialization sites in `core/machine.c` lines 42 and 97. It uses the check for eligible branches in `core/translate.c` lines 786–847. The earlier statement that Combined held the feature back was incorrect. [BlkDev9 reported a guest boot panic](https://github.com/BlkDev9/Henge/commit/8f9e492643b65c5d62b51e7e514dd0ebf65d1347) on that fork. A causal link to Combined remains unproven. Do not import this feature twice.
* **Session.** Manual pause and resume, verified Save and Close, automatic reopen, startup artwork, background handling, encrypted Remote, blackout and opt-in save on disconnect exist. Focus and Shortcuts are external. A powered-off iPad cannot receive a Focus change. Remote needs a foreground host while streaming. The phone's trackpad layout is manually selected.
* **Display and input.** Native Metal presentation, multi-plane IOSurfaces, full fallback-plane hashing, guest remapping checks, Desktop Retina, edge-to-edge sizing for squarer phones, display routing, mouse, keyboard, trackpad gestures and touchscreen pointer control exist. Full native guest contact delivery, live mode negotiation and posture-aware local layouts are separate work. MetalFX remains excluded by preference.
* **Applications and storage.** Standalone ARM64 loader, built-in and external JIT paths, file-backed guest RAM, external Mac support, stopped-disk growth, partial-download recovery, guest sharing and clipboard helper, camera, microphone, location and Bonjour paths exist. End-to-end accessory and permission testing is incomplete. Guest-to-host text and explicit paste back to the guest differ from a fully automatic two-way Remote clipboard.

## 1. Small independent changes

| Order | Work | Evidence and acceptance condition |
|---|---|---|
| 1 | Correct GPU task deletion | Combined `devices/pvg_metal.m:3262` shifts the ID of command 0x20. [PR 133](https://github.com/Leviidev/Henge/pull/133) and BlkDev9 use the raw ID. [Patch](delete-task.patch) corrects only deletion. Preserve the flag decoding for DefineTask. Check neighbouring and reused IDs, queued GPU work and WebKit pixels. No demonstrated link to the user's blank pages. |
| 2 | Remove stale tuning overrides | [Swift probe](overrides.swift) reproduced an override persisting after file removal. [Candidate](overrides.patch) restores prior values at serialized startup. Check inherited keys, duplicates, two Macs, cancellation and VM-to-app transitions before shipping. |
| 3 | Show actual power, RAM, CPU, JIT and refresh decisions | Report the winning setting and source, active pressure and requested versus effective size without uploading logs or personal identifiers. Distinguish Automatic from Auto-adapt and warn when a file wins. Keep existing Macs unchanged. |
| 4 | Port focused regression tests and timing counters | Keep the added [loop cases](exit_tests.py), device-tree teardown tests from #232, replay-cost benchmark #246, JIT pressure and acknowledged display tests. Check #249 in a clean host build. The sample Makefile already sets a macOS SDK. |
| 5 | Improve restore preflight and catalog feedback | Retain completed-download recovery. Identify expected product and build before installation. Offer 27.3 separately once validated. Keep 27.2 available. The ZIP filename check alone accepted dummy content in two fixtures. |
| 6 | Remove unsafe refresh experiment from supported settings | In 230 the host event is off unless `HV_PVG_VBLANK` is set. [PR 165](https://github.com/Leviidev/Henge/pull/165) identifies event 8 as disconnect. Keep it off. Evaluate guest-clock timestamps from #161 separately by driver version. |

## 2. Moderate work with an existing implementation or fixture

| Order | Work | Evidence and acceptance condition |
|---|---|---|
| 7 | Park the idle VM timer | [Adapted timer](idle.patch) passed earlier ARM64 synthetic lifecycle tests. Integrate with Battery and Automatic's low-power branch first. Verify timed wakes, simultaneous interrupts, repeated pauses, reboots, pending I/O, audio, Remote and shutdown. A sleeping timer cannot solve sustained active CPU use by itself. |
| 8 | Correct linear texture bounds and copy fallback | [#241](https://github.com/Leviidev/Henge/pull/241), #137. Check arithmetic before addressing, allow a partial last row, stage only valid unaligned data and copy back writes after completion. Check icon colours and alpha, remaps, row padding and invalid inputs. Do this before resource reuse. |
| 9 | Respect compute threadgroup limits | [#242](https://github.com/Leviidev/Henge/pull/242). Cache compatible pipeline variants for the guest's actual group sizes. Verify shadows and transparency with compute output and a real desktop. Keep bandwidth and compilation measurements separate. |
| 10 | Make low-memory and GPU allocation failures recoverable | The [retry experiment](../blkdev9/command-retry.patch) passed a stub worker. Verify ring wrap, dependent channels, ordering, bounded retries and real command completion. Drain in-flight resources on shutdown. |
| 11 | Make installer replacement transactional | Increase manifest and identity limits with cancellation and peak-memory tests. Stage, validate, finalize and reopen the replacement. Only then remove superseded managed installer copies. Test collision, interruption, insufficient space, incomplete cloud download and SSD removal. Exclude user originals, VM disks, snapshots, backups and auxiliary files. See [migration evidence](idream.md#installer-and-user-data). |
| 12 | Harden startup, shutdown and recovery | The tree scanner already waits before freeing RAM. Check header snapshots, bounds and early failure paths against #232. Release keys on interruption, end failed shutdown cleanly and offer explicit NVRAM recovery with backup only for a stopped Mac without a live save. |
| 13 | Adapt standalone app discovery and file lookup | Scope Shared discovery, app working directories and case-insensitive lookup to approved roots. Check links, removable media, case-only renames and preserved app homes. Keep imported apps isolated from VM startup. |
| 14 | Input and audio refinements | Compare #191, #209, #216, #217, #236. Test unlocked hover, scaled clicks, hardware scrolling, switchable wheel input, audio route changes and microphone permission revocation. Keep working keyboard and touch routing. |
| 15 | Persist Metal pipelines selectively | #152 and #188. Key archives by device, OS and shader inputs. Fall back to normal compilation on a mismatch, cap size and invalidate safely. A command scratch buffer is already present. |
| 16 | Reduce redundant network and helper work | Compare RX batching and drawable retry independently from #176. Measure clipboard polling, DNS, share reconnects and idle camera, location and Bonjour activity. Keep permissions opt-in and test stopped sharing and denied access. |

## 3. Larger integrations that need coordinated changes

| Order | Work | What it depends on |
|---|---|---|
| 17 | M4 and A20 Pro power and memory policies | Use measured per-device headroom, current JIT commitment, GPU allocations and pressure. Preserve the user's four-vCPU M4 settings at 8,248 or 12,288 MiB. No forced CPU increase. Validate phone policy independently. Add hysteresis for pacing, QoS and wake policy. Avoid resizing an active guest or changing a saved CPU layout. |
| 18 | Automatic pressure relief and save efficiency | The pressure monitor and optional balloon device exist. Add bounded reclamation, guest acknowledgement, recovery delay, GPU reclamation and no-progress fallback. Measure compression and writes separately. Never run a full translation-plan dump alongside a large save. |
| 19 | Live display, Duo and external screens | Unify scene geometry, guest acknowledgement and pointer transforms before automatic resizing. Test inner, outer, laptop, Stage Manager, hot-plug, Retina and saved display restoration. [Updated #240](https://github.com/Leviidev/Henge/pull/240/files) increments the boot attempt on display changes and drops identity setup calls in its current diff. Port sizing alone. Use #87, #103, #108, #135, #190 and #216 for geometry and mode handling. |
| 20 | Native multitouch, Pencil and helper | Use iDream v0.0.4's camera on port 4 and touch on 5 with BlkDev9's retry logic. [Archive adaptation](touch004.patch) only tests packaging. Verify real guest helper, contact IDs, cancellation, pressure and hover where available, camera coexistence and fallback. Optional loupe and Touch Bar should sleep when hidden. |
| 21 | Remote and standby validation | Test physical pairing, reconnect, background expiry, save failure and brightness restoration on both devices. Check Focus wake after long idle, low battery and thermal events. Measure locked-idle, awake-blackout and streaming separately. Treat off-LAN overlay and Remote clipboard as separate opt-ins. |
| 22 | VM storage, networking and guest agent | Verify grow-only disk expansion and guest filesystem expansion independently. Check portable Mac identity, lost SSD and snapshot pairing. Validate WebDAV locks and selected-root isolation, clipboard consent, helper upgrades, NAT and IPv6. No automatic disk repair or inbound port exposure. |
| 23 | Native application graphics and JIT attachment | Verify independent loader and layer changes, real selector behaviour, shared-resource synchronization, bundle resolution and app-to-VM transitions. Test the larger address reservation with all cache sizes, LiveContainer failure handling, helper detachment and entitlement variants. A working standalone app says little about guest Safari. |
| 24 | Further Metal work | Add resource pooling or asynchronous creation only after steps 1, 8–10 and 15. Require full backing-page identity, layout, completion and alias retirement. Verify first frame, WindowServer timing, drawable acquisition, unchanged frames and Remote capture before reducing synchronization. |

## 4. Engine work to do after the independent fixes

| Order | Work | What makes it harder |
|---|---|---|
| 25 | Segmented executable cache and eviction | Take one coherent implementation from BlkDev9, including generation-aware direct branches, segment wrap, invalidation, host allocation, assembly and teardown. Add forced wrap and concurrent invalidation tests. Recheck snapshot compatibility before allowing automatic reopen. |
| 26 | Persistent plans and disk spill | Depends on the chosen translator and versioned plan format. [Per-Mac path fix](per-machine.patch) and [spill fix](spill.patch) apply to BlkDev9 only. Validate fingerprints, corrupt files, interrupted saves and bounded dump memory. Start with a small arena and spill disabled. Never restore raw executable pointers. |
| 27 | Dispatcher, TLB, shared mappings and multicore | Benchmark #157, #186, #196, #218 and #250 separately. Keep permissions and fault ordering on both sides of every grouped access. Validate ASID reuse, concurrent remapping, acknowledgements and per-CPU interrupts. Keep process-switch flushes and avoid speculative direct aliases. |
| 28 | Wider instruction and app compatibility | Assess AMX and Rosetta support as guest CPU work, with flags, ordering, page size, exceptions and snapshot tests. Assess #126 OpenGL separately from standalone GL. Use feature switches and representative apps. Do not import both versions of a shared engine. |

## 5. Conditional, blocked or outside the default build

* **Safari and battery.** Begin measuring now. An explanation for maximum-RAM blank pages needs a controlled comparison varying one setting at a time, with a local page and known network page. Four vCPUs worked at two RAM sizes on build 227. The earlier failure used two vCPUs and 15,416 MiB. CPU and RAM effects are confounded. Anki later worked. Neither outcome verifies a subsequent build.
* **Guest hardware video decoding.** BlkDev9's host codec tests passed. The guest PCI device is a probe. It needs a functioning protocol and end-to-end media verification. Remote HEVC is a different feature.
* **Apple Account.** Native sign-in remains unresolved. Check supported guest and host eligibility. A local restore import, identity change or cache deletion cannot establish service eligibility. Avoid destructive resets, credential automation and identity workarounds.
* **Optional or separate work.** Defer password auto-entry, unrestricted background running, command automation, virtual gamepad, Bluetooth controller, unrelated guest operating systems, launcher-specific exceptions and a second wireless streaming stack. Preserve the existing encrypted Remote protocol. Keep a Combined update feed separate from iDream.
* **Release.** Verify fresh ARM64 app builds, dependency versions, source hashes, GPL notices, helper contents, entitlements, signing instructions, archive integrity and download digest. A previous green result applies to its exact tested tree only. No new IPA or deletion was part of this review.

## What was checked

The reference is engine `75f050accbf679dd63c907d261310d5e8292ee11`, tree `0334a72f46e43b2ada804a69b23314153b38ab13`, published by wrapper `e162dceeec3b02ca29908c065b8c991ab422aa28`. The published artifact and manifest are unchanged. [Exact iDream and BlkDev9 pins](pins.tsv) and [release audit](releases.md) include the four actual IPA stamps and the source-only v0.0.4 tag.

* Refreshed 55 live branches and 175 GitHub PR heads across the four requested projects. Leviidev has 164, BlkDev9 nine, the prior project two and iDream zero. The only head change from the older [PR index](../prs.tsv) was [Leviidev #240](https://github.com/Leviidev/Henge/commit/0f2b114d8c5d5586e26b1609958da7545bf5c1e9). Compared the head against its new merge base. The [refreshed table](pr-coverage.tsv) separates identical paths, differing content, missing paths and files removed by each PR. The common base column records the actual comparison revision. Byte equality is a screening tool. A squashed port may differ and identical files may depend on different callers.
* Compared 1,585 distinct paths. Of 1,144 files in Combined 230, 942 match Leviidev main, 890 match BlkDev9 main, 1,067 match iDream main, 1,046 match v0.0.4 and 860 match the reconstructed Build 129 tree `f2bef85405a3e57dabd71a295a8d364c2bf7f6d0`. These sets overlap. The [previous comparison](../README.md) refers to a different integration base. Its feature decisions do not establish what shipped in 230.
* The automated inventory covers all listed refs and files. Manual checks focused on the active source, conflicting changes and user-visible requirements. This does not claim a line-by-line manual audit of every historical branch or a fresh test of every community fork. The current fork and release decisions build on the [earlier census](../fork-index.tsv), [source and binary history](history.tsv) and [native failures](native.tsv).

### New checks against the current engine

| Check | Result and limits |
|---|---|
| [GPU command argument](task_ids.py) | Under #133's wire convention, the current expression chose the wrong ID in all 65,535 nonzero 16-bit cases. The adapted expression had zero mismatches. This only tests argument decoding. The worker fixture submits five actual commands covering both table types and checks neighbours and reuse. |
| [Linear textures](layout_check.py) | The 17 #241 layout fixtures passed their reference assertions. Using 230's bounds expression with the fixture alignment, both direct views passed. Seven valid copy layouts failed the direct-view check. At the linear-buffer creation site there is no staging fallback. Seven invalid cases failed as expected, one invalid zero-height case passed the expression. This checks arithmetic only. |
| [Tuning](overrides_check.sh) | The Linux Swift harness observed absent → 0 → 0 after removal. The isolated adaptation returned absent → 0 → absent. The existing 17 policy states and five CPU counter checks passed before and after. The test uses temporary preferences. iOS startup and concurrency remain to be tested. |
| [Portable suite](portable.sh) | Reran timer, helper packaging, GPU retry, migration, touch, pipe, cache, NVRAM and spill checks. The synthetic four-vCPU idle test saw 219 timed sleep requests in 250 ms for 230 and zero for BlkDev9 in this run. This is a call count. The earlier run recorded 231. There is no measured energy delta. The 256 MiB arena round-tripped 524,288 plans and the Linux process reached 583.3 MiB during dump. |
| [JIT and Metal workflow](../../.github/workflows/230-exits.yml) | The new fixture assembled to a Mach-O arm64 object and passed C syntax checks locally. The runner checks the engine's actual default and both forced modes against native flags, register and bit branches. The GPU step requires the original to fail the exact neighbour checks before accepting the patch, then reruns the WebKit pixel test. The [Xcode 27](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50038590634) and [standard macOS](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50038885921) runs were queued without assigned runners at the last check. Verify both steps before promotion. |
| [Previous ARM64 tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50036316707) | Timer and cache adaptations passed on Xcode 27.3. On clean source, [52 of 60 native targets](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50035171260) passed, with all eight failures in the two iDream source variants. These results do not include the new fixtures. |

### Reproduction

Run in this directory with Git checkouts containing the recorded revisions, PR objects and reconstructed trees. The inventory reads live heads and rejects unexpected PR revisions. Use a fresh output checkout for a future refresh. The Linux probes require Swift 6, Python 3, GCC and the prerequisites in the [comparison](README.md).

```sh
python3 gaps.py "$ENGINE230" "$LEVIIDEV" "$BLK" "$DREAM" "$PRIOR" "$ENGINE129"
python3 task_ids.py "$ENGINE230"
python3 layout_check.py "$ENGINE230" "$LEVIIDEV"
./overrides_check.sh "$ENGINE230"
./portable.sh "$BLK" "$DREAM" "$ENGINE230"
python3 import_check.py "$DREAM"
```

### Device validation required before recommending defaults

Start with the same virtual Mac, the same display and four vCPUs. Preserve the saved session and all disks. Use an independent test Mac for any incompatible engine. Compare idle desktop and active browsing separately, alternating timer on and off with brightness, network, temperature and charge range held steady. Repeat 40-minute runs, recording percentage points lost, thermal state, process CPU, wakeups, input responsiveness and dropped frames. Compare with the reported 20 percentage points in 40 minutes only when workload conditions match. Include a cold boot, a verified saved reopen, Focus launch, Remote disconnect and camera plus touch. Repeat independently on the phone. Report the measurements before making any claim of better battery life or stability.
