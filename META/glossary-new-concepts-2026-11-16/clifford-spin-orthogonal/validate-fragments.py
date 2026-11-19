#!/usr/bin/env python3
"""Validate the four clifford-spin-orthogonal glossary fragments against the base catalogue, read-only.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/clifford-spin-orthogonal/validate-fragments.py \
      [--main /path/to/main/checkout] [--siblings /path/to/worktrees/parent]

Uses the repository's own checkers (scripts/check-glossary-coverage.py,
scripts/check-glossary-semantic.py and the popup extractor of
scripts/build-glossary.py, loaded without executing that generator's top level).
The existing catalogue is read from Git at BASE. Nothing outside this directory is
written; mutation controls run in a temporary directory that is deleted afterwards.
--siblings scans other wave-2 glossary worktrees' entry fragments, read-only, for id and
matching-term collisions (advisory: those packages may change before integration).
Writes validation.json beside this script and exits nonzero on any failure.
Adapted from META/glossary-new-concepts-2026-11-15/validate-fragments.py.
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
WORKTREE = HERE.parent.parent.parent
OUT_REL = "META/glossary-new-concepts-2026-11-16/clifford-spin-orthogonal"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
IDS = ["clifford-algebra", "chiral-spinor", "exterior-algebra", "special-orthogonal-group"]
# Names in <code> that are not repository declarations (none needed: every Mathlib name cited also
# occurs lexically in the bound sources, and the scratch replay checked them with #check).
EXTERNAL_CODE: set[str] = set()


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
    parser.add_argument("--siblings", type=Path, default=None, help="parent of sibling wave-2 worktrees")
    args = parser.parse_args()
    cov = load("glossary_coverage", WORKTREE / "scripts/check-glossary-coverage.py")
    sem = load("glossary_semantic", WORKTREE / "scripts/check-glossary-semantic.py")
    definition_text = popup_extractor()
    existing = json.loads(git_show("dashboard/src/data/glossary-entries.json"))
    mine = [json.loads((HERE / "entries" / f"{i}.json").read_text()) for i in IDS]
    by_id = {e["id"]: e for e in mine}
    report: dict = {"base": BASE, "existing_entries": len(existing), "new_entries": len(mine), "checks": {}}
    failures: list[str] = []

    def check(name: str, ok: bool, detail) -> None:
        report["checks"][name] = {"ok": bool(ok), "detail": detail}
        if not ok:
            failures.append(name)

    # 1. Premise: no existing entry already carries these ids.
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

    # 2b. Terms the work item reserves for other entries are absent (normalized).
    reserved = {"spinor": "spin-spinor", "spinors": "spin-spinor", "spinor representation": "spin-group-spinor",
                "spin(n)": "spin-group-spinor", "spin group": "spin-group-spinor",
                "exterior power": "symmetric-exterior-power", "anticommutator": "ccr-car",
                "double cover": "covering-map (wave-2 proposal)", "universal cover": "covering-map (wave-2 proposal)",
                "simply connected": "covering-map (wave-2 proposal)", "reflection": "reflection-positivity / e8",
                "cartan": "four senses (roots-cartan-simple package)"}
    taken = [{"entry": e["id"], "term": t, "reserved_for": reserved[cov.normalize_term(t)]}
             for e in mine for t in e["match_terms"] + e.get("code_terms", []) if cov.normalize_term(t) in reserved]
    check("reserved-terms-absent", not taken, taken)

    # 3. Structural audit with the repository checker: errors introduced by adding the fragments.
    #    The sparse worktree lacks other entries' receipts, so compare against the same-root baseline.
    baseline = cov.audit_entries(copy.deepcopy(existing), WORKTREE)
    combined = cov.audit_entries(copy.deepcopy(existing) + copy.deepcopy(mine), WORKTREE)
    introduced = error_keys(combined) - error_keys(baseline)
    check("audit-entries-introduced-errors", not introduced,
          {"introduced": [list(k) for k in introduced], "baseline_errors_environment_only": sum(error_keys(baseline).values()),
           "combined_match_terms": combined["match_terms"], "baseline_match_terms": baseline["match_terms"]})
    if args.main:
        # The baseline errors above come from the sparse worktree (other entries' receipts live in META/,
        # which it omits). The same BASE catalogue audited against the full main checkout shows that.
        main_baseline = cov.audit_entries(copy.deepcopy(existing), args.main)
        report["baseline_errors_in_main_checkout"] = {"errors": sum(error_keys(main_baseline).values()),
                                                      "codes": sorted(Counter(e["code"] for e in main_baseline["errors"]).items())}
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
    #     later edit there marks the review stale (precedent check 8b, same rule: CamelCase words of at least
    #     eight characters with two or more capitals that begin a module stem of the BASE tree).
    tree = subprocess.run(["git", "-C", str(WORKTREE), "ls-tree", "-r", "--name-only", BASE, "PhysProof"],
                          check=True, capture_output=True, text=True).stdout.split()
    stems = {part.removesuffix(".lean") for path in tree for part in path.split("/")[1:]}
    stems = {t for t in stems if len(t) >= 8 and t[0].isupper()} - {"PhysProof"}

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
                if family and not any(word in path for path in bound):
                    found.append({"entry": e["id"], "mention": word, "needs_bound_source_matching": word})
        return found

    unbound = unbound_mentions(mine)
    check("prose-module-mentions-bound", not unbound, unbound)

    # 8c. Cross-links: every in-page link resolves among BASE ids plus these four; record which links are
    #     internal to the package (the four must be inserted together, see control 12).
    hrefs = {e["id"]: sorted(set(re.findall(r'href="#([^"]+)"', e["html"]))) for e in mine}
    internal_links = {i: [h for h in hs if h in IDS] for i, hs in hrefs.items()}
    unknown = {i: [h for h in hs if h not in existing_ids and h not in IDS] for i, hs in hrefs.items()}
    check("cross-links-resolve", not any(unknown.values()),
          {"links": hrefs, "internal_to_package": internal_links, "unknown": unknown})

    # 9. Mutation controls: each mutant must be rejected by the same instruments.
    controls = []

    def control(name: str, rejected: bool, observed) -> None:
        controls.append({"name": name, "expected": "rejected", "observed": observed, "rejected": rejected})

    def audit_with(replacement: dict) -> dict:
        rows = [replacement if e["id"] == replacement["id"] else e for e in mine]
        return cov.audit_entries(copy.deepcopy(existing) + copy.deepcopy(rows), WORKTREE)

    m = copy.deepcopy(by_id["exterior-algebra"]); m["match_terms"].append("exterior power")
    r = audit_with(m)
    hit = [e for e in r["errors"] if e["code"] == "ambiguous-match-term" and e["detail"] == "exterior power"]
    control("collision-mutant: add 'exterior power' to exterior-algebra", bool(hit), hit)

    m = copy.deepcopy(by_id["chiral-spinor"]); m["match_terms"].append("spinor")
    r = audit_with(m)
    hit = [e for e in r["errors"] if e["code"] == "ambiguous-match-term" and e["detail"] == "spinor"]
    control("collision-mutant: add bare 'spinor' to chiral-spinor", bool(hit), hit)

    m = copy.deepcopy(by_id["chiral-spinor"])
    assert "two inequivalent irreducible" in m["html"]
    m["html"] = m["html"].replace("two inequivalent irreducible", "two equivalent irreducible", 1)
    r = cov.review_freshness(m, WORKTREE)
    control("wording-mutant: chiral-spinor 'inequivalent' -> 'equivalent' after review", bool(r["stale"]), r["stale"])

    m = copy.deepcopy(by_id["special-orthogonal-group"]); m["match_terms"] = m["match_terms"] + ["double cover"]
    r = cov.review_freshness(m, WORKTREE)
    control("matching-mutant: add 'double cover' to special-orthogonal-group after review", bool(r["stale"]), r["stale"])

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        e = by_id["special-orthogonal-group"]
        receipt_path = e["review"]["receipt"]["path"]
        for rel in [receipt_path] + [s["path"] for s in e["review"]["source_snapshots"]]:
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(WORKTREE / rel, root / rel)
        clean = cov.review_freshness(e, root)
        tampered = (root / receipt_path).read_text().replace("new-source-reviewed-concept", "source-verified")
        (root / receipt_path).write_text(tampered)
        r = cov.review_freshness(e, root)
        control("receipt-tamper-mutant: SO(n) receipt disposition edited after hashing (clean copy first)",
                bool(r["errors"]) and clean["bound"] and not clean["errors"], {"clean_copy": clean, "tampered": r["errors"]})
        (root / receipt_path).write_bytes((WORKTREE / receipt_path).read_bytes())
        kernel = root / "PhysProof/Algebra/LieGroup/EuclideanSpinActionKernel.lean"
        original = kernel.read_text()
        assert "((toSpecialOrthogonal n).ker : Set (Spin n)) = {1, minusOne i}" in original
        kernel.write_text(original.replace("((toSpecialOrthogonal n).ker : Set (Spin n)) = {1, minusOne i}",
                                           "((toSpecialOrthogonal n).ker : Set (Spin n)) ⊆ {1, minusOne i}", 1))
        r = cov.review_freshness(e, root)
        control("statement-drift-mutant: weaken toSpecialOrthogonal_kernel_set (= to ⊆); SO(n) review must go stale",
                bool(r["stale"]), r["stale"])
        kernel.write_text(original)

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        e = by_id["chiral-spinor"]
        for rel in [e["review"]["receipt"]["path"]] + [s["path"] for s in e["review"]["source_snapshots"]]:
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(WORKTREE / rel, root / rel)
        spinor = root / "PhysProof/Algebra/LieGroup/EuclideanSpin10Spinor.lean"
        text = spinor.read_text()
        assert "(hT : ∀ g, T.comp (chiralRep false g) = (chiralRep true g).comp T) : T = 0" in text
        spinor.write_text(text.replace("(hT : ∀ g, T.comp (chiralRep false g) = (chiralRep true g).comp T) : T = 0",
                                       "(hT : ∀ g, T.comp (chiralRep false g) = (chiralRep true g).comp T) : True", 1))
        r = cov.review_freshness(e, root)
        control("statement-drift-mutant: chiral_intertwiner_zero concluding True; chiral-spinor review must go stale",
                bool(r["stale"]), r["stale"])

    m = copy.deepcopy(by_id["clifford-algebra"])
    m["review"]["source_snapshots"] = [snap for snap in m["review"]["source_snapshots"]
                                       if not snap["path"].endswith("EuclideanSpin10Spinor.lean")]
    r = unbound_mentions([m])
    control("unbound-mention-mutant: drop EuclideanSpin10Spinor.lean from the clifford-algebra snapshots", bool(r), r)

    with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as handle:
        handle.write('<a href="#chiral-spinor">spinor</a>')
        scratch = handle.name
    try:
        f = sem.lint_file(scratch, catalog=catalog)
    finally:
        Path(scratch).unlink()
    control("semantic-mutant: 'spinor' linked to #chiral-spinor", bool(f), f)

    m = copy.deepcopy(by_id["special-orthogonal-group"])
    scope = re.search(r'<p class="entry-scope">.*?</p>', m["html"], flags=re.S).group(0)
    m["html"] = m["html"].replace(scope, scope + "\n" + scope, 1)
    grown = len(definition_text(m["html"]))
    control("length-mutant: repeat one SO(n) scope paragraph (popup must exceed the base maximum)",
            grown > base_max, {"chars": grown, "base_max": base_max})

    m = copy.deepcopy(by_id["exterior-algebra"]); m["html"] = m["html"].replace('class="entry-definition"', 'class="entry-scope"', 1)
    r = cov.audit_entries([m], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "definition-count"]
    control("markup-mutant: remove the exterior-algebra entry-definition paragraph", bool(hit), hit)

    m = copy.deepcopy(by_id["chiral-spinor"])
    m["html"] = m["html"].replace("chiral_intertwiner_zero", "chiral_intertwiner_iso", 1)
    r = unresolved_names([m])
    control("declaration-mutant: cite nonexistent chiral_intertwiner_iso in chiral-spinor", bool(r), r)

    subset = [e for e in mine if e["id"] != "clifford-algebra"]
    r = cov.audit_entries(copy.deepcopy(existing) + copy.deepcopy(subset), WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "broken-cross-reference" and x["detail"] == "#clifford-algebra"]
    control("subset-mutant: insert three fragments without clifford-algebra (links must break)", bool(hit), hit)
    report["controls"] = controls
    check("mutation-controls-all-rejected", all(c["rejected"] for c in controls), [c["name"] for c in controls if not c["rejected"]])

    # 10. Advisory: sibling wave-2 glossary packages (read-only; they may change before integration).
    if args.siblings:
        rows, clash = [], []
        mine_terms = {cov.normalize_term(t): e["id"] for e in mine for t in e["match_terms"] + e.get("code_terms", [])}
        for path in sorted(args.siblings.glob("claude-gloss-*/META/glossary-*-2026-11-16/*/entries/*.json")):
            if "clifford-spin-orthogonal" in path.parts[-3]:
                continue
            other = json.loads(path.read_text())
            terms = other.get("match_terms", []) + other.get("code_terms", [])
            hits = [t for t in terms if cov.normalize_term(t) in mine_terms]
            rows.append({"id": other.get("id"), "package": path.parts[-3], "terms": len(terms)})
            if other.get("id") in IDS or hits:
                clash.append({"id": other.get("id"), "package": path.parts[-3], "terms": hits})
        report["siblings"] = {"fragments_scanned": len(rows), "rows": rows, "clashes": clash}
        check("sibling-collisions-advisory", not clash, clash)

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
