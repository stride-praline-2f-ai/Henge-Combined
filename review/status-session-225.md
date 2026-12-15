# Safari XR page tiles · Build 225

Follow-up to [build 223](review/status-session-223.md). See the [README](README.md) for installation, personal signing, JIT, backup and licence information. Resume old saves in the original app, shut down macOS and back up the disks and auxiliary storage before updating.

## Revisions

| Component | Revision |
| --- | --- |
| Integration | `b02b1de7ba08c370adb447adc0cf334d21aa3274` |
| Reconstructed iDream | `f89f89e7a3e15e726a17d6baec1412e5bd24a523` |
| Effective source tree | `191b4f4cb7c1f4a58652351eb0ee3a72b82d4b3e` |
| Desktop reference from henge- | `380d80766f4f86841656609ce09a28c0f0b7a024` |
| Official iDream 0.0.3 build 212 | `6c70d830263d7501013c809c4f2661c66c26ddab` |
| Husk | `a1c8039673101202e96566110d407ff9408cd3a1` |
| StosSign | `01dd7bc4f5084ade9e2ebbc7e338dc2e3f454d77` |
| StikJIT | `32287268fa5824f9edce4cb359f5833ce0cf7b00` |
| Henge plane layout and directory reference | `6f8d90a284da9ae48cd06721e6998be130873606` |
| Henge page lists | `9bedbd9cdbd4da2352b45d0128dda404fff6b572` |
| Henge unmap fence | `51e102dc76c0e476c83588ad941c2c85499b9ba2` |

## Checks and artifacts

[Actions run 49397765022](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49397765022) used ARM64, Xcode 27.2 and the iPhoneOS 27.2 SDK. The [IPA artifact](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49397765022/artifacts/16812339148) contains Henge-Combined-Ultimate.ipa with SHA-256 `62ae794be5a1d43d2b961621fba251ecfe5a4d6b03960264ff4ef2c2d151a717`.

- The 352 × 352 regression sent a format 550 texture and a serialized five-attachment render pass through the production decoder. It checked 123,904 colour and opacity pixels, padding, retirement and remapping, alongside the existing 64 × 64 split-view test.
- The same ARM64 job passed the stale completion, shared opacity, adjacent plane, single-byte CPU edit, GPU fence and mapper checks. Linux sanitizer tests checked varying host and guest pitch and offsets, rejected invalid layouts, tested mapper acknowledgement and five display geometries. The 33 page and copy checks passed.
- VM lifecycle, memory, Desktop Retina, launch artwork, input, storage, Remote loopback, HEVC, PCM, package signatures, entitlements and archive verification passed. App and helper require personal re-signing.

## What the iPad reported

After a full macOS shutdown and cold startup, the M4 iPad on the standard 2752 × 2064 display logged 12 rejections of 352 × 352 WebKit format 550 views. Each used a 56-byte record and plane index zero. The renderer reported three skipped passes, each missing one of five named attachments. The previous regression used a 64 × 64 split texture with colour format 94. It did not exercise the failing request. The later background GPU submission errors occurred after the foreground rejections and are tracked separately. No device logs are included in the source or release.

## Independent Metal reproduction

[The standalone experiment](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49397050680) on an ARM64 Mac runner confirmed that Metal describes format 550 as `MTLPixelFormatRGB10A8_2P_XR10`. The runner accepted a linear texture with the public format 554. The same linear buffer returned no texture for 550. A two-plane IOSurface accepted 550, and a half-opacity red clear changed 619,520 bytes, exactly five per pixel. The opacity byte became 128 and the checked padding stayed unchanged. This establishes how the hosted Metal driver handled the request. The iPad log establishes that the previous app rejected the request before drawing.

To repeat the measurement on an Apple Silicon Mac, run these commands from the integration root.

```sh
xcrun clang -fobjc-arc -Wall -Wextra tests/inspect_web_format.m -framework Foundation -framework Metal -framework IOSurface -o /tmp/measure
/tmp/measure 554 0
/tmp/measure 550 0
/tmp/measure 550 1
```

## Correction

The guest uses one extended-range attachment for both colour and opacity on a `b3a8` surface. The numeric format IDs correspond to RGB10A8_2P_XR10 (550) and its sRGB variant (551), also documented in [ALVR's format list](https://github.com/alvr-org/alvr-visionos/blob/583d33acabfa8bbbeabe802ecc79d963557a8b91/ALVRClient/VideoHandler.swift). These IDs are outside the public Metal pixel format enum. Compatibility depends on the host GPU driver. The device report covers 550 only.

- Keep a shared IOSurface for all aliases so the original two-plane format can be bound without reinterpreting the data as a four-byte colour pixel. A split view can still use checked direct pages when IOSurface creation fails. A paired view cannot use the split fallback.
- Validate dimensions, pitch and both backing planes. Track both planes for a paired write, even when only the render attachment names the destination. Preserve the guest's row and inter-plane padding and recheck generations before publishing GPU writes. A failed command buffer invalidates its pending copy instead of overwriting guest memory.
- Keep the previous page-directory and delayed-unmap protections. The IOSurface path can cost more CPU time and memory bandwidth than a direct view. There are no new toggles, MetalFX, guest CPU changes, display changes or automatic recovery of previous snapshots.

## Regression history

The first integration run of the new renderer failed the 64 × 64 CPU edit check. [Further instrumentation](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49397476559) showed that `getBytes` on the plane-1 IOSurface texture yielded different values from the guest bytes, locked IOSurface plane and GPU blit. In the 352 × 352 fixture the reported bytes matched the packed colour word. Production code never calls this CPU texture reader. The corrected tests compare every visible alpha byte across guest, locked host plane and GPU blit. They keep the expected CPU edit of 73 and its neighbour of 255 and use a compute shader to verify the remapped two-plane colour and half opacity. The earlier candidate was not published.

## Remaining device checks

A hardware test of guest Safari is still required. Test the same page after a cold boot, then scroll and switch tabs. Repeat after a new save and reopen. If content is missing, capture the host log immediately, especially `WebKit XR`, `pass skipped` and `command buffer` entries. The actual guest shaders and full attachment list were unavailable. The test uses the observed format, dimensions, descriptor length and attachment count with synthetic content and four scratch attachments. It does not establish physical-device rendering, thermal or power behaviour. iPadOS may still reject GPU submissions after backgrounding.

## Reproducing the checks

After [reconstructing Henge](README.md#rebuild-and-verify), run these commands on a trusted checkout. The first three use synthetic guest memory with AddressSanitizer and UndefinedBehaviorSanitizer. The Metal tests require a Metal-capable ARM64 Mac and the build dependencies listed in the workflow.

```sh
python3 tests/test_web_layout.py Henge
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

## Published verification

[Publication 49401398073](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49401398073) published [build 225](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-225). The tag points to the tested integration revision. After publication, the four public downloads matched GitHub sizes and digests. The 13,726,742-byte IPA matched its Actions artifact byte for byte. The app and JIT helper both identify as build 225 on SDK 27.2. The 52 ZIP entries, 33 resource seals, entitlement and ARM64 checks passed. Altered copies failed verification as expected.

The corresponding archives matched 1,142 application files, 78 integration files, 3,602 Husk files and 25 StikJIT files against the recorded revisions. The released test log reports a sampled RGBA value of (1, 0, 0, 0.5020) and successful checks across all 123,904 pixels. On-device guest Safari is still unverified. If the page stays blank, the next evidence needed is the host log from build 225 immediately after reproduction.
