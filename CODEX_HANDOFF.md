# Henge Combined · Engineering handoff after build 231

[Copy the launch prompt](CODEX_PROMPT.txt) · [Build 231](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-231) · [Development record](DEVELOPMENT_STATUS.md) · [Original audit and acceptance criteria](review/combined230/remaining.md)

**Start with item 7, the idle VM timer.** First reproduce 231 and establish the power and Safari baselines. Close each of the 22 remaining items with implementation and evidence, or record a specific reason it cannot safely ship. Continue through independent work if a device or service blocks one item. Deliver one verified IPA after integration.

## 1 · Find the source that actually ships

Work in [stride-praline-2f-ai/Henge-Combined](https://github.com/stride-praline-2f-ai/Henge-Combined). Start a development branch from current main. This handoff branch contains documentation only. Check for newer releases, branches, Actions runs and ongoing work first. If main has moved, reconcile its changes and update these pins before editing.

| Reference | Verified value at handoff |
|---|---|
| Main after public verification | `db34150cde9e0ca8a644212e7db9ecb21457460d` |
| Tested integration commit | `f70d4d3d8459d9fb06fefc31e8e9027e70bd96e5` |
| Official iDream v0.0.3 build 212 base | `6c70d830263d7501013c809c4f2661c66c26ddab` |
| Reconstructed 231 engine | `c815accf5e6d5352d5fbe52872d4e2583f15b5bb` |
| Engine tree | `47f9bd593aafd3044509e25ec98b97764851c8ff` |
| Public IPA SHA-256 | `28765b66a520903185cfd0ebe257710b2b2a636914dc8cb08b3f85358dfef163` |

The destination repository reconstructs the actual app from iDream and a patch series. From a fresh wrapper checkout at the handoff revision, use a clean sibling directory. Run this once per fresh engine checkout.

```bash
set -euo pipefail
repo=$(git rev-parse --show-toplevel)
work=$(mktemp -d)
git clone https://github.com/JacobSalih/iDream.git "$work/engine"
cd "$work/engine"
git switch --detach 6c70d830263d7501013c809c4f2661c66c26ddab
bash "$repo/ci/idream-apply.sh"
git rev-parse HEAD 'HEAD^{tree}'
test "$(git rev-parse 'HEAD^{tree}')" = "$(cat "$repo/ci/idream-tree")"
git switch -c work/after-231
```

Keep the historical 230 and 231 reconstructions reproducible. Before updating the tree file, pin the old 231 check in [the apply script](ci/idream-apply.sh). Append reviewed patches and a new expected tree. Check that a second clean checkout produces identical source and version stamps. Preserve the earlier boundary checks at their original stages. Add narrow checks for each new difference. Commit the patches, tests, workflows and status to the wrapper so changes survive a fresh session.

## 2 · Preserve what works

[Build 231 implements items 1–6](release/BUILD-231.md). Keep raw GPU deletion IDs, safe override cleanup and previews, startup and session details, native tests, restore preflight and removal of display event 8. Loop exit hoisting already defaults on. The reported fork boot panic has no established causal link to Combined.

* Keep manual pause, Save & Close, optional automatic reopen and the black launch screen with centered white logo and low progress bar. Preserve encrypted Remote, Focus and Shortcuts integration, Desktop Retina and native Metal. Exclude MetalFX.
* Target the 13-inch M4 iPad Pro with 16 GB RAM and 1 TB storage and the user-reported A20 Pro iPhone Duo, both on 27.2.1. Detect capabilities at runtime. Do not invent posture APIs, model identifiers or measured limits.
* On build 227, Safari worked on the same virtual Mac at four vCPUs with 8,248 or 12,288 MiB and Auto-adapt off. Blank content occurred at two vCPUs and 15,416 MiB even after a cold boot. Both variables changed. Preserve working settings. Test CPU count and RAM independently on a disposable copy. Use a local page, a known network page, scrolling, tab switching and resume. Anki subsequently worked.
* The user reported a 20 percentage point battery drop in 40 minutes and rapid phone heating. Record brightness, charger state, Low Power Mode, workload, CPU time, wakeups, frames, memory pressure, heat transitions and battery delta over matched intervals. Compare idle desktop, browsing, Remote and saved/locked states separately. Hosted benchmarks cannot establish device battery savings.
* Automatic follows Low Power Mode at Mac startup. Battery requests 30 Hz, removes priority boost and spin, and permits sleeping on long waits. Auto-adapt controls guest sizing separately. Keep settings understandable, preserve manual choices and show which policy wins.
* Focus previously opened Henge and resumed a save in the user's setup. Repeat after extended idle. A powered-off iPad cannot receive the trigger. Preserve device security and avoid promising unattended unlock. Native Apple Account eligibility is unresolved. The host memory sign-in and guest iCloud are different. Avoid identity workarounds or credential automation.

## 3 · First implementation cycle

1. Inspect [idle.patch](review/combined230/idle.patch), [the isolated workflow](.github/workflows/idle-timer.yml) and [its prior run](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50036316707). Run `git apply --check "$repo/review/combined230/idle.patch"` in the engine. Inspect the actual timer, vCPU wake and shutdown paths before porting. The prior experiment was separate from 231.
2. Write a deterministic regression for a wake arriving as the last vCPU parks. Exercise deadline changes, interrupt delivery, pending I/O, audio, Remote, repeated pause, save, reboot and shutdown. Bound every wait. Fail on missed wakes, stalls, callbacks after teardown or lost guest time.
3. Compare the unchanged 231 path with the candidate under the same workload. Start with Battery and Automatic when Low Power Mode is active. Keep Standard available as a control. Record timing and CPU cost separately. Keep the experimental path off by default until it meets correctness and resource criteria.
4. Save the result, revision, test commands and run links in DEVELOPMENT_STATUS.md. Continue through the queue. Keep unrelated renderer and translator changes in separate commits so failures can be isolated.

## 4 · Full remaining queue

The numbers match the [original ranked audit](review/combined230/remaining.md). PR numbers refer to [Leviidev/Henge](https://github.com/Leviidev/Henge/pulls) unless otherwise identified. Each row gives the minimum proof to collect.

### Moderate work with an existing implementation or fixture

| Order | Work | Evidence and acceptance condition |
|---|---|---|
| 7 | Park the idle VM timer | [Adapted timer](review/combined230/idle.patch) passed earlier ARM64 synthetic lifecycle tests. Integrate with Battery and Automatic's low-power branch first. Verify timed wakes, simultaneous interrupts, repeated pauses, reboots, pending I/O, audio, Remote and shutdown. A sleeping timer cannot solve sustained active CPU use by itself. |
| 8 | Correct linear texture bounds and copy fallback | [#241](https://github.com/Leviidev/Henge/pull/241), #137. Check arithmetic before addressing, allow a partial last row, stage only valid unaligned data and copy back writes after completion. Check icon colours and alpha, remaps, row padding and invalid inputs. Do this before resource reuse. |
| 9 | Respect compute threadgroup limits | [#242](https://github.com/Leviidev/Henge/pull/242). Cache compatible pipeline variants for the guest's actual group sizes. Verify shadows and transparency with compute output and a real desktop. Keep bandwidth and compilation measurements separate. |
| 10 | Make low-memory and GPU allocation failures recoverable | The [retry experiment](review/combined230/../blkdev9/command-retry.patch) passed a stub worker. Verify ring wrap, dependent channels, ordering, bounded retries and real command completion. Drain in-flight resources on shutdown. |
| 11 | Make installer replacement transactional | 231 already raised the limits to 128 MiB and 1,024 identities. Test cancellation and peak memory at those bounds. Stage, validate, finalize and reopen the replacement. Only then remove superseded managed installer copies. Test collision, interruption, insufficient space, incomplete cloud download and SSD removal. Exclude user originals, VM disks, snapshots, backups and auxiliary files. See [migration evidence](review/combined230/idream.md#installer-and-user-data). |
| 12 | Harden startup, shutdown and recovery | The tree scanner already waits before freeing RAM. Check header snapshots, bounds and early failure paths against #232. Release keys on interruption, end failed shutdown cleanly and offer explicit NVRAM recovery with backup only for a stopped Mac without a live save. |
| 13 | Adapt standalone app discovery and file lookup | Scope Shared discovery, app working directories and case-insensitive lookup to approved roots. Check links, removable media, case-only renames and preserved app homes. Keep imported apps isolated from VM startup. |
| 14 | Input and audio refinements | Compare #191, #209, #216, #217, #236. Test unlocked hover, scaled clicks, hardware scrolling, switchable wheel input, audio route changes and microphone permission revocation. Keep working keyboard and touch routing. |
| 15 | Persist Metal pipelines selectively | #152 and #188. Key archives by device, OS and shader inputs. Fall back to normal compilation on a mismatch, cap size and invalidate safely. A command scratch buffer is already present. |
| 16 | Reduce redundant network and helper work | Compare RX batching and drawable retry independently from #176. Measure clipboard polling, DNS, share reconnects and idle camera, location and Bonjour activity. Keep permissions opt-in and test stopped sharing and denied access. |

### Larger integrations that need coordinated changes

| Order | Work | What it depends on |
|---|---|---|
| 17 | M4 and A20 Pro power and memory policies | Use measured per-device headroom, current JIT commitment, GPU allocations and pressure. Preserve the user's four-vCPU M4 settings at 8,248 or 12,288 MiB. No forced CPU increase. Validate phone policy independently. Add hysteresis for pacing, QoS and wake policy. Avoid resizing an active guest or changing a saved CPU layout. |
| 18 | Automatic pressure relief and save efficiency | The pressure monitor and optional balloon device exist. Add bounded reclamation, guest acknowledgement, recovery delay, GPU reclamation and no-progress fallback. Measure compression and writes separately. Never run a full translation-plan dump alongside a large save. |
| 19 | Live display, Duo and external screens | Unify scene geometry, guest acknowledgement and pointer transforms before automatic resizing. Test inner, outer, laptop, Stage Manager, hot-plug, Retina and saved display restoration. [Updated #240](https://github.com/Leviidev/Henge/pull/240/files) increments the boot attempt on display changes and drops identity setup calls in its current diff. Port sizing alone. Use #87, #103, #108, #135, #190 and #216 for geometry and mode handling. |
| 20 | Native multitouch, Pencil and helper | Use iDream v0.0.4's camera on port 4 and touch on 5 with BlkDev9's retry logic. [Archive adaptation](review/combined230/touch004.patch) only tests packaging. Verify real guest helper, contact IDs, cancellation, pressure and hover where available, camera coexistence and fallback. Optional loupe and Touch Bar should sleep when hidden. |
| 21 | Remote and standby validation | Test physical pairing, reconnect, background expiry, save failure and brightness restoration on both devices. Check Focus wake after long idle, low battery and thermal events. Measure locked-idle, awake-blackout and streaming separately. Treat off-LAN overlay and Remote clipboard as separate opt-ins. |
| 22 | VM storage, networking and guest agent | Verify grow-only disk expansion and guest filesystem expansion independently. Check portable Mac identity, lost SSD and snapshot pairing. Validate WebDAV locks and selected-root isolation, clipboard consent, helper upgrades, NAT and IPv6. No automatic disk repair or inbound port exposure. |
| 23 | Native application graphics and JIT attachment | Verify independent loader and layer changes, real selector behaviour, shared-resource synchronization, bundle resolution and app-to-VM transitions. Test the larger address reservation with all cache sizes, LiveContainer failure handling, helper detachment and entitlement variants. A working standalone app says little about guest Safari. |
| 24 | Further Metal work | Add resource pooling or asynchronous creation only after confirming 231’s item 1 and completing 8–10 and 15. Require full backing-page identity, layout, completion and alias retirement. Verify first frame, WindowServer timing, drawable acquisition, unchanged frames and Remote capture before reducing synchronization. |

### Engine work to do after the independent fixes

| Order | Work | What makes it harder |
|---|---|---|
| 25 | Segmented executable cache and eviction | Take one coherent implementation from BlkDev9, including generation-aware direct branches, segment wrap, invalidation, host allocation, assembly and teardown. Add forced wrap and concurrent invalidation tests. Recheck snapshot compatibility before allowing automatic reopen. |
| 26 | Persistent plans and disk spill | Depends on the chosen translator and versioned plan format. [Per-Mac path fix](review/combined230/per-machine.patch) and [spill fix](review/combined230/spill.patch) apply to BlkDev9 only. Validate fingerprints, corrupt files, interrupted saves and bounded dump memory. Start with a small arena and spill disabled. Never restore raw executable pointers. |
| 27 | Dispatcher, TLB, shared mappings and multicore | Benchmark #157, #186, #196, #218 and #250 separately. Keep permissions and fault ordering on both sides of every grouped access. Validate ASID reuse, concurrent remapping, acknowledgements and per-CPU interrupts. Keep process-switch flushes and avoid speculative direct aliases. |
| 28 | Wider instruction and app compatibility | Assess AMX and Rosetta support as guest CPU work, with flags, ordering, page size, exceptions and snapshot tests. Assess #126 OpenGL separately from standalone GL. Use feature switches and representative apps. Do not import both versions of a shared engine. |

## 5 · Evidence, safety and release

Refresh [Leviidev](https://github.com/Leviidev/Henge), [BlkDev9](https://github.com/BlkDev9/Henge), [iDream](https://github.com/JacobSalih/iDream), [iDream releases](https://github.com/JacobSalih/iDream/releases) and the user's [henge-](https://github.com/stride-praline-2f-ai/henge-). Use the [branch pins](review/combined230/branches-live.tsv), [175 PR heads](review/combined230/pr-coverage.tsv), [fork analysis](review/combined230/blkdev9.md), [iDream review](review/combined230/idream.md) and [release audit](review/combined230/releases.md) to identify changes since the prior review. Recheck release binaries against source stamps. Compare overlapping implementations before porting. Distinguish host Remote HEVC from guest hardware video decoding.

Protect original disks, auxiliary files, snapshots, backups, personal downloads and credentials. Permission to remove older copies applies only to confirmed superseded managed installer copies after successful replacement. Keep microphone, camera, location, clipboard, sharing and remote access opt-in. Never expose inbound services by default. No speculative memory aliases, weakened synchronization or untested changes to the saved CPU layout.

**Continuous verification**

* Run targeted tests after each change. Compare native and translated execution, faults and interrupts. Use sanitizers, concurrency stress, memory pressure, rollover and recovery tests. Exercise guest-visible colour and alpha, page remaps, arbitrary row pitches, simultaneous writers and delayed GPU completions. Keep all applicable 231 tests.
* Use [the iDream session workflow](.github/workflows/idream-session.yml) and [supplementary native workflow](.github/workflows/231-native.yml). Inspect triggers before pushing. At handoff, the package workflow uses the codex/idream-session branch and path filters. The supplementary workflow applies two test-only corrections. Carry those forward or integrate them once. Run on GitHub-hosted ARM64 macOS with Xcode and iPhoneOS SDK 27.2 or newer. Preserve iOS and iPadOS 27.2.1 compatibility. No local Mac is available.
* Build 231 evidence includes [build and regression tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50042248676), [extra native tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50043138169), [independent archive audit](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50046327745) and [public verification](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50046571448). Re-run for the actual candidate. Update build-specific pins and required receipts in [the publisher](ci/publish_idream.sh). Reuse the independent workflow on branch codex/blk-package-checks with new pins.
* Keep internal test builds private to development. Diagnose failures from full logs. Never skip relevant tests, weaken pass criteria or copy an older green result. For each item record status, source, implementation commit, test results, remaining uncertainty and rollback in DEVELOPMENT_STATUS.md. If blocked, finish independent work and state the exact missing capability and smallest intervention.
* Publish one **Henge-Combined-Ultimate.ipa** only after the exact candidate passes. Updating [release/idream.tsv](release/idream.tsv) on main triggers publication. Verify the ARM64 app, JIT helper, StikJIT framework, resources, signatures, entitlements, privacy strings, source receipts, archive and checksums. Exclude Apple firmware, proprietary installers and private signing material. Include corresponding source, dependencies, GPL and third-party notices, attribution, upgrade and personal re-signing instructions. Download the public IPA and compare bytes with the tested artifact. Return its direct link, source, checksum, evidence and known limits.
