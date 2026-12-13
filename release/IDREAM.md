# iDream v0.0.3 with manual sessions and automatic reopen

This independent community build uses the source stamped inside JacobSalih’s official iDream v0.0.3 build 212. The iDream renderer, Metal path, input code and virtual machine engine are unchanged. Earlier Combined graphics patches are excluded.

- Tap **ⓘ Details → Pause Mac** for an in-memory pause. Choose **Resume Mac** to continue.
- Choose **Save & Close** to write a session to storage. Wait until My Macs appears before leaving. Each restore consumes one save.
- Enable **Settings → Instant Resume → Resume Last Saved Mac on Launch** to reopen the last valid save on the next launch. It is off by default and independent of automatic background saves. JIT must be available. Tap **My Macs** during the wait to cancel.
- A black screen, system Apple symbol and slim activity bar appear while the session loads. The guest handles its own boot display.

**Before installing**, shut down the guest in the old version and back up its disks. Previous saves are build-specific. The bundle ID is `com.henge.app` and installation may replace another copy. The ad-hoc IPA requires personal re-signing with the helper extension and framework, compatible provisioning, and working JIT. Supply your own licensed guest software. No Apple firmware, macOS installation image or personal credentials are included.

This is a prerelease. Real-device installation, Safari page rendering, colour accuracy, guest resume, speed and thermals remain unverified. Background saving is experimental. Keep independent backups.

[Installation and rebuild instructions](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/README.md) · [Build and test record](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/DEVELOPMENT_STATUS.md) · [GitHub Actions](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49143558336)

The companion source archive includes the modified iDream source, integration scripts, dependency sources, logs, tests, and licenses. Credit to JacobSalih, Leviidev and the Henge, iDream, Husk, StikJIT and StosSign contributors. Distributed under GPLv3 with individual third-party terms retained. No warranty.

IPA SHA-256 is `d4a601e938325ae310d0d8ca184ead4790634b40772ff05e9078dbf08a6243a4`.
