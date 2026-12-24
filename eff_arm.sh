#!/usr/bin/env bash
set -euo pipefail
ulimit -s 65520
mkdir -p ../output
bash ../overlay/eff_check.sh "$1"
make -j3 -f Makefile -f ../overlay/eff.mk build/eff_jit build/test_devices
build/test_devices > "$RUNNER_TEMP/devices-$1.log" || { tail -60 "$RUNNER_TEMP/devices-$1.log"; exit 1; }
tail -3 "$RUNNER_TEMP/devices-$1.log"
export HV_GROUPS=0 HV_DIRECT_POLICY=hybrid HV_DIRECT_MB=512
for check in 0 1; do
  for layout in 0 1; do
    export HV_TLBT=$layout HV_RECHECK=$check
    HV_DIRECT=0 build/eff_jit
    HV_DIRECT=1 HV_DIRECT_ORDER=tlb build/eff_jit
    HV_DIRECT=1 HV_DIRECT_ORDER=direct build/eff_jit
  done
done
