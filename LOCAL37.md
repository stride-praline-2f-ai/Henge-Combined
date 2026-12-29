# iDream Local 37 · Performance and stability

This is the local-only successor to [Local Display 36](https://github.com/stride-praline-2f-ai/Henge-Combined/tree/f97e88e9e10fcc9be63ed526e1b9bbffabdbdc00) on JacobSalih/iDream ce54699322b49cb532c6ab3801e3179d02cc35b4. The older performance37.patch belongs to the Local 36 base. The new package is iDream-B37-LocalPerformance.ipa. Check its full revision in the boot log, as a separate experimental line also used number 37.

The integrated31 workflow applies the five upstream adaptations and a settings follow-up after freeze36, then handles SDK compatibility and bundle versions in both jobs. The first five layers adapt selected changes by oliverames from Leviidev/Henge.

| Patch | Upstream | Local behavior |
| --- | --- | --- |
| local37-scan | [271](https://github.com/Leviidev/Henge/pull/271) | Cancellable 4 MiB searches, asynchronous first-frame stop, scanner drain for pause and teardown, restart pending work on continue. |
| local37-io | [268](https://github.com/Leviidev/Henge/pull/268) | Publish one bounded batch of block requests per notify. Try remote invalidation up to 256 pages without FastMem. FastMem still hands ranges above 64 pages to the owning CPU. Set HV_RANGE_DROP=128 in henge-env.txt to restore the previous threshold. |
| local37-jit | [267](https://github.com/Leviidev/Henge/pull/267) | Pair tag and target loads and overlap return address calculation. Preserve the x15 compact exit contract and existing front-cache policy. |
| local37-dispatch | [269](https://github.com/Leviidev/Henge/pull/269) | Promptly service expired unmasked deadlines and unlink stale translations at publication. Storage remains alive until the global flush. |
| local37-installer | [178](https://github.com/Leviidev/Henge/pull/178) | Show macOS version and build from the validated manifest for new imports and report mismatched downloads. Keep the previous file if validation fails. |

## Settings follow-up

The local37-settings patch restores inherited environment values when a line is removed from henge-env.txt or the file is deleted. Explicit off values for HV_ALLOW_ALL_CPUS keep the host CPU limit. On launch, a saved combined Control shortcut choice migrates to Tab and Q only where the individual setting is missing. The Active engine settings panel reports adaptive presentation only when the panel ceiling is 120 Hz. The Mac JIT test now reads and asserts HV_NO_RAS. The tuning test covers 240 FastMem combinations, saved settings, preset precedence, independent switches and file removal.

Saved preference names and per-Mac data formats are unchanged. Fully shut down the guest to apply engine options. Restart iDream after changing code cache size or the startup memory reserve.

Use a separate fully shut-down test Mac. Back up the disk and auxiliary storage before upgrades. Do not move suspended state between packages. For rollback use the original build and its own matching files. To isolate a layer, remove both checksum/application pairs in the workflow and its layer-specific tests or binary checks. Retain the original base order.

Before general use compare cold boot, first responsive touch, warm and cold app launches, scrolling, repeated saves, clean shutdown, disk flushes and boot after pause on the same device and settings. Check renamed restore images and interrupted copies. Hosted tests cannot establish real-device performance, thermal behavior or compatibility with existing saved sessions.
