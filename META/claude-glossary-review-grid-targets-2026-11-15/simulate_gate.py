#!/usr/bin/env python3
"""Simulate applying grid-targets.json with the real coverage checker, read-only.

Loads scripts/check-glossary-coverage.py from the main checkout given as argv[1]
(default /home/mischa/projects/PhysProof), takes the coverage map and entry ids at
BASE from Git objects, and runs its audit_mapping before and after an in-memory
application: the review's module paths appended to module_inventory, the inert
top-level "modules" key removed, and the review's source_domains records added.
Nothing is written. Prints JSON with before/after finding counts by code.

Optional argv[2] names a review JSON to apply instead of grid-targets.json
(used by the negative control that drops one record).
"""
from __future__ import annotations

import importlib.util
import json
import subprocess
import sys
from collections import Counter
from pathlib import Path

BASE = "b5e30e24cb742c50eb70d94afa2e16f18c66271c"
HERE = Path(__file__).resolve().parent
REVIEW = HERE.parent / "glossary-module-review-2026-11-15/grid-targets.json"


def main(argv: list[str]) -> int:
    root = Path(argv[1] if len(argv) > 1 else "/home/mischa/projects/PhysProof")
    review_path = Path(argv[2]) if len(argv) > 2 else REVIEW
    spec = importlib.util.spec_from_file_location("gc", root / "scripts/check-glossary-coverage.py")
    gc = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(gc)
    show = lambda p: subprocess.run(["git", "-C", str(root), "show", f"{BASE}:{p}"],
                                    check=True, capture_output=True).stdout
    entries = json.loads(show(gc.ENTRY_PATH))
    mapping = json.loads(show(gc.MAP_PATH))
    ids = {e["id"] for e in entries}
    inventory = gc.discover(root)
    review = json.loads(review_path.read_text())

    before = gc.audit_mapping(mapping, ids, inventory, root)
    after_map = json.loads(json.dumps(mapping))
    after_map["module_inventory"] = sorted(set(after_map["module_inventory"]) |
                                           {r["path"] for r in review["new_modules"]})
    after_map.pop("modules", None)
    after_map["source_domains"].update(review["source_domains"])
    after = gc.audit_mapping(after_map, ids, inventory, root)

    shard = set(review["stray_modules_key"]["paths"]) | {r["path"] for r in review["new_modules"]}
    left = [e for e in after["errors"] if e.get("detail") in shard or
            e.get("detail") in review["source_domains"]]
    out = {
        "checker": str(root / "scripts/check-glossary-coverage.py"),
        "base": BASE,
        "inventory_modules": len(inventory["modules"]),
        "before": dict(Counter(e["code"] for e in before["errors"])),
        "after": dict(Counter(e["code"] for e in after["errors"])),
        "removed": len(before["errors"]) - len(after["errors"]),
        "remaining_findings_for_reviewed_paths": left,
    }
    print(json.dumps(out, indent=2))
    return 1 if left else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
