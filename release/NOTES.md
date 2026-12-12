# Henge Combined Ultimate

One ad-hoc ARM64 IPA targeting the 13-inch iPad Pro M4 and iPhone Duo. The app combines persistent JIT plans and segmented cache reclamation, corrected Metal page mapping, adaptive thermal scheduling, pressure-aware guest memory, hinge-aware layouts and optional guest peripherals.

## Installation

Back up existing VMs and shut them down first. The bundle ID can replace an earlier Henge installation. Download **Henge-Combined-Ultimate.ipa** and verify its SHA-256 against **SHA256SUMS.txt**. Re-sign the app, helper and framework through a compatible sideloader with your own provisioning. Debugger attachment and a working JIT method are required. Extended memory and address space depend on provisioning. Apple firmware, installation images and personal signing credentials are excluded.

This is a prerelease. Automated ARM64 tests and package verification cannot establish on-device installation, JIT activation, macOS guest compatibility, thermal improvement, battery life or a Speedometer gain on iOS or iPadOS 27.2.1. Live resizing, guest GL and Rosetta behavior are experimental. Camera, microphone, location, Bonjour and clipboard forwarding require opt-in. Apple service sign-in is not guaranteed.

## Source and credits

The source-and-tests archive contains the patched Henge source, build wrapper, Husk, linked dependency sources, workflow logs, test reports and technical documentation. **SOURCE.txt** identifies the exact revisions. Henge is GPL-2.0-or-later. Credit goes to Leviidev, BlkDev9, JacobSalih, stride-praline-2f-ai, Husk and upstream and community contributors listed in the review. See the license and bundled third-party notices.

## Build evidence

[ARM64 build](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48915836520) · [CPU settings](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48915692446) · [Window tests](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48916759543) · [Pairing](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/48916095479) · [Engineering notes](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/ENGINEERING.md) · [Development status](https://github.com/stride-praline-2f-ai/Henge-Combined/blob/main/DEVELOPMENT_STATUS.md)

Xcode 27.2 (27B52) with iPhoneOS SDK 27.2. Standalone AppKit support is experimental. SwiftUI and Catalyst window apps require a Mac guest. The source archive includes test limitations and warnings.

IPA SHA-256 is `7f622b0b489a7209fd76f3ad27374f94c8bef97ee7ddefcd629a3fe3b824844d`.
