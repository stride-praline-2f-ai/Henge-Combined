#!/usr/bin/env bash
# Linux, Swift 6, GCC, Python 3.11+ with PyYAML. Only trusted pinned worktrees.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
old="$here/../blkdev9"
b=$(cd "$1" && pwd)
d=$(cd "$2" && pwd)
c=$(cd "$3" && pwd)
blk=9b585f8f8f318eb38f30d5a60b1392f30bb032f9
dream=6082c3ece9bdee8794cd7b1d20ec98cf5a4afe85
tag=bb78655095d657d90e84eb22ff37cde5d052b182
combined=75f050accbf679dd63c907d261310d5e8292ee11
test "$(git -C "$b" rev-parse HEAD)" = "$blk"
test "$(git -C "$d" rev-parse HEAD)" = "$dream"
test "$(git -C "$c" rev-parse HEAD)" = "$combined"
git -C "$d" diff --exit-code HEAD -- ios/Henge
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
cp "$old"/{LinuxLines.swift,command.c,command-retry.patch} .
sed 's/"228"/"230"/' "$old/timer.c" > timer.c
cp "$here/touch004.patch" idream-native-touch.patch
for script in command.py timer.py package.py check-portable.sh; do
    sed -e "s/888eb2a537f1bdf1b8217f94afbff9141bf94a46/$blk/g" \
        -e "s/59375e8268ca154a52654a07173c31686e600284/$combined/g" \
        -e "s/af0f5f733e982fe6c76b3906c217e0d0282b053f/$tag/g" \
        -e 's/assert any(name in script\["script"\]/assert any((name in script["script"] or (sha==fork and "build_engine.sh" in script["script"]))/' \
        "$old/$script" > "$script"
done
grep -F 'make build/henge-agent.gz build/henge-touch-agent.tar.gz' "$b/ios/scripts/build_engine.sh"
python3 package.py "$b" "$d"
python3 command.py "$c" "$b"
python3 timer.py "$c" "$b"
python3 "$here/migration.py" "$d"
bash ./check-portable.sh "$b"
flags=(-std=gnu11 -Wall -Wextra -Werror -O1 -g -pthread -fsanitize=address,undefined -fno-sanitize-recover=all -no-pie)
gcc "${flags[@]}" -I"$b/host" "$b/tests/test_aux_nvram.c" "$b/host/diskgrow.c" -o nvram
./nvram
git -C "$b" archive "$blk" core ios/Henge/EngineTuning.swift tests/test_trans_cache.c | tar xf -
git apply "$here/spill.patch" "$here/per-machine.patch"
python3 "$here/cache_choice.py" "$b" .
gcc "${flags[@]}" -Icore tests/test_trans_cache.c core/trans_cache.c -o cache
./cache
gcc "${flags[@]}" -Icore "$here/spill_ranges.c" -o ranges
./ranges
gcc -pthread -std=gnu11 -Wall -Wextra -Werror -O2 -Icore "$old/cache.c" core/trans_cache.c -o probe
for mb in 24 64 256; do ./probe "$mb" fixture; done
