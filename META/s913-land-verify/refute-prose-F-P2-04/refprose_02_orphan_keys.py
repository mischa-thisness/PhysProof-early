"""refute-prose-F-P2-04 probe 02: reproduce the lint pipeline in-process WITHOUT writing
the tracked report, and check TRIAGED_S739 / KNOWN_LEGACY for orphan keys (keys naming
declarations the scanner no longer finds)."""
import sys, importlib.util
from pathlib import Path
ROOT = Path("/home/mischa/projects/PhysProof")
sys.path.insert(0, str(ROOT / "scripts"))
spec = importlib.util.spec_from_file_location("das", ROOT / "scripts/detect-allsets-quantification.py")
m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)

structs_all, axioms_all, file_of = [], [], {}
for path in sorted((ROOT / "PhysProof").rglob("*.lean")):
    structs, axs = m.scan_file(path)
    rel = str(path.relative_to(ROOT))
    for name, body in structs:
        structs_all.append((name, body)); file_of.setdefault(name, rel)
    for name, body in axs:
        axioms_all.append((name, body)); file_of.setdefault(name, rel)
fs, fa = m.classify(structs_all, axioms_all)
found = set(fs) | set(fa)
scanned_axiom_names = {n for n, _ in axioms_all}
target = "mathlib_debt_spectralMeasure_vanishes_off_spectrum"
print("target scanned as `axiom` anywhere under PhysProof/ :", target in scanned_axiom_names)
print("target in flagged axioms                          :", target in fa)
print("triaged axioms found                              :", sorted(k for k in fa if k in m.TRIAGED_S739))
print("orphan TRIAGED_S739 keys (never emitted)          :", sorted(k for k in m.TRIAGED_S739 if k not in found))
print("orphan KNOWN_LEGACY keys (never emitted)          :", sorted(k for k in m.KNOWN_LEGACY if k not in found))
print("summary known/triaged/new:", len([k for k in found if k in m.KNOWN_LEGACY]),
      len([k for k in found if k in m.TRIAGED_S739]),
      len([k for k in found if k not in m.KNOWN_LEGACY and k not in m.TRIAGED_S739]))
print("NEW:", {k: (fs.get(k) or fa.get(k), file_of.get(k)) for k in found if k not in m.KNOWN_LEGACY and k not in m.TRIAGED_S739})
