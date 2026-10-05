#!/usr/bin/env python3
"""R2-verify: for every path R2 classed REGENERABLE or RUNTIME, list what the main checkout's
dirty copy (and CODEX's blob) holds that neither BASE nor THEIRS2 holds. Read-only."""
import json, subprocess, os, sys, collections, re
MAIN="/home/mischa/projects/PhysProof"
REFS={"BASE":"93871365e","OURS":"fa82c1040","THEIRS2":"39e63df19","CODEX":"d9a7e1e9b"}
ENV=dict(os.environ,GIT_OPTIONAL_LOCKS="0")
def blob(ref,p):
    r=subprocess.run(["git","-C",MAIN,"show",f"{REFS[ref]}:{p}"],capture_output=True,env=ENV)
    return r.stdout if r.returncode==0 else None
rows=[l.rstrip("\n").split("\t") for l in open("/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R2/TABLE.tsv")][1:]
paths=[(r[0],r[1]) for r in rows if r and (r[1].startswith("REGENERABLE") or r[1].startswith("RUNTIME"))]
def leaves(o,pre=()):
    if isinstance(o,dict):
        for k,v in o.items(): yield from leaves(v,pre+(str(k),))
    elif isinstance(o,list):
        for i,v in enumerate(o): yield from leaves(v,pre+("[]",))
    else:
        yield (pre,json.dumps(o,ensure_ascii=False))
def load(b):
    if b is None: return None
    try: return json.loads(b)
    except Exception:
        try: return [json.loads(l) for l in b.decode().splitlines() if l.strip()]
        except Exception: return ("RAW", b)
for p,cls in paths:
    B,O,T,C=(blob(r,p) for r in ("BASE","OURS","THEIRS2","CODEX"))
    f=os.path.join(MAIN,p)
    D=open(f,"rb").read() if os.path.isfile(f) else None
    st=os.stat(f) if os.path.isfile(f) else None
    import datetime
    mt=datetime.datetime.fromtimestamp(st.st_mtime).strftime("%m-%d %H:%M") if st else "-"
    flags=f"OURS==BASE {O==B} | MAIN==BASE {D==B} | MAIN==THEIRS2 {D==T} | CODEX==BASE {C==B} | CODEX==THEIRS2 {C==T} | main mtime {mt}"
    print(f"\n=== {p}  [{cls}]\n    {flags}")
    jb,jt,jd,jc=load(B),load(T),load(D),load(C)
    if any(isinstance(x,tuple) for x in (jb,jt,jd,jc)):
        print("    not JSON; raw: BASE",repr((B or b'')[:60]),"THEIRS2",repr((T or b'')[:60]),"MAIN",repr((D or b'')[:60]))
        continue
    known=set()
    for x in (jb,jt):
        if x is not None: known|=set(leaves(x))
    for nm,x,raw in (("MAIN",jd,D),("CODEX",jc,C)):
        if x is None or raw in (B,T): continue
        uniq=[l for l in leaves(x) if l not in known]
        byp=collections.Counter("/".join(l[0]) for l in uniq)
        print(f"    {nm}: {len(uniq)} leaf values held by neither BASE nor THEIRS2, at {len(byp)} key paths")
        for k,v in byp.most_common(14):
            ex=[l[1] for l in uniq if "/".join(l[0])==k][:2]
            print(f"       {v:6d} {k[:90]}   e.g. {str(ex)[:150]}")
    # top-level shape of THEIRS2 for history smell
    if isinstance(jt,dict):
        smell=[k for k in jt if re.search(r"hist|sessions|trend|series|log|prev|records|timeline|runs",k,re.I)]
        if smell: print("    THEIRS2 top-level keys that smell like history:",smell,{k:(len(jt[k]) if hasattr(jt[k],'__len__') else jt[k]) for k in smell})
