"""Compile the isolated GPU retry patch against the pinned Combined and fork channels."""
from pathlib import Path
from subprocess import check_output, run
import sys
from tempfile import TemporaryDirectory

here = Path(__file__).resolve().parent
combined, fork = sys.argv[1:]
for repo, rev in [(combined, '59375e8268ca154a52654a07173c31686e600284'),
                  (fork, '596731792b88c268c86205c5221893001afc9320')]:
    with TemporaryDirectory() as tmp:
        work = Path(tmp)
        path = 'devices/pvg_lite.c'
        (work/'devices').mkdir()
        (work/path).write_bytes(check_output(['git', '-C', repo, 'show', f'{rev}:{path}']))
        run(['git', 'apply', here/'command-retry.patch'], cwd=work, check=True)
        source = (work/path).read_text()
        with (work/'channel.inc').open('w') as out:
            for mark in ('static void ring_read(', 'static void do_channel(', 'void hv_pvg_lite_poll('):
                start = source.index(mark)
                print(source[start:source.index('\n}', start)+2], file=out)
        run(['cc', '-std=c11', '-O1', '-Wall', '-Wextra', '-Werror', '-I', tmp,
             '-fsanitize=address,undefined', '-fno-sanitize-recover=all', '-no-pie',
             here/'command.c', '-o', work/'test'], check=True)
        run([work/'test'], check=True, timeout=10)
