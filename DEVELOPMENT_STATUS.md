# Safari page rendering · Build 223

This is the follow-up to [Desktop Retina build 222](review/status-session-222.md). The installation, pairing, backup and signing steps are in the [README](README.md).

## Revisions

| Component | Revision |
| --- | --- |
| Integration | `7b2ec489f7baf46547c6c30302cbc2f954fdbbb0` |
| Reconstructed iDream | `854b1b5dd01c20f7659599fcfb6ac32bf7e8cb20` |
| Effective source tree | `ec63e41a5b28169410003cdafe8b53a1f22e8e19` |
| Desktop reference from henge- | `380d80766f4f86841656609ce09a28c0f0b7a024` |
| Official iDream 0.0.3 build 212 | `6c70d830263d7501013c809c4f2661c66c26ddab` |
| Husk | `a1c8039673101202e96566110d407ff9408cd3a1` |
| StosSign | `01dd7bc4f5084ade9e2ebbc7e338dc2e3f454d77` |
| StikJIT | `32287268fa5824f9edce4cb359f5833ce0cf7b00` |
| Henge plane layout and directory reference | `6f8d90a284da9ae48cd06721e6998be130873606` |
| Henge page lists | `9bedbd9cdbd4da2352b45d0128dda404fff6b572` |
| Henge unmap fence | `51e102dc76c0e476c83588ad941c2c85499b9ba2` |

## Checks and artifacts

[Actions run 49382538004](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49382538004) used ARM64, Xcode 27.2 and iPhoneOS SDK 27.2. The [IPA artifact](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49382538004/artifacts/16804848772) contains Henge-Combined-Ultimate.ipa with SHA-256 `34956c14c438186583eeac1a14888965dce51eb5a011f62971b2c16dfc034301`.

- Real Metal drew colour and opacity into a 64 × 64 test tile on direct guest pages. All 4,096 colour and opacity pixels, untouched padding, a consumer with a shorter record, retirement, CPU edit, same-reference remap and differing second physical page passed.
- [Fallback checks](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49383220001) reconstructed the identical app tree with Xcode 27.1, forced a real IOSurface, checked stale and duplicate completions, a one-byte CPU edit, the adjacent plane, and GPU completion before unmap acknowledgement. The mocked queue covered delayed completion, wrap, reset and single-CPU wake. A Linux sanitizer run also passed the mapper and five display geometries.
- The address and undefined behavior sanitizers passed all 33 page and plane-copy checks. These include the 64 MiB boundary, directory holes, partial lists, invalid entries, overflow and copy padding.
- The VM suite passed 12 power cycles, 3 intentionally failed starts and suspend/resume. All 301 configuration and memory checks, Desktop Retina, input, native display routing, launch renders, storage, power, core, encrypted Remote loopback, HEVC and PCM checks passed. The launch preview matched byte for byte.
- Package checks cover archive integrity, ARM64, app, helper, embedded framework, entitlements, signatures and absence of firmware and private signing assets. The package is ad-hoc signed. Install with personal re-signing and working JIT.

## Why Safari can show a tab title and a blank document

Safari can load a title while WebKit draws page content in a separate GPU process. On recent macOS versions a page tile can carry its colour in one plane and opacity in a second plane. If WindowServer receives an empty opacity plane, it can show a completely transparent document even when the browser window renders normally.

The two submitted log pairs were byte-identical. They showed two starts on an M4 iPad with Desktop Retina at 2560 × 1920 and another display configuration at 2752 × 2064. The second session reported 100 answered DNS requests and zero unanswered. WebKit activity was present and Metal summaries reported zero failed commands. The old logs did not record whether a particular page painted, or whether any particular HTTP request succeeded. This is a plausible graphics fault with a matching upstream report. Only a repeat device test can establish the cause of the original screenshot.

## Graphics changes

- Check the two WebKit `b3a8` planes for valid dimensions, offsets, pitch, allocation bounds, Metal alignment and compatible views. Where possible, map them into shared guest memory. Producer and consumer draw and sample the same backing. The Metal display shader, Desktop Retina geometry, VM core, saved-session policy and Remote protocol are unchanged from build 222. No MetalFX.
- Identify aliases by every physical page, the first offset, format, dimensions and plane layout. Retire texture references and derived views on unmap. A mapping ID or object slot may immediately be reused.
- On the IOSurface path, track dirty planes across aliases. A read alone does not write pixels back. Check a completion's plane generation before touching guest bytes, and hash the entire plane after a successful transfer. These full-plane checks can cost memory bandwidth for video. The direct WebKit path avoids them.
- Snapshot the descriptor and resolve large page directories above 4096 entries (64 MiB). Ignore missing or malformed leaf entries. Defer mapper acknowledgements for unmaps until preceding GPU work finishes. This adds a queue fence to affected batches and keeps subsequent acknowledgements ordered.
- Log limited WebKit surface and view metadata to help identify backing and record layout on devices. These diagnostics contain no URLs or pixel data. User-supplied logs are excluded from the repository and release.

Adapted from Oliver Ames's [#143](https://github.com/Leviidev/Henge/pull/143), [#172](https://github.com/Leviidev/Henge/pull/172) and [#187](https://github.com/Leviidev/Henge/pull/187), Luo Hanjun's [#207](https://github.com/Leviidev/Henge/pull/207), the henge- Desktop work and Combined's earlier surface test harness. The full-plane checks also address the missed change described in [#244](https://github.com/Leviidev/Henge/pull/244). Earlier review notes are [archived](review/README.md).

## Reproducing the checks

After [reconstructing Henge](README.md#rebuild-and-verify), run these commands on a trusted checkout. The first two use synthetic guest memory with AddressSanitizer and UndefinedBehaviorSanitizer. The Metal tests require a Metal-capable ARM64 Mac and the build dependencies listed in the workflow.

```sh
python3 tests/test_mapper_lifetime.py Henge
python3 tests/test_desktop_display_page.py Henge
cd Henge
mkdir -p build
clang -std=c11 -Wall -Wextra -Werror -fsanitize=address,undefined -Idevices tests/test_pvg_surface.c -o build/test_pvg_surface
build/test_pvg_surface
make -j4 -f Makefile -f tests/web_tile.mk build/test_web_tile
build/test_web_tile
```

Run the [IOSurface workflow](.github/workflows/webkit-validation.yml) for the additional real GPU completion test. It expects this integration repo in a directory named `integration` beside the reconstructed `Henge` checkout.

## Device verification still needed

Resume any old save on its original build, shut down macOS normally and back up the disks and auxiliary storage before updating. Re-sign and install as described in the README. Cold boot, load a text page and an image-heavy page in Safari, scroll and switch tabs. Repeat after Save & Close and reopen on this same build. If either is blank, collect the host log from Settings immediately and note the display mode and whether it was a resume. JIT, guest Safari, colour accuracy, Remote on physical devices, power, battery life and thermals remain unverified on this build.

## Public verification

[Publisher run 49385521679](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49385521679) published [build 223](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-223) at the tested integration commit. All four public assets were downloaded and matched the GitHub sizes and digests. The 13,721,095-byte IPA matched the Actions artifact byte for byte. All 52 ZIP entries and 33 resource seals passed verification. The app and helper carry build 223 and iPhoneOS 27.2. The verifier rejected test copies with altered JavaScript, architecture or engine stamp.

The public source archive matched 1,142 application files, 72 integration files, 3,602 Husk files and 25 StikJIT files at the listed revisions. It includes the fallback test result. Relative to official iDream 212, the app entitlements, packaged filenames, JIT JavaScript and StikJIT binary matched. The regenerated sample image and compressed guest agent differ in bytes. A duplicate macOS 15 check was cancelled while still queued once the Xcode 27 fallback job passed.

The next evidence needed is a physical iPad Safari retest. If pages still disappear, compare the limited `WebKit b3a8` and `WebKit plane` records with whether the failure occurs after cold startup, resume or both. Keep raw device logs out of source control.
