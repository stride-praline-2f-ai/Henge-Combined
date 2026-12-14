# Henge Remote · Build 221

The [previous build record](review/status-session-217.md) covers the startup artwork, pause, save and launch work. [Setup and licensing](README.md) and [Remote notes](release/REMOTE.md) cover installation, pairing, controls, operating limits and device checks.

## Revisions

| Component | Revision |
| --- | --- |
| Integration | `3ae927bd21abb79d207b8b042eb9f0104e0b8dec` |
| Reconstructed iDream | `4fdc7e0d152359d7931873dddb98a0ec2a60b030` |
| Effective source tree | `5a390d3cde6280aa02c710f53cfe6760ccb64ba5` |
| Official iDream 0.0.3 build 212 | `6c70d830263d7501013c809c4f2661c66c26ddab` |
| Husk | `a1c8039673101202e96566110d407ff9408cd3a1` |
| StosSign | `01dd7bc4f5084ade9e2ebbc7e338dc2e3f454d77` |
| StikJIT | `32287268fa5824f9edce4cb359f5833ce0cf7b00` |

The [official build](https://github.com/JacobSalih/iDream/actions/runs/49083553680) matches the release IPA build stamp. Its SHA-256 is `387e42770f757ba54dfea933f949093a2f567722b8eb8ae83b3168d1d2ed183f`. The tag alone points to older code. Reviewed the upstream nightly through `64b428917445b899bad6ed4abcfe0f356fc3f2aa`. Its installer and JIT diagnostic changes are outside this remote session update. Its migration to Documents can skip a conflicting or failed image move and then delete the old folder. This release keeps existing storage paths and the original IPSW manifest limits. Large new restore manifests may still fail validation. Earlier Combined graphics patches remain excluded.

## Changes and validation on 14 December 2026

- [GitHub Actions](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49336505675) built an ARM64 iOS Release app using Xcode 27.2 and iPhoneOS SDK 27.2. The [IPA artifact](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49336505675/artifacts/16782747915) contains one Henge-Combined-Ultimate.ipa with SHA-256 `c7d246b359c2e3286096376485e68c9695bc9b911eeb733ec0ffde658d58c3f7`. Verification included ZIP integrity, strict signature checks, privacy declarations, entitlements, framework and helper, ARM64, video encoder linkage and screening for bundled Apple restore assets and signing material.
- The [patch series](ci/idream.mbox) applies on the stamped upstream source. CI checks the exact tree and compares the original Metal drawing commands, guest CPU, native VM, input and snapshot code. Changes include a second iOS render target when connected and an optional guest output audio tap. The remote encoder has no guest memory mapping. Normal guest rendering is still required.
- Private pairing, Wi-Fi discovery, HEVC display, optional PCM sound, touch, relative trackpad and HID keys use one app. Remote mode starts off. Generation checks guard UI input and automatic saves. A timer after an unattended automatic launch prevents a missed client leaving the guest running indefinitely when disconnect saving is enabled. Saving is best effort and requires foreground execution.
- The first remote tests caught Swift actor isolation in network discovery and an unavailable CoreGraphics shorthand. The iOS app target also required a separate SwiftUI State declaration for each setting. Network callbacks now enter main actor isolation on their assigned main queue. The pointer fixture uses explicit coordinates. The final tests include 8 timeout policies, 16 save guards, 16 warm activation cases, malformed keys and events, letterboxing, authenticated TCP loopback with input return, tampering, replay, wrong key rejection, bounded PCM conversion and audio session isolation. A synthetic HEVC access unit was checked at every truncated length, repackaged and decoded with VideoToolbox to verify red pixels. This exercises receiver code separately from a real iPad encoder.
- The suite also ran 12 manual session checks, 16 launch conditions, 8 SwiftUI startup renders, 12 power cycles, three failed boots, a native save/restore and storage, memory, display, input, boot capture and core regressions. Logs are in the corresponding source archive under checks and build. Device evidence for an actual M4-to-Duo stream, battery drain, speed and temperatures is still required. No per-device benchmark claims are made.
- For continued work use the release manifest, reconstruct the tree with ci/idream-apply.sh and run the two-device checks in release/REMOTE.md first. Source archives include dependency pins and upstream notices. Do not reuse incompatible snapshots.

## Session behavior

- **Pause Mac** freezes the live VM until Resume Mac. A paused VM still needs memory. Manual pause stays paused across app switches. **Save & Close** also works directly on a running VM.
- The existing serial queue orders pause, save, verification, close and restore. Save checks the native snapshot metadata before releasing the VM. Errors leave the paused VM available when possible. A different VM generation invalidates stale work. Restore uses the original native disk checks and consumes the snapshot only after a successful start. It now runs off the main thread.
- Launch is off by default. After enabling it, each new process can claim the last saved Mac once. The optional Host mode can also select it after a return from the background. Automatic background saves and manual saves both record the Mac UUID. Storage, identity, host settings, display and CPU configuration must match. The same iDream CPU limit for smaller hosts now applies to both boot and restore. The launch path cannot silently switch to cold boot when a save disappears.
- iDream retains its own JIT setup. The active scene waits up to about ten seconds for readiness, with a My Macs escape. It returns to the list if unavailable. A restore error preserves the file for investigation. The in-app loading screen uses the system Apple symbol and a left-anchored progress bar with Reduce Motion support. The original guest framebuffer takes over on boot.
- The user observed a Focus-triggered launch and saved Mac restore in an earlier build. The new streaming build has no physical-device evidence. Installation, JIT attachment, automatic launch through a real helper, guest applications, colour, Safari page visibility, display transitions, battery, performance and heat remain unverified on both requested devices. Background saves are experimental and iOS can interrupt them. Shut down the guest and back up its disks before updating. Old snapshots depend on the exact original build and settings.

## Validation record

The standalone Swift invocation lacked iDream’s StosSign modules. CI now parses the sources first, then checks compilation of all changed files in the actual iOS Release target with resolved dependencies. Upstream host tests referenced an absent Zhuyin layout, an eleven-character model number, old translated diagnostics and incomplete device stubs. Tests now check the shipped US layout and scan codes, the five-character Z model with a fixed ECID, and the actual error messages. The thread test warms the dispatch queue with a real button release because zero motion exits before scheduling. It still requires return to the same thread count.

Additional fixtures verify that an iDream trackpad hold begins with the delayed HID contact, that both scrolling contacts lift at their final positions, and that all five absolute pointer reports contain the correct ID, button transitions and packed 12-bit axes. These changes are confined to tests. The shipping input implementation is unchanged.

## Public verification

[Build 221](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-221) was published by [run 49343901841](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49343901841). The first packaging attempt succeeded on this revision. The regression job had to retry after a runner capacity timeout. Both successful jobs have full logs in the source archive. The release workflow now reads per-attempt log archives to accommodate cancelled jobs without logs.

Downloaded all four public assets and checked GitHub sizes, digests and SHA256SUMS.txt. The 13,703,177-byte IPA matches Actions artifact 16782747915 byte for byte. All 52 ZIP entries and 33 signed resource seals passed independent verification. The verifier rejected altered JavaScript, architecture and engine stamp. Compared to official iDream, the package has the same file list, app and extension IDs, entitlements, JIT script and StikJIT binary. The local network purpose and Bonjour services include Remote. Guest helper and sample disk were rebuilt. The startup render matches build 217 byte for byte.

The release tag points to the integration commit listed above. The public source archive digest is `fde6a4922fcf34c3e5582f73152cfe7182b6b6d1f5a50b8d9230e4000df479d1`. Compared with Git archives, 1,138 iDream files, 68 integration files, 3,602 Husk files and 25 StikJIT files matched. The source archive contains all eight resolved Swift package sources. No two-device streaming, standby power or thermal results have been recorded on build 221.
