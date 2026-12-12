"""Compare the embedded entitlement blob with the reviewed file after codesign verification."""
import plistlib
import struct
import sys
from pathlib import Path


def entitlements(data):
    # The app is built for one CPU. The Mach header and load commands are
    # little endian. The indexed code signature uses network byte order.
    magic, cpu = struct.unpack_from('<II', data)
    if (magic, cpu) != (0xfeedfacf, 0x0100000c):
        raise ValueError('Expected thin arm64 executable')
    count, length = struct.unpack_from('<II', data, 16)
    at = 32
    end = at + length
    if end > len(data):
        raise ValueError('Truncated load commands')
    signatures = []
    for _ in range(count):
        cmd, size = struct.unpack_from('<II', data, at)
        if size < 8 or size > end - at:
            raise ValueError('Invalid load command')
        if cmd == 0x1d:  # LC_CODE_SIGNATURE
            if size != 16:
                raise ValueError('Invalid code signature command')
            start, n = struct.unpack_from('<II', data, at + 8)
            if start < end or start + n > len(data):
                raise ValueError('Invalid code signature bounds')
            signatures.append(data[start:start+n])
        at += size
    if at != end or len(signatures) != 1:
        raise ValueError('Expected one signature')
    sig = signatures[0]
    magic, size, slots = struct.unpack_from('>III', sig)
    if magic != 0xfade0cc0 or size > len(sig) or 12 + slots*8 > size:
        raise ValueError('Invalid signature index')
    values = []
    for i in range(slots):
        kind, pos = struct.unpack_from('>II', sig, 12 + 8*i)
        if kind == 5:  # CSSLOT_ENTITLEMENTS
            tag, n = struct.unpack_from('>II', sig, pos)
            if tag != 0xfade7171 or pos < 12 + slots*8 or n < 8 or pos + n > size:
                raise ValueError('Invalid entitlement blob')
            values.append(plistlib.loads(sig[pos+8:pos+n]))
    if len(values) != 1:
        raise ValueError('Expected one XML entitlement slot')
    return values[0]


if __name__ == '__main__':
    app, expected = map(Path, sys.argv[1:])
    ent = entitlements(app.read_bytes())
    if ent != plistlib.loads(expected.read_bytes()):
        raise SystemExit('Signature entitlement values differ from reviewed source')
    print('Verified entitlement values', ent)
