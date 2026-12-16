#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cd "${1:?pass a BlkDev9/Henge checkout}"
test "$(git rev-parse HEAD)" = 888eb2a537f1bdf1b8217f94afbff9141bf94a46
git diff --exit-code HEAD -- core
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
gcc -pthread -std=gnu11 -Wall -Wextra -Werror -O2 -Icore "$here/cache.c" core/trans_cache.c -o "$tmp/probe"
for mb in 24 64 256; do
    "$tmp/probe" "$mb" "$tmp/fixture"
done
