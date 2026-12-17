# Build 250 hardware validation

Use a disposable Mac copied after a full guest shutdown. Keep the original disk, auxiliary files, identity and saves together. Do not run the original and duplicate simultaneously. Keep credentials, pairing material and personal content out of logs. Stop for unexpected disk errors, a thermal warning or low battery. Never disconnect a drive during a write on a real Mac.

## Power and stability

Compare on the same device, OS, guest, display, CPU count and RAM, with the same brightness, Wi-Fi, charging state, Low Power Mode and room temperature. Allow cooling between trials. Start at a similar battery level. Use equal 40-minute intervals where safe and repeat each comparison in reverse order. Record the host app build and guest OS separately.

1. For the working M4 configuration, keep Auto-adapt off and use four vCPUs with the existing 8,248 or 12,288 MiB setting. On the Duo keep its own working settings. Do not import the tablet memory budget.
2. First compare Standard to Battery without a tuning file. Confirm the selected power policy and requested refresh in Session Details. To isolate the optional timer, repeat Battery with only HV_IDLE_TIMER=1 added to the approved overrides, then disable the override and repeat. Use a cold start between policies. Automatic follows Low Power Mode at startup. Keep the Metal archive, balloon and other experiments off.
3. Use separate intervals for idle desktop, browsing, Remote streaming, an awake host with its screen blacked out and a saved, locked device. For Remote, record host and client separately. Mark missing samples unavailable. A locked host after a completed save is a separate workload.
4. Record start and end charge in percentage points, elapsed minutes, CPU milliseconds, interrupt and idle wakeups, frames delivered, available memory, Metal allocation, translated code usage, pressure events and thermal transitions with timestamps. Sum interval counters once. Do not count the session log's cumulative values twice. Record visible stalls and audio dropouts even if the energy numbers improve. Compare repeated trials across the same workload and report variation. The build 227 report of 20 points in 40 minutes lacks matched controls.

## Functional checks

* Start Safari with a local page and then a known network page. Scroll, switch tabs, pause, resume and repeat after Save & Close on the same build. Check icon alpha, desktop shadows and Anki. Change one variable per cold boot on the copy. Compare four versus two vCPUs at identical RAM first, then change RAM with four vCPUs fixed. Avoid the high-memory outlier when headroom is limited.
* Exercise audio route changes, keyboard interruption and scaled clicks. Test the mouse wheel switch, rotate or resize during a gesture and unplug a display with the guest idle. Confirm touch cancellation and pointer mapping on each available layout. Check saved display restoration.
* With all Guest access toggles off, confirm helper and sensor access remains disabled. Enable one service at a time with a trusted guest. Test permission denial and revocation. Use a test folder with no private data and confirm the guest cannot see sibling folders.
* Pair Remote on a trusted LAN, reconnect after interruptions and verify click bounds and sound. During blackout, adjust brightness manually and disconnect. Confirm the manual choice survives. Test extended-idle Focus activation only after a verified save, with the host powered on. Normal unlock requirements still apply. Check save failure and background expiry on disposable storage.
* On disposable external storage only, check a missing drive at launch, reconnect and verify identity before resuming. Test grow-only expansion from a stopped guest with a backup. Check GPT, recovery boot and APFS capacity separately. Do not run filesystem expansion automatically.

Do not enable automatic guest resizing, a different CPU layout, persistent executable caches or a new USB controller based solely on these checks. Each requires its own compatibility and fault tests before integration.
