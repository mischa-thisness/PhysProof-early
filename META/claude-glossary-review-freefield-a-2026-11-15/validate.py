#!/usr/bin/env python3
"""Re-check META/glossary-module-review-2026-11-15/freefield-a.json against a checkout.

Usage: python3 validate.py [--root <checkout>] [--controls]
Read-only. Checks, for every record: the path is one of the checker's new-module-review
findings in the shard prefixes, sha256 and line count equal `git show <base>:<path>`, every
required concept is an existing glossary entry id, every missing concept is absent and has a
top-level record, and every anchor names exactly one declaration at the stated line.
--controls also runs mutants that must each be rejected.
"""
import argparse
import copy
import hashlib
import importlib.util
import json
import re
import subprocess
import sys
from pathlib import Path

SHARD = re.compile(r"PhysProof/Physics/QFT/FreeField/(Free|Scalar|Mass|Poincare|Symmetric)[^/]*\.lean$")
DECL = r"^(?:@\[[^\]]*\]\s*)?(?:private |protected |noncomputable )*(?:theorem|lemma|def|abbrev|structure|instance)\s+{}(?=[\s(:{{\[])"


def check(doc, root, ids, findings):
    errors = []
    base = doc["base_revision"]
    missing = {m["proposed_id"] for m in doc["missing_concepts"]}
    seen = set()
    for r in doc["new_modules"]:
        p = r["path"]
        seen.add(p)
        if p not in findings or not SHARD.match(p):
            errors.append(f"{p}: not a shard new-module-review finding")
            continue
        raw = subprocess.run(["git", "-C", str(root), "show", f"{base}:{p}"], capture_output=True).stdout
        if hashlib.sha256(raw).hexdigest() != r["sha256"] or raw.count(b"\n") != r["lines"]:
            errors.append(f"{p}: sha256/lines differ from base")
        text = raw.decode("utf-8", "replace")
        for t in r["required_concepts"]:
            if t not in ids:
                errors.append(f"{p}: required concept {t} is not an entry id")
        for t in r["missing_concepts"]:
            if t in ids:
                errors.append(f"{p}: missing concept {t} exists")
            if t not in missing:
                errors.append(f"{p}: missing concept {t} has no top-level record")
        for a in r["anchors"]:
            ms = list(re.finditer(DECL.format(re.escape(a["declaration"])), text, re.M))
            if len(ms) != 1 or text.count("\n", 0, ms[0].start()) + 1 != a["line"]:
                errors.append(f"{p}: anchor {a['declaration']} not found once at line {a['line']}")
    for p in sorted(x for x in findings if SHARD.match(x)):
        if p not in seen:
            errors.append(f"{p}: shard finding without record")
    for m in missing:
        if m in ids:
            errors.append(f"top-level missing concept {m} exists")
    return errors


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=str(Path(__file__).resolve().parents[2]))
    ap.add_argument("--controls", action="store_true")
    a = ap.parse_args()
    root = Path(a.root)
    here = Path(__file__).resolve().parents[2]
    doc = json.loads((here / "META/glossary-module-review-2026-11-15/freefield-a.json").read_text())
    ids = {e["id"] for e in json.loads((root / "dashboard/src/data/glossary-entries.json").read_text())}
    spec = importlib.util.spec_from_file_location("cgc", root / "scripts/check-glossary-coverage.py")
    cgc = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(cgc)
    mapping = json.loads((root / "dashboard/src/data/glossary-coverage.json").read_text())
    findings = set(cgc.audit_mapping(mapping, ids, cgc.discover(root), root)["new_modules"])
    errs = check(doc, root, ids, findings)
    print(json.dumps({"control": "delivered", "errors": len(errs), "first": errs[:3]}))
    rc = 1 if errs else 0
    if a.controls:
        def mutant(name, f):
            d = copy.deepcopy(doc)
            f(d)
            e = check(d, root, ids, findings)
            print(json.dumps({"control": name, "rejected": bool(e), "first": e[:1]}))
            return bool(e)
        ok = all([
            mutant("nonexistent_required_concept", lambda d: d["new_modules"][0]["required_concepts"].append("clustering")),
            mutant("existing_id_listed_missing", lambda d: d["new_modules"][0]["missing_concepts"].append("free-field")),
            mutant("wrong_anchor_line", lambda d: d["new_modules"][0]["anchors"][0].__setitem__("line", 1)),
            mutant("wrong_sha256", lambda d: d["new_modules"][0].__setitem__("sha256", "0" * 64)),
            mutant("dropped_module", lambda d: d["new_modules"].pop(0)),
        ])
        rc = rc or (0 if ok else 1)
    return rc


if __name__ == "__main__":
    sys.exit(main())
