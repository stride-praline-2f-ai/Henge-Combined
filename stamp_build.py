"""Stamp only the iOS boot path, after applying the pinned engine patches."""
import re
import sys
from pathlib import Path


def stamp(source, revision):
    if not re.fullmatch(r"[0-9a-f]{40}", revision):
        raise ValueError("Expected a full overlay commit SHA")
    anchor = '    fprintf(stderr, "henge: booting with '
    if source.count(anchor) != 1 or 'henge: Efficiency M4 revision=' in source:
        raise ValueError("Unknown or already stamped iDream boot path")
    line = (f'    fprintf(stderr, "henge: Efficiency M4 revision={revision} '
            'start=%s\\n", resume ? "resume" : "cold");\n')
    return source.replace(anchor, line + anchor)


if __name__ == "__main__":
    path = Path("ios/Henge/Native/henge-vm.c")
    path.write_text(stamp(path.read_text(), sys.argv[1]))
