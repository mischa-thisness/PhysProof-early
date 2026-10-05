#!/usr/bin/env python3
"""R2-verify: static scan of the 22 generators on R2's exception list (REGENERATE.md) and the local
modules they import (transitively). Reads the merge worktree's scripts/ only. Runs nothing."""
import re, os, sys, ast
WT="/home/mischa/projects/.physproof-merge-s913"
S=os.path.join(WT,"scripts")
GEN=["sorry-scan.sh","scan-references.py","audit-scan.sh","detect-axiom-discharge.py","detect-conditional-form.py",
"detect-exfalso-vacuous.py","detect-unused-hypothesis.py","detect-conclusion-defeq-axiom.py","detect-construction-tautology.py",
"detect-degenerate-witness.py","detect-dimensional-inconsistency.py","detect-totalised-operator-axiom.py",
"detect-allsets-quantification.py","axiom-stratification.py","axiom-dependency-matrix.py","export-module-import-graph.py",
"extract-sketches.py","validate-statements.py","triage-statements.py","mathlib-gaps.py","effort-check.py","extract-experiment-benchmark.py"]
PROC=re.compile(r"\bsubprocess\b|os\.system|os\.popen|\bPopen\b|os\.exec[lv]|os\.spawn|\bpty\b|\bpexpect\b|asyncio\.create_subprocess|\bcommands\.|\bshlex\b|multiprocessing|ProcessPoolExecutor|\bexec\(|\beval\(|__import__|importlib|runpy")
NET=re.compile(r"\burllib\b|\brequests\b|http\.client|\bhttplib\b|\bsocket\b|\bsmtplib\b|\bftplib\b|\bxmlrpc\b|\bwebbrowser\b|\bcurl\b|\bwget\b|\bssh\b|\bscp\b|\brsync\b|\bnc\b|aiohttp|httpx|websocket")
PUB=re.compile(r"emit\.sh|emit-|\bemit\b|push-dashboard|\bdeploy\b|wrangler|\bsync-|\blake\b|\blean\b --|lake env|\bgit\b|rev-parse|git-common-dir|proposal-queue")
WRITE=re.compile(r"open\([^)]*['\"][wax]b?\+?['\"]|\.write_text\(|\.write_bytes\(|os\.replace\(|os\.rename\(|shutil\.(copy|move|rmtree)|os\.remove\(|os\.unlink\(|\.unlink\(|os\.makedirs\(|\.mkdir\(|json\.dump\(|write_json\(|tempfile|mkstemp|NamedTemporaryFile|\.touch\(")
def local_imports(path):
    src=open(path,encoding="utf-8",errors="replace").read()
    mods=set()
    if path.endswith(".py"):
        try:
            t=ast.parse(src)
            for n in ast.walk(t):
                if isinstance(n,ast.Import):
                    for a in n.names: mods.add(a.name.split(".")[0])
                elif isinstance(n,ast.ImportFrom) and n.module: mods.add(n.module.split(".")[0])
        except SyntaxError as e:
            print("   !! syntax error parsing",path,e)
    else:
        # shell: embedded python heredocs: crude import grep
        for m in re.finditer(r"^\s*(?:from\s+([A-Za-z_][\w]*)\s+import|import\s+([A-Za-z_][\w, ]*))",src,re.M):
            for x in (m.group(1) or m.group(2)).split(","): mods.add(x.strip().split(" ")[0].split(".")[0])
    return src, sorted(m for m in mods if os.path.isfile(os.path.join(S,m+".py")))
def scan(path, indent="  "):
    src=open(path,encoding="utf-8",errors="replace").read()
    out=[]
    for i,l in enumerate(src.split("\n"),1):
        ls=l.strip()
        tags=[]
        if PROC.search(l): tags.append("PROC")
        if NET.search(l): tags.append("NET")
        if PUB.search(l): tags.append("PUB")
        if WRITE.search(l): tags.append("WRITE")
        if tags:
            out.append((i,"+".join(tags),ls[:170], ls.startswith("#")))
    return out
seen={}
for g in GEN:
    p=os.path.join(S,g)
    if not os.path.isfile(p):
        print(f"\n##### {g}: MISSING in worktree"); continue
    src,imps=local_imports(p)
    # transitive closure
    todo=list(imps); clos=[]
    while todo:
        m=todo.pop()
        if m in clos: continue
        clos.append(m)
        _,sub=local_imports(os.path.join(S,m+".py"))
        todo+= [x for x in sub if x not in clos]
    print(f"\n##### {g}  ({src.count(chr(10))} lines)  local imports (transitive): {sorted(clos)}")
    for (i,t,l,c) in scan(p):
        print(f"   {i:5d} {t:14s} {'#c ' if c else '   '}{l}")
    for m in sorted(clos):
        seen.setdefault(m,[]).append(g)
print("\n\n================ imported local modules ================")
for m in sorted(seen):
    p=os.path.join(S,m+".py")
    print(f"\n##### {m}.py ({open(p,errors='replace').read().count(chr(10))} lines) imported by {seen[m]}")
    for (i,t,l,c) in scan(p):
        print(f"   {i:5d} {t:14s} {'#c ' if c else '   '}{l}")
