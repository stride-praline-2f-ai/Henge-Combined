# Henge Combined Ultimate

Integration history for 12 December 2026 UTC. The build branch is `codex/ultimate`. Earlier variants and investigations are archived in [previous status](review/previous-status.md). The current workflow builds one ARM64 application.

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
