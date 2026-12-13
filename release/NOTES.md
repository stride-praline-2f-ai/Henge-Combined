# Henge Combined Ultimate

One ad-hoc ARM64 IPA targeting the 13-inch iPad Pro M4 and iPhone Duo. The app combines persistent JIT plans and segmented cache reclamation, corrected Metal page mapping, adaptive thermal scheduling, pressure-aware guest memory, hinge-aware layouts and optional guest peripherals.

## WebKit and colour update

The previous Combined build could bind colour and alpha to different storage. This release uses one backing for every plane and checks the complete page list and layout before sharing across processes. It restores Build 129’s joint test for direct BGR10_XR and R8 textures. A pair that fails preflight uses a shared IOSurface. For supported writes it copies only visible pixels to guest memory on the producing Metal command buffer. It also follows iDream’s live layer opacity policy and uses sRGB for boot frames.

The ARM64 runner tested WebKit-style packed colour and separate alpha, remapping, changing CPU pixels and the actual display shaders. The runner selected the shared IOSurface path. Direct extended-range rendering still needs a compatible physical GPU for testing. Real Safari page rendering and colour accuracy on the Duo and M4 are still unverified.

## Included changes from 13 December

* Bound Metal views to guest allocations, copy valid partial final rows and combine matching-stride plane transfers.
* Fix split camera payloads, skip JPEG encoding when a frame is waiting, and correct USB speed and touch descriptors.
* Roll back partial RAM mappings and clean up devices rejected by a full PCI bus.
* Enforce separate thermal recovery intervals and shorten optional ARM64 page-end checks.

## Installation

Back up existing VMs and shut them down first. The bundle ID can replace an earlier Henge installation. Download **Henge-Combined-Ultimate.ipa** and verify its SHA-256 against **SHA256SUMS.txt**. Re-sign the app, helper and framework through a compatible sideloader with your own provisioning. Debugger attachment and a working JIT method are required. Extended memory and address space depend on provisioning. Apple firmware, installation images and personal signing credentials are excluded.

This is a prerelease. Automated ARM64 tests and package verification cannot establish on-device installation, JIT activation, macOS guest compatibility, thermal improvement, battery life or a Speedometer gain on iOS or iPadOS 27.2.1. Live resizing, guest GL and Rosetta behavior are experimental. Camera, microphone, location, Bonjour and clipboard forwarding require opt-in. Apple service sign-in is not guaranteed.

## Source and credits

The source-and-tests archive contains the patched Henge source, build wrapper, Husk, linked dependency sources, workflow logs, test reports and technical documentation. **SOURCE.txt** identifies the exact revisions. Henge is GPL-2.0-or-later. The combined distribution uses GPL version 3. The source archive includes both license texts. Credit goes to Leviidev, BlkDev9, JacobSalih, stride-praline-2f-ai, Husk, Diego Gonçalves and upstream and community contributors listed in the review. See the license and bundled third-party notices.

## Build evidence

[ARM64 build](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49136751434) · [CPU settings](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49136751598) · [Window tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49136751605) · [Pairing](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49136750925) · [Engineering notes](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/ENGINEERING.md) · [Development status](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/DEVELOPMENT_STATUS.md)

Xcode 27.2 (27B52) with iPhoneOS SDK 27.2. Standalone AppKit support is experimental. SwiftUI and Catalyst window apps require a Mac guest. The source archive includes test limitations and warnings.

IPA SHA-256 is `35da8c11da78752b4c846bbee0c51e2fea817bda7903fd9f7e0635b99b8d741b`.
