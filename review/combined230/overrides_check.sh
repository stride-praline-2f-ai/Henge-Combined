#!/usr/bin/env bash
# Temporary, single-process Swift harness. Does not write to the app checkout.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
src=$(cd "$1" && pwd)
test "$(git -C "$src" rev-parse HEAD^{tree})" = 0334a72f46e43b2ada804a69b23314153b38ab13
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git -C "$src" archive HEAD ios/Henge/EngineTuning.swift ios/Henge/ProcessActivity.swift tests/test_power_mode.swift | tar xf -
flags=()
if [[ $(uname -s) = Linux ]]; then flags+=(-static-stdlib); fi
for version in original adapted; do
    if [[ $version = adapted ]]; then git apply "$here/overrides.patch"; fi
    swiftc "${flags[@]}" ios/Henge/EngineTuning.swift "$here/overrides.swift" -o probe
    ./probe | tee "$version.log"
    if [[ $version = original ]]; then grep -Fx 'Stale override reproduced' "$version.log"
    else grep -Fx Restored "$version.log"; fi
    swiftc "${flags[@]}" ios/Henge/{EngineTuning,ProcessActivity}.swift tests/test_power_mode.swift -o power
    ./power
done
