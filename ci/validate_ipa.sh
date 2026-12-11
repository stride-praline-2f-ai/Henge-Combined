#!/usr/bin/env bash
set -euo pipefail
ipa=${1:?missing IPA path}
staging=$(mktemp -d)
trap 'rm -rf "$staging"' EXIT

shasum -a 256 "$ipa"
unzip -tq "$ipa"
ditto -x -k "$ipa" "$staging"
app="$staging/Payload/Henge.app"
for plist in "$app/Info.plist" "$app/PlugIns/HengeJITHelper.appex/Info.plist" \
             "$app/Frameworks/StikJIT.framework/Info.plist"; do
    plutil -lint "$plist"
done
for binary in "$app/Henge" "$app/PlugIns/HengeJITHelper.appex/HengeJITHelper" \
              "$app/Frameworks/StikJIT.framework/StikJIT"; do
    xcrun lipo -verify_arch arm64 "$binary"
    xcrun otool -L "$binary"
done
codesign --verify --deep --strict --verbose=2 "$app"
firmware=$(find "$app" \( -iname '*.ipsw' -o -iname 'avpbooter*' -o -iname 'avpsepbooter*' \
    -o -iname 'installassistant.pkg' -o -iname 'Install macOS*.app' \) -print)
if [[ -n "$firmware" ]]; then
    printf 'Found Apple restore or installation assets in IPA\n%s\n' "$firmware" >&2
    exit 1
fi
