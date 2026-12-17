# Build 272 CPU comparison

All comparisons reconstruct engine 9c72be3, the released 266 and development 267. Each run uses one GitHub-hosted Apple Silicon Mac for all three builds. Every ordering is exercised. Medians are taken once per build per workload from all valid trials. Negative changes mean less time. There is no selection by best run.

| Workload | First vs 266 | First vs 267 | Repeat vs 266 | Repeat vs 267 |
|---|---:|---:|---:|---:|
| RAM lookup | −23.39% | −0.91% | −14.96% | +5.93% |
| Load | −53.40% | −41.01% | −45.48% | −40.48% |
| Instruction fetch | −40.78% | −29.27% | −31.10% | −20.63% |
| Calls | −16.08% | −12.91% | −12.85% | −13.12% |
| Translated memory | −20.75% | −17.60% | −0.46% | −13.29% |
| Dispatch | −16.04% | −15.07% | −16.67% | −13.94% |
| Loop | −20.49% | −16.75% | −15.83% | −11.93% |

[First run](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50134292016) and [repeat](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50134965452) each used 12 samples of 4 million operations per memory path. The other four workloads each used 36 samples of 128 translated executions, with result checks and no retranslations. CPU reset is included in every execution. The results do not isolate steady-state translation performance. Small differences can reflect the runner load. For example, the short RAM test changed direction against 267. On the repeat the 267 samples ranged from 1.754 to 9.722 ns.

## Longer test

[Warmed comparison](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50135831312) at wrapper 288f70f used the same engine pins with the bench_long.c and long.yml in this directory. Each build ran 24 trials of 64 million operations per memory path. The table shows elapsed and scheduled thread time. This checks whether the direction persists with less influence from host scheduling.

| Workload | Elapsed vs 266 | Elapsed vs 267 | CPU time vs 266 | CPU time vs 267 |
|---|---:|---:|---:|---:|
| RAM lookup | −24.85% | −18.45% | −23.27% | −17.73% |
| Load | −42.17% | −35.82% | −41.07% | −33.03% |
| Instruction fetch | −32.91% | −35.50% | −32.75% | −32.44% |

Recalculate using tools/performance/validate.py for checks/cpu and review/performance/272/repeat in the source archive. Supply the directory, full engine commit and tree from SOURCE.txt. For tools/performance/long.py supply review/performance/272/long and checks/cpu/revisions.txt. The results cover CPU fixtures. Rendering, battery consumption, thermal stability and responsiveness on the M4 and Duo require physical measurements.
