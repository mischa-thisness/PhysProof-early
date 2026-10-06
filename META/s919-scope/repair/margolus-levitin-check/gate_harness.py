"""Run check-bound-widening.py's own extract/compare on two file texts (no git, no tree edits).
usage: python3 -I gate_harness.py <gate.py> <base.lean> <target.lean> <relpath>"""
import importlib.util, sys
spec = importlib.util.spec_from_file_location("gate", sys.argv[1])
g = importlib.util.module_from_spec(spec); spec.loader.exec_module(g)
base = open(sys.argv[2]).read(); tgt = open(sys.argv[3]).read()
bb, tb = g.extract_bounds(base), g.extract_bounds(tgt)
w, pe, n = g.compare(bb, tb, sys.argv[4])
print(f"base bounds={len(bb)} target bounds={len(tb)} compared={n} widenings={w} parse_errors={pe}")
print("VALIDATION_RE matches:", bool(g.VALIDATION_RE.search(sys.argv[4])))
