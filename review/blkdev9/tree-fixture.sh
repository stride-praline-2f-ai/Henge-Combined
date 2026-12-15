#!/usr/bin/env bash
# Run the upstream tree suite at its original property width, with defined padding.
set -euo pipefail
cd "${1:?pass a source checkout}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
python3 - "$tmp/test_dt_fixup.c" <<'PY'
import sys
from pathlib import Path
text = Path('tests/test_dt_fixup.c').read_text()
old = r'    a_prop("compatible", "arm-io,vmapple1\0", 18);'
assert text.count(old)==1
text = text.replace(old, '''    static const char compatible[18] = "arm-io,vmapple1";
    a_prop("compatible", compatible, sizeof compatible);''')
Path(sys.argv[1]).write_text(text)
PY
gcc -std=gnu11 -Wall -Wextra -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=all -no-pie \
  -Icore -Ihost -Idevices "$tmp/test_dt_fixup.c" host/dt_fixup.c devices/platform.c devices/serial.c -o "$tmp/tree"
"$tmp/tree"
