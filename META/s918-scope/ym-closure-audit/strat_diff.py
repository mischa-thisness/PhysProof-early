#!/usr/bin/env python3
"""s918 ym-closure-audit: per-level / per-category distribution of .axiom-stratification.json
across git revisions (read-only; uses `git show REV:.axiom-stratification.json`)."""
import json, subprocess, sys, collections
REPO = "/home/mischa/projects/PhysProof"
REVS = sys.argv[1:] or ["93871365e", "c7aa7663b", "68b72f3cb", "3af4a3c40", "39e63df19",
                        "998a1ea5b", "HEAD", "WORKTREE"]
def load(rev):
    if rev == "WORKTREE":
        return json.load(open(f"{REPO}/.axiom-stratification.json"))
    out = subprocess.run(["git", "-C", REPO, "show", f"{rev}:.axiom-stratification.json"],
                         capture_output=True, text=True, check=True).stdout
    return json.loads(out)
data = {r: load(r) for r in REVS}
for r, d in data.items():
    ax = d["axioms"]
    lv = collections.Counter(a["level"] for a in ax)
    reason = collections.Counter((a["level"], a["reason"].split("(")[0].strip()[:60]) for a in ax)
    print(f"== {r} generated={d.get('generated')} keys={list(d.keys())} total={len(ax)} "
          f"stats.by_level={d.get('stats',{}).get('by_level')} computed_by_level={dict(sorted(lv.items()))}")
    for (l, why), n in sorted(reason.items()):
        print(f"     L{l} {n:3d}  {why}")
print()
names = {r: {a["name"]: (a["level"], a["file"]) for a in d["axioms"]} for r, d in data.items()}
for a, b in zip(REVS, REVS[1:]):
    A, B = names[a], names[b]
    removed = sorted(set(A) - set(B)); added = sorted(set(B) - set(A))
    moved = sorted((n, A[n][0], B[n][0]) for n in set(A) & set(B) if A[n][0] != B[n][0])
    filemoved = sorted(n for n in set(A) & set(B) if A[n][1] != B[n][1])
    print(f"-- {a} -> {b}: removed={len(removed)} added={len(added)} level-moved={len(moved)} file-moved={len(filemoved)}")
    for n in removed: print(f"     - L{A[n][0]} {n}  ({A[n][1]})")
    for n in added: print(f"     + L{B[n][0]} {n}  ({B[n][1]})")
    for n, x, y in moved: print(f"     ~ {n}: L{x} -> L{y}")
    for n in filemoved: print(f"     > {n}: {A[n][1]} -> {B[n][1]}")
