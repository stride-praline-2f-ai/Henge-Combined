# Henge Combined thermal and sustained preview 2

This preview follows up on the iPad Pro M4 heat report and integrates selected
work from the original `stride-praline-2f-ai/henge-` Build 129. The
[original run](https://github.com/stride-praline-2f-ai/henge-/actions/runs/45369396041)
used integration revision `99de47243c6caed1dac14c784b71ce935429571c`. The
[previous Combined preview](https://github.com/stride-praline-2f-ai/Henge-Combined/releases/tag/henge-combined-2026.12.11-preview.1)
remains available as the baseline.

## Changes

- **Thermal** adapts Build 129's local screen-off mode and skips periodic
  preview work when the app is not active or the device is warm. It adds a
  separate experimental guest vblank ceiling of 30 Hz at serious thermal state
  and 20 Hz at critical state. The ceiling never raises a lower guest rate.
  The normal rate returns after sustained cooling. The guest display mode,
  resolution and VM topology stay intact.
- **Render efficiency** adds one pending Metal pipeline-save callback per burst,
  as well as opt-in batching of repeated reads of the same surface within one
  GPU command. Separate submissions still check the full copy range.
- **Sustained** includes the above changes and ports Build 129's checked
  instruction backing reuse into Combined's JIT dispatcher. It preserves
  first-match behavior for overlapping mappings and retains the persistent
  translation-plan cache.

- **CPU thermal** also offers an independent host scheduling ceiling.
  **Settings → Performance → Reduce guest CPU priority when hot
  (experimental)** asks for utility QoS when serious and background QoS
  when critical. The guest keeps its CPU count. This setting can make
  guest tasks take longer.

## Install and compare

1. Download the desired IPA and verify its SHA-256 using `SHA256SUMS.txt`.
   Re-sign it with a sideloader that supports your OS and device. All variants
   share the app's bundle ID. Back up important VM data before changing builds.
2. Open **Settings → Performance → Reduce refresh when
   hot (experimental)** to try thermal pacing. Boot the same test VM. The switch starts off. The
   session's Details lists the active ceiling when it is in use. **Details →
   Display → Turn Off Local Display** detaches the local rendering surface.
   Tap to wake it. A connected monitor remains active.
3. Keep the experimental surface batching switch off for the first comparison.
   Turn it on for a separate run with the same scene, guest settings and
   workload. On both devices compare idle and a repeatable Safari workload
   with the same VM, resolution, refresh, vCPU count, ambient conditions and
   initial thermal state. Export `henge.log` from Settings after each run.

## Known issues

These builds passed macOS ARM64 regression and IPA validation. Install and JIT support on iOS/iPadOS 27.2.1, the Duo's three postures, heat
and sustained Safari throughput require physical verification for this preview. Thermal pacing
changes host-issued vblanks. Guest timers and CPU-heavy workloads can continue.
Local screen off removes Metal presentation work. LCD backlight behavior is
controlled by the device.

Every IPA has a matching reports-and-source archive with full job logs, tests,
provenance and the corresponding code. The original Henge attribution and
GPL-2.0-or-later terms are included. Apple firmware, macOS installation images,
and private signing credentials are excluded from the IPAs.
