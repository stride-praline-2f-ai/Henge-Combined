#!/bin/bash
set -euo pipefail
project=$(cd "$(dirname "$0")/.." && pwd)
test "$(git rev-parse HEAD)" = 9bd376f843979e1857901ccf70a80773cd618078
git config user.name 'Henge Combined CI'
git config user.email 'henge-combined@users.noreply.github.com'
git am --committer-date-is-author-date "$project"/patches/{upstream-candidate,experimental-profiles,thermal-display}.mbox \
  "$project/review/device-tree-bounds.mbox" \
  "$project"/patches/{render-efficiency,checked-fetch,cpu-thermal,thermal-session-fix,ultimate,dec13,webkit}.mbox
test "$(git rev-parse HEAD^{tree})" = "$(cat "$project/ci/engine-tree")"
