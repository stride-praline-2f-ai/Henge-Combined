# Automatic device report

Use the Mac normally. There is no test mode, marker, timestamp or worksheet to fill in. A local report starts with the app and follows each VM start. If you want help with a device run, share **Settings → Diagnostic Logs → Share performance and graphics report**. The control is also in session details. Send the exported file privately. It stays on the device until shared. Opening another VM does not upload prior data.

The report contains device model, OS, build, engine revision, a random launch ID, relative times and numeric measurements. Its two rotating files use about 1 MiB together. They are separate from the older plain-text log. Export decodes and rewrites recognized rows to exclude unrecognized fields and damaged fragments. It omits pixels, typed input, guest text, filenames, URLs, credentials and pairing material. Keep raw logs private. They may include identifying information.

## Reading the evidence

| Question | Evidence and limits |
|---|---|
| Did a Mac start? | JIT route and result, reserved code size, boot configuration, elapsed startup time, actual guest user mode, display and progress. Reopening after a save has a separate outcome. |
| Did it actually use the power controls? | Match policy changes to timer parks, kernel wait calls, wakeups, vCPU activity, thermal state and local display cap. A wait call can return immediately. A policy change alone cannot show energy saved. |
| Was there a memory problem? | Compare iOS pressure and available memory with Metal, translated and resident code sizes, evictions and actual MiB returned by the guest. A failed request can appear alongside earlier successful ones. |
| Did a resize or touch connection work? | Each requested size is compared with the guest response. Superseded requests remain distinct. Touch status distinguishes readiness, an older guest, missing permission, timeout and setup failure. A helper connection cannot establish stylus accuracy. |
| What happened to a frame? | Check the first and last renderer warning lines against the same build's devices/pvg_metal.m. Follow the mapping, upload, alpha, readback, pipeline, command, drawable and completion counts. Compare encoding, submission and completion peaks to the surrounding host samples. A completion confirms GPU progress. It cannot certify the visible pixels or identify a particular app. |
| Did an optional feature run? | Cached plans and Intel CPU modes count published translations. Screen archives count opens, writes and compilation fallbacks. Compute variants count successful builds and reuse. Remote tracks a connection, applied input, frame cap, curtain and discarded audio blocks. These signals cannot establish compatibility with an entire app or a remote viewer's display quality. |
| Did a session survive a transition? | Manual and background outcomes distinguish pauses, saves, expiry, restores, superseded work and returns to the foreground. Force termination can interrupt a queued disk write. |

## Maintainer analysis

The source archive includes the offline command below. The person testing the device need only share the report if they want it reviewed.

```sh
python3 tools/thermal/device_report.py Henge-Diagnostics.jsonl > analysis.json
```

Use the build field to find the exact engine tree. Each launch has a new random identifier. The reader splits VM attempts, marks incomplete histories, and gives unobserved features an untested result. Check the timeline before interpreting an aggregate. It can contain a successful retry after an error.

The session reuses its existing approximately one-second tick and saves a ten-tick graphics summary. Abnormal activity can retain the preceding and following five samples. Repeated signals are rate limited. The mask in a summary combines all contributing signals. Do not add incident rows to routine totals. A static desktop or intentionally transparent surface can be entirely valid. Correlation identifies where to investigate and does not prove a root cause.

| Bit value | Signal |
|---|---|
| 1 | GPU error or renderer exception |
| 2 | Attachment, compute dispatch or pipeline issue |
| 4 | Surface missing or copy failed |
| 8 | Drawable missing or acquisition took at least 100 ms |
| 16 | Consecutive swap windows without local presents |
| 32 | Repeated transparent updates during remapping or upload |
| 64 | Submission gap of at least 250 ms during frequent swaps |
| 128 | Session tick took longer than 2.5 seconds |
| 256 | Renderer warning, see the line numbers |
| 512 | Encoding or commit took at least 100 ms |
| 1024 | At least 100 ms passed between submission and completion callback |
| 2048 | Drawable retries entered cooldown |

JIT routes 1–4 correspond to direct mapping, self allocation, helper allocation and direct fallback. Result 0 means the tested route succeeded. Result −2 indicates the low address range could not fit the reservation. Boot results −101 and −102 identify unavailable external storage and insufficient guest RAM. A thermal state of 0, 1, 2 or 3 means nominal, fair, serious or critical. Negative resource readings indicate a measurement was unavailable.

Host CPU use is measured in core equivalents. Frame counters reflect guest output updates. The reader splits intervals on pauses, power and display changes, missing samples, charging and changes in thermal or pressure state. It only extrapolates a whole-device discharge rate after at least 15 uninterrupted minutes and two percentage points. Compare repeated similar workloads, brightness and temperature. A short report may have no usable rate.
