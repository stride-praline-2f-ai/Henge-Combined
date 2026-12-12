# Henge Combined development status

Updated 2026-12-11 UTC.

## Builds

[Original build #1](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48894754385) at `b74c44756e9c799e8ef198b71f96a7f2f2188eea` used a macOS ARM64 runner with Xcode 27.1 and iPhoneOS SDK 27.1. The inventory succeeded. The original baseline passed host regression tests, dependencies, the restore stack, and static engine compilation. It failed when Xcode compiled SettingsView.swift because EdgeInsets requires bottom before trailing. No IPA was uploaded. The candidate failed before compilation when #244 conflicted with BlkDev9's renderer and Makefile.

The `codex/henge-integration` branch carries reviewed ports of #243 and #244 and validates the resulting IPA before upload. The build-repair branch requests both variants. The original candidate run at the old engine pin reproduces the known Swift compiler error. Workflow dispatch can select a baseline or candidate independently.

## Source manifest

| Component | Revision |
| --- | --- |
| BlkDev9 engine baseline | `9bd376f843979e1857901ccf70a80773cd618078` after the one-line Swift fix |
| BlkDev9 main observed | `9bd376f843979e1857901ccf70a80773cd618078`, Swift EdgeInsets fix |
| Leviidev #243 | `aabd75fa9e21835d1131b6b113f32fcaac9a9abb` |
| Leviidev main and #244 | `d3e365902d914135cefaf39bb7f16eb959ee7c78` |
| Candidate engine content tree | `29e121af0fbda61f1a238e8236351acfd886d36f` |
| Husk dependency | `a1c8039673101202e96566110d407ff9408cd3a1`, the revision that built the dependencies in the original baseline |
| iDream main | `087b3a7eeed94f7ef52d355a7b073134211f8bab`. Latest observed release `v0.0.3` |

GPL-2.0-or-later applies to Henge. The ports retain upstream author and co-author attribution. The engine source archives include license terms and third-party notices.

## Changes and verification

- #243 enables the existing backward-branch exit check optimisation. `HV_HOIST_CHECK=0` restores the previous default. Upstream's loop benchmarks do not measure Safari or thermals.
- #244 hashes full valid IOSurface copy ranges and adds upstream's byte-coverage regression suite. BlkDev9's separate sampled replay path keeps its bounded sampling.
- Local Linux checks passed for hash coverage, PVG surface mapping (27 checks), AddressSanitizer and UndefinedBehaviorSanitizer for the hash test, and duplicate definitions. Full macOS host tests and iOS linking and packaging are CI gates.
- CI verifies ARM64, prefers installed Xcode 27.2 or newer and reports the SDK, source tree, tests, package checksum and bundle validation. Ad-hoc IPAs require re-signing with a compatible sideloader. Device installation and JIT attachment still require verification.

## Outstanding work

1. Inspect both variants and fix the next blocking build error. Verify artifact contents and hashes before publishing a prerelease.
2. Compare BlkDev9's existing persistent translation cache, segmented JIT cache, Metal, Duo layout, native touch and thermal telemetry against open PRs. Start with #161 (WindowServer timing), #207/#232 (guest address and lifetime correctness) and #218 (TLB synchronization). Compare #186/#196 with the engine, #187/#188/#241/#242/#246 with PVG, and #190/#193/#200 with presentation. Evaluate #197/#198 for lifecycle, #211/#214 for address headroom and pressure, #206 as experimental and iDream for opt-in integrations. #217 and #240 cover newer mouse and external display work.
3. Measure cold boot, warm resume, idle CPU, sustained Safari, RAM, vCPU wakes, frame pacing and thermals on both target devices. Validate all three Duo postures, then establish the individual profiles.

## Build recovery and review

- [Baseline and candidate rebuild](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48896303853) at `25750e44b7ddef1ec89d5fdeef42ee9408bc628c`. Baseline tree `8dfaf3dfa808afea41781ebf3449541c30f417ac`. Candidate tree `29e121af0fbda61f1a238e8236351acfd886d36f`.
- [Experimental profile rebuild](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48896348793) at `4426746170e623a01947f84b62bb34ecb34cb4a8`. Experimental tree `5c7ba09bd2da4664d32fa176d9f9c48118457880`. The earlier experimental attempt at the superseded engine pin was cancelled by the replacement.
- The 13-inch M4 and Duo presets are optional A/B configurations. The M4 starts at 60 Hz with the available executable cache and a 2 GB disk-backed spill file. Duo starts at 30 Hz with a 512 MB executable-cache cap and 512 MB of spill. Explicit settings override these defaults.

| Upstream change | Review disposition |
| --- | --- |
| #161, #218 | BlkDev9 already records guest-clock display timing at offset 0x68 and sleeps to refresh deadlines. It already tracks unrelated in-flight indirect-branch fills to avoid unnecessary remote TLB acknowledgements, with range invalidation and an optional full TLB clear. Preserve these implementations. |
| #186, #196 | The foundation already has a segmented ring, per-segment eviction and branch-cache invalidation. The #196 checked-reuse branch is also the base of #197/#198/#200. Evaluate isolated commits against persistent-plan replay and eviction before porting. |
| #187, #188, #207 | The fork already parses PVG page lists, has Metal binary pipeline archives and defers mapper unmap acknowledgements until GPU work drains. Compare narrower remaining mapping and task lifetime differences, with existing mapper tests as the guard. |
| #190, #193, #217, #240 | The fork already implements Duo edge-to-edge UI, several display sizes and native touch. Compare mode negotiation, external-display native sizing and hover/button delivery after validating guest rendering under the different Duo layouts. #193 supplies test observations. |
| #197, #198, #200 | Stacked series includes VM lifecycle, storage, resume and native Metal presentation. These overlap existing pause, background and render machinery. Port only independently testable improvements. |
| #211, #214 | Address reservation and memory pressure overlap the fork's high-address release and memory budgeting. Test headroom with the actual memory limit before applying new thresholds or background behavior. |
| #232 | BlkDev9 already drains the scan thread before teardown. The separate bounds-snapshot improvement for the flattened device-tree walker remains to reconcile with the fork's identity rewriting. |
| #241, #242 | Inspect texture copy ordering and dispatch dimensions against the existing replay renderer. Require on-device icon and shadow checks before release. |
| #246 | Guest-free replay-cost microbenchmark. Needs Metal and measures submission overhead only. |
| #206 | Experimental Rosetta changes touch atomics, memory ordering and translator flags. Keep isolated for separate guest validation. |
| iDream v0.0.3 | GPS and Bonjour depend on host permission boundaries; mic and camera span virtio-snd and xHCI with on-demand host capture. Port as separate opt-in changes with focused lifecycle tests. |
| #247 and #248 | New iDream-derived identity and account work. #247 moved to `136515257a05e2b61b2f35a3b148fb18d8dd88d2` during review. #248 at `45d80a4185ade8d2a1f039c33475c7a9490696f6` stacks its UI over the earlier #247 tree. BlkDev9 already carries overlapping device-tree, serial and legacy VMM work. Track the linker follow-up and compare identity code independently of the passthrough features. |

The [device-tree follow-up patch](review/device-tree-bounds.mbox) ports the
flattened device-tree bounds snapshot from #232 and keeps BlkDev9's scan
teardown and identity rewriting. Its complete device-tree suite passed under
AddressSanitizer and UndefinedBehaviorSanitizer on Linux after correcting an
existing test fixture's copy length. The patch is outside the three IPA
variants. Next, apply it to a separate candidate for macOS ARM64 tests and a
physical guest boot check, then compare PVG fixes #241 and #242 against the
current renderer.

The selected ARM64 runner installed Xcode 27.2 (27B52) and reported iPhoneOS
SDK 27.2. The repaired host suites and the experimental Swift profile test
passed. Host and SDK verification do not measure OS 27.2.1 installation,
Duo postures or sustained thermals.

## Verified build outputs

| Variant | Host suites | IPA artifact | SHA-256 |
| --- | ---: | --- | --- |
| Baseline | 19 | [IPA](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48896303853/artifacts/16581772819) | `0b86b9b044c6b33da10e9679853add8205a3a6f39a4a72a093daa1669dae4194` |
| Upstream candidate | 20 | [IPA](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48896303853/artifacts/16581511186) | `a571580b562eae75f40e06ff09c42d0ff465526339dfed8faa90fbd8c9847266` |
| Experimental | 20 plus Swift profiles | [IPA](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48896348793/artifacts/16581906894) | `7ae321b33762dcc2ecff5d3eb4966b775a64b58dea0b4a96646025f3863e6594` |

All three jobs passed bundle validation. Downloaded IPA SHA-256 values matched
the reports. Matching source and full test output are in each run's reports
artifact. The publication step checks the artifact hashes and provenance again
before creating the prerelease.

## Published prerelease

[Henge Combined build preview 1](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/henge-combined-2026.12.11-preview.1)
contains all three IPAs, an archive per variant with full build logs, tests and
matching source, and the revision and checksum manifests. The release was
published by [Actions run 48898049237](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48898049237)
after rechecking all three IPA hashes. The installation instructions and
known issues are in the release notes.

## Thermal follow-up

The thermal branch uses the same 9bd376f BlkDev9 source and the verified
preview patches, including the opt-in device profiles. Its new display patch
is `d86ebae8028b02512fa03729b4b79ae983b019b0` and the expected final engine
tree, including the device-tree fix, is `bcc92e50484fec96a0145bbc97cc2ec264c2b51b`.
The native vblank ceiling is opt-in, preserves the guest's advertised display
mode, and uses a cooling interval. Details also offers local screen-off with
tap to wake. No throughput or temperature change is established on hardware.

Original build 129 was recovered from `stride-praline-2f-ai/henge-`
commit `99de47243c6caed1dac14c784b71ce935429571c`. Its [successful run](https://github.com/stride-praline-2f-ai/henge-/actions/runs/45369396041)
lists packaging and verification steps. The Actions artifact endpoint
currently lists no downloadable artifacts for that run. Its source still
contains the pinned build manifest, patches and performance notes. The local
display patch ports drawable detachment and avoids preview work when hot or
screen-off. The candidate keeps the Combined renderer and external-monitor
routing, and uses a host vblank ceiling in addition to presentation control.

The render efficiency branch adds two adaptations from the Build 129
performance work. Metal pipeline archive saves have one outstanding callback
and a bounded deadline. An optional screen setting skips repeated full hashes
of the same IOSurface in an unsubmitted GPU batch. The full hash remains
between submissions, and lock failures leave the copy eligible for retry.
Patch commit `36d5724159e438271f55a49b809afd49a9dea4f6` yields engine tree
`089c54fab3739dbdff9004dd965b130f11b6678a`. This branch requires real Safari
and video checks before recommending the new batching switch.

The sustained branch adds the checked instruction backing port from Build
129. The MMU hands a resolved RAM region to the JIT on the cold path and
for cached fetches where it can prove physical lookup order is unchanged.
Fetches are bounded by both the mapping and backing, and new blocks seed the
publishing vCPU's local cache. Ordered RAM lookup remains in effect on
overlap. Commit `8d99880e4d9d0eacf0bb50e791defaf96dd43621` yields tree
`86a1a43088dfc8e26b8281f684412deb06fe14b2`.

The CPU thermal branch adds a separate experimental scheduling ceiling. Guest
vCPUs request utility QoS during serious heat and background QoS during
critical heat. Recovery uses the same 45-second hysteresis as display
pacing. The VM keeps its topology and configured RAM. The app logs the
native request and its result. The published-preview iPad log showed roughly
2.9 core equivalents even across no-frame intervals, which motivates this
separate control. QoS is a host scheduling request and hardware cooling still
needs measurement. Commit `0e763d6e12784c8ae077ee53f202b77509a75bed` yields
tree `383e7b857133908440f262b942d3576fe41f3921`.

The first thermal run passed native and focused tests, then Xcode caught
the policy update in the pointer loop instead of the per-session loop.
The follow-up patch moves it to the session loop. The corrected engine
tree is `c73ecdc902cf373a253a7e64f5fedd10a37e7457`.
