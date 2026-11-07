"""Deterministic 1/16 sample of StacksFrontier: files whose path relative to
the repo root (e.g. 'StacksFrontier/A/B.lean') has sha256 hex starting '0'.
Reads R only as data; builds a symlink farm in the scratch dir."""
import hashlib, os, sys, json
R, out = sys.argv[1], sys.argv[2]
rels = []
for dp, dn, fn in os.walk(os.path.join(R, "StacksFrontier")):
    dn.sort()
    for f in sorted(fn):
        if f.endswith(".lean"):
            rels.append(os.path.relpath(os.path.join(dp, f), R))
rels.sort()
sample = [r for r in rels if hashlib.sha256(r.encode()).hexdigest().startswith("0")]
farm = os.path.join(out, "farm_frontier_sample")
for r in sample:
    dst = os.path.join(farm, r)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    if not os.path.lexists(dst):
        os.symlink(os.path.join(R, r), dst)
# documented conditional pair + tagged unconditional, as their own farm
doc = ["StacksFrontier/AlgebraicGeometry/Etale/ElementaryNeighborhood/NoetherianProjectiveSections05ID.lean",
       "StacksFrontier/AlgebraicGeometry/Etale/ElementaryNeighborhood/ProjectiveSections05ID.lean",
       "StacksFrontier/AlgebraicGeometry/Etale/ElementaryNeighborhood/ProjectiveSectionsFlatAtPoint.lean"]
dfarm = os.path.join(out, "farm_documented")
for r in doc:
    dst = os.path.join(dfarm, r)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    if not os.path.lexists(dst):
        os.symlink(os.path.join(R, r), dst)
json.dump({"frontier_total": len(rels), "sample": len(sample),
           "documented_in_sample": [d for d in doc if d in set(sample)],
           "sample_files": sample}, open(os.path.join(out, "sample.json"), "w"), indent=1)
print(len(rels), len(sample), [d for d in doc if d in set(sample)])
