#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cd "${1:?pass a BlkDev9/Henge checkout}"
test "$(git rev-parse HEAD)" = 596731792b88c268c86205c5221893001afc9320
git diff --exit-code HEAD -- core
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
gcc -pthread -std=gnu11 -Wall -Wextra -Werror -O2 -Icore "$here/cache.c" core/trans_cache.c -o "$tmp/probe"
for mb in 24 64 256; do
    "$tmp/probe" "$mb" "$tmp/fixture"
done
