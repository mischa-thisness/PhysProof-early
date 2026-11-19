#!/usr/bin/env python3
"""Validate the four relativistic-kinematics glossary fragments against the base catalogue, read-only.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/relativistic-kinematics/validate-fragments.py [--main /path/to/main]

Uses the repository's own checkers (scripts/check-glossary-coverage.py,
scripts/check-glossary-semantic.py and the popup extractor of
scripts/build-glossary.py, loaded without executing that generator's top level).
The existing catalogue and every Lean source are read from Git at BASE. Nothing
outside this directory is written; mutation controls run in a temporary directory
that is deleted afterwards. Writes validation.json beside this script and exits
nonzero on any failure.

Beyond the precedent package (META/glossary-new-concepts-2026-11-15) this adds:
  * links-target-base-ids: every #anchor targets an entry that exists at BASE, so any
    subset of the four fragments can be inserted;
  * sibling-term-collisions: matching vocabulary against the ids and quoted terms of
    the other wave-2 glossary packages (recorded below with their source);
  * body-claims-hold: the definition bodies the scope paragraphs describe (for example
    massShell = Set.univ, HKTheory.spectralCondition = time-translation invariance);
  * absence-claims-hold: repository-wide scans at BASE for the theorems the entries say
    do not exist (sl2c_to_lorentz surjectivity, kernel or covering; a Fock-field
    Klein-Gordon identity), each with a planted mutant that the scan must catch.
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
OUT_REL = "META/glossary-new-concepts-2026-11-16/relativistic-kinematics"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
IDS = ["mass-shell", "spectrum-condition", "poincare-cover", "klein-gordon-equation"]
# Names in <code> that are Mathlib or file/module names, not repository declarations.
EXTERNAL_CODE: set[str] = set()

# Proposed ids and quoted matching phrases of the other wave-2 glossary packages, copied from
# /home/mischa/projects/PhysProof-scratch/loop-2026-11-15/tasks2.json (item.targets) on 2026-11-18.
# None of those packages had written fragments at that time, so only these declared targets are known.
SIBLING_TARGETS = {
    "fourier-transform": ["Fourier transform", "Fourier transforms", "Fourier series", "Riemann–Lebesgue lemma"],
    "l2-function-space": ["L² space", "L²(μ)", "square-integrable functions"],
    "strong-operator-topology": ["strong operator topology", "strong operator convergence"],
    "povm": [], "trace-distance-helstrom": [], "holevo-quantity": [],
    "maximally-entangled-state": ["Bell state", "Bell pair"], "perfect-tensor": [],
    "cluster-state": ["cluster state", "graph state"], "parent-hamiltonian": ["parent Hamiltonian"],
    "topological-group": ["identity component"], "normal-subgroup-simple-group": [], "no-small-subgroups": [],
    "covering-map": ["double cover", "covering space", "simply connected"],
    "clifford-algebra": [], "chiral-spinor": [], "exterior-algebra": [], "special-orthogonal-group": [],
    "root-system": ["root system", "simple roots"], "cartan-matrix": ["Cartan matrix", "Dynkin diagram"],
    "cartan-subalgebra": [], "simple-lie-algebra": ["simple Lie algebra", "semisimple Lie algebra", "Lie ideal"],
    "quaternions": [], "octonions": [], "g2": ["exceptional group G2"],
    "haar-measure": ["Haar measure", "normalized Haar measure", "product Haar measure"],
    "jentzsch-theorem": ["Jentzsch's theorem", "Perron–Frobenius theorem", "positivity-improving"],
    "minlos-theorem": ["Minlos's theorem", "Bochner–Minlos theorem"],
    "white-noise": ["white noise", "Gaussian white noise", "discrete white noise"],
}

# Definition bodies the entries describe; each regex must match the BASE file.
BODY_CLAIMS = [
    ("mass-shell", "PhysProof/Physics/QFT/FreeField/ScalarMassShell.lean",
     r"noncomputable def massShell \(_m : ℝ\) \(_hm : 0 < _m\) : Set \(EuclideanSpace ℝ \(Fin 3\)\) :=\s*\n\s*Set\.univ",
     "massShell is Set.univ in R^3 (the chart domain)"),
    ("mass-shell", "PhysProof/Physics/QFT/FreeField/ScalarMassShell.lean",
     r"def onShellEnergy \(m : ℝ\) \(_hm : 0 < m\)\s*\n\s*\(p : EuclideanSpace ℝ \(Fin 3\)\) : ℝ :=\s*\n\s*Real\.sqrt \(‖p‖ \^ 2 \+ m \^ 2\)",
     "onShellEnergy p = sqrt(||p||^2 + m^2)"),
    ("mass-shell", "PhysProof/Physics/QFT/FreeField/ScalarMassShell.lean",
     r"volume\.withDensity\s*\n\s*\(fun p => \.ofReal \(1 / \(2 \* onShellEnergy m hm p\)\)\)",
     "massShellMeasure has density 1/(2 omega)"),
    ("spectrum-condition", "PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean",
     r"def forwardLightCone : Set \(Fin 4 → ℝ\) :=\s*\n\s*\{ p \| 0 ≤ p 0 ∧ lorentzInner p p ≤ 0 \}",
     "forwardLightCone = {p | 0 <= p 0 and lorentzInner p p <= 0}"),
    ("spectrum-condition", "PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean",
     r"spectralCondition :\s*\n\s*∀ \(S : Set \(Fin 4 → ℝ\)\) \(hS : MeasurableSet S\), S ⊆ forwardLightConeᶜ →\s*\n\s*"
     r"jointSpectralMeasure\.pvm\.proj S hS = OrthogonalProjection\.zero",
     "W3: joint PVM vanishes on measurable sets outside the cone"),
    ("spectrum-condition", "PhysProof/Physics/QFT/Axioms/HaagKastler.lean",
     r"spectralCondition :\s*\n\s*∀ \(t : ℝ\) \(a : net\.globalAlgebra\),\s*\n\s*"
     r"vacuum \(poincareAction \(⟨Pi\.single 0 t, 1⟩ : PoincareCover\) a\) = vacuum a\n",
     "HKTheory.spectralCondition is time-translation invariance of the vacuum only"),
    ("spectrum-condition", "PhysProof/Foundations/Convention.lean",
     r"def minkowskiMetric : Matrix \(Fin 4\) \(Fin 4\) ℝ :=\s*\n\s*Matrix\.diagonal \(fun i =>\s*\n\s*if i = 0 then -1 else 1\)",
     "metric diag(-1,1,1,1)"),
    ("poincare-cover", "PhysProof/Physics/QFT/Axioms/PoincareGroup.lean",
     r"abbrev SL2C : Type := Matrix\.SpecialLinearGroup \(Fin 2\) ℂ", "SL2C is Mathlib's SL(2,C)"),
    ("poincare-cover", "PhysProof/Physics/QFT/Axioms/PoincareGroup.lean",
     r"def PoincareCover : Type :=\s*\n\s*MinkowskiSpace × SL2C", "PoincareCover = R^4 x SL2C"),
    ("poincare-cover", "PhysProof/Physics/QFT/Axioms/PoincareGroup.lean",
     r"mul := fun ⟨a, A⟩ ⟨b, B⟩ =>\s*\n\s*⟨a \+ lorentzAction \(sl2c_to_lorentz A\) b, A \* B⟩",
     "cover law (a,A)(b,B) = (a + Lambda(A) b, AB)"),
    ("poincare-cover", "PhysProof/Physics/QFT/Axioms/PoincareGroup.lean",
     r"private lemma sl2cToLorentzMatrix_neg \(A : SL2C\) :\s*\n\s*sl2cToLorentzMatrix \(-A\) = sl2cToLorentzMatrix A",
     "private lemma: Lambda(-A) = Lambda(A)"),
    ("poincare-cover", "PhysProof/Physics/QFT/Axioms/PoincareGroup.lean",
     r"def sl2cAct \(A : SL2C\) \(X : Matrix \(Fin 2\) \(Fin 2\) ℂ\) : Matrix \(Fin 2\) \(Fin 2\) ℂ :=\s*\n\s*A\.val \* X \* A\.valᴴ",
     "action X -> A X A^dagger"),
    ("klein-gordon-equation", "PhysProof/Physics/QFT/FreeField/PauliJordanWaveEquation.lean",
     r"def kleinGordon \(m : ℝ\) : SchwartzSpace4 →L\[ℝ\] SchwartzSpace4 :=\s*\n\s*\(coordinateDeriv 0\)\.comp \(coordinateDeriv 0\) -\s*\n\s*"
     r"\(∑ i : Fin 3, \(coordinateDeriv i\.succ\)\.comp \(coordinateDeriv i\.succ\)\) \+\s*\n\s*"
     r"\(2 \* Real\.pi \* m\) \^ 2 • ContinuousLinearMap\.id ℝ SchwartzSpace4",
     "kleinGordon = d0^2 - sum di^2 + (2 pi m)^2"),
    ("klein-gordon-equation", "PhysProof/Physics/QFT/FreeField/PauliJordanClassicalSolution.lean",
     r"deriv \(deriv \(fun s => classicalSolution m hm h s x\)\) t -\s*\n\s*Δ \(fun y => classicalSolution m hm h t y\) x \+\s*\n\s*"
     r"\(2 \* Real\.pi \* m\) \^ 2 \* classicalSolution m hm h t x = 0",
     "classical solution satisfies the pointwise equation with mass 2 pi m"),
]


def claim_pattern(fragment: str) -> str:
    """The BODY_CLAIMS regex whose description contains `fragment` (exactly one)."""
    found = [pattern for _, _, pattern, what in BODY_CLAIMS if fragment in what]
    assert len(found) == 1, fragment
    return found[0]


def wightman_strong_continuity_fields(text: str) -> list[str]:
    """Fields of the WightmanTheory structure whose type mentions continuity of the representation."""
    start = text.index("structure WightmanTheory")
    end = text.index("\n-- WightmanTheory structure type-check", start)
    block = text[start:end]
    hits = []
    for m in re.finditer(r"^  (\w+) :(.*?)(?=^  /--|^  \w+ :|\Z)", block, re.M | re.S):
        if re.search(r"Continuous|StronglyCont", m.group(2)):
            hits.append(m.group(1))
    return hits


# Absence claims: a line matching `require` and `near` (same line) at BASE would contradict an entry.
ABSENCE_CLAIMS = [
    ("poincare-cover", r"Surjective|\.ker\b|MonoidHom\.ker|IsCoveringMap|SimplyConnected|IsQuotientCoveringMap",
     r"sl2c_to_lorentz|sl2cToLorentzMatrix|\bSL2C\b",
     "no theorem on surjectivity, kernel, covering or simple connectivity of sl2c_to_lorentz / SL2C"),
    ("klein-gordon-equation", r"kleinGordon", r"segalField",
     "no statement combining the Fock field segalFieldFn with the Klein-Gordon operator"),
]


def scan_absence(text_by_path: dict[str, str], require: str, near: str) -> list[dict]:
    hits = []
    for path, text in text_by_path.items():
        for i, line in enumerate(text.splitlines(), 1):
            if re.search(require, line) and re.search(near, line):
                hits.append({"path": path, "line": i, "text": line.strip()[:160]})
    return hits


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


def base_lean_texts() -> dict[str, str]:
    """Every .lean file under PhysProof/ at BASE, read from one git archive stream."""
    listing = subprocess.run(["git", "-C", str(WORKTREE), "ls-tree", "-r", "--name-only", BASE, "PhysProof"],
                             check=True, capture_output=True, text=True).stdout.split()
    paths = [p for p in listing if p.endswith(".lean")]
    batch = subprocess.run(["git", "-C", str(WORKTREE), "cat-file", "--batch"],
                           input="".join(f"{BASE}:{p}\n" for p in paths).encode(),
                           check=True, capture_output=True).stdout
    texts, pos = {}, 0
    for p in paths:
        header_end = batch.index(b"\n", pos)
        size = int(batch[pos:header_end].split()[2])
        texts[p] = batch[header_end + 1:header_end + 1 + size].decode()
        pos = header_end + 1 + size + 1
    return texts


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

    # 2b. Sibling wave-2 packages: ids and declared phrases must not overlap ours.
    sibling_keys = {cov.normalize_term(t): sid for sid, terms in SIBLING_TARGETS.items() for t in terms}

    def sibling_scan(entries: list[dict]) -> list[dict]:
        return [{"entry": e["id"], "term": t, "sibling": sibling_keys[cov.normalize_term(t)]}
                for e in entries for t in e["match_terms"] + e.get("code_terms", [])
                if cov.normalize_term(t) in sibling_keys]

    sibling_hits = sibling_scan(mine)
    id_hits = sorted(set(IDS) & set(SIBLING_TARGETS))
    check("sibling-term-collisions", not sibling_hits and not id_hits,
          {"term_hits": sibling_hits, "id_hits": id_hits, "sibling_ids": len(SIBLING_TARGETS),
           "sibling_phrases": len(sibling_keys)})

    # 3. Structural audit with the repository checker: errors introduced by adding the fragments.
    #    The sparse worktree lacks other entries' receipts, so compare against the same-root baseline.
    baseline = cov.audit_entries(copy.deepcopy(existing), WORKTREE)
    combined = cov.audit_entries(copy.deepcopy(existing) + copy.deepcopy(mine), WORKTREE)
    introduced = error_keys(combined) - error_keys(baseline)
    check("audit-entries-introduced-errors", not introduced,
          {"introduced": [list(k) for k in introduced], "baseline_errors_environment_only": sum(error_keys(baseline).values()),
           "combined_match_terms": combined["match_terms"], "baseline_match_terms": baseline["match_terms"],
           "combined_code_terms": combined["code_terms"], "baseline_code_terms": baseline["code_terms"]})
    newly_bound = [i for i in IDS if i not in combined["unreviewed_entries"] and i not in combined["unbound_source_reviews"]]
    check("fragments-count-as-evidence-bound", newly_bound == IDS, {"bound": newly_bound})

    # 3b. Each fragment alone also audits clean against the base catalogue (subset insertion).
    single = {}
    for e in mine:
        r = cov.audit_entries(copy.deepcopy(existing) + [copy.deepcopy(e)], WORKTREE)
        single[e["id"]] = [list(k) for k in (error_keys(r) - error_keys(baseline))]
    check("each-fragment-alone-clean", not any(single.values()), single)

    # 3c. Every in-glossary link targets an entry that exists at BASE.
    hrefs = {e["id"]: sorted(set(re.findall(r'href="#([^"]+)"', e["html"]))) for e in mine}
    missing = {i: [h for h in hs if h not in existing_ids] for i, hs in hrefs.items()}
    check("links-target-base-ids", not any(missing.values()), {"links": hrefs, "missing": missing})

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
        missing_names = []
        for e in entries:
            local = list(e["source_references"])
            corpus = "\n".join(git_show(p).decode() for p in local)
            for name in re.findall(r"<code>([^<]+)</code>", e["html"]):
                if name in EXTERNAL_CODE or name.startswith("PhysProof/") or name.endswith(".lean"):
                    continue
                if any(name in p for p in local):
                    continue
                leaf = name.split(".")[-1]
                if not re.search(r"(?<![\w'])" + re.escape(leaf) + r"(?![\w'])", corpus):
                    missing_names.append({"entry": e["id"], "name": name})
        return missing_names

    unresolved = unresolved_names(mine)
    names_checked = sum(len(re.findall(r"<code>([^<]+)</code>", e["html"])) for e in mine)
    check("code-names-resolve", not unresolved, {"unresolved": unresolved, "code_spans_checked": names_checked})

    # 8b. A sentence about a repository module family must be bound to a hashed source of that family.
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

    # 8c. The definition bodies the scope paragraphs describe hold at BASE.
    body = []
    for entry_id, path, pattern, what in BODY_CLAIMS:
        ok = re.search(pattern, git_show(path).decode()) is not None
        bound = any(s["path"] == path for s in by_id[entry_id]["review"]["source_snapshots"])
        body.append({"entry": entry_id, "path": path, "claim": what, "matches": ok, "bound": bound})
    wightman_text = git_show("PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean").decode()
    continuity_fields = wightman_strong_continuity_fields(wightman_text)
    body.append({"entry": "poincare-cover", "path": "PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean",
                 "claim": "only translations_generated mentions continuity among WightmanTheory field types",
                 "matches": continuity_fields == ["translations_generated"], "bound": True,
                 "fields": continuity_fields})
    check("body-claims-hold", all(b["matches"] and b["bound"] for b in body), body)

    # 8d. Absence claims hold across every .lean file under PhysProof/ at BASE.
    texts = base_lean_texts()
    absence = []
    for entry_id, require, near, what in ABSENCE_CLAIMS:
        hits = scan_absence(texts, require, near)
        absence.append({"entry": entry_id, "claim": what, "files_scanned": len(texts), "hits": hits})
    check("absence-claims-hold", all(not a["hits"] for a in absence), absence)

    # 8e. The worked examples on the page, recomputed. Exact rationals for the boost; for the spinor lift the
    #     repository's own Hermitian encoding (toHermitian2 / fromHermitian2 of PoincareGroup.lean) in floats.
    from fractions import Fraction as Q
    import cmath
    import math
    boost = [[Q(5, 3), Q(4, 3)], [Q(4, 3), Q(5, 3)]]
    moved = [boost[0][0] * 3 + boost[0][1] * 0, boost[1][0] * 3 + boost[1][1] * 0]
    shell_ok = moved == [5, 4] and moved[0] ** 2 - moved[1] ** 2 == 9 and boost[0][0] ** 2 - boost[0][1] ** 2 == 1

    def to_h(x):
        return [[complex(x[0] + x[3]), complex(x[1], -x[2])], [complex(x[1], x[2]), complex(x[0] - x[3])]]

    def from_h(X):
        return [X[0][0].real / 2 + X[1][1].real / 2, X[0][1].real / 2 + X[1][0].real / 2, X[1][0].imag,
                X[0][0].real / 2 - X[1][1].real / 2]

    def lorentz_of(A):
        def mul(P, R):
            return [[sum(P[i][k] * R[k][j] for k in range(2)) for j in range(2)] for i in range(2)]
        dag = [[A[j][i].conjugate() for j in range(2)] for i in range(2)]
        cols = [from_h(mul(mul(A, to_h([1.0 if j == nu else 0.0 for j in range(4)])), dag)) for nu in range(4)]
        return [[cols[nu][mu] for nu in range(4)] for mu in range(4)]

    def lift(theta):
        return [[cmath.exp(-1j * theta / 2), 0j], [0j, cmath.exp(1j * theta / 2)]]

    def close(P, R):
        return all(abs(P[i][j] - R[i][j]) < 1e-12 for i in range(len(P)) for j in range(len(P)))

    quarter = [[1, 0, 0, 0], [0, 0, -1, 0], [0, 1, 0, 0], [0, 0, 0, 1]]
    ident = [[1 if i == j else 0 for j in range(4)] for i in range(4)]
    full = lift(2 * math.pi)
    neg = [[-a for a in row] for row in lift(0.7)]
    spinor_ok = (close(lorentz_of(lift(math.pi / 2)), quarter) and close(full, [[-1, 0], [0, -1]])
                 and close(lorentz_of(full), ident) and close(lorentz_of(neg), lorentz_of(lift(0.7))))
    check("examples-recomputed", shell_ok and spinor_ok,
          {"mass_shell_boost_rest_to": [str(v) for v in moved], "mass_shell_ok": shell_ok,
           "rotation_quarter_turn_is_x1_to_x2": close(lorentz_of(lift(math.pi / 2)), quarter),
           "lift_at_2pi_is_minus_identity": close(full, [[-1, 0], [0, -1]]),
           "minus_identity_acts_trivially": close(lorentz_of(full), ident),
           "Lambda(-A)=Lambda(A) at theta=0.7": close(lorentz_of(neg), lorentz_of(lift(0.7)))})

    # 9. Mutation controls: each mutant must be rejected by the same instruments.
    controls = []

    def control(name: str, rejected: bool, observed) -> None:
        controls.append({"name": name, "expected": "rejected", "observed": observed, "rejected": rejected})

    m = copy.deepcopy(by_id["spectrum-condition"]); m["match_terms"].append("spectral gap")
    others = [copy.deepcopy(e) for e in mine if e["id"] != "spectrum-condition"]
    r = cov.audit_entries(copy.deepcopy(existing) + [m] + others, WORKTREE)
    hit = [e for e in r["errors"] if e["code"] == "ambiguous-match-term" and "spectral gap" in e["detail"]]
    control("collision-mutant: add 'spectral gap' to spectrum-condition", bool(hit), hit)

    m = copy.deepcopy(by_id["poincare-cover"]); m["match_terms"] = m["match_terms"] + ["double cover"]
    r = sibling_scan([m])
    control("sibling-mutant: add 'double cover' (declared by the covering-map package) to poincare-cover", bool(r), r)

    m = copy.deepcopy(by_id["spectrum-condition"])
    m["html"] = m["html"].replace(r"p_0\ge0,\ p_0^2", r"p_0\le0,\ p_0^2", 1)
    assert m["html"] != by_id["spectrum-condition"]["html"]
    r = cov.review_freshness(m, WORKTREE)
    control("wording-mutant: spectrum-condition p_0 >= 0 flipped to p_0 <= 0 after review", bool(r["stale"]), r["stale"])

    m = copy.deepcopy(by_id["spectrum-condition"]); m["match_terms"] = m["match_terms"] + ["spectral condition"]
    r = cov.review_freshness(m, WORKTREE)
    control("matching-mutant: add the excluded 'spectral condition' to spectrum-condition after review",
            bool(r["stale"]), r["stale"])

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        e = by_id["poincare-cover"]
        receipt_path = e["review"]["receipt"]["path"]
        for rel in [receipt_path] + [s["path"] for s in e["review"]["source_snapshots"]]:
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(WORKTREE / rel, root / rel)
        clean = cov.review_freshness(e, root)
        tampered = (root / receipt_path).read_text().replace("new-source-reviewed-concept", "source-verified")
        (root / receipt_path).write_text(tampered)
        r = cov.review_freshness(e, root)
        control("receipt-tamper-mutant: poincare-cover receipt disposition edited after hashing (clean copy first)",
                bool(r["errors"]) and clean["bound"] and not clean["errors"] and not clean["stale"],
                {"clean_copy": clean, "tampered": r["errors"]})
        (root / receipt_path).write_bytes((WORKTREE / receipt_path).read_bytes())
        poincare = root / "PhysProof/Physics/QFT/Axioms/PoincareGroup.lean"
        planted = ("\ntheorem sl2c_to_lorentz_surjective : Function.Surjective sl2c_to_lorentz := by\n"
                   "  sorry\n")
        poincare.write_text(poincare.read_text() + planted)
        r = cov.review_freshness(e, root)
        scan = scan_absence({"PoincareGroup.lean (planted)": poincare.read_text()},
                            ABSENCE_CLAIMS[0][1], ABSENCE_CLAIMS[0][2])
        control("surjectivity-mutant: plant a sl2c_to_lorentz surjectivity theorem in PoincareGroup.lean; "
                "poincare-cover review must go stale and the absence scan must catch it",
                bool(r["stale"]) and bool(scan), {"stale": r["stale"], "scan_hits": scan})

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        e = by_id["spectrum-condition"]
        for rel in [e["review"]["receipt"]["path"]] + [s["path"] for s in e["review"]["source_snapshots"]]:
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(WORKTREE / rel, root / rel)
        hk = root / "PhysProof/Physics/QFT/Axioms/HaagKastler.lean"
        upgraded = hk.read_text().replace(
            "vacuum (poincareAction (⟨Pi.single 0 t, 1⟩ : PoincareCover) a) = vacuum a\n",
            "True -- upgraded: GNS joint spectrum in the closed forward cone\n", 1)
        assert upgraded != hk.read_text()
        hk.write_text(upgraded)
        r = cov.review_freshness(e, root)
        body_hit = re.search(claim_pattern("time-translation invariance"), upgraded) is None
        control("hk-upgrade-mutant: replace HKTheory.spectralCondition's body; spectrum-condition review must go "
                "stale and the body claim must fail", bool(r["stale"]) and body_hit,
                {"stale": r["stale"], "body_claim_fails": body_hit})

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        e = by_id["mass-shell"]
        for rel in [e["review"]["receipt"]["path"]] + [s["path"] for s in e["review"]["source_snapshots"]]:
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(WORKTREE / rel, root / rel)
        shell = root / "PhysProof/Physics/QFT/FreeField/ScalarMassShell.lean"
        changed = shell.read_text().replace("  Set.univ  -- parametrised by 3-momentum p⃗ ∈ ℝ³",
                                            "  {p | ‖p‖ ≤ 1}  -- mutant", 1)
        assert changed != shell.read_text()
        shell.write_text(changed)
        r = cov.review_freshness(e, root)
        body_hit = re.search(claim_pattern("the chart domain"), changed) is None
        control("mass-shell-body-mutant: massShell no longer Set.univ; review must go stale and the body claim fail",
                bool(r["stale"]) and body_hit, {"stale": r["stale"], "body_claim_fails": body_hit})

    wrong = [Q(5), Q(3)]
    control("example-mutant: claim the boost sends (3,0,0,0) to (5,3,0,0); recomputation must reject it",
            wrong != moved and wrong[0] ** 2 - wrong[1] ** 2 != 9,
            {"claimed": [str(v) for v in wrong], "recomputed": [str(v) for v in moved],
             "claimed_mass_squared": str(wrong[0] ** 2 - wrong[1] ** 2)})
    whole_angle = [[cmath.exp(-1j * 2 * math.pi), 0j], [0j, cmath.exp(1j * 2 * math.pi)]]
    control("spinor-mutant: lift with the whole angle diag(e^{-i theta}, e^{i theta}); at 2 pi it is +I, not -I, "
            "and at pi/2 it is not the quarter turn",
            not close(whole_angle, [[-1, 0], [0, -1]])
            and not close(lorentz_of([[cmath.exp(-1j * math.pi / 2), 0j], [0j, cmath.exp(1j * math.pi / 2)]]), quarter),
            {"at_2pi": [[round(z.real, 9) for z in row] for row in whole_angle]})

    kg_planted = {"Planted.lean": "theorem segalFieldFn_kleinGordon : segalFieldFn m hm (kleinGordon m f) = 0 := by\n"}
    hits = scan_absence(kg_planted, ABSENCE_CLAIMS[1][1], ABSENCE_CLAIMS[1][2])
    control("fock-kg-mutant: a planted Fock-field Klein-Gordon theorem must be caught by the absence scan",
            bool(hits), hits)

    m = copy.deepcopy(by_id["poincare-cover"])
    m["review"]["source_snapshots"] = [snap for snap in m["review"]["source_snapshots"]
                                       if not snap["path"].endswith("PoincareGroup.lean")]
    r = unbound_mentions([m])
    control("unbound-mention-mutant: drop PoincareGroup.lean from the poincare-cover snapshots", bool(r), r)

    bad = sem.catalog_terms(existing + mine)
    with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as handle:
        handle.write('<a href="#special-relativity">mass shell</a>')
        scratch = handle.name
    try:
        f = sem.lint_file(scratch, catalog=bad)
    finally:
        Path(scratch).unlink()
    control("semantic-mutant: 'mass shell' linked to #special-relativity", bool(f), f)

    m = copy.deepcopy(by_id["klein-gordon-equation"]); m["html"] = m["html"].replace('href="#free-field"', 'href="#mass-shell"', 1)
    r = cov.audit_entries(copy.deepcopy(existing) + [m], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "broken-cross-reference"]
    control("subset-link-mutant: klein-gordon-equation linking #mass-shell, inserted alone", bool(hit), hit)

    m = copy.deepcopy(by_id["poincare-cover"])
    scope = re.search(r'<p class="entry-scope">.*?</p>', m["html"], flags=re.S).group(0)
    m["html"] = m["html"].replace(scope, scope + "\n" + scope, 1)
    grown = len(definition_text(m["html"]))
    control("length-mutant: repeat the first poincare-cover scope paragraph (popup must exceed the base maximum)",
            grown > base_max, {"chars": grown, "base_max": base_max})

    m = copy.deepcopy(by_id["mass-shell"]); m["html"] = m["html"].replace('class="entry-definition"', 'class="entry-scope"', 1)
    r = cov.audit_entries([m], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "definition-count"]
    control("markup-mutant: remove the mass-shell entry-definition paragraph", bool(hit), hit)

    m = copy.deepcopy(by_id["poincare-cover"])
    m["html"] = m["html"].replace("<code>continuous_poincare</code>", "<code>sl2c_to_lorentz_surjective</code>", 1)
    r = unresolved_names([m])
    control("declaration-mutant: cite nonexistent sl2c_to_lorentz_surjective in poincare-cover", bool(r), r)

    report["controls"] = controls
    check("mutation-controls-all-rejected", all(c["rejected"] for c in controls),
          [c["name"] for c in controls if not c["rejected"]])

    # 10. Corpus reach (read-only, main checkout): lexical mentions only, not a definition review.
    if args.main:
        corpus = cov.corpus_report(existing + mine, args.main)
        report["corpus_reach"] = {i: corpus["term_occurrences"].get(i, 0) for i in IDS}
        report["corpus_files"] = corpus["file_count"]

    report["failures"] = failures
    (HERE / "validation.json").write_text(json.dumps(report, indent=1, ensure_ascii=False, default=str) + "\n")
    print(json.dumps({"failures": failures, "checks": {k: v["ok"] for k, v in report["checks"].items()},
                      "controls": [(c["name"][:70], c["rejected"]) for c in controls],
                      "popups": {i: p["chars"] for i, p in popups.items()}, "base_max": base_max,
                      "corpus_reach": report.get("corpus_reach")}, indent=1, ensure_ascii=False))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
