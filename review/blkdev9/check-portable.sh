#!/usr/bin/env bash
# GNU/Linux, GCC with ASan/UBSan, Swift 6 and Python 3. Run in a clean pinned fork.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cd "${1:?pass a BlkDev9/Henge checkout}"
test "$(git rev-parse HEAD)" = 888eb2a537f1bdf1b8217f94afbff9141bf94a46
git diff --exit-code HEAD -- core tests devices host ios/Henge tools
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export TMPDIR="$tmp"
ccflags=(-std=gnu11 -Wall -Wextra -g -O1 -pthread -fsanitize=address,undefined -fno-sanitize-recover=all -no-pie)
gcc "${ccflags[@]}" -Icore tests/test_trans_cache.c core/trans_cache.c -o "$tmp/cache"
"$tmp/cache"
gcc "${ccflags[@]}" -Idevices tests/test_pvg_surface.c devices/pvg_surface.c -o "$tmp/surface"
"$tmp/surface"
python3 tests/test_native_touch_packaging.py
gcc -std=gnu11 -Wall -Wextra -Werror -DHV_TOUCH_READY_SECONDS=0.3 -c host/native_touch.c -o "$tmp/touch.o"
swiftc -static-stdlib -parse-as-library -import-objc-header host/native_touch.h \
  tests/test_native_touch_session.swift tests/native_touch_session_stub.swift \
  ios/Henge/NativeTouchSession.swift "$tmp/touch.o" -o "$tmp/session"
"$tmp/session"
# Linux exposes URLRequest and HTTPURLResponse in FoundationNetworking.
for path in tests/test_guest_connection.swift tools/native-touch/GuestConnection.swift; do
  { echo 'import FoundationNetworking'; cat "$path"; } > "$tmp/$(basename "$path")"
done
swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors -parse-as-library \
  "$here/LinuxLines.swift" "$tmp/test_guest_connection.swift" "$tmp/GuestConnection.swift" -o "$tmp/guest"
python3 tests/test_guest_connection.py "$tmp/guest"
