# Henge Combined Ultimate

## 13 December 2026 UTC

[GitHub Actions build](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49129907882) produced a single [IPA artifact](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49129907882/artifacts/16683580745). [Distribution page](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/henge-combined-ultimate-2026.12.13) · [Installation](README.md) · [Engineering](ENGINEERING.md) · [Review](review/README.md) · [Previous record](review/status-2026-12-12.md)

| Item | Value |
| --- | --- |
| Filename | `Henge-Combined-Ultimate.ipa` |
| IPA SHA-256 after extraction | `886e091254b0ff2c99a73100c355e2cfb6d0a69fd020ca9c2f9c30d74933b9c6` |
| Integration | [`3cb80fec00ac8c644d1a354b042b048f9efc3bcf`](https://github.com/stride-praline-2f-ai/Henge-Combined/commit/3cb80fec00ac8c644d1a354b042b048f9efc3bcf) |
| Engine | `ae50a96ac24763a0aed1dfbf3610ecb23e727d04` |
| Engine tree | `08b47ff9442f352273d6d744fc4bdea6281debef` |
| Husk | `a1c8039673101202e96566110d407ff9408cd3a1` |
| StikJIT 1.9.0 | `32287268fa5824f9edce4cb359f5833ce0cf7b00` |
| Toolchain | GitHub ARM64 macOS, Xcode 27.2 (27B52), iPhoneOS SDK 27.2 |
| Installation | Ad-hoc signed, com.henge.app, iOS 17 deployment target. Personal re-signing and JIT required. |

## What changed

The 12 December engine reproduced exactly before integration. The [December patch series](patches/dec13.mbox) applies seven commits on top of it. The new review covers iDream v0.0.3, 87 additional BlkDev9 commits, upstream PRs through #250 and issue #252, and refreshed fork heads. The branch, commit, PR, discussion, file, release, fork and workflow inventories live in [review](review/README.md). Git returned repository not found for NtQueryObjectName/Veyron. The review combines automated comparisons with targeted source inspection. It cannot establish that every historical alternative performs worse.

The ARM64 translator omits the redundant full-width page-tail test and shortens the optional exact path. The GPU bounds views to the guest allocation and copies valid partial rows. Matching planar strides allow one bounded copy. The camera path handles noncontiguous buffers, validates stream readiness before encoding, preserves VGA dimensions and leaves audio session management alone. USB speed identifiers and touch Scan Time metadata were corrected. CPU and refresh ceilings now recover independently below each threshold. VM startup rejects incomplete mappings and unwinds failed device creation.

## Build and validation

* Runs 49128833940, 49128833969 and 49128842471 passed. Run 49128833950 was superseded by the mapped-row and recovery changes. Run 49129097864 passed. A separate GCC analysis identified an unchecked xHCI allocation. The final revision fixes that path and related construction errors. The superseded IPAs were excluded from publication.
* The final engine reproduced with 1,133 tracked files, no merge markers and no duplicate definitions in the scanned C and Swift files. The eight [portable sanitizer programs](tests/portable/run.sh) passed, including all eight injected mandatory RAM allocation failures and a successful retry. [Linux log](review/linux-sanitizers.log). The revised USB controller and surface helper passed GCC analysis.
* The main build passed the 26 native regression executables, including 504 device, 227 MMU, 100 exception, 166 legacy VMM, 33 surface and 36 mapper checks. The alternate fetch configuration, touch, disk preparation, pressure, display routing, keyboard, guest communication and thermal policy checks passed. The lifecycle job exercised 12 power cycles, three failed boots, suspend and resume, DNS teardown, six Metal cycles, 768 executions and 192 mapper unmaps.
* [Production CPU](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49129908154) tested grouping, superblocks, local reclamation, revival and both page-end policies. [Pairing](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49129907578) and [window checks](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49129908117) passed at the same integration commit. The SwiftUI window check uses the macOS host's New Window action. Standalone SwiftUI and Catalyst apps still require a Mac guest.
* The application passed SDK type checking, selected Clang analyses, ZIP and nested signature validation, ARM64 and linked library inspection, entitlement comparison, resource checks and privacy metadata checks. Swift 5 mode retains concurrency and deprecation warnings. The tests do not prove absence of races, mapping faults or memory pressure termination.

## Verification still requiring devices

No physical M4 iPad, Duo, guest macOS image, signing identity or firmware was used. Installation, JIT activation, guest startup, real Safari output, shadows, icons, live folding, laptop posture, external screens, input and sensors, temperature, battery and Speedometer remain unverified on 27.2.1. Host-only IOSurface fallback writeback and unvalidated direct mapping shortcuts were excluded. See [engineering notes](ENGINEERING.md) for profile choices and measurement conditions.

## Continue from this build

Use the [rebuild instructions](README.md#rebuild) and check the tree above. The release manifest selects one build and three matching regression runs. The publication workflow verifies the signed package and source, challenges the verifier with three altered copies, checks draft downloads and publishes a prerelease. For a later revision use a fresh tag and pin the new runs, engine tree and IPA digest. Keep previously published bytes unchanged.

## Publication verified · 13 December 2026 UTC

[Publication job 49131203972](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49131203972) verified the package and draft, then published the [IPA](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/henge-combined-ultimate-2026.12.13/Henge-Combined-Ultimate.ipa) and [corresponding source and reports](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/henge-combined-ultimate-2026.12.13/Henge-Combined-Ultimate-source-and-tests.tar.gz). The tag resolves to 3cb80fec00ac8c644d1a354b042b048f9efc3bcf.

The local GitHub CLI encountered HTTP 403 following an Actions storage redirect during the earlier build. The runner downloaded the selected artifacts successfully. A separate unauthenticated download of all four public assets matched GitHub's digests and the published checksum list. The IPA was 9,041,926 bytes. The source archive was 83,805,261 bytes with SHA-256 `3738c61e851e81436da99d86595b0e6e47a549bfaf8cfad6c4c3200f3945b76b`. All 32 ZIP entries and 21 signed resource hashes passed. The verification suite rejected changed JavaScript, a changed ARM64 header and a changed engine stamp.

Compared public source archive contents, executable flags and links with fresh Git archives. All 1,133 Henge files, 44 integration files, 3,602 Husk files and 25 StikJIT files matched. The [Actions inventory](review/actions.tsv) now covers 43 runs through publication. The source branches were checked again during final compilation. Physical device validation and access to the unavailable fork remain outstanding.
