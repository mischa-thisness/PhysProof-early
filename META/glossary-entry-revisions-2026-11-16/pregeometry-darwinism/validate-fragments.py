#!/usr/bin/env python3
"""Validate the six revised glossary rows against the BASE catalogue, read-only.

Run from the worktree root:
  python3 META/glossary-entry-revisions-2026-11-16/pregeometry-darwinism/validate-fragments.py \
      [--main /path/to/main/checkout]

Uses the repository's own checkers (scripts/check-glossary-coverage.py,
scripts/check-glossary-semantic.py and the popup extractor of scripts/build-glossary.py,
loaded without executing that generator's top level). The catalogue and every source are
read from Git at BASE. Nothing outside this directory is written; mutation controls run
in memory or in a temporary directory that is deleted afterwards. Writes validation.json
beside this script and exits nonzero on any failure.
"""
from __future__ import annotations

import argparse
import ast
import copy
import fnmatch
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
OUT_REL = "META/glossary-entry-revisions-2026-11-16/pregeometry-darwinism"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
OLD_REVIEW = "1b243a5077a9464ed7bb6b209b4407e67916832b"
IDS = ["myrheim-meyer-dimension", "sprinkling", "tensor-network", "quantum-discord",
       "spectrum-broadcast-structure", "holographic-entropy"]
UNCHANGED_FIELDS = ("id", "title", "category", "aliases", "match_terms", "code_terms")
EDITABLE_FIELDS = {"html", "source_references", "editorial_review", "review"}
# <code> spans naming modules or files rather than declarations.
MODULE_CODE = {"FourQutritPerfectTensor", "TwoPerfectTensorContraction"}

# BASE wording the revision removes because the source contradicts it.
CONTRADICTED = {
    "myrheim-meyer-dimension": ["two named dimension results are opaque placeholder axioms",
                                "with no implemented estimator or convergence statement"],
    "quantum-discord": ["PhysProof’s current quantumDiscord"],
    "holographic-entropy": ["by4G"],
}
# Admissions and placeholder statements that must survive verbatim.
KEPT = {
    "myrheim-meyer-dimension": ["<code>MyrheimMeyerDimensionHolds</code> remains an opaque placeholder asserted by axiom",
                                "Fluctuations and manifold assumptions remain essential."],
    "sprinkling": ["It carries no probability measure or Poisson count law.",
                   "the expected-count claim remains an opaque placeholder."],
    "tensor-network": ["Its HaPPYCode carries an opaque perfection premise",
                       "These structures alone do not derive a physical spacetime geometry"],
    "quantum-discord": ["Results about that proxy must not be presented as proofs about standard discord.",
                        "Standard zero discord on one side does not by itself establish a spectrum broadcast structure."],
    "spectrum-broadcast-structure": ["Claims relating approximate SBS and quantum Darwinism need their own hypotheses",
                                     "<code>StrongQDImpliesApproxSBS</code>, asserted by axiom."],
    "holographic-entropy": ["They do not construct the surface, calculate a boundary density matrix or prove AdS/CFT.",
                            "These are finite instances, not a general RT theorem."],
}
# Declarations each row calls proved: each must carry an assert_pure_kernel guard in a bound source.
CLAIMED_PROVED = {
    "myrheim-meyer-dimension": ["myrheimMeyer_2d", "MyrheimMeyer2dHolds.placeholder",
                                "myrheimMeyer_2d_finite_poisson_bias", "estimate", "estimate_some_iff",
                                "ae_dimension_consistency"],
    "sprinkling": ["countIn_law", "countIn_iIndepFun_of_pairwise_disjoint", "spatialLaw_ae_noCollisions",
                   "sampleMeasure_isLocallyFinite", "expected_mass", "finiteVolume_count_law",
                   "finiteVolume_counts_iIndepFun", "countingMeasureLaw_lorentz", "countingMeasureLaw_poincare",
                   "samplingLaw_ae_simple", "retainedCausalSet"],
    "tensor-network": ["all_balanced_marginals", "scaledFlattening_unitary", "two_cut_entropy_identity"],
    "quantum-discord": ["correlation_attained", "discord_bounds", "product_control", "cq_zero_discord",
                        "bell_all_bases_control"],
    # sbs_characterization is described (an accessor), not claimed as a result; it has no in-source
    # assert_pure_kernel guard, and its purity is recorded from the scratch census instead.
    "spectrum-broadcast-structure": ["arbitrary_state_sbs_iff",
                                     "arbitrary_state_sbs_approximation", "exists_basis_sbs_iff",
                                     "ghz_every_basis_obstruction"],
    "holographic-entropy": ["two_cut_entropy_identity", "entropy_eq_min_generalizedCost"],
}
# Placeholder forms the rows assert, checked on the BASE source text.
PREMISES = [
    ("PhysProof/Foundations/Pregeometry/Sprinkling.lean", "opaque", "MyrheimMeyerDimensionHolds"),
    ("PhysProof/Foundations/Pregeometry/Sprinkling.lean", "axiom", "MyrheimMeyerDimensionHolds.placeholder"),
    ("PhysProof/Foundations/Pregeometry/Sprinkling.lean", "def", "MyrheimMeyer2dHolds"),
    ("PhysProof/Foundations/Pregeometry/Sprinkling.lean", "theorem", "MyrheimMeyer2dHolds.placeholder"),
    ("PhysProof/Foundations/Pregeometry/Sprinkling.lean", "opaque", "SprinklingExpectedCountHolds"),
    ("PhysProof/Foundations/Pregeometry/Sprinkling.lean", "axiom", "SprinklingExpectedCountHolds.placeholder"),
    ("PhysProof/Foundations/Pregeometry/TensorNetwork.lean", "opaque", "IsPerfectHaPPY"),
    ("PhysProof/Foundations/Pregeometry/TensorNetwork.lean", "axiom", "IsPerfectHaPPY.placeholder"),
    ("PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean", "opaque", "StrongQDImpliesApproxSBS"),
    ("PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean", "axiom", "strong_qd_implies_approx_sbs"),
]
KEYWORD = r"^[ \t]*(?:@\[[^\]]*\][ \t]*)?(?:(?:private|protected|noncomputable)[ \t]+)*(theorem|lemma|def|abbrev|structure|instance|class|axiom|inductive|opaque)[ \t]+([\w.']+)"
# Negative claims, as git-grep instruments with their allowed hit sets.
ORDERING_PATTERN = r"causalFraction|prefixFraction|ordering fraction|ordering-fraction|OrderingFraction"
ORDERING_ALLOWED = {
    "PhysProof/Foundations/Pregeometry/MyrheimMeyerConcentration.lean",
    "PhysProof/Foundations/Pregeometry/MyrheimMeyerDiamondTransport.lean",
    "PhysProof/Foundations/Pregeometry/MyrheimMeyerPoisson.lean",
    "PhysProof/Foundations/Pregeometry/MyrheimMeyerPoissonConsistency.lean",
    "PhysProof/Foundations/Pregeometry/MyrheimMeyerStrongLaw.lean",
    "PhysProof/Foundations/Pregeometry/MyrheimMeyerTwoDimensional.lean",
    "PhysProof/Foundations/Pregeometry/Sprinkling.lean",
    "PhysProof/Validation/QuantumGravity/MyrheimMeyerHighDimTest.lean",  # closed-form values only
    "PhysProof/Validation/QuantumGravity/MyrheimMeyerTest.lean",         # closed-form values only
}
HAPPY_PATTERN = r"HaPPYCode|IsPerfectHaPPY"
HAPPY_ALLOWED = {"PhysProof/Foundations/Pregeometry/TensorNetwork.lean", "PhysProof/Axioms/MathLibDebt.lean"}
SPRINKLING_VALUE = r"Sprinkling\.mk|trivialSprinkling|:\s*Sprinkling\b|Sprinkling\s+\(?[\w.]+\)?\s+\(?[\w.]+\)?\s*:="
POISSON_GLOBS = ["PhysProof/Foundations/Pregeometry/PoissonSpatial*.lean", "PhysProof/Foundations/Pregeometry/PoissonCount.lean",
                 "PhysProof/Physics/QFT/FreeField/PoissonMinkowski*.lean"]
FINITE_CODE_FILES = ["PhysProof/Foundations/Pregeometry/FourQutritPerfectTensor.lean",
                     "PhysProof/Foundations/Pregeometry/TwoPerfectTensorContraction.lean",
                     "PhysProof/Foundations/Pregeometry/ThreeQutritBulkEntropy.lean"]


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


def git(*args: str) -> subprocess.CompletedProcess:
    return subprocess.run(["git", "-C", str(WORKTREE), *args], capture_output=True)


def git_show(path: str, rev: str = BASE) -> bytes:
    return subprocess.run(["git", "-C", str(WORKTREE), "show", f"{rev}:{path}"], check=True,
                          capture_output=True).stdout


def error_keys(result: dict) -> Counter:
    return Counter((e["code"], e.get("term", ""), e["detail"]) for e in result["errors"])


def fingerprint(entry: dict) -> str:
    content = {k: entry.get(k, [] if k == "code_terms" else None)
               for k in ("id", "title", "category", "html", "aliases", "match_terms", "code_terms")}
    return hashlib.sha256(json.dumps(content, ensure_ascii=False, sort_keys=True,
                                     separators=(",", ":")).encode()).hexdigest()


def declaration_forms(text: str) -> set[tuple[str, str]]:
    return {(m.group(1), m.group(2)) for m in re.finditer(KEYWORD, text, re.M)}


def premise_failures(texts: dict[str, str]) -> list[dict]:
    bad = []
    for path, kind, name in PREMISES:
        forms = declaration_forms(texts[path])
        kinds = {k for k, n in forms if n == name}
        if kinds != {kind}:
            bad.append({"path": path, "name": name, "expected": kind, "found": sorted(kinds)})
    return bad


_TREE: list[str] = []


def grep_files(pattern: str, globs: list[str], rev: str = BASE) -> set[str]:
    """Python-regex grep over the .lean files of the BASE tree that match the globs."""
    if not _TREE:
        _TREE.extend(git("ls-tree", "-r", "--name-only", rev, "PhysProof").stdout.decode().split())
    paths = [p for p in _TREE if p.endswith(".lean") and any(fnmatch.fnmatch(p, g) for g in globs)]
    return grep_texts(pattern, {p: git_show(p, rev).decode() for p in paths})


def grep_texts(pattern: str, files: dict[str, str]) -> set[str]:
    return {p for p, text in files.items() if re.search(pattern, text, re.M)}


def apply_changes(html: str, changes: list[dict]) -> tuple[str, list[str]]:
    problems = []
    for c in changes:
        count = html.count(c["old"])
        if count != 1:
            problems.append(f"old text occurs {count} times: {c['old'][:50]!r}")
            continue
        html = html.replace(c["old"], c["new"], 1)
    return html, problems


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--main", type=Path, default=None, help="main checkout, read-only, for drift")
    args = parser.parse_args()
    cov = load("glossary_coverage", WORKTREE / "scripts/check-glossary-coverage.py")
    sem = load("glossary_semantic", WORKTREE / "scripts/check-glossary-semantic.py")
    definition_text = popup_extractor()
    existing = json.loads(git_show("dashboard/src/data/glossary-entries.json"))
    base_by_id = {e["id"]: e for e in existing}
    mine = [json.loads((HERE / "entries" / f"{i}.json").read_text()) for i in IDS]
    receipts = {i: json.loads((HERE / "reviews" / f"{i}.json").read_text()) for i in IDS}
    report: dict = {"base": BASE, "existing_entries": len(existing), "revised_entries": len(mine), "checks": {}}
    failures: list[str] = []

    def check(name: str, ok: bool, detail) -> None:
        report["checks"][name] = {"ok": bool(ok), "detail": detail}
        if not ok:
            failures.append(name)

    # 1. Each id exists exactly once at BASE.
    counts = Counter(e["id"] for e in existing)
    check("ids-exist", all(counts[i] == 1 for i in IDS), {i: counts[i] for i in IDS})

    # 2. Identity and matching vocabulary unchanged; only the editable fields differ.
    def identity_drift(rows: list[dict]) -> list[dict]:
        drift = []
        for e in rows:
            b = base_by_id[e["id"]]
            for k in UNCHANGED_FIELDS:
                if e.get(k) != b.get(k):
                    drift.append({"entry": e["id"], "field": k})
            for k in set(e) | set(b):
                if k not in UNCHANGED_FIELDS and k not in EDITABLE_FIELDS and e.get(k) != b.get(k):
                    drift.append({"entry": e["id"], "field": k})
        return drift

    drift = identity_drift(mine)
    check("identity-and-match-terms-unchanged", not drift, drift)

    # 3. The receipt's change log is the whole html edit.
    def log_mismatch(rows: list[dict], logs: dict[str, list[dict]]) -> list[dict]:
        bad = []
        for e in rows:
            rebuilt, problems = apply_changes(base_by_id[e["id"]]["html"], logs[e["id"]])
            if problems or rebuilt != e["html"]:
                bad.append({"entry": e["id"], "problems": problems, "reproduces": rebuilt == e["html"]})
        return bad

    logs = {i: receipts[i]["evidence"]["changes"] for i in IDS}
    mismatch = log_mismatch(mine, logs)
    check("change-log-reproduces-html", not mismatch,
          {"mismatch": mismatch, "changes": {i: [c["kind"] for c in logs[i]] for i in IDS}})
    check("receipt-entry-matches-row", all(receipts[e["id"]]["entry"]["html"] == e["html"] for e in mine),
          "html in each authored receipt equals the bound row")

    # 4. Contradicted wording present at BASE and gone; admissions kept.
    def contradicted_state(rows: list[dict]) -> dict:
        state = {}
        for e in rows:
            for phrase in CONTRADICTED.get(e["id"], []):
                state[f"{e['id']}: {phrase}"] = {"at_base": phrase in base_by_id[e["id"]]["html"],
                                                 "after": phrase in e["html"]}
        return state

    cstate = contradicted_state(mine)
    check("contradicted-wording-removed", all(v["at_base"] and not v["after"] for v in cstate.values()), cstate)

    def missing_kept(rows: list[dict]) -> list[str]:
        return [f"{e['id']}: {p}" for e in rows for p in KEPT.get(e["id"], []) if p not in e["html"]]

    kept = missing_kept(mine)
    check("admissions-kept", not kept, {"missing": kept, "phrases_checked": sum(len(v) for v in KEPT.values())})

    # 5. Premise forms at BASE, and the historical form at the old review revision.
    texts = {p: git_show(p).decode() for p, _, _ in PREMISES}
    bad_premises = premise_failures(texts)
    old = declaration_forms(git_show("PhysProof/Foundations/Pregeometry/Sprinkling.lean", OLD_REVIEW).decode())
    old_2d = sorted({k for k, n in old if n in ("MyrheimMeyer2dHolds", "MyrheimMeyer2dHolds.placeholder")})
    mmdc = git_show("PhysProof/Foundations/Pregeometry/MyrheimMeyerDimensionConsistency.lean").decode()
    clip = "0 < r ∧ 2 ≤ d ∧ ratio d = min r (1/4)" in mmdc and "estimate r = none ↔ r ≤ 0" in mmdc
    check("premise-placeholder-forms", not bad_premises and old_2d == ["axiom", "opaque"] and clip,
          {"base_mismatches": bad_premises, "old_review_2d_forms": old_2d, "estimate_clipping_statement": clip,
           "premises_checked": len(PREMISES)})

    # 6. Every declaration called proved has an assert_pure_kernel guard in a bound source.
    def unguarded(rows: list[dict], claims: dict[str, list[str]]) -> list[dict]:
        bad = []
        for e in rows:
            corpus = "\n".join(git_show(s["path"]).decode() for s in e["review"]["source_snapshots"])
            for name in claims[e["id"]]:
                if not re.search(r"^assert_pure_kernel\s+(?:[\w.']+\.)?" + re.escape(name) + r"\s*$", corpus, re.M):
                    bad.append({"entry": e["id"], "name": name})
        return bad

    ug = unguarded(mine, CLAIMED_PROVED)
    check("claimed-proved-are-guarded", not ug,
          {"unguarded": ug, "names_checked": sum(len(v) for v in CLAIMED_PROVED.values())})

    # 7. Negative claims as instruments over BASE.
    ordering = grep_files(ORDERING_PATTERN, ["PhysProof/*"])
    happy = grep_files(HAPPY_PATTERN, ["PhysProof/*"])
    sprinkling_values = grep_files(SPRINKLING_VALUE, POISSON_GLOBS)
    tn_imports = [p for p in FINITE_CODE_FILES if "PhysProof.Foundations.Pregeometry.TensorNetwork" in git_show(p).decode()]
    check("negative-claims-at-base",
          ordering <= ORDERING_ALLOWED and happy <= HAPPY_ALLOWED and not sprinkling_values and not tn_imports,
          {"ordering_fraction_hits": sorted(ordering), "outside_allowed": sorted(ordering - ORDERING_ALLOWED),
           "happy_hits": sorted(happy), "sprinkling_values_in_poisson_modules": sorted(sprinkling_values),
           "finite_codes_importing_TensorNetwork": tn_imports})

    # 8. Status of the replaced BASE reviews at BASE (stale unless their snapshots equal BASE).
    base_status = {}
    for i in IDS:
        snaps = base_by_id[i]["review"].get("source_snapshots", [])
        base_status[i] = {s["path"]: ("fresh" if hashlib.sha256(git_show(s["path"])).hexdigest() == s["sha256"]
                                      else "stale") for s in snaps}
    expected_fresh = {"tensor-network"}
    check("base-review-status-recorded",
          all((set(v.values()) == {"fresh"}) == (i in expected_fresh) for i, v in base_status.items()), base_status)

    # 9. Structural audit with the repository checker: errors introduced by replacing the rows.
    replaced = [copy.deepcopy(next((m for m in mine if m["id"] == e["id"]), e)) for e in existing]
    baseline = cov.audit_entries(copy.deepcopy(existing), WORKTREE)
    combined = cov.audit_entries(replaced, WORKTREE)
    introduced = error_keys(combined) - error_keys(baseline)
    check("audit-entries-introduced-errors", not introduced,
          {"introduced": [list(k) for k in introduced],
           "baseline_errors_environment_only": sum(error_keys(baseline).values()),
           "combined_match_terms": combined["match_terms"], "baseline_match_terms": baseline["match_terms"]})
    bound = [i for i in IDS if i not in combined["unreviewed_entries"] and i not in combined["unbound_source_reviews"]]
    check("rows-count-as-evidence-bound", bound == IDS, {"bound": bound})
    ambiguous = [e for e in combined["errors"] if e["code"] == "ambiguous-match-term" and any(i in e["term"] for i in IDS)]
    check("match-term-collisions", not ambiguous, ambiguous)

    # 10. Version-2 binding of each row to its receipt and sources.
    fresh = {e["id"]: cov.review_freshness(e, WORKTREE) for e in mine}
    check("review-freshness", all(r["bound"] and not r["errors"] and not r["stale"] for r in fresh.values()), fresh)
    check("disposition", all(receipts[i]["evidence"]["disposition"] in cov.ACCEPTED_REVIEW_DISPOSITIONS for i in IDS),
          {i: receipts[i]["evidence"]["disposition"] for i in IDS})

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
    check("snapshots-equal-base", not snap_drift,
          {"drift": snap_drift, "snapshots": sum(len(e["review"]["source_snapshots"]) for e in mine)})

    # 12. Popup definition extraction and length.
    popups = {}
    for e in mine:
        text = definition_text(e["html"])
        popups[e["id"]] = {"chars": len(text), "base_chars": len(definition_text(base_by_id[e["id"]]["html"])),
                           "has_intuition": "Fidelity:" in text or "Intuition and limits" in text}
    check("popup-definition", all(p["chars"] > 200 and not p["has_intuition"] for p in popups.values()), popups)
    base_lengths = sorted(len(definition_text(e["html"])) for e in existing)
    base_max = base_lengths[-1]
    check("popup-length-within-base-range", all(p["chars"] <= base_max for p in popups.values()),
          {"base_max": base_max, "base_median": base_lengths[len(base_lengths) // 2],
           "base_p99": base_lengths[int(0.99 * len(base_lengths))],
           "revised": {i: p["chars"] for i, p in popups.items()}})

    # 13. Semantic link lint over the revised html.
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

    # 14. Cross-references only to ids that exist at BASE (none from concurrent packages).
    def foreign_links(rows: list[dict]) -> list[dict]:
        ids = set(base_by_id)
        return [{"entry": e["id"], "href": h} for e in rows for h in re.findall(r'href="#([^"]+)"', e["html"])
                if h not in ids]

    fl = foreign_links(mine)
    check("cross-references-exist-at-base", not fl, fl)

    # 15. Every repository declaration named in <code> exists in that row's bound BASE sources.
    def unresolved_names(rows: list[dict]) -> list[dict]:
        missing = []
        for e in rows:
            local = [s["path"] for s in e["review"]["source_snapshots"]]
            corpus = "\n".join(git_show(p).decode() for p in local)
            for name in re.findall(r"<code>([^<]+)</code>", e["html"]):
                if name.startswith("PhysProof/") or name.endswith(".lean"):
                    if name not in local and not any(p.endswith(name) for p in local):
                        missing.append({"entry": e["id"], "name": name, "why": "file not bound"})
                    continue
                if name in MODULE_CODE:
                    if not any(name in p for p in local):
                        missing.append({"entry": e["id"], "name": name, "why": "module not bound"})
                    continue
                leaf = name.split(".")[-1]
                if not re.search(r"(?<![\w'])" + re.escape(leaf) + r"(?![\w'])", corpus):
                    missing.append({"entry": e["id"], "name": name, "why": "declaration not found"})
        return missing

    unresolved = unresolved_names(mine)
    check("code-names-resolve", not unresolved,
          {"unresolved": unresolved,
           "code_spans_checked": sum(len(re.findall(r"<code>([^<]+)</code>", e["html"])) for e in mine)})

    # 16. A prose mention of a repository module family must be bound to a hashed source of that family.
    tree = git("ls-tree", "-r", "--name-only", BASE, "PhysProof").stdout.decode().split()
    stems = {part.removesuffix(".lean") for path in tree for part in path.split("/")[1:]}
    stems = {t for t in stems if len(t) >= 8 and t[0].isupper()} - {"PhysProof"}
    aliases = {"HaPPY": "Foundations/Pregeometry/TensorNetwork.lean"}

    def unbound_mentions(rows: list[dict]) -> list[dict]:
        found = []
        for e in rows:
            prose = re.sub(r'<p class="entry-references">.*?</p>', "", e["html"], flags=re.S)
            prose = re.sub(r"<p>(?:<a [^>]*>)?Source: .*?</p>", "", prose, flags=re.S)
            prose = re.sub(r"<[^>]+>", " ", prose)
            snaps = [snap["path"] for snap in e["review"]["source_snapshots"]]
            for word in sorted(set(re.findall(r"[A-Za-z][A-Za-z0-9]+", prose))):
                camel = len(word) >= 8 and sum(ch.isupper() for ch in word) >= 2
                family = [t for t in stems if t.startswith(word)] if camel else []
                needle = aliases.get(word) or (word if family else None)
                if needle and not any(needle in path for path in snaps):
                    found.append({"entry": e["id"], "mention": word, "needs_bound_source_matching": needle})
        return found

    unbound = unbound_mentions(mine)
    check("prose-module-mentions-bound", not unbound, unbound)

    # 17. Pinned sourcehut links: revision contained in sourcehut/main, path present there.
    def bad_links(rows: list[dict]) -> list[dict]:
        bad = []
        for e in rows:
            for rev, path in re.findall(r"https://git\.sr\.ht/~thisness-us/PhysProof-alpha/tree/([0-9a-f]+)/item/([^\"]+)",
                                        e["html"]):
                anc = git("merge-base", "--is-ancestor", rev, "sourcehut/main").returncode == 0
                exists = git("cat-file", "-e", f"{rev}:{path}").returncode == 0
                if not (anc and exists):
                    bad.append({"entry": e["id"], "rev": rev, "path": path, "in_sourcehut_main": anc, "exists": exists})
        return bad

    bl = bad_links(mine)
    links_checked = sum(len(re.findall(r"https://git\.sr\.ht/", e["html"])) for e in mine)
    check("sourcehut-links-resolve", not bl, {"bad": bl, "links_checked": links_checked})

    # 18. Mutation controls: each mutant must be rejected by the same instruments.
    controls = []

    def control(name: str, rejected: bool, observed) -> None:
        controls.append({"name": name, "expected": "rejected", "observed": observed, "rejected": bool(rejected)})

    by = {e["id"]: e for e in mine}
    m = copy.deepcopy(by["myrheim-meyer-dimension"])
    m["html"] = m["html"].replace("remains an opaque placeholder asserted by axiom", "is proved", 1)
    r = cov.review_freshness(m, WORKTREE)
    control("wording-mutant: myrheim placeholder 'remains ... asserted by axiom' -> 'is proved' after review",
            bool(r["stale"]) and bool(missing_kept([m])), {"stale": r["stale"], "kept_missing": missing_kept([m])})

    m = copy.deepcopy(by["myrheim-meyer-dimension"])
    m["html"] = m["html"].replace("is instead a proved concrete statement",
                                  "is one of two named dimension results are opaque placeholder axioms", 1)
    cs = contradicted_state([m])
    control("contradiction-reinsertion-mutant: myrheim row reintroduces the BASE claim",
            not all(v["at_base"] and not v["after"] for v in cs.values()), cs)

    m = copy.deepcopy(by["spectrum-broadcast-structure"]); m["match_terms"] = m["match_terms"] + ["broadcast structure"]
    r = cov.review_freshness(m, WORKTREE)
    control("matching-mutant: add 'broadcast structure' to spectrum-broadcast-structure",
            bool(r["stale"]) and bool(identity_drift([m])), {"stale": r["stale"], "drift": identity_drift([m])})

    mm = log_mismatch([by["holographic-entropy"]],
                      {"holographic-entropy": [c for c in logs["holographic-entropy"] if c["kind"] != "editorial"]})
    control("change-log-mutant: omit holographic-entropy's editorial 'by 4G' change from its log", bool(mm), mm)

    mutant_texts = dict(texts)
    mutant_texts["PhysProof/Foundations/Pregeometry/Sprinkling.lean"] = texts[
        "PhysProof/Foundations/Pregeometry/Sprinkling.lean"].replace(
        "def MyrheimMeyer2dHolds : Prop :=", "opaque MyrheimMeyer2dHolds : Prop\naxiom MyrheimMeyer2dHolds.placeholder : MyrheimMeyer2dHolds\ndef MyrheimMeyer2dHoldsOld : Prop :=", 1)
    pf = premise_failures(mutant_texts)
    control("premise-instrument-mutant: Sprinkling.lean with MyrheimMeyer2dHolds re-declared opaque plus axiom", bool(pf), pf)

    claims = copy.deepcopy(CLAIMED_PROVED); claims["myrheim-meyer-dimension"].append("myrheimMeyerDimension")
    ug2 = unguarded([by["myrheim-meyer-dimension"]], claims)
    control("guard-mutant: call the placeholder-backed myrheimMeyerDimension proved", bool(ug2), ug2)

    m = copy.deepcopy(by["myrheim-meyer-dimension"])
    m["html"] = m["html"].replace("<code>ae_dimension_consistency</code>", "<code>ae_dimension_consistency_four</code>", 1)
    r = unresolved_names([m])
    control("declaration-mutant: cite nonexistent ae_dimension_consistency_four", bool(r), r)

    m = copy.deepcopy(by["sprinkling"])
    m["review"]["source_snapshots"] = [s for s in m["review"]["source_snapshots"] if "PoissonMinkowski" not in s["path"]]
    r = unbound_mentions([m])
    control("unbound-mention-mutant: drop every PoissonMinkowski snapshot from sprinkling", bool(r), r)

    files = {p: git_show(p).decode() for p in sorted(ordering)}
    files["PhysProof/Physics/QFT/FreeField/PoissonMinkowskiOrderingFraction4D.lean"] = (
        "theorem fourDim_mean_causalFraction : True := trivial\n")
    out = grep_texts(ORDERING_PATTERN, files) - ORDERING_ALLOWED
    control("negative-claim-instrument-mutant: a synthetic 4D causalFraction module outside the allowed set",
            bool(out), sorted(out))
    hits = re.findall(SPRINKLING_VALUE, "def s : Sprinkling M ρ := trivialSprinkling M x hρ")
    control("sprinkling-value-instrument-mutant: the pattern sees a constructed Sprinkling value", bool(hits), hits)

    m = copy.deepcopy(by["tensor-network"])
    m["html"] = m["html"].replace("Explicit finite tensors", '<a href="#perfect-tensor">Perfect tensors</a> and explicit finite tensors', 1)
    r = foreign_links([m])
    control("cross-reference-mutant: link tensor-network to the absent id #perfect-tensor", bool(r), r)

    m = copy.deepcopy(by["quantum-discord"])
    m["html"] = m["html"].replace(f"tree/{BASE}/item/PhysProof/Foundations/QuantumDarwinism/FiniteQuantumProjectiveDiscord",
                                  f"tree/{'f' * 40}/item/PhysProof/Foundations/QuantumDarwinism/FiniteQuantumProjectiveDiscord", 1)
    r = bad_links([m])
    control("link-mutant: pin the projectiveDiscord link to a nonexistent revision", bool(r), r)

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        e = by["myrheim-meyer-dimension"]
        receipt_path = e["review"]["receipt"]["path"]
        for rel in [receipt_path] + [s["path"] for s in e["review"]["source_snapshots"]]:
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            (root / rel).write_bytes(git_show(rel) if rel.startswith("PhysProof/") else (WORKTREE / rel).read_bytes())
        clean = cov.review_freshness(e, root)
        (root / receipt_path).write_text((root / receipt_path).read_text().replace(
            "corrected-and-source-reviewed", "source-verified"))
        r = cov.review_freshness(e, root)
        control("receipt-tamper-mutant: myrheim receipt disposition edited after hashing (clean copy first)",
                bool(r["errors"]) and clean["bound"] and not clean["errors"] and not clean["stale"],
                {"clean_copy": clean, "tampered": r["errors"]})
        (root / receipt_path).write_bytes((WORKTREE / receipt_path).read_bytes())
        src = root / "PhysProof/Foundations/Pregeometry/MyrheimMeyerDimensionConsistency.lean"
        src.write_bytes(src.read_bytes() + b"\n-- mutant\n")
        r = cov.review_freshness(e, root)
        control("source-drift-mutant: append a comment to MyrheimMeyerDimensionConsistency.lean", bool(r["stale"]), r["stale"])

    with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as handle:
        handle.write('<a href="#spectral-gap">mass gap</a>')
        scratch = handle.name
    try:
        f = sem.lint_file(scratch, catalog=catalog)
    finally:
        Path(scratch).unlink()
    control("semantic-mutant: 'mass gap' linked to #spectral-gap", bool(f), f)

    m = copy.deepcopy(by["sprinkling"])
    scope = re.findall(r'<p class="entry-scope">.*?</p>', m["html"], flags=re.S)[-1]
    m["html"] = m["html"].replace(scope, scope + "\n" + scope, 1)
    grown = len(definition_text(m["html"]))
    control("length-mutant: repeat sprinkling's new scope paragraph (popup must exceed the base maximum)",
            grown > base_max, {"chars": grown, "base_max": base_max})

    m = copy.deepcopy(by["quantum-discord"]); m["html"] = m["html"].replace('class="entry-definition"', 'class="entry-scope"', 1)
    r = cov.audit_entries([m], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "definition-count"]
    control("markup-mutant: remove quantum-discord's entry-definition paragraph", bool(hit), hit)

    report["controls"] = controls
    check("mutation-controls-all-rejected", all(c["rejected"] for c in controls),
          [c["name"] for c in controls if not c["rejected"]])

    report["failures"] = failures
    (HERE / "validation.json").write_text(json.dumps(report, indent=1, ensure_ascii=False, default=str) + "\n")
    print(json.dumps({"failures": failures, "checks": {k: v["ok"] for k, v in report["checks"].items()},
                      "controls": [(c["name"], c["rejected"]) for c in controls]}, indent=1, ensure_ascii=False))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
