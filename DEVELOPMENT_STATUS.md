# Safari page refresh · Build 228

**Physical verification pending.** The M4 iPad user reports that Safari works on the same virtual Mac and macOS version in official iDream and across the `henge-` builds they tried. Combined 227 displayed a page briefly and then lost it. The automated comparisons below isolate renderer defects. They do not establish what sequence guest Safari used.

[Previous investigation](review/status-session-227.md) · [Build and tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49439789434) · [Installation, licensing and rebuild instructions](README.md)

## Revisions

| Component | Revision |
| --- | --- |
| Integration | `b5bf531d621591a44bddac7f2800dfed6b4c50cb` |
| Reconstructed iDream | `59375e8268ca154a52654a07173c31686e600284` |
| Effective source tree | `88b34c1942f075433a5c49838949b7d23e93238e` |
| Desktop reference from henge- | `380d80766f4f86841656609ce09a28c0f0b7a024` |
| Official iDream 0.0.3 build 212 | `6c70d830263d7501013c809c4f2661c66c26ddab` |
| Husk | `a1c8039673101202e96566110d407ff9408cd3a1` |
| StosSign | `01dd7bc4f5084ade9e2ebbc7e338dc2e3f454d77` |
| StikJIT | `32287268fa5824f9edce4cb359f5833ce0cf7b00` |
| Henge plane layout and directory reference | `6f8d90a284da9ae48cd06721e6998be130873606` |
| Henge page lists | `9bedbd9cdbd4da2352b45d0128dda404fff6b572` |
| Henge unmap fence | `51e102dc76c0e476c83588ad941c2c85499b9ba2` |

## What the device reported

The current 227 session booted from cold at 2752 × 2064 with Desktop and Retina off. At pause it had six paired format 550 views, five stores and 30 shader bindings. It reported zero early handoffs, split stores, surface blits, paired copies and native fallbacks. This run did not exercise the paired-copy repair in build 227. The separate 1085 × 701 plane 1 format 30 texture is RG8. Its owner is unknown. The counts cover all processes. The previous session embedded at the top of the log is excluded.

All 129 DNS requests received responses. That leaves transport, page execution, guest process failures and final composition open. The successful JIT self-test and zero reported Metal failures cannot establish whether a page remained visible. No raw device logs are included.

## What changed

* A cached mapped texture can keep its object number and descriptor address after the guest replaces the mapping at that address. The renderer checks the mapping ID before reusing that cached view. It keeps the old surface available to other owners. An unreadable record is rejected.
* A shader can name an XR texture missing from the resource preamble. On first binding, the renderer checks for changed guest bytes if that shared allocation has not been prepared during this submission. Pending GPU writes retain priority. Repeated binds in a submission share the result.
* The new `WebKit refresh` line counts mapping changes, additional checks and actual uploads. The three opacity counts classify bindings with at least one nonzero opacity byte, completely clear opacity, or pending/unknown state. Padding is excluded. These counters omit URLs, pixel values and user identifiers.
* Costs include an extra eight-byte guest read for cached mapped texture lookups, occasional plane hashing and an opacity-presence check during copies. No hardware power or timing claim is made. The CPU engine, display shader, Desktop Retina, optional Remote, manual sessions, startup display and automatic reopening remain as in 227.

## Reproduction and results

[Initial failure on 227](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49439272920) · [Corrected compute reads](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49439493872) · [Full render comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49439773764) · [Official iDream comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49440007269)

The hosted WKWebView loaded local HTML, CSS, JavaScript and SVG, then scrolled. The test converted those frames into XR data in synthetic guest memory. The production Metal renderer received serialized commands and rendered to a separate RGBA target. A compute shader sampled the same source independently. The table counts mismatched pixels per 352 × 352 draw.

| Case | iDream 212 | Combined 227 | Combined 228 |
| --- | ---: | ---: | ---: |
| First frame | 0 | 0 | 0 |
| Declared update | 0 | 0 | 0 |
| Updated bytes, omitted from resource list | 38,721 | 38,721 | 0 |
| Reused slot and address, new mapping while old backing is clear | 123,904 | 123,904 | 0 |
| Same image with descriptor moved | 0 | 0 | 0 |

The previous renderers failed the pixel assertions and their comparison jobs remain red. The corrected renderer passed 35 draws and 35 compute reads, with 30 further changes of frame. The release workflow independently requires the live-frame checks. During development a test referred to counters absent from the older source and an environment check relied on a human-readable display field. Both comparisons were run again after repairing the harness. The portable layout fixture was also updated and checks nonzero padding around fully clear content and an isolated last-byte edit.

[Full viewport run](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49440075282) kept 48 allocations live through the original page, scrolled page and return. Three 2752 × 2064 frames and three 2560 × 1920 frames passed. Each size used 143 mapping changes and 288 shader bindings, with no RGBA mismatches across 31,785,984 source pixels plus edge padding.

[Two-task run](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49440323937) used a producer shader to write the page and submitted the consumer without waiting on the CPU. Its six views, five stores, 30 bindings and zero copies match the device totals. All five GPU writes preserved opacity and the consumer returned the expected pixels. The order, flags and synthetic aliases are test choices. This is not a capture of the guest command stream.

## Comparison with henge-

The user reports working pages across every version they tested. The reviewed build [111](https://github.com/stride-praline-2f-ai/henge-/tree/5f04ca6f04bbe612567c35f277492c83902dfadc), [118](https://github.com/stride-praline-2f-ai/henge-/tree/59176daa6c76ea6adadd5940401bf5f2243a6a22) and [129](https://github.com/stride-praline-2f-ai/henge-/tree/99de47243c6caed1dac14c784b71ce935429571c) patches include a direct path conditional on Apple9 support, layout and successful creation of separate BGR10_XR and R8 views. They share a different GPU codebase from iDream. In 129, the linear format table returns zero bytes per pixel for paired 550. Simply copying the direct-view path would risk an unshared private texture for that format.

[Prior renderer comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49440605316) reconstructed 129, verified its follow-up hashes and checked the final renderer blob `4d4a772afe6a3fc87002645a72a2bfb59f4ba9c6`. The hosted Apple Paravirtual device reported no Apple9 support. Its fallback had the same two mismatches as 212 and 227. This comparison cannot resolve the on-device difference. The user's successful experience in both other apps makes it particularly important to verify whether the affected iPad actually hits either corrected case.

[One mapping per allocation](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49441045228) paired two views of each of three surfaces and used fresh descriptor addresses. Both 227 and 228 matched the reported six views, five stores, 30 bindings and zero copies, with zero shader or guest opacity errors. This counterexample shows why matching the totals alone does not isolate the fault. The iDream and 129 hosted comparison jobs reported guest opacity errors and mismatches on later reads. They remain failed. The first four-way attempt is invalid because the fixture overlapped its last descriptor and command storage. The linked run uses disjoint ranges and asserts their bounds.

## QA status

The ARM64 session job passed all 22 steps, including core, VM lifecycle, storage, display, input, memory, launch, resume, encrypted Remote loopback, HEVC and Metal tests. Separate local sanitizer runs passed the 33 page-list checks, XR layout, padding and opacity boundaries, deferred mapper acknowledgement and five display modes. The 228 change from the 227 engine is confined to `devices/pvg_metal.m`. The latest reviewed iDream main revision `c7d150a0488fb696bd3ebb3722a2b63067e317ea` contains no later edits to that renderer.

[Independent verification](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49441307296) rebuilt the exact 228 tree, ran the refresh and both two-task suites three times each, and repeated the full viewport checks at both sizes. All three short suites also passed with Metal API Validation enabled. Compiler warnings remain for inherited deprecated Metal resource and store-action APIs. No warnings were promoted to test passes or filtered out of the run logs.

## Package

[Actions IPA](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49439789434/artifacts/16833078607) · [Prerelease and corresponding source](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/idream-0.0.3-session-228)

All 25 package steps passed with Xcode 27.2 and iPhoneOS SDK 27.2. The archive checks covered signature structure, ARM64 slices, bundle identifiers, JIT extension and framework, helper resources, entitlements, permission strings, absence of packaged firmware and the presence of the new diagnostics. The build used ad-hoc signing. IPA SHA-256 is `9e03e034c12f640f1a24d1d3081f846d7ff45a3a24130a4caf80a640ec5ae73c`.

[Publication verification](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49441740867) passed. The publisher re-downloaded the draft assets, verified all checksums, published the prerelease, then downloaded the public IPA independently. The 13,727,684 bytes matched the Actions artifact byte for byte. The IPA, corresponding source and tests, SOURCE.txt and SHA256SUMS.txt are public.

## Next verification

A hosted runner cannot reach the user's iPad, installed guest or live tabs. The release stays a prerelease. To protect the virtual disk, reopen an existing save using its original build and shut down macOS normally. Back up the disk and auxiliary storage before replacing the app. The ad-hoc app, JIT helper and embedded framework need personal re-signing. Follow the [installation guide](README.md). There are no firmware, guest images or personal signing credentials in this distribution.

On the reported Mac after cold startup, check whether real text and images stay visible for a minute, while scrolling, switching tabs and returning. If needed, try the offline address `data:text/html,%3Ctitle%3EOK%3C/title%3E%3Ch1%3ETEST%3C/h1%3E`. A title of OK with a missing TEST heading distinguishes missing document pixels from a network failure for this page. A blocked URL or a search is inconclusive.

If pages still disappear, pause once and retain just the last current-session `WebKit refresh` and `WebKit XR totals` lines. Zero XR mapping changes and zero extra uploads would weaken both specific hypotheses for that session. Do not infer a guest crash from an identity query or infer Safari activity from a texture format. Cross-check guest WebKit crash reports and composition paths outside these XR surfaces before proposing further changes. Thermal, energy, colour and Safari results on physical devices remain unverified.

## Reproduction

Use the [source reconstruction instructions](README.md#rebuild-and-verify) with sibling folders named `integration` and `Henge`. The hosted tests use an Apple Silicon Mac with Metal and WebKit. The additional full-screen and two-task harnesses are included in the outer source archive. The previous record covers the page-list, layout, mapping, handoff and overlap tests.

```sh
cd Henge
make -j4 -f Makefile -f ../integration/tests/web_refresh.mk -f ../integration/tests/web_twotask.mk -f ../integration/tests/web_shared.mk DEFS=-DCOMBINED build/test_web_refresh build/test_web_twotask build/test_web_shared
xcrun clang -fobjc-arc -Wall -Wextra ../integration/tests/capture_page.m -framework AppKit -framework WebKit -framework CoreGraphics -o build/capture_page
build/capture_page
build/test_web_refresh before.rgba after.rgba
build/test_web_twotask before.rgba after.rgba
build/test_web_shared before.rgba after.rgba
```

The [viewport workflow](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/c4a029fc01d84ebb6807daca8027d9a600c6046d/.github/workflows/visible-frame.yml) gives both sets of compile flags. For the earlier test harnesses and all source references, see the [227 investigation](review/status-session-227.md). Refer to [GPLv3](LICENSE), the developer credits in the [README](README.md) and individual dependency licence files.
