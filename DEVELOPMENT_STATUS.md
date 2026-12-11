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

## Experimental profiles

The opt-in device profile switch is available on the 13-inch M4 and iPhone Duo.
The M4 preset starts at 60 Hz with the available executable cache and 2 GB of
disk-backed translation spill. The Duo preset starts at 30 Hz with a 512 MB
executable-cache cap and 512 MB of spill. Manual settings and the existing
environment file overrides take priority. The presets are initial A/B
configurations. They carry no measured throughput or thermal claims, and the
switch defaults to off. The experimental build adds a Swift settings test as a
gate before IPA packaging.
