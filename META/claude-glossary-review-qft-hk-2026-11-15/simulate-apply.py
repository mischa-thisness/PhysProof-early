"""In-memory simulation: apply qft-hk.json to the base coverage map and rerun audit_mapping.
Read-only: nothing is written to the repository."""
import copy, importlib.util, json, sys
from pathlib import Path
root = Path(sys.argv[1]).resolve()
sys.path.insert(0, str(root / "scripts"))
spec = importlib.util.spec_from_file_location("cgc", root / "scripts/check-glossary-coverage.py")
cgc = importlib.util.module_from_spec(spec); spec.loader.exec_module(cgc)
ids = {e["id"] for e in json.loads((root / cgc.ENTRY_PATH).read_text())}
mapping = json.loads((root / cgc.MAP_PATH).read_text())
inv = cgc.discover(root)
review = json.loads((root / "META/glossary-module-review-2026-11-15/qft-hk.json").read_text())
before = cgc.audit_mapping(mapping, ids, inv, root)
after_map = copy.deepcopy(mapping)
after_map["module_inventory"] = sorted(set(after_map["module_inventory"]) | {r["path"] for r in review["new_modules"]})
after_map["source_domains"].update(review["source_domains"])
after = cgc.audit_mapping(after_map, ids, inv, root)
key = lambda e: (e["code"], e.get("detail"), e.get("term"))
b = {key(e) for e in before["errors"]}; a = {key(e) for e in after["errors"]}
print("errors before", len(before["errors"]), "after", len(after["errors"]))
print("removed", len(b - a), "introduced", sorted(a - b))
shard = {r["path"] for r in review["new_modules"]} | set(review["source_domains"])
print("removed are exactly the shard:", {k[1] for k in b - a} == shard)
# negative control: a mutant record with an unknown term and cluster-expansion must be caught
mut = copy.deepcopy(after_map)
mut["source_domains"]["PhysProof/Physics/QFT/HKClustering"] = {"terms": ["cluster-property"], "scope": "x"}
m = cgc.audit_mapping(mut, ids, inv, root)
print("mutant unknown-term errors:", [e for e in m["errors"] if e["code"] == "missing-required-concept"])
