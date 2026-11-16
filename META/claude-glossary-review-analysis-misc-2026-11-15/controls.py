#!/usr/bin/env python3
"""Positive and negative controls for the analysis-misc shard review (read-only).

Loads main's checker as a module, merges the shard records into an in-memory copy of the
base coverage map, and re-runs audit_mapping against main's discovered inventory.
Nothing is written to the repository.
"""
import copy, importlib.util, json, sys
from collections import Counter
from pathlib import Path

MAIN = Path("/home/mischa/projects/PhysProof")
REVIEW = Path(sys.argv[1])
spec = importlib.util.spec_from_file_location("cgc", MAIN / "scripts/check-glossary-coverage.py")
cgc = importlib.util.module_from_spec(spec); spec.loader.exec_module(cgc)

entries = json.loads((MAIN / cgc.ENTRY_PATH).read_text())
ids = {e["id"] for e in entries}
base_map = json.loads((MAIN / cgc.MAP_PATH).read_text())
inv = cgc.discover(MAIN)
rev = json.loads(REVIEW.read_text())
shard_paths = {r["path"] for r in rev["new_modules"]} | set(rev["source_domains"]) | set(rev["documents"])

def run(mapping):
    res = cgc.audit_mapping(mapping, ids, inv, MAIN)
    return res, Counter(e["code"] for e in res["errors"])

def merged(drop_module=None, doc_term_override=None, empty_domain=False):
    m = copy.deepcopy(base_map)
    m["module_inventory"] = sorted(set(m["module_inventory"]) |
                                   {r["path"] for r in rev["new_modules"] if r["path"] != drop_module})
    m["source_domains"].update(copy.deepcopy(rev["source_domains"]))
    m["documents"].update(copy.deepcopy(rev["documents"]))
    if doc_term_override:
        path, term = doc_term_override
        m["documents"][path]["terms"] = m["documents"][path]["terms"][:-1] + [term]
    if empty_domain:
        m["source_domains"]["PhysProof/Analysis/CStarAlgebra"]["terms"] = []
    return m

out = {}
_, c0 = run(base_map)
out["baseline"] = {"total": sum(c0.values()), "by_code": dict(c0)}

r1, c1 = run(merged())
remaining = {e.get("detail") for e in r1["errors"]}
out["C1_merge_all"] = {"total": sum(c1.values()), "by_code": dict(c1),
                      "shard_items_still_reported": sorted(remaining & shard_paths),
                      "missing_required_concept_errors": c1.get("missing-required-concept", 0)}

drop = rev["new_modules"][0]["path"]
r2, c2 = run(merged(drop_module=drop))
out["C2_drop_one_module"] = {"dropped": drop, "total": sum(c2.values()),
                            "shard_items_still_reported": sorted({e.get("detail") for e in r2["errors"]} & shard_paths)}

r3, c3 = run(merged(doc_term_override=("docs/ATLAS-COMPRESSION.md", "atlas-binary-encoding")))
out["C3_invented_term_in_document"] = {"total": sum(c3.values()), "by_code": dict(c3),
    "errors": [e for e in r3["errors"] if e["code"] == "missing-required-concept"]}

r4, c4 = run(merged(empty_domain=True))
out["C4_empty_domain_terms"] = {"total": sum(c4.values()),
    "errors": [e for e in r4["errors"] if e["code"] == "empty-concept-map"]}

# C8: a semantically stretched but existing id is invisible to the gate (repair round: verified-handoff
# was removed from docs/AGENT-MAILBOX.md because it names a different object; re-adding it must not change
# the gate result, which shows the gate checks id existence, not fit).
m8 = merged()
m8["documents"]["docs/AGENT-MAILBOX.md"]["terms"] = m8["documents"]["docs/AGENT-MAILBOX.md"]["terms"] + ["verified-handoff"]
r8, c8 = run(m8)
out["C8_stretched_existing_id_invisible_to_gate"] = {"agent_mailbox_terms_in_review": rev["documents"]["docs/AGENT-MAILBOX.md"]["terms"],
    "total_with_verified_handoff_readded": sum(c8.values()), "total_without": sum(c1.values()),
    "gate_distinguishes": sum(c8.values()) != sum(c1.values())}

# C5: every module required_concept exists (the gate does not read module concepts, so check here)
bad = [(r["path"], t) for r in rev["new_modules"] for t in r["required_concepts"] if t not in ids]
proposed = {m["proposed_id"] for m in rev["missing_concepts"]}
out["C5_module_concepts_exist"] = {"unknown_ids": bad, "proposed_ids_colliding_with_existing": sorted(proposed & ids)}
mut = copy.deepcopy(rev["new_modules"]); mut[0]["required_concepts"].append("c-star-algebra")
out["C6_mutant_invented_module_concept_detected"] = [(r["path"], t) for r in mut for t in r["required_concepts"] if t not in ids]

# C7: sha256 at base recomputed independently via git cat-file
import hashlib, subprocess
mism = []
for r in rev["new_modules"]:
    raw = subprocess.run(["git", "-C", str(MAIN), "cat-file", "blob", f"{rev['base_revision']}:{r['path']}"],
                         capture_output=True, check=True).stdout
    if hashlib.sha256(raw).hexdigest() != r["sha256"]: mism.append(r["path"])
out["C7_sha256_recomputed_mismatches"] = mism
print(json.dumps(out, indent=1))
