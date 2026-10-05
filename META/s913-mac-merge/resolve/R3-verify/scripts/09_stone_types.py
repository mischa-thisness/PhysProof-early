#!/usr/bin/env python3
"""Extract the statement (signature up to ':=' / end) of stones_theorem_bijection_nontrivial_axiom
at several revisions and compare, whitespace-normalised."""
import subprocess,re,sys
REPO='/home/mischa/projects/PhysProof'
WT='/home/mischa/projects/.physproof-merge-s913'
F='PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean'
NAME='stones_theorem_bijection_nontrivial_axiom'
def get(ref):
    if ref=='WORKTREE': return open(WT+'/'+F,encoding='utf-8').read()
    return subprocess.check_output(['git','-C',REPO,'show',f'{ref}:{F}']).decode()
def decl(src):
    lines=src.split('\n')
    for i,l in enumerate(lines):
        m=re.match(r'^(axiom|theorem|lemma)\s+'+NAME+r'\b',l)
        if m:
            kind=m.group(1)
            # collect until a line that contains ':= by' / ':=' at end (theorem) or blank line (axiom)
            j=i;buf=[]
            while j<len(lines):
                buf.append(lines[j])
                if kind!='axiom' and re.search(r':=\s*(by)?\s*$',lines[j]): break
                if kind=='axiom' and lines[j].strip()=='' : break
                j+=1
            body=[]
            if kind!='axiom':
                k=j+1
                while k<len(lines) and lines[k].strip()!='':
                    body.append(lines[k]);k+=1
            stmt='\n'.join(buf)
            stmt=re.sub(r'^(axiom|theorem|lemma)\s+','',stmt)
            stmt=re.sub(r':=\s*(by)?\s*$','',stmt.rstrip())
            return kind,i+1,' '.join(stmt.split()),'\n'.join(body)
    return None
res={}
for ref in ['93871365e','b17079352^','b17079352','fa82c1040','3af4a3c40^','68b72f3cb','3af4a3c40','39e63df19','WORKTREE']:
    d=decl(get(ref)); res[ref]=d
    print(f'--- {ref}: kind={d[0]} line={d[1]}\n    stmt: {d[2]}\n    body: {d[3]!r}')
base=res['93871365e'][2]
print()
for ref,d in res.items():
    print(ref,'statement == BASE axiom statement:',d[2]==base)
print('worktree body == b17079352 body:',res['WORKTREE'][3]==res['b17079352'][3])
print('worktree body == 3af4a3c40 body:',res['WORKTREE'][3]==res['3af4a3c40'][3])
