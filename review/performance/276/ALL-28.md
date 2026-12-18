# Regression audit of the 28 changes

These are the [28 areas identified at build 230](../../combined230/remaining.md), implemented across 46 subsequent engine revisions. [Revision index](revisions.tsv) · [CPU data and reproduction](README.md) · [Device validation](../../../release/DEVICE-VALIDATION.md)

Each row identifies the changed engine revision, the check that could expose a regression and the remaining limits. The numbers refer to work items, not 28 independent builds. In particular, 251 changed several parts of the translator together. The automated checks use hosted Macs, fixture data and synthetic guests. A passing result cannot rule out a failure on an individual iPad or iPhone.

## Findings

[Wrong-code reproducer, fixes and before/after runs](FINDINGS.md)

* **26 with plans enabled.** Rewritten code could execute the previous instruction, including after a full flush. Fixed by limiting hash reuse to one lookup, clearing recycled exits and rebinding cross-page guards. The original failure and the post-flush failure are both checked on ARM64.

* **27, with 25 and 28 in the same engine port.** The large step up in elapsed time for warmed scalar memory was between 250 and 251. The 251 emitter adjusted the tag comparison on every eight-byte hit. Consecutive integer reads also repeated the page check. Tests of alternate emitters support the arithmetic change for scalar memory and bounded grouping for runs. The measurements do not identify segmented eviction as the cause.
* **26.** The compiler checked mutable cache state before locking, while another vCPU could insert or promote plans. The [four-thread reproducer](reproduce-plan.py) extracts the two original admission guards and uses real plan insertion and eviction. ThreadSanitizer reported a race with the entry count write at line 321 of build 272's trans_cache.c. The same workload passed after synchronization. The harness exercises the guards outside the full VM. The separate unlocked replay and diagnostic reads were identified by inspection.
* **26 with plans off.** The application allocated a 4 MiB arena and a 65,536-entry table even with no load or save destination. Build 274 keeps the initialized mutex and skips both allocations. This is a reduction in requested storage. Lazy allocation prevents inferring a specific resident memory or energy saving.
* **27 with extended grouping enabled.** A mixed group could use a write check for reads too. The translator now ends a run when permissions change. A permission violation on a physical guest has not been demonstrated.

## Scope of each check

| Item | Engine revisions and affected code | Check and remaining exposure |
|---|---|---|
| 1. GPU deletion | c815acc, pvg_lite.c and pvg_metal.m | Deleted a task among five adjacent IDs and exercised reuse. Tested XR mapping, opacity and producer retirement. The 352 × 352 case checks all 123,904 pixels. Guest Safari still needs a real workload. |
| 2. Stale overrides | c815acc, EngineTuning.swift | Checked the environment after replacement and removal, file precedence and invalid input. Manual settings may intentionally override Automatic. |
| 3. Actual settings | c815acc, f2a5d68, 55c3040, 8e0e7c4, SessionView and DeviceReport | Startup decisions, redacted fields, report rotation, interval gaps and multiple VM starts. Guest refresh requested at boot and measured FPS are distinct. |
| 4. Timing and regression coverage | c815acc, tests/test_jit.c, test_dt_fixup.c and test_pvg_replay_cost.m | Loop, device-tree and hosted replay fixtures. The measurements do not isolate every upstream contribution. |
| 5. Restore preflight | c815acc, ipsw_validate.c and RestoreImageValidation | Image ownership, ranged downloads and invalid payloads. No full installation of proprietary software in CI. |
| 6. Refresh experiment | c815acc, EngineTuning.swift | The override parser rejects HV_PVG_VBLANK. Confirmed by the tuning test. Physical refresh behavior remains unmeasured. |
| 7. Idle timer | 11532f0, d06df24, bc4f388, dispatch.c and vm.c | 600 forced interleavings and 200 live disable races, timed wake, policy changes and pause. These tests check progress, without measuring battery life. |
| 8. Linear textures | 93308bb, pvg_linear_layout.h and pvg_metal.m | Two backing mappings, row pitch, alpha, BGRA and partial last row. GPU format coverage is finite. |
| 9. Compute limits | a2066a4, pvg_metal.m | Pipeline selection, failed creation, cache and rebind. Device-specific pipeline limits may differ. |
| 10. Allocation failure | 3f56694, 353883e, a7bfa4e, pvg_lite.c and pvg_metal.m | Wrapped command ring, producer and dependent consumer retries. Does not simulate iOS terminating a process. |
| 11. Transactional installer | e2d1111, 3fe1db1, Installer and MachineStorageSafety | Receipt ownership, reopen, isolation, transient failure, 128 MiB manifest with 1,024 identities, cancellation and overflow. External provider failures remain device cases. |
| 12. Startup and recovery | 4db1dce, 89a0155, dt_fixup.c, Machines and SessionView | Device-tree bounds, repeated lifecycle, failed boots, auxiliary storage collision, save and recovery. Cross-version live snapshots are excluded. |
| 13. Standalone discovery | 10cc719, 2d7cfc1, MacApps and bundle_path.h | Case changes, relative lookup, symlink rejection and rename. Actual third-party bundles can have different layouts. |
| 14. Input and audio | 7fbb420, Hardware and Sharing | [Swift probe](../../../tests/test_input_callbacks.py) uses the app's scroll and permission logic with simulated callbacks. Covered disabling, reversal, expiry, denial, stale grants and route restart. No physical recording or Bluetooth test. |
| 15. Metal archive | 6c01eff, d06df24, pvg_metal.m | Disabled, cold, warm and disabled again. Persistence remains optional. No proven boot gain. |
| 16. Network and helper work | bb372e0, b5cc227, 2d7cfc1, virtio_net.c and share.c | RX ordering, rollover, backpressure, empty polls, clipboard denial and reset. Real LAN and sleep behavior remain open. |
| 17. Device policies | ccd1307, d06df24, 690c0bc, bc4f388, ProcessActivity and SessionView | 768 policy combinations, battery changes, thermal recovery and memory budgets. No sustained M4 or Duo temperature, energy or throughput inference. |
| 18. Pressure and save | ee7a66b, 7eedd7a, d06df24, snapshot.c and ProcessActivity | Balloon acknowledgement, cap, stall, recovery and delayed release. The optional balloon starts at zero. Full-size snapshot speed on internal and removable storage is unknown. |
| 19. Display | 5d64c94, 1da92dd, d2dfc86, 2d7cfc1, DisplayRouter and pvg_lite.c | Desktop Retina geometry, coalescing, stale responses, restore and external routing. Physical folding, Stage Manager transitions and pointer accuracy need devices. |
| 20. Native touch | a5e1478, 1300b19, xhci.c and NativeTouchSession | Five-port USB, descriptors, lifts, helper delays, retry, suspend and fallback. Physical Pencil and multitouch fidelity unmeasured. |
| 21. Remote standby | 517ad27, d74f30a, 04e7bb0, RemoteHost and RemoteWire | Authenticated loopback, replay protection, timeout/save guards, reserve threshold and brightness restoration policy. The reported Focus launch was one device observation. Neither cold power-on nor standby battery use was established. |
| 22. Storage and agent | a29531a, b5cc227, d2dfc86, Machines and share.c | Five rejected GPT changes, both CRCs and recovery copy, WebDAV links, locks, renewal and reset. Guest APFS expansion and interrupted external writes remain separate checks. |
| 23. App graphics and JIT | b94311d, 7874658, 2d7cfc1, henge-tl-app.m and henge-vm.c | 16 concurrent claimants, blocked reuse, reinitialization, loader glue and resource lookup. No real pairing or Anki session. |
| 24. Metal lifetime | 353883e, a7bfa4e, d74f30a, pvg_metal.m | Cursor leases, remap, reuse, trim, completion draining and two-writer handoffs. Pooling remains optional. |
| 25. Segmented cache | 92e195d, 1300b19, ce61a2f, machine.c and dispatch.c | Segment turnover, metadata modes and translation after invalidation. Short synthetic churn does not measure a full 1.5 GiB ring or long-session stalls. |
| 26. Persistent plans | 92e195d, 1300b19, 7eedd7a, d2dfc86, 92eae20, 98a8efa, eb296c7, trans_cache.c and translate.c | **Fixed** off-state allocations, unlocked reads, stale hashes and stale exits. Verified filter behavior, concurrent eviction, file validation and spill bounds. Plans remain optional. |
| 27. Translation and multicore | 92e195d, 19eb7c4, ce61a2f, 9877c66, 9c72be3, fe6a275, translate.c, mmu.c and cpu.h | **Fixed** excess common-case arithmetic, stack copies and redundant adjacent checks. Exercised page edges, exchanged backing pages, MMIO, 2,048 remaps and peer invalidation. Increased code size on two cases is a tradeoff. |
| 28. Instruction compatibility | 92e195d, 690c0bc, 04e7bb0, amx.c, sysreg.c and standalone GL | 4,096 AMX encoding classifications, APF differential cases, TSO barriers and 192 GL readbacks. Only the supported transfer subset is covered. No full Rosetta or arbitrary app guarantee. |

## Checks against the final engine

[Session, WebKit, SwiftUI and iOS build](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50292327641) · [Native and sanitizer suite](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50292326318) · [Generated native differential](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50292328507) · [Private plans and input callbacks](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50292256099)

Rechecked the default heads of the four repositories on December 18. The benchmark uses iDream f73fd38 and BlkDev9 aa9d324. Original Henge remains at 86c81d0. The current #206 head a728645 merged that upstream head into the previously examined Rosetta branch 490a9c3. The latest henge- commit ce35c30 concerns the fullscreen UI in its build generator. This regression fix preserves the current Combined display behavior.
