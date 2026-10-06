#!/usr/bin/env python3
"""Run scripts/axiom-closure-census.py --force with CENSUS_PATH/PURE_PATH redirected into the counts lens dir."""
import importlib.util, os, sys
ROOT = "/home/mischa/projects/PhysProof"
OUTD = os.path.join(ROOT, "META/s913-stone-verify/counts")
spec = importlib.util.spec_from_file_location("census", os.path.join(ROOT, "scripts/axiom-closure-census.py"))
m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
m.CENSUS_PATH = os.path.join(OUTD, "after.axiom-closure-census.json")
m.PURE_PATH = os.path.join(OUTD, "after.axiom-closure-pure.json")
sys.argv = ["axiom-closure-census.py", "--force", "--summary", "--timeout", "290"]
m.main()
