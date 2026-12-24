#!/usr/bin/env bash
set -euo pipefail
ulimit -s 65520
mkdir -p ../output
bash ../overlay/eff_check.sh "$1"
if [[ "$1" == efficiency ]]; then export EFF_FLAGS=-DEFFICIENCY_BUILD; fi
make -j3 -f Makefile -f ../overlay/eff.mk build/eff_jit build/test_devices
build/test_devices > "$RUNNER_TEMP/devices-$1.log" || { tail -60 "$RUNNER_TEMP/devices-$1.log"; exit 1; }
tail -3 "$RUNNER_TEMP/devices-$1.log"
export HV_GROUPS=0 HV_DIRECT_POLICY=hybrid HV_DIRECT_MB=512
export HV_SUPERBLOCKS=1
for compact in 0 1; do
 export HV_COMPACT_JIT_METADATA=$compact
 for check in 0 1; do
  for layout in 0 1; do
    export HV_TLBT=$layout HV_RECHECK=$check
    HV_DIRECT=0 build/eff_jit
    HV_DIRECT=1 HV_DIRECT_ORDER=tlb build/eff_jit
    HV_DIRECT=1 HV_DIRECT_ORDER=direct build/eff_jit
    HV_DIRECT=1 HV_DIRECT_MB=1024 HV_DIRECT_ORDER=tlb build/eff_jit
    HV_DIRECT=1 HV_DIRECT_MB=1024 HV_DIRECT_ORDER=direct build/eff_jit
  done
done
done
if [[ "$1" == efficiency ]]; then
  HV_DIRECT=1 HV_DIRECT_ORDER=tlb HV_HEAT_TRACE=1 build/eff_jit > /dev/null 2>"$RUNNER_TEMP/jit-trace"
  grep -m1 'Sustained JIT .*recordBytes=64 slotBytes=4' "$RUNNER_TEMP/jit-trace"
fi
