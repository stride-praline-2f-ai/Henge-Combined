# Selective FastMem with Direct Touch

Apply direct.patch, selective.patch and touch.patch in order to the pinned upstream source. The first patch matches the tested M4 build. The second separates TTBR0 permission revocations from full invalidations. A sparse index finds occupied slots. The kernel translations survive user-only switches. Full invalidation, reset and resizing revoke both halves. Remote checks count the active slots in each address half separately. Unknown cases still require the owner.

With counters enabled, FastMem costs CPU lines show cumulative per-CPU elapsed milliseconds spent revoking permissions and calling vm_remap. Full and user counts include empty requests. Range counts include individual pages. kernelKept counts kernel slots retained across requests, including repeats. Times overlap across CPUs. Disable logging for performance comparisons.

The switches.csv microbenchmark runs the same collision and process-switch loop against the M4 baseline and the revised engine. It checks correct user revocation and guest bytes while counting kernel hits. Timings include refill work in the fixture. Real macOS workloads can differ substantially.

# Direct Touch edition

This IPA includes the same optional FastMem engine and the separate touch.patch. Use **Direct Touch Pointer** in the Mac session. Start moving promptly for a one-finger swipe. Use Details → Pointer → Direct Touch drag delay to set a delay of 0–420 ms in 1 ms steps. It starts at 160 ms and applies at the next touch. At zero use two fingers to scroll. Hold still for your chosen delay before moving at least six points to drag from the original contact. Stationary long press retains the existing 0.42-second right click. Two-finger scrolling and trackpad gestures remain available.

Touch hides the Mac cursor overlay until mouse input or trackpad mode. Both Metal and the software presenter honour the override. The guest pointer position, button state and cursor image belong to the guest as before. Cursors drawn by individual Mac applications into their own content can remain visible. The Swift tests exercise gesture decisions. Physical touch and cursor presentation require device testing.

# iDream with optional direct-mapped guest RAM

This standalone patch applies to [JacobSalih/iDream at ce54699322b4](https://github.com/JacobSalih/iDream/tree/ce54699322b49cb532c6ab3801e3179d02cc35b4). The workflow checks out that exact revision. It imports no engine, UI, workflow or restore patches from other iDream or Henge forks. Build dependencies come from the upstream Husk project pinned in the workflow.

## Using the build

The IPA is ad-hoc signed. Use your usual personal signing and JIT setup. No jailbreak, kernel access, hypervisor or extra entitlements are requested by this change. Use a separate test VM and back up existing disks before installing, since the upstream app identity is unchanged. Shut the Mac down fully before switching builds or changing modes. Avoid resuming saved state across builds.

Open **Settings → Performance & Engine Tuning → Direct FastMem (Experimental)**. It starts off. Enable it and start a new macOS session. Turn it off and cold boot to return to the stock memory path. Existing Documents/henge-env.txt overrides take priority. Set HV_DIRECT=1 or HV_DIRECT=0 there to force a mode. For a 16 GB iPad start with Automatic, TLB first, and logging off. In TLB-first mode, first-touch pages stay in the existing TLB. When A, B, then A contend for one TLB index, the returning page becomes eligible for mapping. A 32 KiB history table per CPU uses approximate page fingerprints only for admission. Access always requires a fresh validated walk and full permission tags. Remote invalidations of unrelated buckets follow the stock fast path inside the existing walk sequence checks. The updated build uses per-half counts as described above. FastMem-first mode retains unconditional owner invalidation.

The window size selector offers 64, 256, 512 or 1024 MiB and Automatic. These are per-CPU virtual reservations. Guest memory and JIT cache sizes are unchanged. HV_DIRECT_MB=0 selects Automatic. HV_DIRECT_ORDER=tlb checks FastMem on a TLB miss. HV_DIRECT_ORDER=direct checks FastMem first. HV_DIRECT_STATS=1 adds diagnostic JIT counters and affects timing. Counts are cumulative for each CPU session, with probes and hits reset at CPU reset. When using TLB first the probe count excludes TLB hits.

## Implementation

Automatic uses physical RAM to pick a starting window of 512 MiB at 14 GiB or more, 256 MiB at 10 GiB or more, and 64 MiB below that. The two larger profiles can double after ten healthy samples including five consecutive samples with at least 128 conflicts and roughly one conflict per eight fills. A first competing page uses the original TLB, while a repeated competitor can replace the resident. At 512 MiB the tag table uses 2 MiB per CPU plus 68 KiB of bookkeeping. Mapped pages also cost OS resources.

While a CPU runs, it checks iOS app headroom at dispatcher kicks about once per second. Below 128 MiB it releases the window. Below 384, 768 and 1280 MiB it caps the window at 64, 256 and 512 MiB respectively. These are experimental thresholds. Manual selections obey these limits too. Recovery requires an additional 256 MiB margin for ten samples per step. A reservation failure retries smaller windows. All changes occur outside guest execution on the owning thread. JIT code reads the current mask and pointers at runtime.

 The host maps eligible 16 KiB RAM pages into the window with same-task vm_remap and copy disabled. An access at a validated guest address always uses the window base plus the guest address masked by the current window size minus one, even when adjacent guest pages have unrelated physical addresses. The permission tags distinguish EL0, EL1 and EL1 with PAN. The JIT checks current code-page state on stores. Replacement invalidates every permission for the old occupant before installing a new alias. A remapping failure disables the window on that CPU. No signal handler or executable alias is required.

The direct path serves ordinary scalar, pair and SIMD memory transfers of up to 16 bytes. Grouped accesses keep their existing shared check. Atomics, exclusives, special memory operations, devices, small pages, page tails, translation faults and disallowed writes take the existing paths. A guest mapping change revokes tags on the CPU that owns the window. Remote invalidations that could cover an active alias use iDream's posted request and acknowledgement protocol. CPU reset clears access rights. Only guest architectural state survives snapshots.

## Reproduction and limits

Check out the pinned upstream revision and apply the three patches listed above. On Apple Silicon with 16 KiB pages run `make build/test_direct build/test_mem`, then `build/test_direct` and `HV_DIRECT=1 HV_DIRECT_ORDER=direct HV_DIRECT_STATS=1 build/test_mem`. The Actions workflow also runs the unmodified reference first, tests both TLB layouts and grouping settings, and cross-compiles for iPhoneOS.

The benchmark CSV reports wall time for a warm translated loop with two reads and one write per iteration. It compares the pristine engine, disabled patched build and both orders at all four sizes. The adjacent page case tests TLB hits. The other two intentionally force conflicts with 256 and 512 MiB spacing. They exaggerate potential gains. Separate untimed runs verify direct hits and reuse the same translated block through resize, release and recovery.

CI compares native ARM64 results and requires genuine direct load and store hits. The Linux test uses file-backed aliases and injects remap rejection. It cannot verify Mach behavior. Neither test proves improved performance, stock iOS mapping availability, or macOS guest boot reliability. The host mapping operations and cross-CPU waits can cost more than the existing software TLB. Compare matched cold boots, workloads, memory pressure and power on a real device with counters disabled before adopting this mode.

The portable job runs 200,000 seeded alias, privilege and TLB collision trials with sanitizers and exercises the Swift gesture state machine using Foundation geometry. The separate Apple Silicon job runs the native suite, benchmarks, iOS build and package verification.

The pinned upstream Swift test references zhuyinMap, zhuyinLegend and SillKeyboardInputMode, absent from its keyboard model. The test patch checks the three corresponding shipped keys and shifted legends. Keyboard behaviour is unchanged.

The trackpad hold test asserts that the upstream HID contact begins at the anchor before the button press and haptic. Both scroll contacts must lift at the last reported position with a closing HID frame and no stray click.
