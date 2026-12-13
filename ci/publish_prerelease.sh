#!/usr/bin/env bash
# This workflow only republishes bytes from the two successful jobs. Never
# rebuild or re-sign between integrity checks and release.
set -euo pipefail
tag=henge-combined-ultimate-2026.12.13-webkit
ipa=Henge-Combined-Ultimate.ipa
src=Henge-Combined-Ultimate-source-and-tests.tar.gz
IFS=$'\t' read -r run commit tree expected profile pairing windows < release/ultimate.tsv
[[ $windows =~ ^[0-9]+$ && $pairing =~ ^[0-9]+$ && $profile =~ ^[0-9]+$ && $run =~ ^[0-9]+$ && $commit =~ ^[0-9a-f]{40}$ && $tree =~ ^[0-9a-f]{40}$ && $expected =~ ^[0-9a-f]{64}$ ]]
[[ $(cat ci/engine-tree) == "$tree" ]]
work=$(mktemp -d)
mkdir "$work"/{assets,received}
gh api "repos/$GH_REPO/actions/runs/$run" | jq -e --arg sha "$commit" '
  .head_sha == $sha and .path == ".github/workflows/henge-build.yml" and
  .head_branch == "codex/ultimate" and .status == "completed" and .conclusion == "success"'
gh api "repos/$GH_REPO/actions/runs/$run/jobs" | jq -e '
  (.jobs | length == 2) and ([.jobs[].name]|sort == ["Combined ARM64","SDK and lifecycle checks"]) and
  all(.jobs[]; .conclusion == "success" and all(.steps[]; .conclusion == "success"))'
gh run download "$run" --name Henge-Combined-Ultimate-ipa --dir "$work/assets"
gh run download "$run" --name Henge-Combined-Ultimate-reports --dir "$work/build"
gh run download "$run" --name Henge-Combined-checks --dir "$work/checks"
gh api "repos/$GH_REPO/actions/runs/$profile" | jq -e --arg sha "$commit" '
  .head_sha == $sha and .path == ".github/workflows/henge-profile-tests.yml" and .head_branch == "codex/ultimate-validation" and
  .status == "completed" and .conclusion == "success"'
gh run download "$profile" --name Henge-production-checks --dir "$work/checks"
grep -Fx "$tree" "$work/checks/production.log"
grep -F 'mixed eviction, 128 foreign exits and 512 owned slots: ok' "$work/checks/production.log"
grep -F 'Exact page-end checks with production grouping and chaining' "$work/checks/production.log"
grep -F 'Same engine with superblocks and grouping off' "$work/checks/production.log"
gh api "repos/$GH_REPO/actions/runs/$pairing" | jq -e --arg sha "$commit" '
  .head_sha == $sha and .path == ".github/workflows/henge-pairing-tests.yml" and .head_branch == "codex/ultimate-validation" and
  .status == "completed" and .conclusion == "success"'
gh run download "$pairing" --name Henge-pairing-checks --dir "$work/checks"
grep -Fx a1c8039673101202e96566110d407ff9408cd3a1 "$work/checks/pairing.log"
grep -F 'test result: ok. 5 passed' "$work/checks/pairing.log"
gh api "repos/$GH_REPO/actions/runs/$windows" | jq -e --arg sha "$commit" '
  .head_sha == $sha and .path == ".github/workflows/henge-window-tests.yml" and .head_branch == "codex/ultimate-validation" and
  .status == "completed" and .conclusion == "success"'
gh run download "$windows" --name Henge-window-checks --dir "$work/checks"
grep -Fx "$tree" "$work/checks/windows.log"
grep -Fx 'Window app checks passed' "$work/checks/windows.log"
PYTHONDONTWRITEBYTECODE=1 python3 tests/test_thermal_compare.py | tee "$work/checks/comparison.log"
gh run view "$run" --log > "$work/full-build.log"
test -s "$work/full-build.log"
test "$(find "$work/assets" -type f | wc -l)" -eq 1
rep="$work/build/reports"
grep -Fx "integration_commit=$commit" "$rep/source.txt"
grep -Fx "engine_tree=$tree" "$rep/source.txt"
grep -Fx "husk_commit=a1c8039673101202e96566110d407ff9408cd3a1" "$rep/source.txt"
for log in tests.log fetch-tests.log thermal-tests.log; do test -s "$rep/$log"; done
for log in extended.log loader.log translation.log; do test -s "$work/checks/$log"; done
grep -F 'Metal XR pair:' "$work/checks/extended.log"
grep -F 'Metal planar: exact aliases, two-plane GPU writes, padding, adjacent planes and fresh remap passed' "$work/checks/extended.log"
grep -F 'Metal display: BGRA and half-float shader midtones and opaque output passed' "$work/checks/extended.log"
grep -F 'Metal b3a8: 4096 colour and alpha pixels, producer retirement and CPU overwrite passed' "$work/checks/extended.log"
grep -F 'Display colour: BGRA bytes and display-encoded RGhA midtones passed' "$work/checks/extended.log"
grep -F 'Metal lifecycle: 6 cycles' "$work/checks/extended.log"
grep -F 'drained end to end' "$work/checks/extended.log"
grep -F '0 failures' "$work/checks/extended.log" | tail -5
# Husk embeds StikJIT 1.9.0 unmodified. Include its published source tree as well.
stik=32287268fa5824f9edce4cb359f5833ce0cf7b00
git clone --quiet --no-checkout --depth 1 --branch 1.9.0 https://github.com/StikDebug/StikJIT.git "$work/stik"
test "$(git -C "$work/stik" rev-parse HEAD)" = "$stik"
git -C "$work/stik" archive --format=tar.gz --prefix=StikJIT/ HEAD > "$rep/dependencies/stikjit-source.tar.gz"
for source in "$rep"/*-source.tar.gz "$rep"/dependencies/*.tar.gz; do gzip -t "$source"; done
for source in henge husk integration; do test -s "$rep/$source-source.tar.gz"; done
test -s "$rep/dependencies/network-sources.tar.gz"
test -s "$rep/dependencies/rust-sources.tar.gz"
test "$(head -1 "$rep/package.txt"|awk '{print $1}')" = "$expected"
PYTHONDONTWRITEBYTECODE=1 python3 tests/test_verify_archive.py "$work/assets/$ipa" "$rep/source.txt" "$rep/henge-source.tar.gz"
cp "$rep/source.txt" "$work/assets/SOURCE.txt"
cp -r tools tests ci release .github review README.md ENGINEERING.md DEVELOPMENT_STATUS.md LICENSE "$work/"
tar -C "$work" -czf "$work/assets/$src" build checks full-build.log tools tests ci release .github review README.md ENGINEERING.md DEVELOPMENT_STATUS.md LICENSE
cp release/NOTES.md "$work/notes.md"
cd "$work/assets"
printf '%s  %s\n' "$expected" "$ipa" | sha256sum -c -
unzip -tq "$ipa"
python3 - "$ipa" <<'PY'
import sys,zipfile,plistlib,pathlib
with zipfile.ZipFile(sys.argv[1]) as z:
    names=z.namelist()
    assert len(names)==len(set(names))
    for name in names:
        assert name.startswith('Payload/') and '..' not in pathlib.PurePosixPath(name).parts
    root="Payload/Henge.app/"
    for name in ("Henge","henge-agent.gz","henge-touch-agent.tar.gz","henge-jit.js","PlugIns/HengeJITHelper.appex/HengeJITHelper","Frameworks/StikJIT.framework/StikJIT"):
        assert z.getinfo(root+name).file_size > 0
    p=plistlib.loads(z.read(root+"Info.plist"))
    print(len(names), "entries",p["CFBundleIdentifier"],p["DTSDKName"],p["HengeBuildCommit"])
    assert p['HengeBuildCommit']==next(s.split('=')[1].strip() for s in open("SOURCE.txt") if s.startswith("engine_commit="))[:12]
PY
sha256sum "$ipa" "$src" SOURCE.txt | tee SHA256SUMS.txt
gh release create "$tag" --draft --prerelease --target "$commit" --title 'Henge Combined Ultimate · WebKit · 13 December 2026' --notes-file "$work/notes.md" "$ipa" "$src" SOURCE.txt SHA256SUMS.txt
gh release download "$tag" --dir "$work/received"
(cd "$work/received" && sha256sum -c SHA256SUMS.txt && cmp SHA256SUMS.txt "$work/assets/SHA256SUMS.txt")
gh release edit "$tag" --draft=false --prerelease --latest=false
gh release view "$tag" --json url,isDraft,isPrerelease,assets
