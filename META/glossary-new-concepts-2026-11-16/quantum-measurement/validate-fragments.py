#!/usr/bin/env python3
"""Validate the three quantum-measurement glossary fragments against the base catalogue, read-only.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/quantum-measurement/validate-fragments.py [--main /path/to/main]

Uses the repository's own checkers (scripts/check-glossary-coverage.py,
scripts/check-glossary-semantic.py and the popup extractor of scripts/build-glossary.py,
loaded without executing that generator's top level). The existing catalogue and coverage
map are read from Git at BASE. With --main, source snapshots are also compared with the
main checkout, the Lean-QuantumInfo dependency files named in the receipts are re-hashed
from that checkout's package directory (plain file reads), and corpus reach is reported.
Nothing outside this directory is written; mutation controls run on in-memory copies or in
a temporary directory that is deleted afterwards. Writes validation.json beside this
script and exits nonzero on any failure.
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
OUT_REL = "META/glossary-new-concepts-2026-11-16/quantum-measurement"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
IDS = ["povm", "trace-distance-helstrom", "holevo-quantity"]
FETCHED = {  # external pages fetched for this review on 2026-11-18
    "https://cs.uwaterloo.ca/~watrous/TQI/TQI.2.pdf", "https://cs.uwaterloo.ca/~watrous/TQI/TQI.3.pdf",
    "https://cs.uwaterloo.ca/~watrous/TQI/TQI.5.pdf", "https://en.wikipedia.org/wiki/POVM",
    "https://en.wikipedia.org/wiki/Trace_distance", "https://en.wikipedia.org/wiki/Holevo%27s_theorem"}
# Names in <code> that belong to the pinned Lean-QuantumInfo dependency (bound through lake-manifest.json).
EXTERNAL_CODE = {"POVM X d", "POVM.measure", "TrDistance"}
DEPENDENCY = {  # path under .lake/packages/quantumInfo -> (sha256 recorded in the receipts, required text)
    "QuantumInfo/Finite/POVM.lean": ("3efb33dce8470e53b878a08d516004205c9298f49843ca04a372e8edd4576aad",
                                     ["structure POVM (X : Type*) (d : Type*) [Fintype X] [Fintype d]",
                                      "def measure (Λ : POVM X d) (ρ : MState d)"]),
    "QuantumInfo/Finite/Distance/TraceDistance.lean": (
        "060bebe4b37f1f10d394961227493184ed2f0dc86e27e68a312fdd5c37bb665a",
        ["def TrDistance (ρ σ : MState d) : ℝ :=", "(1/2:ℝ) * (ρ.m - σ.m).traceNorm",
         "Matrix.traceNorm_triangleIneq' ρ.m σ.m"]),
    "QuantumInfo/ForMathlib/MatrixNorm/TraceNorm.lean": (
        "39f2eb56f30e68185ec263cc5591907bfd7b124fc241ad998dcb7d53d08e6dc3",
        ["A.traceNorm := by\n  sorry", "theorem traceNorm_triangleIneq (A B"]),
    "QuantumInfo/Finite/Entropy/VonNeumann.lean": (
        "9e1fd24732caf9752bed82a5dd2ef2cdcb1fd56e225b460e41effb1c927adac0",
        ["def Sᵥₙ (ρ : MState d) : ℝ :=", "def qMutualInfo (ρ : MState (dA × dB)) : ℝ :="]),
    "QuantumInfo/Finite/Entropy/SSA.lean": (
        "ef63c6d8a577a59b44b02a44d4dd1ef784e5da411430e301811b5eb6e1edc017",
        ["theorem qMutualInfo_strong_subadditivity"]),
}
# Ids and quoted matching phrases proposed by the other wave-2 glossary tasks (task list of the
# session-1062 loop, read 2026-11-18); none of their fragments existed in their worktrees then.
SIBLING_IDS = {"fourier-transform", "l2-function-space", "strong-operator-topology", "mass-shell",
               "spectrum-condition", "poincare-cover", "klein-gordon-equation", "maximally-entangled-state",
               "perfect-tensor", "cluster-state", "parent-hamiltonian", "topological-group",
               "normal-subgroup-simple-group", "no-small-subgroups", "covering-map", "clifford-algebra",
               "chiral-spinor", "exterior-algebra", "special-orthogonal-group", "root-system", "cartan-matrix",
               "cartan-subalgebra", "simple-lie-algebra", "quaternions", "octonions", "g2", "haar-measure",
               "jentzsch-theorem", "minlos-theorem", "white-noise"}
SIBLING_TERMS = {"Fourier transform", "Fourier transforms", "Fourier series", "Riemann–Lebesgue lemma",
                 "L² space", "L²(μ)", "square-integrable functions", "strong operator topology",
                 "strong operator convergence", "Poincaré cover", "SL(2,ℂ)", "Bell state", "Bell pair",
                 "cluster state", "graph state", "parent Hamiltonian", "identity component", "double cover",
                 "covering space", "simply connected", "exceptional group G2", "root system", "simple roots",
                 "Cartan matrix", "Dynkin diagram", "simple Lie algebra", "semisimple Lie algebra", "Lie ideal",
                 "Haar measure", "normalized Haar measure", "product Haar measure", "Jentzsch's theorem",
                 "Perron–Frobenius theorem", "positivity-improving", "Minlos's theorem", "Bochner–Minlos theorem",
                 "white noise", "Gaussian white noise", "discrete white noise"}
DECL = r"^[ \t]*(?:@\[[^\]]*\][ \t]*)?(?:(?:private|protected|noncomputable|unsafe|partial)[ \t]+)*" \
       r"(?:theorem|lemma|def|abbrev|structure|instance|class|axiom|inductive|opaque)[ \t]+(?:[\w.']+\.)?{name}(?![\w'])"
DOMAIN = "PhysProof/Foundations/QuantumDarwinism"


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
    parser.add_argument("--main", type=Path, default=None, help="main checkout, read-only")
    args = parser.parse_args()
    cov = load("glossary_coverage", WORKTREE / "scripts/check-glossary-coverage.py")
    sem = load("glossary_semantic", WORKTREE / "scripts/check-glossary-semantic.py")
    definition_text = popup_extractor()
    existing = json.loads(git_show("dashboard/src/data/glossary-entries.json"))
    mine = [json.loads((HERE / "entries" / f"{i}.json").read_text()) for i in IDS]
    receipts = {i: json.loads((HERE / "reviews" / f"{i}.json").read_text()) for i in IDS}
    report: dict = {"base": BASE, "existing_entries": len(existing), "new_entries": len(mine), "checks": {}}
    failures: list[str] = []

    def check(name: str, ok: bool, detail) -> None:
        report["checks"][name] = {"ok": bool(ok), "detail": detail}
        if not ok:
            failures.append(name)

    # 1. Premise: the ids are new, also against the sibling wave-2 proposals.
    existing_ids = {e["id"] for e in existing}
    check("ids-are-new", not (existing_ids & set(IDS)) and not (SIBLING_IDS & set(IDS)),
          {"existing_overlap": sorted(existing_ids & set(IDS)), "sibling_overlap": sorted(SIBLING_IDS & set(IDS))})

    # 2. Automatic matching vocabulary (prose and code), normalized as the browser does.
    owner: dict[str, set[str]] = {}
    for e in existing:
        for t in e.get("match_terms", []) + e.get("code_terms", []):
            owner.setdefault(cov.normalize_term(t), set()).add(e["id"])
    sibling = {cov.normalize_term(t) for t in SIBLING_TERMS}
    collisions, internal = [], Counter()
    for e in mine:
        for t in e["match_terms"] + e.get("code_terms", []):
            k = cov.normalize_term(t)
            internal[k] += 1
            if k in owner or k in sibling:
                collisions.append({"entry": e["id"], "term": t, "existing_owner": sorted(owner.get(k, [])),
                                   "sibling": k in sibling})
    dup = [k for k, n in internal.items() if n > 1]
    check("match-term-collisions", not collisions and not dup,
          {"collisions": collisions, "duplicates": dup, "terms_checked": sum(internal.values())})

    # 3. Structural audit with the repository checker: errors introduced by adding the fragments.
    #    The sparse worktree lacks other entries' receipts, so compare against the same-root baseline.
    baseline = cov.audit_entries(copy.deepcopy(existing), WORKTREE)
    combined = cov.audit_entries(copy.deepcopy(existing) + copy.deepcopy(mine), WORKTREE)
    introduced = error_keys(combined) - error_keys(baseline)
    check("audit-entries-introduced-errors", not introduced,
          {"introduced": [list(k) for k in introduced],
           "baseline_errors_environment_only": sum(error_keys(baseline).values()),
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
            row = {"path": snap["path"], "recorded": snap["sha256"],
                   "base": hashlib.sha256(git_show(snap["path"])).hexdigest()}
            if args.main:
                row["main_worktree"] = hashlib.sha256((args.main / snap["path"]).read_bytes()).hexdigest()
            if len({row["recorded"], row["base"], row.get("main_worktree", row["base"])}) != 1:
                drift.append(row)
    check("snapshots-equal-base", not drift, drift)

    # 6. Popup definition extraction (the generator raises on a missing definition paragraph).
    popups = {e["id"]: definition_text(e["html"]) for e in mine}
    check("popup-definition", all(len(t) > 200 and "Fidelity:" not in t for t in popups.values()),
          {i: len(t) for i, t in popups.items()})
    base_lengths = sorted(len(definition_text(e["html"])) for e in existing)
    base_max = base_lengths[-1]
    check("popup-length-within-base-range", all(len(t) <= base_max for t in popups.values()),
          {"base_max": base_max, "base_median": base_lengths[len(base_lengths) // 2],
           "base_p99": base_lengths[int(0.99 * len(base_lengths))], "new": {i: len(t) for i, t in popups.items()}})

    # 7. Semantic link lint: visible link text naming a catalogued concept must target that concept.
    catalog = sem.catalog_terms(existing + mine)

    def semantic(entries: list[dict]) -> list:
        with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as handle:
            handle.write("\n".join(e["html"] for e in entries))
            scratch = handle.name
        try:
            return sem.lint_file(scratch, catalog=catalog)
        finally:
            Path(scratch).unlink()

    check("semantic-links", not semantic(mine), semantic(mine))

    # 8. Every repository name in <code> is a declaration, structure field or explicit binder of one of
    #    that entry's bound local sources at BASE (stricter than a lexical match), or a named dependency item.
    def unresolved_names(entries: list[dict]) -> list[dict]:
        missing = []
        for e in entries:
            bound = [s["path"] for s in e["review"]["source_snapshots"] if s["path"].endswith(".lean")]
            texts = [git_show(p).decode() for p in bound]
            for name in re.findall(r"<code>([^<]+)</code>", e["html"]):
                if name in EXTERNAL_CODE or name.endswith(".lean"):
                    continue
                leaf = re.escape(name.split(".")[-1])
                patterns = [DECL.format(name=leaf), r"^[ \t]+" + leaf + r"[ \t]*:", r"\(" + leaf + r"[ \t]*:"]
                if not any(re.search(p, t, re.M) for p in patterns for t in texts):
                    missing.append({"entry": e["id"], "name": name})
        return missing

    unresolved = unresolved_names(mine)
    names_checked = sum(len(re.findall(r"<code>([^<]+)</code>", e["html"])) for e in mine)
    check("code-names-resolve", not unresolved, {"unresolved": unresolved, "code_spans_checked": names_checked})

    # 9. A sentence about a repository module family must be bound to a hashed source of that family
    #    (same rule as the 2026-11-15 package: CamelCase words of 8+ characters that begin a module or
    #    directory name). 'QuantumInfo' names the Lean-QuantumInfo dependency, pinned by lake-manifest.json.
    tree = subprocess.run(["git", "-C", str(WORKTREE), "ls-tree", "-r", "--name-only", BASE, "PhysProof"],
                          check=True, capture_output=True, text=True).stdout.split()
    stems = {part.removesuffix(".lean") for path in tree for part in path.split("/")[1:]}
    stems = {t for t in stems if len(t) >= 8 and t[0].isupper()} - {"PhysProof"}
    aliases = {"QuantumInfo": "lake-manifest.json"}

    def unbound_mentions(entries: list[dict]) -> list[dict]:
        found = []
        for e in entries:
            prose = re.sub(r'<p class="entry-references">.*?</p>', "", e["html"], flags=re.S)
            prose = re.sub(r"<[^>]+>", " ", prose)
            bound = [snap["path"] for snap in e["review"]["source_snapshots"]]
            for word in sorted(set(re.findall(r"[A-Za-z][A-Za-z0-9]+", prose))):
                camel = len(word) >= 8 and sum(ch.isupper() for ch in word) >= 2
                family = [t for t in stems if t.startswith(word)] if camel else []
                needle = aliases.get(word) or (word if family else None)
                if needle and not any(needle in path for path in bound):
                    found.append({"entry": e["id"], "mention": word, "needs_bound_source_matching": needle})
        return found

    check("prose-module-mentions-bound", not unbound_mentions(mine), unbound_mentions(mine))

    # 10. External citations: every web link on the page and in the review was fetched for this review,
    #     carries an access date, and no DOI or arXiv identifier is written anywhere in the package.
    def citation_problems(entries: list[dict], receipt_map: dict) -> list:
        problems = []
        for e in entries:
            urls = set(re.findall(r'href="(https?://[^"]+)"', e["html"]))
            urls |= {s for s in e["review"]["sources"] if s.startswith("http")}
            problems += [{"entry": e["id"], "unfetched": u} for u in sorted(urls - FETCHED)]
            for s in receipt_map[e["id"]]["evidence"]["sources"]:
                if s["path_or_url"].startswith("http") and "Accessed 2026-11-18" not in s["revision_or_access_date"]:
                    problems.append({"entry": e["id"], "undated": s["path_or_url"]})
            blob = json.dumps(e, ensure_ascii=False) + json.dumps(receipt_map[e["id"]], ensure_ascii=False)
            for hit in re.findall(r"(?i)\b10\.\d{4,9}/\S+|arxiv\.org|\barXiv:\s*\d{4}\.\d{4,5}", blob):
                problems.append({"entry": e["id"], "identifier": hit})
        return problems

    check("external-citations-fetched", not citation_problems(mine, receipts), citation_problems(mine, receipts))

    # 11. Dependency files named in the receipts: same bytes and the quoted text (main checkout package dir).
    if args.main:
        dep_rows = {}
        for rel, (digest, needles) in DEPENDENCY.items():
            path = args.main / ".lake/packages/quantumInfo" / rel
            data = path.read_bytes()
            text = data.decode()
            dep_rows[rel] = {"sha256_ok": hashlib.sha256(data).hexdigest() == digest,
                             "text_ok": all(n in text for n in needles),
                             "in_receipt_findings": any(digest in r["evidence"]["findings"] for r in receipts.values())}
        manifest = json.loads(git_show("lake-manifest.json"))
        pin = next(p["rev"] for p in manifest["packages"] if p["name"] == "quantumInfo")
        check("dependency-files-match-findings",
              pin == "9eed7dc0387f29f24f6f746163d4d9613de0c680" and all(all(v.values()) for v in dep_rows.values()),
              {"manifest_pin": pin, "files": dep_rows})

    # 12. Advisory coverage record: add the three ids to the QuantumDarwinism domain's required concepts.
    mapping = json.loads(git_show("dashboard/src/data/glossary-coverage.json"))
    inventory = cov.discover(WORKTREE)
    ids_after = existing_ids | set(IDS)
    proposal = copy.deepcopy(mapping["source_domains"][DOMAIN])
    proposal["terms"] = proposal["terms"] + [i for i in IDS if i not in proposal["terms"]]
    before = cov.audit_mapping(copy.deepcopy(mapping), ids_after, inventory, WORKTREE)
    merged = copy.deepcopy(mapping)
    merged["source_domains"][DOMAIN] = proposal
    after = cov.audit_mapping(merged, ids_after, inventory, WORKTREE)
    added = error_keys(after) - error_keys(before)
    report["coverage_proposal"] = {"source_domain": DOMAIN, "terms_after": proposal["terms"],
                                   "scope_unchanged": proposal["scope"]}
    check("coverage-proposal", not added, {"added_errors": [list(k) for k in added],
                                           "hard_errors_before": sum(error_keys(before).values()),
                                           "hard_errors_after": sum(error_keys(after).values())})

    # 13. Mutation controls: each mutant must be rejected by the same instruments.
    controls = []

    def control(name: str, rejected: bool, observed) -> None:
        controls.append({"name": name, "expected": "rejected", "observed": observed, "rejected": bool(rejected)})

    m = copy.deepcopy(mine[0]); m["match_terms"].append("projective measurement")
    r = cov.audit_entries(copy.deepcopy(existing) + [m] + copy.deepcopy(mine[1:]), WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "ambiguous-match-term" and "projective measurement" in x["detail"]]
    control("collision-mutant: add 'projective measurement' (owned by observable-measurement) to povm", bool(hit), hit)

    m = copy.deepcopy(mine[1]); m["html"] = m["html"].replace("proves the equal-prior case", "proves the general-prior case", 1)
    r = cov.review_freshness(m, WORKTREE)
    control("wording-mutant: trace-distance 'equal-prior' -> 'general-prior' after review",
            bool(r["stale"]) and m["html"] != mine[1]["html"], r["stale"])

    m = copy.deepcopy(mine[2]); m["match_terms"] = m["match_terms"] + ["accessible information"]
    r = cov.review_freshness(m, WORKTREE)
    control("matching-mutant: add 'accessible information' to holevo-quantity after review", bool(r["stale"]), r["stale"])

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        for e in mine:
            for rel in [e["review"]["receipt"]["path"]] + [s["path"] for s in e["review"]["source_snapshots"]]:
                (root / rel).parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(WORKTREE / rel, root / rel)
        clean = {e["id"]: cov.review_freshness(e, root) for e in mine}
        clean_ok = all(c["bound"] and not c["errors"] and not c["stale"] for c in clean.values())
        povm_receipt = root / mine[0]["review"]["receipt"]["path"]
        original = povm_receipt.read_bytes()
        povm_receipt.write_text(original.decode().replace("new-source-reviewed-concept", "source-verified"))
        r = cov.review_freshness(mine[0], root)
        control("receipt-tamper-mutant: povm receipt disposition edited after hashing (clean copy first)",
                bool(r["errors"]) and clean_ok, {"clean_copy_ok": clean_ok, "tampered": r["errors"]})
        povm_receipt.write_bytes(original)

        disc = root / "PhysProof/Foundations/QuantumDarwinism/FiniteQuantumRecordDiscrimination.lean"
        original = disc.read_bytes()
        disc.write_text(original.decode().replace("def helstromPOVM (ρ σ : MState d) : POVM (Fin 2) d :=\n  effectPOVM (projLE 0",
                                                  "def helstromPOVM (ρ σ : MState d) : POVM (Fin 2) d :=\n  effectPOVM (projLT 0", 1))
        r = cov.review_freshness(mine[1], root)
        control("source-drift-mutant: change the Helstrom effect projLE -> projLT in FiniteQuantumRecordDiscrimination.lean",
                bool(r["stale"]) and disc.read_bytes() != original, r["stale"])
        disc.write_bytes(original)

        manifest = root / "lake-manifest.json"
        original = manifest.read_bytes()
        manifest.write_text(original.decode().replace('"rev": "9eed7dc0387f29f24f6f746163d4d9613de0c680"',
                                                      '"rev": "0000000000000000000000000000000000000000"', 1))
        r = {e["id"]: cov.review_freshness(e, root)["stale"] for e in mine}
        control("dependency-pin-mutant: move the quantumInfo pin in lake-manifest.json; all three reviews must go stale",
                all(r.values()) and manifest.read_bytes() != original, r)
        manifest.write_bytes(original)

    m = copy.deepcopy(mine[0])
    m["review"]["source_snapshots"] = [s for s in m["review"]["source_snapshots"] if s["path"] != "lake-manifest.json"]
    r = unbound_mentions([m])
    control("unbound-mention-mutant: drop lake-manifest.json from the povm snapshots ('Lean-QuantumInfo' unbound)", bool(r), r)

    m = copy.deepcopy(mine[2])
    m["review"]["source_snapshots"] = [s for s in m["review"]["source_snapshots"] if not s["path"].endswith("ObjectivitySharpness.lean")]
    r = unresolved_names([m])
    control("unbound-name-mutant: drop ObjectivitySharpness.lean from holevo-quantity (hHolevo must not resolve)",
            any(x["name"] == "hHolevo" for x in r), r)

    m = copy.deepcopy(mine[1]); m["html"] = m["html"].replace("traceDistance_le_one", "traceDistance_le_two", 1)
    r = unresolved_names([m])
    control("declaration-mutant: cite nonexistent traceDistance_le_two in trace-distance-helstrom", bool(r), r)

    m = copy.deepcopy(mine[0]); m["html"] = m["html"].replace('<a href="#observable-measurement">projective measurement</a>',
                                                              '<a href="#povm">projective measurement</a>', 1)
    r = semantic([m])
    control("semantic-mutant: 'projective measurement' linked to #povm", bool(r), r)

    m = copy.deepcopy(mine[1])
    scope = re.search(r'<p class="entry-scope">.*?</p>', m["html"], flags=re.S).group(0)
    m["html"] = m["html"].replace(scope, scope + "\n" + scope, 1)
    grown = len(definition_text(m["html"]))
    control("length-mutant: repeat the trace-distance scope paragraph (popup must exceed the base maximum)",
            grown > base_max, {"chars": grown, "base_max": base_max})

    m = copy.deepcopy(mine[2]); m["html"] = m["html"].replace('class="entry-definition"', 'class="entry-scope"', 1)
    r = cov.audit_entries([m], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "definition-count"]
    control("markup-mutant: remove the holevo-quantity entry-definition paragraph", bool(hit), hit)

    m = copy.deepcopy(mine[2])
    m["html"] = m["html"].replace("</p>\n", ' <a href="https://doi.org/10.0000/unfetched" target="_blank" rel="noopener">x</a></p>\n', 1)
    r = citation_problems([m], receipts)
    control("citation-mutant: add an unfetched DOI link to holevo-quantity", bool(r), r)

    r = cov.audit_mapping(copy.deepcopy(merged), existing_ids, inventory, WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "missing-required-concept" and x.get("term") in IDS]
    control("coverage-order-mutant: merge the domain proposal without inserting the fragments", len(hit) == 3, hit)

    report["controls"] = controls
    check("mutation-controls-all-rejected", all(c["rejected"] for c in controls),
          [c["name"] for c in controls if not c["rejected"]])

    # 14. Corpus reach (read-only, main checkout): lexical mentions only, not a definition review.
    if args.main:
        corpus = cov.corpus_report(existing + mine, args.main)
        report["corpus_reach"] = {i: corpus["term_occurrences"].get(i, 0) for i in IDS}
        report["corpus_files"] = corpus["file_count"]

    report["failures"] = failures
    (HERE / "validation.json").write_text(json.dumps(report, indent=1, ensure_ascii=False, default=str) + "\n")
    print(json.dumps({"failures": failures, "checks": {k: v["ok"] for k, v in report["checks"].items()},
                      "controls_rejected": f"{sum(c['rejected'] for c in controls)}/{len(controls)}",
                      "corpus_reach": report.get("corpus_reach")}, ensure_ascii=False))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
