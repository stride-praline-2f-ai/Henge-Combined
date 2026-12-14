# iDream v0.0.3 · Mac startup screen · Build 217

This independent community build uses the source stamped inside JacobSalih’s official iDream v0.0.3 build 212. The iDream renderer, Metal path, input code and virtual machine engine are unchanged. Earlier Combined graphics patches are excluded.

- Tap **ⓘ Details → Pause Mac** for an in-memory pause. Choose **Resume Mac** to continue.
- Choose **Save & Close** to write a session to storage. Wait until My Macs appears before leaving. Each restore consumes one save.
- Enable **Settings → Instant Resume → Resume Last Saved Mac on Launch** to reopen the last valid save on the next launch. It is off by default and independent of automatic background saves. JIT must be available. During the wait, tap anywhere to reveal **My Macs**, then tap it to cancel.
- The startup screen now has a centered white Apple logo on black and a slim bar near the bottom. It fills from the left as the app prepares and restores a session. These are milestones without a percentage estimate. Reduce Motion removes the animation. The guest controls the display once its first frame arrives.

[Startup preview at 1280 × 832](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/review/launch-1280x832.png) · SwiftUI render from the ARM64 test job.

**Before installing**, shut down the guest in the old version and back up its disks. Previous saves are build-specific. The bundle ID is `com.henge.app` and installation may replace another copy. The ad-hoc IPA requires personal re-signing with the helper extension and framework, compatible provisioning, and working JIT. Supply your own licensed guest software. No Apple firmware, macOS installation image or personal credentials are included.

This is a prerelease. Real-device installation, Safari page rendering, colour accuracy, guest resume, speed and thermals remain unverified. Background saving is experimental. Keep independent backups.

[Installation and rebuild instructions](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/README.md) · [Build and test record](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/DEVELOPMENT_STATUS.md) · [GitHub Actions](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49277836414)

The companion source archive includes the modified iDream source, integration scripts, dependency sources, logs, tests, and licenses. Credit to JacobSalih, Leviidev and the Henge, iDream, Husk, StikJIT and StosSign contributors. Distributed under GPLv3 with individual third-party terms retained. No warranty.

IPA SHA-256 is `f1afc19048daca4cd49cf724e9dff15e0c3c7933e7b4d3fd1702c11d71d676ce`.
