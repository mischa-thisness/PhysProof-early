#!/usr/bin/env python3
"""Validate the three new glossary fragments against the base catalogue, read-only.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/analysis-fourier-l2/validate-fragments.py \
      [--main /path/to/main/checkout] [--siblings /path/to/PhysProof-worktrees]

Adapted from META/glossary-new-concepts-2026-11-15/validate-fragments.py (same identity
checks, same repository checkers) with BASE = d1e7780fc, plus these additions:
  * semantic-label-conflation: scripts/check-glossary-semantic.py folds link labels with NFKC,
    so 'ℓ² space' and 'L² space' are one label there although the browser matcher and the
    coverage checker (NFC) keep them apart; no new id, title or match term may share an
    NFKC label with an existing entry;
  * code-names-declared: every repository name in <code> is DECLARED (not merely mentioned)
    in one of that entry's hashed sources;
  * claim-anchors: each mathematical claim the page makes about a declaration (2 pi m,
    the inverse-transform sign, the a.e. formulas, the uniform bound) is matched against
    that declaration's statement or body at BASE, so the gloss is checked against the
    statement, not only against a file hash;
  * links-existing-only and sibling-proposals: cross-links target existing ids only, and
    ids/match terms avoid the other wave-2 glossary packages' proposals;
  * definition-paragraph-conceptual (repair round): the entry-definition paragraph names no
    PhysProof object and cites no declaration, so the general concept stays separate from the
    formalization scope (as in every 2026-11-15 precedent fragment); claim anchors may read a
    declaration's docstring ("doc" part), used for the in-tree angular "Fourier transform".
Uses scripts/check-glossary-coverage.py, scripts/check-glossary-semantic.py and the popup
extractor of scripts/build-glossary.py (loaded without running that generator). The base
catalogue is read from Git at BASE. Nothing outside this directory is written; mutation
controls run in memory or in a temporary directory deleted afterwards. Writes
validation.json beside this script and exits nonzero on any failure.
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
OUT_REL = "META/glossary-new-concepts-2026-11-16/analysis-fourier-l2"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
IDS = ["fourier-transform", "l2-function-space", "strong-operator-topology"]
# Names in <code> that are Mathlib declarations or types, not repository declarations.
EXTERNAL_CODE = {"PointwiseConvergenceCLM", "Lp ℂ 2 μ"}

# Wave-2 sibling glossary packages and their proposed ids and terms, copied from the loop's
# task list (PhysProof-scratch/loop-2026-11-15/tasks2.json, read 2026-11-19 UTC).
SIBLING_PROPOSALS = {
    "relativistic-kinematics": {"ids": ["mass-shell", "spectrum-condition", "poincare-cover", "klein-gordon-equation"],
                                "terms": ["Poincaré cover", "SL(2,ℂ)", "double cover"]},
    "quantum-measurement": {"ids": ["povm", "trace-distance-helstrom", "holevo-quantity"], "terms": []},
    "entangled-states": {"ids": ["maximally-entangled-state", "perfect-tensor", "cluster-state", "parent-hamiltonian"],
                         "terms": ["Bell state", "Bell pair", "cluster state", "graph state", "parent Hamiltonian"]},
    "topological-groups": {"ids": ["topological-group", "normal-subgroup-simple-group", "no-small-subgroups",
                                   "covering-map"],
                           "terms": ["identity component", "double cover", "covering space", "simply connected"]},
    "clifford-spin-orthogonal": {"ids": ["clifford-algebra", "chiral-spinor", "exterior-algebra",
                                         "special-orthogonal-group"], "terms": []},
    "roots-cartan-simple": {"ids": ["root-system", "cartan-matrix", "cartan-subalgebra", "simple-lie-algebra"],
                            "terms": ["root system", "simple roots", "Cartan matrix", "Dynkin diagram",
                                      "simple Lie algebra", "semisimple Lie algebra", "Lie ideal"]},
    "division-algebras": {"ids": ["quaternions", "octonions", "g2"], "terms": ["exceptional group G2"]},
    "measure-operator": {"ids": ["haar-measure", "jentzsch-theorem", "minlos-theorem", "white-noise"],
                         "terms": ["Haar measure", "normalized Haar measure", "product Haar measure",
                                   "Jentzsch's theorem", "Perron–Frobenius theorem", "positivity-improving",
                                   "Minlos's theorem", "Bochner–Minlos theorem", "white noise",
                                   "Gaussian white noise", "discrete white noise"]},
}

FF = "PhysProof/Physics/QFT/FreeField/"
UO = "PhysProof/Analysis/UnboundedOperator/"
SHELL = FF + "ScalarMassShell.lean"
PHASE = UO + "PhaseMultiplicationOnL2.lean"
PVM = UO + "MeasurableMapPVMOnL2.lean"
WFR = "PhysProof/Physics/QFT/HKClustering/WightmanFreeRealization.lean"
SEA = "PhysProof/Analysis/CStarAlgebra/StrongExponentialApproximation.lean"
CYL = "PhysProof/Analysis/Measure/Cylindrical.lean"

# (entry, path, declaration, part, present substrings, absent substrings).
# part "statement": from the declaration keyword to the first ':=' at bracket depth 0;
# part "body": from the keyword to the next top-level command;
# part "doc": the docstring immediately before the declaration (only whitespace or attributes between).
ANCHORS = [
    ("fourier-transform", SHELL, "massShellRestrictionFn", "body",
     ["FourierTransform.fourierInv (toComplexSchwartz f) (massShellEmbed m hm p)"], []),
    ("fourier-transform", SHELL, "massShellRestrictionFn_timeTranslation", "statement",
     ["Complex.exp (Complex.I * ((2 * Real.pi * t * onShellEnergy m hm p : ℝ) : ℂ))"], []),
    ("fourier-transform", WFR, "freeWightman_hasMassGap_iff", "statement",
     ["(freeWightman m hm).hasMassGap Δ ↔ 0 < Δ ∧ Δ ≤ 2 * Real.pi * m"], []),
    ("fourier-transform", "PhysProof/Physics/QFT/HKClustering/Commutation.lean", "hasCommutationClustering_iff",
     "statement", ["HasCommutationClustering (theory m hm) Δ ↔ 0 < Δ ∧ Δ ≤ 2 * Real.pi * m"], []),
    ("fourier-transform", UO + "MomentumOperatorSpectrum.lean", "momentumOperator", "body",
     ["conjugate (Lp.fourierTransformₗᵢ ℝ ℂ).symm positionOperator"], []),
    ("fourier-transform", "PhysProof/Analysis/Measure/GaussianTimeLocalization.lean", "kernel", "body",
     ["gaussianPDFReal 0 ⟨2 * ε, by positivity⟩"], []),
    ("fourier-transform", "PhysProof/Analysis/Measure/GaussianTimeLocalization.lean", "kernel_fourier", "statement",
     ["Complex.exp (((-2 * Real.pi * ξ) * s : ℝ) * Complex.I)", "(Real.exp (-4 * Real.pi ^ 2 * ε * ξ ^ 2) : ℂ)"], []),
    ("fourier-transform", "PhysProof/Analysis/Measure/GaussianTimeLocalization.lean", "kernel_fourier_angular",
     "statement", ["Complex.exp ((ξ * s : ℝ) * Complex.I)", "(Real.exp (-ε * ξ ^ 2) : ℂ)"], []),
    ("fourier-transform", "PhysProof/Analysis/ComplexAnalysis/UniformStripFourierExtension.lean", "character", "body",
     ["Complex.exp (2 * Real.pi * I * k * z)"], []),
    ("fourier-transform", "PhysProof/Analysis/ComplexAnalysis/UniformStripFourierExtension.lean", "coefficient",
     "body", ["∫ t : ℝ in 0..1, character (-k) t * F t"], []),
    ("fourier-transform", "PhysProof/Analysis/ComplexAnalysis/UniformStripFourierExtension.lean",
     "coefficient_eq_fourierCoeff", "statement", ["coefficient F k = fourierCoeff g k"], []),
    ("fourier-transform", UO + "WeightedPhaseWeakMixing.lean", "tendsto_inner_phaseL2_atTop", "statement",
     ["(he : e ≠ 0)", "2 * Real.pi * inner ℝ p e", "atTop (𝓝 0)"], []),
    ("fourier-transform", CYL, "charFn_eq_of_extends", "doc", ["equals the Fourier transform"], []),
    ("fourier-transform", CYL, "charFn_eq_of_extends", "statement",
     ["μ.charFn f = ∫ ω : WeakDual ℝ E, Complex.exp (↑(ω f) * Complex.I) ∂ν"], ["Real.pi"]),
    ("l2-function-space", PHASE, "phaseL2_coeFn", "statement",
     ["phaseL2 ω hω t f =ᵐ[μ] fun x => phaseSymbol ω t x * f x"], []),
    ("l2-function-space", PHASE, "phaseSymbol", "body", ["Complex.exp (Complex.I * ((t * ω x : ℝ) : ℂ))"], []),
    ("l2-function-space", PHASE, "isometry_phaseL2", "statement",
     ["(ω : α → ℝ) (hω : Measurable ω)", "Isometry (phaseL2 (μ := μ) ω hω t)"],
     ["IsFiniteMeasure", "SigmaFinite", "Bounded"]),
    ("l2-function-space", PVM, "indicatorOp_coeFn", "statement", ["indicatorOp S hS f =ᵐ[μ] S.indicator f"], []),
    ("l2-function-space", PVM, "singleton_zero", "statement",
     ["(borelPVM4 (μ := volume) diagonalMap diagonalMap_measurable).proj {0}", "= OrthogonalProjection.zero"], []),
    ("l2-function-space", PVM, "packet", "body",
     ["Lp ℂ 2 (volume : Measure ℝ)", "indicatorConstLp (s := Ico (0 : ℝ) 1) 2"], []),
    ("l2-function-space", PVM, "norm_packet", "statement", ["‖packet‖ = 1"], []),
    ("l2-function-space", SHELL, "OneParticleSpace", "body", ["MeasureTheory.Lp ℂ 2 (massShellMeasure _m _hm)"], []),
    ("l2-function-space", SHELL, "massShellMeasure", "body",
     ["MeasureTheory.volume.withDensity", "(1 / (2 * onShellEnergy m hm p))"], []),
    ("strong-operator-topology", SEA, "tendsto_exp_apply_of_uniform_bound", "statement",
     ["(hT : ∀ v, Tendsto (fun a => T a v) l (𝓝 (T₀ v)))", "(hbound : ∀ a, ‖T a‖ ≤ C)",
      "Tendsto (fun a => (exp (T a)) v) l (𝓝 ((exp T₀) v))"], ["‖T a - T₀‖", "Tendsto T l"]),
    ("strong-operator-topology", PVM, "indicatorOp_iUnion_disjoint", "statement",
     ["Tendsto (fun n => ∑ i ∈ Finset.range n, indicatorOp (S i) (hS i) f) atTop"], []),
    ("strong-operator-topology", UO + "StonesTheorem.lean", "StronglyContUnitaryGroup", "body",
     ["strong_continuity : ∀ (x : H), Continuous (fun t => (U t).toClm x)"], []),
    ("strong-operator-topology", PHASE, "continuous_phaseL2_apply", "statement",
     ["Continuous (fun t => phaseL2 ω hω t f)"], []),
]

DECL = r"^[ \t]*(?:@\[[^\]]*\][ \t]*)?(?:(?:private|protected|noncomputable|unsafe|partial)[ \t]+)*" \
       r"(?:theorem|lemma|def|abbrev|structure|instance|class|axiom|inductive|opaque)[ \t]+(?:[\w.']+\.)?{name}(?![\w'])"
TOPLEVEL = re.compile(r"^(?:/--|/-!|theorem |lemma |def |abbrev |structure |instance |class |axiom |opaque |"
                      r"noncomputable |private |protected |@\[|assert_pure_kernel|#check|#print|example|end |"
                      r"namespace |section |variable |open |omit |include |set_option )", re.M)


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


def git_show(path: str, rev: str = BASE) -> bytes:
    return subprocess.run(["git", "-C", str(WORKTREE), "show", f"{rev}:{path}"], check=True,
                          capture_output=True).stdout


def error_keys(result: dict) -> Counter:
    return Counter((e["code"], e.get("term", ""), e["detail"]) for e in result["errors"])


def decl_window(text: str, name: str, part: str) -> str | None:
    m = re.search(DECL.format(name=re.escape(name)), text, re.M)
    if not m:
        return None
    if part == "doc":
        opening = text.rfind("/--", 0, m.start())
        if opening < 0:
            return None
        doc = text[opening:m.start()]
        closing = doc.rfind("-/")
        if closing < 0 or not re.fullmatch(r"\s*(?:@\[[^\]]*\]\s*)*", doc[closing + 2:]):
            return None
        return doc[:closing + 2]
    rest = text[m.start():]
    nxt = TOPLEVEL.search(rest, pos=len(rest.split("\n", 1)[0]) + 1)
    body = rest[: nxt.start()] if nxt else rest
    if part == "body":
        return body
    depth, i = 0, 0
    opens, closes = "([{⟨", ")]}⟩"
    while i < len(body) - 1:
        ch = body[i]
        if ch in opens:
            depth += 1
        elif ch in closes:
            depth -= 1
        elif ch == ":" and body[i + 1] == "=" and depth == 0:
            return body[:i]
        i += 1
    return body


def check_anchor(text: str, name: str, part: str, present: list[str], absent: list[str]) -> dict:
    window = decl_window(text, name, part)
    if window is None:
        return {"ok": False, "reason": "declaration not found"}
    flat = " ".join(window.split())
    missing = [p for p in present if " ".join(p.split()) not in flat]
    forbidden = [a for a in absent if a in flat]
    return {"ok": not missing and not forbidden, "missing": missing, "forbidden": forbidden}


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--main", type=Path, default=None, help="main checkout, read-only, for corpus/drift")
    parser.add_argument("--siblings", type=Path, default=None,
                        help="directory holding the wave-2 worktrees, read-only, for fragment collisions")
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

    # 2b. Wave-2 siblings: proposed ids and named terms, plus any fragments already written.
    mine_terms = {cov.normalize_term(t): e["id"] for e in mine for t in e["match_terms"] + e.get("code_terms", [])}
    sib_hits = []
    for pkg, prop in SIBLING_PROPOSALS.items():
        sib_hits += [{"package": pkg, "id": i} for i in prop["ids"] if i in IDS]
        sib_hits += [{"package": pkg, "term": t} for t in prop["terms"] if cov.normalize_term(t) in mine_terms]
    fragments_seen = []
    if args.siblings:
        for path in sorted(args.siblings.glob("claude-gloss-new-*-2026-11-16/META/glossary-new-concepts-2026-11-16/*/entries/*.json")):
            if HERE in path.parents:
                continue
            fragments_seen.append(str(path.relative_to(args.siblings)))
            other = json.loads(path.read_text())
            if other.get("id") in IDS:
                sib_hits.append({"fragment": str(path), "id": other["id"]})
            for t in other.get("match_terms", []) + other.get("code_terms", []):
                if cov.normalize_term(t) in mine_terms:
                    sib_hits.append({"fragment": str(path), "term": t})
    check("sibling-proposals", not sib_hits, {"hits": sib_hits, "packages": sorted(SIBLING_PROPOSALS),
                                              "sibling_fragments_seen": fragments_seen})

    # 3. Structural audit with the repository checker: errors introduced by adding the fragments.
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

    # 6b. The definition paragraph is the general concept only: no PhysProof object, no declaration in <code>.
    def formalization_in_definition(entries: list[dict]) -> list[dict]:
        out = []
        for e in entries:
            m = re.search(r'<p class="entry-definition">(.*?)</p>', e["html"], flags=re.S)
            body = m.group(1) if m else ""
            hits = [w for w in ("PhysProof", "<code>", "in-tree", "in the tree") if w in body]
            if hits:
                out.append({"entry": e["id"], "found": hits})
        return out

    check("definition-paragraph-conceptual", not formalization_in_definition(mine), formalization_in_definition(mine))

    # 7. Semantic link lint: visible link text naming a catalogued concept must target that concept.
    catalog = sem.catalog_terms(existing + mine)

    def semantic(html: str, cat) -> list:
        with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as handle:
            handle.write(html)
            scratch = handle.name
        try:
            return sem.lint_file(scratch, catalog=cat)
        finally:
            Path(scratch).unlink()

    findings = semantic("\n".join(e["html"] for e in mine), catalog)
    check("semantic-links", not findings, findings)

    # 7a. The semantic linter folds labels with NFKC (ℓ² and L² both become 'l2'), unlike the browser matcher
    #     and the coverage checker (NFC). A new id, title or match term whose NFKC label equals an existing
    #     entry's label would make that linter accept links between the two entries in either direction.
    def conflations(entries: list[dict]) -> list[dict]:
        base_catalog = sem.catalog_terms(existing)
        out = []
        for e in entries:
            for value in [e["id"], e["title"], *e.get("match_terms", [])]:
                label = sem.normalized_label(value)
                if label in base_catalog and e["id"] not in base_catalog[label]:
                    out.append({"entry": e["id"], "value": value, "nfkc_label": label,
                                "existing": sorted(base_catalog[label])})
        return out

    check("semantic-label-conflation", not conflations(mine), conflations(mine))

    # 7b. Cross-links target existing ids only, so any subset of the fragments can be inserted.
    def foreign_links(entries: list[dict]) -> list[dict]:
        bad = []
        for e in entries:
            for target in re.findall(r'href="#([^"]+)"', e["html"]):
                if target not in existing_ids:
                    bad.append({"entry": e["id"], "href": target})
        return bad

    check("links-existing-only", not foreign_links(mine), foreign_links(mine))

    # 8. Every repository name in <code> is declared in one of that entry's BASE sources (stricter than the
    #    2026-11-15 check, which accepted any mention of the leaf name).
    def undeclared_names(entries: list[dict]) -> list[dict]:
        missing = []
        for e in entries:
            texts = [git_show(p).decode() for p in e["source_references"]]
            for name in re.findall(r"<code>([^<]+)</code>", e["html"]):
                if name in EXTERNAL_CODE or name.startswith("PhysProof/") or name.endswith(".lean"):
                    continue
                leaf = name.split(".")[-1]
                if not any(re.search(DECL.format(name=re.escape(leaf)), t, re.M) for t in texts):
                    missing.append({"entry": e["id"], "name": name})
        return missing

    undeclared = undeclared_names(mine)
    names_checked = sum(len(re.findall(r"<code>([^<]+)</code>", e["html"])) for e in mine)
    check("code-names-declared", not undeclared, {"undeclared": undeclared, "code_spans_checked": names_checked})

    # 8b. A sentence about a repository module family must be bound to a hashed source of that family
    #     (same rule as the 2026-11-15 validator: CamelCase words that begin a module stem).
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

    # 8c. Claim anchors: each cited claim is in the declaration's statement or body at BASE, and every anchored
    #     file is one of that entry's bound snapshots.
    anchor_rows = []
    for entry_id, path, name, part, present, absent in ANCHORS:
        row = {"entry": entry_id, "path": path, "decl": name, "part": part}
        row.update(check_anchor(git_show(path).decode(), name, part, present, absent))
        row["bound"] = any(s["path"] == path for s in by_id[entry_id]["review"]["source_snapshots"])
        row["ok"] = row["ok"] and row["bound"]
        anchor_rows.append(row)
    check("claim-anchors", all(r["ok"] for r in anchor_rows),
          {"anchors": len(anchor_rows), "failed": [r for r in anchor_rows if not r["ok"]]})
    report["claim_anchors"] = anchor_rows

    # 9. Mutation controls: each mutant must be rejected by the same instruments.
    controls = []

    def control(name: str, rejected: bool, observed, kind: str = "mutation (negative control)") -> None:
        controls.append({"name": name, "kind": kind, "expected": "rejected", "observed": observed,
                         "rejected": bool(rejected)})

    fourier, l2, sot = (copy.deepcopy(by_id[i]) for i in IDS)

    m = copy.deepcopy(l2); m["match_terms"].append("ℓ² space")
    r = cov.audit_entries(copy.deepcopy(existing) + [m], WORKTREE)
    hit = [e for e in r["errors"] if e["code"] == "ambiguous-match-term" and "ℓ² space" in e["detail"]]
    control("collision-mutant: add 'ℓ² space' to l2-function-space (owned by lp-space)", bool(hit), hit)

    m = copy.deepcopy(sot); m["match_terms"].append("strongly continuous unitary group")
    r = cov.audit_entries(copy.deepcopy(existing) + [m], WORKTREE)
    hit = [e for e in r["errors"] if e["code"] == "ambiguous-match-term" and "strongly continuous" in e["detail"]]
    control("collision-mutant: add 'strongly continuous unitary group' to strong-operator-topology", bool(hit), hit)

    m = copy.deepcopy(l2); m["match_terms"].append("L2")
    r = cov.audit_entries([m], WORKTREE)
    hit = [e for e in r["errors"] if e["code"] == "short-match-term"]
    control("short-term-mutant: add bare 'L2' to l2-function-space", bool(hit), hit)

    m = copy.deepcopy(fourier)
    m["html"] = m["html"].replace(r"e^{-2\pi i\langle x,\xi\rangle}", r"e^{-i\langle x,\xi\rangle}", 1)
    r = cov.review_freshness(m, WORKTREE)
    control("wording-mutant: drop the 2π from the Fourier kernel after review", bool(r["stale"]) and m["html"] != fourier["html"],
            r["stale"])

    m = copy.deepcopy(l2); m["match_terms"] = m["match_terms"] + ["Lp space"]
    r = cov.review_freshness(m, WORKTREE)
    control("matching-mutant: add 'Lp space' to l2-function-space after review", bool(r["stale"]), r["stale"])

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        for e in (fourier, l2):
            for rel in [e["review"]["receipt"]["path"]] + [s["path"] for s in e["review"]["source_snapshots"]]:
                (root / rel).parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(WORKTREE / rel, root / rel)
        receipt_path = l2["review"]["receipt"]["path"]
        clean = cov.review_freshness(l2, root)
        tampered = (root / receipt_path).read_text().replace("new-source-reviewed-concept", "source-verified")
        (root / receipt_path).write_text(tampered)
        r = cov.review_freshness(l2, root)
        control("receipt-tamper-mutant: L² receipt disposition edited after hashing (clean copy first)",
                bool(r["errors"]) and clean["bound"] and not clean["errors"], {"clean_copy": clean, "tampered": r["errors"]})
        (root / receipt_path).write_bytes((WORKTREE / receipt_path).read_bytes())
        shell = root / SHELL
        shell.write_bytes(shell.read_bytes() + b"\n-- mutant\n")
        rf, rl = cov.review_freshness(fourier, root), cov.review_freshness(l2, root)
        control("source-drift-mutant: append a line to ScalarMassShell.lean (shared by two entries)",
                bool(rf["stale"]) and bool(rl["stale"]), {"fourier-transform": rf["stale"], "l2-function-space": rl["stale"]})

    # Claim-level mutants: change a cited statement the way that would falsify the page; the anchors must fail.
    def anchor_on(path: str, name: str, old: str, new: str, part: str | None = None) -> dict:
        """Apply one textual mutation; a no-op mutation counts as NOT rejected (changed=False)."""
        row = next(a for a in ANCHORS if a[1] == path and a[2] == name and part in (None, a[3]))
        original = git_show(path).decode()
        mutated = original.replace(old, new, 1)
        result = check_anchor(mutated, name, row[3], row[4], row[5])
        result["changed"] = mutated != original
        result["rejected"] = result["changed"] and not result["ok"]
        return result

    r = anchor_on(WFR, "freeWightman_hasMassGap_iff", "(freeWightman m hm).hasMassGap Δ ↔ 0 < Δ ∧ Δ ≤ 2 * Real.pi * m",
                  "(freeWightman m hm).hasMassGap Δ ↔ 0 < Δ ∧ Δ ≤ m")
    control("convention-mutant: freeWightman_hasMassGap_iff with gap m instead of 2πm", r["rejected"], r)
    r = anchor_on(SHELL, "massShellRestrictionFn", "fun p => FourierTransform.fourierInv (toComplexSchwartz f)",
                  "fun p => FourierTransform.fourier (toComplexSchwartz f)")
    control("sign-mutant: massShellRestrictionFn using the forward transform", r["rejected"], r)
    r = anchor_on(SEA, "tendsto_exp_apply_of_uniform_bound",
                  "{C : ℝ} (hC : 0 ≤ C) (hbound : ∀ a, ‖T a‖ ≤ C) (v : H) :\n    Tendsto (fun a => (exp",
                  "(v : H) :\n    Tendsto (fun a => (exp")
    control("hypothesis-drop-mutant: remove the uniform bound from tendsto_exp_apply_of_uniform_bound", r["rejected"], r)
    r = anchor_on(PHASE, "isometry_phaseL2", "theorem isometry_phaseL2 (ω : α → ℝ)",
                  "theorem isometry_phaseL2 [IsFiniteMeasure μ] (ω : α → ℝ)")
    control("finite-measure-mutant: add [IsFiniteMeasure μ] to isometry_phaseL2", r["rejected"], r)

    # Historical control on real prior data: before the s919 sign repair (e844da3bc) the restriction used the
    # forward transform; the inverse-transform anchor must reject the parent revision and accept e844da3bc.
    path = "PhysProof/Physics/QFT/FreeField/ScalarField.lean"
    row = next(a for a in ANCHORS if a[2] == "massShellRestrictionFn")
    before = check_anchor(git_show(path, "e844da3bc^").decode(), "massShellRestrictionFn", "body", row[4], row[5])
    after = check_anchor(git_show(path, "e844da3bc").decode(), "massShellRestrictionFn", "body", row[4], row[5])
    control("historical control: inverse-transform anchor on ScalarField.lean before/after s919 (e844da3bc)",
            not before["ok"] and after["ok"], {"parent": before, "e844da3bc": after},
            kind="instrument validation on real prior data")

    m = copy.deepcopy(l2)
    m["html"] = m["html"].replace("(<code>OneParticleSpace</code>)", "(<code>OneParticleSpace</code>; see TransferMatrixL2)", 1)
    r = unbound_mentions([m])
    control("unbound-mention-mutant: mention TransferMatrixL2 in the L² prose without binding it", bool(r), r)

    f = semantic('<a href="#l2-function-space">Hilbert space</a>', catalog)
    control("semantic-mutant: 'Hilbert space' linked to #l2-function-space", bool(f), f)

    m = copy.deepcopy(l2); m["match_terms"] = m["match_terms"] + ["L² space"]
    r = conflations([m])
    control("conflation-mutant: restore 'L² space' as an L² match term (NFKC label of lp-space's 'ℓ² space')",
            bool(r), r)
    # Instrument observation, not a control: with that mutant in the catalogue the repository's semantic linter
    # accepts a wrong-target 'ℓ² space' link, which is why the conflation check exists.
    blind = semantic('<a href="#l2-function-space">ℓ² space</a>', sem.catalog_terms(existing + [m, fourier, sot]))
    report["instrument_observation_semantic_nfkc"] = {
        "probe": "<a href=\"#l2-function-space\">ℓ² space</a> with 'L² space' as an l2-function-space match term",
        "semantic_linter_findings": blind,
        "nfkc_labels": {"ℓ² space": sem.normalized_label("ℓ² space"), "L² space": sem.normalized_label("L² space")},
        "nfc_terms": {"ℓ² space": cov.normalize_term("ℓ² space"), "L² space": cov.normalize_term("L² space")}}

    m = copy.deepcopy(fourier); m["html"] = m["html"].replace('href="#mass-gap"', 'href="#l2-function-space"', 1)
    r = foreign_links([m])
    control("subset-mutant: Fourier entry links to the sibling fragment #l2-function-space", bool(r), r)

    m = copy.deepcopy(sot)
    scope = re.search(r'<p class="entry-scope">.*?</p>', m["html"], flags=re.S).group(0)
    m["html"] = m["html"].replace(scope, scope + "\n" + scope, 1)
    grown = len(definition_text(m["html"]))
    control("length-mutant: repeat one SOT scope paragraph (popup must exceed the base maximum)",
            grown > base_max, {"chars": grown, "base_max": base_max})

    m = copy.deepcopy(l2); m["html"] = m["html"].replace('class="entry-definition"', 'class="entry-scope"', 1)
    r = cov.audit_entries([m], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "definition-count"]
    control("markup-mutant: remove the L² entry-definition paragraph", bool(hit), hit)

    m = copy.deepcopy(fourier); m["html"] = m["html"].replace("<code>kernel_fourier</code>", "<code>kernel_fourier_cycles</code>", 1)
    r = undeclared_names([m])
    control("declaration-mutant: cite nonexistent kernel_fourier_cycles", bool(r), r)

    m = copy.deepcopy(sot); m["html"] = m["html"].replace("<code>StronglyContUnitaryGroup</code>", "<code>strong_continuity</code>", 1)
    r = undeclared_names([m])
    control("field-not-declaration-mutant: cite the field strong_continuity as if it were a declaration", bool(r), r)

    # Repair-round controls (2026-11-19). The first restores the overclaim the verifiers found; the next two
    # mutate the in-tree angular counterexample the page now cites, so its anchors must fail.
    m = copy.deepcopy(fourier)
    m["html"] = m["html"].replace("In the ordinary-frequency convention $", "Mathlib’s version, which PhysProof uses, is $", 1)
    r = formalization_in_definition([m])
    control("overclaim-mutant: restore 'Mathlib’s version, which PhysProof uses' in the Fourier definition",
            bool(r) and m["html"] != fourier["html"], r)
    r = anchor_on(CYL, "charFn_eq_of_extends", "equals the Fourier transform `∫ ω", "equals the integral `∫ ω", "doc")
    control("doc-anchor-mutant: charFn_eq_of_extends docstring no longer says 'Fourier transform'", r["rejected"], r)
    r = anchor_on(CYL, "charFn_eq_of_extends", "Complex.exp (↑(ω f) * Complex.I) ∂ν :=",
                  "Complex.exp (2 * Real.pi * ↑(ω f) * Complex.I) ∂ν :=", "statement")
    control("angular-mutant: charFn_eq_of_extends with a 2π (cycle) kernel instead of the angular one",
            r["rejected"], r)

    report["controls"] = controls
    check("mutation-controls-all-rejected", all(c["rejected"] for c in controls),
          [c["name"] for c in controls if not c["rejected"]])

    # 10. Reach (advisory, read-only). Corpus: lexical mentions of match terms; modules: PhysProof/ files at BASE
    #     whose source carries the concept's Lean markers (not a claim that each needs the entry).
    if args.main:
        corpus = cov.corpus_report(existing + mine, args.main)
        report["corpus_reach"] = {i: corpus["term_occurrences"].get(i, 0) for i in IDS}
        report["corpus_files"] = corpus["file_count"]
    markers = {
        "fourier-transform": r"𝓕|fourierIntegral|fourierInv|fourierCoeff|fourierChar|fourierTransformₗᵢ|Fourier transform|Fourier series|Riemann-Lebesgue|Riemann–Lebesgue",
        "l2-function-space": r"Lp ℂ 2|Lp ℝ 2|→₂\[|L²\(|L2Space",
        "strong-operator-topology": r"strong operator|StronglyContUnitaryGroup|strongly continuous|strong convergence|converges strongly",
    }
    reach = {}
    for i, pattern in markers.items():
        out = subprocess.run(["git", "-C", str(WORKTREE), "grep", "-l", "-E", "-e", pattern, BASE, "--",
                              "PhysProof/*.lean"], capture_output=True, text=True).stdout.split()
        reach[i] = len(out)
    report["module_reach_at_base"] = {"markers": markers, "modules": reach}

    report["failures"] = failures
    (HERE / "validation.json").write_text(json.dumps(report, indent=1, ensure_ascii=False, default=str) + "\n")
    print(json.dumps({"failures": failures, "checks": {k: v["ok"] for k, v in report["checks"].items()},
                      "controls_rejected": f"{sum(c['rejected'] for c in controls)}/{len(controls)}",
                      "corpus_reach": report.get("corpus_reach"), "module_reach": reach}, ensure_ascii=False))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
