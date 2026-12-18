"""Check all isolated pairs and report median elapsed and scheduled CPU times."""
import json
import math
import statistics
import sys
from pathlib import Path


def summarize(lines):
    names = ('bench_calls', 'bench_mem', 'bench_dispatch', 'bench_loop', 'bench_adjacent',
             'ram', 'load', 'fetch')
    samples = {}
    positions = {}
    for line in lines:
        r = json.loads(line)
        tree, workload, trial = r['tree'], r['workload'], r['trial']
        assert tree in ('previous', 'engine') and workload in names and trial in range(32)
        assert all(math.isfinite(r[k]) and r[k] > 0 for k in ('ns', 'thread_ns'))
        key = tree, workload, trial
        assert key not in samples
        assert positions.setdefault((tree, trial), r['position']) == r['position']
        samples[key] = r
    assert len(samples) == len(names) * 64
    assert sum(positions['previous',i] for i in range(32)) == 16
    assert all({positions['previous',i], positions['engine',i]} == {0,1} for i in range(32))
    for name in names:
        for key in ['ns', 'thread_ns']:
            a,b = [[samples[t,name,i][key] for i in range(32)] for t in ('previous', 'engine')]
            delta = [(y/x - 1) * 100 for x,y in zip(a,b)]
            print("Isolated", name, key, statistics.median(a), statistics.median(b),
                  statistics.median(delta), sum(v < 0 for v in delta))


if __name__ == '__main__':
    summarize(Path(sys.argv[1]).read_text().splitlines())
