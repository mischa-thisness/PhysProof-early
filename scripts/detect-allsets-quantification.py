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

KNOWN vs TRIAGED vs NEW (session 739): the eleven findings of the s736 first
run are now triaged, each with a recorded per-site disposition in
`TRIAGED_S739`. They are deliberately NOT merged into `KNOWN_LEGACY` — that
would make the report read "nothing new here" about sites whose disposition
is a decision, not a fact about the disclosed root. With NEW at zero, the
`--gate` flip that `prop-2026-07-24-001` asks for is now safe.

NOT yet wired into Makefile / INTEGRITY_CHECKS — that wiring is a level-2
proposal per AUTONOMY.md (new lifecycle-called script); this file is the
standalone diagnostic. See proposal queue (prop-2026-07-24-001).
"""

import argparse
import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_decl_re import DECL_PREFIX, KINDS  # noqa: E402

# Token-safe declaration/command boundary for `_decl_body`:
# 1. Any named declaration header (`theorem|lemma|def|...` + whitespace + identifier),
#    using `(?![\w.'])` so keyword prefixes (`defaultProjection`, `classicality`,
#    `structureCode`, `opaqueField`) and apostrophe identifiers (`def'`, `end'`,
#    `section'`, `example'`) never match as keywords; and
# 2. Top-level commands (`example`, `section`, `end`, `namespace`, `variable`,
#    `attribute`, `open` without `in`, `#check`, `#eval`, `#print`, `#guard`,
#    `assert_no_sorry`, `assert_not_vacuous`, `/-!`) with `(?![\w.'])` and
#    `(?![ \t]*:)` so a trailing `section Probes ... example (E : SpectralMeasure ...)`
#    never bleeds into a preceding `structure` body.
NEXT_DECL_RE = re.compile(
    r"^[ \t]*" + DECL_PREFIX
    + r"(?:"
    + r"(?:" + "|".join(KINDS) + r")(?![\w.'])[ \t]+(?![ \t]*:)[^\s:({\[⟨]+"
    + r"|(?:example|namespace|end|section|attribute|variable|assert_no_sorry|assert_not_vacuous)(?![\w.'])(?![ \t]*:)"
    + r"|open(?![\w.'])\s(?![^\n]*\bin\b)(?![ \t]*:)"
    + r"|#(?:check|eval|print|guard)(?![\w.'])"
    + r"|/-!"
    + r")",
    re.MULTILINE,
)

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
        "wrapper: field pvm : ProjectionValuedMeasure (one-hop transitive). "
        "s739 TRIAGE AMENDMENT: the all-sets inheritance is real but NOT the "
        "binding defect here — this structure's operator parameters (T, hsa) "
        "occur in NO field type, so migrating it to BorelPVM would fix the "
        "set-quantification and leave a decorative parameter untouched. "
        "Kernel-checked exhibit (s739, retired s771): spectralMeasure_param_"
        "decorative / hasMassGap_param_decorative. s771: FIX EXECUTED "
        "(approved prop-2026-07-27-001) — structure moved to "
        "ClampedIntegral.lean with a clamp-grade `represents : "
        "PVMRepresentsC T pvm` field; §11 now carries the repair exhibits "
        "(spectralMeasure_transport_costs_tie, certified_pvm_pins_operator). "
        "The all-sets inheritance via pvm remains (BorelPVM migration is "
        "the remaining half)."),
    "spectralPVM_exists_axiom": (
        "existence over the all-sets structure — not provable in ZFC as "
        "quantified, false under CH at continuous-spectrum instances "
        "(s733 §0; docstring carries the finding since s736). DELETED "
        "2026-10-23 (reviewed extension to prop-2026-08-02-004, commit "
        "5730f3b5e): superseded by RMKSpectral.boundedBorelPVM_tie; tombstone "
        "in PVMBridge.lean preserves the finding. Entry kept dormant so a "
        "re-introduction under the same name is flagged as known-legacy."),
    "spectral_theorem_axiom": (
        "∃! over the wrapper — same disease inherited (s733 §0; docstring "
        "carried the finding since s736). DELETED s797 (prop-2026-08-02-004): "
        "superseded by the proved spectral_theoremB; tombstone in "
        "SpectralTheorem.lean preserves the finding. Entry kept dormant so a "
        "re-introduction under the same name is flagged as known-legacy."),
    "constructSpectralPVM_domain_scalarMeasure_axiom": (
        "quantifies the all-sets family. s771: SUPERSEDED — content re-proved "
        "at Borel grade as BoundedTransformLift.mem_domain_iff_integrable_sq "
        "(program Stage 2 closed; control pair in "
        "SpectralGeneralCaseAudit.lean §12)"),
    "proj_inner_diag_of_measurable_agreement": (
        "papers over the same crack; its own docstring names the "
        "MeasurableSet restriction as the fix"),
    "scalarMeasure_agree_Ico_of_represents": (
        "member of the same private axiom drawer over the all-sets type "
        "(program Stage 4 target)"),
    "tendsto_product_tfc_axiom": (
        "same drawer (program non-goal, path (a) territory)"),
    "freeScalarField_spectralMeasureH_axiom": (
        "s797: RETIRED (2026-08-06 audit P0) — replaced by "
        "freeScalarField_spectralMeasureH_def, a construction via "
        "canonicalSpectralMeasureB at the Borel grade (spectral_theoremB "
        "supplies existence + uniqueness; no axiom remains)"),
    "freeScalarField_jointSpectralMeasure_axiom": (
        "s797: retyped to JointSpectralMeasureB (Borel grade) — the "
        "all-sets form asserted a CH-unsatisfiable object; remaining debt "
        "is exactly the commuting-family joint spectral theorem"),
    "freeScalarField_spectralCondition_axiom": (
        "s797: retyped over measurable sets, matching the Borel-grade "
        "jointSpectralMeasure field"),
    "weighted_stepFun_L2_convergence": (
        "PVM-integration axiom over the all-sets structure (ST-A7 "
        "program territory; kept by design)"),
    "integralBounded_indicatorBdd_tendsto_axiom": (
        "PVM-integration axiom over the all-sets structure (ditto)"),
    "stones_theorem_bijection_nontrivial_axiom": (
        "quantifies SpectralMeasure-family data. RETIRED on "
        "both seats (Linux 2026-09-29, Mac 2026-10-04) — now a theorem of the same name (StonesTheorem.lean), "
        "no axiom remains. The Mac line deleted this entry; it is kept "
        "dormant here, as for spectral_theorem_axiom, so a re-introduction "
        "under the same name is flagged as known-legacy."),
    "nelson_analytic_vector_ess_self_adjoint_axiom": (
        "names the family via essential-self-adjointness plumbing; "
        "orthogonal to the set-quantification defect itself. RETIRED "
        "s918 (Linux seat): now a theorem of the same name "
        "(AnalyticVector.lean, section NelsonRoute), no axiom remains; "
        "kept dormant, as for stones_theorem_bijection_nontrivial_axiom, so "
        "a re-introduction under the same name is flagged as known-legacy."),
}

# ── TRIAGED (session 739) ────────────────────────────────────────────────
# The eleven NEW findings the s736 first run produced, carried untriaged
# across s736-s738, each resolved to a per-site disposition. Kept in a
# SEPARATE dict from KNOWN_LEGACY on purpose: these are not the disclosed
# root family, they are downstream sites whose disposition was decided and
# recorded. Merging them into KNOWN_LEGACY would have made the report read
# "nothing new here" about eleven sites nobody had looked at — the
# alarm-that-cannot-shut-up failure mode (hb-457 / s713 RSI audit).
#
# The triage verdict, in one line: **ten of the eleven are transitive
# inheritance from the disclosed root, and for the two head wrappers the
# all-sets diagnosis is REAL BUT NOT BINDING** — `SpectralMeasure` and
# `JointSpectralMeasure` mention their operator parameters in no field
# type, so migrating them to `BorelPVM` would fix the set-quantification
# and leave the decorative parameter untouched. Kernel-checked exhibits
# (s739, RETIRED s771 when the repair landed — the transports no longer
# typecheck): `spectralMeasure_param_decorative` etc.; §11 now carries the
# repair exhibits `spectralMeasure_transport_costs_tie` /
# `certified_pvm_pins_operator` / `jointSpectralMeasure_transport_costs_tie`.
TRIAGED_S739 = {
    # -- structures (4) --
    "JointSpectralMeasure": (
        "TRANSITIVE + DECORATIVE-PARAM. Wraps ProjectionValuedMeasure4 "
        "(the 4-interval sibling of the disclosed root). Its operator "
        "parameters (P, hsa) occur in no field type — see "
        "jointSpectralMeasure_param_decorative (retired s771). s771: "
        "represents-field half EXECUTED — moved to ClampedIntegral.lean "
        "with `represents : ∀ μ, PVMRepresentsC (P μ) (pvm.marginalPVM μ)` "
        "(marginalPVM: PVMIntegration.lean). Borel-4-dim migration remains "
        "the open half."),
    "WightmanTheory": (
        "TRANSITIVE (2 hops). Fields spectralMeasureH / jointSpectralMeasure "
        "carry the wrappers above. No independent over-quantification in "
        "the structure itself. Disposition: follows SpectralMeasure's fix; "
        "the spectralMeasureH docstring's 'obtained from the spectral "
        "theorem' claim is, since s771, ENFORCED by the type: both fields' "
        "structures now carry represents ties (prop-2026-07-27-001 "
        "executed), so the free-field axioms asserting them assert the "
        "ties too."),
    "WickRotation": (
        "TRANSITIVE (3 hops, via WightmanTheory). No independent defect. "
        "Follows WightmanTheory."),
    "BerryKeatingOperator": (
        "TRANSITIVE (via SpectralMeasure) and DECISION-GATED: "
        "prop-2026-07-23-002 already proposes retargeting its `represents` "
        "field to RepresentsC. Note the contrast that makes the finding "
        "sharp — BerryKeatingOperator DOES carry a represents field, so it "
        "is the one site in this family that ties its PVM to its operator. "
        "Disposition (s771): prop-2026-07-23-002 approved and EXECUTED — the "
        "measurable-grade field is retired by deletion; the tie now lives "
        "inside the spectralMeasure field's own type (clamp grade, no PVM "
        "debt axioms in the witness shape)."),
    # -- axioms (7) --
    "wightman_forward_tube_analyticity_axiom": (
        "TRANSITIVE via WightmanTheory. Statement is about analytic "
        "continuation of Wightman functions; the spectral typing enters "
        "only through the bound theory. No independent defect."),
    "wightman_reconstruction_antiunitary_axiom": (
        "TRANSITIVE via WightmanTheory. Same disposition."),
    "borchers_wightman_hk_net": (
        "TRANSITIVE via WightmanTheory (HaagKastler bridge). Same."),
    "borchers_wightman_hk_gap_transfer": (
        "TRANSITIVE via WightmanTheory. Note: this one transfers a GAP "
        "claim, so it inherited the decorative-parameter weakening as well "
        "as the set-quantification. s771: the decorative-parameter half is "
        "repaired (HasMassGap's E now ties its pvm to the operator); the "
        "set-quantification inheritance remains."),
    "WickTwoPointCompatible.placeholder": (
        "TRANSITIVE via WightmanTheory (frontier placeholder, Tier-4 "
        "honest-opaque pattern). No independent defect."),
    "mathlib_debt_spectralMeasure_vanishes_off_spectrum": (
        "TRANSITIVE via SpectralMeasure. Its own statement is about "
        "vanishing off the spectrum — which is exactly the tie the "
        "decorative parameter fails to impose, so this axiom is currently "
        "carrying by assumption what the type should carry by "
        "construction. Disposition: the represents field landed s771 — the "
        "revisit is now unblocked (the axiom may be restatable over the "
        "tie; queue item, not ceremony scope). s913: RETIRED — now a "
        "theorem of the same name and statement (ItFromBitBridge.lean), "
        "proved THROUGH the tie: eq_unbOperatorB_of_spectralMeasure "
        "(BorelGradeUnbounded §8), the §10 support lemma "
        "BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet, and the "
        "all-sets return ProjectionValuedMeasure."
        "proj_eq_zero_of_subset_of_toBorelPVM. The statement still "
        "quantifies over all sets via SpectralMeasure (the TRANSITIVE "
        "diagnosis stands); entry kept dormant so a re-introduction under "
        "the same name is flagged, as for spectral_theorem_axiom. Mac line "
        "(commit 32aa06acd, 2026-09-27): the same statement was proved "
        "independently at the original signature via BorelSpectralSupport "
        "(the representation tie, local resolvent bounds, scalar measure "
        "support, and all-sets projection monotonicity). On either route "
        "the all-sets measure is a GIVEN hypothesis; this conditional "
        "theorem does not assert its general existence."),
    "constructive_yang_mills_existence_axiom": (
        "TRANSITIVE via WightmanTheory — and the site where the "
        "decorative-parameter defect is most consequential. Its "
        "conclusion `∃ Δ, 0 < Δ ∧ qft.hasMassGap Δ` is, by "
        "hasMassGap_param_decorative, a claim about whichever PVM the "
        "theory happens to carry, NOT about the spectrum of "
        "energyMomentumOp 0. Nothing false is proved (it is an axiom), but "
        "the axiom is weaker than the Clay statement it is named for. "
        "Disposition: level-2, EXECUTED s771 (approved prop-2026-07-27-001) — "
        "SpectralMeasure/JointSpectralMeasure now carry represents ties, so "
        "qft.hasMassGap Δ speaks about energyMomentumOp 0's spectrum "
        "through the field: the axiom's assertion is STRENGTHENED to match "
        "the Clay statement it is named for."),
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

structure BadPVMDefault where
  proj : Set ℝ → ℝ
  defaultProjection : Nat
  proj_iUnion_disjoint : ∀ (f : ℕ → Set ℝ), Pairwise (Disjoint on f) →
    proj (⋃ i, f i) = ∑' i, proj (f i)

structure BadPVMClass where
  proj : Set ℝ → ℝ
  classicality : Nat
  proj_iUnion_disjoint : ∀ (f : ℕ → Set ℝ), Pairwise (Disjoint on f) →
    proj (⋃ i, f i) = ∑' i, proj (f i)

structure BadPVMStruct where
  proj : Set ℝ → ℝ
  structureCode : Nat
  proj_iUnion_disjoint : ∀ (f : ℕ → Set ℝ), Pairwise (Disjoint on f) →
    proj (⋃ i, f i) = ∑' i, proj (f i)

structure BadPVMOpaque where
  proj : Set ℝ → ℝ
  opaqueField : Nat
  proj_iUnion_disjoint : ∀ (f : ℕ → Set ℝ), Pairwise (Disjoint on f) →
    proj (⋃ i, f i) = ∑' i, proj (f i)

structure BadPVMApostrophe where
  proj : Set ℝ → ℝ
  def' : Nat
  class' : Nat
  structure' : Nat
  opaque' : Nat
  end' : Nat
  section' : Nat
  example' : Nat
  proj_iUnion_disjoint : ∀ (f : ℕ → Set ℝ), Pairwise (Disjoint on f) →
    proj (⋃ i, f i) = ∑' i, proj (f i)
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

structure HealthyFollowedByExample where
  n : Nat

section Probes
example (E : BadPVM Nat) : True := trivial
end Probes
"""
    sick_axiom = """
axiom bad_exists (n : Nat) : ∃ E : BadPVM Nat, True
axiom bad_default_exists : ∃ E : BadPVMDefault, True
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
            ("BadPVMDefault", fs, "defaultProjection prefix field flagged"),
            ("BadPVMClass", fs, "classicality prefix field flagged"),
            ("BadPVMStruct", fs, "structureCode prefix field flagged"),
            ("BadPVMOpaque", fs, "opaqueField prefix field flagged"),
            ("BadPVMApostrophe", fs, "apostrophe keyword fields flagged"),
            ("bad_exists", fa, "sick axiom flagged"),
            ("bad_default_exists", fa, "prefix-field sick axiom flagged")]:
        if want_in not in coll:
            print(f"SELF-TEST FAIL: {label} — {want_in} missing")
            ok = False
    for want_out, coll, label in [
            ("GoodPVM", fs, "MeasurableSet-guarded structure clean"),
            ("Predicates", fs, "innocent predicate structure clean"),
            ("HealthyFollowedByExample", fs, "healthy structure before section/example clean"),
            ("fine_axiom", fa, "clean axiom clean")]:
        if want_out in coll:
            print(f"SELF-TEST FAIL: {label} — {want_out} wrongly flagged")
            ok = False
    print("SELF-TEST " + ("PASS (12/12 fixture verdicts)" if ok else "FAILED"))
    return 0 if ok else 1


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--gate", action="store_true",
                    help="exit 1 if any NEW finding exists")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--root", default=None,
                    help="Scan alternate directory instead of PhysProof/ (does not overwrite report)")
    args = ap.parse_args()

    if args.self_test:
        return self_test()

    scan_dir = Path(args.root) if args.root else (ROOT / "PhysProof")

    # Collect globally, classify once — the axiom pair lives in different
    # files from the structure it quantifies (s736 live-run catch: per-file
    # classification lost every cross-file reference).
    structs_all, axioms_all, file_of = [], [], {}
    for path in sorted(scan_dir.rglob("*.lean")):
        structs, axs = scan_file(path)
        try:
            rel = str(path.relative_to(ROOT))
        except ValueError:
            rel = str(path)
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
        triaged = {k: {**v, "note": TRIAGED_S739[k]}
                   for k, v in found.items() if k in TRIAGED_S739}
        new = {k: v for k, v in found.items()
               if k not in KNOWN_LEGACY and k not in TRIAGED_S739}
        return known, triaged, new

    ks, ts, ns = split(all_structs)
    ka, ta, na = split(all_axioms)
    # All 13 legacy axioms in KNOWN_LEGACY have now been retired; the two live
    # positive controls are ProjectionValuedMeasure (direct Pass-1 catch) and
    # SpectralMeasure (Pass-2 transitive wrapper catch).
    detector_ok = "ProjectionValuedMeasure" in ks and \
        "SpectralMeasure" in ks

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "positive_controls_present": detector_ok,
        "known_structures": ks, "new_structures": ns,
        "known_axioms": ka, "new_axioms": na,
        "triaged_structures": ts, "triaged_axioms": ta,
        "summary": {
            "known": len(ks) + len(ka),
            "triaged": len(ts) + len(ta),
            "new": len(ns) + len(na),
        },
    }
    if args.root is None:
        from _atomic_json import write_json
        write_json(REPORT, report, indent=2)

    if args.json:
        print(json.dumps(report, indent=2))
    else:
        print("ALL-SETS QUANTIFICATION LINT")
        print(f"  known (disclosed legacy family): {len(ks)} structures, "
              f"{len(ka)} axioms")
        print(f"  triaged (s739, disposition recorded): {len(ts)} structures, "
              f"{len(ta)} axioms")
        print(f"  NEW findings: {len(ns)} structures, {len(na)} axioms")
        if not detector_ok:
            print("  !! POSITIVE CONTROLS MISSING — detector broke, "
                  "do not trust the empty NEW list")
        for k, v in {**ts, **ta}.items():
            print(f"  [TRIAGED] {k}: {v['note'].split('.')[0]}.")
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
