#!/usr/bin/env python3
"""Recalculate same-run medians from all samples in the ARM64 comparison."""
import json
import math
import statistics
import sys
from pathlib import Path


def load(directory, engine, tree):
    expected = {
        "baseline": ["2d7cfc1e09ec2668324a06738a472fd801454868", "bfeba637e892e18f65b65a28be1f8e552fedd466"],
        "original": ["bc4f388b215c1c11f5bef8bf6d1308958d1164c0", "74e105902cc9cb604ad1f9ad470546a69bf63097"],
        "engine": [engine, tree],
    }
    receipts = (directory / "revisions.txt").read_text().splitlines()
    if [line.split() for line in receipts] != [[k]+v for k,v in expected.items()]:
        raise ValueError("Wrong CPU comparison source")
    results = {}
    fast = ["ram", "load", "fetch"]
    batches = ["bench_calls", "bench_mem", "bench_dispatch", "bench_loop"]
    order = fast + [w for w in batches for _ in range(3)]
    for which in expected:
        rows = [json.loads(line) for line in (directory / (which+".jsonl")).read_text().splitlines()
                if line.startswith("{")]
        if [r["workload"] for r in rows] != order * 12:
            raise ValueError(f"Incomplete workload sequence in {which}")
        result = results[which] = {k: [] for k in fast + batches}
        for row in rows:
            k = row["workload"]
            if k in batches:
                if row["round"] != len(result[k]) % 3 or row["batch"] != 128 or row["retranslations"] != 0:
                    raise ValueError("Invalid batch")
                value = row["jit_ms"]
            else:
                value = row["ns"]
            if not math.isfinite(value) or value <= 0:
                raise ValueError("Invalid timing")
            result[k].append(value)
    return results


def summary(results):
    for k in results["engine"]:
        a,b,c = (statistics.median(results[w][k]) for w in ("baseline","original","engine"))
        yield k, a,b,c,100*(c/a-1),100*(c/b-1)


if __name__ == "__main__":
    data = load(Path(sys.argv[1]), sys.argv[2], sys.argv[3])
    print("Workload,266,267,candidate,change_266_percent,change_267_percent")
    for k,a,b,c,x,y in summary(data):
        print(f"{k},{a:.6f},{b:.6f},{c:.6f},{x:+.2f},{y:+.2f}")
