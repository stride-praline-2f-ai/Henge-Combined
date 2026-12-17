"""Reconcile earlier reviews with the released engine. Requires complete Git histories.
Run in review/combined230, passing Combined engine, Leviidev, BlkDev9, iDream,
previous wrapper and reconstructed build 129 Git directories in that order.
Reads remote refs without modifying any checkout. Fails on changed pins.
"""
from pathlib import Path
import csv, sys, subprocess
c,l,b,d,p,old=map(Path,sys.argv[1:])
def git(r,*args):
    return subprocess.check_output(['git','-C',str(r),*args],text=True).strip()
def records(path):
    with open(path) as f: return list(csv.DictReader(f,delimiter='\t'))
def save(name,header,rows):
    with open(name+'.tsv','w') as f:
        out=csv.writer(f,delimiter='\t',lineterminator='\n')
        out.writerow(header.split())
        out.writerows(rows)
pins={r['ref']:r['revision'] for r in records('pins.tsv')}
expected=Path('../../release/idream.tsv').read_text().split()[2]
sources={'Leviidev/Henge':l,'BlkDev9/Henge':b,'JacobSalih/iDream':d,'stride-praline-2f-ai/henge-':p}
heads={}
branch=[]
for repo,local in sources.items():
    refs=git(local,'ls-remote','origin','refs/heads/*','refs/pull/*/head')
    for item in refs.splitlines():
        sha,ref=item.split()
        if ref.startswith('refs/pull/'):
            heads[repo,int(ref.split('/')[2])]=sha
        else:
            branch.append([repo,ref[11:],sha])
            git(local,'cat-file','-e',sha+'^{tree}')
versions={(repo,n):sha for repo,n,sha in branch}
assert versions['BlkDev9/Henge','main']==pins['blk']
assert versions['JacobSalih/iDream','main']==pins['dream']
assert versions['stride-praline-2f-ai/henge-','fix/build129-screen-engine'].startswith('99de4724')
assert git(c,'rev-parse',pins['combined']+'^{tree}')==expected
tree129='f2bef85405a3e57dabd71a295a8d364c2bf7f6d0'
def tree(r,sha):
    return {name:attrs.split()[2] for attrs,name in (x.split('\t',1) for x in git(r,'-c','core.quotepath=false','ls-tree','-r',sha).splitlines())}
trees={'Combined230':tree(c,expected),'Leviidev':tree(l,versions['Leviidev/Henge','main']),'BlkDev9':tree(b,pins['blk']),'iDream':tree(d,pins['dream']),'tag004':tree(d,pins['v0.0.4']),'Build129':tree(old,tree129)}
base=trees['Combined230']
paths=sorted(set().union(*trees.values()))
save('engines','Path '+' '.join(trees),([x]+[t.get(x,'-') for t in trees.values()] for x in paths))
save('branches-live','Repository Branch Revision',branch)
for name,t in trees.items(): print(name,len(t),sum(base.get(x)==k for x,k in t.items()))
groups={
'JIT and memory':'78 80 81 132 134 145 150 157 175 177 186 196 218 243 250',
'Graphics':'5 92 94 111 112 117 133 137 143 152 161 165 172 173 187 188 200 207 213 241 242 244 246',
'Display and geometry':'1 6 82 87 93 103 105 106 108 109 123 135 136 154 155 156 179 182 190 201 215 216 240',
'Input and sound':'4 14 32 33 35 54 63 72 79 90 98 114 138 151 167 170 180 181 191 202 208 209 217 236',
'Session and pressure':'50 121 169 171 183 197 198 211 214',
'Install, storage and recovery':'8 31 39 60 61 73 115 127 139 141 142 144 178 199',
'JIT attachment':'2 3 29 46 52 128 130 140 146 147 148 149 153 166 189 192',
'Network and sharing':'74 76 77 85 86 88 91 99 100 176 203 239',
'Identity and device tree':'107 110 174 205 232 247 248',
'Application compatibility':'51 126 129 206 219',
'Tools and research':'7 27 36 68 168 193 204 230 249',
'Separate platforms and accessories':'83 84 224 227 229 234 238'}
topic={int(n):k for k,s in groups.items() for n in s.split()}
rows=[]
for r in records('../prs.tsv'):
    repo=r['Repository']
    num=int(r['PR'])
    head=heads.pop((repo,num))
    where=sources[repo]
    before=r['Compared from']
    if head!=r['Head']:
        assert repo=='Leviidev/Henge' and num==240 and head.startswith('0f2b114d')
        before=git(l,'merge-base',versions[repo,'main'],head)
    changed=git(where,'diff','--no-renames','--name-only',before,head).splitlines()
    t=tree(where,head)
    match=sum(x in t and t[x]==base.get(x) for x in changed)
    different=sum(x in t and x in base and t[x]!=base[x] for x in changed)
    missing=sum(x in t and x not in base for x in changed)
    removed=sum(x not in t for x in changed)
    assert len(changed)==match+different+missing+removed
    case=topic[num] if where==l else ('Fork history' if where==b else 'Previous project')
    rows.append([repo,num,case,head,before,len(changed),match,different,missing,removed,r['Title']])
assert not heads, heads
save('pr-coverage','Repository PR Topic Head Base Changed Identical Different AbsentIn230 DeletedByPR Title',rows)
print(len(paths),'paths',len(rows),'PRs',len(branch),'branches')
