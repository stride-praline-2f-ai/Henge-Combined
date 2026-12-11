# Henge Combined

See [development status](DEVELOPMENT_STATUS.md) for verified IPA artifacts, source branches and the current integration work.

Development and integration workspace, not yet a merged emulator. Target devices: iPad Pro M4 13-inch (16 GB) and iPhone Duo A20 Pro. Priorities: correctness, sustained Safari performance, memory pressure, and thermal efficiency.

## Pinned source snapshot (2026-12-11)
- [BlkDev9/Henge](https://github.com/BlkDev9/Henge/tree/fcd66c6f8323c3560978818f13bfe9e699586ae5): engine baseline.
- [Leviidev/Henge](https://github.com/Leviidev/Henge/tree/d3e365902d914135cefaf39bb7f16eb959ee7c78): upstream JIT loop improvement (#243) and surface hash fix (#244).
- [JacobSalih/iDream](https://github.com/JacobSalih/iDream/tree/087b3a7eeed94f7ef52d355a7b073134211f8bab): integration reference, hardware and JIT setup features.

## Stages
1. Build and test the pinned BlkDev9 baseline in GitHub Actions.
2. Attempt the two upstream commits on a separate candidate; conflicts stop the candidate build and are reported. Never silently choose either side.
3. Inspect and reconcile upstream PRs #161, #187, #207, #218, #186, #188, #214, #211, #190, #241, #242, #108, #103, #192 and #246; avoid duplicating existing implementations. #193 contains Duo research. Keep #157 and #206 experimental.
4. Port iDream changes in isolated feature patches; start with JIT attachment compatibility, then opt-in GPS, Bonjour, microphone and camera. Audit permissions, device-tree and xHCI interactions and guest agent build linkage.
5. Compare both devices with identical guest images, browser workloads, display settings and ambient conditions; measure boot, warm launch, Speedometer, memory footprint, vCPU wakes/TLBI waits, thermal state and battery drain. Do not add microbenchmark percentages together.

Artifacts are ad-hoc signed and require appropriate signing/JIT support on the device. No signing credentials, guest OS images or Apple firmware should be committed. Source history and GPL v2 notices must be retained; provide corresponding source for any distributed binary. No physical-device performance or compatibility claims until tested.
