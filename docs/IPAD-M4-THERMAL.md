# iPad Pro M4 thermal capture

The two supplied files cover one session on iPad16,5 with iPadOS 27.2.1.
The app banner identifies the published baseline engine `9bd376f84397`.
App timestamps and process counters were taken from `henge.log`. Native
engine statistics came from `henge-native.log`. The native messages are
also mirrored into the app log, so the two files were never summed.

## Observations

| Setting or metric | Result |
| --- | --- |
| Guest configuration | Three active vCPUs, 14 GiB guest RAM, 3840 × 2160 Retina at 60 Hz |
| Reported physical RAM | 15,416 MiB. Guest RAM was outside the process footprint |
| First serious thermal state | App uptime 268.8 s, about 255 s after guest start |
| Host process CPU | Median 2.95 core equivalents across 52 intervals |
| Zero presented GPU frames | 20 intervals, median 2.92 process core equivalents |
| Nonzero presented GPU frames | 32 intervals, median 2.97 process core equivalents |
| Display refresh events | Median 55.7/s, including no-frame windows |
| Process interrupt wakeups | Median about 937/s |
| Remote TLB acknowledgement wait | Median 0.2% of one CPU, peak 9.5% in one interval |
| JIT cache | 1,536 MiB, 99 segment evictions and zero whole-cache flushes. 1.455 s cumulative eviction work by the final engine sample |
| Translation plans | Cold for this build. Native logs report a different build's existing cache, with a median 3% replay share |

Process CPU is the delta of the cumulative CPU-millisecond counter divided
by actual sample time, including guest workers and host services. A GPU
frame count measures presentation, so a zero count allows offscreen Metal
work. The capture still establishes prolonged CPU work while the display
shows no new frames. The attached logs have no labelled Speedometer window
or paired run with the same settings. They do not establish a Safari score,
physical power consumption, or memory pressure as the cause of heat.

The guest was configured to use roughly 93% of reported physical memory
before the host and graphics. A controlled cold-boot RAM comparison is
useful. The prior Build 129 notes describe a 12 GiB cold-boot floor for
this iPad. Combined keeps explicit RAM settings and does not impose that
floor. The baseline also used `HV_SYNC_WAIT=0`, so a vCPU waiting for an
acknowledgement spins and yields. The engine still waits for correctness.
The existing quoted wait figures suggest measuring this setting separately
from the thermal CPU control.

## Follow-up comparison

Compare the published baseline and the new CPU thermal build with guest RAM,
vCPUs, resolution, dirty or warm boot and brightness held constant. Record
time to serious heat and median process CPU, refresh rate and wakes per
second for idle and for the same Safari workload. Try CPU priority and
display pacing as separate changes. Compare RAM only on cold starts,
preserving the existing VM configuration or using a separate test VM.
Use only matching runs for throughput or thermal claims.
