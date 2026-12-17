#!/usr/bin/env python3
"""Compare wall and scheduled CPU time for the same three RAM workloads."""
import json
import math
import statistics
import sys
from pathlib import Path

directory = Path(sys.argv[1])
if (directory/"revisions.txt").read_bytes() != Path(sys.argv[2]).read_bytes():
    raise ValueError("Measurements from different source revisions")
series = {}
for name in ("baseline", "original", "engine"):
    data = [json.loads(s) for s in (directory / (name+".jsonl")).read_text().splitlines() if s.startswith("{")]
    if [row["workload"] for row in data] != ["ram","load","fetch"]*24:
        raise ValueError("Missing trials or incorrect order")
    series[name] = data
print("Clock,workload,266,267,candidate,change_266_percent,change_267_percent")
for key in ("ns","thread_ns"):
    for workload in ("ram","load","fetch"):
        values = [[row[key] for row in data if row["workload"]==workload] for data in series.values()]
        if not all(math.isfinite(v) and v>0 for series_values in values for v in series_values):
            raise ValueError("Invalid timing")
        a,b,c = [statistics.median(seq) for seq in values]
        print(f"{key},{workload},{a:.5f},{b:.5f},{c:.5f},{100*(c/a-1):+.2f},{100*(c/b-1):+.2f}")
