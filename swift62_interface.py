"""Translate only the pinned StikJIT module's Swift 6.4 qualifiers for Xcode 26.3."""
import hashlib
import sys
from pathlib import Path


def prepare(framework):
    modules = framework / "Modules" / "StikJIT.swiftmodule"
    for suffix in ("swiftinterface", "private.swiftinterface"):
        path = modules / ("arm64-apple-ios." + suffix)
        source = path.read_bytes()
        if hashlib.sha256(source).hexdigest() != "695e75f6c6c021dbd0c23086767a3c659c7851fa0a6dbd6dbeec05e8e5ea3121":
            raise ValueError(f"Unexpected StikJIT interface {path}")
        # The exported enum and its enclosing module are both named StikJIT.
        # Spell nested types relative to the enum and top-level types locally.
        source = source.replace(b"StikJIT::StikJIT.StikJIT::", b"StikJIT.")
        source = source.replace(b"StikJIT::", b"").replace(b"::", b".")
        path.write_bytes(source.replace(b"-language-mode 5", b"-swift-version 5"))


if __name__ == "__main__":
    prepare(Path(sys.argv[1]))
