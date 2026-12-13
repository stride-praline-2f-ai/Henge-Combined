# iDream session build

## Scope on 13 December 2026

The requested change of base supersedes the previous Combined graphics work. The [earlier engineering record](review/status-webkit.md) is historical. Use only the [iDream workflow](.github/workflows/idream-session.yml) and its matching patch series for this version.

The official [v0.0.3 release](https://github.com/JacobSalih/iDream/releases/tag/v0.0.3) IPA has SHA-256 `387e42770f757ba54dfea933f949093a2f567722b8eb8ae83b3168d1d2ed183f`. Its Info.plist stamps build 212 at `6c70d830263d`. The [official run](https://github.com/JacobSalih/iDream/actions/runs/49083553680) identifies `6c70d830263d7501013c809c4f2661c66c26ddab`. Use this revision because the tag points to older code. Main `009afc01a8ce98eb12237fc645358970ca8bf6ad` adds documentation and screenshots. The upstream app used the 27.1 SDK.

The only production changes are eight Swift files in ios/Henge. The workflow checks an allowlist and rejects changes to the native bridge, devices, engine, host, Metal and boot framebuffer. This keeps the official iDream rendering implementation for comparison on real devices. No previous Combined patches are applied. Apple SDK, signing and build stamps differ from upstream.

## Session behavior

- **Pause Mac** freezes the live VM until Resume Mac. A paused VM still needs memory. Manual pause stays paused across app switches. **Save & Close** also works directly on a running VM.
- The existing serial queue orders pause, save, verification, close and restore. Save checks the native snapshot metadata before releasing the VM. Errors leave the paused VM available when possible. A different VM generation invalidates stale work. Restore uses the original native disk checks and consumes the snapshot only after a successful start. It now runs off the main thread.
- Launch is off by default. After enabling it, each new process can claim the last saved Mac once. Automatic background saves and manual saves both record the Mac UUID. Storage, identity, host settings, display and CPU configuration must match. The same iDream CPU limit for smaller hosts now applies to both boot and restore. The launch path cannot silently switch to cold boot when a save disappears.
- iDream retains its own JIT setup. The active scene waits up to about ten seconds for readiness, with a My Macs escape. It returns to the list if unavailable. A restore error preserves the file for investigation. The in-app loading screen uses the system Apple symbol and an indeterminate track with Reduce Motion support. The original guest framebuffer takes over on boot.
- No physical-device tests are available. Installation, JIT attachment, automatic launch through a real helper, guest applications, colour, Safari page visibility, display transitions, battery, performance and heat remain unverified on both requested devices. Background saves are experimental and iOS can interrupt them. Shut down the guest and back up its disks before updating. Old snapshots depend on the exact original build and settings.

## Validation record

The standalone Swift invocation lacked iDream’s StosSign modules. CI now parses the sources first, then checks compilation of all changed files in the actual iOS Release target with resolved dependencies. Upstream host tests referenced an absent Zhuyin layout, an eleven-character model number, old translated diagnostics and incomplete device stubs. Tests now check the shipped US layout and scan codes, the five-character Z model with a fixed ECID, and the actual error messages. The thread test warms the dispatch queue with a real button release because zero motion exits before scheduling. It still requires return to the same thread count.

Additional fixtures verify that an iDream trackpad hold begins with the delayed HID contact, that both scrolling contacts lift at their final positions, and that all five absolute pointer reports contain the correct ID, button transitions and packed 12-bit axes. These changes are confined to tests. The shipping input implementation is unchanged.

## Revisions for build 216

| Component | Revision |
| --- | --- |
| Integration | `6f75315e14660671f91e1caf8d4c70bf697ebd50` |
| Reconstructed iDream | `18de75956fa67d6e74d44010dfd9823af95e4845` |
| Effective source tree | `5c4e0c903c6fa7c0c86bf26fa7f22912d1a58c28` |
| Husk | `a1c8039673101202e96566110d407ff9408cd3a1` |
| StosSign | `01dd7bc4f5084ade9e2ebbc7e338dc2e3f454d77` |
| StikJIT | `32287268fa5824f9edce4cb359f5833ce0cf7b00` |

The source archive includes `build/reports/dependencies/Package.resolved` for transitive Swift revisions. See the [installation instructions and attribution](README.md), [GPL](release/COPYING-GPL-3.0.txt), and [patches](ci/idream.mbox). The [ARM64 build](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49143558336) includes host checks and a separately packaged device app.

## ARM64 results

Both jobs and every step passed on GitHub-hosted ARM64 macOS with Xcode 27.2 and iPhoneOS SDK 27.2. The [IPA artifact](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49143558336/artifacts/16688797572) contains one `Henge-Combined-Ultimate.ipa`. SHA-256 is `d4a601e938325ae310d0d8ca184ead4790634b40772ff05e9078dbf08a6243a4`.

- Swift launch logic passed one-shot selection and all 16 readiness, eligibility, setup and timeout combinations. The manual session transaction passed 12 checks including failed pause, disk and verification errors, close failure and stale VM generation.
- Native VM lifecycle passed 12 power cycles, three failed boots and suspend/restore with zero failures. Tests cover counter progress, paused execution, disk flush faults, a failed replacement write, changed disk refusal, preserving a rejected snapshot and consuming a successful one.
- All session power combinations, 123 storage safety checks, 73 virtual Mac and guest memory checks, 32 external storage checks, RAM advice and 260 Sill control checks passed. Input delivery passed with logging off and on.
- Display routing, external screen plans, scene manifest, page runs and boot-frame tests passed. The core suite passed, including JIT, MMU, exceptions, devices, shutdown, platform and legacy VMM. These are synthetic host checks and cannot establish macOS guest or device performance.
- The iOS target compiled all eight changed Swift files with resolved packages. Package checks passed for the app, JIT helper, StikJIT framework, ARM64 slices, deep ad-hoc signature, entitlements, bundle IDs, privacy prompts, SDK, resources and archive CRC. No installer, firmware or private signing material was detected in the IPA.

[Distribution and checksums](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-216) · [Publishing workflow](.github/workflows/idream-release.yml)

## Publication verified on 13 December 2026

[Publication run](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49145004746) succeeded. The release gate rejected three intentionally modified copies with changed JavaScript, executable architecture and build stamp. The [public prerelease](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-216) points to the tested integration commit. The tag names the build inputs. This record and the publication workflow live on main.

All four public assets were downloaded without authentication. Sizes and SHA-256 hashes matched GitHub and the published checksums. The 13,534,191-byte IPA matched the original runner digest. Its 52 ZIP entries, 33 resource seals, ARM64 binaries, build stamp and entitlements passed independent inspection. Both the app and helper identify build 216. The executable contains the new preference keys, manual action and launch view. The entry list, app entitlements, scene and privacy declarations match the official IPA. StikJIT and the JIT script are byte-identical. The guest agent and sample image were rebuilt from unchanged sources and differ in bytes. The full Xcode log has no compilation errors. Upstream warnings including deprecated SwiftUI callbacks remain.

The companion archive SHA-256 is `12fa35594bcbe03606b8e0ca53a4d74fc99d3dd65c89f1cc99388dd0356b0fb1`. Independent Git archive comparisons matched 1,127 iDream files, 61 integration files, 3,602 Husk files and 25 StikJIT files. All eight Swift package checkouts were present. Future testing should use the exact released binary and record device, OS, signing method, JIT setup, guest settings and real on-device observations before making claims about Safari, colours, performance or heat.
