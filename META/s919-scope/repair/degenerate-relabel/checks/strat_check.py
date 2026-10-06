# Compare axiom-stratification levels and prose-restriction hits for the
# nine target files, pristine vs patched, without touching the repo tree.
import importlib.util, os, sys, json, shutil
from pathlib import Path
ROOT = "/home/mischa/projects/PhysProof"
D = ROOT + "/META/s919-scope/repair/degenerate-relabel"
FILES = {
 "CompactSimple.lean": "PhysProof/Algebra/LieGroup/CompactSimple.lean",
 "Spin10Model.lean": "PhysProof/Physics/GUT/Spin10Model.lean",
 "GrandUnification.lean": "PhysProof/Targets/GrandUnification.lean",
 "Soundness.lean": "PhysProof/Foundations/Metatheory/Soundness.lean",
 "TransferMatrix.lean": "PhysProof/Physics/QFT/Constructive/TransferMatrix.lean",
 "CPTTheorem.lean": "PhysProof/Physics/QFT/Axioms/CPTTheorem.lean",
 "ReflectionPositivity.lean": "PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean",
 "Reconstruction.lean": "PhysProof/Physics/QFT/Axioms/Reconstruction.lean",
 "ThermodynamicLimit.lean": "PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean",
}
sys.path.insert(0, ROOT + "/scripts")
def load(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m); return m
strat = load("strat", ROOT + "/scripts/axiom-stratification.py")
prose = load("prose", ROOT + "/scripts/detect-prose-restriction.py")
scratch = Path(sys.argv[1])
res = {}
for kind in ("pristine", "patched"):
    tree = scratch / ("tree-" + kind)
    if tree.exists(): shutil.rmtree(tree)
    for b, rel in FILES.items():
        dst = tree / rel; dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy(f"{D}/{kind}/{b}", dst)
    strat.PROJECT_DIR = str(tree); strat.LEAN_DIR = str(tree / "PhysProof")
    axs = strat.find_all_axioms()
    levels = {a['name']: strat.classify_axiom(a) for a in axs}
    hits = []
    for rel in FILES.values():
        try:
            for h in prose.scan_file(tree / rel):
                hits.append((rel, h.get('axiom') or h.get('name'), sorted(h.get('phrases', h.get('matches', [])) or [])))
        except Exception as e:
            hits.append((rel, 'ERR', str(e)))
    res[kind] = (levels, hits)
lp, hp = res["pristine"]; lq, hq = res["patched"]
print("axioms pristine", len(lp), "patched", len(lq))
diff = [(n, lp.get(n), lq.get(n)) for n in sorted(set(lp) | set(lq)) if (lp.get(n) or (None,))[0] != (lq.get(n) or (None,))[0] or (lp.get(n) or (None, None))[1] != (lq.get(n) or (None, None))[1]]
print("level/reason differences:", diff if diff else "NONE")
for n in sorted(lq):
    print(f"  {n}: L{lq[n][0]} ({lq[n][1][:70]})")
print("prose-restriction hits pristine:", len(hp), "patched:", len(hq))
print("  pristine:", hp); print("  patched:", hq)
