# Desktop Retina · Build 222

This build adds the standard 2× desktop from [henge-](https://github.com/stride-praline-2f-ai/henge-/blob/380d80766f4f86841656609ce09a28c0f0b7a024/henge-build/audit-repairs.patch#L19246-L19265) to the iDream-based [build 221](review/status-session-221.md). See [setup, signing and licensing](README.md) and [Remote](release/REMOTE.md). The original [M4 window and restore investigation](https://github.com/stride-praline-2f-ai/henge-/blob/380d80766f4f86841656609ce09a28c0f0b7a024/docs/m4-optimisation/PHYSICAL-113-RETINA.md) explains why starting in a small window could leave black bars after a restore.

## Revisions

| Component | Revision |
| --- | --- |
| Integration | `e27e4abac4b64dfa4f2a0e2b2ef2344bed41242b` |
| Reconstructed iDream | `bb80f0a860e923474034dfddc21a5dcc3e199522` |
| Effective source tree | `2b7d31825f32025de4746c529460664a72d4fff9` |
| Desktop reference from henge- | `380d80766f4f86841656609ce09a28c0f0b7a024` |
| Official iDream 0.0.3 build 212 | `6c70d830263d7501013c809c4f2661c66c26ddab` |
| Husk | `a1c8039673101202e96566110d407ff9408cd3a1` |
| StosSign | `01dd7bc4f5084ade9e2ebbc7e338dc2e3f454d77` |
| StikJIT | `32287268fa5824f9edce4cb359f5833ce0cf7b00` |

## Display behavior

- The display picker for each Mac offers Desktop Retina. It defaults on for new M4 iPad installations only. Existing Macs retain their display preferences, including Native Retina and custom sizes. The portable machine manifest stores the Desktop preference. The host keeps the last successful boot geometry in its own machine list.
- The iPad uses its full panel shape. An M4 13-inch iPad requests 2560 × 1920 pixels with a 246 × 185 mm virtual panel, targeting a 1280 × 960 point desktop. The guest chooses its scaling. On a locally running phone VM the initial viewport sets the ratio. The height rounds to an even pixel count. Invalid or unusably narrow viewports fall back to 4:3.
- Session layout, touch mapping, pointer zoom, previews, external display and the save identity use the boot geometry. Changing the screen mode while a snapshot exists queues it for a cold start. The snapshot remains subject to the original build, CPU, RAM, host and storage checks. No live guest resizing or MetalFX was added.
- The Remote viewer mirrors the host. Its HEVC frame limit and maximum long edge are independent. To carry the complete 2560 × 1920 frame, choose at least 2560 px on the host before connecting. The default 1920 px cap can reduce detail. The VM engine, guest rendering, native input, Remote protocol and startup artwork match build 221.

## Verification

[GitHub Actions](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49362892618) passed on ARM64 with Xcode 27.2 and the iPhoneOS 27.2 SDK. The [IPA artifact](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49362892618/artifacts/16798116080) contains Henge-Combined-Ultimate.ipa with SHA-256 `2c64432832cea09379598a59ae0b0c95c40fae062c7e9eca13967d302eb1f222`.

- The Mac configuration and memory test completed 301 checks, including the previous windowed M4 case, 2× sizing at 209 aspect ratios, two phone layouts, malformed input, legacy settings, portable preference, saved identity and the next cold start. Native display routing, boot capture, storage safety, power, memory, input, core and VM lifecycle suites passed.
- A separate Linux harness compiled the original display mode and acknowledgement functions with AddressSanitizer and UndefinedBehaviorSanitizer against a synthetic guest page. Five modes, invalid guest mapping and the acknowledgement fields passed. Run `python3 tests/test_desktop_display_page.py Henge` after reconstruction.
- Existing startup renders, manual session, warm resume, encrypted loopback, HEVC decode and PCM tests passed. The packaging checks cover ARM64, helper and framework, entitlements, strict signatures, privacy descriptions, packaged display metadata, archive integrity and exclusion of firmware and signing material.
- On-device checks still needed include guest text sharpness, a cold boot in Stage Manager followed by full screen, save and restore after a resize, Duo input, Safari colour, JIT, power and thermals. No benchmark, battery or on-device rendering result is inferred from these tests.

## Published verification

[Publisher run 49365641375](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49365641375) published [build 222](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-222). All four assets were retrieved over their public URLs. The 13,720,268-byte IPA matched the packaged Actions artifact byte for byte. Verification covered 52 ZIP entries, 33 signed resource seals, app and extension build stamps, entitlements, and display mode and Remote symbols. Negative checks rejected changes to the architecture, engine stamp and JIT script. The build log retains upstream SwiftUI onChange deprecation warnings.

Source archive SHA-256 is `25a4e4cbf2d55aa7053b5e072d26c82493e53772a635594563764c568c6f2f13`. The application, integration, Husk and StikJIT archives matched 1,138, 70, 3,602 and 25 files from their recorded Git revisions respectively. The release tag points to the integration revision. For new work, reconstruct the tree using the README, keep the original machine files and validate a fresh save on this build.
