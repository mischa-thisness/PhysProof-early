#!/usr/bin/env python3
"""Validate four replacement glossary rows against the base catalogue, read-only.

Run from the worktree root:
  python3 META/glossary-entry-revisions-2026-11-16/spin10-gut/validate-fragments.py [--main /path/to/main]

Adapted from META/glossary-new-concepts-2026-11-15/validate-fragments.py for revisions:
the ids must already exist (ids-exist instead of ids-are-new), reader-facing identity fields
and match terms must be unchanged, and the receipt's change log must reproduce the new html
exactly from the BASE html. Uses the repository's own checkers (scripts/check-glossary-coverage.py,
scripts/check-glossary-semantic.py and the popup extractor of scripts/build-glossary.py, loaded
without executing that generator's top level). The catalogue and sources are read from Git at
BASE. Nothing outside this directory is written; mutation controls run in a temporary directory
that is deleted afterwards. Writes validation.json beside this script; exits nonzero on failure.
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
WORKTREE = HERE.parents[2]
OUT_REL = "META/glossary-entry-revisions-2026-11-16/spin10-gut"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
IDS = ["spin-group-spinor", "spin10-gut", "gut", "gut-embeddings"]
IDENTITY = ("id", "title", "category", "aliases", "match_terms", "code_terms")
# Wording the source contradicts at BASE; each BASE row must contain one, no new row may.
STALE = ["axiomatiz", "axiomatic", "bare homomorphism", "bare inclusion", "assumes the commuting"]
SPIN10 = "PhysProof/Physics/GUT/Spin10Model.lean"
# Names in <code> that are paths or Mathlib-level words rather than repository declarations.
EXTERNAL_CODE: set[str] = set()
# Any instance or theorem whose type is SimplyConnectedSpace of a Spin carrier.
SIMPLY_CONNECTED_SPIN = re.compile(
    r"SimplyConnectedSpace\s*\(?\s*(?:↥\s*\(?\s*)?(?:PhysProof\.)?(?:EuclideanSpin\.)?(?:Spin\b|Spin10\b|spinGroup\b)")
# Declarations the new wording calls definitions or theorems, with the keyword they must carry at BASE.
M, A = "PhysProof/Physics/GUT/", "PhysProof/Algebra/LieGroup/"
CLAIMED = [
    (SPIN10, "Spin10", "def"), (SPIN10, "Spin10.instCompactSimpleLieGroup", "theorem"),
    (SPIN10, "inclSU5_Spin10", "def"), (SPIN10, "inclSU5_Spin10_injective", "theorem"),
    (SPIN10, "inclPS_Spin10", "def"), (SPIN10, "inclPS_Spin10_ker", "theorem"),
    (SPIN10, "inclPS_Spin10_eq_one_iff", "theorem"), (SPIN10, "baez_huerta_commutative_axiom", "theorem"),
    (SPIN10, "baez_huerta_commutative", "theorem"), (SPIN10, "baez_huerta_legacy_inclSM_PS_ne", "theorem"),
    (M + "GUTStandardModelSpinDiagram.lean", "su5Spin10", "def"),
    (M + "GUTStandardModelSpinDiagram.lean", "su5Spin10_injective", "theorem"),
    (A + "SpecialUnitarySpinLift.lean", "spinLift", "def"),
    (A + "SpecialUnitarySpinLift.lean", "existsUnique_pointedLift", "theorem"),
    (A + "EuclideanSpin.lean", "Spin", "abbrev"),
    (A + "EuclideanSpinCovering.lean", "toSpecialOrthogonal_isCoveringMap", "theorem"),
    (A + "EuclideanSpinCovering.lean", "toSpecialOrthogonal_two_sheeted", "theorem"),
    (M + "PatiSalamHyperchargeCandidate.lean", "betaPlus", "def"),
    (M + "PatiSalamHyperchargeCandidate.lean", "diagonalSign", "def"),
    (M + "PatiSalamHyperchargeCandidate.lean", "diagonalSign_ne_one", "theorem"),
    (M + "GeorgiGlashow.lean", "inclSM_quotient_injective", "theorem"),
    ("PhysProof/Targets/YangMillsMassGap.lean", "constructive_yang_mills_existence_axiom", "axiom"),
]
DECL_KIND = r"^[ \t]*(?:@\[[^\]]*\][ \t]*)?(?:(?:private|protected|noncomputable|unsafe|partial)[ \t]+)*" \
            r"(theorem|lemma|def|abbrev|structure|instance|class|axiom|inductive|opaque)[ \t]+(?:[\w.']+\.)?{name}(?![\w'])"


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


# A top-level axiom declaration: column 0, optional attribute and modifiers, then a name. An indented
# docstring line such as '    axiom retired).' is not a declaration (the first run of a looser
# pattern counted two of those in Spin10Model.lean; see the receipt's discoveries).
AXIOM_DECL = re.compile(r"^(?:@\[[^\]]*\][ \t]*)?(?:(?:private|protected|noncomputable|unsafe|partial)[ \t]+)*"
                        r"axiom[ \t]+[\w.'«»]+", re.M)


def axiom_declarations(text: str) -> list[str]:
    return [m.group(0) for m in AXIOM_DECL.finditer(text)]


def code_names(html: str) -> list[str]:
    return re.findall(r"<code>([^<]+)</code>", html)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--main", type=Path, default=None, help="main checkout, read-only, for drift/corpus")
    args = parser.parse_args()
    cov = load("glossary_coverage", WORKTREE / "scripts/check-glossary-coverage.py")
    sem = load("glossary_semantic", WORKTREE / "scripts/check-glossary-semantic.py")
    definition_text = popup_extractor()
    existing = json.loads(git_show("dashboard/src/data/glossary-entries.json"))
    by_id = {e["id"]: e for e in existing}
    mine = [json.loads((HERE / "entries" / f"{i}.json").read_text()) for i in IDS]
    receipts = {i: json.loads((HERE / "reviews" / f"{i}.json").read_text()) for i in IDS}
    report: dict = {"base": BASE, "existing_entries": len(existing), "replacement_rows": len(mine), "checks": {}}
    failures: list[str] = []

    def check(name: str, ok: bool, detail) -> None:
        report["checks"][name] = {"ok": bool(ok), "detail": detail}
        if not ok:
            failures.append(name)

    def replaced(rows: list[dict]) -> list[dict]:
        new = {r["id"]: r for r in rows}
        return [copy.deepcopy(new.get(e["id"], e)) for e in existing]

    # 1. Premise: every id exists exactly once at BASE (a revision, not an addition).
    counts = Counter(e["id"] for e in existing)
    check("ids-exist", all(counts[i] == 1 for i in IDS), {i: counts[i] for i in IDS})

    # 2. Reader-facing identity and automatic matching forms are unchanged.
    def identity_drift(rows: list[dict]) -> list[dict]:
        out = []
        for e in rows:
            for k in IDENTITY:
                if e.get(k) != by_id[e["id"]].get(k):
                    out.append({"entry": e["id"], "field": k, "base": by_id[e["id"]].get(k), "new": e.get(k)})
        return out
    drift = identity_drift(mine)
    check("identity-and-match-terms-unchanged", not drift,
          {"drift": drift, "match_terms": {e["id"]: e["match_terms"] for e in mine}})

    # 3. The receipt's change log reproduces the new html exactly from the BASE html.
    def change_log_mismatch(rows: list[dict], recs: dict) -> list[dict]:
        out = []
        for e in rows:
            html = by_id[e["id"]]["html"]
            for c in recs[e["id"]]["evidence"]["changes"]:
                n = html.count(c["old"])
                if n != 1:
                    out.append({"entry": e["id"], "old_occurrences": n, "old": c["old"][:80]})
                html = html.replace(c["old"], c["new"], 1)
            if html != e["html"]:
                out.append({"entry": e["id"], "detail": "replaying the recorded changes does not give the new html"})
            if recs[e["id"]]["entry"]["html"] != e["html"]:
                out.append({"entry": e["id"], "detail": "receipt entry html differs from the row"})
        return out
    mismatch = change_log_mismatch(mine, receipts)
    check("change-log-reproduces-html", not mismatch,
          {"mismatch": mismatch, "changes": {i: [c["kind"] for c in receipts[i]["evidence"]["changes"]] for i in IDS}})

    # 4. The contradicted wording was present at BASE and is gone.
    def stale_hits(html: str) -> list[str]:
        return [p for p in STALE if p in html]
    before = {i: stale_hits(by_id[i]["html"]) for i in IDS}
    after = {e["id"]: stale_hits(e["html"]) for e in mine}
    check("contradicted-wording-removed", all(before[i] for i in IDS) and not any(after.values()),
          {"base": before, "new": after})

    # 5. Premise at BASE: Spin10Model declares no axiom; every declaration the new text calls a
    #    definition or theorem has that keyword at BASE; and no repository name cited in <code> is
    #    declared as an axiom or opaque constant (looked up in the bound sources, then in PhysProof/).
    def claimed_kinds(text_of) -> tuple[list[dict], dict]:
        bad, seen = [], {}
        for path, name, kind in CLAIMED:
            m = re.search(DECL_KIND.format(name=re.escape(name)), text_of(path), re.M)
            got = m.group(1) if m else None
            seen[name] = got
            if got != kind:
                bad.append({"name": name, "path": path, "expected": kind, "declared": got})
        return bad, seen

    def code_name_kinds(rows: list[dict], text_of) -> tuple[list[dict], dict]:
        bad, kinds = [], {}
        for e in rows:
            paths = [s["path"] for s in e["review"]["source_snapshots"]]
            for name in code_names(e["html"]):
                if name.startswith("PhysProof/") or " " in name or name in EXTERNAL_CODE:
                    continue
                pattern = DECL_KIND.format(name=re.escape(name.split(".")[-1]))
                found = next(((p, m.group(1)) for p in paths
                              for m in [re.search(pattern, text_of(p), re.M)] if m), None)
                if found is None:  # declared outside the bound sources: find it anywhere in PhysProof/
                    lines = subprocess.run(["git", "-C", str(WORKTREE), "grep", "-n", "-w", name.split(".")[-1],
                                            BASE, "--", "PhysProof"], capture_output=True, text=True).stdout
                    for line in lines.splitlines():
                        _, path, _, content = line.split(":", 3)
                        m = re.search(pattern, content)
                        if m:
                            found = (path, m.group(1))
                            break
                kinds[f"{e['id']}::{name}"] = found
                if found is None or found[1] in ("axiom", "opaque"):
                    bad.append({"entry": e["id"], "name": name, "declared": found})
        return bad, kinds

    base_text = lambda p: git_show(p).decode()  # noqa: E731
    axiom_lines = axiom_declarations(base_text(SPIN10))
    bad_claims, claim_kinds = claimed_kinds(base_text)
    bad_kinds, kinds = code_name_kinds(mine, base_text)
    check("premise-declarations-not-axioms", not axiom_lines and not bad_claims and not bad_kinds,
          {"spin10model_axiom_lines": axiom_lines, "claimed_kind_mismatches": bad_claims,
           "claimed_kinds": claim_kinds, "code_name_violations": bad_kinds, "code_name_kinds": kinds})

    # 6. Negative claim 'PhysProof does not prove simple connectivity of Spin(n)': no SimplyConnectedSpace
    #    of a Spin carrier anywhere in PhysProof/ at BASE (lexical evidence, not a proof of absence).
    grep = subprocess.run(["git", "-C", str(WORKTREE), "grep", "-n", "SimplyConnectedSpace", BASE, "--",
                           "PhysProof"], capture_output=True, text=True).stdout.splitlines()
    spin_hits = [l for l in grep if SIMPLY_CONNECTED_SPIN.search(l)]
    targets = sorted({m.group(0) for l in grep for m in re.finditer(r"SimplyConnectedSpace\s*\(?[\w.↥ ]{0,40}", l)})
    circle = subprocess.run(["git", "-C", str(WORKTREE), "grep", "-n", "-i", "circle", BASE, "--",
                             "PhysProof/Algebra/LieGroup/EuclideanSpin*.lean"], capture_output=True,
                            text=True).stdout.splitlines()
    check("no-spin-simple-connectivity-at-base", not spin_hits and not circle,
          {"simply_connected_spin_hits": spin_hits, "circle_hits_in_EuclideanSpin_files": circle,
           "SimplyConnectedSpace_lines_total": len(grep), "SimplyConnectedSpace_targets_seen": targets})

    # 7. The BASE reviews of these rows were already stale: their recorded snapshots differ from BASE.
    old_drift = {}
    for i in IDS:
        rows = []
        for snap in by_id[i]["review"]["source_snapshots"]:
            now = hashlib.sha256(git_show(snap["path"])).hexdigest()
            if now != snap["sha256"]:
                rows.append(snap["path"])
        old_drift[i] = rows
    check("base-reviews-were-stale", all(SPIN10 in old_drift[i] for i in IDS), old_drift)

    # 8. Matching vocabulary: no collision with any other entry (terms are unchanged, so this is a guard).
    owner: dict[str, set[str]] = {}
    for e in existing:
        if e["id"] in IDS:
            continue
        for t in e.get("match_terms", []) + e.get("code_terms", []):
            owner.setdefault(cov.normalize_term(t), set()).add(e["id"])
    collisions = [{"entry": e["id"], "term": t, "existing_owner": sorted(owner[cov.normalize_term(t)])}
                  for e in mine for t in e["match_terms"] + e.get("code_terms", [])
                  if cov.normalize_term(t) in owner]
    check("match-term-collisions", not collisions, collisions)

    # 9. Structural audit with the repository checker: errors introduced by replacing the rows. The sparse
    #    worktree lacks other entries' receipts (including the 2026-10-11 receipts of these four rows), so
    #    the comparison is against the same-root baseline.
    baseline = cov.audit_entries(copy.deepcopy(existing), WORKTREE)
    combined = cov.audit_entries(replaced(mine), WORKTREE)
    introduced = error_keys(combined) - error_keys(baseline)
    cleared = error_keys(baseline) - error_keys(combined)
    check("audit-entries-introduced-errors", not introduced,
          {"introduced": [list(k) for k in introduced],
           "cleared_for_these_ids": [list(k) for k in cleared],
           "baseline_errors_environment_only": sum(error_keys(baseline).values()),
           "combined_match_terms": combined["match_terms"], "baseline_match_terms": baseline["match_terms"]})
    bound = [i for i in IDS if i not in combined["unreviewed_entries"] and i not in combined["unbound_source_reviews"]]
    check("rows-count-as-evidence-bound", bound == IDS, {"bound": bound})

    # 10. Version-2 binding of each row to its receipt and sources.
    fresh = {e["id"]: cov.review_freshness(e, WORKTREE) for e in mine}
    check("review-freshness", all(r["bound"] and not r["errors"] and not r["stale"] for r in fresh.values()), fresh)

    # 11. Snapshot hashes equal the BASE blobs (and the main checkout's files when given).
    snap_drift = []
    for e in mine:
        for snap in e["review"]["source_snapshots"]:
            row = {"path": snap["path"], "recorded": snap["sha256"],
                   "base": hashlib.sha256(git_show(snap["path"])).hexdigest()}
            if args.main:
                row["main_worktree"] = hashlib.sha256((args.main / snap["path"]).read_bytes()).hexdigest()
            if len({row["recorded"], row["base"], row.get("main_worktree", row["base"])}) != 1:
                snap_drift.append(row)
    check("snapshots-equal-base", not snap_drift, snap_drift)

    # 12. Popup definition extraction and length.
    popups = {e["id"]: {"chars": len(definition_text(e["html"])),
                        "base_chars": len(definition_text(by_id[e["id"]]["html"]))} for e in mine}
    for e in mine:
        popups[e["id"]]["has_intuition"] = "A lifted rotation" in definition_text(e["html"]) or \
            "An embedding must preserve" in definition_text(e["html"])
    check("popup-definition", all(p["chars"] > 200 and not p["has_intuition"] for p in popups.values()), popups)
    base_lengths = sorted(len(definition_text(e["html"])) for e in existing)
    base_max = base_lengths[-1]
    check("popup-length-within-base-range", all(p["chars"] <= base_max for p in popups.values()),
          {"base_max": base_max, "base_median": base_lengths[len(base_lengths) // 2],
           "base_p99": base_lengths[int(0.99 * len(base_lengths))],
           "new": {i: p["chars"] for i, p in popups.items()}})

    # 13. Semantic link lint over the replacement html.
    catalog = sem.catalog_terms(replaced(mine))
    with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as handle:
        handle.write("\n".join(e["html"] for e in mine))
        scratch = handle.name
    try:
        findings = sem.lint_file(scratch, catalog=catalog)
    finally:
        Path(scratch).unlink()
    check("semantic-links", not findings, findings)

    # 14. Every repository name in <code> occurs in that entry's BASE sources.
    def unresolved_names(entries: list[dict]) -> list[dict]:
        missing = []
        for e in entries:
            local = [p for p in e["source_references"] if not p.startswith("https://")]
            corpus = "\n".join(git_show(p).decode() for p in local)
            for name in code_names(e["html"]):
                if name in EXTERNAL_CODE or name.startswith("PhysProof/") or name.endswith(".lean"):
                    continue
                leaf = name.split(".")[-1]
                if not re.search(r"(?<![\w'])" + re.escape(leaf) + r"(?![\w'])", corpus):
                    missing.append({"entry": e["id"], "name": name})
        return missing
    unresolved = unresolved_names(mine)
    check("code-names-resolve", not unresolved,
          {"unresolved": unresolved, "code_spans_checked": sum(len(code_names(e["html"])) for e in mine)})

    # 15. A CamelCase mention of a repository module family must be bound to a hashed source of that family.
    tree = subprocess.run(["git", "-C", str(WORKTREE), "ls-tree", "-r", "--name-only", BASE, "PhysProof"],
                          check=True, capture_output=True, text=True).stdout.split()
    stems = {part.removesuffix(".lean") for path in tree for part in path.split("/")[1:]}
    stems = {t for t in stems if len(t) >= 8 and t[0].isupper()} - {"PhysProof"}

    def unbound_mentions(entries: list[dict]) -> list[dict]:
        found = []
        for e in entries:
            prose = re.sub(r'<p class="entry-references">.*?</p>', "", e["html"], flags=re.S)
            prose = re.sub(r'<p><a href="[^"]*"[^>]*>Source: [^<]*</a></p>', "", prose)
            prose = re.sub(r"<[^>]+>", " ", prose)
            paths = [snap["path"] for snap in e["review"]["source_snapshots"]]
            for word in sorted(set(re.findall(r"[A-Za-z][A-Za-z0-9]+", prose))):
                camel = len(word) >= 8 and sum(ch.isupper() for ch in word) >= 2
                if camel and any(t.startswith(word) for t in stems) and not any(word in p for p in paths):
                    found.append({"entry": e["id"], "mention": word})
        return found
    unbound = unbound_mentions(mine)
    check("prose-module-mentions-bound", not unbound, unbound)

    # 16. Visible sourcehut links point at BASE, not at the axiomatized revision 1b243a50.
    def stale_links(entries: list[dict]) -> list[dict]:
        out = []
        for e in entries:
            for rev in re.findall(r"git\.sr\.ht/~thisness-us/PhysProof-alpha/tree/([0-9a-f]+)/", e["html"]):
                if rev != BASE:
                    out.append({"entry": e["id"], "revision": rev})
        return out
    links = stale_links(mine)
    check("sourcehut-links-at-base", not links,
          {"stale": links, "links_checked": sum(e["html"].count("git.sr.ht/") for e in mine)})

    # 17. Mutation controls: each mutant must be rejected by the instrument named.
    controls = []

    def control(name: str, rejected: bool, observed) -> None:
        controls.append({"name": name, "expected": "rejected", "observed": observed, "rejected": bool(rejected)})

    m = copy.deepcopy(mine[0])
    m["html"] = m["html"].replace("is defined as <code>EuclideanSpin.Spin 10</code>",
                                  "is axiomatized as <code>EuclideanSpin.Spin 10</code>", 1)
    r = cov.review_freshness(m, WORKTREE)
    control("wording-mutant: spin-group-spinor 'defined as' -> 'axiomatized as' after review",
            r["stale"] and stale_hits(m["html"]), {"stale": r["stale"], "stale_wording": stale_hits(m["html"])})

    m = copy.deepcopy(mine[3]); m["match_terms"] = [t for t in m["match_terms"] if t != "GUT embeddings"]
    r = cov.review_freshness(m, WORKTREE)
    control("matching-mutant: drop match term 'GUT embeddings' from gut-embeddings",
            r["stale"] and identity_drift([m]), {"stale": r["stale"], "identity_drift": identity_drift([m])})

    m = copy.deepcopy(mine[1])
    m["html"] = m["html"].replace(f"tree/{BASE}/item/PhysProof/Physics/GUT/Spin10Model.lean",
                                  "tree/1b243a5077a9464ed7bb6b209b4407e67916832b/item/PhysProof/Physics/GUT/Spin10Model.lean", 1)
    control("link-mutant: point spin10-gut's Spin10Model link back at 1b243a50", bool(stale_links([m])), stale_links([m]))

    m = copy.deepcopy(mine[1])
    m["review"]["source_snapshots"] = [s for s in m["review"]["source_snapshots"]
                                       if not s["path"].endswith("GUTStandardModelSpinDiagram.lean")]
    control("unbound-mention-mutant: drop GUTStandardModelSpinDiagram.lean from spin10-gut snapshots",
            bool(unbound_mentions([m])), unbound_mentions([m]))

    m = copy.deepcopy(mine[1]); m["html"] = m["html"].replace("StandardModelSpinDiagram.su5Spin10<", "StandardModelSpinDiagram.su5Spin10Lift<", 1)
    control("declaration-mutant: cite nonexistent su5Spin10Lift in spin10-gut", bool(unresolved_names([m])),
            unresolved_names([m]))

    recs = copy.deepcopy(receipts)
    recs["gut"]["evidence"]["changes"] = [c for c in recs["gut"]["evidence"]["changes"] if c["kind"] != "editorial"]
    mm = change_log_mismatch(mine, recs)
    control("change-log-mutant: omit gut's editorial spacing change from its receipt log", bool(mm), mm)

    m = copy.deepcopy(mine[2]); m["html"] = m["html"].replace('class="entry-definition"', 'class="entry-scope"', 1)
    r = cov.audit_entries([m], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "definition-count"]
    control("markup-mutant: remove gut's entry-definition paragraph", bool(hit), hit)

    probe = "/-- (former degenerate\n    axiom retired). -/\naxiom fake_axiom : True\n@[simp] axiom fake_two (n : Nat) : n = n\n"
    found = axiom_declarations(probe)
    control("instrument-mutant: the axiom-declaration pattern finds two synthetic axioms and skips the docstring line",
            found == ["axiom fake_axiom", "@[simp] axiom fake_two"], found)

    synthetic = ["PhysProof/X.lean:1:instance : SimplyConnectedSpace (EuclideanSpin.Spin 10) := sorry",
                 "PhysProof/X.lean:2:theorem t (n : ℕ) : SimplyConnectedSpace (Spin n) := sorry"]
    hits = [l for l in synthetic if SIMPLY_CONNECTED_SPIN.search(l)]
    control("instrument-mutant: the simple-connectivity grep catches two synthetic Spin instances",
            len(hits) == 2, hits)

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        for e in mine:
            for rel in [e["review"]["receipt"]["path"]] + [s["path"] for s in e["review"]["source_snapshots"]]:
                (root / rel).parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(WORKTREE / rel, root / rel)
        clean = {e["id"]: cov.review_freshness(e, root) for e in mine}
        clean_ok = all(c["bound"] and not c["errors"] and not c["stale"] for c in clean.values())
        rpath = mine[2]["review"]["receipt"]["path"]
        (root / rpath).write_text((root / rpath).read_text().replace(
            "corrected-and-source-reviewed", "source-verified"))
        r = cov.review_freshness(mine[2], root)
        control("receipt-tamper-mutant: gut receipt disposition edited after hashing (clean copy first)",
                bool(r["errors"]) and clean_ok, {"clean_copy_ok": clean_ok, "tampered": r["errors"]})
        shutil.copyfile(WORKTREE / rpath, root / rpath)
        src = root / SPIN10
        original = src.read_bytes()
        body = (" :=\n  GUTStandardModelSpinDiagram.corrected_spin_square.symm\n")
        text = original.decode()
        assert text.count("theorem baez_huerta_commutative_axiom") == 1 and text.count(body) == 1
        mutated = text.replace("theorem baez_huerta_commutative_axiom", "axiom baez_huerta_commutative_axiom", 1)
        mutated = mutated.replace(body, "\n", 1)  # the pre-D2 shape: a bodiless axiom with the same type
        src.write_text(mutated)
        stale = {e["id"]: cov.review_freshness(e, root)["stale"] for e in mine}
        mutant_text = lambda p: (root / p).read_text() if p == SPIN10 else git_show(p).decode()  # noqa: E731
        bad_claim, _ = claimed_kinds(mutant_text)
        bad_code, _ = code_name_kinds(mine, mutant_text)
        control("axiom-reintroduction-mutant: Spin10Model.lean declares baez_huerta_commutative_axiom as a "
                "bodiless axiom again; every row must go stale and both declaration checks must flag it",
                all(stale.values()) and any(b["name"] == "baez_huerta_commutative_axiom" for b in bad_claim)
                and any(b["name"] == "baez_huerta_commutative_axiom" for b in bad_code)
                and axiom_declarations(mutated) == ["axiom baez_huerta_commutative_axiom"],
                {"stale": stale, "claimed_flagged": bad_claim, "code_flagged": bad_code,
                 "axiom_declarations_in_mutant": axiom_declarations(mutated)})
        src.write_bytes(original + b"\n-- mutant\n")
        stale = {e["id"]: cov.review_freshness(e, root)["stale"] for e in mine}
        control("source-drift-mutant: append a comment line to Spin10Model.lean; all four rows go stale",
                all(stale.values()), stale)
        src.write_bytes(original)
    report["controls"] = controls
    check("mutation-controls-all-rejected", all(c["rejected"] for c in controls),
          [c["name"] for c in controls if not c["rejected"]])

    # 18. Corpus reach (read-only, main checkout): lexical mentions only.
    if args.main:
        corpus = cov.corpus_report(replaced(mine), args.main)
        report["corpus_reach"] = {i: corpus["term_occurrences"].get(i, 0) for i in IDS}
        report["corpus_files"] = corpus["file_count"]

    report["failures"] = failures
    (HERE / "validation.json").write_text(json.dumps(report, indent=1, ensure_ascii=False, default=str) + "\n")
    print(json.dumps({"failures": failures, "checks": {k: v["ok"] for k, v in report["checks"].items()},
                      "controls": [(c["name"][:70], c["rejected"]) for c in controls],
                      "popup": report["checks"]["popup-length-within-base-range"]["detail"],
                      "corpus_reach": report.get("corpus_reach")}, indent=1, ensure_ascii=False))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
