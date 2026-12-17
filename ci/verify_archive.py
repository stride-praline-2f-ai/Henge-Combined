import io
"""Check distribution bytes on Linux after the signing job on macOS."""
import hashlib
import plistlib
import stat
import sys
import tarfile
import zipfile
from pathlib import Path, PurePosixPath

from check_entitlements import entitlements


def require(ok, description):
    if not ok:
        raise ValueError(description)


def verify(ipa, source, report):
    pins = dict(line.split("=", 1) for line in source.read_text().splitlines()
                if line.startswith(("integration_commit=", "engine_commit=", "engine_tree=")))
    with tarfile.open(report, "r:gz") as archive:
        def engine_file(path):
            return archive.extractfile("Henge/" + path).read()

        expected = plistlib.loads(engine_file("ios/Henge/Henge.entitlements"))
        require(archive.pax_headers.get("comment") == pins["engine_commit"], "engine archive commit")

    with zipfile.ZipFile(ipa) as package:
        names = package.namelist()
        require(len(names) == len(set(names)), "duplicate entry")
        for entry in package.infolist():
            name = entry.filename
            path = PurePosixPath(name)
            require(name.startswith("Payload/") and ".." not in path.parts and
                    str(path) == name.removesuffix("/") and "\\" not in name, name)
            require(not stat.S_ISLNK(entry.external_attr >> 16), name)
            require(path.suffix.lower() not in {".p8", ".p12", ".key", ".pem", ".ipsw", ".mobileprovision"}, name)
        require(package.testzip() is None, "CRC")
        root = "Payload/Henge.app/"
        with tarfile.open(fileobj=io.BytesIO(package.read(root + "henge-touch-agent.tar.gz")), mode="r:gz") as touch:
            member = touch.getmember("Henge Touch Agent.app/Contents/MacOS/henge-touch-agent")
            require(member.isfile() and member.mode & 0o111 and member.size > 0, "guest input agent")
        info = plistlib.loads(package.read(root + "Info.plist"))
        require(info["HengeBuildCommit"] == pins["engine_commit"][:12], "build stamp")
        require(info["CFBundleIdentifier"] == "com.henge.app", "app identifier")
        require(entitlements(package.read(root + "Henge")) == expected, "entitlement mismatch")
        verified = 0
        for prefix in ("", "Frameworks/StikJIT.framework/", "PlugIns/HengeJITHelper.appex/"):
            base = root + prefix
            plist = plistlib.loads(package.read(base + "Info.plist"))
            binary = package.read(base + plist["CFBundleExecutable"])
            require(binary[:8] == bytes.fromhex("cffaedfe0c000001"), base + "arm64")
            manifest = plistlib.loads(package.read(base + "_CodeSignature/CodeResources"))
            for name, seal in manifest["files2"].items():
                data = package.read(base + name)
                require(hashlib.sha256(data).digest() == seal["hash2"], name)
                verified += 1
        require(verified > 0, "missing signed resources")
        print(f"{len(names)} ZIP entries, {verified} resource seals, arm64, build stamp and entitlements verified")


if __name__ == "__main__":
    verify(*(Path(arg) for arg in sys.argv[1:]))
