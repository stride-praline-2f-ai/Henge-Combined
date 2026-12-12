# Integration review · 12 December 2026 UTC

These notes describe decisions for Ultimate. [Earlier status](previous-status.md) and [older release pins](previous-assets.tsv) are historical. Their optional profiles and variant names no longer describe the active build.

## Inputs and method

| Project | Reviewed revision | Contribution |
| --- | --- | --- |
| [Leviidev/Henge](https://github.com/Leviidev/Henge) | `86c81d05745541f23ee6d1bc8c253d2c689aa5ba` | Upstream reference and all 162 PR heads through #248 |
| [BlkDev9/Henge](https://github.com/BlkDev9/Henge) | `9bd376f843979e1857901ccf70a80773cd618078` plus selected work through `8a57b7249a0cc0604ee967c44f4afecea4a132b6` | Fork foundation with persistent plans, JIT ring, display, native touch, restore and lifecycle work. Later wheel, power and panic paths integrated separately from visual redesign |
| [JacobSalih/iDream](https://github.com/JacobSalih/iDream) | `087b3a7eeed94f7ef52d355a7b073134211f8bab` | Optional peripheral and discovery paths. Retained the fork's touchscreen on its own port |
| [stride-praline-2f-ai/henge-](https://github.com/stride-praline-2f-ai/henge-) | `ce35c30131859ccda32b4a45e7fc171c7b585637` main, Build 129 `99de47243c6caed1dac14c784b71ce935429571c`, Duo research `380d80766f4f86841656609ce09a28c0f0b7a024` | Screen-off and checked-fetch ports, physical logs, browser and cache research, prior build recoveries and hardware profiles |
| [Leviidev/Husk](https://github.com/Leviidev/Husk) | `a1c8039673101202e96566110d407ff9408cd3a1` | Build scripts, dependency versions, JIT framework and Rust pairing code |
| [muns5965/Henge](https://github.com/muns5965/Henge) | `9d3be6d09d2b9a81d4d6ca0940c38e9aa0baa790` | Community reservation accounting and concurrency test adapted to the segmented allocator |

* [Branches](branches.tsv) records the 54 remote branches, history depth and divergence from each default branch. [History](history.tsv) gives per-repository commit subjects and change counts. Git's ordinary merge log may report zero counts for merges. The same ancestor may appear in multiple repositories.
* [Source files](source-files.tsv) compares Git blob identities for the union of source paths in Combined, the first three reference trees and Build 129. A blank or dash means absent. Build 129 stores a build wrapper and patches. Its contributions must be compared by behavior and patch content. A file count alone is misleading.
* [Pull requests](prs.tsv) lists all 162 upstream heads, nine BlkDev9 PRs and two previous-project PRs. Each row compares its head with its merge base, records touched paths and counts byte-identical files found in Combined. Exact matches establish file identity only. Ported logic, squash merges and overlapping changes require a separate review. The decisions below group related work. No open branch was merged wholesale.
* [Issues and releases](issues-and-releases.tsv) indexes non-PR issues and releases. Important problem reports included #70 on RAM, #102 on stale GPU objects, #164 on grouping and #221 on address availability. Source review also used PR bodies and discussion, previous logs, benchmarks and patches. The index is an automated census with targeted code review. It does not certify manual testing of every revision.
* [Community forks](forks.tsv) covers the 283 forks returned at discovery. Of 149 showing later pushes, one remote, NtQueryObjectName/Veyron, was unavailable. The comparison found 268 distinct additional tips. Differences included Windows, Android and non-Metal ports, translations, tooling and architecture work. The reservation fix transferred independently. A dispatcher/hash rewrite from the same fork would change the chain and eviction bookkeeping and has only different-host results, so it was left out.
* [Historical Actions](actions.tsv) records the original 13 destination runs, their artifacts and SHA-256 digests of retrieved log archives. Six succeeded, five failed, two were cancelled. Earlier packaging failures included incorrect SwiftUI EdgeInsets argument order and a thermal variable in the wrong scope. Applying #244 verbatim conflicted with the fork. The ordered patches and app-wide SDK check address those failures. [Current status](../DEVELOPMENT_STATUS.md) covers subsequent runs.

## CPU, memory and lifecycle decisions

| Upstream references | Decision and evidence |
| --- | --- |
| #51, #206 | Use Elvis-Luo's later flag and ordering implementation under a single opt-in. Preserve existing page layout. EL0 translation and branch tables distinguish native, TSO and auxiliary-flag modes. Compare flag behavior over 40 seeds and three programs. No claim of complete Intel compatibility. |
| #78, #80, #81 | Keep adaptive 512/1,024/1,536 MiB executable regions, superblocks and the existing thread-class policy. Shared-host cold starts do not justify assigning every guest thread interactive priority continuously. |
| #157, #175, #186, #177, #132, #145, #196 | Retain inline register paths, physical and mapping bounds, table-major TLB, stashes, ordered invalidation, checked fetch and segmented reclamation. The direct-map prototype and unconditional retention across address-space switches lack sufficient alias, permissions and invalidation evidence. |
| #197, #198, #50, #183 | Keep the existing serialized teardown, background pause, disk identity checks, compressed snapshots and instant resume. Do not release an installer board with active restore workers. Later BlkDev9 shutdown handling now uses VM-local counters and key release, including a repeat-PC test across reboots. |
| #169, #171, #211, #121, #214 | High address holds are released before sizing. Use pressure events, bounded balloon targets, strict page completeness, atomic readback and a recovery delay. Avoid forced background execution and the earlier 12 GiB M4 boot floor. |
| #218, #243 | Enable sleeping for long acknowledgment waits, keep walk tracking and range drops, preserve local flush on ASID reuse and enable the existing hot loop exit check. Host tests cover alternate TLB layout as well as the default. |
| #232, #247, #248 | Integrate oliverames' header snapshot, scan join and race tests with the fork's bounded property walker. Keep generated identifiers and model picker. Disable interception of account-service VM checks because of the stated account and licensing risks. |

## Metal, windowing and input decisions

| Upstream references | Decision and evidence |
| --- | --- |
| #87, #103, #105, #108, #135, #190, #215, #240 | Combine per-machine screen options with zkkzkk's hinge and laptop layout, existing fullscreen and external routing, and acknowledged mode changes bounded to configured dimensions. Live changes remain optional. |
| #92, #187, #207, #213, #244 | Preserve full-byte hash coverage, direct guest-backed planes, distinct list and pixel flags, two-level mappings and drain-before-unmap. The virtual GPU exposed a second walker that wrongly mapped a flagged hole. Both paths now use the tested walker. |
| #188, #133, #152, #161, #165 | Use the unshifted delete-task ID, pipeline archives, guest clock at offset 0x68 and masked refresh interrupt. Preserve native Metal presentation and drawable detach. |
| #176, #200, #246 | The fork implements batched virtio-net delivery, 16 ms drawable retry and optimized compilation. Keep those paths. Use Leviidev's empty-submit benchmark for worker overhead only. |
| #241, #242, #137 | Adapt MyColorfulDays' linear texture layout and compute pipeline work to the fork. Cover final partial rows and compute dispatch in tests. Actual macOS icons and blur kernels require guest visual checks. |
| #201, #193, #179, #182, #123, #109, #216, #217 | Prefer single-owner layer routing, guest-relative pointer geometry, adaptive layouts and size negotiation. Use earlier Duo observations to inform fold handling. Retain normal layout on devices without the hinge APIs. |
| #32, #54, #63, #72, #79, #90, #98, #167, #170, #180, #191, #209 | Keep the fork's native touch companion, physical mouse swap, scrolling, hardware shortcuts, audio recovery and serialized mouse reporting with both axes. No special Logitech HID++ transport or pressure-specific Pencil protocol is claimed. |

## Optional and adjacent work

| Upstream references | Decision and evidence |
| --- | --- |
| #91, #100, #99, #88, #115 | Combine iDream mic, UVC camera, location and Bonjour with the fork's sharing agent. Separate clipboard directions, capture permissions, guest network access and a user-picked download directory. The selected folder is for restore downloads. It does not relocate running guest RAM or disks. |
| #127, #139, #199 | Preserve the installer disk-size choice and stopped-guest growth path. Exercise real disk preparation methods with stubs for app-only types. |
| #126, #129, #219 | Include YusufSherif's optional guest GL descriptor path and Oliver Ames' bundle lookup and loader link repair. Keep one program per launch. The stacked multi-program loader suspends spawned threads and reclaims mappings, which could leave shared locks or stale callbacks. |
| #128, #146–149, #166, #189, #192 | Preserve built-in and external JIT paths, helper advice, device-specific checks and LiveContainer limitations. No pairing credentials are supplied. |
| #196–204 | These branches share large portions of older source. The engine, lifecycle, storage, layout, Metal and diagnostic work overlaps the newer fork. The archive also carries a port of #204’s controlled thermal comparison tool for the current performance log format. Retain the independently tested paths. A wireless Link service and virtual gamepad would add separate input and network state, with no end-to-end accessory or peer validation. |
| #74, #76, #77, #85, #86, #239 | Keep local guest sharing, DNS fallback, batching and existing NAT. No extra inbound forwards or alternate public network service are enabled. Full WebDAV lock semantics, IPv6 and additional forwarding combinations are outside verified coverage. |
| #83, #84, #224, #227, #229, #230, #234, #236, #238 | Bluetooth controllers, alternate guest systems, a coding environment, automated log submission and alternate gesture engines introduce new devices, permissions or platform dependencies. Keep the macOS and iOS paths tested here. |

The provenance of adapted contributions is recorded here and in the patch author headers. PR heads, branch histories and release records are a dated snapshot. A final refresh at 02:02 UTC found the same 54 branch tips and no changes among the latest PRs, issues or releases of the four repositories. See the [engineering notes](../ENGINEERING.md) for remaining device and performance uncertainties.
