# WebKit colour and opacity copies · Build 227

Follow-up to [build 226](review/status-session-226.md). See the [README](README.md) for installation, personal signing, JIT, backup and licence information. Resume old saves in the original app, shut down macOS and back up the disks and auxiliary storage before updating.

## Revisions

| Component | Revision |
| --- | --- |
| Integration | `5708175d8a1b49a1a2a70c09d0a14c7b612d0523` |
| Reconstructed iDream | `82a6deb1e2ae063bd459fe0701ac75fa0a4f082a` |
| Effective source tree | `c7f1b71a192a71918079620983b7f73ac06547b2` |
| Desktop reference from henge- | `380d80766f4f86841656609ce09a28c0f0b7a024` |
| Official iDream 0.0.3 build 212 | `6c70d830263d7501013c809c4f2661c66c26ddab` |
| Husk | `a1c8039673101202e96566110d407ff9408cd3a1` |
| StosSign | `01dd7bc4f5084ade9e2ebbc7e338dc2e3f454d77` |
| StikJIT | `32287268fa5824f9edce4cb359f5833ce0cf7b00` |
| Henge plane layout and directory reference | `6f8d90a284da9ae48cd06721e6998be130873606` |
| Henge page lists | `9bedbd9cdbd4da2352b45d0128dda404fff6b572` |
| Henge unmap fence | `51e102dc76c0e476c83588ad941c2c85499b9ba2` |

## Device report and change of diagnosis

The same VM and macOS version reportedly rendered pages in official iDream. On build 226, the M4 iPad booted macOS 27.2 from cold at 2752 × 2064, with Retina and Desktop modes off. Safari displayed its toolbar and different tab colours with blank content. At 12,000 submissions the host reported zero Metal failures, four format 550 views, 36 stores, three texture bindings and **zero early handoffs**. This is the last periodic sample before suspension. It gives no evidence of the early mapping race during that interval. The counters cover all matching textures. They do not identify individual pages.

All 92 DNS queries received responses, which does not prove HTTP success. The WebContent and Diagnostics Reporter messages are from the previous session. The VMM message is emitted on a particular system query, once per observed name. It is not a process-start or crash notification. No private device log is included.

## Direct comparison

[Original eight cases](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49432815577) · [Paired blit failure](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49433042575) · [Counted comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49433229822) · [Corrected cases](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49433562866) · [Offset copy and remap](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49433948013)

The same Apple Silicon job ran serialized commands against official iDream 212 and Combined 226 with identical synthetic 352 × 352 surfaces. The table counts guest opacity bytes matching a half-opacity source, out of 123,904. Flag 4 requests synchronization. Flag 6 also explicitly marks the resource as written.

| Command | iDream 212 | Combined 226 | Combined 227 |
| --- | ---: | ---: | ---: |
| Paired render, flag 4 | 123,904 | 123,904 | 123,904 |
| Alpha-only render, flag 4 | 123,904 | 0 | 123,904 |
| Buffer to alpha, flag 4 | 123,904 | 0 | 123,904 |
| Texture to alpha, flag 4 | 123,904 | 0 | 123,904 |
| Paired texture copy, flag 4 | 41,536 | 0 | 123,904 |
| Paired texture copy, flag 6 | 41,536 | 41,536 | 123,904 |

In the paired copy test on both earlier renderers, the input had all expected opacity values and the destination IOSurface received all colour words, but only 41,536 correct opacity values. This was measured on the hosted driver. It does not establish identical driver behaviour on an M4 iPad. The log does not reveal which texture copies Safari used.

## Implementation

- Register actual colour stores, resolves and texture destinations of buffer and texture blits. A split view publishes its own plane. Paired writes publish both. Retain the prior generation checks, exact mapping identity and deferred unmap acknowledgement. Avoid copying untouched planes back over guest edits.
- For compatible format 550/551 copies between distinct two-plane `b3a8` IOSurfaces, validate both rectangles and construct all four views before encoding either plane. Blit colour and opacity with their independent strides. The native path remains for unsupported views and other texture layouts. Only 550 was observed on the iPad.
- Report split stores, surface blits, paired copies and native fallbacks at the existing interval and when the GPU quiesces. No page content or URLs are recorded by these counters.
- The earlier Desktop Retina, launch, session and Remote features remain intact. The four temporary texture views per compatible copy may add overhead. Physical thermal and battery costs are unmeasured.

## Checks and artifacts

[ARM64 build and tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49433761081) · [IPA artifact](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49433761081/artifacts/16831301170) · [Prerelease and source](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-227)

IPA SHA-256 is `cedcac18c5f3cbba64db44f989db98334c30d2eaa72e3ed0296aa7e56b313e35`. Packaging used Xcode 27.2 and the iPhoneOS 27.2 SDK. The app and its helper need personal re-signing.

The [first test attempt](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49433761081/attempts/1) failed the worker-count equality check once after an intentionally missing ROM. The [first repeat](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49434264304) ran the unchanged binary 24 times. Make reused that binary after a same-second source edit. A [forced rebuild](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49434702285) then ran 12 unchanged and 12 instrumented processes. All 48 repeats passed. Every instrumented run saw the same three Mach thread ports at baseline and after each failed boot. The original failure remains unexplained. No timeout, assertion or cleanup logic was relaxed. The entire original session test job passed on rerun.

The main Metal suite covered both resource flags, full and partial rectangles, the earlier handoff, 16 overlapping writers, page bounds and CPU edits. A separate Metal test used a varying opacity pattern, copied a 192 × 198 region from (13, 27) to (29, 33), retired the producer, then reopened the backing in a second task and sampled all 123,904 pixels. All expected opacity values matched in guest RAM and in the reader shader. The additional test is in the outer source archive.

[WebKit frame test](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49435798314) rendered an offline HTML page with CSS, JavaScript, text and SVG in a hosted WKWebView. It captured two different frames before and after scrolling. The harness encoded those RGBA frames as synthetic XR tiles and sent them through the production copy, readback and remapping code. A second-task shader matched both frames across all 247,808 pixels. This exercises real WebKit content. It does not reproduce the guest Safari process, guest networking or the actual command stream emitted by the iPad VM.

## Device follow-up

**On your iPad**, start macOS from a full shutdown. Try the same page, scroll and switch tabs. If the page stays blank, paste `data:text/html,%3Ctitle%3EOK%3C/title%3E%3Ch1%3ETEST%3C/h1%3E` into a new Safari tab and press Return. This page needs no network. Check whether the tab title becomes **OK** and whether **TEST** is visible. Pause the Mac to record a final graphics sample. The useful lines in **Settings → Share henge.log** start with `WebKit XR totals`. Redact identifiers before sharing.

If the title changes without the heading, check the new copy counters. If no paired copies, split stores or surface blits occurred through the failure, the evidence points away from these paths. Look for a matching guest WebContent or GPU process report. A search page or blocked data URL makes the offline test inconclusive.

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
make -j4 -f Makefile -f ../integration/tests/web_sync.mk -f ../integration/tests/web_scroll.mk build/test_web_sync build/test_web_scroll
build/test_web_sync
build/test_web_scroll
make -j4 -f Makefile -f ../integration/tests/web_page.mk build/test_web_page
xcrun clang -fobjc-arc -Wall -Wextra ../integration/tests/capture_page.m -framework AppKit -framework WebKit -framework CoreGraphics -o build/capture_page
build/capture_page
build/test_web_page before.rgba after.rgba
```

## Public release verification

[Publication 49436413351](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49436413351) checked the successful test job and retained both attempts' logs. The public IPA matched the 13,728,192-byte Actions build byte for byte. The app and the JIT helper both report build 227 on SDK 27.2. The release tag identifies the tested integration commit. The source and test archive SHA-256 is `4555efd464e0bd67ca6b747b077cf825d61bf15c363c315d70640cdb694076f2`.

A [fresh Mac runner](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49436656408) downloaded the public files. It verified the checksums, source receipt, 52 ZIP entries, 33 resource seals, ARM64 executables, entitlements and the code signature. It rebuilt and passed the handoff, overlap, sync, scrolling and WKWebView tests directly from the published archive.

## Identical-frame comparison after publication

[Run 49436820148](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49436820148) checked out the two exact integration revisions on one ARM64 Mac using Xcode 27.2. The [comparison harness](https://github.com/stride-praline-2f-ai/Henge-Combined/tree/f99c6cfcc0021111db59a8d935defebf7e7226dd/tests) generated one pair of offline WKWebView frames, checked that they were different, and replayed the same bytes through both revisions. For each frame, a synthetic tag 303, flag 4 copy sent a format 550 tile to a second allocation. The producer retired and another task read the destination through a GPU shader.

| Renderer | Before scroll | After scroll |
| --- | --- | --- |
| Build 226 | 123,904 transparent, 0 matched | 123,904 transparent, 0 matched |
| Build 227 | 0 transparent, 123,904 matched | 0 transparent, 123,904 matched |

The input frame SHA-256 values were `2cf285c7b4d7c41d3ad7e6adf155e34969301bb44228e06d17476b20dd2fefe7` and `466cbcd09319515c58a9edc655b45f321f98ae1a961e4b4c645cd7157096e650`. The separate release assertions also passed. This reproduces a fully transparent page for this command on 226 and verifies the correction on 227.

## Full-size WebKit frames

[Run 49437100323](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49437100323) repeated the hosted WebKit test at the two reported iPad resolutions using the exact build 227 source tree. The [viewport harness](https://github.com/stride-praline-2f-ai/Henge-Combined/tree/58276f5a47a4f7673b9bd596b76a224f2d76359e/tests) split each frame into 48 independent 352 × 352 tiles, padding the edges. Each tile went through the format 550 copy, guest RAM, retirement and second-task Metal shader. The text, CSS, SVG and JavaScript fixture produced distinct frames before and after scrolling.

| WebKit frame size | Source pixels per frame | Frames passed |
| --- | ---: | ---: |
| 2752 × 2064 | 5,680,128 | 2 |
| 2560 × 1920 | 4,915,200 | 2 |

All 192 tile checks passed, covering 21,190,656 source pixels plus edge padding. These were independent tile replays. The test does not measure a live browser's scheduling, guest composition, real-site networking, frame rate or the physical iPad GPU.

## Pending physical check

The Mac runner has no connection to the affected iPad or its installed guest. Keep 227 as a prerelease until Safari displays live text and images on that Mac after scrolling and changing tabs. The user has the download and safe installation instructions. If it fails, obtain the last 227 counters at pause and the offline title/heading result before choosing a further rendering change. Avoid using build 226's save in 227.
