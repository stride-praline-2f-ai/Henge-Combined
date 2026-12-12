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
codesign -d --entitlements - "$app" > "$staging/embedded.plist"
python3 - "$staging/embedded.plist" Henge/ios/Henge/Henge.entitlements "$app" <<'PY'
from pathlib import Path
import sys, plistlib
actual, expected, app = map(Path, sys.argv[1:])
ent = plistlib.loads(actual.read_bytes())
if ent != plistlib.loads(expected.read_bytes()):
    raise SystemExit('Signature entitlement values differ from reviewed source')
print('Verified entitlements', sorted(ent))
for p in app.rglob('*'):
    if p.suffix.lower() in {'.p12','.p8','.pem','.key','.mobileprovision'}:
        raise SystemExit(f'Unexpected signing material {p.name}')
print('Application metadata', {k:v for k,v in plistlib.loads((app/'Info.plist').read_bytes()).items()
       if k in {'CFBundleIdentifier','MinimumOSVersion','DTSDKName','HengeBuildCommit'}})
PY
test -s "$app/henge-jit.js"
test -s "$app/tl-samples.dmg"
gzip -t "$app/henge-agent.gz"
gzip -t "$app/henge-touch-agent.tar.gz"
tar -tzf "$app/henge-touch-agent.tar.gz"
python3 - "$app" <<'PY'
import pathlib, plistlib, sys
app = pathlib.Path(sys.argv[1])
info = plistlib.loads((app/'Info.plist').read_bytes())
helper = plistlib.loads((app/'PlugIns/HengeJITHelper.appex/Info.plist').read_bytes())
assert helper['CFBundleIdentifier'].startswith(info['CFBundleIdentifier']+'.')
for key in ('NSCameraUsageDescription','NSMicrophoneUsageDescription','NSLocationWhenInUseUsageDescription','NSLocalNetworkUsageDescription'):
    if not info.get(key): raise SystemExit('Missing usage description '+key)
if tuple(map(int,info['DTSDKName'].removeprefix('iphoneos').split('.'))) < (27,2):
    raise SystemExit('Duo build requires iPhoneOS SDK 27.2 or newer')
print('Verified app extension namespace, JIT and guest helper resources, SDK and privacy descriptions')
PY
