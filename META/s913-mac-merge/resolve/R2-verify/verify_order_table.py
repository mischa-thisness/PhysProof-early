#!/usr/bin/env python3
"""R2-verify: (a) relative order of every input's records is preserved in MERGED;
(b) TABLE.tsv blob ids / dirty flags; (c) dry-run tree blob copies equal the stated blobs. Read-only."""
import json, subprocess, os, sys, hashlib
MAIN="/home/mischa/projects/PhysProof"
V=os.path.dirname(os.path.abspath(__file__)); DR=os.path.join(V,"dryrun")
REFS={"BASE":"93871365e","OURS":"fa82c1040","THEIRS2":"39e63df19","CODEX":"d9a7e1e9b"}
ENV=dict(os.environ,GIT_OPTIONAL_LOCKS="0")
def git(*a):
    r=subprocess.run(["git","-C",MAIN,*a],capture_output=True,env=ENV); return r.returncode,r.stdout
def blob(ref,p):
    rc,o=git("show",f"{REFS[ref]}:{p}"); return o if rc==0 else None
def is_subseq(a,b):
    it=iter(b); return all(x in it for x in a)
def cj(o): return json.dumps(o,sort_keys=True)
print("## (a) order preservation")
p=".retrospective.json"
M=[cj(s) for s in json.load(open(os.path.join(DR,"tree",p)))["sessions"]]
for nm in ("BASE","THEIRS2","CODEX"):
    X=[cj(s) for s in json.loads(blob(nm,p))["sessions"]]
    print(f"  {p}: {nm} sequence is a subsequence of MERGED: {is_subseq(X,M)}")
X=[cj(s) for s in json.load(open(os.path.join(MAIN,p)))["sessions"]]
print(f"  {p}: MAIN sequence is a subsequence of MERGED: {is_subseq(X,M)}")
print("    THEIRS2 key order tail:",[s["session"] for s in json.loads(blob("THEIRS2",p))["sessions"]][-12:])
print("    MERGED  key order tail:",[json.loads(s)["session"] for s in M][-12:])
p=".proof-metrics-db"
M=[cj(s) for s in json.load(open(os.path.join(DR,"tree",p)))]
for nm in ("BASE","THEIRS2","CODEX"):
    X=[cj(s) for s in json.loads(blob(nm,p))]
    print(f"  {p}: {nm} sequence is a subsequence of MERGED: {is_subseq(X,M)}")
X=[cj(s) for s in json.load(open(os.path.join(MAIN,p)))]
print(f"  {p}: MAIN sequence is a subsequence of MERGED: {is_subseq(X,M)}")
p=".proof-kind-history.jsonl"
Ml=[l for l in open(os.path.join(DR,"tree",p),"rb").read().split(b"\n") if l.strip()]
Mk=[str(json.loads(l)["session"]) for l in Ml]
for nm in ("BASE","THEIRS2","CODEX"):
    X=[str(json.loads(l)["session"]) for l in blob(nm,p).split(b"\n") if l.strip()]
    print(f"  {p}: {nm} key sequence is a subsequence of MERGED keys: {is_subseq(X,Mk)}")
p=".process-experiments.jsonl"
Mk=[json.loads(l)["id"] for l in open(os.path.join(DR,"tree",p),"rb").read().split(b"\n") if l.strip()]
for nm in ("BASE","OURS","THEIRS2"):
    X=[json.loads(l)["id"] for l in blob(nm,p).split(b"\n") if l.strip()]
    print(f"  {p}: {nm} id sequence is a subsequence of MERGED ids: {is_subseq(X,Mk)}")
p=".sorry-db"
M=json.load(open(os.path.join(DR,"tree",p))); T=json.loads(blob("THEIRS2",p))
print(f"  {p}: MERGED sorrys key order == THEIRS2's: {[(s['file'],s['name']) for s in M['sorrys']]==[(s['file'],s['name']) for s in T['sorrys']]}")
# byte-level: how many lines of merged .sorry-db differ from THEIRS2
a=open(os.path.join(DR,"tree",p),"rb").read().split(b"\n"); b=blob("THEIRS2",p).split(b"\n")
print(f"  {p}: MERGED vs THEIRS2 text: {len(a)} vs {len(b)} lines; differing lines (if equal count): {sum(1 for x,y in zip(a,b) if x!=y) if len(a)==len(b) else 'n/a'}")
import difflib
d=[l for l in difflib.unified_diff([x.decode() for x in b],[x.decode() for x in a],lineterm="",n=0) if not l.startswith(("---","+++","@@"))]
print("    diff lines:",d[:12])
for p in (".retrospective.json",".proof-metrics-db"):
    a=open(os.path.join(DR,"tree",p),"rb").read(); t=blob("THEIRS2",p)
    print(f"  {p}: MERGED ends with newline {a.endswith(b'\\n')}, THEIRS2 ends with newline {t.endswith(b'\\n')}; indent sample MERGED {a[:40]!r} THEIRS2 {t[:40]!r}")

print("\n## (b) TABLE.tsv blob ids and dirty flags")
rows=[l.rstrip("\n").split("\t") for l in open(os.path.join(V,"..","R2","TABLE.tsv"))][1:]
rc,dirty=git("diff","--name-only","HEAD"); dirty=set(dirty.decode().split())
bad=0
for r in rows:
    if not r or not r[0]: continue
    p=r[0]; ids=r[2].split(" (")[0].split(" / "); flag=r[2].split("(")[-1].rstrip(")")
    exp=[]
    for nm in ("BASE","OURS","THEIRS2","CODEX"):
        rc,o=git("rev-parse","--verify","-q",f"{REFS[nm]}:{p}")
        exp.append(o.decode().strip()[:10] if rc==0 else "-")
    f=os.path.join(MAIN,p)
    if os.path.isfile(f):
        rc,o=git("hash-object","--no-filters",f); mh=o.decode().strip()[:10]
    else: mh="-"
    exp.append(mh)
    ok_ids = ids[:4]==exp[:4]
    ok_flag = (flag=="DIRTY")==(p in dirty)
    # main hash may legitimately differ for daemon-written runtime files and the activity log
    main_same = ids[4]==exp[4]
    if not ok_ids or not ok_flag or not main_same:
        bad+= (not ok_ids) or (not ok_flag)
        print(f"  {p}: ids_ok={ok_ids} flag_ok={ok_flag} main_hash_same_as_table={main_same}  table={ids} now={exp} flag={flag} dirty_now={p in dirty}")
print(f"  rows with wrong committed blob ids or wrong dirty flag: {bad} of {len(rows)}")

print("\n## (c) dry-run tree (--full-tree) vs the blob each rule names (from MANIFEST.tsv)")
man=[l.rstrip("\n").split("\t") for l in open(os.path.join(DR,"MANIFEST.tsv"))][1:]
nbad=0; n=0
for m in man:
    p,rule=m[0],m[1]
    if rule.startswith("NOT R2") or rule=="BUILT": continue
    ref="OURS" if rule.startswith("OURS") else "THEIRS2"
    want=blob(ref,p); got=open(os.path.join(DR,"tree",p),"rb").read()
    n+=1
    if want!=got or hashlib.sha256(got).hexdigest()!=m[4]:
        nbad+=1; print("  MISMATCH",p,rule)
print(f"  blob-copy paths checked: {n}; mismatches: {nbad}")
# worktree current state for every planned path
print("\n## (d) merge worktree's current file vs dry-run merged content")
WT="/home/mischa/projects/.physproof-merge-s913"
diff=[]
for m in man:
    p=m[0]
    if m[1].startswith("NOT R2"): continue
    f=os.path.join(WT,p); g=os.path.join(DR,"tree",p)
    a=open(f,"rb").read() if os.path.isfile(f) else None
    if a!=open(g,"rb").read(): diff.append(p)
print("  differ now:",diff)
