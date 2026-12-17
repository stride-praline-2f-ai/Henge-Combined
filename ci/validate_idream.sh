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
python3 integration/ci/check_entitlements.py "$app/Henge" Henge/ios/Henge/Henge.entitlements
python3 - "$app" <<'PY'
from pathlib import Path
import sys, plistlib
app = Path(sys.argv[1])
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
tar -tzf "$app/henge-touch-agent.tar.gz" | grep -Fx 'Henge Touch Agent.app/Contents/MacOS/henge-touch-agent'
python3 - "$app" <<'PY'
import pathlib, plistlib, sys
app = pathlib.Path(sys.argv[1])
info = plistlib.loads((app/'Info.plist').read_bytes())
helper = plistlib.loads((app/'PlugIns/HengeJITHelper.appex/Info.plist').read_bytes())
assert "_henge-vm._tcp" in info["NSBonjourServices"]
binary=(app/"Henge").read_bytes()
for token in (b"WebKit refresh:", b"MacDisplayGeometry", b"desktopLayout", b"lastBootDisplay", b"HRDecoder", b"HRViewer", b"VideoToolbox.framework/VideoToolbox", b"VTCompressionSessionEncodeFrameWithOutputHandler"):
    assert token in binary, token
assert helper['CFBundleIdentifier'].startswith(info['CFBundleIdentifier']+'.')
for key in ('NSCameraUsageDescription','NSMicrophoneUsageDescription','NSLocationWhenInUseUsageDescription','NSLocalNetworkUsageDescription'):
    if not info.get(key): raise SystemExit('Missing usage description '+key)
if tuple(map(int,info['DTSDKName'].removeprefix('iphoneos').split('.'))) < (27,2):
    raise SystemExit('iDream session build requires iPhoneOS SDK 27.2 or newer')
print('Verified app extension namespace, JIT and guest helper resources, SDK and privacy descriptions')
PY
