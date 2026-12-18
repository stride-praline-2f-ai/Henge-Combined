"""Validate a balanced, no-reset CPU comparison and report all its medians."""
import collections
import itertools
import json
import math
import statistics
import sys
from pathlib import Path


def validate(path, engine, tree):
    pins = {'engine': engine, 'previous': '9c72be365e6f1b52b70e2694209d11e78c5f0dce',
            'dream': 'f73fd3866d84d6dce0026631c7f61d0cb330c62d',
            'blk': 'aa9d3247298bebae1d13744bfecc2d67e857a6db'}
    refs = [line.split() for line in (path / 'revisions.txt').read_text().splitlines()]
    assert len(refs) == 4 and {k: rev for k, rev, _ in refs} == pins
    trees = {k: sha for k, _, sha in refs}
    assert trees['engine'] == tree and trees['previous'] == '3ad9564c3c5edd502acd98f48824dda1c63b370b'
    names = ['bench_calls','bench_mem','bench_dispatch','bench_loop','bench_adjacent','ram','load','fetch']
    records = collections.defaultdict(list)
    order = {}
    for line in (path / 'samples.jsonl').read_text().splitlines():
        r = json.loads(line)
        key, name = r['tree'], r['workload']
        assert key in pins and name in names
        slot = r['trial'], r['position']
        assert slot[0] in range(24) and slot[1] in range(4)
        assert order.setdefault(slot, key) == key
        assert all(math.isfinite(r[k]) and r[k] > 0 for k in ('ns', 'thread_ns'))
        if name.startswith('bench_'):
            assert r['words'] > 0
        records[key, name].append(r)
    assert {tuple(order[i,j] for j in range(4)) for i in range(24)} == set(itertools.permutations(pins))
    for name in names:
        for key in pins:
            rows = records[key, name]
            assert sorted(r['trial'] for r in rows) == list(range(24))
            print('Warm', key, name, *(round(statistics.median(r.get(k,0) for r in rows),5)
                                       for k in ('ns', 'thread_ns','words')))


if __name__ == '__main__':
    validate(Path(sys.argv[1]), *sys.argv[2:])
