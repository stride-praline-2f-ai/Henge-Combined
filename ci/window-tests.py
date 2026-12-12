"""Require the window examples to complete, including the app's iOS glue on ARM64 macOS."""
import os
from pathlib import Path
import subprocess

os.environ["TL_SELFTEST"] = "1"
os.environ["TL_SHIM_PNG"] = str(Path("tl/build/appkit-mini.png").resolve())
failed = []
for app, runner in [
    ("HelloAppKit", "tl/build/tlrun"),
    ("HelloSwiftUI", "tl/build/tlrun"),
    ("HelloAppKit", "tl/build/tlrun-mini"),
    ("HelloAppKit", "build/test_tl_app"),
]:
    exe = str(Path(f"tl/build/{app}.app/Contents/MacOS/{app}").resolve())
    command = [runner, exe]
    if runner == "build/test_tl_app":
        command.append("build/snaps")
    print("Testing", *command, flush=True)
    try:
        result = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=40)
        output = result.stdout.decode(errors="replace")
        print(output)
        expected = ["PASS " + app]
        if app == 'HelloAppKit':
            expected.append('Tapped 2 times')
        if runner.endswith('-mini'):
            expected.append('was never loaded')
        if result.returncode or any(s not in output for s in expected):
            failed.append((app, runner, result.returncode))
    except subprocess.TimeoutExpired as exc:
        print(exc.output)
        failed.append((app, runner, 'timeout'))
if failed:
    raise SystemExit(str(failed))
print('All four window app checks passed')
