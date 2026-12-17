# iDream release audit

[Publisher releases](https://github.com/JacobSalih/iDream/releases) · [Full revisions and SHA-256](releases.tsv) · [Integration decision](README.md)

All five release records were compared with their Git tags. Each of the four published IPA assets was downloaded from GitHub and checked for exact size, GitHub SHA-256, ZIP entry integrity, app and JIT helper version agreement, and a resolvable HengeBuildCommit. All four passed. The source revision in each IPA is a **descendant of its named tag**. The checks do not prove the binaries are reproducible builds or signed for a particular iPad.

| Release | Git tag | IPA stamp | Commits after tag | Changed paths | Why it matters |
|---|---|---|---:|---:|---|
| [0.0.1](https://github.com/JacobSalih/iDream/releases/tag/v0.0.1) | 47ef1fd | 176 · 623e704 | 4 | 4 | Initial iDream UI, disk expansion, pointer and standalone app work. Shipped keyboard and session changes came later than the tag. Preserve the working disk and input paths. |
| [0.0.2](https://github.com/JacobSalih/iDream/releases/tag/v0.0.2) | 6feb7a8 | 193 · 962d2b5 | 8 | 5 | JIT setup, identity and device tree differences. The published account claim does not establish native sign-in for this VM. |
| [0.0.3](https://github.com/JacobSalih/iDream/releases/tag/v0.0.3) | 8466b90 | 212 · 6c70d83 | 18 | 21 | Combined uses the IPA stamp. Its last change reads multi-plane GPU frames back into guest memory. A checkout of the tag would lose that fix. Camera, mic, Bonjour, GPS and presets are already on this line. |
| [0.0.3 nightly](https://github.com/JacobSalih/iDream/releases/tag/v0.0.3-nightly) | 64b4289 | 225 · c7d150a | 4 | 18 | Large manifest support, visible storage and installer recovery. Keep the useful validation changes and adapt storage separately. The logger rename and icon do not improve execution. |
| [0.0.4](https://github.com/JacobSalih/iDream/releases/tag/v0.0.4) | bb78655 | No attached IPA | — | — | Source only on the releases page. Six commits unique to this tag versus main. Includes JIT/MMU replacement, cache v5, touch, installer and build fixes. The tag is not the current main branch. |

The four binaries all report iPhoneOS SDK 27.1, minimum app OS 17.0, minimum helper OS 26.0 and bundle com.henge.app. Combined 230 was packaged with 27.2. The upstream update feed references the four older IPAs. GitHub Actions artifacts have a separate lifecycle.

### Why cherry-pick from v0.0.4

The [ARM64 run](https://github.com/stride-praline-2f-ai/Henge-Combined/actions/runs/50035171260/job/154242789680) found three build failures. The classifier test lacks AMX linkage. The memory and MMU tests refer to stat_slow_mem and hv_jit_metadata_set absent from that build. The JIT test exited with a bus error. The exceptions and devices tests exited with segmentation faults. The platform test expects eleven characters where the shared production code returns five. The last failure also occurs on current main. The production platform source is byte-identical to Combined, whose regression already checks five characters and an exact fixture. These are test-program observations. The faults have not been localized to production execution or a stale test fixture.

The tag already keeps the [camera on USB port 4 and native touch on port 5](https://github.com/JacobSalih/iDream/blob/bb78655095d657d90e84eb22ff37cde5d052b182/devices/xhci.c#L298-L305). Use that layout. BlkDev9 uses port 4 for touch and can't replace the USB controller unchanged. The tag includes the previously missing header but the build script makes a touch archive and omits it from the bundle. [The narrowed packaging patch](touch004.patch) stages the archive and verifies the expected executable path. Tests used dummy archive contents, including missing, damaged and wrong-path inputs. Packaging a signed guest helper and confirming simultaneous camera and touch operation still need end-to-end validation.
