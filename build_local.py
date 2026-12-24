#!/usr/bin/env python3
"""Reproduce this checkout's ARM64 workflow in a fresh local workspace."""
import argparse
import os
from pathlib import Path
import platform
import re
import shutil
import subprocess
import tempfile

try:
    import yaml
except ImportError:
    raise SystemExit("Install PyYAML in a Python virtual environment as shown in README.md.")

ROOT = Path(__file__).resolve().parent
FLOW = ROOT / ".github/workflows/clean-direct.yml"


def run(*cmd, **kwargs):
    subprocess.run(cmd, check=True, **kwargs)


def git_head(path):
    return subprocess.check_output(["git", "-C", str(path), "rev-parse", "HEAD"], text=True).strip()


def plan():
    job = yaml.safe_load(FLOW.read_text())["jobs"]["arm64"]
    if job["defaults"]["run"] != {"working-directory": "engine", "shell": "bash"}:
        raise ValueError("Unexpected shell or working directory")
    checkouts = []
    steps = []
    for step in job["steps"]:
        action = step.get("uses", "")
        if action.startswith("actions/checkout@"):
            cfg = step["with"]
            dst = cfg["path"]
            if dst == "overlay" and "repository" not in cfg:
                continue
            if (dst, cfg["repository"]) not in (("engine", "JacobSalih/iDream"), ("Husk", "Leviidev/Husk")):
                raise ValueError("Unexpected upstream checkout")
            if not re.fullmatch("[a-f0-9]{40}", cfg["ref"]):
                raise ValueError("Upstream revision must be pinned")
            checkouts.append((dst, cfg["repository"], cfg["ref"]))
            continue
        if action.startswith("actions/upload-artifact@"):
            continue
        if step.get("name") == "Select Xcode 26.3 on macOS 15":
            continue  # The local developer directory is selected by the operator.
        if action or set(step) - {"name", "run", "working-directory"}:
            raise ValueError("Review new workflow step before running locally")
        directory = step.get("working-directory", "engine")
        cmd = step["run"]
        if directory not in ("engine", "Husk") or "${{" in cmd:
            raise ValueError("Unexpected directory or unresolved Actions expression")
        # Require dependencies up front. Never install packages or change the
        # local toolchain as a side effect of running the build.
        cmd = "\n".join(s for s in cmd.splitlines()
                        if not s.strip().startswith(("brew install ", "rustup target add "))) + "\n"
        if "GITHUB_RUN_ID" in cmd:
            cmd = cmd.replace('run=%s/%s/actions/runs/%s', 'run=local').replace(
                ' "$GITHUB_SERVER_URL" "$GITHUB_REPOSITORY" "$GITHUB_RUN_ID"', '')
        if re.search(r'\b(?:brew install|rustup target add|GITHUB_RUN_ID|GITHUB_SERVER_URL|GITHUB_REPOSITORY)\b', cmd):
            raise ValueError("Review tool installation or workflow metadata")
        run("bash", "-n", input=cmd, text=True)
        steps.append((step["name"], directory, cmd))
    if [c[0] for c in checkouts] != ["engine", "Husk"] or not steps or "codesign --verify" not in steps[-1][2]:
        raise ValueError("Missing engine, dependencies or package verification")
    return checkouts, steps


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="check workflow compatibility and shell syntax only")
    args = parser.parse_args()
    checkouts, steps = plan()
    for dst, repo, sha in checkouts:
        print(dst, repo, sha)
    print(f"Checked {len(steps)} ARM64 shell steps.", flush=True)
    if args.check:
        return
    if (platform.system(), platform.machine()) != ("Darwin", "arm64"):
        raise SystemExit("The native build needs an Apple Silicon Mac running arm64.")
    for tool in ("git", "xcodebuild", "xcrun", "xcodegen", "meson", "cmake", "ninja", "pkg-config", "rustup", "cargo", "zsh"):
        if not shutil.which(tool):
            raise SystemExit(f"Missing tool: {tool}")
    run("xcrun", "--sdk", "iphoneos", "--show-sdk-version")
    targets = subprocess.check_output(["rustup", "target", "list", "--installed"], text=True)
    if "aarch64-apple-ios" not in targets.splitlines():
        raise SystemExit("Install the aarch64-apple-ios Rust target first.")
    revision = git_head(ROOT)
    if subprocess.check_output(["git", "-C", str(ROOT), "status", "--porcelain", "--untracked-files=no"]):
        raise SystemExit("Commit or set aside tracked edits first. The build stamps an exact commit.")
    workspace = Path(tempfile.mkdtemp(prefix="henge-m4-", dir="/tmp"))
    print(f"Build workspace and logs: {workspace}", flush=True)
    temp = workspace / "temp"
    temp.mkdir()
    overlay = workspace / "overlay"
    run("git", "clone", "--no-local", "--no-checkout", str(ROOT), str(overlay))
    run("git", "-C", str(overlay), "checkout", "--detach", revision)
    if (overlay / FLOW.relative_to(ROOT)).read_bytes() != FLOW.read_bytes():
        raise SystemExit("Workflow changed during setup")
    for dst, repo, sha in checkouts:
        path = workspace / dst
        run("git", "init", "-q", str(path))
        run("git", "fetch", "--depth=1", f"https://github.com/{repo}.git", sha, cwd=path)
        run("git", "checkout", "--detach", sha, cwd=path)
        if git_head(path) != sha:
            raise SystemExit(f"Revision mismatch for {repo}")
    env = {k: v for k, v in os.environ.items() if not k.startswith(("HV_", "GITHUB_", "GH_", "HENGE_", "RUNNER_"))}
    for key in ("BASH_ENV", "EFF_FLAGS", "MAKEFLAGS", "PYTHONOPTIMIZE"):
        env.pop(key, None)
    env.update(GITHUB_SHA=revision, GITHUB_WORKSPACE=str(workspace), RUNNER_TEMP=str(temp))
    for name, directory, cmd in steps:
        print(f"\n=== {name} ===", flush=True)
        run("bash", "--noprofile", "--norc", "-eo", "pipefail", "-c", cmd, cwd=workspace / directory, env=env)
    run("shasum", "-a", "256", "-c", "SHA256SUMS", cwd=workspace / "output")
    print(f"Verified output: {workspace / 'output'}")


if __name__ == "__main__":
    main()
