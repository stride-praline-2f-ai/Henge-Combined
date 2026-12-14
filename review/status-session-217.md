# iDream session build

## Scope on 14 December 2026

The requested change of base supersedes the previous Combined graphics work. The [earlier engineering record](review/status-webkit.md) is historical. Use only the [iDream workflow](.github/workflows/idream-session.yml) and its matching patch series for this version.

The official [v0.0.3 release](https://github.com/JacobSalih/iDream/releases/tag/v0.0.3) IPA has SHA-256 `387e42770f757ba54dfea933f949093a2f567722b8eb8ae83b3168d1d2ed183f`. Its Info.plist stamps build 212 at `6c70d830263d`. The [official run](https://github.com/JacobSalih/iDream/actions/runs/49083553680) identifies `6c70d830263d7501013c809c4f2661c66c26ddab`. Use this revision because the tag points to older code. Main `009afc01a8ce98eb12237fc645358970ca8bf6ad` adds documentation and screenshots. The upstream app used the 27.1 SDK.

The only production changes are nine Swift files in ios/Henge. The workflow checks an allowlist and rejects changes to the native bridge, devices, engine, host, Metal presentation and native boot framebuffer. This keeps the official iDream rendering implementation for comparison on real devices. No previous Combined patches are applied. Apple SDK, signing and build stamps differ from upstream.

## Session behavior

- **Pause Mac** freezes the live VM until Resume Mac. A paused VM still needs memory. Manual pause stays paused across app switches. **Save & Close** also works directly on a running VM.
- The existing serial queue orders pause, save, verification, close and restore. Save checks the native snapshot metadata before releasing the VM. Errors leave the paused VM available when possible. A different VM generation invalidates stale work. Restore uses the original native disk checks and consumes the snapshot only after a successful start. It now runs off the main thread.
- Launch is off by default. After enabling it, each new process can claim the last saved Mac once. Automatic background saves and manual saves both record the Mac UUID. Storage, identity, host settings, display and CPU configuration must match. The same iDream CPU limit for smaller hosts now applies to both boot and restore. The launch path cannot silently switch to cold boot when a save disappears.
- iDream retains its own JIT setup. The active scene waits up to about ten seconds for readiness, with a My Macs escape. It returns to the list if unavailable. A restore error preserves the file for investigation. The in-app loading screen uses the system Apple symbol and a left-anchored progress bar with Reduce Motion support. The original guest framebuffer takes over on boot.
- No physical-device tests are available. Installation, JIT attachment, automatic launch through a real helper, guest applications, colour, Safari page visibility, display transitions, battery, performance and heat remain unverified on both requested devices. Background saves are experimental and iOS can interrupt them. Shut down the guest and back up its disks before updating. Old snapshots depend on the exact original build and settings.

## Validation record

The standalone Swift invocation lacked iDream’s StosSign modules. CI now parses the sources first, then checks compilation of all changed files in the actual iOS Release target with resolved dependencies. Upstream host tests referenced an absent Zhuyin layout, an eleven-character model number, old translated diagnostics and incomplete device stubs. Tests now check the shipped US layout and scan codes, the five-character Z model with a fixed ECID, and the actual error messages. The thread test warms the dispatch queue with a real button release because zero motion exits before scheduling. It still requires return to the same thread count.

Additional fixtures verify that an iDream trackpad hold begins with the delayed HID contact, that both scrolling contacts lift at their final positions, and that all five absolute pointer reports contain the correct ID, button transitions and packed 12-bit axes. These changes are confined to tests. The shipping input implementation is unchanged.

## Revisions for build 217

| Component | Revision |
| --- | --- |
| Integration | `34bc18bdc38a5597cd906e030a17e682b39ce6d8` |
| Reconstructed iDream | `a116786dc54019e1731b6d920bee10ad9f073fa2` |
| Effective source tree | `9e0e9ced0ad0f9b622cdbff782c5749e78d81642` |
| Husk | `a1c8039673101202e96566110d407ff9408cd3a1` |
| StosSign | `01dd7bc4f5084ade9e2ebbc7e338dc2e3f454d77` |
| StikJIT | `32287268fa5824f9edce4cb359f5833ce0cf7b00` |

The source archive includes `build/reports/dependencies/Package.resolved` for transitive Swift revisions. See the [installation instructions and attribution](README.md), [GPL](release/COPYING-GPL-3.0.txt), and [patches](ci/idream.mbox). The [ARM64 build](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49277836414) includes host checks and a separately packaged device app.

## Startup screen revision

The [build 216 record](review/status-session-216.md) describes the preceding version. This change applies to the in-app startup and restore screen. The operating system controls the initial app launch view. The running guest controls its own framebuffer.

- The reference at 1280 × 832 has a 76 × 93 white Apple symbol at (640, 416) and a 234 × 6 progress track at (523, 745). The light fill reaches x = 667 during restore. The black background extends to the edges. The thin outer border in the reference is treated as window chrome.
- The symbol and bar scale together with the shorter screen dimension. The bar stays near 90% of the screen height and leaves clearance in short windows. Startup advances at JIT, preparation, restoration and display milestones without a repeating timer. The restore API provides no byte counter. Reduce Motion uses discrete updates.
- Tapping during JIT setup reveals My Macs. VoiceOver escape is also supported. Once running, the first boot or GPU frame dismisses the loading overlay. A tap or an eight-second fallback restores access to controls if the guest fails to draw. This timeout only applies after the VM has started.
- BootDisplay has a first-frame callback, with the Metal presentation and original pixel handling retained. The base, save format, disk checks, native engine, input and CPU configuration are unchanged from the previous session build. Session saves are still tied to their original build.

## Build 217 checks

The ARM64 test job passed on Xcode 27.2 (27B52). SwiftUI rendered the same artwork used by the iOS app at 1280 × 832, 1376 × 1032, 1032 × 1376, 390 × 844, 844 × 390, 744 × 744, 320 × 256 and 600 × 300. Tests check a black field, white center, unobstructed track, left fill, dark remainder and stage ordering. The [reference-size PNG](review/launch-1280x832.png) is the renderer output. Visible glyph bounds can vary with the OS version. The preview is a macOS SwiftUI render, with no device screenshot or window border.

The same run passed one-shot selection and 16 launch conditions, 12 manual session checks, 12 native power cycles, three failed boots and a save/restore cycle. It also passed the session power, disk safety, guest memory, external storage, display routing, boot capture, Sill controls, input delivery and core suites. Detailed logs and eight PNGs are in the companion archive under `checks/`.

The device build passed on GitHub-hosted ARM64 with Xcode 27.2 and iPhoneOS 27.2 SDK. The [IPA artifact](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49277836414/artifacts/16749020034) contains one `Henge-Combined-Ultimate.ipa`. SHA-256 is `f1afc19048daca4cd49cf724e9dff15e0c3c7933e7b4d3fd1702c11d71d676ce`. The package passed ZIP integrity, signature and entitlement checks, ARM64 checks for app, helper and framework, bundle and privacy description checks, and firmware and credentials screening.

The optional [macOS 26 comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49278321943) received no hosted runner due to capacity. Both jobs in the Xcode 27.2 release workflow completed successfully.

[Distribution and checksums](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-217) · [Publishing workflow](.github/workflows/idream-release.yml)

## Publication verified on 14 December 2026

[Publication](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49281105989) passed. Independent unauthenticated downloads matched the published SHA-256 digests. The 13,550,594-byte IPA matched the runner checksum. Verification covered 52 ZIP entries, 33 resource seals, ARM64 binaries, entitlements, both build numbers and the app revision. The public PNG matched the test artifact and the image inside the source archive. The release check also rejected altered copies of the JavaScript, executable architecture and build stamp.

The source archive SHA-256 is `ff9957a1cd99c611224470ce801be8f9a686c26f1d52d5d176b7a92740d2a1db`. Git comparisons matched 1,128 iDream files, 66 integration files, 3,602 Husk files and 25 StikJIT files. All eight Swift package checkouts were present. The release tag points at the tested integration commit. The subsequent distribution notes, preview and this verification record are on main.
