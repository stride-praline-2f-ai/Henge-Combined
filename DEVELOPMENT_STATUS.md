# WebKit tile handoff · Build 226

Follow-up to [build 225](review/status-session-225.md). See the [README](README.md) for installation, personal signing, JIT, backup and licence information. Resume old saves in the original app, shut down macOS and back up the disks and auxiliary storage before updating.

## Revisions

| Component | Revision |
| --- | --- |
| Integration | `29edbf316de5b45e6de4fc94eccbcb8e2d67ae94` |
| Reconstructed iDream | `7744ae86d44c2a19800540820afd678241ac4fbf` |
| Effective source tree | `1b288cb8028b3d368a5a394f203bcfd9383c7cef` |
| Desktop reference from henge- | `380d80766f4f86841656609ce09a28c0f0b7a024` |
| Official iDream 0.0.3 build 212 | `6c70d830263d7501013c809c4f2661c66c26ddab` |
| Husk | `a1c8039673101202e96566110d407ff9408cd3a1` |
| StosSign | `01dd7bc4f5084ade9e2ebbc7e338dc2e3f454d77` |
| StikJIT | `32287268fa5824f9edce4cb359f5833ce0cf7b00` |
| Henge plane layout and directory reference | `6f8d90a284da9ae48cd06721e6998be130873606` |
| Henge page lists | `9bedbd9cdbd4da2352b45d0128dda404fff6b572` |
| Henge unmap fence | `51e102dc76c0e476c83588ad941c2c85499b9ba2` |

## What failed

The iPad still showed a blank Safari content area on build 225. The host accepted four format 550 views on two 352 × 352 surfaces. The log reported zero failed Metal submissions and no skipped render passes. The earlier format rejection had stopped. The DNS summary recorded answers to all 110 queries. Neither successful DNS nor drawing the browser frame establishes that the guest loaded a page. Diagnostics Reporter appeared, but the log does not identify a crash in WebKit. No private device logs are distributed.

The previous test waited for GPU completion before opening a tile in a second guest task. An [additional test on build 225](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49428576161) paused the completion callback, retired the producer's last mapping and opened the same physical pages in another task before releasing the callback. The reader imported the old transparent guest bytes into a different IOSurface. A later GPU copy updated guest memory while the reader still had transparent pixels. A subsequent resource sync can refresh the reader, so this explains a blank first sample without proving a permanent blank page on hardware.

| ARM64 Metal observation | Build 225 | Build 226 |
| --- | ---: | ---: |
| Same backing retained | No | Yes |
| Finished guest opacity, out of 255 | 128 | 128 |
| First reader opacity, out of 255 | 0 | 128 |

## What changed

The replay worker retires the old mapping ID immediately. A dispatch group on the shared backing tracks each pending plane transfer until its completion path finishes, including failed and superseded writes. When the last alias disappears during a transfer, the backing stays discoverable by exact layout and physical pages. Cleanup runs on the serial worker only if the registry still has that entry with no users and no remaining writes. There is no new wait for GPU completion on the rendering path. Sparse layouts remain separate. Existing write generations, page checks, unmap acknowledgements, guest CPU, presentation and saved-display policies are unchanged.

## Overlapping writes

An [ARM64 check](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49429444716) ran on the same reconstructed app tree with Xcode 27.1. Each iteration queued a green opaque write followed by a half-opacity red write. The test retired both mappings before releasing either GPU callback. A reader reused the first ID. All 16 runs verified the newer opacity across all 123,904 pixels, sampled red in Metal, and checked that no registry entry remained after the reader closed. The [combined suite](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49429735447) repeated those 16 iterations with Xcode 27.2. Existing warnings include deprecated Metal store action and resource APIs. The extra test is in the outer source archive under `tests/test_web_overlap.m`.

## Validation and artifacts

[Build and tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49429030790) · [Actions IPA](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49429030790/artifacts/16829251920) · [Release and matching source](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-226)

IPA SHA-256 is `7b27461f4659f4127717346d76389cd0eb80c57f41c093b4b2e448dc85cd85fc`.

- The reader sampled the intended red and half opacity through a Metal shader. With no new reader, the registry dropped the backing after completion. The separate five-attachment pass checked all 123,904 pixels, row padding and remapping. These controlled tests use synthetic content.
- The 33 page checks passed. Sanitizers covered XR layout, pitch, guest copies, mapper acknowledgement and display geometry. The native suite covered CPU edits, shared opacity and completion order.
- VM lifecycle, save and resume, storage, display, input, launch artwork, Remote protocol, HEVC and audio checks ran alongside device compilation and archive verification. The IPA uses ad-hoc signing and needs personal re-signing. The packaging job used Xcode 27.2.
- Official iDream remains the starting point. No additional display mode, thermal change or MetalFX path is included in this repair.

## Remaining evidence

**On your iPad**, try the same page after a full macOS startup. If the page stays blank, try `data:text/html,%3Ch1%3EHenge%3C/h1%3E` in Safari. This page needs no network. Check whether the heading appears, then use **Settings → Share henge.log** on the host. Redact personal identifiers before sharing. The new `WebKit XR totals` lines count early handoffs. The physical iPad logs from build 225 lack that information, so the cause of that specific session remains unconfirmed.

For a second failure, compare views, stores, texture bindings and early handoffs across two successive `WebKit XR totals` samples, logged every 2,000 submissions once an XR view exists. The counts cover all matching textures and do not identify individual pages. A zero early count for the whole failure window points away from this race. If a local page is also blank, check for a matching guest WebContent or GPU process report in Console. Keep crash reports private and redact identifiers. Physical Safari, colour, heat, battery life, saved-session stability and Remote performance still require device testing.

## Reproduction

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
# Run from Henge, with the integration repository as a sibling named integration.
make -j4 -f Makefile -f ../integration/tests/web_handoff.mk build/test_web_handoff
build/test_web_handoff
make -j4 -f Makefile -f ../integration/tests/web_overlap.mk build/test_web_overlap
build/test_web_overlap
```

## Published verification

[Publication 49431322614](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49431322614) verified 52 ZIP entries, 33 signed resource seals, the ARM64 binaries, app stamp and entitlements. The app and JIT helper both report build 226 with SDK 27.2. The release job downloaded the staged files and checked the IPA, source archive and source receipt against the checksums. After publication it fetched the public download independently. The 13,728,046-byte IPA matched the Actions artifact byte for byte. The release tag resolves to the tested app tree. The source and tests archive SHA-256 is `317198093bb68b3c455206b661760329e7a62a113a8a30db5bf22bb1f07790fa`.

Keep the current release as a prerelease pending the on-device Safari check above. The timing defect is reproduced and covered in the Metal suite. Its role in the reported iPad session is unconfirmed.
