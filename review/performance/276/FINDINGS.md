# Reproducing stale ARM64 code with translation plans

The previous tests exercised cache storage and instruction execution separately. The new [Mac workflow](../../../.github/workflows/plan-audit.yml) connects the two using the app's private cache entry point, the production core and a split JIT mapping. It runs an eight-iteration guest loop across two pages. Every iteration adds either one or two. The expected totals are 8 and 16. The harness rewrites the add instruction at the same guest address, explicitly invalidates code and checks both execution and the register result. Each batch contains 256 changes. A complete flush precedes each of three batches.

## 1. An old hash survived a guest write

[Initial failure](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50291406464) · [Instrumented failure on both revisions](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50291704987)

With revival off and superblocks on, build 272 and internal checkpoint 274 returned **16 when 8 was required**, in batch zero at change index two. Recording had populated the thread-local hash memo even while it was disarmed. Arming the next lookup retained that value. A matching pointer and length were sufficient to accept the previous guest instruction's hash.

The added test in tests/test_trans_cache.c failed both comparisons against the original implementation. Revision 98a8efa clears the memo at each lookup and only populates it while armed. With recording enabled the emitter now decodes a bounded copy of the instructions and records that same copy. A page that differs by placement time cannot supply replacement bytes for the record. Replay validates pool offsets against current bank bounds and declines ambiguous moves. The disabled path does not make that copy.

## 2. A reused exit could still jump to the discarded code

[Remaining failure after the hash fix](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50291959370)

Checkpoint 275 completed the first batch and then returned **16 instead of 8 after the next full flush** in all four combinations of block revival and superblocks. A flush rewinds the slot allocator. Fresh translation cleared each target slot and associated bookkeeping. Replay took a slot but omitted that initialization. Cross-page branches also retained a literal derived from the old host mapping without reconstructing the corresponding invalidation metadata.

Revision eb296c7 shares slot initialization between both paths. A persistent cross-page guard stores the index of its exit instead of a mapping-dependent key. After releasing the cache mutex, replay recomputes the key and initializes the exit from the same translation. Unavailable or missing mappings fall back to fresh translation. The fingerprint rejects older plans. The wire layout stays at v7.

[Build 276 comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50292256099) requires the exact incorrect register result on the old control, then checks every result on the candidate. All four combinations passed 768 changes each. The test also verified allocation with plans off, upgrade rejection, a warm file, a configured 128 MiB spill, truncation and recovery. The warm and recovered cases each recorded 777 successful replays. Enabling spill in this short loop does not fill a 128 MiB ring.

## 3. Concurrent admission

Run `python3 review/performance/276/reproduce-plan.py /path/to/reconstructed-engine` on a host with a working ThreadSanitizer. It uses 272 and 274 from the reconstructed history, isolating the synchronization fix before the later hash and slot fixes. Four workers contend on a small arena. In the before case the two admission guards are extracted from the old translator. The after case uses the shared production function. The old guard read the count while another worker appended a plan. The fixed test passed locally, including with AddressSanitizer and UndefinedBehaviorSanitizer in a separate run. These are targeted cache tests, not a race detector run of the entire virtual Mac.

## Applicability

The cache defaults to Off. The on-device logs from the earlier Safari incidents predate this port. They cannot identify a failure of the new plan cache. No reproduced result here attributes an iOS crash, macOS kernel panic, blank Safari window or device power draw to this issue. The independent warmed memory regression is present with plans off.

## Repeating generated code after a flush

The [additional replay differential](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50293738184) added only a workflow to the tested integration. It runs 61 programs in six modes, with two TLB layouts and three grouping settings. The harness flushes generated code between passes and checks CPU registers and memory against native execution. Each of the 36 second passes logged 67 replays. All six invocations, including MMIO, reported zero failures. The first version of this added test put its counter outside the loop scope and failed compilation. The corrected workflow retains the replay-count requirement.
