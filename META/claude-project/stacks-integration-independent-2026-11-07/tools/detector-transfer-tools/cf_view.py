"""Show what detect-conditional-form.py itself extracts for labeled decls."""
import sys, json, importlib.util, collections
spec = importlib.util.spec_from_file_location("cf", sys.argv[1]); cf = importlib.util.module_from_spec(spec)
sys.path.insert(0, sys.argv[1].rsplit("/", 1)[0]); spec.loader.exec_module(cf)
labels = json.load(open(sys.argv[3]))["conditional_on_decls"]
want = {c["decl"] for c in labels} | {"exists_elementaryEtaleNeighborhood_projective_sections",
        "exists_elementaryEtaleNeighborhood_projective_sections_of_isLocallyNoetherian"}
seen = collections.Counter()
for fp in cf.find_lean_files(sys.argv[2]):
    for t in cf.extract_theorems(fp):
        if t["name"] in want:
            p = t["proof_body"].replace("\n", " ")
            shape = "by" if p.startswith("by") else ("angle" if p.startswith("⟨") else "term")
            seen[shape] += 1
            print(shape, t["name"][:60], "| hyps", len(t["hypotheses"]), "| exists-concl", "∃" in t["conclusion_text"], "|", p[:50])
print(dict(seen), sum(seen.values()), "of", len(want))
