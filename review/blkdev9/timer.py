"""Compile the pinned timer loops with a synthetic four-core machine. Pass both Git checkouts."""
from pathlib import Path
from subprocess import check_output, run
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
REVS = ("59375e8268ca154a52654a07173c31686e600284", "596731792b88c268c86205c5221893001afc9320")


def functions(repo, rev, path, names):
    code = check_output(["git", "-C", repo, "show", f"{rev}:{path}"], text=True)
    for name in names:
        start = code.index(name)
        yield code[start:code.index("\n}", start)+2]


def test(index, repo):
    rev = REVS[index]
    host = ["static void *kicker_thread("]
    if index:
        host = ["static int any_cpu_active(", "static void wake_kicker(", "static void stop_kicker("] + host
    kick = "void hv_machine_kick_cpu(" if index else "void hv_machine_kick_all("
    parts = [*functions(repo, rev, "core/machine.c", [kick]), *functions(repo, rev, "host/vm.c", host)]
    body = "\n".join(parts)
    # Count timer sleep requests. The x86 host has no ARM event register.
    assert body.count("usleep(1000);") == 1
    body = body.replace("usleep(1000);", "atomic_fetch_add(&requests, 1); usleep(1000);")
    event = '__asm__ volatile("sev" ::: "memory");'
    assert body.count(event) == (1 if index else 2)
    body = body.replace(event, "atomic_signal_fence(memory_order_seq_cst);")
    with TemporaryDirectory() as folder:
        work = Path(folder)
        (work / "loop.inc").write_text(body)
        exe = work / "timer"
        run(["cc", "-std=gnu11", "-O2", "-pthread", "-Wall", "-Wextra", "-Werror",
             "-fsanitize=address,undefined", "-fno-sanitize-recover=all", "-no-pie",
             f"-DFORK={index}", "-I", folder, HERE / "timer.c", "-o", exe], check=True)
        run([exe], timeout=30, check=True)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("Usage: timer.py reconstructed-228-repo BlkDev9-Henge-repo")
    for i, repo in enumerate(sys.argv[1:]):
        test(i, repo)
