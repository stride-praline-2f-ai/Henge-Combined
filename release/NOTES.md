# Henge Combined Ultimate

One ad-hoc ARM64 IPA targeting the 13-inch iPad Pro M4 and iPhone Duo. The app combines persistent JIT plans and segmented cache reclamation, corrected Metal page mapping, adaptive thermal scheduling, pressure-aware guest memory, hinge-aware layouts and optional guest peripherals.

## Installation

Back up existing VMs and shut them down first. The bundle ID can replace an earlier Henge installation. Download **Henge-Combined-Ultimate.ipa** and verify its SHA-256 against **SHA256SUMS.txt**. Re-sign the app, helper and framework through a compatible sideloader with your own provisioning. Debugger attachment and a working JIT method are required. Extended memory and address space depend on provisioning. Apple firmware, installation images and personal signing credentials are excluded.

This is a prerelease. Automated ARM64 tests and package verification cannot establish on-device installation, JIT activation, macOS guest compatibility, thermal improvement, battery life or a Speedometer gain on iOS or iPadOS 27.2.1. Live resizing, guest GL and Rosetta behavior are experimental. Camera, microphone, location, Bonjour and clipboard forwarding require opt-in. Apple service sign-in is not guaranteed.

## Source and credits

The source-and-tests archive contains the patched Henge source, build wrapper, Husk, linked dependency sources, workflow logs, test reports and technical documentation. **SOURCE.txt** identifies the exact revisions. Henge is GPL-2.0-or-later. Credit goes to Leviidev, BlkDev9, JacobSalih, stride-praline-2f-ai, Husk and upstream and community contributors listed in the review. See the license and bundled third-party notices.
