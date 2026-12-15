"""Test resource staging with dummy contents only. Usage: package.py BLK_REPO IDREAM_REPO"""
from io import BytesIO
from pathlib import Path
from subprocess import check_output, run
import sys
import tarfile
from tempfile import TemporaryDirectory
import yaml

here = Path(__file__).resolve().parent
blk, dream = sys.argv[1:]
fork = "888eb2a537f1bdf1b8217f94afbff9141bf94a46"
upstream = "af0f5f733e982fe6c76b3906c217e0d0282b053f"
name = "henge-touch-agent.tar.gz"
binary = "Henge Touch Agent.app/Contents/MacOS/henge-touch-agent"


def compile_callbacks(root):
    # Build the actual callbacks and initialiser against the USB declarations
    # without pulling in Darwin-only scheduler, graphics or PCI headers.
    vm = (root/"host/vm.c").read_text()
    xhci = (root/"devices/xhci.h").read_text()
    decls = [line for line in xhci.splitlines() if
             line.startswith(("#define HV_TS_REPORT_LEN ", "void hv_xhci_set_native_touch(",
                              "void hv_xhci_touchscreen_", "int hv_xhci_touchscreen_"))]
    assert '#include "native_touch.h"' in vm.split("static HvMachine m;")[0]
    code = ['#include "native_touch.h"', 'typedef struct HvXhci HvXhci;',
            'struct { HvXhci *usb; } board;', *decls,
            vm[vm.index("static int tn;"):vm.index("    if (extra_poll)")], '}',
            'void exercise(void) {', 'board_poll();',
            next(line for line in vm.splitlines() if 'HvNativeTouchUSB t=' in line), '}']
    run(["cc", "-std=c11", "-Wall", "-Wextra", "-Werror", "-Ihost", "-x", "c",
         "-fsyntax-only", "-"], cwd=root, input="\n".join(code), text=True, check=True)


def check(repo, sha, patched=False, case="good"):
    with TemporaryDirectory(prefix="bundle test ") as tmp:
        root = Path(tmp)
        ios, build, app = root/"ios", root/"build", root/"Henge.app"
        for path in ios, build, app:
            path.mkdir()
        project = ios/"project.yml"
        project.write_bytes(check_output(["git", "-C", repo, "show", sha+":ios/project.yml"]))
        if patched:
            (root/"host").mkdir()
            for f in ("host/vm.c", "host/native_touch.h", "devices/xhci.h"):
                (root/f).parent.mkdir(exist_ok=True)
                (root/f).write_bytes(check_output(["git", "-C", repo, "show", sha+":"+f]))
            run(["git", "apply", here/"idream-native-touch.patch"], cwd=root, check=True)
            if case == "good":
                compile_callbacks(root)
        cfg = yaml.safe_load(project.read_text())["targets"]["Henge"]
        assert any(name in script["script"] for script in cfg["preBuildScripts"])
        scripts = [s["script"] for s in cfg["postBuildScripts"] if s["name"] == "Bundle the Mac helper"]
        assert len(scripts) == 1
        # The pinned scripts use BSD cp -X to omit xattrs on the sample disk.
        script = scripts[0].replace("cp -X ", "cp ") if sys.platform == "linux" else scripts[0]
        for resource in ("henge-agent.gz", "tl-samples.dmg"):
            (build/resource).write_bytes(resource.encode())
        if case in ("good", "wrong"):
            with tarfile.open(build/name, "w:gz") as archive:
                item = tarfile.TarInfo(binary if case == "good" else "other")
                item.size = 4
                archive.addfile(item, BytesIO(b"test"))
        if case == "damaged":
            (build/name).write_bytes(b"truncated")
        proc = run(["/bin/bash", "-c", script], cwd=ios, capture_output=True,
                   env={"PATH": "/usr/bin:/bin", "SRCROOT": str(ios), "TARGET_BUILD_DIR": tmp,
                        "UNLOCALIZED_RESOURCES_FOLDER_PATH": app.name})
        if case != "good":
            assert proc.returncode != 0 and not (app/name).exists()
            return
        proc.check_returncode()
        for src in build.iterdir():
            dst = app/src.name
            if src.name == name and sha == upstream and not patched:
                assert not dst.exists(), "Recheck finding against the upstream script"
            else:
                assert dst.read_bytes() == src.read_bytes(), dst


check(blk, fork)
check(dream, upstream)
check(dream, upstream, patched=True)
for invalid in ("missing", "wrong", "damaged"):
    check(dream, upstream, patched=True, case=invalid)
print("Fork staged helper. Reproduced missing resource on iDream. Patch stages helper and rejects 3 invalid inputs.")
