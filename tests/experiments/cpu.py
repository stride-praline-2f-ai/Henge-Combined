"""Time the upstream test binaries separately on a single ARM64 host."""
import csv, pathlib, resource, statistics, subprocess, sys, time

pins = {row['PR']:row for row in csv.DictReader(open('integration/review/combined230/pr-coverage.tsv'),delimiter='\t') if row['Repository']=='Leviidev/Henge'}
def run(*argv, cwd='upstream', output=False):
    return subprocess.run(argv, check=True, cwd=cwd, timeout=150, text=True,
                          stdout=subprocess.PIPE if output else None).stdout

def measure(ref, sha, pr):
    dest = pathlib.Path(ref).resolve()
    run('git','worktree','add','--quiet','--detach',str(dest),sha)
    assert run('git','rev-parse','HEAD',cwd=dest,output=True).strip() == sha
    tests = ['build/test_'+t for t in ('jit','mem','mmu','exc')]
    run('make','-j4',*tests,cwd=dest,output=True)
    if pr=='196' and ref.endswith('Head'):
        run('python3','tests/test_translation_race.py',cwd=dest)
    def sample():
        r = resource.getrusage(resource.RUSAGE_CHILDREN)
        return time.perf_counter(), r.ru_utime+r.ru_stime
    for test in tests:
        run(test,cwd=dest)
        timings = []
        for i in range(5):
            before = sample()
            run(test,cwd=dest,output=True)
            timings.append([(x-y)*1000 for x,y in zip(sample(),before)])
        print('BENCH',ref,sha,test,'median ms wall/cpu',*[round(statistics.median(items),3) for items in zip(*timings)],flush=True)
failures=[]
for pr in ('157','186','196','218','250'):
    for kind in ('Base','Head'):
        try:
            measure(pr+kind,pins[pr][kind],pr)
        except Exception as e:
            failures.append((pr,kind,str(e)))
if failures:
    sys.exit(str(failures))
