# Build 276 · translation regression measurements

[All 28 work items](ALL-28.md) · [Incorrect instruction replay](FINDINGS.md) · [Every engine revision from 230 to 276](revisions.tsv)

## What changed

On the same ARM64 runner the warmed scalar memory loop went from 301.7 µs at 250 to 338.7 µs at 251, a 12.3% increase in time. The corresponding adjacent loop went from 214.4 to 227.3 µs. The first engine checkpoint with the extra cost is the segmented engine port (92e195d). The other changes in that port prevent assigning the entire delta to any one instruction.

The generated comparison had an extra arithmetic operation on the common eight-byte hit path. The data tag bias now matches an eight-byte operation and the address calculation can use SP directly for nonzero immediate offsets. Short runs share the check only on one base and one access direction. The entire byte range must fit, otherwise the original accesses run individually in order. Mode 2 selects these short integer runs, mode 1 permits broader grouping and zero disables grouping. Both grouping modes separate reads and writes. The disable switch for TSO and APF remains in place.

[Checkpoint run](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50290260743) · [All 72 medians](checkpoints.csv)

| Warm elapsed | 230 | 250 | 251 | 263 | 266 | 267 | 272 | 273 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Memory, µs | 302.6 | 301.7 | 338.7 | 344.8 | 337.1 | 334.2 | 336.8 | 308.8 |
| Adjacent, µs | 210.2 | 214.4 | 227.3 | 226.5 | 218.8 | 209.8 | 218.5 | 204.6 |
| Invalidate and chain, µs per 192 translations | 394.7 | 390.5 | 416.9 | 415.3 | 419.1 | 414.6 | 393.4 | 404.8 |

Each checkpoint appears twice in every position across 16 trials. The churn row includes frequent invalidation, not sustained ring eviction. Its slight increase at 273 compared with 272 is a cost to monitor. Short churn and direct memory lookups are separate from the steady translated instruction loops.

[Experimental variants](variants.csv) · [Patches used to isolate the changes](../../regression/)

The bias, cold and stack experiments moved the correction, added a slow recheck or eliminated the redundant SP copy. The eight variant combined the changed tag with the SP fix, pairs tested adjacent groups with the SP fix, and tight combined both. The extra slow recheck grew the generated code. Individual variant measurements varied by host. Decisions used repeated release comparisons on top of these experiments.

## Final 276 compared with published 272

[Warm A](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50292329021) · [Warm B](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50292330618) · [Isolated](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50292328227) · [All medians](medians.csv) · [Paired results](isolated.csv)

Negative percentages mean less time. The warm columns compare elapsed medians across 24 trials of each engine. The isolated columns give the median of 32 individual percentage changes. CPU is scheduled thread time. Each win means 276 took less elapsed time in that pair.

| Workload | Warm A | Warm B | Isolated elapsed | Isolated CPU | Elapsed wins / 32 | Words 272 → 276 |
|---|---:|---:|---:|---:|---:|---:|
| bench_mem | -5.9% | -13.0% | -16.6% | -15.4% | 26 | 320 → 314 |
| bench_adjacent | -9.0% | -6.3% | -12.3% | -13.3% | 20 | 348 → 404 |
| bench_calls | -0.6% | -1.3% | -0.8% | -1.1% | 18 | 304 → 322 |
| bench_dispatch | -0.7% | -6.5% | +3.1% | +2.5% | 12 | 244 → 244 |
| bench_loop | +7.8% | -5.4% | -0.3% | +0.3% | 17 | 72 → 72 |
| ram | +0.6% | -3.9% | -5.2% | -2.8% | 19 | n/a |
| load | +3.1% | -7.4% | -0.5% | -1.6% | 16 | n/a |
| fetch | -0.5% | +3.6% | -5.0% | -4.9% | 20 | n/a |

The two translated memory loops took less time in all three comparisons, and scheduled time also fell in the isolated pairs. Calls changed by about one percent. Dispatch went the other way in isolation, up 3.1% in elapsed time, despite taking less time in both warm runs. The simple loop varied from 7.8% slower to 5.4% faster across warm runs. The lookup probes were inconsistent. These differences do not establish a general speedup or a consistent dispatch regression.

The larger code footprint on adjacent and call-heavy code can increase eviction frequency. These results cannot predict physical battery use, long-session throttling, kernel stability, a Safari score or improvement on every app.

## How to read the evidence

The warm runs used all 24 orders of 272, the candidate, [iDream](https://github.com/JacobSalih/iDream/commit/f73fd3866d84d6dce0026631c7f61d0cb330c62d) and [BlkDev9](https://github.com/BlkDev9/Henge/commit/aa9d3247298bebae1d13744bfecc2d67e857a6db). BlkDev9 had grouping explicitly enabled. Other engines used their grouping defaults. Each case uses the same host within a run. Absolute numbers from different runners should not be compared.

The [benchmarks](../../forks272/) use -O2 -mcpu=apple-m1 and superblocks. Guest loop time excludes first translation and reset. Emitted word counts include hot and cold code and exclude padding between allocations. Isolated tests restart the process for each guest code shape. The three host lookup probes run together in a separate process. The [reset-inclusive trial](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50292328990) compares 266 and 267, so it cannot establish the size of the improvement over 272. All performance tests use plans off. Cache correctness is checked separately.

## Intermediate engine data for reproducibility

Checkpoint 273 isolated the memory changes before plan-cache corrections. It was not released. [Warm A](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50288925928) · [Warm B](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50289744066) · [Isolated](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50289822999)

| Workload | Warm A | Warm B | Isolated elapsed | Isolated CPU | Elapsed wins / 32 | Words 272 → 273 |
|---|---:|---:|---:|---:|---:|---:|
| bench_mem | -13.8% | -10.7% | -11.3% | -11.5% | 25 | 320 → 314 |
| bench_adjacent | -20.5% | -9.4% | -10.6% | -10.6% | 26 | 348 → 404 |
| bench_calls | -1.3% | -1.3% | +0.6% | +1.2% | 14 | 304 → 322 |
| bench_dispatch | +3.3% | +0.4% | +0.3% | +2.3% | 16 | 244 → 244 |
| bench_loop | +1.7% | -0.4% | -2.0% | -2.9% | 17 | 72 → 72 |
| ram | +2.5% | -2.1% | +4.3% | +2.8% | 12 | n/a |
| load | +5.1% | -1.1% | +1.4% | +2.3% | 14 | n/a |
| fetch | +0.1% | -0.1% | +5.2% | +4.0% | 13 | n/a |
