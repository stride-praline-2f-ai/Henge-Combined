# Henge Combined

Henge Combined builds the BlkDev9 engine with selected Leviidev Henge changes
and a separate experimental variant for device-specific work. Target devices
are the 13-inch iPad Pro M4 with 16 GB and the iPhone Duo with A20 Pro.

[Development status](DEVELOPMENT_STATUS.md) records the build history, exact
source revisions, upstream review and outstanding device work.
[Prereleases](https://github.com/stride-praline-2f-ai/Henge-Combined/releases)
include installation notes and links to the matching source and tests.

## Build variants

- **Baseline** builds pinned BlkDev9 source with its SwiftUI compilation fix.
- **Upstream candidate** adds the upstream loop exit-check change and the
  adapted IOSurface copy-hash fix, with a regression test for byte coverage.
- **Experimental** adds optional M4 and Duo starting profiles. The switch is
  off by default. These profiles have not been tuned against sustained Safari
  or thermal measurements on the target devices.

The Actions workflow uses a macOS ARM64 runner, reports the actual iPhoneOS SDK
and runs host tests before compiling and validating each IPA. The packages are
ad-hoc signed for re-signing with a compatible sideloader. A guest macOS image
and Apple firmware are obtained separately by the app.

## License

Henge is GPL-2.0-or-later. Henge and HengeVM are the work of Leviidev and the
project contributors. The engine incorporates work from BlkDev9. The patch
series preserves upstream commit attribution, and the corresponding source
carries the original notices and the third-party licenses.
