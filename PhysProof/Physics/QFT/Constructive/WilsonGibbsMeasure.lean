/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: wilson_gibbs_measure
label: The Wilson-Gibbs measure, constructed
phase: 4
difficulty: hard
blocks:
blockedBy: wilson_configuration
desc: road-003 U3 — the Wilson-Gibbs measure dμ_β = Z⁻¹·exp(−β·S)·d(product Haar) as a CONSTRUCTED probability measure. The generic engine (any continuous action on a compact probability space): integrability of the Gibbs density by the compactness bound, Z > 0 proved (the density is bounded below by a positive exponential, and the base measure has mass one), the normalized measure via withDensity with gibbsMeasure_isProbability KERNEL-CHECKED — no assumed positivity fields anywhere. Instantiated with the honest Wilson action: plaquettes as oriented edge-4-tuples, the plaquette holonomy as the literal ordered product in SU(N), the trace the REAL Matrix.trace of the coerced matrices (not an assumed trace function), continuity proved through the s888 SU(N) topological-group instance. wilsonGibbs_isProbability closes the unit; the SU(2) 2×2-lattice instance with a genuine plaquette anchors non-degeneracy.
relevance: M1 of the D1 summit ladder is essentially THIS measure: the repo's first interacting (β-weighted) gauge measure, where WilsonLoopExpectation has only ever had assumed fields. M2 (Dobrushin/cluster correlation decay at small β) and the honest restatements of latticeGapSurvivesContinuumLimit_unconditional / uv_stability quantify over exactly these defined objects. Charter Layer 12/13.
diffRationale: Hard by position, medium by execution — the analytic content (Z > 0, normalization) is a compactness argument the s888 bricks made short; the care is in assuming NOTHING (every positivity is proved, the trace is the matrix trace).
ref: META/osforgff-audit-2026-08-26.md; road-2026-08-26-003 U3; docs/STRATEGY.md § Summit reframe (M1); WilsonConfiguration.lean
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-26
---
# The Wilson–Gibbs measure, constructed

`dμ_β = Z⁻¹ · exp(−β·S_Wilson) · d(∏ Haar)` — the finite-lattice gauge
measure the D1 summit is priced on, built with nothing assumed:

* **the generic engine** — for ANY continuous action on a compact
  probability space: the Gibbs density is integrable (compactness bound),
  the partition function is strictly positive (the density is bounded
  below by `exp(−|β|·M) > 0` and the base measure has mass one), and the
  normalized `withDensity` measure is a probability measure — all theorems;
* **the honest Wilson action** — plaquettes as oriented edge-4-tuples,
  the plaquette holonomy the literal ordered product in `SU(N)`, and the
  trace the real `Matrix.trace` of the coerced matrices (the s726-era
  `wilsonAction` over an abstract `tr : G → ℂ` assumed its trace; this one
  does not).
-/

import PhysProof.Physics.QFT.Constructive.WilsonConfiguration
import Mathlib.MeasureTheory.Function.L1Space.Integrable
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace WilsonGibbs

open MeasureTheory WilsonConfiguration Matrix

/-! ## The generic Gibbs engine -/

section Generic

variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [Nonempty X]
  [MeasurableSpace X] [BorelSpace X]
variable (μ : Measure X) [IsProbabilityMeasure μ]

/-- A continuous function on a compact space is uniformly bounded (with a
nonnegative bound, for downstream convenience). -/
theorem exists_abs_le (S : X → ℝ) (hS : Continuous S) :
    ∃ M : ℝ, 0 ≤ M ∧ ∀ x, |S x| ≤ M := by
  have h1 : IsCompact (Set.range fun x => |S x|) := isCompact_range hS.abs
  obtain ⟨r, hr⟩ := h1.isBounded.subset_closedBall 0
  refine ⟨max r 0, le_max_right _ _, fun x => ?_⟩
  have hx := hr (Set.mem_range_self x)
  rw [Metric.mem_closedBall, Real.dist_eq, sub_zero, abs_abs] at hx
  exact hx.trans (le_max_left _ _)

/-- **The Gibbs density is integrable**: continuous, hence measurable, and
bounded by `exp(|β|·M)` on the compact space against a finite measure. -/
theorem gibbsDensity_integrable (S : X → ℝ) (hS : Continuous S) (β : ℝ) :
    Integrable (fun x => Real.exp (-β * S x)) μ := by
  obtain ⟨M, hM0, hM⟩ := exists_abs_le S hS
  have hc : Continuous fun x => Real.exp (-β * S x) := by fun_prop
  refine Integrable.mono' (integrable_const (Real.exp (|β| * M)))
    hc.aestronglyMeasurable (Filter.Eventually.of_forall fun x => ?_)
  rw [Real.norm_eq_abs, abs_of_pos (Real.exp_pos _)]
  apply Real.exp_le_exp.mpr
  calc -β * S x ≤ |(-β) * S x| := le_abs_self _
    _ = |β| * |S x| := by rw [abs_mul, abs_neg]
    _ ≤ |β| * M := mul_le_mul_of_nonneg_left (hM x) (abs_nonneg β)

/-- **The partition function** `Z(β) = ∫ exp(−β·S) dμ`. -/
noncomputable def partitionZ (S : X → ℝ) (β : ℝ) : ℝ :=
  ∫ x, Real.exp (-β * S x) ∂μ

/-- **`Z > 0`, proved** — the density is bounded below by the strictly
positive constant `exp(−|β|·M)` and the base measure has mass one. This is
the positivity the road's non-degeneracy obligation demands as a theorem,
never a field. -/
theorem partitionZ_pos (S : X → ℝ) (hS : Continuous S) (β : ℝ) :
    0 < partitionZ μ S β := by
  obtain ⟨M, hM0, hM⟩ := exists_abs_le S hS
  have hlow : ∀ x, Real.exp (-(|β| * M)) ≤ Real.exp (-β * S x) := by
    intro x
    apply Real.exp_le_exp.mpr
    have : -β * S x ≥ -|(-β) * S x| := neg_abs_le _
    calc -(|β| * M) ≤ -|(-β) * S x| := by
          rw [abs_mul, abs_neg]
          exact neg_le_neg (mul_le_mul_of_nonneg_left (hM x) (abs_nonneg β))
      _ ≤ -β * S x := this
  have hint := gibbsDensity_integrable μ S hS β
  have hmono : ∫ x, Real.exp (-(|β| * M)) ∂μ ≤ ∫ x, Real.exp (-β * S x) ∂μ :=
    integral_mono (integrable_const _) hint hlow
  rw [integral_const, probReal_univ, one_smul] at hmono
  exact lt_of_lt_of_le (Real.exp_pos _) hmono

/-- **The Gibbs measure**: `Z⁻¹ · exp(−β·S) · dμ`, as a `withDensity`
rescaling. -/
noncomputable def gibbsMeasure (S : X → ℝ) (β : ℝ) : Measure X :=
  (ENNReal.ofReal (partitionZ μ S β))⁻¹ •
    μ.withDensity fun x => ENNReal.ofReal (Real.exp (-β * S x))

/-- **The Gibbs measure is a probability measure** — normalization is a
theorem: the `withDensity` mass is `ofReal Z` (the Bochner/lower-integral
bridge), and `Z > 0` cancels it. -/
theorem gibbsMeasure_isProbability (S : X → ℝ) (hS : Continuous S) (β : ℝ) :
    IsProbabilityMeasure (gibbsMeasure μ S β) := by
  constructor
  have hint := gibbsDensity_integrable μ S hS β
  have hmass : μ.withDensity (fun x => ENNReal.ofReal (Real.exp (-β * S x)))
      Set.univ = ENNReal.ofReal (partitionZ μ S β) := by
    rw [withDensity_apply _ MeasurableSet.univ, setLIntegral_univ]
    exact (ofReal_integral_eq_lintegral_ofReal hint
      (Filter.Eventually.of_forall fun x => (Real.exp_pos _).le)).symm
  rw [gibbsMeasure, Measure.smul_apply, hmass, smul_eq_mul]
  exact ENNReal.inv_mul_cancel
    (ENNReal.ofReal_pos.mpr (partitionZ_pos μ S hS β)).ne'
    ENNReal.ofReal_ne_top

end Generic

/-! ## The honest Wilson action -/

section Wilson

variable {N : ℕ} {E : Type*} [Fintype E]

/-- One oriented edge traversal: the link variable, or its inverse for the
reversed orientation. -/
def edgeFactor (U : ConfigSpace N E) (eb : E × Bool) : GaugeGroup N :=
  if eb.2 then U eb.1 else (U eb.1)⁻¹

-- `Fintype E` is spurious here: continuity of a single edge factor is a
-- fact about the product topology on `E → SU(N)`, which needs no finiteness.
-- Lean includes the section instance in a `theorem` signature because it
-- mentions `E`; `omit` drops it so the lemma also serves the arbitrary-length
-- loops of `LatticeRectangle.lean` (s895).
omit [Fintype E] in
theorem continuous_edgeFactor (eb : E × Bool) :
    Continuous fun U : ConfigSpace N E => edgeFactor U eb := by
  unfold edgeFactor
  by_cases h : eb.2
  · simpa [h] using (continuous_apply eb.1)
  · simpa [h] using (continuous_apply (A := fun _ : E => GaugeGroup N) eb.1).fun_inv

/-- **The plaquette holonomy**: the literal ordered product of the four
oriented edge factors — order written out because `SU(N)` does not
commute. -/
def plaqHolonomy (U : ConfigSpace N E) (p : Fin 4 → E × Bool) : GaugeGroup N :=
  edgeFactor U (p 0) * edgeFactor U (p 1) * edgeFactor U (p 2)
    * edgeFactor U (p 3)

omit [Fintype E] in
theorem continuous_plaqHolonomy (p : Fin 4 → E × Bool) :
    Continuous fun U : ConfigSpace N E => plaqHolonomy U p := by
  unfold plaqHolonomy
  exact (((continuous_edgeFactor (p 0)).mul
    (continuous_edgeFactor (p 1))).mul
    (continuous_edgeFactor (p 2))).mul
    (continuous_edgeFactor (p 3))

/-- **The Wilson action over a finite plaquette family**:
`S(U) = Σ_p (1 − (1/N)·Re tr U_p)` — the trace is the genuine
`Matrix.trace` of the coerced `SU(N)` matrix, not an assumed trace
function (the abstract `wilsonAction` of `LatticeGaugeTheory.lean` takes
`tr : G → ℂ` as data; this one takes nothing). Named `wilsonGibbsAction`
to keep the declaration index collision-free against the two abstract
`wilsonAction`s elsewhere in the tree. -/
noncomputable def wilsonGibbsAction (P : Finset (Fin 4 → E × Bool))
    (U : ConfigSpace N E) : ℝ :=
  ∑ p ∈ P, (1 - (1 / (N : ℝ))
    * ((plaqHolonomy U p : Matrix (Fin N) (Fin N) ℂ).trace).re)

omit [Fintype E] in
theorem continuous_wilsonGibbsAction (P : Finset (Fin 4 → E × Bool)) :
    Continuous (wilsonGibbsAction (N := N) (E := E) P) := by
  unfold wilsonGibbsAction
  refine continuous_finsetSum _ fun p _ => ?_
  refine Continuous.sub continuous_const (Continuous.mul continuous_const ?_)
  exact Complex.continuous_re.comp
    ((continuous_subtype_val.comp (continuous_plaqHolonomy p)).matrix_trace)

/-- **The Wilson–Gibbs measure**, instantiated: the generic Gibbs engine on
the configuration space at the Wilson action. -/
noncomputable def wilsonGibbs (P : Finset (Fin 4 → E × Bool)) (β : ℝ) :
    Measure (ConfigSpace N E) :=
  gibbsMeasure (configMeasure N E) (wilsonGibbsAction P) β

/-- **The Wilson–Gibbs measure is a probability measure** — the unit's
verify criterion, kernel-checked, with no assumed positivity anywhere in
its closure. -/
theorem wilsonGibbs_isProbability (P : Finset (Fin 4 → E × Bool)) (β : ℝ) :
    IsProbabilityMeasure (wilsonGibbs (N := N) (E := E) P β) :=
  gibbsMeasure_isProbability _ _ (continuous_wilsonGibbsAction P) β

/-- The Wilson partition function is strictly positive — exported at the
Wilson instance. -/
theorem wilsonPartitionZ_pos (P : Finset (Fin 4 → E × Bool)) (β : ℝ) :
    0 < partitionZ (configMeasure N E) (wilsonGibbsAction (N := N) P) β :=
  partitionZ_pos _ _ (continuous_wilsonGibbsAction P) β

/-! ## The SU(2) 2×2-lattice anchor -/

/-- A genuine plaquette on the 8-edge 2×2 periodic lattice: four distinct
edges, two traversed forward and two backward. -/
def anchorPlaquette : Fin 4 → Fin 8 × Bool :=
  ![((0 : Fin 8), true), ((1 : Fin 8), true),
    ((2 : Fin 8), false), ((3 : Fin 8), false)]

/-- **The anchor**: the Wilson–Gibbs measure of the 2×2 `SU(2)` lattice with
a genuine plaquette, at any coupling, is a probability measure — the road's
computable non-degeneracy obligation, fully instantiated. -/
theorem su2_wilsonGibbs_anchor (β : ℝ) :
    IsProbabilityMeasure
      (wilsonGibbs (N := 2) (E := Fin 8) {anchorPlaquette} β) :=
  wilsonGibbs_isProbability {anchorPlaquette} β

end Wilson

-- Type-check verification (Core Principle 6)
#check @exists_abs_le
#check @gibbsDensity_integrable
#check @partitionZ
#check @partitionZ_pos
#check @gibbsMeasure
#check @gibbsMeasure_isProbability
#check @wilsonGibbsAction
#check @wilsonGibbs
#check @wilsonGibbs_isProbability
#check @su2_wilsonGibbs_anchor

end WilsonGibbs
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.WilsonGibbs
assert_no_sorry gibbsDensity_integrable
assert_no_sorry partitionZ_pos
assert_no_sorry gibbsMeasure_isProbability
assert_no_sorry continuous_wilsonGibbsAction
assert_no_sorry wilsonGibbs_isProbability
assert_no_sorry su2_wilsonGibbs_anchor
end PhysProof.WilsonGibbs
-- ============================================================

-- ============================================================
-- Pure-kernel guards: the whole construction — engine, action, instance,
-- anchor — carries no project axiom, no sorry, no native_decide.
namespace PhysProof.WilsonGibbs
assert_pure_kernel gibbsDensity_integrable
assert_pure_kernel partitionZ_pos
assert_pure_kernel gibbsMeasure_isProbability
assert_pure_kernel continuous_wilsonGibbsAction
assert_pure_kernel wilsonGibbs_isProbability
assert_pure_kernel su2_wilsonGibbs_anchor
end PhysProof.WilsonGibbs
-- ============================================================
