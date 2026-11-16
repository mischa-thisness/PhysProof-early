#!/usr/bin/env python3
"""In-memory simulation: apply the shard to the coverage map and re-run audit_mapping.

Nothing is written; the checker module is imported from the worktree and run
against the worktree root. Controls: (1) the shard as written; (2) a mutant
whose Gravity domain term is a nonexistent id; (3) a mutant that omits one
module path from the inventory.
"""
import copy
import importlib.util
import json
import sys
from pathlib import Path

WT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("cgc", WT / "scripts/check-glossary-coverage.py")
cgc = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cgc)

shard = json.loads((WT / "META/glossary-module-review-2026-11-15/quantum-gravity.json").read_text())
mapping = json.loads((WT / cgc.MAP_PATH).read_text())
entries = json.loads((WT / cgc.ENTRY_PATH).read_text())
ids = {e["id"] for e in entries}
inv = cgc.discover(WT)
paths = [m["path"] for m in shard["new_modules"]]
PREFIXES = ("PhysProof/Physics/Quantum", "PhysProof/Physics/Gravity")


def shard_errors(m):
    res = cgc.audit_mapping(m, ids, inv, WT)
    return res, [e for e in res["errors"] if e["detail"].startswith(PREFIXES)]


def apply(m, shard, drop=None, domain_override=None):
    m = copy.deepcopy(m)
    m["module_inventory"] = sorted(set(m["module_inventory"]) | {p for p in paths if p != drop})
    doms = copy.deepcopy(shard["source_domains"]) if domain_override is None else domain_override
    m["source_domains"].update(doms)
    return m


base_res, base_err = shard_errors(mapping)
print("before:", len(base_res["errors"]), "total errors;", len(base_err), "in shard")
res, err = shard_errors(apply(mapping, shard))
print("after shard:", len(res["errors"]), "total errors;", len(err), "in shard;",
      "delta", len(base_res["errors"]) - len(res["errors"]))
new_codes = [e for e in res["errors"] if e not in base_res["errors"]]
print("errors introduced by shard:", new_codes)
bad = {"PhysProof/Physics/Gravity": {"terms": ["photon-sphere"], "scope": "mutant"}}
res2, err2 = shard_errors(apply(mapping, shard, domain_override=bad))
print("mutant unknown term:", err2)
res3, err3 = shard_errors(apply(mapping, shard, drop=paths[0]))
print("mutant dropped path:", err3)
ok = (len(base_err) == 26 and not err and not new_codes
      and any(e["code"] == "missing-required-concept" for e in err2)
      and err3 == [{"code": "new-module-review", "detail": paths[0]}])
print("controls", "PASS" if ok else "FAIL")
sys.exit(0 if ok else 1)
