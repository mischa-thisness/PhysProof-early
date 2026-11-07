"""Call detect-unwitnessed-structure.run(root, 3) with an explicit root; no report write."""
import sys, json, importlib.util
spec = importlib.util.spec_from_file_location("wc", sys.argv[1]); m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
rep = m.run(sys.argv[2], 3); json.dump(rep, open(sys.argv[3], "w"), indent=1)
print("files", rep["files_scanned"], "structures", rep["structures_total"], "findings", len(rep["findings"]), "anon-only", len(rep["anonymous_witness_only"]))
for r in rep["findings"][:12]:
    d = r["decls"][0]; print("  ", r["name"], r["binder_sites"], d.get("file", "")[-80:], d.get("line"))
