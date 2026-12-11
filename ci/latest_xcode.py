"""Select a newer installed Xcode with an iPhoneOS SDK when available."""
import plistlib
import re
import subprocess
from pathlib import Path


def version(value):
    return tuple(int(part) for part in value.split("."))


active = subprocess.check_output(["xcodebuild", "-version"], text=True)
match = re.search(r"^Xcode (\d+(?:\.\d+)*)", active, re.MULTILINE)
current = version(match[1]) if match else ()
candidates = []
for app in Path("/Applications").glob("Xcode*.app"):
    developer = app / "Contents/Developer"
    sdk_dir = developer / "Platforms/iPhoneOS.platform/Developer/SDKs"
    if not (sdk_dir / "iPhoneOS.sdk").is_dir():
        continue
    with (app / "Contents/Info.plist").open("rb") as info:
        release = version(plistlib.load(info)["CFBundleShortVersionString"])
    if release >= (27, 2) and release > current:
        candidates.append((release, str(developer)))
if candidates:
    print(max(candidates)[1])
