# Henge Combined Ultimate

Active work on 12 December 2026 UTC. The build branch is `codex/ultimate`. Earlier variants and investigations are archived in [previous status](review/previous-status.md). The current workflow builds one ARM64 application.

Use `ci/apply.sh` from a clean checkout of BlkDev9/Henge at `9bd376f843979e1857901ccf70a80773cd618078`. It verifies the reconstructed engine tree against `ci/engine-tree`. Husk is pinned in the workflow. The last patch includes Metal, Duo, live display, touch, iDream peripherals, thermal scheduling, optional Rosetta and GL and external restore storage changes.

## Investigation log

* Runs 48912157291 and 48912525575 exposed a blocking touch readiness poll and a helper heartbeat fixture ending before the sender. The waiting response now returns immediately before takeover and the fixture covers the full sender window.
* Run 48912943965 passed iOS type checking, native regressions and VM and DNS lifecycle tests. Standalone resize required a CoreGraphics import. The virtual GPU caught a list flag accepted as a pixel page. Metal now uses the same checked page walker as the C tests. Recheck both page layouts on the GPU.
* Packaging, final verification and publication pending. No physical device metrics are available.
