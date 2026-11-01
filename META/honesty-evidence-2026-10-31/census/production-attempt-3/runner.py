#!/usr/bin/env python3
"""Read-only compiled census validation; writes only its owned attempt directory."""
import fcntl
import hashlib
import importlib.util
import json
from pathlib import Path
import sys
import time

root = Path(__file__).resolve().parents[3]
out = Path(__file__).parent / "production-attempt-3"
out.mkdir(exist_ok=True)
spec = importlib.util.spec_from_file_location("axiom_census_validation", root / "scripts/axiom-closure-census.py")
tool = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tool)

def save(name, value):
    path = out / name
    path.write_text(json.dumps(value, indent=1, sort_keys=True) + "\n")
    return {"path": str(path.relative_to(root)), "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}

receipt = {"purpose": "read-only full compiled census; no build/source correspondence claim",
           "started_epoch": time.time(), "result": "incomplete",
           "runner_sha256": hashlib.sha256(Path(__file__).read_bytes()).hexdigest()}
try:
    with (root / ".lake-build.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        before = tool.capture_binding(root)
        receipt["before"] = save("input-binding-before.json", before)
        if not before.get("complete"):
            raise ValueError("incomplete input inventory: " + "; ".join(before.get("errors", [])))
        c = tool.run_query(600, key=tool.lean_max_mtime())
        if c is None:
            raise ValueError("Lean query failed")
        receipt["raw_query"] = save("raw-query.json", c)
        after = tool.capture_binding(root)
        receipt["after"] = save("input-binding-after.json", after)
        if before != after:
            raise ValueError("input content changed during census")
        c["olean_max_mtime"] = tool.olean_max_mtime()
        c["binding"] = before
        c["binding_sha256"] = tool.digest_json(before)
        c["coverage"]["complete"] = True
        p = {"query_scope": c["query_scope"], "lean_max_mtime": c["lean_max_mtime"],
             "pure_names": c.pop("_pure_names"), "pure_modules": c.pop("_pure_modules"),
             "binding_sha256": c["binding_sha256"]}
        c["census_id"] = p["census_id"] = tool.pair_id(c, p)
        reasons = tool.content_pair_reasons(c, p, before)
        if reasons:
            raise ValueError("; ".join(reasons))
        receipt["census"] = save(".axiom-closure-census.json", c)
        receipt["pure"] = save(".axiom-closure-pure.json", p)
        receipt.update(result="passed-content-contract", modules=len(c["coverage"]["modules"]),
                       declarations=c["scanned"], pure_count=c["pure"], impure_count=c["impure_count"],
                       source_to_artifact_correspondence="not-established-by-census")
    # Status is checked with the external lock released. It also checks ileans.
    status = tool.census_status(c, p, root=root)
    receipt["status"] = save("status.json", status)
    receipt["strict_current"] = status["current"]
    receipt["strict_reasons"] = status["reasons"]
except Exception as exc:
    receipt["error"] = str(exc)
finally:
    receipt["finished_epoch"] = time.time()
    save("receipt.json", receipt)
print(json.dumps({k: v for k, v in receipt.items() if k not in ("before", "after", "raw_query", "census", "pure", "status")}, indent=2))
sys.exit(0 if receipt["result"] == "passed-content-contract" else 1)
