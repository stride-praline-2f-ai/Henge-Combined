#!/usr/bin/env bash
set -euo pipefail
IFS=$'\t' read -r run commit tree expected tag < release/idream.tsv
[[ $tag =~ ^idream-0\.0\.3-session-[0-9]+$ && $run =~ ^[0-9]+$ && $commit =~ ^[0-9a-f]{40}$ && $tree =~ ^[0-9a-f]{40}$ && $expected =~ ^[0-9a-f]{64}$ ]]
test "$(cat ci/idream-tree)" = "$tree"
ipa=Henge-Combined-Ultimate.ipa
src=Henge-Combined-Ultimate-source-and-tests.tar.gz
work=$(mktemp -d)
mkdir "$work"/{assets,received}
gh api "repos/$GH_REPO/actions/runs/$run" | jq -e --arg sha "$commit" '
  .head_sha == $sha and .path == ".github/workflows/idream-session.yml" and
  .head_branch == "codex/idream-session" and .status == "completed" and .conclusion == "success"'
gh api "repos/$GH_REPO/actions/runs/$run/jobs" | jq -e '
  ([.jobs[].name]|sort == ["package","session-tests"]) and all(.jobs[]; .conclusion == "success" and
  all(.steps[]; .conclusion == "success"))'
gh run download "$run" --name iDream-session-ipa --dir "$work/assets"
gh run download "$run" --name iDream-session-reports --dir "$work/build"
# A failed attempt can also have its own test archive. A retry must be
# judged by the successful job's own receipt, while all logs are retained.
checks_id=$(gh api "repos/$GH_REPO/actions/runs/$run/artifacts" --jq '[.artifacts[] | select(.name=="iDream-session-tests" and (.expired|not))] | max_by(.id).id')
[[ $checks_id =~ ^[0-9]+$ ]]
gh api "repos/$GH_REPO/actions/artifacts/$checks_id/zip" > "$work/tests.zip"
unzip -q "$work/tests.zip" -d "$work/checks"
test "$(find "$work/assets" -type f | wc -l)" -eq 1
rep="$work/build/reports"
for receipt in "$rep/source.txt" "$work/checks/source.txt"; do
    grep -Fx "integration_commit=$commit" "$receipt"
    grep -Fx "engine_tree=$tree" "$receipt"
    grep -Fx idream_base=6c70d830263d7501013c809c4f2661c66c26ddab "$receipt"
done
grep -Fx husk_commit=a1c8039673101202e96566110d407ff9408cd3a1 "$rep/source.txt"
# These extra host tests are separate from the iOS build. Check the exact
# engine before including their complete log with the release source.
if [[ "$tag" == idream-0.0.3-session-231 ]]; then
    native=50043138169
    native_sha=364c9f29fdfd2ee35be27d99155d518cda9fa69d
    native_job=154270207116
else
    IFS=$'\t' read -r verified_tag engine native native_sha native_job audit audit_sha < release/verification.tsv
    [[ "$tag" == "$verified_tag" && "$engine" =~ ^[0-9a-f]{40}$ && "$native" =~ ^[0-9]+$ && "$audit" =~ ^[0-9]+$ ]]
    for receipt in "$rep/source.txt" "$work/checks/source.txt"; do
        grep -Fx "engine_commit=$engine" "$receipt"
    done
    gh api "repos/$GH_REPO/actions/runs/$audit" | jq -e --arg sha "$audit_sha" '
      .head_sha==$sha and .head_branch=="codex/blk-package-checks" and
      .path==".github/workflows/idream-audit.yml" and .conclusion=="success"'
    gh api "repos/$GH_REPO/actions/runs/$audit/jobs" | jq -e '
      .jobs | length==1 and all(.[]; .name=="audit" and .conclusion=="success" and all(.steps[]; .conclusion=="success"))'
    gh api "repos/$GH_REPO/actions/runs/$audit/logs" > "$work/audit.zip"
    unzip -tq "$work/audit.zip"
    unzip -p "$work/audit.zip" '*.txt' > "$work/checks/audit.log"
    for pin in "$expected  artifact-ipa/$ipa" "engine_commit=$engine" "integration_commit=$commit" "engine_tree=$tree"; do
        grep -F "$pin" "$work/checks/audit.log"
    done
    grep -Fx 'Pressure acknowledgement, cap, stall and recovery passed' "$work/checks/battery-profile.log"
    grep -Fx 'Promotion reopen, transient failure and root isolation passed' "$work/checks/installer.log"
    grep -Fx 'VM lifecycle: 12 power cycles, 3 failed boots and a suspend/resume, 0 failures' "$work/checks/session.log"
    grep -Fx 'Verified app extension namespace, JIT and guest helper resources, SDK and privacy descriptions' "$rep/package.txt"
fi
{
    gh api "repos/$GH_REPO/actions/runs/$native" | jq -e --arg sha "$native_sha" '
      .head_sha==$sha and .path==".github/workflows/231-native.yml" and .conclusion=="success"'
    job=$(gh api "repos/$GH_REPO/actions/runs/$native/jobs" | jq -er '
      .jobs | select(length==1) | .[0] | select(.name=="arm64" and .conclusion=="success"
        and all(.steps[]; .conclusion=="success")) | .id')
    extra="$work/checks/additional-native.log"
    [[ "$job" == "$native_job" ]]
    # Fetch the archive as binary. The CLI rejects terminal control sequences
    # in raw text responses, including colour from the standard Actions runner.
    # A runner acquisition failure has no log. Pin the successful attempt
    # and its exact job ID rather than combining attempts.
    attempt=$(gh api "repos/$GH_REPO/actions/jobs/$job" --jq '.run_attempt')
    [[ "$attempt" =~ ^[1-9][0-9]*$ ]]
    gh api "repos/$GH_REPO/actions/runs/$native/attempts/$attempt/logs" > "$work/native.zip"
    python3 - "$work/native.zip" "$extra" <<'PYEXTRA'
from pathlib import Path
import re, sys, zipfile
with zipfile.ZipFile(sys.argv[1]) as archive:
    if archive.testzip() is not None:
        raise ValueError("damaged native job log")
    [job] = [n for n in archive.namelist() if "/" not in n and n.endswith(".txt")]
    Path(sys.argv[2]).write_bytes(re.sub(rb"\x1b\[[0-9;]*m", b"", archive.read(job)))
PYEXTRA
    grep -F "$tree" "$extra"
    grep -F 'JIT advice: all checks passed' "$extra"
    grep -F 'JIT metadata: 454 checks, 0 failures' "$extra"
    test "$(grep -c 'JIT reinitialize: 79 checks, 0 failures' "$extra")" = 2
    grep -F 'Metal lifecycle: 6 cycles, 384 GPU completions drained' "$extra"
}
if [[ "$tag" != idream-0.0.3-session-231 ]]; then
    grep -F "$engine" "$extra"
    grep -F '600 forced timer interleavings passed' "$extra"
    for mode in 0 1; do
        test "$(grep -c "WFI timer mode $mode, waits " "$extra")" = 2
        test "$(grep -c "WFI to work mode $mode, waits " "$extra")" = 2
    done
    test "$(grep -c 'JIT ownership: live VM, 16 claimants and blocked reuse passed' "$extra")" = 2
    grep -F 'GPU command retry: ring wrap, first/second producer and dependent consumer, no loss or duplicate' "$extra"
    grep -F 'PVG linear texture layouts: passed' "$extra"
    grep -F 'PVG compute dispatch: selection, recovery, cache and rebind passed' "$extra"
    grep -F 'Linear replay: two mappings, BGRA, alpha, pitch and partial final row passed' "$extra"
    grep -F "Metal archive: disabled, cold, warm, disabled passed." "$extra"
    for taps in 5 7 11 15 19 23 27; do
        for axis in X Y; do
            grep -F "taps=$taps axis=$axis mismatches=0/23040" "$extra"
        done
    done
    grep -F 'RX ordering, counter rollover, backpressure and empty poll passed' "$extra"
    grep -F 'GPT growth: five unchanged rejections, dual CRCs and recovery copy passed' "$extra"
    grep -F "128 MiB manifest with 1024 identities: cancel, reopen and one-byte overflow passed" "$extra"
    grep -F 'Bundle discovery and case rename passed' "$extra"
    grep -F 'test_dt_fixup: all pass' "$extra"
    grep -E 'tl glue: [[:digit:]]+ copied, output [[:digit:]]+ bytes, 0 failures' "$extra"
    grep -F 'tl glue exit: 0 failures' "$extra"
fi
if (( ${tag##*-} >= 271 )); then
    [[ "$commit" == "$native_sha" ]]
    grep -Fx 'Power profiles: 768 combinations, heat recovery, sampling gaps and manual policies passed' "$work/checks/battery-profile.log"
    grep -Fx 'Device report: bounded rotation, ordering, automatic incident, recovery, partial and private fields passed' "$work/checks/device-report.log"
    grep -Fx 'All 39 graphics fields match in Metal, Swift and offline analysis' "$work/checks/device-report.log"
    test "$(grep -Fc 'Instruction fetch: all 262144 positions twice, second bank and alignment abort passed' "$extra")" = 2
    test "$(grep -Fc 'RAM descriptor: alias fallback and full reset poison checks passed' "$extra")" = 2
    grep -F 'Live parking: 200 disable races passed' "$extra"
    grep -F 'Wait policy: expiry, elapsed spin, 10 ms ceiling, live modes and overrides passed' "$extra"
    test "$(grep -Fc 'Live timer: six policy changes, WFI progress, pause and resume exercised' "$extra")" = 2
    read -r comparison < release/comparison.txt
    [[ "$comparison" =~ ^[0-9]+$ ]]
    endpoint="repos/$GH_REPO/actions/runs/$comparison"
    gh api "$endpoint" | jq -e --arg sha "$commit" '
      .head_sha==$sha and .path==".github/workflows/energy-comparison.yml" and
      .head_branch=="codex/performance-268" and .conclusion=="success"'
    gh api "$endpoint/jobs" | jq -e '
      .jobs | length==1 and all(.[]; .name=="arm64" and .conclusion=="success" and all(.steps[]; .conclusion=="success"))'
    read -r artifact digest < <(gh api "$endpoint/artifacts" | jq -er '
        [.artifacts[]|select(.name=="cpu-comparison" and (.expired|not))]|max_by(.id)|[.id,.digest]|@tsv')
    [[ "$artifact" =~ ^[0-9]+$ && "$digest" =~ ^sha256:[0-9a-f]{64}$ ]]
    gh api "repos/$GH_REPO/actions/artifacts/$artifact/zip" > "$work/cpu.zip"
    echo "${digest#sha256:}  $work/cpu.zip" | sha256sum -c -
    unzip -q "$work/cpu.zip" -d "$work/checks/cpu"
    python3 tools/performance/validate.py "$work/checks/cpu" "$engine" "$tree" | tee "$work/checks/medians.csv"
    if (( ${tag##*-} >= 274 )); then
        test "$(grep -Fc 'Translation plan admission under concurrent eviction passed' "$extra")" = 2
        test "$(grep -Fc 'Private disabled plans: no arena, table or spill' "$extra")" = 2
    fi
    if (( ${tag##*-} >= 273 )); then
        grep -F "TLB data tags: every offset, 64 widths, 4096 spans, aliases and wrap passed" "$extra"
        test "$(grep -Fc '13 programs x 6 modes + mmio, 0 failures' "$extra")" = 14
        for layout in 0 1; do
            for mode in 0 1; do
                for groups in 0 1 2; do
                    grep -F "Checking translation layout=$layout metadata=$mode groups=$groups" "$extra"
                done
            done
        done
        # Keep all three reference runs from 272 reproducible and require a new,
        # paired no-reset comparison with that release on the production tree.
        fetch_evidence() {
            local run_id=$1 head=$2 branch=$3 workflow=$4 name=$5 dest=$6 endpoint id digest
            [[ "$run_id" =~ ^[0-9]+$ && "$head" =~ ^[a-f0-9]{40}$ ]]
            endpoint="repos/$GH_REPO/actions/runs/$run_id"
            gh api "$endpoint" | jq -e --arg sha "$head" --arg branch "codex/$branch" --arg path ".github/workflows/$workflow.yml" '
              .head_sha==$sha and .path==$path and .head_branch==$branch and .conclusion=="success"'
            gh api "$endpoint/jobs" | jq -e '
              .jobs | length==1 and all(.[]; .name=="arm64" and .conclusion=="success" and all(.steps[]; .conclusion=="success"))'
            read -r id digest < <(gh api "$endpoint/artifacts" | jq -er --arg name "$name" '
              [.artifacts[]|select(.name==$name and (.expired|not))]|max_by(.id)|[.id,.digest]|@tsv')
            [[ "$id" =~ ^[0-9]+$ && "$digest" =~ ^sha256:[0-9a-f]{64}$ ]]
            gh api "repos/$GH_REPO/actions/artifacts/$id/zip" > "$work/$dest.zip"
            echo "${digest#sha256:}  $work/$dest.zip" | sha256sum -c -
            unzip -q "$work/$dest.zip" -d "$work/checks/$dest"
        }
        read -r warm < release/warm.txt
        read -r repeat stress stress_sha isolated isolated_sha < release/extra-checks.tsv
        [[ "$warm" != "$repeat" ]]
        for sample in warm repeat; do
            fetch_evidence "${!sample}" "$commit" performance-268 warm-regression warm-comparison "$sample"
            python3 tools/performance/warm.py "$work/checks/$sample" "$engine" "$tree" | tee "$work/checks/$sample.txt"
        done
        fetch_evidence "$stress" "$stress_sha" memory-stress memory-stress native-memory-stress stress
        for layout in 0 1; do
            for grouping in 0 1 2; do
                grep -F '61 programs x 6 modes + mmio, 0 failures' "$work/checks/stress/stress-$layout-$grouping.log"
            done
        done
        fetch_evidence "$isolated" "$isolated_sha" isolated isolated isolated-comparison isolated
        grep -Fx "engine $engine $tree" "$work/checks/isolated/revisions.txt"
        grep -Fx "previous 9c72be365e6f1b52b70e2694209d11e78c5f0dce 3ad9564c3c5edd502acd98f48824dda1c63b370b" "$work/checks/isolated/revisions.txt"
        python3 tools/performance/isolated.py "$work/checks/isolated/samples.jsonl" | tee "$work/checks/isolated.txt"
        if (( ${tag##*-} >= 276 )); then
            read -r reuse_run reuse_sha < release/plan-memory.tsv
            fetch_evidence "$reuse_run" "$reuse_sha" plan-memory plan-memory plan-memory reuse
            gh api "repos/$GH_REPO/compare/$commit...$reuse_sha" | jq -e '
              .status=="ahead" and [.files[].filename]==[".github/workflows/plan-memory.yml"]'
            for layout in 0 1; do
                for grouping in 0 1 2; do
                    report="$work/checks/reuse/stress-$layout-$grouping.log"
                    grep -F '61 programs x 6 modes + mmio, 0 failures' "$report"
                    for mode in 0 1 2 3 4 5; do
                        awk -v mode="$mode" '$1=="mode" && $2==mode && $3=="pass" && $4==1 && $5=="replays" && $6>=61 { ok=1 } END { exit !ok }' "$report"
                    done
                done
            done
            read -r plans < release/plan.txt
            fetch_evidence "$plans" "$commit" plan-audit plan-audit private-plans plans
            grep -F 'Mismatch batch=0 n=2 increment=1 expected=8 got=16' "$work/checks/plans/old-rewrite.log"
            grep -F 'Cache initial entries=0 bytes=0 plans=0 spill=0' "$work/checks/plans/new-off.log"
            for case_name in engine-{0,1}-{0,1} upgraded warm spill corrupt recovered; do
                grep -F '"cycles":256,"batches":3' "$work/checks/plans/$case_name.log"
            done
            for case_name in warm spill recovered; do
                grep -E '^Replayed [1-9]' "$work/checks/plans/$case_name.log"
            done
        fi
    fi
    if [[ "$tag" == idream-0.0.3-session-272 ]]; then
        python3 tools/performance/validate.py review/performance/272/repeat "$engine" "$tree" | tee "$work/checks/repeat.csv"
        python3 tools/performance/long.py review/performance/272/long "$work/checks/cpu/revisions.txt" | tee "$work/checks/long.csv"
        python3 - "$work/checks" <<'PYMEASURE'
import csv, sys
from pathlib import Path
directory = Path(sys.argv[1])
for filename in ("medians", "repeat", "long"):
    with open(directory / (filename+".csv")) as f:
        rows = list(csv.reader(f))[1:]
    assert len(rows) == (6 if filename == "long" else 7)
    for row in rows:
        # The longer, warmed trial is the release check for the three memory paths.
        # Keep every short trial, including the small RAM reversal on the second host.
        if filename == "long" or row[0].startswith("bench_"):
            assert all(float(x) < 0 for x in row[-2:]), (filename, row)
PYMEASURE
    fi
fi
if (( ${tag##*-} >= 266 )); then
    grep -Fx 'Intel CPU: feature gating, 16 branch tables and four TSO/APF barrier modes passed' "$work/checks/session.log"
    grep -Fx 'Standalone GL: 192 packed readbacks, split bindings and failure restores passed' "$work/checks/session.log"
    grep -Fx 'Balanced configuration: tablet and phone RAM matrix passed' "$work/checks/session.log"
    grep -Fx 'Virtual Mac and guest memory: 311 checks passed' "$work/checks/session.log"
    grep -Fx 'Live policy, idle overrides, unplugged intervals and laptop layout passed' "$work/checks/battery-profile.log"
    grep -Fx 'Remote battery reserve: threshold, opt-in and charging checks passed' "$work/checks/remote.log"
    grep -E '^apf: 40 seeds x 3 programs x .* 0 failures, [1-9][0-9]* blocks translated$' "$work/checks/session.log"
    grep -F 'App resource lookup: relative paths, case, link rejection and rename passed' "$extra"
fi
if (( ${tag##*-} >= 263 )); then
    grep -Fx 'Host budget: phone and tablet pressure, delayed release passed' "$work/checks/battery-profile.log"
    grep -Fx 'Installer owner: exclusive receipt, size mismatch and retirement passed' "$work/checks/installer.log"
    grep -Fx 'Auxiliary recovery: save, link, collision and exchange checks ran' "$work/checks/session.log"
    grep -Fx '1849 checks, 0 failures' "$work/checks/session.log"
    grep -Fx 'Henge Touch Agent.app/Contents/MacOS/henge-touch-agent' "$rep/package.txt"
    grep -F 'Display modes: coalescing, stale ack, reconfigure and restore passed' "$extra"
    grep -F 'Cursor pool: pending completion, remap, retirement, reuse and trim passed' "$extra"
    grep -F 'WebDAV: linked root, lock enforcement, renewal, release and session reset passed' "$extra"
    grep -F 'Clipboard consent: denied, allowed and reset passed' "$extra"
    grep -F 'native touch session: persistence, delayed helper, suspend, fallback and automatic retry passed' "$extra"
    grep -F 'USB touchscreen: descriptors, transfers, lifts, validation, overflow, reset, hot-plug and watchdog passed' "$extra"
    grep -F 'native touch: idle polling, immediate wake, transitions, validation, generations, fallback, timeout and HTTP passed' "$extra"
    grep -F 'trans_cache: 0 failures' "$extra"
    test "$(grep -Fc 'Remap: 2048 same-ASID remaps, permissions and acknowledgements, 4096 AMX encodings passed' "$extra")" = 2
    test "$(grep -Ec 'with a 64 KB ring of 2 segments: [1-9][0-9]* evictions .* [1-9][0-9]* exits unchained\), 0 full flushes' "$extra")" = 2
fi
grep -Fx 'GPU task deletion: 5 neighbouring IDs and reuse passed' "$work/checks/webkit.log"
grep -Fx 'IPSW validation: 22 checks, 0 failures' "$work/checks/installer.log"
grep -Fx 'Restore image cache/ownership: 36 checks, 0 failures' "$work/checks/installer.log"
grep -F 'drained end to end' "$work/checks/replay.log"
test "$(grep -c 'exit test ok' "$work/checks/loop.log")" = 6
grep -Fx 'effective hoist = 0' "$work/checks/loop.log"
grep -Fx 'effective hoist = 1' "$work/checks/loop.log"
grep -Fx 'Power mode: 17 startup states and 5 process counter checks passed' "$work/checks/battery-profile.log"
grep -Fx 'Sill controls: 268 checks passed' "$work/checks/session.log"
grep -F 'Test geometry 704x352' "$work/checks/tiles.log"
grep -F 'Test geometry 352x352' "$work/checks/tiles.log"
grep -F 'Manual session: 12 pause, resume, save, verification, failure and generation checks passed' "$work/checks/manual.log"
grep -F 'Auto resume: one launch and 16 JIT, eligibility, setup and timeout combinations passed' "$work/checks/manual.log"
grep -Fx 'Warm resume: 16 activation states and malformed identity passed' "$work/checks/manual.log"
grep -Fx 'Remote standby: 8 timeout policies, 16 save guards and click bounds passed' "$work/checks/remote.log"
grep -Fx 'Remote sound: PCM conversion, ring limit and session isolation passed' "$work/checks/remote.log"
grep -Fx 'Remote protocol: identity, tamper, replay, bounds and letterbox tests passed' "$work/checks/remote.log"
grep -Fx 'Remote loopback: authenticated frame and input round trip passed' "$work/checks/remote.log"
grep -Fx 'Remote HEVC: truncation, packet round trip and red pixel decode passed' "$work/checks/hevc.log"
grep -F 'Launch artwork: 8 SwiftUI renders, centered logo, anchored fill and stage order passed' "$work/checks/launch.log"
cmp "$work/checks/launch-1280x832.png" review/launch-1280x832.png
grep -Fx 'PVG surface pages: 33 checks, 0 failures' "$work/checks/webkit.log"
grep -Fx 'WebKit: colour, opacity, CPU edit, producer retirement and mapping reuse passed' "$work/checks/webkit.log"
grep -Fx 'Desktop Retina: panel, viewport, density, settings, cold boot and saved geometry passed' "$work/checks/session.log"
grep -F 'VM lifecycle: 12 power cycles, 3 failed boots and a suspend/resume, 0 failures' "$work/checks/session.log"
# The Metal suites now run in session-tests against the same reconstructed tree.
grep -Fx 'WebKit compositor: paired XR sampling after remap passed' "$work/checks/webkit.log"
grep -Fx 'WebKit 550: 352x352, five attachments, 123904 colour and alpha pixels, padding and remap passed' "$work/checks/webkit.log"
grep -F 'WebKit XR 352x352 format 550 record 56 plane 0' "$work/checks/webkit.log" | grep -F 'paired IOSurface'
grep -F 'PASS mapper: deferred ACK' "$work/checks/fallback.log"
grep -F 'PASS IOSurface: shared opacity' "$work/checks/fallback.log"
grep -Fx 'PASS 352x352 paired XR layout, invalid views, bidirectional pitch and padding' "$work/checks/handoff.log"
grep -Fx 'XR handoff: shared=1, guest alpha=128, consumer alpha=128' "$work/checks/handoff.log"
grep -Fx 'WebKit handoff: remap before completion retained colour and opacity' "$work/checks/handoff.log"
grep -Fx 'WebKit handoff: unclaimed backing released after completion' "$work/checks/handoff.log"
grep -Fx 'Hosted WebKit: HTML, CSS, JavaScript, SVG and scroll passed' "$work/checks/refresh.log"
grep -Fx 'PASS live WebKit: 35 draws and 35 compute reads, all RGBA samples matched' "$work/checks/refresh.log"
grep -Fx 'Draw same address, new mapping: 0 wrong RGBA pixels, 0 transparent of 123904' "$work/checks/refresh.log"
grep -Fx 'Draw binding without resource entry: 0 wrong RGBA pixels, 0 transparent of 123904' "$work/checks/refresh.log"
test "$(grep -c '^Draw repeat: 0 wrong RGBA pixels, 0 transparent of 123904' "$work/checks/refresh.log")" = 30
grep -Fx 'WebKit sync: 12 render, copy, partial rectangle and opacity checks passed' "$work/checks/web-sync.log"
grep -Fx 'WebKit overlap: 16 two-writer handoffs, reused mapping ID, latest opacity and cleanup passed' "$work/checks/web-sync.log"
test "$(grep -c '^Sync comparison: .*matching=123904/123904 correctHost=123904' "$work/checks/web-sync.log")" = 12
test "$(head -1 "$rep/package.txt"|awk '{print $1}')" = "$expected"
attempts=$(gh api "repos/$GH_REPO/actions/runs/$run" --jq '.run_attempt')
for attempt in $(seq 1 "$attempts"); do
    # An unassigned hosted job has no individual job log. Use the complete
    # archive for each attempt and verify both successful jobs below.
    archive="$work/attempt-$attempt.zip"
    gh api "repos/$GH_REPO/actions/runs/$run/attempts/$attempt/logs" > "$archive"
    python3 - "$archive" >> "$work/full-build.log" <<'PYLOG'
import sys, zipfile
with zipfile.ZipFile(sys.argv[1]) as z:
    if z.testzip() is not None:
        raise ValueError('corrupt Actions logs')
    for name in z.namelist():
        if '/' not in name and name.endswith('.txt'):
            print(z.read(name).decode('utf-8', errors='replace'))
PYLOG
done
grep -F '19 cache checks and 8 download decisions passed' "$work/full-build.log"
grep -F "$expected  " "$work/full-build.log"
grep -F 'Remote loopback: authenticated frame and input round trip passed' "$work/full-build.log"
grep -F 'WebKit 550: 352x352, five attachments, 123904 colour and alpha pixels, padding and remap passed' "$work/full-build.log"
grep -F 'PASS IOSurface: shared opacity' "$work/full-build.log"
grep -F 'XR handoff: shared=1, guest alpha=128, consumer alpha=128' "$work/full-build.log"
grep -F 'WebKit handoff: unclaimed backing released after completion' "$work/full-build.log"
grep -F 'WebKit sync: 12 render, copy, partial rectangle and opacity checks passed' "$work/full-build.log"
stik=32287268fa5824f9edce4cb359f5833ce0cf7b00
git clone --quiet --no-checkout --depth 1 --branch 1.9.0 https://github.com/StikDebug/StikJIT.git "$work/stik"
test "$(git -C "$work/stik" rev-parse HEAD)" = "$stik"
git -C "$work/stik" archive --format=tar.gz --prefix=StikJIT/ HEAD > "$rep/dependencies/stikjit-source.tar.gz"
for source in "$rep"/*-source.tar.gz "$rep"/dependencies/*.tar.gz; do gzip -t "$source"; done
for source in henge husk integration; do test -s "$rep/$source-source.tar.gz"; done
test -s "$rep/dependencies/network-sources.tar.gz"
test -s "$rep/dependencies/rust-sources.tar.gz"
test -s "$rep/dependencies/swift-package-sources.tar.gz"
test -s "$rep/dependencies/Package.resolved"
PYTHONDONTWRITEBYTECODE=1 python3 tests/test_verify_archive.py "$work/assets/$ipa" "$rep/source.txt" "$rep/henge-source.tar.gz"
python3 - "$work/assets/$ipa" "${tag##*-}" <<'PYIPA'
import plistlib, sys, zipfile
with zipfile.ZipFile(sys.argv[1]) as z:
    for sub in ('', 'PlugIns/HengeJITHelper.appex/'):
        info = plistlib.loads(z.read('Payload/Henge.app/' + sub + 'Info.plist'))
        print(info['CFBundleIdentifier'], info['CFBundleVersion'], info['DTSDKName'])
        if str(info['CFBundleVersion']) != sys.argv[2]:
            raise ValueError('release and bundle version mismatch')
    exe = z.read('Payload/Henge.app/Henge')
    if not all(label in exe for label in (b'early handoffs', b'split stores', b'paired copies', b'WebKit refresh:')):
        raise ValueError('WebKit diagnostics missing in executable')
PYIPA
cp "$rep/source.txt" "$work/assets/SOURCE.txt"
PYTHONDONTWRITEBYTECODE=1 python3 tests/test_thermal_compare.py | tee "$work/checks/thermal-parser.log"
if (( ${tag##*-} >= 266 )); then
    mkdir "$work/recheck"
    tar -C "$work/recheck" -xzf "$rep/henge-source.tar.gz" Henge/devices
    for check in desktop_display_page mapper_lifetime web_layout; do
        CC=clang python3 "tests/test_$check.py" "$work/recheck/Henge" | tee "$work/checks/$check.log"
    done
fi
if (( ${tag##*-} >= 271 )); then
    tar -C "$work/recheck" -xzf "$rep/henge-source.tar.gz" Henge/ios/Henge/DeviceReport.swift
    ref=review/compatibility/corsix-amx
    cc -std=c11 -Wall -Wextra -Werror -O1 -fsanitize=address,undefined -fno-sanitize-recover=all -no-pie -I"$ref" tests/test_amx_transfer.c "$ref/ldst.c" -o "$work/test-amx"
    "$work/test-amx" | tee "$work/checks/amx-transfer.log"
    PYTHONDONTWRITEBYTECODE=1 python3 tests/test_device_report.py "$work/recheck/Henge" | tee "$work/checks/report-analysis.log"
fi
cp -r ci tests tools release review .github README.md DEVELOPMENT_STATUS.md LICENSE "$work/"
tar -C "$work" -czf "$work/assets/$src" build checks full-build.log ci tests tools release review .github README.md DEVELOPMENT_STATUS.md LICENSE
cp release/IDREAM.md "$work/notes.md"
printf '\nIPA SHA-256 is `%s`.\n' "$expected" >> "$work/notes.md"
cd "$work/assets"
printf '%s  %s\n' "$expected" "$ipa" | sha256sum -c -
unzip -tq "$ipa"
sha256sum "$ipa" "$src" SOURCE.txt | tee SHA256SUMS.txt
gh release create "$tag" --draft --prerelease --target "$commit" --title "Build ${tag##*-} · iDream 0.0.3 · Community prerelease" --notes-file "$work/notes.md" "$ipa" "$src" SOURCE.txt SHA256SUMS.txt
gh release download "$tag" --dir "$work/received"
(cd "$work/received" && sha256sum -c SHA256SUMS.txt && cmp SHA256SUMS.txt "$work/assets/SHA256SUMS.txt")
gh release edit "$tag" --draft=false --prerelease --latest=false
gh release view "$tag" --json url,isDraft,isPrerelease,assets
# Check the public URL independently of the authenticated release download.
curl --fail --location --silent --show-error --retry 6 --retry-all-errors \
    "https://github.com/$GH_REPO/releases/download/$tag/$ipa" -o "$work/public.ipa"
cmp "$work/public.ipa" "$work/assets/$ipa"
sha256sum "$work/public.ipa"
wc -c "$work/public.ipa"
echo 'Public IPA matches the tested Actions artifact byte for byte.'
