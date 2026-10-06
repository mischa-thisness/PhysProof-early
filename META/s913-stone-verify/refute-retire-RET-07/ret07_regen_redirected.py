"""Re-run scripts/axiom-stratification.py and scripts/axiom-closure-census.py with their
OUTPUT / CENSUS_PATH / PURE_PATH monkeypatched into the scratchpad. Tracked files untouched."""
import importlib.util, json, sys, os, time
PP = "/home/mischa/projects/PhysProof"
S = sys.argv[1]
def load(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m); return m
which = sys.argv[2]
if which == "strat":
    m = load("strat", f"{PP}/scripts/axiom-stratification.py")
    m.OUTPUT = f"{S}/axiom-stratification.regen.json"
    sys.argv = ["axiom-stratification.py", "--json"]
    real_stdout = sys.stdout; sys.stdout = open(os.devnull, "w")
    try: m.main()
    finally: sys.stdout = real_stdout
    d = json.load(open(m.OUTPUT)); s = json.dumps(d)
    print("STRAT regen: total_axioms", d["stats"]["total_axioms"], "| mentions of bare name:",
          s.count("stones_theorem_bijection_nontrivial_axiom"),
          "| nodes carrying it:", sum(1 for t in d["trust_scores"] if any("stones_theorem_bijection_nontrivial_axiom" in a for a in t.get("axioms_in_closure", []))))
elif which == "census":
    m = load("census", f"{PP}/scripts/axiom-closure-census.py")
    m.CENSUS_PATH = f"{S}/axiom-closure-census.regen.json"
    m.PURE_PATH = f"{S}/axiom-closure-pure.regen.json"
    sys.argv = ["axiom-closure-census.py", "--force", "--timeout", "280"]
    t0 = time.time(); rc = m.main(); dt = time.time() - t0
    print("CENSUS regen rc", rc, "in %.0fs" % dt)
    if os.path.exists(m.CENSUS_PATH):
        d = json.load(open(m.CENSUS_PATH)); n = "PhysProof.stones_theorem_bijection_nontrivial_axiom"
        print("CENSUS regen: generated", d["generated"], "scanned", d["scanned"], "impure_count", d["impure_count"],
              "| name in impure:", n in d["impure"], "| in carriers:", n in d["carriers"],
              "| stones_theorem_unconditional in impure:", "PhysProof.stones_theorem_unconditional" in d["impure"],
              "| any mention:", json.dumps(d).count(n))
        p = json.load(open(m.PURE_PATH)); print("pure_names has theorem:", n in set(p["pure_names"]), "| has unconditional:", "PhysProof.stones_theorem_unconditional" in set(p["pure_names"]))
