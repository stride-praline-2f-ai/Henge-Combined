"""Adapt BlkDev9 9b585f8 port fixtures to iDream bb78655 without changing its controller."""
from pathlib import Path
f = Path('../fork/tests')
for file in ('test_native_touch.c','test_native_touch_session.swift','native_touch_session_stub.swift','test_native_touch_packaging.py'):
    Path('tests',file).write_bytes((f/file).read_bytes())
s=(f/'test_usb_touchscreen.c').read_text()
s=s.replace('control_as(x, 3, type','control_as(x, 4, type').replace('prepare_slot(x, 3);','prepare_slot(x, 4);')
s=s.replace('0x470','0x480').replace('port-4 touchscreen','port-5 touchscreen').replace('fourth device','fifth device')
a=s.index('    /* Three ports')
b=s.index('    uint8_t up',a)
s=s[:a]+'''    /* iDream always advertises five ports. Port 4 stays with the camera. */
    assert((off->pci.bar_read(&off->pci, 0, 4, 4) >> 24) == 5);
    assert(((off->pci.bar_read(&off->pci, 0, 0x808, 4) >> 8) & 255) == 5);
    assert(off->pci.bar_read(&off->pci, 0, 0x470, 4) & 1);
    assert(!(off->pci.bar_read(&off->pci, 0, 0x480, 4) & 1));
'''+s[b:]
s=s.replace('>> 24) == 4);','>> 24) == 5);').replace('& 255) == 4);','& 255) == 5);').replace('fourth port','fifth port')
Path('tests/test_usb_touchscreen.c').write_text(s)
