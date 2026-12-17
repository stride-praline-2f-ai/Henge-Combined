"""Serve a waiting touch command before parking for contact changes."""
from pathlib import Path
p = Path('host/native_touch.c')
s = p.read_text()
old = 'if (!queued) {\n        struct timespec until;'
assert s.count(old) == 1
p.write_text(s.replace(old, 'if (!queued && !(enabled && status == HV_TOUCH_WAITING && !taken)) {\n        struct timespec until;'))
