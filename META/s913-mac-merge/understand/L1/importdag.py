#!/usr/bin/env python3
"""Import DAG among the L1 modules at a git ref, plus a hybrid-tree cycle check.
Usage: importdag.py REF [OVERRIDE_MODULE=REF ...]
  each override takes that module's file from another ref (the hybrid tree)."""
import subprocess, sys, re
REPO="/home/mischa/projects/PhysProof"
ref=sys.argv[1]
over=dict(a.split("=") for a in sys.argv[2:])
P="PhysProof.Analysis.UnboundedOperator."
SIX=[P+m for m in ["BorelGradeUnbounded","BorelGradeCalculus","DiagonalRepresents","StonesTheorem","BorelSpectralSupport","SpectralTheorem"]]
cache={}
def imports(mod):
    if mod in cache: return cache[mod]
    r=over.get(mod.split(".")[-1], ref)
    path=mod.replace(".","/")+".lean"
    p=subprocess.run(["git","-C",REPO,"show",f"{r}:{path}"],capture_output=True,text=True)
    if p.returncode!=0:
        cache[mod]=None; return None
    out=[]
    for ln in p.stdout.split("\n"):
        m=re.match(r"^(?:public\s+)?import\s+(\S+)",ln)
        if m and m.group(1).startswith("PhysProof"): out.append(m.group(1))
    cache[mod]=out; return out
def reach(src):
    seen={}; stack=[(src,[src])]
    while stack:
        m,path=stack.pop()
        for i in (imports(m) or []):
            if i not in seen:
                seen[i]=path+[i]; stack.append((i,path+[i]))
    return seen
print(f"# ref={ref} overrides={over}")
for m in SIX:
    im=imports(m)
    if im is None: print(f"{m.split('.')[-1]}: ABSENT"); continue
    print(f"{m.split('.')[-1]}: direct PhysProof imports = {[i.replace(P,'') for i in im]}")
print("# reachability among the six (A -> B means A transitively imports B), with one witness path")
cyc=False
for a in SIX:
    if imports(a) is None: continue
    r=reach(a)
    for b in SIX:
        if b in r:
            print(f"  {a.split('.')[-1]} -> {b.split('.')[-1]}   via {' > '.join(x.split('.')[-1] for x in r[b])}")
            if a==b: cyc=True
print("CYCLE" if cyc else "ACYCLIC (among the six)")
