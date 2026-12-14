# Henge Combined Ultimate

**[Download Henge-Combined-Ultimate.ipa](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/idream-0.0.3-session-217/Henge-Combined-Ultimate.ipa)** · [Prerelease, source and checksums](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-217) · [Test results](DEVELOPMENT_STATUS.md)

This community build starts from **iDream v0.0.3 build 212**. It keeps iDream’s renderer, Metal and VM engine. It adds manual pause, save, automatic reopen and an in-app startup screen. The earlier Combined graphics and tuning changes are excluded.

[Preview the startup screen](review/launch-1280x832.png) · SwiftUI render at 1280 × 832 from the ARM64 test job.

## Pause and reopen a Mac

1. In the running Mac, tap **ⓘ Details**. Choose **Pause Mac** for a break, then **Resume Mac** to continue. Pause alone holds the Mac in RAM.
2. Choose **Save & Close** and wait for My Macs before leaving the app. Allow room for a compressed memory snapshot plus temporary files. Tap **Resume** to reopen it manually.
3. To reopen the last save on the next app launch, turn on **Settings → Instant Resume → Resume Last Saved Mac on Launch**. This is optional. **Auto-Save State on Background** is separate and experimental. Manual saving and launch resume work with background saves off.
4. The loading screen shows a centered white Apple logo and a thin bar near the bottom. The bar advances at startup milestones. While waiting for JIT, tap the screen to reveal **My Macs**, then tap it to cancel. After about ten seconds without JIT the list opens automatically. Enable JIT, then tap **Resume**. Returning from another app does not launch a second Mac.
5. A successful restore consumes its save. Save again before quitting. A changed build, disk, host or VM settings can prevent restore. Keep the original files, reconnect external storage and restore the original settings before retrying. Discarding a snapshot loses its unsaved guest state.

## Install and start

1. Back up the virtual Mac and shut down the guest. The bundle ID is `com.henge.app`. Re-signing with the same ID can replace an earlier installation. Saved sessions are build-specific. Keep the disk and auxiliary storage together.
2. Check `Henge-Combined-Ultimate.ipa` with `shasum -a 256 Henge-Combined-Ultimate.ipa` against the release checksum. The IPA is ad-hoc signed. Use a sideloading method that supports the target OS, a valid personal provisioning identity and compatible signing of the app, its JIT helper extension and embedded framework. Enable Developer Mode if the installation requires it. Preserve the debugger attachment entitlement. Increased memory and extended address space are subject to provisioning. Unsupported private signing privileges cannot be assumed.
3. Choose the JIT method supported by that installation. Built-in StikJIT requires pairing and its helper. External StikDebug needs Henge's script. Follow the in-app connection instructions. LiveContainer has different limits and cannot use the embedded helper in the same way. Keep pairing records private.
4. Obtain the required guest software separately, subject to its license. No Apple boot firmware or macOS installer ships in the IPA. The small sample disk image contains loader test programs. Start with a new test Mac or a backup. The app can download a restore image to a selected folder in Files. Keep that drive connected throughout the install. Guest disks remain local.
5. For file sharing or native multitouch, use the guest setup action in session details and allow the helper inside the guest. Clipboard sync in each direction is optional. A guest is a trust boundary. Only share files and sensors with guests and programs you trust.

## Rebuild and verify

Run **iDream manual sessions** on GitHub with the [pinned workflow](.github/workflows/idream-session.yml). It requires an ARM64 macOS runner and iPhoneOS SDK 27.2 or newer. The older Combined workflow uses a different source base. To reconstruct this version from the repository root, use a clean checkout and run

```sh
git clone https://github.com/JacobSalih/iDream.git Henge
git -C Henge switch --detach 6c70d830263d7501013c809c4f2661c66c26ddab
(cd Henge && bash ../ci/idream-apply.sh)
git -C Henge rev-parse 'HEAD^{tree}'
cat ci/idream-tree
```

The hashes must match. The [build record](DEVELOPMENT_STATUS.md) documents the tests, limitations and provenance. The release tag identifies the integration commit. The IPA stamp identifies the reconstructed iDream revision. The companion archive includes the complete app source under `build/reports/henge-source.tar.gz`, integration and Husk archives, dependencies, logs and test results. The workflow stamps the app and extension version at build time.

## Credits and distribution

This is an independent modification of [JacobSalih’s iDream](https://github.com/JacobSalih/iDream), based on Henge by Leviidev and contributors. Thanks to the Henge and iDream communities for the original implementation and upstream work. The [historical review](review/README.md) covers BlkDev9, stride-praline-2f-ai and earlier Combined work. This app is distributed under [GPL version 3](release/COPYING-GPL-3.0.txt), with iDream’s GPL-3.0-or-later notices and upstream files retained. The [original Henge license](LICENSE) also remains in the repository. No warranty is provided. Keep the notices, license and corresponding source available when redistributing. Individual dependencies retain their own terms, including StosSign and its Swift packages. Husk supplies the unmodified [StikJIT 1.9.0](https://github.com/StikDebug/StikJIT/tree/1.9.0) framework under MPL-2.0 (source tag `32287268fa5824f9edce4cb359f5833ce0cf7b00` is included in the release archive), pairing code, and scripts for the GLib, libintl, PCRE2 and libslirp builds.
