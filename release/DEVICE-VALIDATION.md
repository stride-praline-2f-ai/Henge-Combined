# Build 276 hardware validation

Create a fresh, disposable Mac in its own folder. No data migration is necessary. Keep the original disk, auxiliary files, identity and saves together. Do not run the original and duplicate simultaneously. Keep credentials, pairing material and personal content out of logs. Stop for unexpected disk errors, a thermal warning or low battery. Never disconnect a drive during a write on a real Mac.

## Normal use

Use the Mac normally. Diagnostics run automatically. There is no need to mark incidents, copy timestamps, edit a tuning file or complete a test plan. To share evidence privately, use **Settings → Diagnostic Logs → Share performance and graphics report**. [How to read the results](DIAGNOSTICS.md).

The remaining sections describe optional controlled engineering trials.

## Power and stability

Compare on the same device, OS, guest, display, CPU count and RAM, with the same brightness, Wi-Fi, charging state, Low Power Mode and room temperature. Allow cooling between trials. Start at a similar battery level. Use equal 40-minute intervals where safe and repeat each comparison in reverse order. Record the host app build and guest OS separately.

1. For the working M4 configuration, keep Auto-adapt off and use four vCPUs with the existing 8,248 or 12,288 MiB setting. On the Duo keep its own working settings. Do not import the tablet memory budget.
2. First compare Standard to Battery without a tuning file. Confirm the selected power policy and requested refresh in Session Details. To isolate the optional timer, repeat Battery with only **Sleep timer when CPUs are idle** enabled, then disable that setting and repeat. Use a cold start between policies. Automatic follows Low Power Mode during a session. Keep the Metal archive, balloon and other experiments off.
3. Use separate intervals for idle desktop, browsing, Remote streaming, an awake host with its screen blacked out and a saved, locked device. For Remote, record host and client separately. Mark missing samples unavailable. A locked host after a completed save is a separate workload.
4. Record start and end charge in percentage points, elapsed minutes, CPU milliseconds, interrupt and idle wakeups, frames delivered, available memory, Metal allocation, translated code usage, pressure events and thermal transitions with timestamps. Sum interval counters once. Do not count the session log's cumulative values twice. Record visible stalls and audio dropouts even if the energy numbers improve. Compare repeated trials across the same workload and report variation. The build 227 report of 20 points in 40 minutes lacks matched controls.

## Functional checks

* Start Safari with a local page and then a known network page. Scroll, switch tabs, pause, resume and repeat after Save & Close on the same build. Check icon alpha, desktop shadows and Anki. Change one variable per cold boot on the test Mac. Compare four versus two vCPUs at identical RAM first, then change RAM with four vCPUs fixed. Avoid the high-memory outlier when headroom is limited.
* Exercise audio route changes, keyboard interruption and scaled clicks. Test the mouse wheel switch, rotate or resize during a gesture and unplug a display with the guest idle. Confirm touch cancellation and pointer mapping on each available layout. Check saved display restoration.
* With all Guest access toggles off, confirm helper and sensor access remains disabled. Enable one service at a time with a trusted guest. Test permission denial and revocation. Use a test folder with no private data and confirm the guest cannot see sibling folders.
* Pair Remote on a trusted LAN, reconnect after interruptions and verify click bounds and sound. During blackout, adjust brightness manually and disconnect. Confirm the manual choice survives. Test extended-idle Focus activation only after a verified save, with the host powered on. Normal unlock requirements still apply. Check save failure and background expiry on disposable storage.
* On disposable external storage only, check a missing drive at launch, reconnect and verify identity before resuming. Test grow-only expansion from a stopped guest with a backup. Check GPT, recovery boot and APFS capacity separately. Do not run filesystem expansion automatically.

## Optional trials on the fresh Mac

* Enable **Fit Standard display to window**. Resize rapidly, rotate, connect and unplug an external screen. On supported devices exercise Stage Manager and each available Duo layout. Check that pointer corners follow the last size confirmed by macOS. Compare fixed Desktop Retina and Native. Save and reopen during a pending mode change and check input again.
* With a trusted guest, test the trackpad before starting Henge Helper. Enable Native Touch, check five contacts, lift and cancel, camera coexistence, Pencil pressure and hover where available. Stop the helper, verify fallback and reconnect it. Repeat after resume. Revoke sharing and check clipboard consent independently. Test conflicting writes and lock expiry with disposable files.
* Compare a cold start with plans off, 64 MiB plans, then plans with spill. Record writes, peak memory, save time, restore time and first frame separately. Use identical shutdowns between trials. Repeat after clearing only the test cache. Keep the balloon setting fixed across each save and resume. Under pressure check guest replies, a stalled guest and delayed recovery without driving the device to shutdown.
* On a stopped local test Mac with an independent backup, exercise NVRAM reset and exchange back. Verify refusal with a save. Check a separately imported installer remains unchanged through replacement. Never exercise failure injection on a personal Mac.
* Before drawing conclusions about translation, rerun the supplementary ARM64 tests for segment rollover, same-ASID remaps, write permissions, peer acknowledgements and GPU completion. Host stress tests cannot establish device energy, guest application or display compatibility.

## Additional checks for the current build

* Toggle Low Power Mode during an unplugged Automatic session. Check Details for the local pacing and priority requests, then repeat in Standard and with independent HV_HZ and HV_QOS overrides. Confirm charging, a pause and a gap over 15 seconds reset the device battery interval. Compare four and six vCPUs only across full shutdowns with RAM, JIT, guest and display fixed. Use repeated, sustained samples and record any dropped frames.
* In Laptop, test trackpad travel and corner targets on the inner window. Resize to the compact outer window. Check Full Screen, hardware keyboard, Pencil cancellation, a narrow Stage Manager window and a 4K monitor. Test disconnect and reconnect during a pending guest size change. Desktop Retina must retain its boot shape.
* With a disposable paired Mac, check Remote with the 10% option off, on while charging and on while unplugged. Check automatic save failure with insufficient free storage. A failed save must leave local control available. Observe battery levels during locked standby independently from streaming.
* In a licensed, compatible test guest, verify Intel CPU support is off before enabling it on a stopped Mac. If Apple offers the runtime for the guest, use its supported installation path. Use tools/x86_rosetta_check.c from the engine archive to compare flags, memory ordering and JIT output to a supported Mac. Exercise exceptions, 4 KiB and 16 KiB page boundaries and save/restore. Verify a mismatched CPU mode cannot consume a save. A host-side APF test does not establish application compatibility.
* Use a sample standalone app with lower-case references to mixed-case resources. Test external removal, concurrent reads, failed opens, a resized GL window and renderer background transitions. Test guest OpenGL separately. No kernel metadata is changed for these checks.

## Legacy text log comparisons for maintainers

Copy `tools/thermal/trial.template.json` once per trial. Put the path to one measurement interval from henge.log in each copy. Fill in the matching conditions, including observed RAM, vCPUs and brightness. Use separate files for the same workload under each policy. Keep the original logs private. They can contain hardware identifiers.

```sh
python3 tools/thermal/compare_runs.py standard.json automatic.json --output comparison.json
```

The tool exits with code 2 if metadata differs or is missing. In each `log_summary.session_activity`, CPU percentage is relative to one core and can exceed 100. Frame updates measure guest output changes. The wakeup rates use only samples with available counters. Gaps above 15 seconds and process resets are excluded. Each unplugged interval reports the latest cumulative drop in whole battery points. Charging, pausing and a long gap start new intervals. Keep trials separate and compare only similarly long, uninterrupted measurements. These readings cannot isolate app power or establish FPS in the guest.


## Translation regression checks

Compare the same local browsing workload, app launch and tab switching after a fresh boot on separate backed-up Mac copies. Keep device, guest version, power mode, battery state, brightness, CPU count and RAM constant. Record first launch and warmed trials separately. Check rendering, scroll response, guest faults and sustained memory use. Compare plan cache off and warm as separate conditions. An old cache may be rejected on first use. Retain the original logs for each build. Never move a running snapshot between builds.
