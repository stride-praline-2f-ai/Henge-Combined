"""Usage: python3 inventory.py BLK_GIT DREAM_GIT COMBINED_ENGINE_GIT API_DIR
Run from the report directory with the pins available locally. PR heads under refs/analysis/pr/.
API_DIR contains paginated gh api responses wrapped in a JSON array, and the four downloaded IPAs.
"""
from pathlib import Path
import sys,subprocess,json,zipfile,plistlib,hashlib,csv
b,d,c,a=map(Path,sys.argv[1:])
def git(r,*args):
    return subprocess.check_output(['git','-C',r,*args],text=True).strip()
def pages(owner,key,field=None):
    raw=json.loads(next(a.glob(f'{owner}-{key}*.json')).read_text())
    return [row for page in raw for row in (page[field] if field else page)]
def out(name,columns,rows):
    with open(name+'.tsv','w') as f:
        w=csv.writer(f,delimiter='\t',lineterminator='\n')
        w.writerow(columns.split())
        w.writerows(rows)
refs={'combined':(c,'75f050accbf6'),'blk':(b,'9b585f8f8f31'),'dream':(d,'6082c3ece9bd'),'backup':(d,'b7c33a393e60')}
releases=[]
for r in reversed(pages('JacobSalih','releases')):
    tag=r['tag_name']
    refs[tag]=(d,tag)
    for asset in r['assets']:
        path=a/asset['name']
        digest='sha256:'+hashlib.sha256(path.read_bytes()).hexdigest()
        assert digest==asset['digest'] and path.stat().st_size==asset['size']
        with zipfile.ZipFile(path) as z:
            assert z.testzip() is None
            pl,helper=[plistlib.loads(z.read('Payload/Henge.app/'+s+'Info.plist')) for s in ('','PlugIns/HengeJITHelper.appex/')]
            assert pl['CFBundleVersion']==helper['CFBundleVersion']
            pin=git(d,'rev-parse',pl['HengeBuildCommit'])
            assert git(d,'rev-list','--count',pin)==pl['CFBundleVersion']
            refs['ipa'+pl['CFBundleVersion']]=(d,pin)
            releases.append([tag,r['published_at'],git(d,'rev-parse',tag),pin,pl['CFBundleVersion'],pl['DTSDKName'],git(d,'rev-list','--count',tag+'..'+pin),len(git(d,'diff','--name-only',tag,pin).splitlines()),asset['size'],digest])
    if not r['assets']: releases.append([tag,r['published_at'],git(d,'rev-parse',tag)]+['-']*7)
out('releases','tag date tag_commit embedded_commit build SDK ahead changed_paths bytes digest',releases)
for o,r in [('BlkDev9',b),('JacobSalih',d)]:
    for pr in pages(o,'pulls'): refs['pr'+str(pr['number'])]=(r,pr['head']['sha'])
refs['freebuff']=(b,'16459842ce5e')
trees={}
history={}
for name,(r,pin) in refs.items():
    trees[name]={p:k.split()[2] for k,p in (row.split('\t',1) for row in git(r,'-c','core.quotepath=false','ls-tree','-r',pin).splitlines())}
    for row in git(r,'log','--format=%H%x09%cs%x09%s',pin).splitlines():
        key,dt,title=row.split('\t',2)
        history.setdefault(key,[dt,title,[]])[-1].append(name)
def match(x,y):
    return sum(trees[y].get(path)==oid for path,oid in trees[x].items())
out('pins','ref revision tree commits files same_as_230 same_as_blk same_as_dream',
    ([n,git(r,'rev-parse',p),git(r,'rev-parse',p+'^{tree}'),git(r,'rev-list','--count',p),len(trees[n]),match(n,'combined'),match(n,'blk'),match(n,'dream')] for n,(r,p) in refs.items()))
out('history','commit date subject refs',([k,dt,title,','.join(names)] for k,(dt,title,names) in sorted(history.items(),key=lambda kv:kv[1][0])))
allpaths=sorted(set().union(*trees.values()))
out('paths','path '+' '.join(refs),([path]+[t.get(path,'-')[:12] for t in trees.values()] for path in allpaths))
out('runs','owner run id SHA created result workflow',([o,r['run_number'],r['id'],r['head_sha'],r['created_at'],r['conclusion'] or r['status'],r['name']] for o in ('BlkDev9','JacobSalih') for r in pages(o,'runs','workflow_runs')))
out('issues','owner number type status title url',([o,i['number'],'PR' if 'pull_request' in i else 'issue',i['state'],i['title'],i['html_url']] for o in ('BlkDev9','JacobSalih') for i in pages(o,'issues')))
print(len(history),'distinct commits,',len(allpaths),'paths')
