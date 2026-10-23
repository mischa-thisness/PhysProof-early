/-
Copyright (c) 2026 Mischa. Apache 2.0.

Authors: Mischa / PhysProof contributors.
-/

/- @dashboard
id: signed_riesz
label: Signed Riesz-Markov-Kakutani (SignedRiesz)
phase: 1
difficulty: hard
blocks:
blockedBy:
desc: In-house signed Riesz–Markov–Kakutani representation theorem: every bounded linear functional on C(K, ℝ), K compact Hausdorff Borel, is the integral against a signed Borel measure — unique under a pseudo-metrizability hypothesis. Built by Hahn–Jordan decomposition of the functional (φ = φ⁺ − φ⁻ via a supremum construction) on top of Mathlib's positive RealRMK.rieszMeasure.
relevance: Charter Layer 3 build target — planned (s402 charter audit) as the first of two named prerequisites for retiring the Cybenko universal-approximation axiom multivariate_continuous_to_shallow_relu_uat_axiom. Session 919 proved that axiom by a different route (Stone–Weierstrass on ridge cosines, NeuralApproximation.lean) that does not use this file, which stands as a correct result on its own terms. Key theorems: signed_riesz_representation (existence and uniqueness), signed_riesz_representation_exists, and the Cybenko-facing corollary signed_riesz_nonzero_measure (a nonzero functional yields a nonzero signed measure). No Lean file outside this one uses the corollary; CybenkoLemma1.lean (the ReLU discriminatory property, the other prerequisite, proved s919) does not import this module.
ref: PhysProof/Axioms/MathLibDebt.lean, PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean, docs/YANG-MILLS-CONSTRUCTION.md
integrity: 100
findings: 0
contagion: 0
links:
  - Rudin, Functional Analysis | https://doi.org/10.1007/978-3-642-61497-2 | book
  - Cybenko 1989: Approximation by superpositions of a sigmoidal function | https://doi.org/10.1007/BF02551274 | paper
  - Mathlib: MeasureTheory.Measure.MeasureSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Measure/MeasureSpace.html | mathlib
---
# Signed Riesz–Markov–Kakutani representation

Extends Mathlib's positive Riesz–Markov–Kakutani theorem to signed measures: a bounded
linear functional on C(K, ℝ) splits as φ⁺ − φ⁻ (Folland §7.3 supremum construction, proved
here from scratch), each part gets a Riesz measure, and their difference represents φ —
with uniqueness via Jordan decomposition and regularity. Sorry-free and axiom-free
(the header's "scaffolding only" status note is stale; the proofs landed by session 419).
It was planned as the measure-theoretic half of the in-house retirement path for the Cybenko
universal-approximation axiom; session 919 retired that axiom by a route that does not use
it (Stone–Weierstrass on ridge cosines, in NeuralApproximation.lean).
-/
/- PLAIN
Think of a critic who assigns every continuous curve a single score, fairly in the sense that scaling a curve scales its score and combining curves adds them. This file proves the critic's entire taste is one map of likes and dislikes drawn over the space: positive weight where height is rewarded, negative weight where it is penalized, and every score is just the curve **weighed** against that map - with only one such map doing the job on tame spaces.
confidence: 78
breaks: the critic metaphor hides sigma-additivity and Borel regularity of the weighting, and the uniqueness claim quietly needs the pseudo-metrizability hypothesis
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="46" width="30" height="20" fill="var(--green)" opacity="0.18" stroke="none"/>
  <rect x="38" y="46" width="30" height="20" fill="var(--red)" opacity="0.18" stroke="none"/>
  <path d="M8 56 C 20 40, 34 40, 44 54 S 62 68, 68 58" stroke="var(--text2)"/>
  <line x1="8" y1="66" x2="68" y2="66" stroke="var(--text3)"/>
  <text x="12" y="76" font-size="7" fill="var(--green)" stroke="none">+ weight</text><text x="46" y="76" font-size="7" fill="var(--red)" stroke="none">- weight</text>
  <path d="M30 22 L38 14 L46 22" stroke="var(--amber)"/>
  <line x1="38" y1="14" x2="38" y2="34" stroke="var(--amber)"/>
  <text x="50" y="18" font-size="7" fill="var(--text3)" stroke="none">one map</text></svg>
-/


import Mathlib.MeasureTheory.Integral.RieszMarkovKakutani.Real
import Mathlib.MeasureTheory.Integral.BoundedContinuousFunction
import Mathlib.MeasureTheory.Measure.Sub
import Mathlib.MeasureTheory.Measure.Regular
import Mathlib.MeasureTheory.VectorMeasure.Basic
import Mathlib.MeasureTheory.VectorMeasure.Decomposition.Hahn
import Mathlib.MeasureTheory.VectorMeasure.Decomposition.Jordan
import Mathlib.MeasureTheory.VectorMeasure.Decomposition.JordanSub
import Mathlib.Topology.ContinuousMap.Compact
import Mathlib.Topology.ContinuousMap.Ordered
import Mathlib.Topology.ContinuousMap.CompactlySupported
import Mathlib.Topology.Metrizable.Basic
import Mathlib.Algebra.Order.Module.PositiveLinearMap
import Mathlib.Util.AssertNoSorry

/-!
# Signed Riesz–Markov–Kakutani representation theorem (in-house build)

**Charter Layer 3 (Measure theory on infinite-dim) build target.**

This file is the in-house build named in
`PhysProof/Axioms/MathLibDebt.lean` (s402 iter-2 charter audit) as
the retirement path for `multivariate_continuous_to_shallow_relu_uat_axiom`
(Cybenko 1989 universal approximation theorem). Session 919 retired that
axiom by proof along a different route (Stone–Weierstrass on ridge cosines,
namespace `ShallowRelu` in `NeuralApproximation.lean`) that does not use
this file; the representation theorem stands as a result on its own terms.

## What we prove

The signed Riesz–Markov–Kakutani representation theorem: every bounded
linear functional on `C(K, ℝ)` for compact Hausdorff `K` corresponds
to a unique signed Borel measure on `K`. Mathlib v4.30 has the
positive-functional version (`RealRMK.rieszMeasure` in
`Mathlib.MeasureTheory.Integral.RieszMarkovKakutani.Real`); this file
extends that to the general (signed) case via Hahn–Jordan decomposition.

## Strategy

1. **Hahn-Jordan decomposition of the functional.** A bounded linear
   functional `φ : C(K, ℝ) →L[ℝ] ℝ` has a positive part `φ⁺` and a
   negative part `φ⁻` (both positive linear functionals) such that
   `φ = φ⁺ - φ⁻` and `‖φ‖ = ‖φ⁺‖ + ‖φ⁻‖`. The construction at the
   functional level mirrors the Hahn-Jordan decomposition of a
   signed measure.

2. **Apply positive Riesz to each part.** `φ⁺` and `φ⁻` are positive
   bounded linear functionals on `C(K, ℝ)`; Mathlib's
   `RealRMK.rieszMeasure` gives a finite positive Borel measure for
   each (compact `K` ⇒ every bounded continuous function is
   compactly supported on `K`).

3. **Combine into a signed measure.** Define `μ_φ := μ⁺ - μ⁻` as a
   signed Borel measure. The integral pairing
   `∫ f dμ_φ = φ f` follows from the linearity of integration and the
   Mathlib `integral_rieszMeasure` identity for each component.

## References

* Folland, *Real Analysis*, Wiley 2nd ed., 1999. §7.3 (Riesz
  representation for `C₀(X)*` via signed measures).
* Rudin, *Functional Analysis*, McGraw-Hill 2nd ed., 1991. §6
  (signed measures and the Riesz–Markov–Kakutani theorem).
* Mathlib: `Mathlib.MeasureTheory.Integral.RieszMarkovKakutani.Real`
  (positive case); `Mathlib.MeasureTheory.VectorMeasure.Decomposition.Hahn`
  (Hahn decomposition).

## Status

**Proved.** Originally scaffolding (s402 iter-6, statements only); the
decomposition pieces and the theorem itself have since been proved in-file
and the module is sorry-free (the stale "does not yet prove them" status
line was corrected in s764 — a docstring is a proposition).
-/

namespace PhysProof.SignedRiesz

open MeasureTheory

variable {K : Type*} [TopologicalSpace K] [CompactSpace K] [T2Space K]
  [MeasurableSpace K] [BorelSpace K]

/-- The continuous-functions space `C(K, ℝ)` has a natural normed
    structure (the sup norm) under which it is a Banach space when `K`
    is compact T2. We use Mathlib's `BoundedContinuousFunction` /
    `ContinuousMap` instances directly. -/
example : ContinuousMap K ℝ = C(K, ℝ) := rfl

/-! ### Positive part of a bounded linear functional (Folland §7.3 step 1)

For a bounded linear functional `φ : C(K, ℝ) →L[ℝ] ℝ` and a non-negative
`f ∈ C(K, ℝ)`, the positive-part value is

    φ⁺(f) := sup { φ g : g ∈ C(K, ℝ), 0 ≤ g ≤ f }.

Two structural lemmas pin down this construction at the set level: the
candidate set is non-empty (g = 0 always works) and bounded above (by
`‖φ‖ * ‖f‖`). With both, the supremum exists in ℝ and the rest of the
Hahn-Jordan-of-functional construction follows by routine extension.
-/

/-- The candidate set of `φ`-values for the positive-part construction:
    `{ φ g : 0 ≤ g ≤ f }`. -/
def bddPosPartSet (φ : C(K, ℝ) →L[ℝ] ℝ) (f : C(K, ℝ)) : Set ℝ :=
  { y | ∃ g : C(K, ℝ), (∀ x, 0 ≤ g x) ∧ (∀ x, g x ≤ f x) ∧ φ g = y }

/-- The positive-part candidate set always contains `0`: take `g = 0`,
    which satisfies `0 ≤ 0 ≤ f` whenever `f` is non-negative, and
    `φ 0 = 0` by linearity. -/
lemma bddPosPartSet_zero_mem (φ : C(K, ℝ) →L[ℝ] ℝ) (f : C(K, ℝ))
    (hf : ∀ x, 0 ≤ f x) :
    (0 : ℝ) ∈ bddPosPartSet φ f := by
  refine ⟨0, ?_, ?_, ?_⟩
  · intro x; simp
  · intro x; simpa using hf x
  · exact map_zero φ

/-- The positive-part candidate set is non-empty whenever the target
    `f` is point-wise non-negative. Witnessed by `g = 0`. -/
lemma bddPosPartSet_nonempty (φ : C(K, ℝ) →L[ℝ] ℝ) (f : C(K, ℝ))
    (hf : ∀ x, 0 ≤ f x) :
    (bddPosPartSet φ f).Nonempty :=
  ⟨0, bddPosPartSet_zero_mem φ f hf⟩

/-- Every member of the positive-part candidate set is bounded above by
    `‖φ‖ * ‖f‖`. The argument: for any admissible `g` (`0 ≤ g ≤ f`) we
    have `|g x| = g x ≤ f x ≤ ‖f‖`, hence `‖g‖ ≤ ‖f‖`; the bound on
    `φ g` follows from operator-norm continuity. -/
lemma bddPosPartSet_bddAbove (φ : C(K, ℝ) →L[ℝ] ℝ) (f : C(K, ℝ))
    (hf : ∀ x, 0 ≤ f x) :
    BddAbove (bddPosPartSet φ f) := by
  refine ⟨‖φ‖ * ‖f‖, ?_⟩
  rintro y ⟨g, hg_nn, hg_le, rfl⟩
  -- Pointwise |g x| ≤ |f x|, since 0 ≤ g x ≤ f x and f x ≥ 0.
  have h_norm_le : ‖g‖ ≤ ‖f‖ := by
    refine (ContinuousMap.norm_le _ (norm_nonneg _)).mpr ?_
    intro x
    have h_abs_g : |g x| = g x := abs_of_nonneg (hg_nn x)
    have h_abs_f : |f x| = f x := abs_of_nonneg (hf x)
    have h_le_f_norm : f x ≤ ‖f‖ := by
      have := f.norm_coe_le_norm x
      rw [Real.norm_eq_abs, h_abs_f] at this
      exact this
    have h_abs_g_le : |g x| ≤ ‖f‖ := by
      rw [h_abs_g]; exact (hg_le x).trans h_le_f_norm
    simpa [Real.norm_eq_abs] using h_abs_g_le
  -- φ g ≤ |φ g| ≤ ‖φ‖ * ‖g‖ ≤ ‖φ‖ * ‖f‖
  calc φ g ≤ |φ g|        := le_abs_self _
    _ ≤ ‖φ‖ * ‖g‖         := by simpa [Real.norm_eq_abs] using φ.le_opNorm g
    _ ≤ ‖φ‖ * ‖f‖         := mul_le_mul_of_nonneg_left h_norm_le (norm_nonneg _)

/-- **The positive part of `φ` at a non-negative `f`:**
    `φ⁺(f) := sup { φ g : 0 ≤ g ≤ f }`.
    A real-valued definition that uses `sSup`; the existence of the
    supremum is supplied by `bddPosPartSet_nonempty` +
    `bddPosPartSet_bddAbove` when needed. -/
noncomputable def bddPosPart (φ : C(K, ℝ) →L[ℝ] ℝ) (f : C(K, ℝ)) : ℝ :=
  sSup (bddPosPartSet φ f)

/-- The positive part is non-negative on non-negative inputs: `0 ≤ φ⁺(f)`.
    Immediate from `0 ∈ bddPosPartSet φ f` (witness `g = 0`) and the set's
    `BddAbove` property. -/
lemma bddPosPart_nonneg (φ : C(K, ℝ) →L[ℝ] ℝ) (f : C(K, ℝ))
    (hf : ∀ x, 0 ≤ f x) :
    0 ≤ bddPosPart φ f :=
  le_csSup (bddPosPartSet_bddAbove φ f hf) (bddPosPartSet_zero_mem φ f hf)

/-- The positive part is bounded above by `‖φ‖ * ‖f‖`.
    Follows from `bddPosPartSet_bddAbove`: the operator-norm bound
    transfers from set elements to the supremum. -/
lemma bddPosPart_le_opNorm_mul_norm (φ : C(K, ℝ) →L[ℝ] ℝ) (f : C(K, ℝ))
    (hf : ∀ x, 0 ≤ f x) :
    bddPosPart φ f ≤ ‖φ‖ * ‖f‖ := by
  refine csSup_le (bddPosPartSet_nonempty φ f hf) ?_
  rintro y ⟨g, hg_nn, hg_le, rfl⟩
  -- This is exactly the bound proved inside bddPosPartSet_bddAbove.
  have h_norm_le : ‖g‖ ≤ ‖f‖ := by
    refine (ContinuousMap.norm_le _ (norm_nonneg _)).mpr ?_
    intro x
    have h_abs_g : |g x| = g x := abs_of_nonneg (hg_nn x)
    have h_abs_f : |f x| = f x := abs_of_nonneg (hf x)
    have h_le_f_norm : f x ≤ ‖f‖ := by
      have := f.norm_coe_le_norm x
      rw [Real.norm_eq_abs, h_abs_f] at this
      exact this
    have h_abs_g_le : |g x| ≤ ‖f‖ := by
      rw [h_abs_g]; exact (hg_le x).trans h_le_f_norm
    simpa [Real.norm_eq_abs] using h_abs_g_le
  calc φ g ≤ |φ g|        := le_abs_self _
    _ ≤ ‖φ‖ * ‖g‖         := by simpa [Real.norm_eq_abs] using φ.le_opNorm g
    _ ≤ ‖φ‖ * ‖f‖         := mul_le_mul_of_nonneg_left h_norm_le (norm_nonneg _)

/-- **Monotonicity of the positive part:** if `0 ≤ f ≤ g` pointwise,
    then `φ⁺(f) ≤ φ⁺(g)`. The proof: every admissible `h` for `f`
    (`0 ≤ h ≤ f`) is also admissible for `g` (`0 ≤ h ≤ g`), so the
    candidate set for `f` is a subset of the candidate set for `g`,
    and `csSup_le_csSup` closes. -/
lemma bddPosPart_mono (φ : C(K, ℝ) →L[ℝ] ℝ) {f g : C(K, ℝ)}
    (hf : ∀ x, 0 ≤ f x) (hfg : ∀ x, f x ≤ g x) :
    bddPosPart φ f ≤ bddPosPart φ g := by
  have hg : ∀ x, 0 ≤ g x := fun x => (hf x).trans (hfg x)
  refine csSup_le_csSup (bddPosPartSet_bddAbove φ g hg)
    (bddPosPartSet_nonempty φ f hf) ?_
  rintro y ⟨h, hh_nn, hh_le, rfl⟩
  exact ⟨h, hh_nn, fun x => (hh_le x).trans (hfg x), rfl⟩

/-- **Scalar homogeneity (non-negative scalar):**
    `φ⁺(c • f) = c * φ⁺(f)` for `c ≥ 0` and `f ≥ 0`.

    Proof structure (`le_antisymm`):

    * **(≤):** for any admissible `g` (`0 ≤ g ≤ c • f`),
      - if `c = 0`, then `g = 0` (forced by `0 ≤ g ≤ 0`), so `φ g = 0`;
      - if `c > 0`, set `h := c⁻¹ • g`. Then `0 ≤ h ≤ f`, and
        `φ g = c * φ h ≤ c * φ⁺(f)`.
    * **(≥):** for any admissible `h` (`0 ≤ h ≤ f`), `c • h` is
      admissible for `c • f` and `φ(c • h) = c * φ h`, so
      `c * φ h ≤ φ⁺(c • f)`. Take `csSup` over `h` to lift. -/
lemma bddPosPart_smul_nonneg (φ : C(K, ℝ) →L[ℝ] ℝ) (f : C(K, ℝ))
    {c : ℝ} (hc : 0 ≤ c) (hf : ∀ x, 0 ≤ f x) :
    bddPosPart φ (c • f) = c * bddPosPart φ f := by
  have h_cf_nn : ∀ x, 0 ≤ (c • f) x := fun x => by
    change 0 ≤ c * f x
    exact mul_nonneg hc (hf x)
  apply le_antisymm
  · -- (≤) direction
    refine csSup_le (bddPosPartSet_nonempty φ (c • f) h_cf_nn) ?_
    rintro y ⟨g, hg_nn, hg_le, rfl⟩
    rcases hc.eq_or_lt with hc_eq | hc_pos
    · -- c = 0 forces g = 0
      have hc0 : c = 0 := hc_eq.symm
      have hg_eq_zero : g = 0 := by
        ext x
        have h_le_zero : g x ≤ 0 :=
          calc g x ≤ (c • f) x := hg_le x
            _ = c * f x := rfl
            _ = 0 := by rw [hc0]; ring
        exact le_antisymm h_le_zero (hg_nn x)
      rw [hg_eq_zero, map_zero, hc0, zero_mul]
    · -- c > 0: scale by c⁻¹
      have hc_ne : c ≠ 0 := ne_of_gt hc_pos
      have hc_inv_nn : 0 ≤ c⁻¹ := (inv_pos.mpr hc_pos).le
      let h := c⁻¹ • g
      have h_nn : ∀ x, 0 ≤ h x := fun x => by
        change 0 ≤ c⁻¹ * g x
        exact mul_nonneg hc_inv_nn (hg_nn x)
      have h_le_f : ∀ x, h x ≤ f x := fun x => by
        have hgle : g x ≤ c * f x := hg_le x
        change c⁻¹ * g x ≤ f x
        calc c⁻¹ * g x
            ≤ c⁻¹ * (c * f x) := mul_le_mul_of_nonneg_left hgle hc_inv_nn
          _ = f x := by field_simp
      have h_phi_le : φ h ≤ bddPosPart φ f :=
        le_csSup (bddPosPartSet_bddAbove φ f hf) ⟨h, h_nn, h_le_f, rfl⟩
      have h_g_eq : g = c • h := by
        ext x
        change g x = c * (c⁻¹ * g x)
        rw [← mul_assoc, mul_inv_cancel₀ hc_ne, one_mul]
      have h_phi_eq : φ g = c * φ h := by
        rw [h_g_eq, map_smul]; rfl
      rw [h_phi_eq]
      exact mul_le_mul_of_nonneg_left h_phi_le hc
  · -- (≥) direction
    rcases hc.eq_or_lt with hc_eq | hc_pos
    · have hc0 : c = 0 := hc_eq.symm
      subst hc0
      rw [zero_mul]
      exact bddPosPart_nonneg φ (0 • f) h_cf_nn
    · have h_div : bddPosPart φ f ≤ bddPosPart φ (c • f) / c := by
        refine csSup_le (bddPosPartSet_nonempty φ f hf) ?_
        rintro y ⟨h, hh_nn, hh_le, rfl⟩
        rw [le_div_iff₀ hc_pos]
        refine le_csSup (bddPosPartSet_bddAbove φ (c • f) h_cf_nn) ?_
        refine ⟨c • h, ?_, ?_, ?_⟩
        · intro x; change 0 ≤ c * h x; exact mul_nonneg hc (hh_nn x)
        · intro x; change c * h x ≤ c * f x
          exact mul_le_mul_of_nonneg_left (hh_le x) hc
        · rw [map_smul, smul_eq_mul, mul_comm]
      calc c * bddPosPart φ f
          ≤ c * (bddPosPart φ (c • f) / c) :=
            mul_le_mul_of_nonneg_left h_div hc
        _ = bddPosPart φ (c • f) := by field_simp

/-- **Superadditivity (the easy direction of additivity):**
    `φ⁺(f) + φ⁺(g) ≤ φ⁺(f + g)` on the non-negative cone.

    Proof: for any admissible `h₁` for `f` and `h₂` for `g`, the sum
    `h₁ + h₂` is admissible for `f + g` (`0 ≤ h₁ + h₂ ≤ f + g`), and
    `φ(h₁ + h₂) = φ h₁ + φ h₂` by linearity. Lift through the suprema
    via two applications of `csSup_le`.

    The reverse direction `φ⁺(f + g) ≤ φ⁺(f) + φ⁺(g)` requires the
    splitting lemma (`h ≤ f + g` gives `h = h₁ + h₂` with `h₁ ≤ f`
    and `h₂ ≤ g`) and lands in a subsequent iteration. -/
lemma bddPosPart_superadditive (φ : C(K, ℝ) →L[ℝ] ℝ) {f g : C(K, ℝ)}
    (hf : ∀ x, 0 ≤ f x) (hg : ∀ x, 0 ≤ g x) :
    bddPosPart φ f + bddPosPart φ g ≤ bddPosPart φ (f + g) := by
  have h_fg_nn : ∀ x, 0 ≤ (f + g) x := fun x => by
    change 0 ≤ f x + g x
    exact add_nonneg (hf x) (hg x)
  -- Reduce to: bddPosPart φ f ≤ bddPosPart φ (f + g) - bddPosPart φ g.
  have h_le : bddPosPart φ f ≤ bddPosPart φ (f + g) - bddPosPart φ g := by
    refine csSup_le (bddPosPartSet_nonempty φ f hf) ?_
    rintro y₁ ⟨h₁, hh₁_nn, hh₁_le, rfl⟩
    rw [le_sub_iff_add_le]
    -- Goal: φ h₁ + bddPosPart φ g ≤ bddPosPart φ (f + g).
    have h_g_le : bddPosPart φ g ≤ bddPosPart φ (f + g) - φ h₁ := by
      refine csSup_le (bddPosPartSet_nonempty φ g hg) ?_
      rintro y₂ ⟨h₂, hh₂_nn, hh₂_le, rfl⟩
      rw [le_sub_iff_add_le']
      -- Goal: φ h₁ + φ h₂ ≤ bddPosPart φ (f + g).
      refine le_csSup (bddPosPartSet_bddAbove φ (f + g) h_fg_nn) ?_
      refine ⟨h₁ + h₂, ?_, ?_, ?_⟩
      · intro x
        change 0 ≤ h₁ x + h₂ x
        exact add_nonneg (hh₁_nn x) (hh₂_nn x)
      · intro x
        change h₁ x + h₂ x ≤ f x + g x
        exact add_le_add (hh₁_le x) (hh₂_le x)
      · rw [map_add]
    linarith
  linarith

/-- **Subadditivity (the harder direction of additivity):**
    `φ⁺(f + g) ≤ φ⁺(f) + φ⁺(g)` on the non-negative cone.

    Proof via the splitting lemma: for `h` admissible for `f + g`
    (`0 ≤ h ≤ f + g`), define
      h₁ := h ⊓ f          (pointwise minimum)
      h₂ := h - h₁
    Then:
      - `0 ≤ h₁ ≤ f`  (h₁ ≥ 0 since both h, f ≥ 0; h₁ ≤ f by min_le_right).
      - `0 ≤ h₂ ≤ g`  (h₂ ≥ 0 since h₁ ≤ h; h₂ ≤ g by case-split on
                       whether h x ≤ f x or h x > f x at each point).
      - `h = h₁ + h₂` definitionally.
    Linearity gives `φ h = φ h₁ + φ h₂`, each ≤ its respective bddPosPart.

    Imports `Mathlib.Topology.ContinuousMap.Ordered` for the
    `Min C(K, ℝ)` instance providing `(h ⊓ f) x = h x ⊓ f x`. -/
lemma bddPosPart_subadditive (φ : C(K, ℝ) →L[ℝ] ℝ) {f g : C(K, ℝ)}
    (hf : ∀ x, 0 ≤ f x) (hg : ∀ x, 0 ≤ g x) :
    bddPosPart φ (f + g) ≤ bddPosPart φ f + bddPosPart φ g := by
  have h_fg_nn : ∀ x, 0 ≤ (f + g) x := fun x => by
    change 0 ≤ f x + g x
    exact add_nonneg (hf x) (hg x)
  refine csSup_le (bddPosPartSet_nonempty φ (f + g) h_fg_nn) ?_
  rintro y ⟨h, hh_nn, hh_le, rfl⟩
  -- Splitting: h = (h ⊓ f) + (h - h ⊓ f).
  let h₁ : C(K, ℝ) := h ⊓ f
  let h₂ : C(K, ℝ) := h - h₁
  -- Pointwise admissibility:
  have hh₁_nn : ∀ x, 0 ≤ h₁ x := fun x => by
    change 0 ≤ h x ⊓ f x
    exact le_min (hh_nn x) (hf x)
  have hh₁_le : ∀ x, h₁ x ≤ f x := fun x => by
    change h x ⊓ f x ≤ f x
    exact min_le_right _ _
  have hh₁_le_h : ∀ x, h₁ x ≤ h x := fun x => by
    change h x ⊓ f x ≤ h x
    exact min_le_left _ _
  have hh₂_nn : ∀ x, 0 ≤ h₂ x := fun x => by
    change 0 ≤ h x - h₁ x
    linarith [hh₁_le_h x]
  have hh₂_le : ∀ x, h₂ x ≤ g x := fun x => by
    change h x - h₁ x ≤ g x
    have hh_le_x : h x ≤ f x + g x := hh_le x
    rcases le_total (h x) (f x) with h_lo | h_hi
    · -- h x ≤ f x: h₁ x = h x, h₂ x = 0 ≤ g x.
      have h₁_eq : h₁ x = h x := by
        change h x ⊓ f x = h x; exact min_eq_left h_lo
      rw [h₁_eq]; linarith [hg x]
    · -- f x ≤ h x: h₁ x = f x, h₂ x = h x - f x ≤ g x.
      have h₁_eq : h₁ x = f x := by
        change h x ⊓ f x = f x; exact min_eq_right h_hi
      rw [h₁_eq]; linarith
  -- The splitting equation: h = h₁ + h₂.
  have h_split : h = h₁ + h₂ := by
    ext x
    change h x = h₁ x + (h x - h₁ x)
    ring
  -- φ h = φ h₁ + φ h₂.
  have h_phi_eq : φ h = φ h₁ + φ h₂ := by
    conv_lhs => rw [h_split]
    rw [map_add]
  -- Each component bounded:
  have h_phi₁_le : φ h₁ ≤ bddPosPart φ f :=
    le_csSup (bddPosPartSet_bddAbove φ f hf) ⟨h₁, hh₁_nn, hh₁_le, rfl⟩
  have h_phi₂_le : φ h₂ ≤ bddPosPart φ g :=
    le_csSup (bddPosPartSet_bddAbove φ g hg) ⟨h₂, hh₂_nn, hh₂_le, rfl⟩
  rw [h_phi_eq]
  linarith

/-- **Additivity on the non-negative cone (capstone of Folland §7.3 step 1):**
    `φ⁺(f + g) = φ⁺(f) + φ⁺(g)` for `f, g ≥ 0`.

    Combines `bddPosPart_superadditive` (≥) and `bddPosPart_subadditive`
    (≤) via `le_antisymm`. -/
lemma bddPosPart_add (φ : C(K, ℝ) →L[ℝ] ℝ) {f g : C(K, ℝ)}
    (hf : ∀ x, 0 ≤ f x) (hg : ∀ x, 0 ≤ g x) :
    bddPosPart φ (f + g) = bddPosPart φ f + bddPosPart φ g :=
  le_antisymm (bddPosPart_subadditive φ hf hg) (bddPosPart_superadditive φ hf hg)

/-- **Decomposition well-definedness.** If two pairs of non-negative
    functions yield the same difference (`f₁ - f₂ = g₁ - g₂`), then
    `φ⁺(f₁) - φ⁺(f₂) = φ⁺(g₁) - φ⁺(g₂)`.

    This is the key lemma enabling the extension of `bddPosPart` from
    the non-negative cone to all of `C(K, ℝ)` via the canonical
    decomposition `f = f⁺ - f⁻`.

    Proof: from `f₁ - f₂ = g₁ - g₂`, additive-group rearrangement
    gives `f₁ + g₂ = g₁ + f₂`. Apply `bddPosPart_add` to both sides
    (each is a sum of non-negatives), then `linarith`. -/
lemma bddPosPart_decomp_well_defined (φ : C(K, ℝ) →L[ℝ] ℝ)
    {f₁ f₂ g₁ g₂ : C(K, ℝ)}
    (hf₁ : ∀ x, 0 ≤ f₁ x) (hf₂ : ∀ x, 0 ≤ f₂ x)
    (hg₁ : ∀ x, 0 ≤ g₁ x) (hg₂ : ∀ x, 0 ≤ g₂ x)
    (hfg : f₁ - f₂ = g₁ - g₂) :
    bddPosPart φ f₁ - bddPosPart φ f₂ = bddPosPart φ g₁ - bddPosPart φ g₂ := by
  -- From f₁ - f₂ = g₁ - g₂, infer f₁ + g₂ = g₁ + f₂.
  have h_add_eq : f₁ + g₂ = g₁ + f₂ := by
    have := hfg
    -- additive-group: a - b = c - d → a + d = c + b
    linear_combination this
  -- Apply additivity to both sides.
  have h₁ : bddPosPart φ (f₁ + g₂) = bddPosPart φ f₁ + bddPosPart φ g₂ :=
    bddPosPart_add φ hf₁ hg₂
  have h₂ : bddPosPart φ (g₁ + f₂) = bddPosPart φ g₁ + bddPosPart φ f₂ :=
    bddPosPart_add φ hg₁ hf₂
  have : bddPosPart φ f₁ + bddPosPart φ g₂ = bddPosPart φ g₁ + bddPosPart φ f₂ := by
    rw [← h₁, ← h₂, h_add_eq]
  linarith

/-! ### Positive/negative parts of a continuous function

Now we set up the decomposition `f = f⁺ - f⁻` that lifts `bddPosPart`
from the non-negative cone to all of `C(K, ℝ)`.

Mathlib's `Lattice C(K, ℝ)` (from `ContinuousMap.Ordered`) gives
`f ⊔ g` and `f ⊓ g` definitionally as pointwise max/min, since ℝ
is a lattice. We use these to define `posPart` and `negPart`.
-/

/-- The **positive part** of `f : C(K, ℝ)` — the pointwise
    `max(f, 0)`, which is itself a continuous map. -/
noncomputable def posPart (f : C(K, ℝ)) : C(K, ℝ) := f ⊔ 0

/-- The **negative part** of `f : C(K, ℝ)` — the pointwise
    `max(-f, 0)`. -/
noncomputable def negPart (f : C(K, ℝ)) : C(K, ℝ) := (-f) ⊔ 0

/-- Pointwise: `(posPart f) x = f x ⊔ 0`. -/
lemma posPart_apply (f : C(K, ℝ)) (x : K) : (posPart f) x = f x ⊔ 0 := rfl

/-- Pointwise: `(negPart f) x = (-f x) ⊔ 0`. -/
lemma negPart_apply (f : C(K, ℝ)) (x : K) : (negPart f) x = (-f x) ⊔ 0 := rfl

/-- The positive part is non-negative pointwise. -/
lemma posPart_nonneg (f : C(K, ℝ)) (x : K) : 0 ≤ (posPart f) x := by
  rw [posPart_apply]
  exact le_sup_right

/-- The negative part is non-negative pointwise. -/
lemma negPart_nonneg (f : C(K, ℝ)) (x : K) : 0 ≤ (negPart f) x := by
  rw [negPart_apply]
  exact le_sup_right

/-- **Canonical decomposition:** `f = f⁺ - f⁻`.
    Proof: pointwise via the ℝ-identity `a = (a ⊔ 0) - ((-a) ⊔ 0)`,
    which holds because:
      - if `a ≥ 0`: `a ⊔ 0 = a`, `(-a) ⊔ 0 = 0`, so `a - 0 = a`.
      - if `a < 0`: `a ⊔ 0 = 0`, `(-a) ⊔ 0 = -a`, so `0 - (-a) = a`. -/
lemma posPart_sub_negPart (f : C(K, ℝ)) : posPart f - negPart f = f := by
  ext x
  change (posPart f) x - (negPart f) x = f x
  rw [posPart_apply, negPart_apply]
  by_cases h : 0 ≤ f x
  · -- 0 ≤ f x: posPart = f x, negPart = 0
    have h_neg : -f x ≤ 0 := neg_nonpos.mpr h
    rw [sup_eq_left.mpr h, sup_eq_right.mpr h_neg, sub_zero]
  · -- f x < 0: posPart = 0, negPart = -f x
    have h_lt : f x < 0 := lt_of_not_ge h
    have h_neg_nn : 0 ≤ -f x := neg_nonneg.mpr h_lt.le
    rw [sup_eq_right.mpr h_lt.le, sup_eq_left.mpr h_neg_nn]
    ring

/-- **Sign-flip:** `posPart (-f) = negPart f`. By construction —
    `posPart g := g ⊔ 0`, `negPart f := (-f) ⊔ 0`, so applied to
    `g = -f` the two definitions coincide. -/
lemma posPart_neg (f : C(K, ℝ)) : posPart (-f) = negPart f := rfl

/-- **Sign-flip dual:** `negPart (-f) = posPart f`.
    `negPart (-f) = (-(-f)) ⊔ 0 = f ⊔ 0 = posPart f`. -/
lemma negPart_neg (f : C(K, ℝ)) : negPart (-f) = posPart f := by
  ext x
  change (- (-f)) x ⊔ 0 = f x ⊔ 0
  rw [neg_neg]

/-- **Pointwise lemma for scalar homogeneity:** for `c ≥ 0` and
    `a : ℝ`, `c * (a ⊔ 0) = (c * a) ⊔ 0`. The lifted version on
    `C(K, ℝ)` follows by `ext + this`. -/
private lemma mul_sup_zero_of_nonneg {c : ℝ} (hc : 0 ≤ c) (a : ℝ) :
    c * (a ⊔ 0) = (c * a) ⊔ 0 := by
  by_cases ha : 0 ≤ a
  · rw [sup_eq_left.mpr ha, sup_eq_left.mpr (mul_nonneg hc ha)]
  · have ha_lt : a < 0 := lt_of_not_ge ha
    have h_ca_nonpos : c * a ≤ 0 := mul_nonpos_of_nonneg_of_nonpos hc ha_lt.le
    rw [sup_eq_right.mpr ha_lt.le, sup_eq_right.mpr h_ca_nonpos, mul_zero]

/-- **Scalar homogeneity for `posPart` on the non-negative side:**
    `posPart (c • f) = c • posPart f` for `c ≥ 0`. -/
lemma posPart_smul_nonneg {c : ℝ} (hc : 0 ≤ c) (f : C(K, ℝ)) :
    posPart (c • f) = c • posPart f := by
  ext x
  change (c * f x) ⊔ 0 = c * (f x ⊔ 0)
  rw [mul_sup_zero_of_nonneg hc]

/-- **Scalar homogeneity for `negPart` on the non-negative side:**
    `negPart (c • f) = c • negPart f` for `c ≥ 0`. Reduces to
    `posPart_smul_nonneg` via the identity
    `(c • (-f)) = -(c • f)`. -/
lemma negPart_smul_nonneg {c : ℝ} (hc : 0 ≤ c) (f : C(K, ℝ)) :
    negPart (c • f) = c • negPart f := by
  ext x
  change (-(c * f x)) ⊔ 0 = c * ((-f x) ⊔ 0)
  rw [mul_sup_zero_of_nonneg hc, mul_neg]

/-! ### The extended positive-part functional `bddPosPartExt`

`bddPosPart` is defined only on the non-negative cone of `C(K, ℝ)`.
We extend it to all of `C(K, ℝ)` via the canonical `posPart`/`negPart`
decomposition, then prove additivity using the well-definedness
lemma + cone-additivity.
-/

/-- The **extension of `bddPosPart` to all of `C(K, ℝ)`** via the
    canonical decomposition `f = f⁺ - f⁻`:
    `bddPosPartExt φ f := φ⁺(f⁺) - φ⁺(f⁻)`.

    This will be the positive part of the functional φ. Linearity
    is established via additivity (this lemma) and scalar
    homogeneity (subsequent iteration). -/
noncomputable def bddPosPartExt (φ : C(K, ℝ) →L[ℝ] ℝ)
    (f : C(K, ℝ)) : ℝ :=
  bddPosPart φ (posPart f) - bddPosPart φ (negPart f)

/-- **Additivity of `bddPosPartExt`.** The extended functional is
    additive: `bddPosPartExt φ (f + g) = bddPosPartExt φ f +
    bddPosPartExt φ g` for any `f, g : C(K, ℝ)`.

    Proof: both `(f + g)⁺ - (f + g)⁻` and `(f⁺ + g⁺) - (f⁻ + g⁻)`
    equal `f + g` (the first by `posPart_sub_negPart`, the second
    by linear-combination of the same identity for `f, g`). By
    `bddPosPart_decomp_well_defined`,
        `φ⁺((f+g)⁺) - φ⁺((f+g)⁻) = φ⁺(f⁺ + g⁺) - φ⁺(f⁻ + g⁻)`.
    Apply `bddPosPart_add` to expand the right-hand side, and the
    desired identity reads off via `linarith`. -/
lemma bddPosPartExt_add (φ : C(K, ℝ) →L[ℝ] ℝ) (f g : C(K, ℝ)) :
    bddPosPartExt φ (f + g) = bddPosPartExt φ f + bddPosPartExt φ g := by
  -- Step 1: the two decompositions of f + g.
  have h_decomp : posPart (f + g) - negPart (f + g)
                = (posPart f + posPart g) - (negPart f + negPart g) := by
    have hfg : posPart (f + g) - negPart (f + g) = f + g :=
      posPart_sub_negPart (f + g)
    have hf : posPart f - negPart f = f := posPart_sub_negPart f
    have hg : posPart g - negPart g = g := posPart_sub_negPart g
    linear_combination hfg - hf - hg
  -- Step 2: well-definedness yields the φ⁺-equation across decompositions.
  have h_pos_g_nn : ∀ x, 0 ≤ (posPart f + posPart g) x := fun x => by
    change 0 ≤ (posPart f) x + (posPart g) x
    exact add_nonneg (posPart_nonneg f x) (posPart_nonneg g x)
  have h_neg_g_nn : ∀ x, 0 ≤ (negPart f + negPart g) x := fun x => by
    change 0 ≤ (negPart f) x + (negPart g) x
    exact add_nonneg (negPart_nonneg f x) (negPart_nonneg g x)
  have h_well : bddPosPart φ (posPart (f + g))
                  - bddPosPart φ (negPart (f + g))
              = bddPosPart φ (posPart f + posPart g)
                  - bddPosPart φ (negPart f + negPart g) :=
    bddPosPart_decomp_well_defined φ
      (posPart_nonneg (f + g)) (negPart_nonneg (f + g))
      h_pos_g_nn h_neg_g_nn h_decomp
  -- Step 3: cone additivity expands the right-hand side.
  rw [bddPosPart_add φ (posPart_nonneg f) (posPart_nonneg g),
      bddPosPart_add φ (negPart_nonneg f) (negPart_nonneg g)] at h_well
  -- Step 4: unfold bddPosPartExt and read off the identity.
  unfold bddPosPartExt
  linarith

/-- **Scalar homogeneity of `bddPosPartExt`** (the second half of
    linearity). For any `c : ℝ` and `f : C(K, ℝ)`,
    `bddPosPartExt φ (c • f) = c * bddPosPartExt φ f`.

    Proof: case-split on sign of `c`.

    * `c ≥ 0`: `posPart (c • f) = c • posPart f` and similarly
      for negPart. Then `bddPosPart_smul_nonneg` factors `c` out
      of each piece, and the identity reads off via `ring_nf`.
    * `c < 0`: write `c = -d` with `d > 0`. Then
      `c • f = -(d • f)`, and the sign-flip lemmas
      (`posPart_neg`, `negPart_neg`) swap `posPart ↔ negPart` after
      the negation, while `posPart_smul_nonneg` / `negPart_smul_nonneg`
      with `d ≥ 0` factor `d` out. The result is
      `bddPosPartExt φ (c • f) = d * bddPosPart φ (negPart f) -
      d * bddPosPart φ (posPart f) = -d * bddPosPartExt φ f =
      c * bddPosPartExt φ f`. -/
lemma bddPosPartExt_smul (φ : C(K, ℝ) →L[ℝ] ℝ) (c : ℝ) (f : C(K, ℝ)) :
    bddPosPartExt φ (c • f) = c * bddPosPartExt φ f := by
  rcases lt_or_ge c 0 with hc_neg | hc_nn
  · -- c < 0 branch.
    set d : ℝ := -c with hd_def
    have hd_pos : 0 < d := neg_pos.mpr hc_neg
    have hd_nn : 0 ≤ d := hd_pos.le
    have hcd : c = -d := by simp [hd_def]
    -- c • f = -(d • f).
    have h_smul_neg : c • f = -(d • f) := by
      rw [hcd, neg_smul]
    -- posPart (c • f) = posPart (-(d • f)) = negPart (d • f) = d • negPart f.
    have h_pos_cf : posPart (c • f) = d • negPart f := by
      rw [h_smul_neg, posPart_neg, negPart_smul_nonneg hd_nn]
    -- negPart (c • f) = negPart (-(d • f)) = posPart (d • f) = d • posPart f.
    have h_neg_cf : negPart (c • f) = d • posPart f := by
      rw [h_smul_neg, negPart_neg, posPart_smul_nonneg hd_nn]
    -- Apply bddPosPart_smul_nonneg with d on each piece.
    unfold bddPosPartExt
    rw [h_pos_cf, h_neg_cf,
        bddPosPart_smul_nonneg φ (negPart f) hd_nn (negPart_nonneg f),
        bddPosPart_smul_nonneg φ (posPart f) hd_nn (posPart_nonneg f),
        hcd]
    ring
  · -- c ≥ 0 branch.
    -- posPart (c • f) = c • posPart f, similarly negPart.
    have h_pos_cf : posPart (c • f) = c • posPart f :=
      posPart_smul_nonneg hc_nn f
    have h_neg_cf : negPart (c • f) = c • negPart f :=
      negPart_smul_nonneg hc_nn f
    unfold bddPosPartExt
    rw [h_pos_cf, h_neg_cf,
        bddPosPart_smul_nonneg φ (posPart f) hc_nn (posPart_nonneg f),
        bddPosPart_smul_nonneg φ (negPart f) hc_nn (negPart_nonneg f)]
    ring

/-- **Norm bound for the positive part:** `‖posPart f‖ ≤ ‖f‖`.
    Pointwise: `(posPart f) x = f x ⊔ 0 ≤ |f x|` (case-split on
    sign), and `|f x| ≤ ‖f‖` is `f.norm_coe_le_norm`. -/
lemma posPart_norm_le (f : C(K, ℝ)) : ‖posPart f‖ ≤ ‖f‖ := by
  refine (ContinuousMap.norm_le _ (norm_nonneg _)).mpr ?_
  intro x
  have h_le_abs : (posPart f) x ≤ |f x| := by
    rw [posPart_apply]
    by_cases hfx : 0 ≤ f x
    · rw [sup_eq_left.mpr hfx, abs_of_nonneg hfx]
    · have hfx_neg : f x < 0 := lt_of_not_ge hfx
      rw [sup_eq_right.mpr hfx_neg.le, abs_of_neg hfx_neg]
      exact neg_nonneg.mpr hfx_neg.le
  have h_abs_le_norm : |f x| ≤ ‖f‖ := by
    have := f.norm_coe_le_norm x
    rw [Real.norm_eq_abs] at this
    exact this
  have h_pos_nn : 0 ≤ (posPart f) x := posPart_nonneg f x
  rw [Real.norm_eq_abs, abs_of_nonneg h_pos_nn]
  exact le_trans h_le_abs h_abs_le_norm

/-- **Norm bound for the negative part:** `‖negPart f‖ ≤ ‖f‖`.
    Same argument applied to `-f`. -/
lemma negPart_norm_le (f : C(K, ℝ)) : ‖negPart f‖ ≤ ‖f‖ := by
  refine (ContinuousMap.norm_le _ (norm_nonneg _)).mpr ?_
  intro x
  have h_le_abs : (negPart f) x ≤ |f x| := by
    rw [negPart_apply]
    by_cases hfx : 0 ≤ -f x
    · -- f x ≤ 0
      rw [sup_eq_left.mpr hfx]
      have : f x ≤ 0 := neg_nonneg.mp hfx
      rw [abs_of_nonpos this]
    · have h_lt : -f x < 0 := lt_of_not_ge hfx
      have h_fx_nn : 0 ≤ f x := neg_nonpos.mp h_lt.le
      rw [sup_eq_right.mpr h_lt.le, abs_of_nonneg h_fx_nn]
      exact h_fx_nn
  have h_abs_le_norm : |f x| ≤ ‖f‖ := by
    have := f.norm_coe_le_norm x
    rw [Real.norm_eq_abs] at this
    exact this
  have h_neg_nn : 0 ≤ (negPart f) x := negPart_nonneg f x
  rw [Real.norm_eq_abs, abs_of_nonneg h_neg_nn]
  exact le_trans h_le_abs h_abs_le_norm

/-- **Boundedness of `bddPosPartExt`:** `|bddPosPartExt φ f| ≤ 2 ‖φ‖ ‖f‖`.

    Proof: `|a - b| ≤ |a| + |b|`, with `a = bddPosPart φ (posPart f)`
    and `b = bddPosPart φ (negPart f)`. Both are non-negative
    (`bddPosPart_nonneg`), so `|a| = a` and `|b| = b`. Each is
    bounded by `‖φ‖ · ‖posPart f‖` resp. `‖φ‖ · ‖negPart f‖`
    (`bddPosPart_le_opNorm_mul_norm`). The norms are bounded by
    `‖f‖` (`posPart_norm_le`, `negPart_norm_le`). Combine via
    `linarith`. -/
lemma bddPosPartExt_abs_le (φ : C(K, ℝ) →L[ℝ] ℝ) (f : C(K, ℝ)) :
    |bddPosPartExt φ f| ≤ 2 * ‖φ‖ * ‖f‖ := by
  have h_pos : 0 ≤ bddPosPart φ (posPart f) :=
    bddPosPart_nonneg φ (posPart f) (posPart_nonneg f)
  have h_neg : 0 ≤ bddPosPart φ (negPart f) :=
    bddPosPart_nonneg φ (negPart f) (negPart_nonneg f)
  have h_pos_le : bddPosPart φ (posPart f) ≤ ‖φ‖ * ‖f‖ :=
    le_trans (bddPosPart_le_opNorm_mul_norm φ (posPart f) (posPart_nonneg f))
             (mul_le_mul_of_nonneg_left (posPart_norm_le f) (norm_nonneg _))
  have h_neg_le : bddPosPart φ (negPart f) ≤ ‖φ‖ * ‖f‖ :=
    le_trans (bddPosPart_le_opNorm_mul_norm φ (negPart f) (negPart_nonneg f))
             (mul_le_mul_of_nonneg_left (negPart_norm_le f) (norm_nonneg _))
  have h_diff : -(2 * ‖φ‖ * ‖f‖) ≤ bddPosPartExt φ f ∧
                bddPosPartExt φ f ≤ 2 * ‖φ‖ * ‖f‖ := by
    unfold bddPosPartExt
    refine ⟨?_, ?_⟩ <;> linarith
  exact abs_le.mpr h_diff

/-- `bddPosPartExt φ` packaged as an `ℝ`-linear map `C(K, ℝ) →ₗ[ℝ] ℝ`.
    Linearity follows from `bddPosPartExt_add` (additivity) and
    `bddPosPartExt_smul` (scalar homogeneity, both signs). -/
noncomputable def bddPosPartExtL (φ : C(K, ℝ) →L[ℝ] ℝ) :
    C(K, ℝ) →ₗ[ℝ] ℝ where
  toFun := bddPosPartExt φ
  map_add' := bddPosPartExt_add φ
  map_smul' c f := by
    change bddPosPartExt φ (c • f) = c • bddPosPartExt φ f
    rw [bddPosPartExt_smul]
    rfl

/-- **`bddPosPartExt φ` packaged as a bounded ℝ-linear functional**
    `C(K, ℝ) →L[ℝ] ℝ`. Linearity supplied by `bddPosPartExtL`,
    boundedness by `bddPosPartExt_abs_le` (constant `2 * ‖φ‖`).

    This is the central object of the Hahn-Jordan-of-functional
    decomposition: `φ = bddPosPartExtCLM φ - (bddPosPartExtCLM φ - φ)`,
    where both pieces are positive bounded linear functionals
    (the second is verified positive in the next iteration). -/
noncomputable def bddPosPartExtCLM (φ : C(K, ℝ) →L[ℝ] ℝ) :
    C(K, ℝ) →L[ℝ] ℝ :=
  LinearMap.mkContinuous (bddPosPartExtL φ) (2 * ‖φ‖) (by
    intro f
    change ‖bddPosPartExt φ f‖ ≤ 2 * ‖φ‖ * ‖f‖
    rw [Real.norm_eq_abs]
    exact bddPosPartExt_abs_le φ f)

/-- The packaged functional applied to a function returns the
    extension value: `(bddPosPartExtCLM φ) f = bddPosPartExt φ f`. -/
@[simp] lemma bddPosPartExtCLM_apply (φ : C(K, ℝ) →L[ℝ] ℝ)
    (f : C(K, ℝ)) :
    (bddPosPartExtCLM φ) f = bddPosPartExt φ f := rfl

/-- For non-negative `f`, the positive part is `f` itself. -/
lemma posPart_of_nonneg {f : C(K, ℝ)} (hf : ∀ x, 0 ≤ f x) :
    posPart f = f := by
  ext x
  rw [posPart_apply, sup_eq_left.mpr (hf x)]

/-- For non-negative `f`, the negative part is the zero function. -/
lemma negPart_of_nonneg {f : C(K, ℝ)} (hf : ∀ x, 0 ≤ f x) :
    negPart f = 0 := by
  ext x
  rw [negPart_apply]
  have : -f x ≤ 0 := neg_nonpos.mpr (hf x)
  rw [sup_eq_right.mpr this]
  rfl

/-- `bddPosPart φ 0 = 0` — the empty-cone identity.

    Proof: every admissible witness for the zero function must
    itself be the zero function (forced by `0 ≤ g ≤ 0`), so
    `φ g = φ 0 = 0`. The candidate set is `{0}`, sSup is `0`. -/
lemma bddPosPart_zero (φ : C(K, ℝ) →L[ℝ] ℝ) :
    bddPosPart φ (0 : C(K, ℝ)) = 0 := by
  have h_zero_nn : ∀ x, 0 ≤ (0 : C(K, ℝ)) x := fun x => le_refl 0
  apply le_antisymm
  · refine csSup_le (bddPosPartSet_nonempty φ 0 h_zero_nn) ?_
    rintro y ⟨g, hg_nn, hg_le, rfl⟩
    have hg_eq : g = 0 := by
      ext x
      have h_le : g x ≤ 0 := by
        have := hg_le x
        change g x ≤ 0
        simpa using this
      exact le_antisymm h_le (hg_nn x)
    rw [hg_eq, map_zero]
  · exact bddPosPart_nonneg φ 0 h_zero_nn

/-- **Positivity of `bddPosPartExtCLM φ`** (the Hahn-Jordan-of-
    functional payoff): for non-negative `f`,
    `0 ≤ bddPosPartExtCLM φ f`.

    Proof: for nonneg `f`, `posPart f = f` and `negPart f = 0`, so
    `bddPosPartExt φ f = bddPosPart φ f - bddPosPart φ 0 =
    bddPosPart φ f ≥ 0` by `bddPosPart_nonneg`. -/
lemma bddPosPartExtCLM_nonneg (φ : C(K, ℝ) →L[ℝ] ℝ) {f : C(K, ℝ)}
    (hf : ∀ x, 0 ≤ f x) :
    0 ≤ bddPosPartExtCLM φ f := by
  rw [bddPosPartExtCLM_apply]
  unfold bddPosPartExt
  rw [posPart_of_nonneg hf, negPart_of_nonneg hf, bddPosPart_zero, sub_zero]
  exact bddPosPart_nonneg φ f hf

/-- **Monotonicity of `bddPosPartExtCLM`** (immediate from positivity
    + linearity): if `f ≤ g` pointwise, then
    `bddPosPartExtCLM φ f ≤ bddPosPartExtCLM φ g`.

    Proof: `g - f ≥ 0` pointwise, so `bddPosPartExtCLM φ (g - f) ≥ 0`
    by positivity. By linearity of the CLM (`map_sub`),
    `bddPosPartExtCLM φ (g - f) = bddPosPartExtCLM φ g -
    bddPosPartExtCLM φ f`. So the difference is non-negative,
    and `bddPosPartExtCLM φ f ≤ bddPosPartExtCLM φ g`. -/
lemma bddPosPartExtCLM_mono (φ : C(K, ℝ) →L[ℝ] ℝ) {f g : C(K, ℝ)}
    (hfg : ∀ x, f x ≤ g x) :
    bddPosPartExtCLM φ f ≤ bddPosPartExtCLM φ g := by
  have h_diff_nn : ∀ x, 0 ≤ (g - f) x := fun x => by
    change 0 ≤ g x - f x
    linarith [hfg x]
  have h_diff_pos : 0 ≤ bddPosPartExtCLM φ (g - f) :=
    bddPosPartExtCLM_nonneg φ h_diff_nn
  have h_map_sub : bddPosPartExtCLM φ (g - f) =
                   bddPosPartExtCLM φ g - bddPosPartExtCLM φ f := by
    rw [map_sub]
  linarith [h_diff_pos, h_map_sub]

/-- **Self-witnessing identity:** for non-negative `f`, the value
    `φ f` is itself in the positive-part candidate set
    `bddPosPartSet φ f` (taking witness `g := f`). -/
lemma phi_mem_bddPosPartSet (φ : C(K, ℝ) →L[ℝ] ℝ) {f : C(K, ℝ)}
    (hf : ∀ x, 0 ≤ f x) :
    φ f ∈ bddPosPartSet φ f :=
  ⟨f, hf, fun x => le_refl (f x), rfl⟩

/-- **`φ f ≤ bddPosPart φ f`** on the non-negative cone: the original
    functional value is bounded above by its positive part. Direct
    consequence of `phi_mem_bddPosPartSet` + `le_csSup`. -/
lemma phi_le_bddPosPart (φ : C(K, ℝ) →L[ℝ] ℝ) {f : C(K, ℝ)}
    (hf : ∀ x, 0 ≤ f x) :
    φ f ≤ bddPosPart φ f :=
  le_csSup (bddPosPartSet_bddAbove φ f hf) (phi_mem_bddPosPartSet φ hf)

/-- **The negative-part functional** `bddNegPartExtCLM φ`, defined
    as `bddPosPartExtCLM φ - φ`. This is the second piece of the
    Hahn-Jordan-of-functional decomposition: `φ = bddPosPartExtCLM φ
    - bddNegPartExtCLM φ`, with both pieces positive (this iter's
    headline below). -/
noncomputable def bddNegPartExtCLM (φ : C(K, ℝ) →L[ℝ] ℝ) :
    C(K, ℝ) →L[ℝ] ℝ :=
  bddPosPartExtCLM φ - φ

/-- **Hahn-Jordan-of-functional decomposition equation:**
    `φ = bddPosPartExtCLM φ - bddNegPartExtCLM φ`. By construction. -/
lemma phi_eq_bddPosPartExtCLM_sub_bddNegPartExtCLM
    (φ : C(K, ℝ) →L[ℝ] ℝ) :
    φ = bddPosPartExtCLM φ - bddNegPartExtCLM φ := by
  unfold bddNegPartExtCLM
  rw [sub_sub_cancel]

/-- **Positivity of the negative-part functional:** for non-negative
    `f`, `0 ≤ bddNegPartExtCLM φ f`.

    Proof: `bddNegPartExtCLM φ f = bddPosPartExtCLM φ f - φ f =
    bddPosPart φ (posPart f) - bddPosPart φ (negPart f) - φ f`. For
    nonneg f, `posPart f = f`, `negPart f = 0`, so this becomes
    `bddPosPart φ f - 0 - φ f = bddPosPart φ f - φ f ≥ 0` by
    `phi_le_bddPosPart`. -/
lemma bddNegPartExtCLM_nonneg (φ : C(K, ℝ) →L[ℝ] ℝ) {f : C(K, ℝ)}
    (hf : ∀ x, 0 ≤ f x) :
    0 ≤ bddNegPartExtCLM φ f := by
  unfold bddNegPartExtCLM
  rw [ContinuousLinearMap.sub_apply, bddPosPartExtCLM_apply]
  unfold bddPosPartExt
  rw [posPart_of_nonneg hf, negPart_of_nonneg hf, bddPosPart_zero, sub_zero]
  linarith [phi_le_bddPosPart φ hf]

/-! ### PositiveLinearMap packaging

We package `bddPosPartExtCLM φ` and `bddNegPartExtCLM φ` as
`PositiveLinearMap`s, the Mathlib structure consumed by
`RealRMK.rieszMeasure` (after composition with the
`C_c(K, ℝ) ↪ C(K, ℝ)` bridge in subsequent iterations).
-/

/-- The bridge from pointwise non-negativity to the partial order on
    `C(K, ℝ)`: `(∀ x, 0 ≤ f x) ↔ 0 ≤ f` (in `ContinuousMap.partialOrder`). -/
private lemma zero_le_iff_pointwise (f : C(K, ℝ)) :
    0 ≤ f ↔ ∀ x, 0 ≤ f x := by
  rw [ContinuousMap.le_def]
  simp

/-- **`bddPosPartExtCLM φ` packaged as a `PositiveLinearMap`** —
    monotone + linear. Monotonicity comes from
    `bddPosPartExtCLM_mono`; linearity is inherited from
    `bddPosPartExtL`. -/
noncomputable def bddPosPartExtPLM (φ : C(K, ℝ) →L[ℝ] ℝ) :
    C(K, ℝ) →ₚ[ℝ] ℝ :=
  PositiveLinearMap.mk (bddPosPartExtL φ) (by
    intro f g hfg
    rw [ContinuousMap.le_def] at hfg
    exact bddPosPartExtCLM_mono φ hfg)

/-- The packaged PositiveLinearMap applied to a function returns the
    extension value. -/
@[simp] lemma bddPosPartExtPLM_apply (φ : C(K, ℝ) →L[ℝ] ℝ)
    (f : C(K, ℝ)) :
    (bddPosPartExtPLM φ) f = bddPosPartExt φ f := rfl

/-- **Monotonicity of `bddNegPartExtCLM`** (twin of
    `bddPosPartExtCLM_mono`): if `f ≤ g` pointwise, then
    `bddNegPartExtCLM φ f ≤ bddNegPartExtCLM φ g`.

    Proof: `g - f ≥ 0` pointwise → `bddNegPartExtCLM φ (g - f) ≥ 0`
    (positivity from iter-16) + linearity (`map_sub`) → linarith. -/
lemma bddNegPartExtCLM_mono (φ : C(K, ℝ) →L[ℝ] ℝ) {f g : C(K, ℝ)}
    (hfg : ∀ x, f x ≤ g x) :
    bddNegPartExtCLM φ f ≤ bddNegPartExtCLM φ g := by
  have h_diff_nn : ∀ x, 0 ≤ (g - f) x := fun x => by
    change 0 ≤ g x - f x
    linarith [hfg x]
  have h_diff_pos : 0 ≤ bddNegPartExtCLM φ (g - f) :=
    bddNegPartExtCLM_nonneg φ h_diff_nn
  have h_map_sub : bddNegPartExtCLM φ (g - f) =
                   bddNegPartExtCLM φ g - bddNegPartExtCLM φ f := by
    rw [map_sub]
  linarith

/-- **`bddNegPartExtCLM φ` packaged as a `PositiveLinearMap`**.
    Linearity from `(bddNegPartExtCLM φ).toLinearMap`; monotonicity
    from `bddNegPartExtCLM_mono`. -/
noncomputable def bddNegPartExtPLM (φ : C(K, ℝ) →L[ℝ] ℝ) :
    C(K, ℝ) →ₚ[ℝ] ℝ :=
  PositiveLinearMap.mk (bddNegPartExtCLM φ).toLinearMap (by
    intro f g hfg
    rw [ContinuousMap.le_def] at hfg
    exact bddNegPartExtCLM_mono φ hfg)

/-! ### C_c bridge: PositiveLinearMap on compactly-supported continuous maps

On compact `K`, every continuous function has compact support, so
`C_c(K, ℝ) ≃ C(K, ℝ)`. We lift `bddPosPartExtPLM` and `bddNegPartExtPLM`
to `C_c(K, ℝ) →ₚ[ℝ] ℝ`, the input type for `RealRMK.rieszMeasure`.
-/

open scoped CompactlySupported

/-- The positive-part extended functional packaged as a
    `C_c(K, ℝ) →ₚ[ℝ] ℝ` (PositiveLinearMap on compactly-supported
    continuous maps). On compact `K`, this is morally identical to
    `bddPosPartExtPLM φ` — pre-composed with the embedding
    `C_c(K, ℝ) → C(K, ℝ)` (`f.toContinuousMap`). -/
noncomputable def bddPosPartExtPLMcs (φ : C(K, ℝ) →L[ℝ] ℝ) :
    C_c(K, ℝ) →ₚ[ℝ] ℝ where
  toFun f := bddPosPartExt φ f.toContinuousMap
  map_add' f g := by
    change bddPosPartExt φ (f + g).toContinuousMap =
           bddPosPartExt φ f.toContinuousMap +
             bddPosPartExt φ g.toContinuousMap
    have h_add : (f + g).toContinuousMap =
                 f.toContinuousMap + g.toContinuousMap := by
      ext x; rfl
    rw [h_add, bddPosPartExt_add φ]
  map_smul' c f := by
    change bddPosPartExt φ (c • f).toContinuousMap =
           c • bddPosPartExt φ f.toContinuousMap
    have h_smul : (c • f).toContinuousMap = c • f.toContinuousMap := by
      ext x; rfl
    rw [h_smul, bddPosPartExt_smul]
    rfl
  monotone' f g hfg := by
    apply bddPosPartExtCLM_mono φ
    intro x
    -- C_c partialOrder is via PartialOrder.lift (⇑); hfg gives pointwise.
    exact hfg x

/-- The negative-part extended functional on `C_c(K, ℝ)`. Same shape
    as `bddPosPartExtPLMcs` but with the negative-part CLM. -/
noncomputable def bddNegPartExtPLMcs (φ : C(K, ℝ) →L[ℝ] ℝ) :
    C_c(K, ℝ) →ₚ[ℝ] ℝ where
  toFun f := bddNegPartExtCLM φ f.toContinuousMap
  map_add' f g := by
    change bddNegPartExtCLM φ (f + g).toContinuousMap =
           bddNegPartExtCLM φ f.toContinuousMap +
             bddNegPartExtCLM φ g.toContinuousMap
    have h_add : (f + g).toContinuousMap =
                 f.toContinuousMap + g.toContinuousMap := by
      ext x; rfl
    rw [h_add, map_add]
  map_smul' c f := by
    change bddNegPartExtCLM φ (c • f).toContinuousMap =
           c • bddNegPartExtCLM φ f.toContinuousMap
    have h_smul : (c • f).toContinuousMap = c • f.toContinuousMap := by
      ext x; rfl
    rw [h_smul, map_smul]
  monotone' f g hfg := by
    apply bddNegPartExtCLM_mono φ
    intro x
    exact hfg x

/-! ### Apply `RealRMK.rieszMeasure` to obtain `μ⁺, μ⁻`

We apply Mathlib's positive Riesz–Markov–Kakutani to each piece of
the Hahn-Jordan-of-functional decomposition to obtain the two
positive Borel measures.
-/

variable [LocallyCompactSpace K]

/-- The positive part of the signed measure represented by `φ`:
    `μ⁺ := RealRMK.rieszMeasure (bddPosPartExtPLMcs φ)`. -/
noncomputable def signedRieszPosMeasure
    (φ : C(K, ℝ) →L[ℝ] ℝ) : MeasureTheory.Measure K :=
  RealRMK.rieszMeasure (bddPosPartExtPLMcs φ)

/-- The negative part of the signed measure represented by `φ`:
    `μ⁻ := RealRMK.rieszMeasure (bddNegPartExtPLMcs φ)`. -/
noncomputable def signedRieszNegMeasure
    (φ : C(K, ℝ) →L[ℝ] ℝ) : MeasureTheory.Measure K :=
  RealRMK.rieszMeasure (bddNegPartExtPLMcs φ)

/-- On compact `K`, `signedRieszPosMeasure φ` is a finite measure.
    Inherited from Mathlib's
    `instance [CompactSpace X] : IsFiniteMeasure (RealRMK.rieszMeasure Λ)`. -/
instance signedRieszPosMeasure_isFiniteMeasure
    (φ : C(K, ℝ) →L[ℝ] ℝ) :
    IsFiniteMeasure (signedRieszPosMeasure φ) := by
  unfold signedRieszPosMeasure
  infer_instance

/-- On compact `K`, `signedRieszNegMeasure φ` is a finite measure. -/
instance signedRieszNegMeasure_isFiniteMeasure
    (φ : C(K, ℝ) →L[ℝ] ℝ) :
    IsFiniteMeasure (signedRieszNegMeasure φ) := by
  unfold signedRieszNegMeasure
  infer_instance

/-- The signed measure represented by `φ`:
    `μ := (μ⁺).toSignedMeasure - (μ⁻).toSignedMeasure`.

    Both `μ⁺` and `μ⁻` are finite on compact `K` (instance lifted
    from Mathlib's `RealRMK.rieszMeasure` finiteness). -/
noncomputable def signedRieszMeasure
    (φ : C(K, ℝ) →L[ℝ] ℝ) : SignedMeasure K :=
  (signedRieszPosMeasure φ).toSignedMeasure
    - (signedRieszNegMeasure φ).toSignedMeasure

/-- **Integral pairing for the positive part:** for any continuous
    `f : C(K, ℝ)` on compact `K`,
    `∫ x, f x ∂μ⁺ = bddPosPartExt φ f`.

    Proof: lift `f` through the `continuousMapEquiv : C(K, ℝ) ≃
    C_c(K, ℝ)` (compact K), apply `RealRMK.integral_rieszMeasure`
    to the C_c version, and unfold via `bddPosPartExtPLMcs_apply`-
    style identity. -/
lemma signedRieszPosMeasure_integral
    (φ : C(K, ℝ) →L[ℝ] ℝ) (f : C(K, ℝ)) :
    ∫ x, f x ∂(signedRieszPosMeasure φ) = bddPosPartExt φ f := by
  unfold signedRieszPosMeasure
  -- Apply RealRMK.integral_rieszMeasure to f viewed as C_c.
  -- The C_c version of f has the same underlying function as f, so
  -- the integrals coincide and `convert` closes definitionally.
  convert RealRMK.integral_rieszMeasure
            (bddPosPartExtPLMcs φ)
            (CompactlySupportedContinuousMap.continuousMapEquiv f) using 2 <;> rfl

/-- **Integral pairing for the negative part:** for any `f : C(K, ℝ)`,
    `∫ x, f x ∂μ⁻ = bddNegPartExtCLM φ f`. Same proof shape as
    `signedRieszPosMeasure_integral`. -/
lemma signedRieszNegMeasure_integral
    (φ : C(K, ℝ) →L[ℝ] ℝ) (f : C(K, ℝ)) :
    ∫ x, f x ∂(signedRieszNegMeasure φ) = bddNegPartExtCLM φ f := by
  unfold signedRieszNegMeasure
  convert RealRMK.integral_rieszMeasure
            (bddNegPartExtPLMcs φ)
            (CompactlySupportedContinuousMap.continuousMapEquiv f) using 2 <;> rfl

/-! ### Final assembly: signed Riesz representation

We assemble the existing infrastructure into the headline theorem.

The bridge is the algebraic identity
`∫ f d(μ - ν) - ∫ f d(ν - μ) = ∫ f dμ - ∫ f dν`
for finite measures `μ, ν` and integrable `f`. Combined with
Mathlib's `Measure.toJordanDecomposition_toSignedMeasure_sub`
(the canonical Jordan decomposition of `μ.toSignedMeasure -
ν.toSignedMeasure` is `(μ - ν, ν - μ)` as measure-differences),
this lets us route the existing `signedRiesz{Pos,Neg}Measure_integral`
identities through to the Jordan-decomposition form required by the
representation theorem.
-/

/-- **Helper: integration commutes with measure subtraction up to swap.**
    For two finite measures `μ, ν` on a measurable space and an integrable
    function `f`,
    `∫ f d(μ - ν) - ∫ f d(ν - μ) = ∫ f dμ - ∫ f dν`.

    Proof: the measure identity `(μ - ν) + ν = μ + (ν - μ)` holds
    (via `Measure.sub_toSignedMeasure_eq_toSignedMeasure_sub` and
    `Measure.toSignedMeasure_eq_toSignedMeasure_iff`); take Bochner
    integrals on both sides via `MeasureTheory.integral_add_measure`
    and rearrange. -/
private lemma integral_sub_measure_swap {α : Type*} [MeasurableSpace α]
    {μ ν : Measure α} [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    {f : α → ℝ} (hμ : Integrable f μ) (hν : Integrable f ν) :
    ∫ x, f x ∂(μ - ν) - ∫ x, f x ∂(ν - μ) = ∫ x, f x ∂μ - ∫ x, f x ∂ν := by
  -- Step 1: measure identity (μ - ν) + ν = μ + (ν - μ).
  have h_meas_id : (μ - ν) + ν = μ + (ν - μ) := by
    rw [← Measure.toSignedMeasure_eq_toSignedMeasure_iff]
    rw [Measure.toSignedMeasure_add, Measure.toSignedMeasure_add]
    exact ((sub_eq_sub_iff_add_eq_add).mp
      Measure.sub_toSignedMeasure_eq_toSignedMeasure_sub).symm
  -- Step 2: integrability against the difference measures.
  have hμ_sub : Integrable f (μ - ν) := hμ.mono_measure Measure.sub_le
  have hν_sub : Integrable f (ν - μ) := hν.mono_measure Measure.sub_le
  -- Step 3: integrate both sides of the measure identity.
  have h_int_id : ∫ x, f x ∂((μ - ν) + ν) = ∫ x, f x ∂(μ + (ν - μ)) := by
    rw [h_meas_id]
  rw [MeasureTheory.integral_add_measure hμ_sub hν,
      MeasureTheory.integral_add_measure hμ hν_sub] at h_int_id
  linarith

/-- **Signed Riesz representation theorem (existence side).**

    For any bounded linear functional `φ : C(K, ℝ) →L[ℝ] ℝ` on the
    space of continuous functions on a compact Hausdorff space `K`,
    `signedRieszMeasure φ` is a finite signed Borel measure that
    represents `φ` as the integral against its canonical Jordan
    decomposition.

    Proof: combine `phi_eq_bddPosPartExtCLM_sub_bddNegPartExtCLM`
    (the φ = φ⁺ - φ⁻ functional decomposition),
    `signedRiesz{Pos,Neg}Measure_integral` (the per-part integral
    pairings), `Measure.toJordanDecomposition_toSignedMeasure_sub`
    (Mathlib's canonical Jordan decomposition of the toSignedMeasure
    difference), and the helper `integral_sub_measure_swap`. -/
theorem signed_riesz_representation_exists
    (φ : C(K, ℝ) →L[ℝ] ℝ) (f : C(K, ℝ)) :
    φ f = ∫ x, f x ∂((signedRieszMeasure φ).toJordanDecomposition.posPart)
            - ∫ x, f x ∂((signedRieszMeasure φ).toJordanDecomposition.negPart) := by
  -- φ f = bddPosPartExtCLM φ f - bddNegPartExtCLM φ f.
  have h_phi_decomp : φ f = bddPosPartExtCLM φ f - bddNegPartExtCLM φ f := by
    conv_lhs => rw [phi_eq_bddPosPartExtCLM_sub_bddNegPartExtCLM φ]
    rfl
  -- Translate via signedRiesz integral lemmas.
  rw [h_phi_decomp, bddPosPartExtCLM_apply,
      ← signedRieszPosMeasure_integral φ f, ← signedRieszNegMeasure_integral φ f]
  -- Goal: ∫ f dμ⁺ - ∫ f dμ⁻
  --       = ∫ f d(signedRieszMeasure.toJordan.pos) - ∫ f d(...negPart)
  -- Identify the Jordan parts as μ⁺ - μ⁻ and μ⁻ - μ⁺ (Mathlib).
  have h_int_pos : Integrable (fun x => f x) (signedRieszPosMeasure φ) :=
    BoundedContinuousFunction.integrable _ (BoundedContinuousFunction.mkOfCompact f)
  have h_int_neg : Integrable (fun x => f x) (signedRieszNegMeasure φ) :=
    BoundedContinuousFunction.integrable _ (BoundedContinuousFunction.mkOfCompact f)
  unfold signedRieszMeasure
  rw [Measure.toJordanDecomposition_toSignedMeasure_sub,
      Measure.jordanDecompositionOfToSignedMeasureSub_posPart,
      Measure.jordanDecompositionOfToSignedMeasureSub_negPart]
  exact (integral_sub_measure_swap h_int_pos h_int_neg).symm

/-- **Signed Riesz representation theorem.**

    For any bounded linear functional `φ : C(K, ℝ) →L[ℝ] ℝ` on the
    space of continuous functions on a compact pseudo-metrizable
    Hausdorff space `K`, there exists a unique finite signed Borel
    measure `μ` on `K` such that `φ f = ∫ f dμ⁺ - ∫ f dμ⁻` for every
    `f ∈ C(K, ℝ)`, where `(μ⁺, μ⁻)` is `μ`'s canonical Jordan
    decomposition.

    Existence is `signedRieszMeasure φ` (the in-house construction)
    and is established by `signed_riesz_representation_exists`.

    Uniqueness uses Mathlib's
    `Measure.ext_of_integral_eq_on_compactlySupported`: any two
    `Regular` measures with the same integrals against `C_c(K, ℝ)`
    are equal. Under `[PseudoMetrizableSpace K]` plus the existing
    compact + Borel hypotheses, every finite measure is
    automatically `Regular` (Mathlib instance
    `Regular.of_sigmaCompactSpace_of_isLocallyFiniteMeasure`). The
    bridge `C(K, ℝ) ≃ C_c(K, ℝ)` (compact `K`,
    `CompactlySupportedContinuousMap.continuousMapEquiv`) lets us
    transfer integral equalities between the two function spaces. -/
theorem signed_riesz_representation
    [TopologicalSpace.PseudoMetrizableSpace K]
    (φ : C(K, ℝ) →L[ℝ] ℝ) :
    ∃! μ : SignedMeasure K, ∀ f : C(K, ℝ),
      φ f = ∫ x, f x ∂(μ.toJordanDecomposition.posPart)
              - ∫ x, f x ∂(μ.toJordanDecomposition.negPart) := by
  refine ⟨signedRieszMeasure φ, fun f => signed_riesz_representation_exists φ f, ?_⟩
  intro μ' hμ'
  -- Step 1: integrals against `C(K, ℝ)` agree on `μ'`'s Jordan parts vs. `signedRieszMeasure φ`'s.
  have h_int_eq : ∀ f : C(K, ℝ),
      ∫ x, f x ∂(μ'.toJordanDecomposition.posPart)
        - ∫ x, f x ∂(μ'.toJordanDecomposition.negPart)
      = ∫ x, f x ∂((signedRieszMeasure φ).toJordanDecomposition.posPart)
        - ∫ x, f x ∂((signedRieszMeasure φ).toJordanDecomposition.negPart) := by
    intro f
    rw [← hμ' f, ← signed_riesz_representation_exists φ f]
  -- Step 2: rearrange to: ∫ f d(μ'.pos + SRM.neg) = ∫ f d(μ'.neg + SRM.pos).
  have h_int_add : ∀ f : C(K, ℝ),
      ∫ x, f x ∂(μ'.toJordanDecomposition.posPart
                  + (signedRieszMeasure φ).toJordanDecomposition.negPart)
      = ∫ x, f x ∂(μ'.toJordanDecomposition.negPart
                    + (signedRieszMeasure φ).toJordanDecomposition.posPart) := by
    intro f
    have hf := h_int_eq f
    have h_int_mp : Integrable (fun x => f x) (μ'.toJordanDecomposition.posPart) :=
      BoundedContinuousFunction.integrable _ (BoundedContinuousFunction.mkOfCompact f)
    have h_int_mn : Integrable (fun x => f x) (μ'.toJordanDecomposition.negPart) :=
      BoundedContinuousFunction.integrable _ (BoundedContinuousFunction.mkOfCompact f)
    have h_int_sp : Integrable (fun x => f x)
        ((signedRieszMeasure φ).toJordanDecomposition.posPart) :=
      BoundedContinuousFunction.integrable _ (BoundedContinuousFunction.mkOfCompact f)
    have h_int_sn : Integrable (fun x => f x)
        ((signedRieszMeasure φ).toJordanDecomposition.negPart) :=
      BoundedContinuousFunction.integrable _ (BoundedContinuousFunction.mkOfCompact f)
    rw [MeasureTheory.integral_add_measure h_int_mp h_int_sn,
        MeasureTheory.integral_add_measure h_int_mn h_int_sp]
    linarith
  -- Step 3: bridge to `C_c(K, ℝ)` via `continuousMapEquiv`, then apply
  -- `Measure.ext_of_integral_eq_on_compactlySupported`.
  have h_meas_eq :
      μ'.toJordanDecomposition.posPart
        + (signedRieszMeasure φ).toJordanDecomposition.negPart
      = μ'.toJordanDecomposition.negPart
        + (signedRieszMeasure φ).toJordanDecomposition.posPart := by
    apply MeasureTheory.Measure.ext_of_integral_eq_on_compactlySupported
    intro fc
    -- `fc : C_c(K, ℝ)` corresponds to a `f : C(K, ℝ)` via `continuousMapEquiv.symm`.
    have h := h_int_add (CompactlySupportedContinuousMap.continuousMapEquiv.symm fc)
    -- The underlying functions agree pointwise.
    convert h using 2 <;> rfl
  -- Step 4: convert measure equality into signed-measure equality
  -- and then to `μ' = signedRieszMeasure φ`.
  -- Reformulate as: μ'.pos.toSignedMeasure - μ'.neg.toSignedMeasure
  --              = SRM.pos.toSignedMeasure - SRM.neg.toSignedMeasure
  -- which equals μ'.toJordanDecomposition.toSignedMeasure (= μ') and
  -- (signedRieszMeasure φ).toJordanDecomposition.toSignedMeasure
  -- (= signedRieszMeasure φ) respectively.
  have h_signed :
      μ'.toJordanDecomposition.toSignedMeasure
      = (signedRieszMeasure φ).toJordanDecomposition.toSignedMeasure := by
    -- toSignedMeasure of a Jordan decomp is posPart.toSignedMeasure - negPart.toSignedMeasure.
    change μ'.toJordanDecomposition.posPart.toSignedMeasure
            - μ'.toJordanDecomposition.negPart.toSignedMeasure
          = (signedRieszMeasure φ).toJordanDecomposition.posPart.toSignedMeasure
            - (signedRieszMeasure φ).toJordanDecomposition.negPart.toSignedMeasure
    rw [sub_eq_sub_iff_add_eq_add]
    rw [← Measure.toSignedMeasure_add, ← Measure.toSignedMeasure_add]
    -- h_meas_eq : μ'.pos + SRM.neg = μ'.neg + SRM.pos
    -- Goal:       (μ'.pos + SRM.neg).toSignedMeasure = (SRM.pos + μ'.neg).toSignedMeasure
    -- Chain: h_meas_eq + add_comm to get μ'.pos + SRM.neg = SRM.pos + μ'.neg.
    exact Measure.toSignedMeasure_congr (h_meas_eq.trans (add_comm _ _))
  -- Apply SignedMeasure.toSignedMeasure_toJordanDecomposition:
  -- the SignedMeasure → JordanDecomposition → SignedMeasure round-trip is the identity.
  calc μ' = μ'.toJordanDecomposition.toSignedMeasure :=
        (MeasureTheory.SignedMeasure.toSignedMeasure_toJordanDecomposition μ').symm
    _ = (signedRieszMeasure φ).toJordanDecomposition.toSignedMeasure := h_signed
    _ = signedRieszMeasure φ :=
        MeasureTheory.SignedMeasure.toSignedMeasure_toJordanDecomposition _
  --   5. Uniqueness: standard separation argument (any two signed
  --      Borel measures with the same integrals against C(K, ℝ)
  --      coincide via Riesz uniqueness applied to positive parts).

/-- **Cybenko-friendly corollary: a non-zero bounded functional on
    `C(K, ℝ)` produces a non-zero signed Borel measure (proved).**

    This is the form of signed Riesz used in the Cybenko 1989 universal
    approximation proof: if a bounded functional `φ ≠ 0` vanishes on
    the closure of the span of `{σ(w·x + b) : w ∈ ℝⁿ, b ∈ ℝ}` for
    `σ = ReLU`, then by signed Riesz it corresponds to a non-zero
    signed measure `μ`; combined with the ReLU discriminatory property
    (`CybenkoLemma1.relu_discriminatory_axiom`, a theorem since session
    919), this contradicts the existence of such a `φ`, so the closure is
    all of `C(K, ℝ)`. No Lean file assembles that argument: the project's
    universal approximation theorem is proved by another route (session
    919, `NeuralApproximation.lean`), and nothing outside this file uses
    this corollary.

    Proof: take `μ = signedRieszMeasure φ`. The integral identity holds
    by `signed_riesz_representation_exists`. If `μ = 0` then both Jordan
    parts are zero, so every integral is zero, hence `φ f = 0` for all
    `f`; by `ContinuousLinearMap.ext` this contradicts `hφ : φ ≠ 0`. -/
theorem signed_riesz_nonzero_measure
    (φ : C(K, ℝ) →L[ℝ] ℝ) (hφ : φ ≠ 0) :
    ∃ μ : SignedMeasure K, μ ≠ 0 ∧
      ∀ f : C(K, ℝ),
        φ f = ∫ x, f x ∂(μ.toJordanDecomposition.posPart)
                - ∫ x, f x ∂(μ.toJordanDecomposition.negPart) := by
  refine ⟨signedRieszMeasure φ, ?_, fun f => signed_riesz_representation_exists φ f⟩
  intro h_zero
  apply hφ
  ext f
  have hf := signed_riesz_representation_exists φ f
  rw [h_zero] at hf
  simp [MeasureTheory.SignedMeasure.toJordanDecomposition_zero] at hf
  exact hf.trans (ContinuousLinearMap.zero_apply f).symm

end PhysProof.SignedRiesz

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.SignedRiesz
assert_no_sorry signed_riesz_nonzero_measure
assert_no_sorry signed_riesz_representation
end PhysProof.SignedRiesz
-- ============================================================
