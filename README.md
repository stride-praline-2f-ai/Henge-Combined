# iDream with optional direct-mapped guest RAM

This standalone patch applies to [JacobSalih/iDream at ce54699322b4](https://github.com/JacobSalih/iDream/tree/ce54699322b49cb532c6ab3801e3179d02cc35b4). The workflow checks out that exact revision. It imports no engine, UI, workflow or restore patches from other iDream or Henge forks. Build dependencies come from the upstream Husk project pinned in the workflow.

## Using the build

The IPA is ad-hoc signed. Use your usual personal signing and JIT setup. No jailbreak, kernel access, hypervisor or extra entitlements are requested by this change. Use a separate test VM and back up existing disks before installing, since the upstream app identity is unchanged. Shut the Mac down fully before switching builds or changing modes. Avoid resuming saved state across builds.

Open **Settings → Performance & Engine Tuning → Direct FastMem (Experimental)**. It starts off. Enable it and start a new macOS session. Turn it off and cold boot to return to the stock memory path. Existing Documents/henge-env.txt overrides take priority. Set HV_DIRECT=1 or HV_DIRECT=0 there to force a mode. For a 16 GB iPad start with Automatic, TLB first, and logging off. The window size selector offers 64, 256, 512 or 1024 MiB and Automatic. These are per-CPU virtual reservations. Guest memory and JIT cache sizes are unchanged. HV_DIRECT_MB=0 selects Automatic. HV_DIRECT_ORDER=tlb checks FastMem on a TLB miss. HV_DIRECT_ORDER=direct checks FastMem first. HV_DIRECT_STATS=1 adds diagnostic JIT counters and affects timing. Counts are cumulative for each CPU session, with probes and hits reset at CPU reset. When using TLB first the probe count excludes TLB hits.

## Implementation

Automatic uses physical RAM to pick a starting window of 512 MiB at 14 GiB or more, 256 MiB at 10 GiB or more, and 64 MiB below that. The two larger profiles can double after ten healthy samples including five consecutive samples with at least 128 conflicts and roughly one conflict per eight fills. A first competing page uses the original TLB, while a repeated competitor can replace the resident. At 512 MiB the tag table uses 2 MiB per CPU plus 68 KiB of bookkeeping. Mapped pages also cost OS resources.

While a CPU runs, it checks iOS app headroom at dispatcher kicks about once per second. Below 128 MiB it releases the window. Below 384, 768 and 1280 MiB it caps the window at 64, 256 and 512 MiB respectively. These are experimental thresholds. Manual selections obey these limits too. Recovery requires an additional 256 MiB margin for ten samples per step. A reservation failure retries smaller windows. All changes occur outside guest execution on the owning thread. JIT code reads the current mask and pointers at runtime.

 The host maps eligible 16 KiB RAM pages into the window with same-task vm_remap and copy disabled. An access at a validated guest address always uses the window base plus the guest address masked by the current window size minus one, even when adjacent guest pages have unrelated physical addresses. The permission tags distinguish EL0, EL1 and EL1 with PAN. The JIT checks current code-page state on stores. Replacement invalidates every permission for the old occupant before installing a new alias. A remapping failure disables the window on that CPU. No signal handler or executable alias is required.

The direct path serves ordinary scalar, pair and SIMD memory transfers of up to 16 bytes. Grouped accesses keep their existing shared check. Atomics, exclusives, special memory operations, devices, small pages, page tails, translation faults and disallowed writes take the existing paths. A guest mapping change revokes tags on the CPU that owns the window. Remote invalidations use iDream's posted request and acknowledgement protocol. CPU reset clears access rights. Only guest architectural state survives snapshots.

## Reproduction and limits

Check out the pinned upstream revision and run `git apply /path/to/direct.patch`. On Apple Silicon with 16 KiB pages run `make build/test_direct build/test_mem`, then `build/test_direct` and `HV_DIRECT=1 HV_DIRECT_ORDER=direct HV_DIRECT_STATS=1 build/test_mem`. The Actions workflow also runs the unmodified reference first, tests both TLB layouts and grouping settings, and cross-compiles for iPhoneOS.

The benchmark CSV reports wall time for a warm translated loop with two reads and one write per iteration. It compares the pristine engine, disabled patched build and both orders at all four sizes. The adjacent page case tests TLB hits. The other two intentionally force conflicts with 256 and 512 MiB spacing. They exaggerate potential gains. Separate untimed runs verify direct hits and reuse the same translated block through resize, release and recovery.

CI compares native ARM64 results and requires genuine direct load and store hits. The Linux test uses file-backed aliases and injects remap rejection. It cannot verify Mach behavior. Neither test proves improved performance, stock iOS mapping availability, or macOS guest boot reliability. The host mapping operations and cross-CPU waits can cost more than the existing software TLB. Compare matched cold boots, workloads, memory pressure and power on a real device with counters disabled before adopting this mode.
