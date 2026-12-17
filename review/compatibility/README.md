# Guest compatibility evidence

## Matrix operations

The isolated software implementation in amx_transfer.h handles the eight AMX memory operations on synthetic caller-pinned RAM. It resolves 56-bit addresses through a callback and preflights both spans before changing memory or registers. It does not execute guest pointers or instructions on the host. The app continues to restrict passthrough to SET and CLR behind its existing probe.

The two reference files under corsix-amx come from [Peter Cawley's AMX model](https://github.com/corsix/amx/tree/483714bb051da088d08a66724b22dd08a5db3c99) under the accompanying MIT license. Only the isolated test uses this model. The model receives an aligned host test array. Run from the integration root on Linux with GCC.

```sh
ref=review/compatibility/corsix-amx
cc -std=c11 -Wall -Wextra -Werror -O1 -fsanitize=address,undefined -fno-sanitize-recover=all -no-pie -I"$ref" tests/test_amx_transfer.c "$ref/ldst.c" -o /tmp/henge-amx-test
/tmp/henge-amx-test
```

The test compares all eight operations, 256 operand control bytes, model generations 1–4 and three page sizes. It also checks alignment, address overflow, unsupported opcodes and denied second pages. Guest use would need an MMU adapter with stable mappings across invalidation, executable-page write handling, precise aborts, arithmetic and control state per vCPU, and a compatible snapshot format. The M4 test here uses a software model.

## Additional boundaries

* Guest OpenGL [#126](https://github.com/Leviidev/Henge/pull/126) changes the guest driver personality in RAM. The synthetic metadata test in tests/test_guest_features.py only establishes bounds and repeat behavior. A licensed guest must confirm the driver loads, draws correctly, survives a resume and does not regress Metal before that path can ship.
* The [upstream decoder transport](https://github.com/BlkDev9/Henge/blob/d2019861e59b50ac9229a26dfe4fb47dfad50f5e/devices/vtdec.h) documents a shim that refuses decoder creation. The host's ability to decode a test stream does not close that gap. Guest requests, format negotiation, destination ownership, completion, cancellation, pressure and teardown require end-to-end validation. This app does not advertise the shim.
* The guest Intel mode requires a compatible host and licensed guest runtime. Reported TSO and APF translations show that the guest requested the translation mode. Application behaviour and recovery across a snapshot still need representative software.
* Host sign-in for memory settings is separate from Apple Account eligibility inside a virtual Mac. No credentials or identity modifications are used here.
