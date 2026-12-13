# Henge Combined Ultimate

## 13 December 2026 UTC

[GitHub Actions build](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49136751434) produced a single [IPA artifact](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49136751434/artifacts/16686645073). [Distribution page](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/henge-combined-ultimate-2026.12.13-webkit) · [Installation](README.md) · [Engineering](ENGINEERING.md) · [Review](review/README.md) · [Previous record](review/status-before-webkit.md)

| Item | Value |
| --- | --- |
| Filename | `Henge-Combined-Ultimate.ipa` |
| IPA SHA-256 after extraction | `35da8c11da78752b4c846bbee0c51e2fea817bda7903fd9f7e0635b99b8d741b` |
| Integration | [`45e2370ad997b43c03b765d8707a109f413a95c2`](https://github.com/stride-praline-2f-ai/Henge-Combined/commit/45e2370ad997b43c03b765d8707a109f413a95c2) |
| Engine | `e519b561f332b5a88b0a400bbed234871df3c468` |
| Engine tree | `7591f4ac2b518ff9a11a10e86926a4cab55be324` |
| Husk | `a1c8039673101202e96566110d407ff9408cd3a1` |
| StikJIT 1.9.0 | `32287268fa5824f9edce4cb359f5833ce0cf7b00` |
| Toolchain | GitHub ARM64 macOS, Xcode 27.2 (27B52), iPhoneOS SDK 27.2 |
| Installation | Ad-hoc signed, com.henge.app, iOS 17 deployment target. Personal re-signing and JIT required. |

## What changed

The [preceding release](review/status-before-webkit.md) reproduced from its pinned base. The [WebKit patch series](patches/webkit.mbox) follows all of its engine changes. The [comparison](review/README.md#webkit-and-colour-follow-up) covers the current four projects, including six newer BlkDev9 commits. The inventories cover 55 branches, 2,648 repository history entries and 175 pull requests. One of the 290 listed forks remained inaccessible. These are inventory counts. They do not imply a manual line review of every historical change.

The renderer selects one backing for each exact guest layout and page vector. On GPUs supporting Apple9, both b3a8 plane views must pass preflight together for direct access. Otherwise the renderer uses one shared IOSurface. A completed Metal transfer can survive the last mapping disappearing. Guest writes invalidate old hashes and retired texture objects cannot copy back into recycled memory. The boot image declares sRGB and the full-brightness live layer is opaque. The existing display transfer curve is retained.

## Build and validation

* Run 49135797042 passed the host and extended regressions before the added retirement checks and shader fixtures superseded it. Its queued pairing and CPU runs were cancelled. Build 49136161588 tested ordered writeback before the final change to the BGR10_XR fast path. The release uses all four successful workflows at the new commit.
* Metal validation exercised 4,096 packed colour pixels and their separate alpha bytes, producer retirement, a CPU clearing alpha, two-plane video, changed physical pages and strides, missing backing, padding, remap and fresh upload. The offscreen shaders and CPU capture each checked BGRA channels and half-float midtones. The runner reported `host selected shared IOSurface`. The path selected on either target still requires device confirmation.
* The final engine reproduced with 1,134 tracked files, no merge markers and no duplicate definitions in the scanned C and Swift files. The eight [portable sanitizer programs](tests/portable/run.sh) passed, including all eight injected mandatory RAM allocation failures and a successful retry. [Linux log](review/linux-sanitizers.log). The revised USB controller and surface helper passed GCC analysis.
* The main build passed the 26 native regression executables, including 504 device, 227 MMU, 100 exception, 166 legacy VMM, 33 surface and 36 mapper checks. The alternate fetch configuration, touch, disk preparation, pressure, display routing, keyboard, guest communication and thermal policy checks passed. The lifecycle job exercised 12 power cycles, three failed boots, suspend and resume, DNS teardown, six Metal cycles, 768 executions and 192 mapper unmaps.
* [Production CPU](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49136751598) tested grouping, superblocks, local reclamation, revival and both page-end policies. [Pairing](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49136750925) and [window checks](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49136751605) passed at the same integration commit. The SwiftUI window check uses the macOS host's New Window action. Standalone SwiftUI and Catalyst apps still require a Mac guest.
* The application passed SDK type checking, selected Clang analyses, ZIP and nested signature validation, ARM64 and linked library inspection, entitlement comparison, resource checks and privacy metadata checks. Swift 5 mode retains concurrency and deprecation warnings. The tests do not prove absence of races, mapping faults or memory pressure termination.

## Verification still requiring devices

No physical M4 iPad, Duo, guest macOS image, signing identity or firmware was used. Installation, JIT activation, guest startup, real Safari output, shadows, icons, live folding, laptop posture, external screens, input and sensors, temperature, battery and Speedometer remain unverified on 27.2.1. The host exercised the IOSurface path. Its GPU did not select direct BGR10_XR rendering. The direct path requires both texture probes on the actual device. See [engineering notes](ENGINEERING.md) for profile choices and measurement conditions.

## Continue from this build

Use the [rebuild instructions](README.md#rebuild) and check the tree above. The release manifest selects one build and three matching regression runs. The publication workflow verifies the signed package and source, challenges the verifier with three altered copies, checks draft downloads and publishes a prerelease. For a later revision use a fresh tag and pin the new runs, engine tree and IPA digest. Keep previously published bytes unchanged.

## Public verification · 13 December 2026 UTC

[Publication 49137815810](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49137815810) passed. The [public IPA](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/henge-combined-ultimate-2026.12.13-webkit/Henge-Combined-Ultimate.ipa) is 9,048,479 bytes. The draft and unauthenticated public downloads both matched the build digest above. The verifier rejected modified JavaScript, CPU architecture and engine stamps. Independent verification of the published application confirmed 32 ZIP entries, 21 resource seals, ARM64, the expected build stamp and entitlements.

All four public assets matched GitHub's recorded sizes and SHA-256 hashes. The [source and test archive](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/henge-combined-ultimate-2026.12.13-webkit/Henge-Combined-Ultimate-source-and-tests.tar.gz) has SHA-256 `7295c892f69f94a89176c7ce45221ca7b1f8ed0acf7e817379d25c2124e0645e`. Its 1,134 engine files, 55 integration files, 3,602 Husk files and 25 StikJIT files matched local archives from the pinned Git revisions, including executable flags and symlink targets. The release tag resolves to the integration commit above.

For a hardware follow-up, start the guest from a full shutdown, check Safari text and images after scrolling and switching windows, then compare a grey ramp and saturated patches with the same macOS profile, brightness and display settings. Record the GPU path and whether a blank tile reappears after remapping. Do not infer hardware performance from host-only tests.
