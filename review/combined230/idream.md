# iDream source review

[Main, 6082c3e](https://github.com/JacobSalih/iDream/tree/6082c3ece9bdee8794cd7b1d20ec98cf5a4afe85) · [Backup, b7c33a3](https://github.com/JacobSalih/iDream/tree/b7c33a393e6018454fa8f6839d08b099ca31c1dc) · [Release audit](releases.md) · [Decision](README.md)

## Where the new code runs

There are 28 commits on main since the source stamped into build 212. All 19 core files match Combined 230. All 11 commits after the previously reviewed 1ce9b89 affect standalone Mac apps, packaging, the update feed or documentation. [Build 97](https://github.com/JacobSalih/iDream/actions/runs/49964368499) succeeded at 7b06295. The next change, 6082c3e, only touched the README. The Actions run number, CFBundleVersion and release version identify different things.

The [standalone changes](https://github.com/JacobSalih/iDream/compare/1ce9b89...6082c3e) can improve how imported ARM64 apps find assets and draw their windows. They run outside the macOS guest used for Safari and Anki. They offer no evidence that changing the VM renderer or increasing its CPU count would save power.

| Source | What to keep | Integration condition |
|---|---|---|
| MacApps.swift, 650fa84 | Discover apps in Shared and one folder below. Preserve the existing library. | Confine discovery to selected roots, reject links escaping them, deduplicate by file identity, never launch on discovery. |
| henge-tl-app.m | Shared MacHome and app-relative working directory | Keep existing home contents reachable. A process-wide chdir affects unrelated tasks. Prefer resolving relative paths in the loader and retaining the old working directory for the host. |
| tl_loader.c, cb6c7d8 | Case-insensitive fallback after a normal lookup misses | The cache returns prior spellings without rechecking a hit. Test case-only rename, ambiguous names, deletion, removable media, relative paths and app switch. Scope entries to a mount and imported app. |
| HKCore.m, HKMacC.m, 7b06295 | Eager backing layers, missing selectors, conversion of managed resources to shared storage | Test under standalone mode only. Some selectors return constant values or do nothing. Require render/readback and synchronization tests before advertising an API as supported. Runtime class modifications are process-wide. |
| henge-ios-jit.c and loader allocation changes | Contiguous room for unusually large apps | The 42 GiB address reservation and altered JIT view positioning affect launch before mode selection. Last working VM settings already reserve 1536 MiB for code. Test all six cache sizes, memory limit failures, cancellation and switching from Mac app mode to VM before adopting this layout. |
| Application-specific loader changes | Keep unrelated executable edits and launcher exceptions out of the shared loader. | No general VM performance benefit demonstrated. |
| source.json and update-source.yml | Optional Combined feed generated from verified published assets | The upstream feed lists 225, 212, 193 and 176 at this pin. It uses the same bundle identifier. Pointing Combined at it could replace Combined and lose Remote or save compatibility. Use a separate channel and reject missing or mismatched assets. |

## Installer and user data

The nightly changed the manifest limit from 16 to 128 MiB and allowed 1024 identities. Build 230 reuses a verified complete partial download but retains the smaller manifest limit. A large valid image could still be rejected. Port the larger bounds with off-main-thread validation, memory pressure and cancellation tests. Exercise incomplete files, expected guest build, wrong product, payload existence, CRC, a completed transfer followed by HTTP 416 and an unplugged SSD. The 27.3 catalog entry is 26C62. Offer it separately from the working 27.2 guest, without changing the installed guest or implying Apple Account eligibility.

[Import preflight](import_check.py) ran the Swift ZIP check from main. It rejected an ordinary ZIP, a truncated ZIP and an empty ZIP. Text named BuildManifest.plist or Restore.plist passed that preliminary check. It is useful feedback during a Files import. Before replacing any image also require Combined's native archive, manifest and payload checks. Wait for an iCloud Drive item to finish downloading, support cancellation, validate the staged regular file and reopen it at its final path before cleaning older copies.

[Migration experiment](migration.py) ran the actual Machines.root closure with only the two system directory lookups redirected into a temporary folder. With clean storage the original arrived. With two same-name images the visible copy survived and the legacy copy disappeared. With a file blocking the destination folder neither path contained the original afterward. With duplicate VM directories both disks survived, but only the destination root was returned. The cause is ignored move errors followed by recursive removal of the old restore directory in [Machines.swift](https://github.com/JacobSalih/iDream/blob/6082c3ece9bdee8794cd7b1d20ec98cf5a4afe85/ios/Henge/Machines.swift#L214-L247).

Keep Application Support as the source of truth for existing Macs. Expose import and export via Files. If a migration is introduced, record completion per item, handle same-volume rename and cross-volume staging separately, and retry safely after interruption. The owner permits removal of older restore copies. Remove only a superseded, managed image after the replacement has passed validation. A collision or a failed copy alone never establishes that condition. Delete only an empty parent. Exclude VM disks, auxiliary storage, saves, user originals, backups and external volumes from automatic cleanup.

## Other branch and issues

The backup branch has four commits outside main, including early cache and device-tree work. Its phone storage document describes separate experiments. It provides no tested substitute for Remote or external SSD support. The v0.0.4 CPU line diverged from current main. See the release comparison before attempting a port.

The [issue index](issues.tsv) includes six iDream issues and no PRs returned. The author closed the download reports [3](https://github.com/JacobSalih/iDream/issues/3), [4](https://github.com/JacobSalih/iDream/issues/4) and [6](https://github.com/JacobSalih/iDream/issues/6) after the nightly, including a user confirmation on 3. Keep the LiveContainer reservation diagnostic from 230 for issue 2. [Fresh login](https://github.com/JacobSalih/iDream/issues/1) and [lost session](https://github.com/JacobSalih/iDream/issues/5) remain open. Neither confirms recovery from iCloud_unsupported_device on an iPad. Preserve the existing VM identity. Cloud file import does not establish support for guest Apple Account authentication.
