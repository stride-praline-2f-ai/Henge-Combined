"""Replay only the two admission decisions against real concurrent cache writes.
Run with Python 3 and a TSAN-capable C compiler, passing the reconstructed 274 checkout.
"""
from pathlib import Path
import os
import subprocess as sp
import sys
import tempfile

engine = Path(sys.argv[1]).resolve()
before = '9c72be365e6f1b52b70e2694209d11e78c5f0dce'
after = '92eae20b1973b12ab884d8d3c48e7211deace261'


def source(commit, name):
    return sp.check_output(['git', '-C', engine, 'show', commit + ':' + name], text=True)


with tempfile.TemporaryDirectory() as work:
    root = Path(work)
    for revision in [before, after]:
        for name in ['trans_cache.c', 'trans_cache.h']:
            (root / name).write_text(source(revision, 'core/' + name))
        fixture = source(after, 'tests/test_trans_cache.c')
        if revision == before:
            # Extract the original full-table and warm-arena guards verbatim.
            src = source(revision, 'core/translate.c').split('static void record_plan(')[1]
            guards = [s for s in src.splitlines() if 'if (!b->ninsns || (c->count' in s
                      or 'if (c->warm && c->arena_len' in s]
            assert len(guards) == 2
            old = """
static int hv_trans_cache_should_record(HvTransCache *c, uint64_t va, uint64_t pa, uint32_t flags) {
    HvTransCacheEntry key = { .va = va, .pa = pa, .flags = flags, .ninsns = 1 };
    HvTransCacheEntry *b = &key;
""" + '\n'.join(guards).replace('return;', 'return 0;') + """
    return 1;
}
"""
            fixture = fixture.replace('static void *offer_plans(', old + 'static void *offer_plans(')
        (root / 'check.c').write_text(fixture)
        sp.run([os.environ.get('CC','cc'), '-O1', '-g', '-pthread', '-fsanitize=thread',
                'check.c', 'trans_cache.c', '-o', 'probe'], cwd=root, check=True)
        run = sp.run(['./probe'], cwd=root, capture_output=True, text=True,
                     env=dict(os.environ, TSAN_OPTIONS='halt_on_error=1'))
        print(revision, run.returncode, flush=True)
        print(run.stdout, run.stderr, flush=True)
        if revision == before:
            assert run.returncode != 0 and 'ThreadSanitizer: data race' in run.stderr
            assert 'offer_plans' in run.stderr and 'add_plan' in run.stderr
        else:
            assert run.returncode == 0 and 'trans_cache: 0 failures' in run.stdout + run.stderr
