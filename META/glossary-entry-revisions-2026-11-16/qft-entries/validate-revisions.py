#!/usr/bin/env python3
"""Validate the three revised glossary entries against the base catalogue, read-only.

Run from the worktree root:
  python3 META/glossary-entry-revisions-2026-11-16/qft-entries/validate-revisions.py [--main /path/to/main]

Uses the repository's own checkers (scripts/check-glossary-coverage.py,
scripts/check-glossary-semantic.py and the popup extractor of scripts/build-glossary.py,
loaded without executing that generator's top level). The base catalogue and base sources are
read from Git at BASE. Nothing outside this directory is written; mutation controls run on
in-memory copies or in a temporary directory that is deleted afterwards. Writes
validation.json beside this script and exits nonzero on any failed check.
"""
from __future__ import annotations

import argparse
import ast
import copy
import difflib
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
WORKTREE = HERE.parents[2]
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
IDS = ["wightman", "cluster-expansion", "forward-tube"]
UNCHANGED_FIELDS = ("id", "title", "category", "aliases", "match_terms", "code_terms")
# <code> spans that are file names, not declarations.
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
    return namespace["definition_text"], namespace["plain"]


def git_show(path: str) -> bytes:
    return subprocess.run(["git", "-C", str(WORKTREE), "show", f"{BASE}:{path}"], check=True,
                          capture_output=True).stdout


def error_keys(result: dict) -> Counter:
    return Counter((e["code"], e.get("term", ""), e["detail"]) for e in result["errors"])


def decl_line(text: str, kind: str, name: str) -> int | None:
    m = re.search(rf"^{kind} {re.escape(name)}\b", text, re.M)
    return text.count("\n", 0, m.start()) + 1 if m else None


def premises(fsst: str, fcl: str, cpt: str) -> dict:
    """The work item's cited facts, measured on the given texts."""
    fcl_lines = fcl.splitlines()
    not_claimed = "\n".join(fcl_lines[62:75])  # lines 63-75, 1-based
    return {
        "FreeScalarSchwartzTie:632 zeroFieldTheory_schwartzTwoPointTie": decl_line(fsst, "theorem", "zeroFieldTheory_schwartzTwoPointTie") == 632,
        "FreeScalarSchwartzTie:641 zeroFieldTheory_euclidean_massGap": decl_line(fsst, "theorem", "zeroFieldTheory_euclidean_massGap") == 641,
        "ForwardConeLaplace:63-75 is the 'What is not claimed' list and disclaims retirement":
            "What is not claimed" in not_claimed and "Nothing here retires `wightman_forward_tube_analyticity_axiom`" in not_claimed,
        "CPTTheorem still declares the axiom": decl_line(cpt, "axiom", "wightman_forward_tube_analyticity_axiom") is not None,
    }


def removed(old: str, new: str) -> list[str]:
    """Word-level segments of `old` that `new` deletes or replaces (insertions are not removals)."""
    a, b = re.findall(r"\S+|\s+", old), re.findall(r"\S+|\s+", new)
    ops = difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes()
    return ["".join(a[i1:i2]) for tag, i1, i2, _, _ in ops if tag in ("delete", "replace") and "".join(a[i1:i2]).strip()]


def apply_changes(html: str, changes: list[dict]) -> tuple[str, list[str]]:
    problems = []
    for change in changes:
        n = html.count(change["old"])
        if n != 1:
            problems.append(f"anchor occurs {n} times: {change['old'][:60]!r}")
            continue
        html = html.replace(change["old"], change["new"], 1)
    return html, problems


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--main", type=Path, default=None, help="main checkout, read-only, for drift and staleness")
    args = parser.parse_args()
    cov = load("glossary_coverage", WORKTREE / "scripts/check-glossary-coverage.py")
    sem = load("glossary_semantic", WORKTREE / "scripts/check-glossary-semantic.py")
    definition_text, plain = popup_extractor()
    base_list = json.loads(git_show("dashboard/src/data/glossary-entries.json"))
    base = {e["id"]: e for e in base_list}
    mine = [json.loads((HERE / "entries" / f"{i}.json").read_text()) for i in IDS]
    receipts = {i: json.loads((HERE / "reviews" / f"{i}.json").read_text()) for i in IDS}
    replaced = [next((m for m in mine if m["id"] == e["id"]), e) for e in base_list]
    report: dict = {"base": BASE, "base_entries": len(base_list), "revised": IDS, "checks": {}}
    failures: list[str] = []

    def check(name: str, ok: bool, detail) -> None:
        report["checks"][name] = {"ok": bool(ok), "detail": detail}
        if not ok:
            failures.append(name)

    # 1. Premises: the entries exist at BASE, mass-gap is untouched, and the cited source facts hold.
    fsst = git_show("PhysProof/Physics/QFT/FreeField/FreeScalarSchwartzTie.lean").decode()
    fcl = git_show("PhysProof/Analysis/ComplexAnalysis/ForwardConeLaplace.lean").decode()
    cpt = git_show("PhysProof/Physics/QFT/Axioms/CPTTheorem.lean").decode()
    facts = premises(fsst, fcl, cpt)
    check("premises", all(i in base for i in IDS) and "mass-gap" not in IDS and all(facts.values()),
          {"ids_at_base": [i for i in IDS if i in base], "mass_gap_excluded": "mass-gap" not in IDS, **facts})

    # 2. Only html, source_references, editorial_review and review may differ from the base entry.
    drift = {e["id"]: [f for f in UNCHANGED_FIELDS if e.get(f) != base[e["id"]].get(f)] for e in mine}
    extra = {e["id"]: sorted(set(e) ^ set(base[e["id"]])) for e in mine}
    check("unchanged-fields", not any(drift.values()) and not any(extra.values()), {"drift": drift, "key_set_delta": extra})

    # 3. The recorded change list reproduces the new html exactly from the base html.
    repro = {}
    for e in mine:
        rebuilt, problems = apply_changes(base[e["id"]]["html"], receipts[e["id"]]["evidence"]["changes"])
        repro[e["id"]] = {"reproduces": rebuilt == e["html"], "problems": problems,
                          "changes": len(receipts[e["id"]]["evidence"]["changes"]),
                          "removed_text": [removed(c["old"], c["new"]) for c in receipts[e["id"]]["evidence"]["changes"]
                                           if removed(c["old"], c["new"])]}
    check("changes-reproduce-html", all(r["reproduces"] and not r["problems"] for r in repro.values()), repro)
    check("receipt-base-fingerprint", all(receipts[i]["evidence"]["base_content_sha256"] == cov.entry_fingerprint(base[i])
                                          for i in IDS), {i: receipts[i]["evidence"]["base_content_sha256"][:12] for i in IDS})

    # 4. Structural audit with the repository checker: errors introduced by the replacement.
    #    The sparse worktree lacks other entries' receipts, so compare against the same-root baseline.
    baseline = cov.audit_entries(copy.deepcopy(base_list), WORKTREE)
    combined = cov.audit_entries(copy.deepcopy(replaced), WORKTREE)
    introduced = error_keys(combined) - error_keys(baseline)
    check("audit-entries-introduced-errors", not introduced,
          {"introduced": [list(k) for k in introduced], "baseline_errors_environment_only": sum(error_keys(baseline).values()),
           "combined_errors": sum(error_keys(combined).values()),
           "match_terms": [baseline["match_terms"], combined["match_terms"]]})
    bound = [i for i in IDS if i not in combined["unreviewed_entries"] and i not in combined["unbound_source_reviews"]]
    check("revised-entries-evidence-bound", bound == IDS, {"bound": bound})

    # 5. Version-2 binding of each revision to its receipt and sources.
    fresh = {e["id"]: cov.review_freshness(e, WORKTREE) for e in mine}
    check("review-freshness", all(r["bound"] and not r["errors"] and not r["stale"] for r in fresh.values()), fresh)

    # 6. Snapshot hashes equal the BASE blobs (and the main checkout's files when given).
    drift_rows = []
    for e in mine:
        for snap in e["review"]["source_snapshots"]:
            row = {"path": snap["path"], "recorded": snap["sha256"], "base": hashlib.sha256(git_show(snap["path"])).hexdigest()}
            if args.main:
                row["main_worktree"] = hashlib.sha256((args.main / snap["path"]).read_bytes()).hexdigest()
            if len({row["recorded"], row["base"], row.get("main_worktree", row["base"])}) != 1:
                drift_rows.append(row)
    check("snapshots-equal-base", not drift_rows, drift_rows)

    # 7. Popup text: extraction works, no analogy leaks into it, and growth is only the added text.
    popups = {}
    for e in mine:
        old_len, new_len = len(definition_text(base[e["id"]]["html"])), len(definition_text(e["html"]))
        added = sum(len(plain(c["new"])) for c in receipts[e["id"]]["evidence"]["changes"])
        popups[e["id"]] = {"base_chars": old_len, "new_chars": new_len, "growth": new_len - old_len,
                           "added_plain_chars": added, "has_intuition": "Fidelity:" in definition_text(e["html"])}
    base_lengths = sorted(len(definition_text(e["html"])) for e in base_list)
    check("popup-definition", all(p["new_chars"] > 200 and not p["has_intuition"] and 0 < p["growth"] <= p["added_plain_chars"]
                                  for p in popups.values()), popups)
    # Reported, not gated: keeping un-contradicted text verbatim can push a popup past the old maximum.
    report["popup_length_report"] = {"base_max": base_lengths[-1], "base_p99": base_lengths[int(0.99 * len(base_lengths))],
                                     "base_median": base_lengths[len(base_lengths) // 2],
                                     "exceeds_base_max": [i for i, p in popups.items() if p["new_chars"] > base_lengths[-1]],
                                     "new": {i: p["new_chars"] for i, p in popups.items()}}

    # 8. Semantic link lint: visible link text naming a catalogued concept must target that concept.
    catalog = sem.catalog_terms(replaced)

    def lint(html: str) -> list:
        with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as handle:
            handle.write(html)
            scratch = handle.name
        try:
            return sem.lint_file(scratch, catalog=catalog)
        finally:
            Path(scratch).unlink()

    findings = lint("\n".join(e["html"] for e in mine))
    check("semantic-links", not findings, findings)
    ce = next(e for e in mine if e["id"] == "cluster-expansion")
    check("cross-reference-present", '<a href="#clustering-of-correlations">cluster property</a>' in ce["html"]
          and "cluster property" in base["clustering-of-correlations"]["match_terms"]
          and "#cluster-expansion" in base["clustering-of-correlations"]["html"],
          "cluster-expansion links to clustering-of-correlations by one of its match terms; the reverse link exists at BASE")

    # 9. Every repository declaration named in <code> exists in that entry's BASE local sources.
    def unresolved_names(entries: list[dict]) -> list[dict]:
        missing = []
        for e in entries:
            local = [p for p in e["source_references"] if not p.startswith("https://")]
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
    check("code-names-resolve", not unresolved,
          {"unresolved": unresolved, "code_spans_checked": sum(len(re.findall(r"<code>([^<]+)</code>", e["html"])) for e in mine)})

    # 10. A prose mention of a repository module family must be bound to a hashed source of that family
    #     (the glossary-new-concepts-2026-11-15 rule), tightened: a mention that is exactly a module or
    #     directory name must be bound to a path with that exact component, so ForwardConeLaplaceW3.lean
    #     does not stand in for ForwardConeLaplace.lean.
    tree = subprocess.run(["git", "-C", str(WORKTREE), "ls-tree", "-r", "--name-only", BASE, "PhysProof"],
                          check=True, capture_output=True, text=True).stdout.split()
    stems = {part.removesuffix(".lean") for path in tree for part in path.split("/")[1:]}
    stems = {t for t in stems if len(t) >= 8 and t[0].isupper()} - {"PhysProof"}

    def unbound_mentions(entries: list[dict]) -> list[dict]:
        found = []
        for e in entries:
            prose = re.sub(r'<p class="entry-references">.*?</p>', "", e["html"], flags=re.S)
            prose = re.sub(r"<p><a [^>]*>Source: [^<]*</a></p>", "", prose)
            prose = re.sub(r"<[^>]+>", " ", prose)
            bound_paths = [snap["path"] for snap in e["review"]["source_snapshots"]]
            for word in sorted(set(re.findall(r"[A-Za-z][A-Za-z0-9]+", prose))):
                camel = len(word) >= 8 and sum(ch.isupper() for ch in word) >= 2
                family = [t for t in stems if t.startswith(word)] if camel else []
                if not family:
                    continue
                if word in stems:
                    ok = any(word in [c.removesuffix(".lean") for c in path.split("/")] for path in bound_paths)
                else:
                    ok = any(word in path for path in bound_paths)
                if not ok:
                    found.append({"entry": e["id"], "mention": word, "exact_component": word in stems,
                                  "family": sorted(family)[:3]})
        return found

    unbound = unbound_mentions(mine)
    check("prose-module-mentions-bound", not unbound, unbound)

    # 11. Instrument on real data: at BASE the wightman review is stale (WightmanAxioms.lean changed after
    #     its 2026-10-11 review); the revision is fresh. Needs the main checkout for the old receipts.
    if args.main:
        base_fresh = {i: cov.review_freshness(base[i], args.main) for i in IDS}
        report["base_review_freshness_at_main"] = base_fresh
        check("base-staleness-instrument", bool(base_fresh["wightman"]["stale"])
              and not base_fresh["forward-tube"]["stale"] and not base_fresh["cluster-expansion"]["stale"]
              and all(not fresh[i]["stale"] for i in IDS),
              {i: base_fresh[i]["stale"] for i in IDS})
        main_audit = cov.audit_entries(json.loads((args.main / "dashboard/src/data/glossary-entries.json").read_text()), args.main)
        before = main_audit["stale_reviews"]
        report["main_catalogue_stale_reviews"] = {
            "before": len(before), "after_if_merged": len([s for s in before if s not in IDS]),
            "revised_ids_stale_before": [s for s in before if s in IDS],
            "note": "Count of entries whose v2 review is stale against main's working tree (source drift across the "
                    "catalogue). Merging these three revisions removes only the ids listed; mass-gap stays stale "
                    "for the same WightmanAxioms.lean drift and is outside this package."}

    # 12. Mutation controls: each mutant must be rejected by the same instruments.
    controls = []

    def control(name: str, rejected: bool, observed) -> None:
        controls.append({"name": name, "expected": "rejected", "observed": observed, "rejected": bool(rejected)})

    by_id = {e["id"]: e for e in mine}
    m = copy.deepcopy(by_id["cluster-expansion"]); m["match_terms"] = m["match_terms"] + ["cluster property"]
    r = cov.audit_entries([m if e["id"] == m["id"] else e for e in copy.deepcopy(replaced)], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "ambiguous-match-term" and x["detail"] == "cluster property"]
    control("collision-mutant: add 'cluster property' to cluster-expansion", bool(hit), hit)

    f = lint(by_id["cluster-expansion"]["html"].replace('href="#clustering-of-correlations"', 'href="#cluster-expansion"', 1))
    control("semantic-mutant: 'cluster property' link retargeted to #cluster-expansion", bool(f), f)

    m = copy.deepcopy(by_id["forward-tube"]); m["html"] = m["html"].replace("neither result above retires it", "both results above retire it", 1)
    r = cov.review_freshness(m, WORKTREE)
    control("wording-mutant: forward-tube claims the axiom is retired, after review", bool(r["stale"]), r["stale"])

    m = copy.deepcopy(by_id["wightman"]); m["html"] = m["html"].replace("It fails <code>isNontrivial</code>", "It satisfies <code>isNontrivial</code>", 1)
    r = cov.review_freshness(m, WORKTREE)
    control("wording-mutant: wightman says the zero-field theory satisfies isNontrivial, after review", bool(r["stale"]), r["stale"])

    changes = copy.deepcopy(receipts["forward-tube"]["evidence"]["changes"]); del changes[1]
    rebuilt, _ = apply_changes(base["forward-tube"]["html"], changes)
    control("change-record-mutant: drop the 'not retired' change from the forward-tube record",
            rebuilt != by_id["forward-tube"]["html"], {"reproduces": rebuilt == by_id["forward-tube"]["html"]})

    m = copy.deepcopy(by_id["wightman"]); m["html"] = m["html"].replace("zeroFieldTheory_not_isNontrivial", "zeroFieldTheory_isNontrivial", 1)
    r = unresolved_names([m])
    control("declaration-mutant: cite nonexistent zeroFieldTheory_isNontrivial in wightman", bool(r), r)

    m = copy.deepcopy(by_id["forward-tube"])
    m["review"]["source_snapshots"] = [s for s in m["review"]["source_snapshots"] if not s["path"].endswith("/ForwardConeLaplace.lean")]
    r = unbound_mentions([m])
    control("unbound-mention-mutant: drop ForwardConeLaplace.lean (keep ForwardConeLaplaceW3.lean) from the forward-tube snapshots",
            bool(r), r)
    m = copy.deepcopy(by_id["forward-tube"])
    m["review"]["source_snapshots"] = [s for s in m["review"]["source_snapshots"] if "/TubeDensity/" not in s["path"]]
    r = unbound_mentions([m])
    control("unbound-mention-mutant: drop TubeDensity/Reduction.lean from the forward-tube snapshots", bool(r), r)

    m = copy.deepcopy(by_id["cluster-expansion"])
    scope = re.search(r'<p class="entry-definition">.*?</p>', m["html"], flags=re.S).group(0)
    m["html"] = scope + "\n" + m["html"]
    r = cov.audit_entries([m], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "definition-count"]
    control("markup-mutant: duplicate the cluster-expansion definition paragraph", bool(hit), hit)

    mutated_cpt = cpt.replace("axiom wightman_forward_tube_analyticity_axiom", "theorem wightman_forward_tube_analyticity_axiom", 1)
    r = premises(fsst, fcl, mutated_cpt)
    control("premise-mutant: the axiom is turned into a theorem in CPTTheorem.lean",
            not r["CPTTheorem still declares the axiom"], r)

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        e = by_id["wightman"]
        receipt_path = e["review"]["receipt"]["path"]
        for rel in [receipt_path] + [s["path"] for s in e["review"]["source_snapshots"]]:
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(WORKTREE / rel, root / rel)
        clean = cov.review_freshness(e, root)
        (root / receipt_path).write_text((root / receipt_path).read_text().replace('"source-reviewed"', '"source-verified"', 1))
        r = cov.review_freshness(e, root)
        control("receipt-tamper-mutant: wightman receipt disposition edited after hashing (clean copy first)",
                bool(r["errors"]) and clean["bound"] and not clean["errors"] and not clean["stale"],
                {"clean_copy": clean, "tampered": r["errors"][:3]})
        shutil.copyfile(WORKTREE / receipt_path, root / receipt_path)
        src = root / "PhysProof/Physics/QFT/FreeField/FreeScalarSchwartzTie.lean"
        src.write_bytes(src.read_bytes() + b"\n-- mutant\n")
        r = cov.review_freshness(e, root)
        control("source-drift-mutant: append a line to FreeScalarSchwartzTie.lean", bool(r["stale"]), r["stale"])
        e = by_id["forward-tube"]
        for rel in [e["review"]["receipt"]["path"]] + [s["path"] for s in e["review"]["source_snapshots"]]:
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(WORKTREE / rel, root / rel)
        p = root / "PhysProof/Physics/QFT/Axioms/CPTTheorem.lean"
        p.write_text(p.read_text().replace("axiom wightman_forward_tube_analyticity_axiom",
                                           "theorem wightman_forward_tube_analyticity_axiom", 1))
        r = cov.review_freshness(e, root)
        control("retirement-drift-mutant: change the axiom's declaration in CPTTheorem.lean; forward-tube must go stale",
                bool(r["stale"]), r["stale"])

    report["controls"] = controls
    check("mutation-controls-all-rejected", all(c["rejected"] for c in controls), [c["name"] for c in controls if not c["rejected"]])

    report["failures"] = failures
    (HERE / "validation.json").write_text(json.dumps(report, indent=1, ensure_ascii=False, default=str) + "\n")
    print(json.dumps({"failures": failures, "checks": {k: v["ok"] for k, v in report["checks"].items()},
                      "controls_rejected": f"{sum(c['rejected'] for c in controls)}/{len(controls)}",
                      "popup_length_report": report["popup_length_report"],
                      "main_catalogue_stale_reviews": report.get("main_catalogue_stale_reviews")}, indent=1, ensure_ascii=False))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
