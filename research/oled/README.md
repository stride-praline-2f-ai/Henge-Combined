# Henge Combined • Matching the MacBook Pro OLED desktop

**Decision** — Target the MacBook Pro’s general-purpose Apple XDR Display (P3-2000 nits) preset within the shared brightness range. Start with a measured, color-managed SDR desktop at native pixel scale. Enable HDR only when the guest supplies verifiable HDR data. Preserve Build 21 as a selectable fallback. No new default or IPA is included here.

## What can match

Apple specifies P3 primaries and D65 for that MacBook preset. The 13-inch M4 iPad Pro also has a P3 tandem OLED panel. Both support 10–120 Hz and up to 1,000 nits full screen under appropriate conditions. The MacBook reaches 2,000 nits peak HDR and covers additional Adobe RGB colors. The iPad is specified for 1,600 nits peak HDR. Apple also calibrates the MacBook using Apple CMF 2026. A common target is achievable for in-gamut content. Physical identity across all lighting, brightness, spectral response, viewing angles and HDR highlights cannot be promised. A screen capture cannot measure emitted light.

The primary comparison is the same tagged image in iPad Safari beside the virtual Mac, then the same image on a physical PROLED MacBook at equal measured white. The first comparison holds the panel constant. Match white luminance with a meter when comparing two panels. Use a fixed environment with automatic adjustments off, including True Tone, Night Shift and Reduce White Point. Disable any guest color filters. Start with a cool device and repeat under sustained load. The original screenshot says Serious and 80% battery. It does not establish panel dimming. Do not use iPad Reference Mode as a vivid preset. Apple targets 100 nits SDR for supported reference content there.

## Evidence from the fork

[Successful Build 21](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/51888291144), commit [05c59b6](https://github.com/stride-praline-2f-ai/Henge-Combined/tree/05c59b6ab26d01d676e3b0c786725faa7ad5b352), uses [upstream ce54699](https://github.com/JacobSalih/iDream/tree/ce54699322b49cb532c6ab3801e3179d02cc35b4). Paths and line numbers below refer to the engine after applying the workflow patches through cpu21.patch. Build 21 did not change the presentation shader from Build 20. The IO22 branch pointed at the same SHA when checked.

| Stage | Observed behavior | Implication |
|---|---|---|
| devices/pvg_lite.c, display_set_page and swap | Identity matrix, display geometry, gamma descriptor copied. The optional island identity changes panel attributes. | A panel ID cannot certify the actual ColorSync transform. Inspect profile and gamma independently. |
| devices/pvg_metal.m, showOnLayer around 2630 | RGhA maps to RGBA16Float. Other scanout takes the BGRA8 path. | Check fourcc on each swap change. Half floats alone establish neither P3 nor HDR. |
| screen_shaders around 2537 | Plain RGB passes through. Half RGB is saturated to 0…1 before optional sRGB encoding. | Extended sRGB may lose wide colors here. A second encoding of ordinary encoded gray 128 yields about 188, which looks washed out. |
| prepareScreenForLayer and presentLoop | BGRA8Unorm output, shared pipelines, separate premultiplied cursor and guest-sized drawable. | 8 bits can cause banding. It does not by itself restrict primaries to sRGB. |
| ios/Henge/BootDisplay.swift, setColorSpace | Match Screen Colors selects sRGB or nil. Brightness controls view alpha over black. | Nil leaves content unmatched. Neither choice tells the guest to produce P3. At 100% the view is not dimmed by that slider. |
| devices/pvg_colorprobe.h, cp_capture_post | Readback of BGRA8 occurs before Core Animation. Source and post may come from different swaps. | Use static scenes. Do not equate post bytes with final light. Update the probe before changing drawable format. |

The upstream [probe notes](https://github.com/JacobSalih/iDream/blob/ce54699322b49cb532c6ab3801e3179d02cc35b4/docs/agents/colorprobe.md) measured encoded gray on macOS 15.6.1 using an iPhone 17 Pro. This is useful prior evidence only. A neutral gray identifies transfer behavior, never primaries.

## First experiment and decision rule

Open chart.html in guest Safari and natively. Use landscape, all three rows visible, pointer off the chart, no scaling or transparency overlays. The first two strips use the same component numbers in different named spaces. Pure P3 blue shares the sRGB blue chromaticity and is a weak discriminator. Red, green, orange and mint are more useful. The browser gamut label reports a capability, not the surface encoding. Repeat with a native color-managed test image in Preview to separate Safari-specific rendering from the desktop path.

1. Keep the original profile recorded. Capture using the original profile and then standard sRGB and Display P3 where macOS offers those options. Restore the original afterwards. Record guest OS, display ID, selected profile, actual CGDisplayCopyColorSpace result, reported gamut, thermal state, host screen and layer tags. Keep matching on for a documented Build 21 sRGB baseline.
2. Inspect the gray row. Encoded 128 is about 0.502. Linear 128 is about 0.216. Verify black, near-black steps and white. A lifted black in the source is already upstream. A zero source and nonzero post locates a presenter issue. Zero in both calls for checking overlays, color management and panel measurements. Dark macOS materials are intentionally above black.
3. Compare both strips against the six models in measure.py. Use raw numbers and the guest profile together. A custom ICC profile, an app-specific gamut map or ambiguous data should remain unclassified.

| Result | Implementation choice |
|---|---|
| P3 encoded with the expected P3 profile | First test a matching Display P3 layer on the existing 8-bit path. Keep the bytes unchanged. This isolates a tagging error cheaply. |
| Extended sRGB carrying out-of-range primaries | Decode signed values and convert to linear P3 **before** any clamp. Use the float path below. |
| Bounded sRGB with collapsed or gamut-mapped P3 samples | Preserve accurate sRGB. Obtain a genuine Display P3 guest output profile and rerun. Inspect app gamut support and virtual display reporting if the samples remain bounded. A host shader cannot reconstruct discarded color. |
| Linear input | Skip transfer decoding and use the measured primaries. Do not infer HDR from linearity. |
| Both test paths already match | Do not boost saturation. Check pixel scaling, dynamic brightness, near-black response, ambient adaptation, wallpaper and transparency. |
| Unknown or custom ICC | Keep compatibility mode. Do not guess based on the panel model or use the closest score alone. |

Example from the reference math, not from the user's iPad. P3 red in extended encoded sRGB is approximately (1.09307, −0.22674, −0.15013). Build 21 saturation produces (1, 0, 0), exactly the same output as sRGB red. Correct conversion gives linear P3 (1, 0, 0) for the first and (0.82246, 0.03319, 0.01708) for the second. Reinterpreting every sRGB pixel as P3 would oversaturate normal sRGB content.

## Proposed fork changes, in order

**1. Instrument the real session.** Add an opt-in, one-shot diagnostic in SessionView, backed by the existing probe. Initially log only numeric patch medians, source format, mode, gamma checksum changes, active screen gamut, output format, layer profile, and scale. Avoid storing the user's desktop by default. Extend tools/henge-agent.m with a versioned, read-only display report through host/share.c. Use CGDisplayCopyColorSpace on the display carrying the desktop, compare with standard named spaces and report unknown for custom profiles. Recheck after display or profile changes, reconnect and resume. Use the observed transfer and primaries to validate a profile mapping. Never apply an unverified gamma table. A profile change can already be incorporated by WindowServer.

**2. Keep one owner for output configuration.** In BootDisplay and DisplayRouter associate configuration with the actual window screen and display target, including external screens. Resolve a source description independently from the target. Keep old preferences in Compatibility mode. Rebuild or reattach on profile change with a new layer generation, invalidate cached pipeline selection, mark the static desktop dirty and recheck the generation after nextDrawable. Do not let SwiftUI and the presenter race to overwrite the color space. Maintain a safe BGRA8 fallback on unsupported formats, missing helper or pipeline failures.

**3. Implement the measured path in the existing Metal pass.** For float SDR use RGBA16Float, extendedLinearDisplayP3 and EDR disabled. Use transform.h on sampled RGB, with the measured transfer and primaries. No early saturation, extra gamma, artistic contrast or second full-screen pass. Handle invalid values and explicitly map genuinely out-of-target colors at the final boundary. Use a matching float attachment for plain, half and cursor pipelines. For native 1:1 output sample pixel centers. If resampling is necessary, decode before interpolation and scale once. For a premultiplied encoded cursor, handle zero alpha, unpremultiply, decode, convert from verified cursor primaries, then premultiply in linear light. Validate colored cursor fringes. Reuse pipelines keyed by pixel format and conversion. The shader in this fork is compiled from a string. Concatenate the header source into that string at build time or compile a metallib. A runtime include of a local file will not resolve on-device.

**4. Cover auxiliary paths.** Update cp_capture_post, cp_post_check, the GPU test copy, half_to_byte, hv_pvg_metal_snapshot and PNG exports. A float readback needs eight bytes per pixel and format metadata. Preserve a tagged P3 export or explicitly convert to tagged sRGB for legacy output. A per-channel lookup table cannot implement a cross-channel gamut matrix. Keep raw cursor-free samples or mask the cursor. Repeat with external display attach/detach, suspend/resume, profile changes on a static desktop and the old driver. Generate a new overlay after cpu21.patch in both workflow jobs and include its tests and source in the build artifact.

**5. Separate HDR from desktop color.** Only enable wantsExtendedDynamicRangeContent after confirming guest EDR support, known transfer, diffuse white and real highlight samples. Values above one in one sRGB channel alone can indicate ordinary wide-gamut SDR. Test a neutral HDR ramp. Adapt to the active screen’s currentEDRHeadroom and its changes, preserve SDR white and roll highlights into available headroom once. Avoid applying two tone maps. Keep SDR when headroom is one or the guest has already tone mapped. Do not request continuous HDR brightness for ordinary desktop UI.

**6. Guard sharpness and heat.** At 2752 × 2064 verify drawable, guest and final physical destination rectangles, including integral origin. Check a one-pixel grid, thin stems and motion in landscape with the toolbar hidden. Do not force the MacBook’s differently shaped resolution. A float drawable adds 21.67 MiB per buffer, about 65 MiB for three and 1.36 GB/s of theoretical extra writes at 60 Hz, twice that at 120 Hz. These are arithmetic estimates before compression, not measured power. Preserve idle frame skipping. Compare the tagged 8-bit control and float candidate at equal luminance and workload on a cool device, then after 20 minutes. Record p95 frame interval, dropped frames, thermal state, watts and sustained screen luminance.

## Proposed acceptance gates

- Correctly tagged sRGB content stays visually stable across outputs. P3 test colors stay distinct wherever the native reference separates them. Preserve black, gray neutrality and monotonic near-black steps. Test an independent image with embedded profiles and native UI.
- For static patches allow one byte of rounding on the legacy path. For the new path compare float values against an independent ColorSync reference before compositing. Investigate any deviation over 0.002 in normalized linear RGB.
- On both physical panels use the same meter, observer convention, patch size, ambient light and white luminance. Suggested SDR gates are median ΔE00 ≤ 1 and 95th percentile ≤ 2 for common in-gamut patches, with white luminance within 2%. Separately assess visually matched whites, shadows and motion. These are engineering targets, not Apple specifications or measured results.
- Do not promote the candidate if it introduces earlier thermal dimming, scaling blur, idle redraws, cursor defects or stale output after a display change.

## Reproduction

The kit uses Python 3.9+ and C++17. Run from this directory.

```sh
python3 -B -m unittest -v
c++ -std=c++17 -Wall -Wextra -Werror check.cpp -o check
./check
```

For an existing Build 21 development install, use the pinned upstream tools/colorprobe with Xcode device access, the actual HENGE_DEVICE and HENGE_BUNDLE environment values, and the usual signing and JIT setup. The upstream defaults refer to another device. Shut down the guest cleanly before probe.sh launch because it terminates the existing app. The script calls itself for capture, so make the local script executable. Verify probe_start in idream.log before collecting. Run probe.sh capture only with the test chart visible. The upstream summary uses NumPy and Pillow. Captures contain full desktop pixels and may include private data. Keep them local and remove them when finished.

Use the upstream post PNG to locate the common left edge, exclusive right edge and three strip centerlines in guest pixels. Substitute real coordinates for these examples.

```sh
python3 measure.py /path/to/frame-001.json 100 1700 240 410 600
```

Keep the matching -src.raw and -post.raw beside the JSON. The script reads five-by-five patch medians from tightly packed Build 21 v2 captures. It prints model errors, sample values, out-of-range counts and the largest deviation from Build 21’s expected post bytes. It rejects poor or ambiguous fits. The model thresholds are provisional. Do not apply them to a new float post format. Synthetic tests exercise ten format/model combinations, invalid input and primary clipping. The portable shader math was tested in C++ only. No Metal device or physical display was available.

## Primary sources

- [Apple PROLED XDR technology paper, pp. 8–13](https://www.apple.com/macbook-pro/proled-xdr-display/pdf/PROLED_XDR_Display_Technical_Paper.pdf) and [MacBook Pro specifications](https://www.apple.com/macbook-pro/proled-xdr-display/specs/)
- [13-inch M4 iPad Pro specifications](https://support.apple.com/en-us/119891) and [Reference Mode](https://support.apple.com/en-gb/111792)
- [macOS display profiles](https://support.apple.com/guide/mac-help/change-your-displays-color-profile-mchlf3ddc60d/mac) and [CGDisplayCopyColorSpace](https://developer.apple.com/documentation/coregraphics/cgdisplaycopycolorspace(_:))
- [CAMetalLayer color matching](https://developer.apple.com/documentation/quartzcore/cametallayer/colorspace), [Display P3](https://developer.apple.com/documentation/coregraphics/cgcolorspace/displayp3), [extended linear P3](https://developer.apple.com/documentation/coregraphics/cgcolorspace/extendedlineardisplayp3)
- [Apple’s Metal EDR walkthrough](https://developer.apple.com/videos/play/wwdc2022/10114/) and [current EDR headroom](https://developer.apple.com/documentation/uikit/uiscreen/currentedrheadroom)
- [CSS Color 4 conversion matrices and extended transfer functions](https://www.w3.org/TR/css-color-4/#color-conversion-code)
