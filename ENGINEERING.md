# Engineering notes

The target releases are iPadOS and iOS 27.2.1. Host checks cover the SDK and virtual hardware. They cannot establish installation, Apple signing policy, guest driver behavior or performance on those systems.

## Starting configuration

| Hardware identifier | Guest refresh | Translation spill on disk | New guest RAM recommendation |
| --- | --- | --- | --- |
| iPad16,5 or iPad16,6, 13-inch M4 | 60 Hz | 2,048 MiB | 8 GiB on the 16 GB configuration |
| iPhone19,4, Duo | 30 Hz | 512 MiB | 6 GiB at 10,000–13,999 MiB reported RAM, 4 GiB at 7,000–9,999 MiB |
| Other hardware | 60 Hz | 2,048 MiB | Determined from physical memory |

These are initial operating choices. The 30 Hz setting reduces opportunities for display work and can make scrolling less fluid. There is no device-specific claim about the best refresh rate. Explicit preferences take priority. Settings → Performance lets the user disable automatic selection, change refresh, tune caches or disable the independent heat responses. The app defaults to three guest CPUs. A larger guest can spend more time waiting for other CPUs and reduce the host resources available to Metal.

The debugger mapping is requested once per launch. The automatic executable-cache budget is 512 MiB below a 3,500 MiB launch limit, 1,024 MiB below 5,500 MiB, otherwise 1,536 MiB. The phone profile leaves that choice intact. A 512 MiB execution cap is available for comparisons. The memory-mapped spill file holds discarded plans separately from executable memory. The default plan arena is 24 MiB. Refused reservations leave the cursor unchanged. When a full chunk no longer fits, the allocator tries the space the block needs, without crossing segment boundaries.

## CPU and heat

* The engine uses AArch64 translation, chained exits, superblocks, grouped memory operations, inline register paths, page-indexed indirect branch invalidation and a table-major software TLB. Backward loops check for requested exits on their hot path. A resolved guest instruction fetch is reused only within the backing and mapping limits. The local fast cache is seeded at publication.
* Stored plans are keyed to the emitter and configuration, guest bytes, addresses and mode. Replaying a plan relocates its references. The executable ring reclaims segments under a quiescence barrier and repairs incoming links. The 1.5 GiB application region normally uses 24 segments with sliced eviction. Changing the launch size requires relaunching.
* Retain the local process-switch flush because the fork observed stale mappings on address-space reuse. Walk tracking and batched range removal reduce remote work. A long wait for invalidation acknowledgment can sleep. The WFI spin interval starts at zero. The periodic kicker sleeps when all CPUs are idle. While active, CPU 0 keeps the device poll floor, with less frequent accounting on secondary CPUs unless timers are due.
* Serious heat requests utility QoS and caps display work at 30 Hz. Critical heat requests background QoS and 20 Hz. Recovery uses independent 45-second intervals below critical and below serious. After 44 seconds at serious, a single nominal reading can no longer remove both ceilings. The same rule covers CPU and refresh independently. QoS remains a scheduler request. Blanking detaches local drawables and pauses preview work. Preview capture also avoids hotter states. An independent experimental idle-demotion option stays off because it delays the next interactive burst.

## Memory and lifecycle

A cold start releases unused high-address holds, checks the largest contiguous mapping, reserves 512 MiB of mapping room and 2 GiB of free storage, and rounds down to 512 MiB. The engine can use file-backed RAM. The recovery installer uses a narrower RAM range. Existing guest disk expansion and pause/resume remain available.

On warning the host requests half of the pressure budget. On critical pressure it requests the full budget. The ceiling is the smallest of one quarter of guest RAM, 1,024 MiB and the amount above 2 GiB. After 45 seconds of normal pressure it returns 128 MiB every ten seconds until clear. The existing session heartbeat drives recovery. Only complete host pages can be discarded automatically. A guest driver that cannot volunteer pages limits reclamation. No memory policy guarantees protection from jetsam.

Power-off sends a virtual key press and releases it from the same board's poll loop. Force shutdown requires confirmation and may lose unsaved data. Repeated kernel debugger traps at one address give up after 64 occurrences or four during requested shutdown. Counters belong to each virtual CPU on that machine. The scanner joins before reusing RAM. A changed disk, incompatible device fingerprint or a different build can require a cold boot.

## Graphics and interaction

The renderer chooses one backing for the entire multi-plane image before binding any texture. Each mapping takes a descriptor snapshot. The sharing key covers format, geometry, first byte, plane dimensions, strides, element sizes, offsets, declared spans and every checked physical page. Holes and inaccessible pages prevent sharing and GPU writeback. For b3a8 tiles on an Apple9-capable GPU the renderer first verifies the complete colour and alpha geometry, then asks Metal to create both views on the guest buffer. Both must succeed before using this buffer. Otherwise it selects the shared IOSurface before any draw. Failure to allocate a safe backing leaves the unsupported view unavailable. The diagnostic setting `HV_PVG_PLANAR_COPY=1` forces the IOSurface route. Single-plane textures retain their existing fast path. Staged copies check row bounds and the last visible row. Shared page traversal handles both flat and two-level directories, invalid leaves and missing pages. Command completion precedes unmap acknowledgment. Full-range hashing detects changes in copied surfaces. Pipeline archive writes are coalesced. Compute variants preserve guest dispatch geometry. Per-submit hash batching remains experimental because a second writer can change an aliased surface within a batch.

On Duo the app reads hinge status and the reserved fold region. On the upright inner display it can put the guest above the fold and a keyboard and trackpad below it. Closing the device, changing orientation or attaching a monitor changes routing. Per-Mac Retina and reduced-resolution choices remain available. **Follow window and monitor** in session details is experimental. It coalesces resizing, keeps the configured pixel bounds and requires the guest to acknowledge a mode. Small, invalid or unsupported modes retain the configured size. Monitor output may be scaled. Zoom follows the accepted pixel dimensions. In touchscreen mode the vertical wheel follows the absolute cursor device. Horizontal scrolling keeps the original mouse route. The app retains physical keyboard, trackpad, mouse, touch, native helper and the existing pointer paths. Full Pencil pressure, hover, external-monitor and Stage Manager behavior need hardware validation.

The default presenter keeps display-encoded sRGB values in both BGRA and half-float paths. Applying an extra encoding would lift midtones. The live Metal layer becomes opaque only at full brightness. Startup and dimming still blend. Boot frames declare sRGB explicitly. Gamma table tracing runs only with PVG logging or the colour probe enabled.

## Optional capabilities

* Standalone Mac Apps runs supported ARM64 programs within Henge. Only use trusted applications. AppKit support is experimental. Standalone SwiftUI and Catalyst window apps require a full Mac guest. A program can require a fresh launch before another program or VM.
* Intel-app support provides experimental Rosetta CPU behavior, including TSO and auxiliary flags with separate branch-cache modes. The user must have Apple's supported guest software. Neither it nor macOS is bundled. The optional OpenGL change edits a bounded guest-memory descriptor at boot. Both features default off.
* Camera, mic, location and IPv4 Bonjour forwarding are independently opt-in. They require host permission and a compatible guest. The camera uses a separate USB port, with late frames dropped. The mic uses a bounded input ring and requires guest sound. Saved state excludes live capture buffers. Resume may require reopening a guest stream. The sharing service exposes location to the guest at `http://10.0.2.4/.henge/location` when enabled. This does not replace guest Core Location. Multicast discovery depends on network policy and provisioning. No remote VPN service is enabled.
* Clipboard directions start off. The guest helper supports file exchange and native input. Synthetic machine identity remains available for local guest compatibility. The automatic override of virtualization status for account services is disabled. Apple Account access is unverified and may be unavailable.

## Evidence still needed

The earlier reported Speedometer result near 6 and fast Duo heating are motivation. The Build 128 samples show translated software-TLB loads but do not assign Safari's elapsed time to them. Earlier iPad logs showing CPU use during no-frame periods motivated scheduler as well as display changes. No host loop, synthetic empty GPU submission or virtual machine test measures Safari, battery drain or enclosure temperature.

For a physical comparison use the same clean guest, OS image, guest CPU count, viewport and Safari version. Record cold and warm boots separately. Let the device cool between runs, keep brightness and charging fixed, and record at least three runs of the same Speedometer version alongside idle and prolonged browsing. Compare medians and the final ten minutes of a sustained run. Log thermal transitions, CPU time, guest swaps, GPU frames, memory warnings, pressure targets, cache churn and TLB waits. Check icons, shadows, scrolling, video, transparency, native touch, monitor transitions and camera teardown separately. Do not compare unlike postures as a speedup.

## ARM64 host comparison

The [production check 49136751598](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/49136751598) translated the same 60,810 guest instructions under three configurations. The table gives generated 32-bit host words per guest instruction. Smaller values mean a more compact translation. Cold paths and the literal pool occupy executable cache space.

| Configuration | Blocks | Hot | Cold | Pool | Total |
| --- | ---: | ---: | ---: | ---: | ---: |
| Shipping profile | 7,709 | 3.82 | 3.83 | 1.78 | 9.43 |
| Exact page-end check added | 7,709 | 3.82 | 4.85 | 1.78 | 10.45 |
| Grouping and superblocks disabled | 13,725 | 4.25 | 4.45 | 1.70 | 10.40 |

The optional refined check sent 7 accesses to the slow path in the EL0 page-end case, down from 11. The larger code footprint and missing guest workload measurements argue for keeping it optional. The test forces the last 16 bytes and a one-byte crossing. Both modes passed 12 programs in four modes plus MMIO and persistent-cache checks. The two-segment eviction fixture exercised 120,510 evictions, reclaimed 128 exits locally and recorded zero full flushes. These numbers describe specific host tests. They cannot establish a browser speedup or predict power use.

## Metal and camera limits

A direct linear view needs storage for the entire stride of every row. Private copies can handle missing padding after the final pixel for supported single-layer 2D images. Planar uploads check source and destination spans, use one copy for matching pitches and leave host padding untouched for differing pitches. For writes to mapped 2D planes, the producing command buffer copies the visible texels back to mapped memory before signalling guest completion. It checks identity, element size, complete backing, stride, dimensions, alignment, overlap and bounds. Unsupported views can remain visible to other live aliases but may lose GPU changes at the final unmap. The worker avoids hashing in-flight writes, invalidates stale per-plane hashes and drains any last outstanding return transfer before retiring an entry. This adds host storage and transfer work for multi-plane surfaces. The thermal cost requires measurement. The guest shadow blur fixture requires a running guest with a Metal compiler.

With camera forwarding enabled, the app checks guest readiness before JPEG encoding, then checks again when queueing data. Capture uses the front camera and fits fallback dimensions to the advertised VGA mode. It does not reconfigure the audio session. The app caps frame submission at 25 fps and at 8 fps during serious or critical heat. Real camera availability, JPEG negotiation and the thermal cost of an active capture session still require hardware checks.

## Reproduce portable checks

From a reconstructed Henge engine checkout on Linux with GCC, run `bash ../tests/portable/run.sh` when the integration checkout is its parent. This executes eight programs with AddressSanitizer and UndefinedBehaviorSanitizer. The Linux USB fixture uses a bounded memory buffer and stubs PCI and wake calls. The macOS regression job links the real engine. Neither fixture uses a physical USB camera.

### Comparing saved trials

The archive includes the trial comparison tool adapted from stride-praline-2f-ai's PR #204. `tools/thermal/compare_runs.py` now reads the app's timed performance samples and reports time-weighted process CPU use, guest GPU frame counts per second, swaps and refreshes. CPU figures may exceed 100% with multiple threads. Those rates do not establish game FPS, watts or battery use. Old session lines marked `[prev]` are ignored.

Copy `tools/thermal/trial.template.json` for each trial. Use one log excerpt per measurement interval. Each JSON input needs a `log` filename relative to the JSON and a `conditions` object with the fields defined in `CONDITIONS`. Record posture under orientation and the benchmark version under workload. Use an explicit value such as “not applicable” for non-game settings. Run `python3 tools/thermal/compare_runs.py before.json after.json --output comparison.json`. Exit 2 identifies missing or mismatched conditions. Compare the parsed duration with the intended interval and check for panics and missing samples before interpreting results. The parser was tested on synthetic log lines. No physical measurement was inferred.

## VM startup under memory pressure

The loader now checks RAM registration for the firmware and guest. A failed metadata allocation frees all tables it acquired, including the optional code hash, before returning an error. The machine retains its earlier RAM count, preferred region and overlap flags. The Linux fault-injection test compiles the two relevant functions directly from the reconstructed machine.c, fails each mandatory allocation, and retries with overlapping physical ranges.

If a required controller cannot be created, board initialization fails before installing the CPU tick callbacks. The normal failed-start path releases resources. Input, networking, sound, balloon, disk, installer USB and xHCI devices release their private state when the PCI bus is full. The ARM64 suite exercises these seven failures. Optional RAM prefaulting can be skipped when its worker arguments cannot be allocated. These checks do not prevent the operating system from terminating an app under pressure.

## Compatibility reports reviewed on 13 December

[iDream issue 2](https://github.com/JacobSalih/iDream/issues/2) reports LiveContainer difficulty. A maintainer suggested 512 MB for that build. Combined's 512 MB cap limits use inside the reserved region. It cannot guarantee a smaller initial debugger mapping. The built-in helper requires a separately installed app. LiveContainer users need a compatible external JIT route.

[iDream issue 3](https://github.com/JacobSalih/iDream/issues/3) shows an interrupted 27.2 restore download after a resume. The log does not establish a cause. Keep integrity checks enabled. A successful sparse disk or loader test does not validate an Apple CDN download. No installer or uploaded user log is included in this distribution.
