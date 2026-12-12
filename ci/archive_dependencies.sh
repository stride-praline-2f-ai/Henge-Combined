#!/bin/bash
# Run from the workspace after the iOS build. Archive the exact sources,
# including Meson's downloaded subprojects and Rust's locked packages.
set -euo pipefail
here=$PWD
mkdir -p reports/dependencies
dest="$here/reports/dependencies"
(
  cd Husk/third_party
  shasum -a 256 sources/{glib-2.83.0.tar.xz,libffi-3.5.0.tar.gz,libslirp-v4.9.1.tar.gz} > "$dest/downloads.sha256"
  cp sources/libffi-3.5.0.tar.gz "$dest"
  tar -C build --exclude='_husk_build' --exclude='.git' -czf "$dest/network-sources.tar.gz" glib-2.83.0 libslirp-v4.9.1
)
(
  cd Husk/src/rppairing-ios
  cargo vendor --locked --quiet "$RUNNER_TEMP/rust-sources" > "$dest/vendor-config.toml"
  tar -C "$RUNNER_TEMP" -czf "$dest/rust-sources.tar.gz" rust-sources
  sed -i '' "s|$RUNNER_TEMP/rust-sources|rust-sources|g" "$dest/vendor-config.toml"
)
