#!/usr/bin/env python3
"""Validate META/glossary-module-review-2026-11-15/foundations.json against the base revision.

Checks (read-only; nothing outside this script's stdout is written):
  1. every new_modules[].path exists at the base commit and its sha256 and line
     count match `git show <base>:<path>`;
  2. the set of paths equals the shard: base new-module-review findings under
     Foundations/{Pregeometry,QuantumDarwinism,ItFromBit,Metatheory};
  3. every required_concepts id exists in the base glossary entries, lists are
     nonempty and duplicate-free, and every rationale is a substantive sentence;
  4. every missing_concepts proposed_id is NOT an existing id, and every
     per-module missing slug has a top-level record;
  5. coverage replay: scripts/check-glossary-coverage.py audit_mapping on the
     base concept map, before and after appending the 46 paths to
     module_inventory, drops new-module-review findings by exactly 46 and
     leaves none of the shard.

--mutant {fake-id,bad-sha,drop-module,no-append} perturbs one input in memory and
must make the validator fail; it is the negative control for each check.

Usage: python3 validate_foundations.py [--root DIR] [--mutant NAME]
"""
from __future__ import annotations

import argparse
import copy
import hashlib
import importlib.util
import json
import subprocess
import sys
from pathlib import Path

BASE = "b5e30e24cb742c50eb70d94afa2e16f18c66271c"
REVIEW = "META/glossary-module-review-2026-11-15/foundations.json"
SHARD_DIRS = tuple(f"PhysProof/Foundations/{d}/" for d in ("Pregeometry", "QuantumDarwinism", "ItFromBit", "Metatheory"))


def show(root: Path, path: str) -> bytes:
    return subprocess.run(["git", "-C", str(root), "show", f"{BASE}:{path}"], capture_output=True, check=True).stdout


def load_checker(root: Path):
    spec = importlib.util.spec_from_file_location("glossary_coverage", root / "scripts/check-glossary-coverage.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", type=Path, default=Path.cwd())
    ap.add_argument("--review", type=Path, default=None)
    ap.add_argument("--mutant", choices=["fake-id", "bad-sha", "drop-module", "no-append"])
    args = ap.parse_args()
    root = args.root.resolve()
    review = json.loads((args.review or (Path.cwd() / REVIEW)).read_text())
    entries = json.loads(show(root, "dashboard/src/data/glossary-entries.json"))
    mapping = json.loads(show(root, "dashboard/src/data/glossary-coverage.json"))
    ids = {e["id"] for e in entries}

    rows = copy.deepcopy(review["new_modules"])
    if args.mutant == "fake-id":
        rows[0]["required_concepts"] = rows[0]["required_concepts"] + ["perfect-tensor"]
    elif args.mutant == "bad-sha":
        rows[1]["sha256"] = "0" * 64
    elif args.mutant == "drop-module":
        rows = rows[:-1]

    failures: list[str] = []

    # 1. hashes and line counts at base
    for r in rows:
        try:
            raw = show(root, r["path"])
        except subprocess.CalledProcessError:
            failures.append(f"path not in base tree: {r['path']}")
            continue
        if hashlib.sha256(raw).hexdigest() != r["sha256"]:
            failures.append(f"sha256 mismatch: {r['path']}")
        if raw.decode().count("\n") != r["lines"]:
            failures.append(f"line count mismatch: {r['path']}")

    # 2. shard equality, from the checker's own discovery and audit
    checker = load_checker(root)
    inventory = checker.discover(root)
    base_cov = checker.audit_mapping(mapping, ids, inventory, root)
    shard = sorted(p for p in base_cov["new_modules"] if p.startswith(SHARD_DIRS))
    paths = sorted(r["path"] for r in rows)
    if paths != shard:
        failures.append(f"path set differs from shard: missing {sorted(set(shard) - set(paths))}, "
                        f"extra {sorted(set(paths) - set(shard))}")
    if len(set(paths)) != len(paths):
        failures.append("duplicate module paths")

    # 3. concepts and rationales
    for r in rows:
        c = r["required_concepts"]
        if not c:
            failures.append(f"empty required_concepts: {r['path']}")
        if len(set(c)) != len(c):
            failures.append(f"duplicate concept ids: {r['path']}")
        for t in c:
            if t not in ids:
                failures.append(f"unknown concept id {t!r}: {r['path']}")
        if len(r["coverage_rationale"]) < 200 or not r["coverage_rationale"].rstrip().endswith("."):
            failures.append(f"rationale too thin: {r['path']}")
        if "SheafOfSorries" in r["path"] or "elephant" in r["path"].lower():
            failures.append(f"out-of-scope module included: {r['path']}")

    # 4. missing-concept records
    missing = {m["proposed_id"]: m for m in review["missing_concepts"]}
    for slug in missing:
        if slug in ids:
            failures.append(f"missing concept already exists as entry id: {slug}")
    for r in rows:
        for slug in r.get("missing_concepts", []):
            if slug not in missing:
                failures.append(f"per-module missing slug lacks a record: {slug} in {r['path']}")
    summary = review["summary"]
    if summary["modules_reviewed"] != len(review["new_modules"]) or summary["missing_concepts"] != len(missing):
        failures.append("summary counts disagree with the records")

    # 5. coverage replay
    augmented = copy.deepcopy(mapping)
    if args.mutant != "no-append":
        augmented["module_inventory"] = sorted(set(augmented["module_inventory"]) | set(paths))
    after_cov = checker.audit_mapping(augmented, ids, inventory, root)
    before_n = sum(1 for e in base_cov["errors"] if e["code"] == "new-module-review")
    after_n = sum(1 for e in after_cov["errors"] if e["code"] == "new-module-review")
    remaining_shard = sorted(p for p in after_cov["new_modules"] if p.startswith(SHARD_DIRS))
    other_codes_before = sorted(e["code"] for e in base_cov["errors"] if e["code"] != "new-module-review")
    other_codes_after = sorted(e["code"] for e in after_cov["errors"] if e["code"] != "new-module-review")
    if before_n - after_n != len(shard) or remaining_shard:
        failures.append(f"coverage replay: new-module-review {before_n} -> {after_n}, "
                        f"shard still unreviewed: {len(remaining_shard)}")
    if other_codes_before != other_codes_after:
        failures.append("coverage replay changed findings outside new-module-review")

    report = {
        "root": str(root), "base": BASE, "mutant": args.mutant,
        "modules_checked": len(rows), "shard_size": len(shard),
        "coverage_new_module_review_before": before_n, "coverage_new_module_review_after": after_n,
        "coverage_other_hard_findings_unchanged": other_codes_before == other_codes_after,
        "coverage_other_hard_findings": len(other_codes_after),
        "failures": failures,
    }
    print(json.dumps(report, indent=2))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
