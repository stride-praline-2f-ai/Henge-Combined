"""Require the window examples to complete, including the app's iOS glue on ARM64 macOS."""
import os
from pathlib import Path
import subprocess

os.environ["TLRUN_REPORT"] = "1"
os.environ["TL_SELFTEST"] = "1"
os.environ["TL_SHIM_PNG"] = str(Path("tl/build/appkit-mini.png").resolve())
failed = []
for app, runner in [
    ("HelloAppKit", "tl/build/tlrun"),
    ("HelloSwiftUI", "native"),
    ("HelloSwiftUI", "tl/build/tlrun"),
    ("HelloAppKit", "tl/build/tlrun-mini"),
    ("HelloAppKit", "build/test_tl_app"),
]:
    exe = str(Path(f"tl/build/{app}.app/Contents/MacOS/{app}").resolve())
    command = [exe] if runner == "native" else [runner, exe]
    if runner == "build/test_tl_app":
        command = [runner, str(Path(exe).parents[2]), "build/snaps"]
    print("Testing", *command, flush=True)
    try:
        result = subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        try:
            output = result.communicate(timeout=15)[0]
        except subprocess.TimeoutExpired:
            path = Path("build/window-sample.txt")
            subprocess.run(["/usr/bin/sample", str(result.pid), "1", "-file", str(path)], timeout=10)
            if path.exists():
                print(path.read_text(errors="replace").split("Binary Images:")[0][:6000])
            try:
                output = result.communicate(timeout=25)[0]
            except subprocess.TimeoutExpired:
                result.kill()
                result.wait()
                raise
        output = output.decode(errors="replace")
        print(output)
        expected = ["PASS " + app]
        if app == 'HelloAppKit':
            expected.extend(['Tapped 2 times', 'dev.henge.tl.appkit'])
        if runner.endswith('-mini'):
            expected.append('was never loaded')
        if result.returncode or any(s not in output for s in expected):
            failed.append((app, runner, result.returncode))
    except subprocess.TimeoutExpired as exc:
        print(exc.output)
        failed.append((app, runner, 'timeout'))
if failed:
    raise SystemExit(str(failed))
print('Window app checks passed')
