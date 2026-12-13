#!/bin/bash
# Run from a reconstructed Henge checkout. USB uses a single isolated RAM
# range and PCI stubs. CI on macOS also runs the real machine and PCI code.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export UBSAN_OPTIONS=halt_on_error=1
run_case() {
    local name=$1
    shift
    "${CC:-gcc}" -std=gnu11 -g -O1 -no-pie -Wall -fno-omit-frame-pointer \
        -fsanitize=address,undefined -Icore -Idevices -Ihost -pthread \
        "tests/test_$name.c" "$@" -o "$work/$name"
    "$work/$name"
}
run_case pvg_surface devices/pvg_surface.c
run_case pvg_hash devices/pvg_hash.c
run_case pvg_work
run_case pvg_linear_layout
run_case gl_personality
run_case dt_fixup host/dt_fixup.c devices/platform.c devices/serial.c
run_case usb_touchscreen devices/xhci.c "$here/usb_host.c"

# Extract by signature so the test cannot pass against a second implementation.
sed -n -e '/^static void free_ram_metadata(/,/^}/p' -e '/^int hv_machine_add_ram(/,/^}/p' \
    core/machine.c > "$work/ram_registration.inc"
"${CC:-gcc}" -std=gnu11 -g -O1 -no-pie -Wall -fno-omit-frame-pointer \
    -fsanitize=address,undefined -Icore -Idevices -Ihost -I"$work" -pthread \
    "$here/ram_failure.c" -o "$work/ram_failure"
"$work/ram_failure"
