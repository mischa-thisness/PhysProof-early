import importlib.util, sys, json, os
ROOT = "/home/mischa/projects/PhysProof"
C = ROOT + "/META/s919-scope/repair/degenerate-relabel-check"
sys.path.insert(0, ROOT + "/scripts")
def load(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m); return m
res = {}
for kind in ("pristine", "patched"):
    strat = load("strat_" + kind, ROOT + "/scripts/axiom-stratification.py")
    tree = C + "/fulltree-" + kind
    strat.PROJECT_DIR = tree; strat.LEAN_DIR = tree + "/PhysProof"
    # keep MathLibDebt / registries pointing at the live repo copies (unchanged by the patch)
    axs = strat.find_all_axioms()
    res[kind] = {a['file'] + '::' + a['name']: strat.classify_axiom(a) for a in axs}
p, q = res["pristine"], res["patched"]
print("axioms", len(p), len(q))
from collections import Counter
print("by level pristine", sorted(Counter(v[0] for v in p.values()).items()))
print("by level patched ", sorted(Counter(v[0] for v in q.values()).items()))
d = [(k, p.get(k), q.get(k)) for k in sorted(set(p) | set(q)) if p.get(k) != q.get(k)]
print("diffs:", d if d else "NONE")
