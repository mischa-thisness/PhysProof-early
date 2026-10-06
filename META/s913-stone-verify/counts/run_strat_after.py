#!/usr/bin/env python3
"""Run scripts/axiom-stratification.py with OUTPUT redirected into the counts lens dir
(never touches tracked .axiom-stratification.json)."""
import importlib.util, os, sys
ROOT = "/home/mischa/projects/PhysProof"
OUT = os.path.join(ROOT, "META/s913-stone-verify/counts/after.axiom-stratification.json")
spec = importlib.util.spec_from_file_location("strat", os.path.join(ROOT, "scripts/axiom-stratification.py"))
m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
m.OUTPUT = OUT
sys.argv = ["axiom-stratification.py", "--json"]
import io, contextlib
buf = io.StringIO()
with contextlib.redirect_stdout(buf):
    m.main()
print("wrote", OUT)
