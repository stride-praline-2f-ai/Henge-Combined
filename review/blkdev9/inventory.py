"""Usage: python3 inventory.py BLK_REPO IDREAM_WITH_COMBINED_REVISIONS LEVI_REPO HENGE_129_REPO"""
import csv
from pathlib import Path
import subprocess
import sys

OUT = Path(__file__).resolve().parent
blk, dream, levi, previous = sys.argv[1:]
base = "5d70d3b8f259253e1451439c3aa4b4c48414d725"
head = "888eb2a537f1bdf1b8217f94afbff9141bf94a46"
pins = {
    "BlkDev9": (blk, head),
    "BlkDev9 prior": (blk, base),
    "Combined 228": (dream, "59375e8268ca154a52654a07173c31686e600284"),
    "Power integration": (dream, "f374df7138f9c3293c01b159367a83675c4c6c87"),
    "iDream 212": (dream, "6c70d830263d7501013c809c4f2661c66c26ddab"),
    "iDream main": (dream, "af0f5f733e982fe6c76b3906c217e0d0282b053f"),
    "Leviidev": (levi, "86c81d05745541f23ee6d1bc8c253d2c689aa5ba"),
    "henge- 129 tree": (previous, "f2bef85405a3e57dabd71a295a8d364c2bf7f6d0"),
    "BlkDev9 before refresh": (blk, "596731792b88c268c86205c5221893001afc9320"),
}


def git(repo, *args):
    return subprocess.check_output(["git", "-C", repo, *args], text=True)


def tree(repo, rev):
    items = git(repo, "ls-tree", "-rz", rev).split("\0")
    return {key: meta.split()[2] for item in items if item for meta, key in [item.split("\t", 1)]}


trees = {key: tree(*pair) for key, pair in pins.items()}
paths = sorted(set().union(*trees.values()))
with (OUT / "files.tsv").open("w", newline="") as f:
    w = csv.writer(f, delimiter="\t", lineterminator="\n")
    w.writerow(["Path", *trees.keys()])
    for path in paths:
        w.writerow([path, *(t.get(path, "-") for t in trees.values())])
print("Union", len(paths))
for name, data in trees.items():
    print(name, len(data), "same as fork", sum(trees["BlkDev9"].get(k) == v for k,v in data.items()))
print("Integration changes", [k for k in paths if trees["Power integration"].get(k) != trees["Combined 228"].get(k)])
with (OUT / "commits.tsv").open("w", newline="") as f:
    w = csv.writer(f, delimiter="\t", lineterminator="\n")
    w.writerow(["Commit", "Committed", "Subject", "Changed paths vs first parent"])
    for row in git(blk, "log", "--topo-order", "--format=%H%x09%cI%x09%s", f"{base}..{head}").splitlines():
        sha, date, subject = row.split("\t", 2)
        changes = git(blk, "diff", "--name-only", sha+"^", sha).splitlines()
        w.writerow([sha, date, subject, " ".join(changes)])
