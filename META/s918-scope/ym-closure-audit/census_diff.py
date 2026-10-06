#!/usr/bin/env python3
"""s918 ym-closure-audit: kernel-level (per-declaration) census diff of .axiom-closure-census.json."""
import json, subprocess, sys, collections
REPO="/home/mischa/projects/PhysProof"
def load(rev):
    return json.loads(subprocess.run(["git","-C",REPO,"show",f"{rev}:.axiom-closure-census.json"],capture_output=True,text=True,check=True).stdout)
pre_rev, post_rev = sys.argv[1], sys.argv[2]
R={"PhysProof.stones_theorem_bijection_nontrivial_axiom","PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum"}
pre, post = load(pre_rev), load(post_rev)
for tag,d in (("pre",pre),("post",post)):
    print(f"{tag} {d.get('generated')} scanned={d['scanned']} pure={d['pure']} impure={d['impure_count']} carriers={len(d['carriers'])}")
P, Q = pre["impure"], post["impure"]
cons=[n for n,v in P.items() if R & set(v["axioms"])]
print(f"decls whose pre closure had a retired axiom: {len(cons)}")
nowpure=[n for n in cons if n not in Q]
still=[n for n in cons if n in Q]
print(f"  now pure (absent from impure, may also be deleted/renamed): {len(nowpure)}; still impure: {len(still)}")
rest=collections.Counter(a for n in still for a in Q[n]["axioms"])
print("  remaining axioms among still-impure consumers:", rest.most_common(12))
mods=collections.Counter(P[n]["module"] for n in cons)
print("  consumer modules:", mods.most_common(15))
ym=[n for n in set(P)|set(Q) if P.get(n,Q.get(n))["module"]=="PhysProof.Targets.YangMillsMassGap"]
print("YM-module decl closures pre -> post:")
for n in sorted(ym):
    a=sorted(P[n]["axioms"]) if n in P else "PURE/ABSENT"; b=sorted(Q[n]["axioms"]) if n in Q else "PURE/ABSENT"
    print(f"  {n}: {'SAME' if a==b else f'{a} -> {b}'}  {b if a==b else ''}")
# per-axiom carrier counts (kernel-level 'per-category' distribution)
cp={k:len(v) for k,v in pre["carriers"].items()}; cq={k:len(v) for k,v in post["carriers"].items()}
print("carrier count changes (axiom: pre -> post):")
for k in sorted(set(cp)|set(cq)):
    if cp.get(k,0)!=cq.get(k,0): print(f"  {k}: {cp.get(k,0)} -> {cq.get(k,0)}")
