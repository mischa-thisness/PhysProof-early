#!/usr/bin/env python3
"""Validate the six new glossary fragments against the base catalogue, read-only.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-15/validate-fragments.py [--main /path/to/main/checkout]

Uses the repository's own checkers (scripts/check-glossary-coverage.py,
scripts/check-glossary-semantic.py and the popup extractor of
scripts/build-glossary.py, loaded without executing that generator's top level).
The existing catalogue is read from Git at BASE. Nothing outside this directory is
written; mutation controls run in a temporary directory that is deleted afterwards.
Writes validation.json beside this script and exits nonzero on any failure.
"""
from __future__ import annotations

import argparse
import ast
import copy
import hashlib
import importlib.util
import json
import re
import shutil
import subprocess
import sys
import tempfile
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parent.parent
OUT_REL = "META/glossary-new-concepts-2026-11-15"
BASE = "b5e30e24cb742c50eb70d94afa2e16f18c66271c"
IDS = ["clustering-of-correlations", "c-star-algebra", "schwartz-space", "forward-tube",
       "e8-root-system", "quantum-error-correcting-code"]
# Names in <code> that are Mathlib declarations or file/module names, not repository declarations.
EXTERNAL_CODE = {"CStarAlgebra", "NonUnitalCStarAlgebra", "CStarRing", "SchwartzMap", "SchwartzMap E F",
                 "RootPairing", "CartanMatrix.E₈", "Test n"}


def load(name: str, path: Path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def popup_extractor():
    """Exec only the class/def nodes that build-glossary.py uses for popup text."""
    tree = ast.parse((WORKTREE / "scripts/build-glossary.py").read_text())
    keep = [n for n in tree.body if isinstance(n, (ast.Import, ast.ImportFrom))
            or (isinstance(n, (ast.ClassDef, ast.FunctionDef)) and n.name in {"Text", "PopupText", "plain",
                                                                               "definition_text"})]
    namespace: dict = {}
    exec(compile(ast.Module(body=keep, type_ignores=[]), "build-glossary-subset", "exec"), namespace)
    return namespace["definition_text"]


def git_show(path: str) -> bytes:
    return subprocess.run(["git", "-C", str(WORKTREE), "show", f"{BASE}:{path}"], check=True,
                          capture_output=True).stdout


def error_keys(result: dict) -> Counter:
    return Counter((e["code"], e.get("term", ""), e["detail"]) for e in result["errors"])


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--main", type=Path, default=None, help="main checkout, read-only, for corpus/drift")
    args = parser.parse_args()
    cov = load("glossary_coverage", WORKTREE / "scripts/check-glossary-coverage.py")
    sem = load("glossary_semantic", WORKTREE / "scripts/check-glossary-semantic.py")
    definition_text = popup_extractor()
    existing = json.loads(git_show("dashboard/src/data/glossary-entries.json"))
    mine = [json.loads((HERE / "entries" / f"{i}.json").read_text()) for i in IDS]
    report: dict = {"base": BASE, "existing_entries": len(existing), "new_entries": len(mine), "checks": {}}
    failures: list[str] = []

    def check(name: str, ok: bool, detail) -> None:
        report["checks"][name] = {"ok": bool(ok), "detail": detail}
        if not ok:
            failures.append(name)

    # 1. Premise: no existing entry already carries these ids or terms.
    existing_ids = {e["id"] for e in existing}
    check("ids-are-new", not (existing_ids & set(IDS)), sorted(existing_ids & set(IDS)))

    # 2. Collision of automatic matching vocabulary (prose and code), normalized as the browser does.
    owner: dict[str, set[str]] = {}
    for e in existing:
        for t in e.get("match_terms", []) + e.get("code_terms", []):
            owner.setdefault(cov.normalize_term(t), set()).add(e["id"])
    collisions, internal = [], Counter()
    for e in mine:
        for t in e["match_terms"] + e.get("code_terms", []):
            k = cov.normalize_term(t)
            internal[k] += 1
            if k in owner:
                collisions.append({"entry": e["id"], "term": t, "existing_owner": sorted(owner[k])})
    dup = [k for k, n in internal.items() if n > 1]
    check("match-term-collisions", not collisions and not dup, {"collisions": collisions, "duplicates": dup,
                                                                 "terms_checked": sum(internal.values())})

    # 3. Structural audit with the repository checker: errors introduced by adding the fragments.
    #    The sparse worktree lacks other entries' receipts, so compare against the same-root baseline.
    baseline = cov.audit_entries(copy.deepcopy(existing), WORKTREE)
    combined = cov.audit_entries(copy.deepcopy(existing) + copy.deepcopy(mine), WORKTREE)
    introduced = error_keys(combined) - error_keys(baseline)
    check("audit-entries-introduced-errors", not introduced,
          {"introduced": [list(k) for k in introduced], "baseline_errors_environment_only": sum(error_keys(baseline).values()),
           "combined_match_terms": combined["match_terms"], "baseline_match_terms": baseline["match_terms"]})
    newly_bound = [i for i in IDS if i not in combined["unreviewed_entries"] and i not in combined["unbound_source_reviews"]]
    check("fragments-count-as-evidence-bound", newly_bound == IDS, {"bound": newly_bound})

    # 4. Version-2 binding of each fragment to its receipt and sources.
    fresh = {e["id"]: cov.review_freshness(e, WORKTREE) for e in mine}
    check("review-freshness", all(r["bound"] and not r["errors"] and not r["stale"] for r in fresh.values()), fresh)

    # 5. Snapshot hashes equal the BASE blobs (and the main checkout's files when given).
    drift = []
    for e in mine:
        for snap in e["review"]["source_snapshots"]:
            base_digest = hashlib.sha256(git_show(snap["path"])).hexdigest()
            row = {"path": snap["path"], "recorded": snap["sha256"], "base": base_digest}
            if args.main:
                row["main_worktree"] = hashlib.sha256((args.main / snap["path"]).read_bytes()).hexdigest()
            if len({row["recorded"], row["base"], row.get("main_worktree", row["base"])}) != 1:
                drift.append(row)
    check("snapshots-equal-base", not drift, drift)

    # 6. Popup definition extraction (the generator raises on a missing definition paragraph).
    popups = {}
    for e in mine:
        text = definition_text(e["html"])
        popups[e["id"]] = {"chars": len(text), "has_intuition": "Fidelity:" in text}
    check("popup-definition", all(p["chars"] > 200 and not p["has_intuition"] for p in popups.values()), popups)
    base_lengths = sorted(len(definition_text(e["html"])) for e in existing)
    base_max = base_lengths[-1]
    check("popup-length-within-base-range", all(p["chars"] <= base_max for p in popups.values()),
          {"base_max": base_max, "base_median": base_lengths[len(base_lengths) // 2],
           "base_p99": base_lengths[int(0.99 * len(base_lengths))],
           "new": {i: p["chars"] for i, p in popups.items()}})

    # 7. Semantic link lint: visible link text naming a catalogued concept must target that concept.
    catalog = sem.catalog_terms(existing + mine)
    with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as handle:
        handle.write("\n".join(e["html"] for e in mine))
        scratch = handle.name
    try:
        findings = sem.lint_file(scratch, catalog=catalog)
    finally:
        Path(scratch).unlink()
    check("semantic-links", not findings, findings)

    # 8. Every repository declaration named in <code> exists in that entry's BASE sources.
    def unresolved_names(entries: list[dict]) -> list[dict]:
        missing = []
        for e in entries:
            local = [p for p in e["source_references"]]
            corpus = "\n".join(git_show(p).decode() for p in local)
            for name in re.findall(r"<code>([^<]+)</code>", e["html"]):
                if name in EXTERNAL_CODE or name.startswith("PhysProof/") or name.endswith(".lean"):
                    continue
                if any(name in p for p in local):
                    continue
                leaf = name.split(".")[-1]
                if not re.search(r"(?<![\w'])" + re.escape(leaf) + r"(?![\w'])", corpus):
                    missing.append({"entry": e["id"], "name": name})
        return missing

    unresolved = unresolved_names(mine)
    names_checked = sum(len(re.findall(r"<code>([^<]+)</code>", e["html"])) for e in mine)
    check("code-names-resolve", not unresolved, {"unresolved": unresolved, "code_spans_checked": names_checked})

    # 8b. A sentence about a repository module family must be bound to a hashed source of that family, so a
    #     later edit there marks the review stale. Module names are read from the BASE tree (leaf stems and
    #     directories of at least eight characters); a mention is a CamelCase word (two or more capitals, so
    #     plain words such as 'Euclidean' or 'Wightman' are not modules) that begins some module name.
    #     'HaPPY' names the HaPPYCode record of TensorNetwork.lean.
    tree = subprocess.run(["git", "-C", str(WORKTREE), "ls-tree", "-r", "--name-only", BASE, "PhysProof"],
                          check=True, capture_output=True, text=True).stdout.split()
    stems = {part.removesuffix(".lean") for path in tree for part in path.split("/")[1:]}
    stems = {t for t in stems if len(t) >= 8 and t[0].isupper()} - {"PhysProof"}
    aliases = {"HaPPY": "Foundations/Pregeometry/TensorNetwork.lean"}

    def unbound_mentions(entries: list[dict]) -> list[dict]:
        found = []
        for e in entries:
            prose = re.sub(r'<p class="entry-references">.*?</p>', "", e["html"], flags=re.S)
            prose = re.sub(r"<[^>]+>", " ", prose)
            bound = [snap["path"] for snap in e["review"]["source_snapshots"]]
            words = set(re.findall(r"[A-Za-z][A-Za-z0-9]+", prose))
            for word in sorted(words):
                camel = len(word) >= 8 and sum(ch.isupper() for ch in word) >= 2
                family = [t for t in stems if t.startswith(word)] if camel else []
                needle = aliases.get(word) or (word if family else None)
                if needle and not any(needle in path for path in bound):
                    found.append({"entry": e["id"], "mention": word, "needs_bound_source_matching": needle})
        return found

    unbound = unbound_mentions(mine)
    check("prose-module-mentions-bound", not unbound, unbound)

    # 9. Mutation controls: each mutant must be rejected by the same instruments.
    controls = []

    def control(name: str, rejected: bool, observed) -> None:
        controls.append({"name": name, "expected": "rejected", "observed": observed, "rejected": rejected})

    m = copy.deepcopy(mine[0]); m["match_terms"].append("cluster expansion")
    r = cov.audit_entries(copy.deepcopy(existing) + [m] + copy.deepcopy(mine[1:]), WORKTREE)
    hit = [e for e in r["errors"] if e["code"] == "ambiguous-match-term" and "cluster expansion" in e["detail"]]
    control("collision-mutant: add 'cluster expansion' to clustering-of-correlations", bool(hit), hit)

    m = copy.deepcopy(mine[3]); m["html"] = m["html"].replace("open forward light cone", "closed forward light cone", 1)
    r = cov.review_freshness(m, WORKTREE)
    control("wording-mutant: forward-tube open->closed cone after review", bool(r["stale"]), r["stale"])

    m = copy.deepcopy(mine[4]); m["match_terms"] = m["match_terms"] + ["E8"]
    r = cov.review_freshness(m, WORKTREE)
    control("matching-mutant: add bare 'E8' to e8-root-system after review", bool(r["stale"]), r["stale"])

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        e = mine[5]
        receipt_path = e["review"]["receipt"]["path"]
        for rel in [receipt_path] + [s["path"] for s in e["review"]["source_snapshots"]]:
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(WORKTREE / rel, root / rel)
        clean = cov.review_freshness(e, root)
        tampered = (root / receipt_path).read_text().replace("new-source-reviewed-concept", "source-verified")
        (root / receipt_path).write_text(tampered)
        r = cov.review_freshness(e, root)
        control("receipt-tamper-mutant: QEC receipt disposition edited after hashing (clean copy first)",
                bool(r["errors"]) and clean["bound"] and not clean["errors"], {"clean_copy": clean, "tampered": r["errors"]})
        src = root / e["review"]["source_snapshots"][0]["path"]
        src.write_bytes(src.read_bytes() + b"\n-- mutant\n")
        (root / receipt_path).write_bytes((WORKTREE / receipt_path).read_bytes())
        r = cov.review_freshness(e, root)
        control("source-drift-mutant: append a line to ThreeQutritErasureCode.lean", bool(r["stale"]), r["stale"])
        src.write_bytes((WORKTREE / e["review"]["source_snapshots"][0]["path"]).read_bytes())
        happy = next(snap["path"] for snap in e["review"]["source_snapshots"] if snap["path"].endswith("TensorNetwork.lean"))
        (root / happy).write_text((root / happy).read_text().replace(
            "opaque IsPerfectHaPPY", "def IsPerfectHaPPY (numBulk numBoundary bondDim : ℕ) : Prop := True\n-- was: opaque IsPerfectHaPPY", 1))
        r = cov.review_freshness(e, root)
        control("happy-discharge-mutant: replace the opaque IsPerfectHaPPY in TensorNetwork.lean; QEC review must go stale",
                bool(r["stale"]), r["stale"])

    m = copy.deepcopy(mine[5])
    m["review"]["source_snapshots"] = [snap for snap in m["review"]["source_snapshots"]
                                       if not snap["path"].endswith("TensorNetwork.lean")]
    r = unbound_mentions([m])
    control("unbound-mention-mutant: drop TensorNetwork.lean from the QEC snapshots", bool(r), r)
    m = copy.deepcopy(mine[3])
    m["review"]["source_snapshots"] = [snap for snap in m["review"]["source_snapshots"] if "/TubeDensity/" not in snap["path"]]
    r = unbound_mentions([m])
    control("unbound-mention-mutant: drop TubeDensity/Reduction.lean from the forward-tube snapshots", bool(r), r)

    bad = sem.catalog_terms(existing + mine)
    with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as handle:
        handle.write('<a href="#spectral-gap">mass gap</a>')
        scratch = handle.name
    try:
        f = sem.lint_file(scratch, catalog=bad)
    finally:
        Path(scratch).unlink()
    control("semantic-mutant: 'mass gap' linked to #spectral-gap", bool(f), f)

    m = copy.deepcopy(mine[0])
    scope = re.search(r'<p class="entry-scope">.*?</p>', m["html"], flags=re.S).group(0)
    m["html"] = m["html"].replace(scope, scope + "\n" + scope, 1)
    grown = len(definition_text(m["html"]))
    control("length-mutant: repeat one clustering scope paragraph (popup must exceed the base maximum)",
            grown > base_max, {"chars": grown, "base_max": base_max})

    m = copy.deepcopy(mine[0]); m["html"] = m["html"].replace('class="entry-definition"', 'class="entry-scope"', 1)
    r = cov.audit_entries([m], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "definition-count"]
    control("markup-mutant: remove the entry-definition paragraph", bool(hit), hit)
    m = copy.deepcopy(mine[1]); m["html"] = m["html"].replace("exists_four_exponentials", "exists_three_exponentials", 1)
    r = unresolved_names([m])
    control("declaration-mutant: cite nonexistent exists_three_exponentials in c-star-algebra", bool(r), r)
    report["controls"] = controls
    check("mutation-controls-all-rejected", all(c["rejected"] for c in controls), [c["name"] for c in controls if not c["rejected"]])

    # 10. Advisory coverage records: ids resolve once the fragments are inserted, hashes match BASE,
    #     and merging the three domain records clears exactly their unmapped-domain findings.
    proposals_path = HERE / "coverage-proposals.json"
    if proposals_path.exists():
        proposals = json.loads(proposals_path.read_text())
        ids_after = existing_ids | set(IDS)
        bad_terms = [(r["path"], t) for r in proposals["advisory_module_concept_links"]
                     for t in r["required_concepts"] if t not in ids_after]
        bad_terms += [(p, t) for p, r in proposals["source_domains_with_new_ids"].items()
                      for t in r["terms"] if t not in ids_after]
        bad_hash = [r["path"] for r in proposals["advisory_module_concept_links"]
                    if hashlib.sha256(git_show(r["path"])).hexdigest() != r["sha256"]]
        mapping = json.loads(git_show("dashboard/src/data/glossary-coverage.json"))
        inventory = cov.discover(WORKTREE)
        before = cov.audit_mapping(copy.deepcopy(mapping), ids_after, inventory, WORKTREE)
        merged = copy.deepcopy(mapping)
        merged["source_domains"].update(proposals["source_domains_with_new_ids"])
        after = cov.audit_mapping(merged, ids_after, inventory, WORKTREE)
        cleared = error_keys(before) - error_keys(after)
        added = error_keys(after) - error_keys(before)
        expected = {("unmapped-domain", "", p) for p in proposals["source_domains_with_new_ids"]}
        check("coverage-proposals", not bad_terms and not bad_hash and set(cleared) == expected and not added,
              {"unknown_terms": bad_terms, "hash_mismatch": bad_hash,
               "cleared": [list(k) for k in cleared], "added": [list(k) for k in added],
               "hard_coverage_errors_before": sum(error_keys(before).values()),
               "hard_coverage_errors_after": sum(error_keys(after).values())})

    # 11. Corpus reach (read-only, main checkout): lexical mentions only, not a definition review.
    if args.main:
        corpus = cov.corpus_report(existing + mine, args.main)
        report["corpus_reach"] = {i: corpus["term_occurrences"].get(i, 0) for i in IDS}
        report["corpus_files"] = corpus["file_count"]

    report["failures"] = failures
    (HERE / "validation.json").write_text(json.dumps(report, indent=1, ensure_ascii=False, default=str) + "\n")
    print(json.dumps({"failures": failures, "checks": {k: v["ok"] for k, v in report["checks"].items()},
                      "controls": [(c["name"], c["rejected"]) for c in controls],
                      "corpus_reach": report.get("corpus_reach")}, indent=1, ensure_ascii=False))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
