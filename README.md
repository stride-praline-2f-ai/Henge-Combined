# iDream M4 Build 11

This experimental build adds build11.patch after the full [Build 10](https://github.com/stride-praline-2f-ai/Henge-Combined/tree/ade48f07e6d7839b4d020fe60f1a32745f6b75c3) patch series. It preserves the existing touch helper, USB transport, FastMem controls, CPU and graphics choices. The cache design draws on [BlkDev9/Henge](https://github.com/BlkDev9/Henge/tree/bca97ba98a0c6d328785defbf101597ece10d563). The record format and segmentation are specific to iDream.

Back up the Mac and shut it down completely before changing versions. A saved state identifies its exact app build, memory size and CPU count. Use its original build to resume and shut down. Test on a copy first. Sign the IPA and enable JIT as with Build 10.

## M4 translation cache

Enabled by default on the 16 GB M4 iPad Pro. Settings → Performance & Engine Tuning → M4 translation cache. Shut down the guest, change the setting and restart iDream. Disabling it restores the saved manual settings. It overrides RAM for every Mac on this host, including installation. The 16 GB FastMem preset remains independent.

* 8 GiB guest RAM, compact JIT metadata, and 1792 MiB live code on eligible launches. Low app quotas and LiveContainer use the normal launch default.
* The live cache rotates through 14 segments using the CPU barrier. Cross-segment exits use indirect slots. A full flush remains available on errors or explicit changes.
* Unplaced translations have per-machine, bounded storage. They start at up to 1 GiB, grow to at most 1.5 GiB with headroom, and shrink on pressure. The process memory allowance differs from total free physical RAM. Leave room for graphics and the OS.
* A background worker journals up to 2 GiB plus a 16 MiB index per Mac under Library/Caches when storage permits. Records carry a per-Mac authentication tag. A miss can request promotion without waiting for disk. iPadOS can remove the files. A cold boot, address changes, settings changes, cross-page exits, large blocks or unsupported instructions can all reduce reuse. The guest disk and saved state have no dependency on this cache.
* Thermal and frame diagnostics report cache size, replay hits, promotions, discarded queue entries, corrupt records, segment turns, resets and barrier durations. Repeated samples are estimates. Barrier duration excludes recompilation and display latency. Disable tracing for scored runs.

Compare the same guest, CPU count, resolution and workload, using separate cold launches. Check memory pressure, first and repeated application launches, scrolling, touch after idle, save and resume, and return from background. The synthetic tests do not establish hardware performance.

## Build 10 notes

# iDream M4 Build 10

This candidate keeps [Build 9](https://github.com/stride-praline-2f-ai/Henge-Combined/tree/4ee196e35674f96f67276878c2ed66e3937e1d3f) and applies `build10.patch` last. Use the original signing and JIT procedure. Fully shut down and back up your virtual Mac before changing builds. Use a copy for testing. Do not carry a suspended session across versions.

* On 16 GB iPad Pro M4 models use Settings → Performance & Engine Tuning → 16 GB M4 FastMem preset. This opt-in preset uses Hybrid, TLB first, automatic window sizing, 256 KiB batches and counters off. Turn it off to restore the previous settings. Fully shut the virtual Mac down and start again after changes. Explicit henge-env.txt overrides still win.
* Graphics and DMA fixes follow [BlkDev9/Henge](https://github.com/BlkDev9/Henge/tree/a2e307953a8a4428d5648c5f5063f64c2f834fef), Elvis-Luo's GPU work and the Stride 207 port at c8dc58f. The display and USB configuration stay on Build 9.
* From the power menu choose Pause Mac or Save & Close. Manual saves verify the snapshot header and machine identity before close. The Home Screen shortcut Save & Close Mac uses the same path. Manual saves are available with automatic Instant Resume off.
* Physical keyboard remapping is off by default. Turn on Control-Tab, Control-Q or Control-Space individually in Settings. Thermal and frame diagnostics include process CPU time and wakeups when available.
* Keyboard and quick actions adapted from BlkDev9/Henge. Session controls and counters also draw on earlier Stride ports and Martin Hartl's work. See the upstream projects for authorship and GPL license terms.
* Unchanged defaults include FastMem, 60 Hz display, CPU limits and thermal scheduling. No new signing entitlements. Test on hardware before using a primary disk.

## Build 9 base notes

> [Touch Display V2 setup, tests and rollback](TOUCH-V2.md) · [V1 notes](TOUCH-DISPLAY.md)

# iDream Efficiency M4

**Touch Display V2 Build 9** starts with controls hidden. Tap halfway down the right edge to reveal them. [Automatic touch, helper setup and Apple Account checks](TOUCH-V2.md#build-9--automatic-touch-and-session-recovery).

This branch builds pristine JacobSalih/iDream at ce54699322b49cb532c6ab3801e3179d02cc35b4 with direct.patch, selective.patch, touch.patch, hybrid.patch, sustained.patch, efficiency.patch, touch-display.patch, touch-v2.patch, touch-reliability.patch, touch-restore.patch, touch-priority.patch, helper-recovery.patch, touch-idle.patch and session-start.patch applied in that order. The previous Direct Touch IPA remains on experiment/idream-direct-touch. This branch adds no app entitlements. Sign the IPA as usual and use the normal iDream JIT setup. Back up existing disks and shut down macOS completely before changing builds or strategies. The app identifier stays the same.

## Changes from Sustained M4

The parent is [32db060](https://github.com/stride-praline-2f-ai/Henge-Combined/commit/32db060a7ff49e9f099c9c1a365caa46b0aaab15). CI verifies the original five patch hashes against the Sustained M4 artifact. Use that build to roll back after a clean guest shutdown.

* Adapted from [oliverames, Henge #176](https://github.com/Leviidev/Henge/pull/176) at 2e3b79c. CPU 0 drains up to 32 already waiting RX frames per batch. Single frames need no timer. When fewer than 32 slots are free, the consumer releases each one immediately. The first unaccepted frame stays queued. Set HV_RX_BATCH=1 in Documents/henge-env.txt and restart the VM for per-frame delivery. This is independent of the FastMem batch control. The PCI layer already filters repeated level assertions, so the test counts requests to assert INTx. Socket buffers, compiler flags, Metal retry, TX, DNS and discovery stay as on Sustained.
* Adapted from [Leviidev, Henge #250](https://github.com/Leviidev/Henge/pull/250) at ba06f2a. Private interrupt changes can refresh a single CPU. Shared interrupts retain global refreshes, including an immediate refresh when routing changes. Block records occupy 64 bytes with full generation counters. The narrow page-end recheck uses a single conditional branch. A 16-byte access already has an exact tag test. The late FastMem probe, permission checks, retry targets and CPU ownership rules are preserved.
* Both versions run the same device and memory boundary cases. Test-only code counts priority scans and emitted words. The release adds no default logging. Thermal and frame diagnostics now include a CPU 0 JIT sample when the publication lock is free. Results measure synthetic work. Compare the same web workload, network, settings, charge state and initial thermal state on the device before drawing conclusions. Check for missed input, network stalls, frame pacing and thermal transitions over 20 minutes. Use separate cold starts for each build.

## JIT and interrupt checks for the fork

The exact draft at ba06f2a still refreshed every CPU after private DIR, redistributor and priority-mask writes. The adaptation narrows these writes to the affected CPU. It retains global updates for shared deactivation, rerouting and SGI sends. It performs no wake suppression. The eight-CPU split-mode test includes mask changes, redistributor writes, private timer assertion, acknowledgement, split EOI and deactivation. Per 1,000 synthetic cycles, the local priority scan counts were 97,000 on Sustained, 61,000 on the first port and 12,000 on this version. Scan counts are specific to that workload.

The 64-byte record saves 16 bytes per published block at equal occupancy. The separate Compact JIT metadata preference selects 4 or 8 bytes per entry in each of three exit tables. The workflow runs both settings and two TLB layouts with rechecks on and off, using Hybrid in both orders and a disabled baseline. The page-edge test uses two adjacent virtual pages separated by a guard page in physical RAM and compares every byte after each instruction.

With diagnostics on, compare successive Sustained JIT samples from the same session. The held count is the current record count, published is cumulative, and resets includes all resets. Overflows counts resets where reservations exceeded the effective code limit, once even if several workers ran out at the same time. Multiply reservedWords and capacityWords by four for bytes. Reservations include slack in each worker's chunk and can briefly exceed capacity before a reset. These values do not measure resident RAM. Low overflows with frequent resets suggests investigating other reset causes before changing cache size. Tracing is optional and disabled by default.

## Sustained performance

Use a full guest shutdown when changing builds. Back up your VM first. The guest display supports 60 and 120 Hz with a 60 Hz floor, including legacy preferences and overrides. iPadOS controls actual presentation. The experimental vblank source remains opt-in. The Metal presenter skips motion-only updates for the hidden Direct Touch pointer and still redraws visibility transitions.

Adaptive thermal scheduling defaults on. Unset Faster Idle Wakeup now means no polling. At Fair, Serious and Critical the engine suspends requested CPU boost, suppresses idle polling and allows waits on delayed acknowledgements after the initial spin. Nominal restores requested settings. The underlying timer deadline includes time spent polling. The VM retains its display mode, CPU count, RAM and JIT across thermal transitions. Turning adaptation off reverts to the prior heat threshold and unset idle behaviour. HV_ADAPTIVE_HEAT=0 is also supported.

Hybrid and Cached offsets only now keep track of occupied pages in both lookup orders. The owning vCPU handles possible matches and long ranges. Remote invalidation still uses walk and branch-cache sequence checks. Classic stays unchanged. Use TLB first as the baseline and compare FastMem first separately.

Leave Thermal and frame diagnostics off for scoring. For diagnostics enable that toggle and fully restart the guest. HV_HEAT_TRACE=1 is independent of heavy FastMem counters. Sustained CPU summaries cover approximately ten seconds per running vCPU. The threadNs value is CPU time. syncTicks and idleTicks are elapsed 24 MHz counter ticks, parks counts attempted waits, remote counts peer completions and fallback counts attempted remote invalidations falling back to a post. Metal reports presentation callbacks, invalid or unordered timestamps and inter-presentation gaps rounded up to milliseconds. Value 101 includes all gaps above 100 ms including idle time. Measure continuous animation separately. Long pauses and idle periods skew summary metrics. No network service is needed.

## Controls

Enable Direct FastMem in Performance & Engine Tuning. On a 16 GB device try Hybrid with TLB first, Automatic, a maximum batch of 256 KiB and logging off. Full shutdown and restart applies changes. Try Cached offsets only, Classic mappings or FastMem disabled to compare the same guest. All three strategies retain the same touch controls and 0–420 ms slider in Details → Pointer. Direct touch hides the cursor overlay until mouse use or switching to trackpad mode.

* Hybrid starts eligible pages on a validated offset. It counts consecutive matching admissions after page walks, without adding per-hit recording. Three matching admissions permit promotion. Replacing a backing page delays promotion for three more matching admissions. Adjacent already validated pages with at least two matching admissions can join a batch if their virtual and host addresses, RAM region, permissions and attributes agree. The same alias can be reused only after a new validated walk. Rejected batches fall back to offsets and disable batching on that CPU. Three failed singles stop further promotion attempts.
* Cached offsets only uses the same guarded fast lookup with no Mach mapping or aperture reservation. Classic mappings keeps the previous aperture lookup and mapping policy. In TLB first mode the existing A-B-A admission filter runs before all three strategies.
* Each CPU owns its own 64-byte tag and offset slots and 32-byte auxiliary records in the new strategies. 1 GiB coverage uses about 6 MiB of these records per CPU. Automatic starts at 1 GiB for the new strategies on devices reporting at least 14 GiB physical and at least 3 GiB available at configuration. Otherwise it keeps the previous starting tiers. A virtual reservation does not allocate a second copy of guest RAM. Pressure limits can shrink or drop the window. The guest RAM allocation is unchanged.
* HV_DIRECT_POLICY accepts hybrid, offset or alias. HV_DIRECT_BATCH accepts 1, 4, 16 or 128 pages of 16 KiB. HV_DIRECT_MB accepts 0 (automatic), 64, 256, 512 or 1024. HV_DIRECT_ORDER accepts tlb or direct. HV_DIRECT_STATS=1 enables diagnostics and can affect performance. Documents/henge-env.txt overrides the UI.
* FastMem routes CPU counts admissions by route, promotions, successful batch pages, reuse, backing changes and failures. They count fills and pages, not individual JIT accesses. FastMem CPU maps counts successful VM calls and FastMem costs CPU reports accumulated per-CPU times. Do not sum snapshots or treat CPU sums as wall time.

## Tests

The workflow runs stock tests first. It checks native ARM64 JIT memory operations, both lookup orders, permission and invalidation handling, contiguous and discontiguous pages, pressure changes, promoted aliases and the iOS app package. The Linux sanitizer run also injects rejection of mappings. The Swift test patch aligns outdated keyboard and contact expectations with the pinned source, retaining release, scroll, hold, cancellation and no-stray-click checks.

In remap.csv, policy 0 is Classic, 1 is Hybrid and 2 is Cached offsets only. Stable rows describe 128 adjacent prevalidated pages, batch cap, call count and pages merged. Churn rows give sample, call count and elapsed nanoseconds over 2,048 forced backing changes. stress.txt compares 25,000 seeded TLB collisions per policy in the same order. benchmarks.csv covers a warm translated loop with ordinary and deliberately colliding addresses. switches.csv compares the old M4 and current context switch behaviour. Timings are microbenchmarks on a hosted Mac. Validate on the iPad using repeated matched cold boots, the same power and thermal conditions, with counters off.
