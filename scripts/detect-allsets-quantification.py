#!/usr/bin/env python3
"""
detect-allsets-quantification.py — the OVER-QUANTIFIED SET-DOMAIN lint.

Sibling of detect-totalised-operator-axiom.py (the pre-attempt axiom gate):
that script reads an axiom's *conclusion shape*; this one reads its
*quantification domain*. Neither class has a body for the four honesty
detectors to inspect.

The empirically-confirmed class (two catches in one family, s733 recon §0
of META/spectral-general-case-program-2026-07-23.md):

    a measure-like structure whose set-indexed field is TOTAL on `Set ℝ`
    (no `MeasurableSet` hypothesis), with multiplicativity / σ-additivity
    laws quantified over ARBITRARY sets — plus every axiom asserting
    existence/uniqueness OVER such a structure.

Why this class is dangerous: σ-additivity over all subsets is a
set-theoretically loaded demand. For `ProjectionValuedMeasure` (the
confirmed instance), any all-sets PVM representing a continuous-spectrum
multiplication operator induces a σ-additive total-mass-1 extension of
Lebesgue measure to ALL subsets of [0,1] — impossible under CH
(Banach–Kuratowski 1929), of real-valued-measurable-cardinal strength in
ZFC (Ulam 1930). The axioms stated over that structure
(`spectralPVM_exists_axiom`, `spectral_theorem_axiom`) are therefore not
provable in ZFC as quantified: "unformalized textbook mathematics" was the
wrong label — the type cannot express the textbook (Borel) statement.
Statement verification caught the first instance by hand after ~570
sessions; this lint automates the catch BEFORE the next axiom of the class
is asserted.

The discriminator, in one line: **a set-indexed field with σ-additivity
laws must take a `MeasurableSet` witness** (`BorelPVM` is the compliant
form — its `proj : ∀ S : Set ℝ, MeasurableSet S → …` does not fire).

Detection
---------
1. STRUCTURES: flag a `structure` iff (a) some field's type uses `Set ℝ`
   as a *total* function domain (`Set ℝ →` or a `(S : Set ℝ)` binder)
   with no `MeasurableSet` token in that field, AND (b) the structure body
   carries a σ-additivity/multiplicativity law token (`iUnion`, `⋃`,
   `Disjoint`, or an `∩`-law) over those raw sets. (b) is the precision
   guard: an innocent `Set ℝ → Prop` predicate field in a non-measure
   structure does not fire.
2. WRAPPERS: a structure with a field whose type names a flagged
   structure is flagged transitively (one hop) — `SpectralMeasure` wraps
   `ProjectionValuedMeasure`.
3. AXIOMS: flag an `axiom` iff its statement (a) names a flagged/wrapper
   structure, OR (b) itself quantifies over raw `Set ℝ` with no
   `MeasurableSet` token AND carries a σ-additivity law token.

KNOWN vs NEW: the legacy all-sets spectral family is a *known, kept*
finding set (superseded additively by the general-case program; deletion
is a level-2 decision). Known findings double as positive controls — an
empty "known" list means the detector broke, not that the repo healed.
Anything outside the known list is NEW and actionable.

Usage:
  python3 scripts/detect-allsets-quantification.py              # report
  python3 scripts/detect-allsets-quantification.py --json       # JSON only
  python3 scripts/detect-allsets-quantification.py --gate       # exit 1 on NEW
  python3 scripts/detect-allsets-quantification.py --self-test  # fixtures

Output:
  .allsets-quantification-report.json

NOT yet wired into Makefile / INTEGRITY_CHECKS — that wiring is a level-2
proposal per AUTONOMY.md (new lifecycle-called script); this file is the
standalone diagnostic. See proposal queue.
"""

import argparse
import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_decl_re import decl_re  # noqa: E402

# Multiline instance so `_decl_body` can find the NEXT declaration from an
# arbitrary offset (the default DECL_RE is compiled without re.MULTILINE,
# so its `^` matches only at string start — s736 self-test catch).
NEXT_DECL_RE = decl_re(multiline=True)

ROOT = Path(__file__).resolve().parent.parent
REPORT = ROOT / ".allsets-quantification-report.json"

# ── The known, kept legacy family (positive controls) ────────────────────
# name → provenance note. These are DISCLOSED findings: the s733 §0
# independence recording lives in the axiom docstrings, and the
# general-case program supersedes them additively (BorelPVM). Their
# presence in every report is the detector's self-check.
KNOWN_LEGACY = {
    "ProjectionValuedMeasure": (
        "the confirmed instance (SpectralMeasure.lean) — all-sets proj with "
        "proj_inter/proj_iUnion_disjoint over arbitrary sets; superseded "
        "additively by BorelPVM (s736 Stage 0)"),
    "ProjectionValuedMeasure4": (
        "PVMIntegration.lean sibling of the same shape (4-interval variant)"),
    "SpectralMeasure": (
        "wrapper: field pvm : ProjectionValuedMeasure (one-hop transitive)"),
    "spectralPVM_exists_axiom": (
        "existence over the all-sets structure — not provable in ZFC as "
        "quantified, false under CH at continuous-spectrum instances "
        "(s733 §0; docstring carries the finding since s736)"),
    "spectral_theorem_axiom": (
        "∃! over the wrapper — same disease inherited (s733 §0; docstring "
        "carries the finding since s736)"),
    "constructSpectralPVM_domain_scalarMeasure_axiom": (
        "quantifies the all-sets family (content re-proved at Borel grade "
        "in program Stage 2)"),
    "proj_inner_diag_of_measurable_agreement": (
        "papers over the same crack; its own docstring names the "
        "MeasurableSet restriction as the fix"),
    "scalarMeasure_agree_Ico_of_represents": (
        "member of the same private axiom drawer over the all-sets type "
        "(program Stage 4 target)"),
    "tendsto_product_tfc_axiom": (
        "same drawer (program non-goal, path (a) territory)"),
    "freeScalarField_spectralMeasureH_axiom": (
        "field type is the all-sets SpectralMeasure — migration is a "
        "design decision (program bank §2)"),
    "freeScalarField_jointSpectralMeasure_axiom": (
        "same file, same all-sets typing as spectralMeasureH sibling"),
    "freeScalarField_spectralCondition_axiom": (
        "same file, quantifies the all-sets spectral data"),
    "weighted_stepFun_L2_convergence": (
        "PVM-integration axiom over the all-sets structure (ST-A7 "
        "program territory; kept by design)"),
    "integralBounded_indicatorBdd_tendsto_axiom": (
        "PVM-integration axiom over the all-sets structure (ditto)"),
    "stones_theorem_bijection_nontrivial_axiom": (
        "quantifies SpectralMeasure-family data (stretch target only)"),
    "nelson_analytic_vector_ess_self_adjoint_axiom": (
        "names the family via essential-self-adjointness plumbing; "
        "orthogonal to the set-quantification defect itself"),
}

# ── Token patterns ───────────────────────────────────────────────────────
# A *total* set-domain use: `Set ℝ →` (function domain) or an explicit
# `(S : Set ℝ)` / `∀ S : Set ℝ` binder. Written against both ASCII and
# unicode arrows as they appear in this repo.
RAW_SET_DOMAIN = re.compile(
    r"Set\s+ℝ\s*(?:→|->)"          # Set ℝ →  (field/function domain)
    r"|[(\[{]\s*\w+[^)\]}]*:\s*Set\s+ℝ\s*[)\]}]"  # (S : Set ℝ) binder
    r"|∀\s*[^,]*:\s*Set\s+ℝ")       # ∀ S : Set ℝ
MEASURABLE_TOKEN = re.compile(r"MeasurableSet")
SIGMA_LAW_TOKEN = re.compile(r"iUnion|⋃|Disjoint")

STRUCT_RE = re.compile(
    r"(?m)^(?:@\[[^\]]*\][ \t]*)*(?:private[ \t]+|protected[ \t]+)?"
    r"structure[ \t]+(?P<name>[\w.']+)")
AXIOM_RE = re.compile(
    r"(?m)^(?:@\[[^\]]*\][ \t]*)*(?:private[ \t]+|protected[ \t]+)?"
    r"axiom[ \t]+(?P<name>[\w.']+)")


def _strip_comments(src: str) -> str:
    """Remove block and line comments so tokens in prose never fire."""
    out = []
    i, n, depth = 0, len(src), 0
    while i < n:
        two = src[i:i + 2]
        if two == "/-":
            depth += 1
            i += 2
            continue
        if two == "-/" and depth > 0:
            depth -= 1
            i += 2
            continue
        if depth > 0:
            i += 1
            continue
        if two == "--":
            j = src.find("\n", i)
            i = n if j == -1 else j
            continue
        out.append(src[i])
        i += 1
    return "".join(out)


def _decl_body(src: str, start: int) -> str:
    """Text of a declaration from `start` to the next top-level decl."""
    m = NEXT_DECL_RE.search(src, start + 1)
    return src[start:m.start()] if m else src[start:]


def scan_file(path: Path):
    src = _strip_comments(path.read_text(encoding="utf-8"))
    structures, axioms = [], []
    for m in STRUCT_RE.finditer(src):
        body = _decl_body(src, m.start())
        structures.append((m.group("name"), body))
    for m in AXIOM_RE.finditer(src):
        body = _decl_body(src, m.start())
        axioms.append((m.group("name"), body))
    return structures, axioms


def classify(structures, axioms):
    """Return (flagged_structures, flagged_axioms) with reasons."""
    flagged_structs = {}
    # Pass 1 — direct: raw set-domain field + σ-law token in the body.
    for name, body in structures:
        if not SIGMA_LAW_TOKEN.search(body):
            continue
        for field_line in body.split("\n"):
            if RAW_SET_DOMAIN.search(field_line) and \
                    not MEASURABLE_TOKEN.search(field_line):
                flagged_structs[name] = (
                    "raw Set ℝ domain in a field, σ-additivity law in "
                    "body, no MeasurableSet witness on the field")
                break
    # Pass 2 — wrappers, to a fixpoint (the chain in the live repo is
    # ProjectionValuedMeasure → SpectralMeasure → WightmanTheory →
    # WickRotation, three hops deep; a single pass would be
    # iteration-order-dependent).
    changed = True
    while changed:
        changed = False
        for name, body in structures:
            if name in flagged_structs:
                continue
            for sick in list(flagged_structs):
                base = sick.split(".")[-1]
                if re.search(r"\b" + re.escape(base) + r"\b", body):
                    flagged_structs[name] = f"wraps flagged structure {base}"
                    changed = True
                    break
    flagged_axioms = {}
    for name, body in axioms:
        hit = None
        for sick in flagged_structs:
            base = sick.split(".")[-1]
            if re.search(r"\b" + re.escape(base) + r"\b", body):
                hit = f"statement names flagged structure {base}"
                break
        if hit is None and RAW_SET_DOMAIN.search(body) and \
                not MEASURABLE_TOKEN.search(body) and \
                SIGMA_LAW_TOKEN.search(body):
            hit = ("statement quantifies raw Set ℝ with a σ-additivity "
                   "token and no MeasurableSet witness")
        if hit:
            flagged_axioms[name] = hit
    return flagged_structs, flagged_axioms


def self_test() -> int:
    sick_struct = """
structure BadPVM (H : Type*) where
  proj : Set ℝ → Nat
  proj_iUnion_disjoint : ∀ (f : ℕ → Set ℝ), Pairwise (Disjoint on f) → True
"""
    healthy_struct = """
structure GoodPVM (H : Type*) where
  proj : ∀ S : Set ℝ, MeasurableSet S → Nat
  proj_iUnion_disjoint : ∀ (f : ℕ → Set ℝ) (hf : ∀ i, MeasurableSet (f i)),
    Pairwise (Disjoint on f) → True
"""
    innocent_struct = """
structure Predicates where
  good : Set ℝ → Prop
  nice : Nat
"""
    sick_axiom = """
axiom bad_exists (n : Nat) : ∃ E : BadPVM Nat, True
"""
    clean_axiom = """
axiom fine_axiom (n : Nat) : n = n
"""
    src = sick_struct + healthy_struct + innocent_struct + sick_axiom \
        + clean_axiom
    structs, axs = [], []
    for m in STRUCT_RE.finditer(src):
        structs.append((m.group("name"), _decl_body(src, m.start())))
    for m in AXIOM_RE.finditer(src):
        axs.append((m.group("name"), _decl_body(src, m.start())))
    fs, fa = classify(structs, axs)
    ok = True
    for want_in, coll, label in [
            ("BadPVM", fs, "sick structure flagged"),
            ("bad_exists", fa, "sick axiom flagged")]:
        if want_in not in coll:
            print(f"SELF-TEST FAIL: {label} — {want_in} missing")
            ok = False
    for want_out, coll, label in [
            ("GoodPVM", fs, "MeasurableSet-guarded structure clean"),
            ("Predicates", fs, "innocent predicate structure clean"),
            ("fine_axiom", fa, "clean axiom clean")]:
        if want_out in coll:
            print(f"SELF-TEST FAIL: {label} — {want_out} wrongly flagged")
            ok = False
    print("SELF-TEST " + ("PASS (5/5 fixture verdicts)" if ok else "FAILED"))
    return 0 if ok else 1


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--gate", action="store_true",
                    help="exit 1 if any NEW finding exists")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()

    if args.self_test:
        return self_test()

    # Collect globally, classify once — the axiom pair lives in different
    # files from the structure it quantifies (s736 live-run catch: per-file
    # classification lost every cross-file reference).
    structs_all, axioms_all, file_of = [], [], {}
    for path in sorted((ROOT / "PhysProof").rglob("*.lean")):
        structs, axs = scan_file(path)
        rel = str(path.relative_to(ROOT))
        for name, body in structs:
            structs_all.append((name, body))
            file_of.setdefault(name, rel)
        for name, body in axs:
            axioms_all.append((name, body))
            file_of.setdefault(name, rel)
    fs, fa = classify(structs_all, axioms_all)
    all_structs = {k: {"file": file_of.get(k, "?"), "reason": v}
                   for k, v in fs.items()}
    all_axioms = {k: {"file": file_of.get(k, "?"), "reason": v}
                  for k, v in fa.items()}

    def split(found: dict):
        known = {k: {**v, "note": KNOWN_LEGACY[k]}
                 for k, v in found.items() if k in KNOWN_LEGACY}
        new = {k: v for k, v in found.items() if k not in KNOWN_LEGACY}
        return known, new

    ks, ns = split(all_structs)
    ka, na = split(all_axioms)
    detector_ok = "ProjectionValuedMeasure" in ks and \
        "spectralPVM_exists_axiom" in ka

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "positive_controls_present": detector_ok,
        "known_structures": ks, "new_structures": ns,
        "known_axioms": ka, "new_axioms": na,
        "summary": {
            "known": len(ks) + len(ka),
            "new": len(ns) + len(na),
        },
    }
    REPORT.write_text(json.dumps(report, indent=2))

    if args.json:
        print(json.dumps(report, indent=2))
    else:
        print("ALL-SETS QUANTIFICATION LINT")
        print(f"  known (disclosed legacy family): {len(ks)} structures, "
              f"{len(ka)} axioms")
        print(f"  NEW findings: {len(ns)} structures, {len(na)} axioms")
        if not detector_ok:
            print("  !! POSITIVE CONTROLS MISSING — detector broke, "
                  "do not trust the empty NEW list")
        for k, v in {**ns, **na}.items():
            print(f"  [NEW] {k} ({v['file']}): {v['reason']}")
        print(f"  Report: {REPORT.name}")

    if not detector_ok:
        return 2
    if args.gate and (ns or na):
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
