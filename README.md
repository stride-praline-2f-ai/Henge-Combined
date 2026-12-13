# Henge Combined Ultimate

**[Download Henge-Combined-Ultimate.ipa](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/download/henge-combined-ultimate-2026.12.13-webkit/Henge-Combined-Ultimate.ipa)** · [Prerelease, source and checksums](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/henge-combined-ultimate-2026.12.13-webkit) · [Test results](DEVELOPMENT_STATUS.md)

This WebKit update changes how Metal shares and returns colour and alpha planes. It requires personal re-signing and JIT. The ARM64 build and automated checks passed. Installation, guest compatibility and thermal performance on iOS and iPadOS 27.2.1 still need physical device validation.

An ARM64 iOS build of Henge for running a virtual Mac or individual supported Mac programs. This repository pins the source and applies reviewable patches in order. The [development record](DEVELOPMENT_STATUS.md) identifies the build and its verification status. The [release list](https://github.com/stride-praline-2f-ai/Henge-Combined/releases) holds published builds.

## Install and start

1. Back up the virtual Mac and shut down the guest. The bundle ID is `com.henge.app`. Re-signing with the same ID can replace an earlier installation. Saved sessions are build-specific. Keep the disk and auxiliary storage together.
2. Check `Henge-Combined-Ultimate.ipa` with `shasum -a 256 Henge-Combined-Ultimate.ipa` against the release checksum. The IPA is ad-hoc signed. Use a sideloading method that supports the target OS, a valid personal provisioning identity and compatible signing of the app, its JIT helper extension and embedded framework. Enable Developer Mode if the installation requires it. Preserve the debugger attachment entitlement. Increased memory and extended address space are subject to provisioning. Unsupported private signing privileges cannot be assumed.
3. Choose the JIT method supported by that installation. Built-in StikJIT requires pairing and its helper. External StikDebug needs Henge's script. Follow the in-app connection instructions. LiveContainer has different limits and cannot use the embedded helper in the same way. Keep pairing records private.
4. Obtain the required guest software separately, subject to its license. No Apple boot firmware or macOS installer ships in the IPA. The small sample disk image contains loader test programs. Start with a new test Mac or a backup. The app can download a restore image to a selected folder in Files. Keep that drive connected throughout the install. Guest disks remain local.
5. For file sharing or native multitouch, use the guest setup action in session details and allow the helper inside the guest. Clipboard sync in each direction is optional. A guest is a trust boundary. Only share files and sensors with guests and programs you trust.

See [engineering notes](ENGINEERING.md) for defaults, experimental features and limitations, [source review](review/README.md) for integration decisions, and [license](LICENSE) for GPL terms.

## Rebuild

Run the **Henge Combined Ultimate** workflow on GitHub. It requires an ARM64 macOS runner with Xcode and iPhoneOS SDK 27.2 or later, XcodeGen, Homebrew build dependencies and the Rust iOS target. The workflow compiles host tests, checks the entire Swift module, builds restore and pairing dependencies and packages one app. Publishing requires a separate reviewed run, source tree and checksum in the release manifest.

To inspect the effective source without Xcode, run these commands from a checkout of this repository. Use a clean working directory for the engine.

```sh
git clone https://github.com/BlkDev9/Henge.git Henge
git -C Henge checkout --detach 9bd376f843979e1857901ccf70a80773cd618078
(cd Henge && bash ../ci/apply.sh)
git -C Henge rev-parse 'HEAD^{tree}'
cat ci/engine-tree
```

The two tree hashes must match. The [workflow](.github/workflows/henge-build.yml) specifies the exact build sequence. The source-and-tests archive also contains a working source snapshot under `build/reports/henge-source.tar.gz`, the integration checkout, Husk, library sources, test reports and build logs. The source commit stamped on the app is the reconstructed engine commit. The GitHub tag identifies the integration commit.

## Credits and distribution

Henge by Leviidev and contributors, BlkDev9's engine and application, JacobSalih's iDream, and stride-praline-2f-ai's earlier Henge work form the basis of this build. The [PR comparison](review/prs.tsv) records GitHub contributors and exact heads. The patch series retains author information and the [review notes](review/README.md) credit adapted work. The original Henge terms are [GPL-2.0-or-later](LICENSE). This distribution uses [GPL version 3](release/COPYING-GPL-3.0.txt) for the combined work, including adaptations from iDream v0.0.3. There is no warranty. Individual components retain their original terms. Additional thanks to Diego Gonçalves for work on video plane copies. Preserve source access, copyright notices and the license when redistributing. The application also contains components with separate licenses. Consult `docs/licensing.md` in Henge, `docs/01-licensing.md` in Husk and the bundled notices. Husk supplies the unmodified [StikJIT 1.9.0](https://github.com/StikDebug/StikJIT/tree/1.9.0) framework under MPL-2.0 (source tag `32287268fa5824f9edce4cb359f5833ce0cf7b00` is included in the release archive), pairing code, and scripts for the GLib, libintl, PCRE2 and libslirp builds.
