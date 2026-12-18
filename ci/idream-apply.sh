#!/usr/bin/env bash
set -euo pipefail
base=6c70d830263d7501013c809c4f2661c66c26ddab
here=$(cd "$(dirname "$0")" && pwd)
test "$(git rev-parse HEAD)" = "$base"
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream.mbox"
test "$(git rev-parse 'HEAD^{tree}')" = "0334a72f46e43b2ada804a69b23314153b38ab13"
git diff --check "$base" HEAD
# Verify the entire 229 baseline, then exactly the five reviewed files on top.
test "$(git rev-parse 'HEAD~1^{tree}')" = "3a0f2a1de2b4f79d1d16da3833b550aebf2ddcf7"
git diff --no-color --abbrev=7 HEAD~1 HEAD | cmp - "$here/../review/idream89/combined.patch"
git diff --exit-code "$base" HEAD~1 -- devices host core ios/Henge/Native ':!devices/pvg_metal.m' ':!devices/pvg_lite.c' ':!devices/pvg_lite.h' ':!devices/pvg_surface.h' ':!host/audio_mac.c'
# Verify that the guest shader commands are identical after introducing the
# optional second output. The guest CPU, snapshot and native input APIs are pinned above.
python3 - "$base" <<'PYTEST'
from pathlib import Path
from subprocess import check_output
import sys
def old(path):
    return check_output(["git","show",sys.argv[1]+":"+path],text=True)
def slice_from(s,start,end):
    start=s.index(start,s.index('- (void)presentLoop {'))
    return s[start:s.index(end,start)]
path="devices/pvg_metal.m"
before=old(path)
after=Path(path).read_text()
commands=slice_from(before,"MTLRenderPassDescriptor *pass","if (cp.on) cp_capture_post")
copied=slice_from(after,"MTLRenderPassDescriptor *pass","if (cp.on) cp_capture_post").rstrip().removesuffix("}")
assert commands.split()==copied.replace("= targetTexture;", "= drawable.texture;").split()
marker = "static NSString *const screen_shaders"
assert before.split(marker)[1].split(commands)[0].rstrip()==after.split(marker)[1].split("// The second attachment")[0].rstrip()
def post(shader):
    return shader.split("if (cp.on) cp_capture_post")[-1].split("        r->planar =")[0]
assert post(before)==post(after)
# Quiescing can also print the aggregate counters, including a pause
# before the next periodic report. Keep the entire rest of the path pinned.
before_tail=before.split("int hv_pvg_metal_snapshot(")[1]
after_tail=after.split("int hv_pvg_metal_snapshot(")[1]
anchor="            __block unsigned copied = 0;"
assert before_tail.count(anchor)==1
assert after_tail==before_tail.replace(anchor, "            [r reportXR];\n"+anchor)
assert old("host/audio_mac.c").split("static int start(",1)[1]==Path("host/audio_mac.c").read_text().split("static int start(",1)[1]
print("Verified original presentation shaders, drawing commands and VM core")
PYTEST
# Only the first-frame notification can differ in the boot view. Compare the
# entire native Metal presentation layer with official iDream.
for rev in "$base" HEAD; do
  git show "$rev:ios/Henge/BootDisplay.swift" | sed -n '/^private struct GPUScreen/,$p' | git hash-object --stdin
done | awk 'NR==1 { h=$0 } NR==2 && $0!=h { exit 1 } END { if (NR!=2) exit 1 }'
test "$(git diff --numstat "$base" HEAD -- ios/Henge/BootDisplay.swift | cut -f1-2)" = $'7\t0'
while read -r path; do
  case "$path" in
    ios/Henge/JIT/JITBootstrap.swift|ios/Henge/Native/henge-ios-jit.c|ios/Henge/Native/henge-ios-jit.h) ;;
    ios/Henge/EngineTuning.swift|ios/Henge/ProcessActivity.swift|ios/Henge/SillTouchEngine.swift|tests/test_power_mode.swift) ;;
    ios/Henge/VirtualMac.swift|ios/Henge/Hardware.swift|ios/Henge/Installer.swift|ios/Henge/MacSettingsView.swift|ios/Henge/Machines.swift|ios/Henge/PortableMachineManifest.swift) ;;
    ios/Henge/Remote/*|ios/Henge/HengeBridge.h|ios/Henge/Info.plist|ios/project.yml|devices/pvg_metal.m|host/audio_mac.c) ;;
    devices/pvg_lite.c|devices/pvg_lite.h|devices/pvg_surface.h|tests/test_web_tile.m|tests/web_tile.mk|tests/test_pvg_surface.c) ;;
    tests/test_remote_wire.swift|tests/test_remote_sound.c|tests/test_remote_media.m) ;;
    ios/Henge/BootDisplay.swift|ios/Henge/LaunchResume.swift|ios/Henge/SettingsView.swift|ios/Henge/HengeApp.swift|ios/Henge/MacLaunchScreen.swift|ios/Henge/HomeView.swift|ios/Henge/InstantResume.swift|ios/Henge/SessionView.swift|ios/Henge/ManualSessionAction.swift) ;;
    tests/test_launch_screen.swift|tests/test_input_delivery.c|tests/test_machine_storage_safety.swift|tests/test_sill_controls.swift|tests/test_platform.c|tests/test_virtual_mac_memory.swift|tests/test_manual_session.swift|tests/test_vm_lifecycle.c) ;;
    *) echo "Unexpected change to $path" >&2; exit 1 ;;
  esac
done < <(git diff --name-only "$base" HEAD)
# Keep the historical comparison jobs reproducible.
if [[ ${1:-} == 230 ]]; then exit 0; fi
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream-231.mbox"
test "$(git rev-parse 'HEAD^{tree}')" = "47f9bd593aafd3044509e25ec98b97764851c8ff"
git diff --check HEAD~1 HEAD
git diff --exit-code HEAD~1 HEAD -- core host/snapshot.c ios/Henge/Native ios/Henge/Remote ios/Henge/BootDisplay.swift
git diff --no-color HEAD~1 HEAD -- devices/pvg_metal.m | sed -n '/^--- /,$p' | sed 's/^\(@@ .* @@\).*/\1/' | cmp - "$here/../review/combined230/delete-task.patch"
if grep -E 'vblank\(|HV_PVG_VBLANK' devices/pvg_lite.c; then exit 1; fi
test "$(git rev-parse HEAD)" = c815accf5e6d5352d5fbe52872d4e2583f15b5bb
if [[ ${1:-} == 231 ]]; then exit 0; fi
if [[ ${1:-} == 250 ]]; then
  git -c user.name="Henge Combined CI" -c user.email="henge-combined@users.noreply.github.com" am --committer-date-is-author-date "$here/idream-250.mbox"
  test "$(git rev-parse HEAD)" = a7bfa4e06365d5f46b98c0e453675729025aec9f
  test "$(git rev-parse HEAD^{tree})" = edfb8c80822d0369e86f6da3e6dc9a8c3fe6250f
  exit 0
fi
baseline=$(git rev-parse HEAD)
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream-next.mbox"
git log --reverse --format='%T' "$baseline"..HEAD | cmp - "$here/idream-stages"
git diff --name-only "$baseline" HEAD | cmp - "$here/idream-files"
git diff --check "$baseline" HEAD
test "$(git rev-parse HEAD^{tree})" = c48674299719cbed1b9b170c60af779197008644
test "$(git rev-list --count HEAD)" = "$((231 + $(wc -l < "$here/idream-stages")))"
test "$(git rev-parse HEAD)" = d2dfc868efd0fe2f95511ab596f3bd794014beac
if [[ ${1:-} == 263 ]]; then exit 0; fi
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream-264.mbox"
git diff --check HEAD~1 HEAD
test "$(git rev-parse HEAD^{tree})" = ced76769c6a8dbfd94bed8d76b7bb7b27fe071fe
test "$(git rev-list --count HEAD)" = 264
test "$(git rev-parse HEAD)" = 690c0bc26164195c3c63f42d142b63e413fb2dc9
if [[ ${1:-} == 264 ]]; then exit 0; fi
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream-265.mbox"
git diff --check HEAD~1 HEAD
test "$(git rev-parse HEAD^{tree})" = 9fcab2361eb075a3a83529bb85d142aac2644dc6
test "$(git rev-list --count HEAD)" = 265
test "$(git rev-parse HEAD)" = 04e7bb02b5fe49d891669dc4538a146376ceed4f
if [[ ${1:-} == 265 ]]; then exit 0; fi
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream-266.mbox"
git diff --check HEAD~1 HEAD
test "$(git rev-parse HEAD^{tree})" = bfeba637e892e18f65b65a28be1f8e552fedd466
test "$(git rev-list --count HEAD)" = 266
test "$(git rev-parse HEAD)" = 2d7cfc1e09ec2668324a06738a472fd801454868
if [[ ${1:-} == 266 ]]; then exit 0; fi
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream-267.mbox"
git diff --check HEAD~1 HEAD
test "$(git rev-parse HEAD^{tree})" = 74e105902cc9cb604ad1f9ad470546a69bf63097
test "$(git rev-list --count HEAD)" = 267
test "$(git rev-parse HEAD)" = bc4f388b215c1c11f5bef8bf6d1308958d1164c0
if [[ ${1:-} == 267 ]]; then exit 0; fi
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream-268.mbox"
git diff --check HEAD~1 HEAD
test "$(git rev-parse HEAD^{tree})" = a9c5bab7eb52f1ce11efb89c2422e53c29554ffb
test "$(git rev-list --count HEAD)" = 268
test "$(git rev-parse HEAD)" = 9877c66d4a9aa8a61452afc590108fe45d7f0275
if [[ ${1:-} == 268 ]]; then exit 0; fi
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream-269.mbox"
git diff --check HEAD~1 HEAD
test "$(git rev-parse HEAD^{tree})" = a5b9231261d3fc32682f7df46bd102cbad3a0f5a
test "$(git rev-list --count HEAD)" = 269
test "$(git rev-parse HEAD)" = f2a5d689a659d7f5c6240e6eb672d26a1b19fed1
if [[ ${1:-} == 269 ]]; then exit 0; fi
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream-270.mbox"
git diff --check HEAD~1 HEAD
test "$(git rev-parse HEAD^{tree})" = ed9e7f80b73a2d671f2ceae997295ff0aa8e1750
test "$(git rev-list --count HEAD)" = 270
test "$(git rev-parse HEAD)" = 55c30405f37591633aa8f9394dff11c0dac121ec
if [[ ${1:-} == 270 ]]; then exit 0; fi
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream-271.mbox"
git diff --check HEAD~1 HEAD
test "$(git rev-parse HEAD^{tree})" = 8ffec46054cf67144ba1db4967c9757309ce1faf
test "$(git rev-list --count HEAD)" = 271
test "$(git rev-parse HEAD)" = 8e0e7c4f6577c026ad779f3b2673a1b2d3aa5936
if [[ ${1:-} == 271 ]]; then exit 0; fi
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream-272.mbox"
git diff --check HEAD~1 HEAD
test "$(git rev-parse HEAD^{tree})" = 3ad9564c3c5edd502acd98f48824dda1c63b370b
test "$(git rev-list --count HEAD)" = 272
test "$(git rev-parse HEAD)" = 9c72be365e6f1b52b70e2694209d11e78c5f0dce
if [[ ${1:-} == 272 ]]; then exit 0; fi
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream-273.mbox"
git diff --check HEAD~1 HEAD
test "$(git rev-parse HEAD^{tree})" = 0e6c289b06a8b9c5e6a33c1844194bb3100f9cd2
test "$(git rev-list --count HEAD)" = 273
test "$(git rev-parse HEAD)" = fe6a275749b2d922ec8f4549574a5f594d6541ce
if [[ ${1:-} == 273 ]]; then exit 0; fi
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream-274.mbox"
git diff --check HEAD~1 HEAD
test "$(git rev-parse HEAD^{tree})" = 7d20d6a9c0b135859dc7c4764e74c83c2dda8804
test "$(git rev-list --count HEAD)" = 274
test "$(git rev-parse HEAD)" = 92eae20b1973b12ab884d8d3c48e7211deace261
if [[ ${1:-} == 274 ]]; then exit 0; fi
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream-275.mbox"
git diff --check HEAD~1 HEAD
test "$(git rev-parse HEAD^{tree})" = f7ffbf4b60abe75d56c9a9ce13239f456574b2bf
test "$(git rev-list --count HEAD)" = 275
test "$(git rev-parse HEAD)" = 98a8efa9c4d5310472eebed5d4710efa4a7aad4d
if [[ ${1:-} == 275 ]]; then exit 0; fi
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream-276.mbox"
git diff --check HEAD~1 HEAD
test "$(git rev-parse HEAD^{tree})" = "0c4a3d21b7002098e50dfe8fb32d2b2b6d0d3d0f"
test "$(git rev-list --count HEAD)" = 276
test "$(git rev-parse HEAD)" = eb296c7168bafcca69efa4a1ca8da222d837339d
if [[ ${1:-} == 276 ]]; then exit 0; fi
git -c user.name='Henge Combined CI' -c user.email='henge-combined@users.noreply.github.com' am --committer-date-is-author-date "$here/idream-277.mbox"
git diff --check HEAD~1 HEAD
test "$(git rev-parse HEAD^{tree})" = "$(cat "$here/idream-tree")"
test "$(git rev-list --count HEAD)" = 277
