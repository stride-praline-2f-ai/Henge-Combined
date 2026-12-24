#!/usr/bin/env bash
set -euo pipefail
overlay="$(cd "$(dirname "$0")" && pwd)"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
flags=(-std=gnu11 -pthread -O1 -g -Icore -Ihost -Idevices -I"$tmp" -ffunction-sections -fdata-sections)
if [[ $(uname) == Darwin ]]; then
    flags+=(-Wl,-dead_strip)
else
    flags+=(-Wl,--gc-sections -fsanitize=address,undefined -fno-sanitize-recover=all -no-pie)
fi
echo "Testing $1"
if [[ $1 == draft ]]; then flags+=(-DDRAFT); fi
if [[ $1 == sustained ]]; then
    flags+=(-DORIGINAL)
    sed -n '/^typedef struct Frame {/,/^} Queue;/p; /^static int push(/,/^}/p' host/net_slirp.c > "$tmp/original_queue.h"
    sed -n '/^void hv_net_poll(/,/^}/p' host/net_slirp.c > "$tmp/original_poll.h"
fi
awk '{print} /^static int hppi\(.*\) \{/ {print "    scans++;"}' devices/gicv3.c > "$tmp/measured_gic.h"
cc "${flags[@]}" "$overlay/eff_gic.c" -o "$tmp/gic"
"$tmp/gic"
cc "${flags[@]}" "$overlay/eff_rx.c" devices/virtio.c devices/virtio_net.c -o "$tmp/rx"
"$tmp/rx"
