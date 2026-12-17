# What to bring into Henge Combined after build 230

[Update · six changes in build 231](../../release/BUILD-231.md) · [Original ranked work and checks](remaining.md)

17 December 2026 · [BlkDev9/Henge](blkdev9.md) · [iDream source](idream.md) · [iDream releases](releases.md) · [Current build](../../README.md)

**Keep Combined 230 as the integration base. Start with the idle timer and safer installer handling.** These changes address a reported problem and a reproduced data loss case without changing CPU translation, saved state or the renderer. Keep the current app identity, JIT helper, manual pause, Save and Close, automatic reopen, Focus launch, encrypted Remote and Desktop Retina without MetalFX. The review patches were isolated from build 230.

## Why these sources need separate treatment

| Source compared with the reconstructed 230 engine | Same file content at the same path | Simulated merge | Best contribution |
|---|---:|---|---|
| BlkDev9 main 9b585f8 | 890 of 1,132 | No shared Git ancestor. [151 conflicts](blk-conflicts.txt) when allowing unrelated histories | Idle scheduling, CPU work, native tests, touch helper reliability |
| iDream main 6082c3e | 1,067 of 1,126, including all 19 core files | Installer.swift and JITBootstrap.swift conflict | Installer validation, standalone app loading and graphics |
| iDream nightly IPA 225 c7d150a | [Full inventory](pins.tsv) | Clean merge, unsafe storage migration in a temporary fixture | Larger restore manifests and Files import |
| iDream v0.0.4 bb78655 | 20 of 26 core files match BlkDev9 | HengeBridge.h, Installer.swift and SettingsView.swift conflict | Camera and touch on separate USB ports |

The latest release tag and main have diverged by six tag-only and fourteen main-only commits. The v0.0.4 release has no attached IPA. All four earlier IPAs name later commits than their tags. In particular, going back to the v0.0.3 tag would drop changes already present in the official build 212 that Combined uses. The comparisons above used Git merge-tree without changing the checkout. Conflict counts describe textual overlaps only.

## Order of integration

1. **Power.** Trial [idle.patch](idle.patch) in Battery mode first. This adapts [Martin Hartl's timer](https://github.com/BlkDev9/Henge/commit/3c98155) to 230. Let the timer thread sleep when all virtual CPUs are waiting. Retain the active interrupt path and test with the switch off and on. Automatic in 230 reads Low Power Mode at session start. The engine also has a separate thermal response while running. Automatic does not apply any patch here or select a known working Safari configuration.
2. **Installer.** Bring in the larger manifest limits and staged Files import. Keep existing Macs in place. Validate the replacement's contents and intended build, finish the move and reopen it before removing an older managed installer for the same purpose. If a copy fails or storage disconnects, keep the original. Never include disks, snapshots, auxiliary files, user-selected originals or backups in cleanup. [Migration test and boundaries](idream.md#installer-and-user-data).
3. **Input.** Combine the five-port controller layout from v0.0.4 with BlkDev9's helper lifecycle. [touch004.patch](touch004.patch) covers the missing archive packaging on the tag. Test helper installation, camera plus touch, keyboard, USB reconnection, external display coordinates, Remote and pointer fallback together. Keep permission-dependent features opt-in.
4. **Standalone Mac apps.** Isolate library discovery, case handling, layer creation and resource compatibility from the VM. Exercise cancellation, removable drives and mode switching. Keep the existing launch address layout until the large-app reservation passes VM startup and memory tests.
5. **CPU and cache.** Evaluate BlkDev9's complete engine and host interfaces in a separate branch. Apply the [per-Mac selection](per-machine.patch) and [spill range](spill.patch) fixes there. Begin with a small cache and disk spill off. Require identical instruction results, fault behaviour and memory, invalidation stress, compatible saves or explicit rejection, and stable guest boots. Preserve process-switch flushes. Measure peak memory during dumps and saves. Avoid importing the overlapping v0.0.4 engine twice.

Defer GPU pooling, speculative loop changes and guest video acceleration pending the tests in the [fork review](blkdev9.md). Guest Apple Account login remains unresolved. The reviewed changes do not establish a fix.

## Test evidence

[ARM64 comparison on Xcode 27.1](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50035171260) ran each revision's Makefile TESTS programs independently. The run is red. [Individual results](native.tsv) include all eight failures. The suites differ, so these counts cannot rank speed or establish app stability.

| Revision | Passed | Failures |
|---|---:|---|
| Combined 230 | 13/13 | None |
| BlkDev9 main | 21/21 | None |
| iDream main | 12/13 | Stale platform test expectation |
| iDream v0.0.4 | 6/13 | Three build failures, three process faults and the platform expectation |

[Isolated tests on ARM64 with Xcode 27.3](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50036316707) passed. The patched Combined lifecycle test exercised both timer modes, four pause and continue cycles with a synthetic guest waiting for interrupts, then a transition to continuous work. Core and session power checks passed. The fork cache tests verified path selection across machines and removal of an override. AddressSanitizer and UndefinedBehaviorSanitizer covered the cache and instrumented spill ranges. These jobs tested source and fixtures. They did not package another IPA.

**Device acceptance.** The reported 20 percentage points in 40 minutes is a reference observation. Compare alternating timer-off and timer-on runs on the same iPad at fixed brightness, charge range, network and room temperature. Hold the guest, vCPU count, memory and display constant. Repeat idle desktop and active browsing separately for 40 minutes each. Record charge change, thermal transitions, input latency, frame updates, missed wakes and save times. Test cold boot, saved reopen, Focus and Remote. Check Safari through scrolling and tab switches and verify Anki. Keep four vCPUs and the user's working 8,248 or 12,288 MiB setting with Auto-adapt off. Those reports were on 227. Make a separate phone measurement. Promote a change only after repeatable improvement without regressions.

## Audit and reproduction

The [23 revisions](pins.tsv) cover a reconstructed Combined engine, both repositories, the backup and archived branch, PR heads, release tags and embedded IPA commits. The [history index](history.tsv) enumerates 1,399 distinct reachable commits. The [path matrix](paths.tsv) compares Git object IDs across 1,251 paths. The [issue and PR index](issues.tsv) and [491 visible workflow records](runs.tsv) capture what GitHub returned. The inventory is automated. Manual review focused on the changed subsystems, tests and release differences. The workflow index cannot recover deleted runs or expired logs.

Run from this directory with clean pinned engine checkouts and the iDream release tags available. Linux tests require Swift 6, GCC with sanitizers, Python 3.11 or later and PyYAML.

```sh
./portable.sh "$BLK" "$DREAM" "$COMBINED_ENGINE"
python3 import_check.py "$DREAM"
```

[Inventory generation](inventory.py) also needs the API responses and original publisher assets. [Comparison workflow](../../.github/workflows/compare-230.yml) and [isolated workflow](../../.github/workflows/idle-timer.yml) record the ARM64 commands. Keep publisher binaries outside this source tree.
