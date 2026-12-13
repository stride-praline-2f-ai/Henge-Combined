# Henge Combined Ultimate

## 13 December 2026 UTC · integration and ARM64 validation

Reconstructed the 12 December engine at 0ee5dbaa and applied patches/dec13.mbox. The new engine tree is pinned in ci/engine-tree. Review includes 20 later iDream commits through 009afc0, 87 BlkDev9 commits through 09bba4e, upstream #249 and #250, and updated fork heads. Changes include ARM64 page-end branches, bounds-checked Metal plane copies, USB descriptors, chained camera transfers, capture sizing and backpressure. Portable sanitizer checks passed for 33 surface tests and the USB test with a Linux memory and PCI fixture. The full ARM64 build, production configuration, standalone and pairing reports must pass before publication. Earlier results below apply only to the previous package.

The first production CPU suite, pairing tests and standalone checks passed on bff8ab8. Superseding that revision to enforce separate recovery intervals for serious and critical temperatures and to correct mapped texture bounds and copy-only layouts from issue 252. Engine 6b52e30441b13cd42e1b1284261b1384c2a9662f reproduced locally from a clean checkout. The exact page-end recheck is also exercised under the production configuration.

Build 49129097864 completed successfully. A separate GCC analyzer pass found an unchecked allocation in the USB controller. The next revision also handles PCI capacity, partial device construction, failed RAM table allocation, and metadata cleanup. The device tests cover rejected RAM ranges and seven full-bus failures. The earlier IPA is excluded from publication.

## Validated ARM64 build · 12 December 2026

The selected [build](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48915836520) passed both jobs. [Download the Actions artifact](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48915836520/artifacts/16592050186) or use the [prerelease](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/henge-combined-ultimate-2026.12.12). The Actions ZIP wraps the IPA. The checksum below applies to the extracted IPA. See [installation](README.md), [technical notes](ENGINEERING.md) and the [provenance record](review/README.md).

| Item | Value |
| --- | --- |
| File | `Henge-Combined-Ultimate.ipa` |
| SHA-256 | `7f622b0b489a7209fd76f3ad27374f94c8bef97ee7ddefcd629a3fe3b824844d` |
| Integration | [`5618e5bdcf9a11f99d29426fa7ae68595cbe232e`](https://github.com/stride-praline-2f-ai/Henge-Combined/commit/5618e5bdcf9a11f99d29426fa7ae68595cbe232e) |
| Reconstructed engine | `0ee5dbaa4fecf4ac7bc58c75055ba7e3f2fd419f` |
| Engine tree | `256231278f92f838dcbd1e059059b79331f43aaf` |
| Husk | `a1c8039673101202e96566110d407ff9408cd3a1` |
| Toolchain | ARM64 GitHub runner, Xcode 27.2 (27B52), iPhoneOS SDK 27.2 |
| Package | `com.henge.app`, iOS deployment target 17.0, ad-hoc signing |

## Publication verified

[Publication run 48917060559](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48917060559) checked the draft assets and published one [IPA](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/henge-combined-ultimate-2026.12.12/Henge-Combined-Ultimate.ipa). The tag resolves to the integration commit above. A separate public download of all four release assets matched the GitHub asset digests and checksum file. The IPA was 9,041,266 bytes. The [source and reports](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/henge-combined-ultimate-2026.12.12/Henge-Combined-Ultimate-source-and-tests.tar.gz) were 83,685,241 bytes with SHA-256 `4ec82487cb6d4a88c3c1770e1b12939f250e886d075b631c59a48a0cf6aef240`.

The independent check verified all 32 ZIP entries, arm64 binaries, resource integrity, build stamp and embedded entitlements. Seven private-key markers in the app are empty paired format strings matching the vendored Mbed TLS PEM definitions. None contained key data. The Henge, integration, Husk and StikJIT source archive entries were compared with Git archives for their exact commits, including file bytes, executable flags and links. No public download or source mismatch was found.

## Verification record

* All 26 native regression executables passed. These included 227 MMU, 100 exception, 493 device, 166 legacy VMM, 27 surface-page and 36 GPU mapper checks. Auxiliary flag tests covered 40 seeds and three programs in two modes. The alternate fetch layout also passed.
* [Production CPU options](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48915692446) exercised the same engine tree with grouping, superblocks, local chain reclamation and block revival enabled. See the eviction findings below.
* Device profile selection, heat and CPU limits, memory reserve and recovery, Duo sizing, external routing, keyboard, mouse, multitouch, guest connection and restore storage tests passed. Disk preparation tested 64, 128, 256 and 512 GiB sparse images and interrupted installs.
* The lifecycle job performed 12 VM power cycles, three intentionally failed starts and a suspend/resume, plus DNS teardown. The virtual Metal device completed six cycles, 768 executions and 192 unmaps. The empty-submit benchmark completed. These checks do not exercise macOS Safari, icons or compositor output in the guest.
* [Window tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48916759543) and [pairing library](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48916095479) have their own reports. CLI loader, disk import and framework tests are in the build reports.
* Whole-module Swift 5 type checking passed with warnings, including deprecated APIs, implicit captures, actor isolation and a non-Sendable pairing handle. The project is not Swift 6 clean. Clang analysis of the five selected C units produced no warnings. Address and undefined-behavior sanitizers covered the device-tree fixture on macOS and selected portable components on Linux. This does not exclude other races or memory errors.
* The IPA passed ZIP validation, strict nested signature checks, entitlement comparison, ARM64 and linked-library inspection, privacy descriptions and resource checks. The embedded extension and StikJIT framework must be signed with the application. Provisioning may restrict entitlements.
* No physical iPad Pro M4 or iPhone Duo, guest image or personal signing credentials were used. Installation, guest boot and rendering, folding, Stage Manager, forwarding, thermal behavior, battery and Speedometer on 27.2.1 remain unverified.

## Reproduction and continuation

`release/ultimate.tsv` pins the build run, integration commit, engine tree, IPA hash and three supplementary runs. Publication checks the run identities and report files and downloads the draft assets for verification. The tag points to the compiled integration revision. Main also includes release checks and documentation. For future changes, reconstruct the engine as in the README, refresh the review and tree pin, run the workflows on the new revision and select a fresh tag. Preserve these release assets.

## Integration history for 12 December 2026 UTC

The build branch is `codex/ultimate`. Earlier variants and investigations are archived in [previous status](review/previous-status.md). The current workflow builds one ARM64 application.

Use `ci/apply.sh` from a clean checkout of BlkDev9/Henge at `9bd376f843979e1857901ccf70a80773cd618078`. It verifies the reconstructed engine tree against `ci/engine-tree`. Husk is pinned in the workflow. The Ultimate patch series includes Metal, Duo, live display, touch, iDream peripherals, thermal scheduling, optional Rosetta and GL and external restore storage changes.

## Investigation log

* Runs 48912157291 and 48912525575 exposed a blocking touch readiness poll and a helper heartbeat fixture ending before the sender. The waiting response now returns immediately before takeover and the fixture covers the full sender window.
* Run 48912943965 passed iOS type checking, native regressions and VM and DNS lifecycle tests. Standalone resize required a CoreGraphics import. The virtual GPU caught a list flag accepted as a pixel page. Metal now uses the same checked page walker as the C tests. Recheck both page layouts on the GPU.
* These runs were internal checkpoints. No device metrics are available for this build.

Run 48913472764 passed both Metal layouts, the replay benchmark, host tests, Swift fixtures, SDK checking and lifecycle checks. Superseded during dependency preparation. The next run adds muns5965 JIT allocation fixes, PR 129, VM-scoped power release, automatic pressure recovery with complete host-page checks and standalone loader, installer, ARM64 benchmark and Clang analysis jobs.

Run 48913812394 passed JIT reservations, pressure, VM, Metal, and translation checks. The disk test stub lacked three Retina dimensions. The next revision fixes the fixture, rejects null/overflowed GPU page comparisons identified by Clang, uses single option reads, and includes the latest upstream device-tree and shutdown changes. Signature validation now also verifies resources and privacy metadata. Rust, networking and GLib dependency source is included in the report.

Run 48914305566 passed the SDK and lifecycle job, including installer disk preparation, standalone loader, multi-page Metal scanout, teardown, ARM64 benchmarks and Clang analysis. The new BlkDev9 mouse-wheel fix 8a57b724 was published after checkout. The next build integrates that fix with the camera port and tests preservation of pending wheel deltas. It also uses the guest-acknowledged size for zoom tracking and guards against stale location delivery after permission revocation.

The a094e2b package passed Apple's strict signature verification, then run 48914305566 correctly stopped because the entitlement comparison attempted to parse codesign's display output as a plist. The checker now reads the indexed XML slot directly from the signed ARM64 binary after codesign verification. It matched all four expected values on the earlier public candidate used as a fixture. Linux ASan and UBSan passed the device-tree, PVG hash, page walk, linear-layout, replay-work and GL descriptor tests. The next release gate requires the complete checks on the new package.

The combined production settings in run 48915316796 exposed a segment-zero ownership bug missed by the plain host configuration. Site-less slots now follow the explicit unchain path. The ring workload checks local reclamation in the optimized configuration and explicit unchaining otherwise. A deterministic mixed test checks the exact unchain count, every target and the entire free list in both configurations.

[Shipping settings run 48915692446](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48915692446) passed with engine tree `256231278f92f838dcbd1e059059b79331f43aaf`. In 120,510 small-ring evictions, 128 exits were reclaimed locally with no full flushes. The mixed test passed and the earlier site-less regression passed unchanged. The run covered 12 translated programs at two seeds, 12 memory programs in four modes and MMIO, 227 MMU and 100 exception checks, allocator reservations, shutdown and persistent cache tests. Local reconstruction yielded `0ee5dbaa4fecf4ac7bc58c75055ba7e3f2fd419f`, with matching tree, no duplicate definitions or merge markers and clean sanitizer runs.


Run 48915204420 passed both jobs, including signature validation with indexed entitlements and source archiving. Its engine predates the segment-zero repair and is excluded from publication. The subsequent [pairing tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48916095479) passed all five Rust cases, including cancellation and a silent peer. The helper session is freed on the main queue after the worker returns. Cancellation uses the Rust library's atomic flag.

The standalone window checks first passed AppKit but timed out on SwiftUI. Run 48916141322 confirmed native SwiftUI displayed its window. The loaded program had no missing symbols and reached the macOS application event loop. The Henge app glue opened the AppKit bundle, reported its identifier, delivered both button actions and terminated cleanly. The standalone iOS mode explicitly excludes SwiftUI and Catalyst applications. The dedicated macOS host tests are separate from iOS app support.

The macOS test continued to wait when only the bundle lookup or launch metadata changed (runs 48916315116 and 48916533600). In [48916759543](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48916759543), the dedicated AppKit-linked host reported zero windows and an inactive app. It invoked the loaded app's standard New Window menu action. The unchanged SwiftUI example then reported one visible window and the correct bundle identifier. All five cases passed, including the unmodified iOS AppKit glue compiled on macOS. Automatic window opening in a bare command-line host still does not work for that SwiftUI example. The test host patch only applies to the macOS test tool. It changes no IPA inputs.
