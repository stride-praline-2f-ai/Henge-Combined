#!/usr/bin/env bash
set -euo pipefail
base=6c70d830263d7501013c809c4f2661c66c26ddab
here=$(cd "$(dirname "$0")" && pwd)
test "$(git rev-parse HEAD)" = "$base"
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream.mbox"
test "$(git rev-parse 'HEAD^{tree}')" = "$(cat "$here/idream-tree")"
git diff --check "$base" HEAD
git diff --exit-code "$base" HEAD -- devices host core ios/Henge/Native
# Only the first-frame notification can differ in the boot view. Compare the
# entire native Metal presentation layer with official iDream.
for rev in "$base" HEAD; do
  git show "$rev:ios/Henge/BootDisplay.swift" | sed -n '/^private struct GPUScreen/,$p' | git hash-object --stdin
done | awk 'NR==1 { h=$0 } NR==2 && $0!=h { exit 1 } END { if (NR!=2) exit 1 }'
test "$(git diff --numstat "$base" HEAD -- ios/Henge/BootDisplay.swift | cut -f1-2)" = $'7\t0'
while read -r path; do
  case "$path" in
    ios/Henge/BootDisplay.swift|ios/Henge/LaunchResume.swift|ios/Henge/SettingsView.swift|ios/Henge/HengeApp.swift|ios/Henge/MacLaunchScreen.swift|ios/Henge/HomeView.swift|ios/Henge/InstantResume.swift|ios/Henge/SessionView.swift|ios/Henge/ManualSessionAction.swift) ;;
    tests/test_launch_screen.swift|tests/test_input_delivery.c|tests/test_machine_storage_safety.swift|tests/test_sill_controls.swift|tests/test_platform.c|tests/test_virtual_mac_memory.swift|tests/test_manual_session.swift|tests/test_vm_lifecycle.c) ;;
    *) echo "Unexpected change to $path" >&2; exit 1 ;;
  esac
done < <(git diff --name-only "$base" HEAD)
