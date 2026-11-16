#!/usr/bin/env python3
"""Re-check META/glossary-module-review-2026-11-15/freefield-a.json against its base revision.

Usage: python3 validate.py [--root <checkout>] [--controls]

Read-only. Every hard check reads the review's base_revision through git, so the verdict is the
same before and after the integrator appends the 52 paths to module_inventory, and after new
glossary entries land:
  - the shard is the base revision's new-module-review findings matching SHARD: tracked *.lean
    under PhysProof/ at base minus module_inventory of the base glossary-coverage.json, which is
    audit_mapping's rule (cross-checked against the root's checker when it is present); the
    records must cover exactly that set;
  - sha256 and line count equal `git show <base>:<path>`;
  - every required concept is an entry id at base; every missing concept is absent at base and
    has a top-level record;
  - every anchor names exactly one declaration at the stated line at base;
  - the summary counts, concept frequencies, used_by lists and header_staleness lists agree with
    the records, and every flagged header's rationale says 'Header predates'.
Live state (the root's current entries and module_inventory) is reported as advisory only.
--controls runs mutants that must be rejected and a post-integration simulation that must pass.
"""
import argparse
import copy
import hashlib
import importlib.util
import json
import re
import subprocess
import sys
from collections import Counter
from pathlib import Path

SHARD = re.compile(r"PhysProof/Physics/QFT/FreeField/(Free|Scalar|Mass|Poincare|Symmetric)[^/]*\.lean$")
PREFIX = re.compile(r"(Free|Scalar|Mass|Poincare|Symmetric)")
DECL = r"^(?:@\[[^\]]*\]\s*)?(?:private |protected |noncomputable )*(?:theorem|lemma|def|abbrev|structure|instance)\s+{}(?=[\s(:{{\[])"
REVIEW = "META/glossary-module-review-2026-11-15/freefield-a.json"
COVERAGE = "dashboard/src/data/glossary-coverage.json"
ENTRIES = "dashboard/src/data/glossary-entries.json"


def git_show(root, rev, path):
    out = subprocess.run(["git", "-C", str(root), "show", f"{rev}:{path}"], capture_output=True)
    if out.returncode != 0:
        raise SystemExit(f"git show {rev}:{path} failed: {out.stderr.decode()[:200]}")
    return out.stdout


def base_context(root, base):
    ids = {e["id"] for e in json.loads(git_show(root, base, ENTRIES))}
    mapping = json.loads(git_show(root, base, COVERAGE))
    tree = subprocess.run(["git", "-C", str(root), "ls-tree", "-r", "--name-only", base, "--", "PhysProof"],
                          capture_output=True, text=True, check=True).stdout.split()
    modules = sorted(p for p in tree if p.endswith(".lean"))
    shard = sorted(p for p in set(modules) - set(mapping["module_inventory"]) if SHARD.match(p))
    note = "checker absent at root; rule applied directly"
    checker = root / "scripts/check-glossary-coverage.py"
    if checker.is_file():
        spec = importlib.util.spec_from_file_location("cgc", checker)
        cgc = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(cgc)
        inventory = {"papers": [], "domains": [], "documents": [], "modules": modules}
        via = sorted(p for p in cgc.audit_mapping(mapping, ids, inventory, root)["new_modules"] if SHARD.match(p))
        note = "checker audit_mapping agrees" if via == shard else f"checker audit_mapping disagrees ({len(via)} vs {len(shard)})"
    return {"ids": ids, "shard": shard, "checker_note": note}


def live_context(root):
    try:
        ids = {e["id"] for e in json.loads((root / ENTRIES).read_text())}
        inventory = set(json.loads((root / COVERAGE).read_text())["module_inventory"])
    except (OSError, ValueError, KeyError):
        return None
    return {"ids": ids, "inventory": inventory}


def check(doc, root, base_ctx):
    errors = []
    base = doc["base_revision"]
    ids, shard = base_ctx["ids"], set(base_ctx["shard"])
    if not base_ctx["checker_note"].startswith(("checker audit_mapping agrees", "checker absent")):
        errors.append(base_ctx["checker_note"])
    recs = doc["new_modules"]
    missing = {m["proposed_id"] for m in doc["missing_concepts"]}
    seen = set()
    for r in recs:
        p = r["path"]
        if p in seen:
            errors.append(f"{p}: duplicate record")
        seen.add(p)
        if p not in shard:
            errors.append(f"{p}: not a base new-module-review finding in the shard")
            continue
        raw = git_show(root, base, p)
        if hashlib.sha256(raw).hexdigest() != r["sha256"] or raw.count(b"\n") != r["lines"]:
            errors.append(f"{p}: sha256/lines differ from base")
        text = raw.decode("utf-8", "replace")
        for t in r["required_concepts"]:
            if t not in ids:
                errors.append(f"{p}: required concept {t} is not an entry id at base")
        for t in r["missing_concepts"]:
            if t in ids:
                errors.append(f"{p}: missing concept {t} exists at base")
            if t not in missing:
                errors.append(f"{p}: missing concept {t} has no top-level record")
        for a in r["anchors"]:
            ms = list(re.finditer(DECL.format(re.escape(a["declaration"])), text, re.M))
            if len(ms) != 1 or text.count("\n", 0, ms[0].start()) + 1 != a["line"]:
                errors.append(f"{p}: anchor {a['declaration']} not found once at line {a['line']}")
    for p in sorted(shard - seen):
        errors.append(f"{p}: shard finding without record")
    for m in sorted(missing & ids):
        errors.append(f"top-level missing concept {m} exists at base")
    # Internal consistency: the summary must be derivable from the records.
    s = doc["summary"]
    req = Counter(t for r in recs for t in r["required_concepts"])
    mis = Counter(t for r in recs for t in r["missing_concepts"])
    expect = {
        "modules_reviewed": len(recs),
        "total_lines_at_base": sum(r["lines"] for r in recs),
        "existing_concepts_used": len(req),
        "required_concept_mappings": sum(req.values()),
        "modules_with_missing_concepts": sum(1 for r in recs if r["missing_concepts"]),
        "missing_concepts_proposed": len(doc["missing_concepts"]),
    }
    for k, v in expect.items():
        if s.get(k) != v:
            errors.append(f"summary.{k} = {s.get(k)} but the records give {v}")
    prefixes = Counter(PREFIX.match(r["path"].rsplit("/", 1)[1]).group(1) for r in recs)
    if Counter(s.get("modules_by_prefix", {})) != prefixes:
        errors.append("summary.modules_by_prefix disagrees with the records")
    if Counter(s.get("concept_frequency", {})) != req:
        errors.append("summary.concept_frequency disagrees with the records")
    if Counter(s.get("missing_concept_frequency", {})) != mis:
        errors.append("summary.missing_concept_frequency disagrees with the records")
    for m in doc["missing_concepts"]:
        users = sorted(r["path"].rsplit("/", 1)[1] for r in recs if m["proposed_id"] in r["missing_concepts"])
        if sorted(m["used_by"]) != users or m["used_by_count"] != len(users):
            errors.append(f"missing concept {m['proposed_id']}: used_by disagrees with the records")
    hs = s.get("header_staleness", {})
    by_path = {r["path"]: r for r in recs}
    kinds = set(hs.get("premise_now_proved_elsewhere", {})) | set(hs.get("premise_now_refuted_on_this_net", {}))
    if sorted(hs.get("modules", [])) != sorted(kinds) or hs.get("count") != len(kinds):
        errors.append("header_staleness.modules, count and the two kind lists disagree")
    for p in hs.get("modules", []):
        if p not in by_path:
            errors.append(f"header_staleness lists {p}, which has no record")
        elif "Header predates" not in by_path[p]["coverage_rationale"]:
            errors.append(f"{p}: flagged as stale but its rationale does not say 'Header predates'")
    return errors


def advisory(doc, live):
    if live is None:
        return {"live": "unreadable"}
    paths = [r["path"] for r in doc["new_modules"]]
    req = sorted({t for r in doc["new_modules"] for t in r["required_concepts"]} - live["ids"])
    landed = sorted(m["proposed_id"] + ("->" + m["parallel_slug"] if m.get("parallel_slug", m["proposed_id"]) != m["proposed_id"] else "")
                    for m in doc["missing_concepts"]
                    if m["proposed_id"] in live["ids"] or m.get("parallel_slug") in live["ids"])
    return {"inventoried_live": f"{sum(p in live['inventory'] for p in paths)}/{len(paths)}",
            "required_ids_absent_live": req, "proposed_concepts_with_live_entry": landed}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=str(Path(__file__).resolve().parents[2]))
    ap.add_argument("--controls", action="store_true")
    a = ap.parse_args()
    root = Path(a.root)
    here = Path(__file__).resolve().parents[2]
    doc = json.loads((here / REVIEW).read_text())
    base_ctx = base_context(root, doc["base_revision"])
    errs = check(doc, root, base_ctx)
    print(json.dumps({"control": "delivered", "shard": len(base_ctx["shard"]), "checker": base_ctx["checker_note"],
                      "errors": len(errs), "first": errs[:3], "advisory": advisory(doc, live_context(root))}))
    rc = 1 if errs else 0
    if a.controls:
        def mutant(name, f):
            d = copy.deepcopy(doc)
            f(d)
            e = check(d, root, base_ctx)
            print(json.dumps({"control": name, "rejected": bool(e), "first": e[:1]}))
            return bool(e)

        def add_inventoried(d):
            r = copy.deepcopy(d["new_modules"][0])
            r["path"] = "PhysProof/Physics/QFT/FreeField/ScalarField.lean"
            d["new_modules"].append(r)

        def flag_unannotated(d):
            p = d["new_modules"][0]["path"]
            d["summary"]["header_staleness"]["modules"].append(p)
            d["summary"]["header_staleness"]["premise_now_proved_elsewhere"][p] = "mutant"
            d["summary"]["header_staleness"]["count"] += 1

        ok = all([
            mutant("nonexistent_required_concept", lambda d: d["new_modules"][0]["required_concepts"].append("clustering")),
            mutant("existing_id_listed_missing", lambda d: d["new_modules"][0]["missing_concepts"].append("free-field")),
            mutant("wrong_anchor_line", lambda d: d["new_modules"][0]["anchors"][0].__setitem__("line", 1)),
            mutant("wrong_sha256", lambda d: d["new_modules"][0].__setitem__("sha256", "0" * 64)),
            mutant("dropped_module", lambda d: d["new_modules"].pop(0)),
            mutant("already_inventoried_module", add_inventoried),
            mutant("stale_summary_count", lambda d: d["summary"].__setitem__("required_concept_mappings", d["summary"]["required_concept_mappings"] + 1)),
            mutant("flagged_header_without_note", flag_unannotated),
        ])
        # Post-integration simulation: the integrator appends the 52 paths to module_inventory and the
        # parallel task's four entries land. Hard checks read base, so they must still pass.
        live = live_context(root) or {"ids": set(), "inventory": set()}
        sim = {"ids": live["ids"] | {"clustering-of-correlations", "schwartz-space", "forward-tube", "c-star-algebra"},
               "inventory": live["inventory"] | {r["path"] for r in doc["new_modules"]}}
        e = check(doc, root, base_ctx)
        adv = advisory(doc, sim)
        passed = not e and adv["inventoried_live"] == f"{len(doc['new_modules'])}/{len(doc['new_modules'])}"
        print(json.dumps({"control": "post_integration_simulation", "passed": passed, "errors": len(e), "advisory": adv}))
        ok = ok and passed
        rc = rc or (0 if ok else 1)
    return rc


if __name__ == "__main__":
    sys.exit(main())
