# Henge Combined build preview 1

The baseline is the pinned BlkDev9 engine with its SwiftUI build fix. The upstream
candidate adds Leviidev's backward-loop exit-check default and the full-range
IOSurface copy hash with byte-coverage tests. An experimental IPA, when attached,
adds opt-in starting profiles for the 13-inch iPad Pro M4 and iPhone Duo. The
profile switch starts off. This preview has build and host test coverage.
Sustained Safari performance, thermal behavior, device installation and Duo
postures require physical verification on iOS/iPadOS 27.2.1.

## Install

1. Download the desired IPA and compare its SHA-256 to `SHA256SUMS.txt`.
2. Re-sign and install it with a sideloader compatible with your device and OS
   version. The package has an ad-hoc signature. The sideloader and your own
   provisioning determine the entitlements available on device.
3. Open Henge and select a JIT method supported by your device and installation.
   Follow Henge's pairing prompts if your method requires pairing.
4. Create or open a Mac in Henge. Any guest OS or ROM needed by Henge is obtained
   separately on the device. Prefer a separate test VM for this preview.

All variants use Henge's bundle identifier. Re-signing under the same identifier
can replace an installed variant. Back up any important VM data before switching
builds.

## Known issues

- Installation and JIT pairing on 27.2.1 remain to be tested on the two target
  devices. Both device profiles are experimental.
- The full-range hash fixes missed changes in copied video surfaces. Its
  bandwidth and thermal costs under sustained Safari use remain unmeasured.
- The Duo profile trades refresh rate for less potential display work. Test
  folded, unfolded and laptop-style use separately before comparing scores.

## Source and results

Each reports-and-source archive contains the complete job log, the host tests,
bundle validation and matching Henge, Husk and integration source. The source
manifest records the Actions run, integration commit and engine tree for each
IPA. Henge is GPL-2.0-or-later. Original author credits and third-party notices
are included in the sources. The IPA does not include Apple firmware, a macOS
installation image or private signing credentials.
