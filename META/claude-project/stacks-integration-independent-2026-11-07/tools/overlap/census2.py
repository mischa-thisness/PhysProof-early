import os, re, sys, json
W = sys.argv[1]
root = os.path.join(W, 'PhysProof')
files = []
for dp, dn, fn in os.walk(root):
    for f in fn:
        if f.endswith('.lean') and not f.startswith('StacksCore'):
            files.append(os.path.join(dp, f))
def strip_comments(t):
    out=[];i=0;depth=0;n=len(t)
    while i<n:
        if t.startswith('/-',i):
            depth+=1;i+=2;continue
        if depth>0 and t.startswith('-/',i):
            depth-=1;i+=2;continue
        if depth>0:
            if t[i]=='\n': out.append('\n')
            i+=1;continue
        if t.startswith('--',i):
            j=t.find('\n',i); i=n if j<0 else j; continue
        out.append(t[i]);i+=1
    return ''.join(out)
imports={}
for p in files:
    t=open(p,encoding='utf-8',errors='replace').read()
    s=strip_comments(t)
    mods=[]
    for line in s.split('\n'):
        st=line.strip()
        if not st: continue
        m=re.match(r'^(?:public\s+)?(?:meta\s+)?import\s+(.*)$',st)
        if m: mods+=m.group(1).split(); continue
        if st in ('module','prelude') or st.startswith('module'): continue
        break
    imports[os.path.relpath(p,W)]=mods
json.dump({'total':len(files),'imports':imports},open(sys.argv[2],'w'),indent=1)
def has(pre):
    return sorted(f for f,ms in imports.items() if any(m==pre or m.startswith(pre+'.') for m in ms))
print('total',len(files))
print('any Mathlib', len(has('Mathlib')), ' whole `import Mathlib`', sum(1 for ms in imports.values() if 'Mathlib' in ms))
print('no Mathlib import (PhysProof-only or none)', sum(1 for ms in imports.values() if not any(m=='Mathlib' or m.startswith('Mathlib.') for m in ms)))
for pre in ['Mathlib.AlgebraicGeometry','Mathlib.CategoryTheory.Sites','Mathlib.CategoryTheory.Sheaf','Mathlib.CategoryTheory.Abelian','Mathlib.CategoryTheory.Monoidal','Mathlib.CategoryTheory.Limits','Mathlib.CategoryTheory','Mathlib.Topology.Sheaves','Mathlib.Algebra.Homology','Mathlib.Algebra.Category','Mathlib.AlgebraicTopology','Mathlib.RingTheory','Mathlib.RepresentationTheory','Mathlib.FieldTheory','Mathlib.NumberTheory','Mathlib.GroupTheory','Mathlib.LinearAlgebra','Mathlib.Algebra.Lie','Mathlib.Algebra','Mathlib.Geometry.Manifold','Mathlib.Analysis','Mathlib.MeasureTheory','Mathlib.Probability','Mathlib.Topology','Mathlib.Data','Mathlib.Tactic','Mathlib.Order','Mathlib.Combinatorics','Mathlib.Logic','Mathlib.Computability','Mathlib.InformationTheory','Mathlib.ModelTheory','Mathlib.SetTheory']:
    h=has(pre); print(f'{pre:36s} {len(h):4d}', ' '.join(h) if len(h)<=10 else '')
