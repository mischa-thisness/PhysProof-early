/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: wilson_plaquette_bounds
label: The Wilson plaquette action lies in [0,2] and its weight factorises
phase: 4
difficulty: medium
blocks:
blockedBy: wilson_gibbs_measure, plaquette_expectation
desc: road-2026-10-07-001 U2, the trace half only. The per-plaquette Wilson action contribution plaqAction p U = 1 - (1/N) Re tr U_p of the constructed Wilson-Gibbs action is PROVED to lie in [0,2] for every N, every edge type (finiteness not used), every oriented edge-4-tuple and every configuration (the trace is the genuine Matrix.trace of the SU(N) holonomy, bounded through the s888 unitarity entry bound; nothing assumed). wilsonGibbsAction is literally the sum of these contributions, so the Gibbs density exp(-beta S) of wilsonGibbs, in exactly the sign convention gibbsMeasure uses, factorises as exp(-2 beta)^|P| times the product over plaquettes of (1 + activity), and wilsonGibbs (finite edge type) is restated with that density. For beta >= 0 the U1 scalar estimates apply to every actual plaquette: activity >= 0, 0 <= activation probability <= 1 - exp(-2 beta) <= 2 beta. The SU(2) 2x2-lattice anchor attains BOTH ends of [0,2] (identity configuration: action 0, activation probability exactly 1 - exp(-2 beta); center flip: action 2, activity 0), so the [0,2] bound and the 1 - exp(-2β) bound are attained there (1 - exp(-2β) ≤ 2β is strict for β > 0) and the instance is not degenerate. NOT here: the plaquette adjacency graph, any degree bound, a joint link/activation measure, conditional domination, or any correlation-decay statement.
relevance: Turns the U1 scalar activation estimates, stated for an abstract s in [0,2], into estimates for the actual Wilson-Gibbs density. U3 (the joint measure) sums exactly the product factorisation proved here over activated-plaquette subsets.
diffRationale: Medium by position, short by execution: the trace bound was already a theorem (abs_re_trace_le, re-used here without the unused Fintype binder of abs_plaqObservable_le_one), and the factorisation is exp of a finite sum.
ref: road-2026-10-07-001 U2; docs/M2-PERCOLATION-COMPARISON.md item 1; WilsonGibbsMeasure.lean; PlaquetteExpectation.lean; ActivatedPlaquette.lean
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-10-11
---
# The Wilson plaquette action and its activated-plaquette factorisation

Road `road-2026-10-07-001`, unit U2, **the trace half only**
(`docs/M2-PERCOLATION-COMPARISON.md`, build item 1).

What is proved, for every `N : ℕ`, every edge type `E`, every oriented
plaquette `p : Fin 4 → E × Bool` and every configuration `U`:

* `plaqAction p U := 1 - plaqObservable p U = 1 - (1/N)·Re tr U_p`
  satisfies `0 ≤ plaqAction p U ≤ 2` (`plaqAction_nonneg`,
  `plaqAction_le_two`), from the normalized trace bound
  `-1 ≤ (1/N)·Re tr U_p ≤ 1` (`plaqObservable_le_one`,
  `neg_one_le_plaqObservable`). At `N = 0` the matrices are empty, the
  normalized trace is `0` and the action is exactly `1`
  (`plaqAction_N_zero`), inside the interval.
* `wilsonGibbsAction P U = Σ_{p∈P} plaqAction p U` (definitional).
* The Gibbs density used by `gibbsMeasure` is `exp(-β·S)` (with the minus
  sign, at the real coupling `β`); for **every real** `β`,
  `exp(-β·S_P(U)) = exp(-2β)^|P| · Π_{p∈P} (1 + activity β (plaqAction p U))`
  (`exp_neg_wilsonGibbsAction_eq_prod`), and `wilsonGibbs P β` is restated
  with that density for finite `E` (`wilsonGibbs_eq_activatedDensity`),
  together with the
  matching partition function (`wilsonPartitionZ_eq_activated`) and the
  purely algebraic expansion of the product over subsets of `P`
  (`exp_neg_wilsonGibbsAction_eq_sum_powerset`).
* For `0 ≤ β`: `0 ≤ activity β (plaqAction p U)`,
  `0 ≤ activationProbability β (plaqAction p U)`, and
  `activationProbability β (plaqAction p U) ≤ 1 - exp(-2β) ≤ 2β`.
* On the `SU(2)` anchor (the 8-edge `Fin 8` model of `WilsonGibbsMeasure`; it carries no lattice geometry) both endpoints of `[0,2]` are attained
  (`su2_anchor_plaqAction_one`, `su2_anchor_plaqAction_centerFlip`): the
  activation probability equals `1 - exp(-2β)` at the identity and the
  activity is `0` at the center flip (`su2_anchor_activation_extremes`), so
  the uniform bound is attained there and the action is not constant
  (the activity differs between the two configurations only when `β ≠ 0`).

What is **not** proved here: the plaquette adjacency graph of a concrete
`ℤ⁴` box or torus, any degree bound for it, a joint link/activation
measure or its marginal, any conditional activation domination, and any
covariance or correlation-decay estimate. No degree is assumed anywhere in
this file. The subset expansion is an identity of real numbers, not a
probability measure.
-/

import PhysProof.Physics.QFT.Constructive.PlaquetteExpectation
import PhysProof.Physics.QFT.Constructive.HaarPointExpectation
import PhysProof.Physics.QFT.Constructive.ActivatedPlaquette
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace WilsonGibbs

open MeasureTheory WilsonConfiguration Matrix ActivatedPlaquette

section Bounds

variable {N : ℕ} {E : Type*}

/-! ## The normalized trace lies in `[-1,1]` -/

/-- **The normalized trace bound** `|(1/N)·Re tr U_p| ≤ 1`, for every `N`
and every edge type. This is `abs_plaqObservable_le_one` of
`PlaquetteExpectation.lean` re-proved from the same trace bound
`abs_re_trace_le`, without the `[Fintype E]` binder that the earlier
statement carries but does not use. At `N = 0` the trace of the empty
matrix is `0`. -/
theorem abs_plaqObservable_le_one_general (p : Fin 4 → E × Bool)
    (U : ConfigSpace N E) : |plaqObservable (N := N) p U| ≤ 1 := by
  unfold plaqObservable
  rcases Nat.eq_zero_or_pos N with hN | hN
  · subst hN; simp
  · have hN' : (0 : ℝ) < (N : ℝ) := by exact_mod_cast hN
    rw [abs_mul, abs_of_pos (show (0 : ℝ) < 1 / (N : ℝ) by positivity)]
    calc 1 / (N : ℝ) * |((plaqHolonomy U p :
            Matrix (Fin N) (Fin N) ℂ).trace).re|
        ≤ 1 / (N : ℝ) * (N : ℝ) := by
          have := abs_re_trace_le (plaqHolonomy U p)
          gcongr
      _ = 1 := by field_simp

/-- **Upper half of the normalized trace bound**: `(1/N)·Re tr U_p ≤ 1`,
for every `N`. -/
theorem plaqObservable_le_one (p : Fin 4 → E × Bool) (U : ConfigSpace N E) :
    plaqObservable (N := N) p U ≤ 1 :=
  (abs_le.mp (abs_plaqObservable_le_one_general p U)).2

/-- **Lower half of the normalized trace bound**: `-1 ≤ (1/N)·Re tr U_p`,
for every `N`. -/
theorem neg_one_le_plaqObservable (p : Fin 4 → E × Bool)
    (U : ConfigSpace N E) :
    -1 ≤ plaqObservable (N := N) p U :=
  (abs_le.mp (abs_plaqObservable_le_one_general p U)).1

/-! ## The per-plaquette action contribution lies in `[0,2]` -/

/-- **The per-plaquette Wilson action contribution**
`s_p(U) = 1 - (1/N)·Re tr U_p`, with `U_p` the ordered holonomy of the
oriented edge-4-tuple `p` and the trace the genuine `Matrix.trace`. -/
noncomputable def plaqAction (p : Fin 4 → E × Bool) (U : ConfigSpace N E) :
    ℝ :=
  1 - plaqObservable (N := N) p U

/-- The contribution unfolded to the matrix trace of the holonomy. -/
theorem plaqAction_eq_trace (p : Fin 4 → E × Bool) (U : ConfigSpace N E) :
    plaqAction (N := N) p U
      = 1 - (1 / (N : ℝ))
          * ((plaqHolonomy U p : Matrix (Fin N) (Fin N) ℂ).trace).re :=
  rfl

/-- **`0 ≤ s_p(U)`**, for every `N`, plaquette and configuration. -/
theorem plaqAction_nonneg (p : Fin 4 → E × Bool) (U : ConfigSpace N E) :
    0 ≤ plaqAction (N := N) p U := by
  unfold plaqAction
  linarith [plaqObservable_le_one (N := N) p U]

/-- **`s_p(U) ≤ 2`**, for every `N`, plaquette and configuration. -/
theorem plaqAction_le_two (p : Fin 4 → E × Bool) (U : ConfigSpace N E) :
    plaqAction (N := N) p U ≤ 2 := by
  unfold plaqAction
  linarith [neg_one_le_plaqObservable (N := N) p U]

/-- At `N = 0` (empty matrices, trace `0`) every contribution is exactly
`1`; the `[0,2]` bounds above cover this case without a positivity
hypothesis on `N`. -/
theorem plaqAction_N_zero (p : Fin 4 → E × Bool) (U : ConfigSpace 0 E) :
    plaqAction (N := 0) p U = 1 := by
  simp [plaqAction, plaqObservable]

/-- The per-plaquette contribution is continuous in the configuration. -/
theorem continuous_plaqAction (p : Fin 4 → E × Bool) :
    Continuous (plaqAction (N := N) (E := E) p) :=
  continuous_const.sub (continuous_const.mul (Complex.continuous_re.comp
    ((continuous_subtype_val.comp (continuous_plaqHolonomy p)).matrix_trace)))

/-! ## The Wilson action is the sum of the contributions -/

/-- **The Wilson–Gibbs action is the sum of the per-plaquette
contributions** — definitionally, over the same plaquette family. -/
theorem wilsonGibbsAction_eq_sum_plaqAction (P : Finset (Fin 4 → E × Bool))
    (U : ConfigSpace N E) :
    wilsonGibbsAction P U = ∑ p ∈ P, plaqAction (N := N) p U :=
  rfl

/-- The Wilson–Gibbs action is nonnegative. -/
theorem wilsonGibbsAction_nonneg (P : Finset (Fin 4 → E × Bool))
    (U : ConfigSpace N E) :
    0 ≤ wilsonGibbsAction (N := N) P U := by
  rw [wilsonGibbsAction_eq_sum_plaqAction]
  exact Finset.sum_nonneg fun p _ => plaqAction_nonneg p U

/-- The Wilson–Gibbs action is at most `2·|P|`. -/
theorem wilsonGibbsAction_le_two_mul_card (P : Finset (Fin 4 → E × Bool))
    (U : ConfigSpace N E) :
    wilsonGibbsAction (N := N) P U ≤ 2 * (P.card : ℝ) := by
  rw [wilsonGibbsAction_eq_sum_plaqAction]
  calc ∑ p ∈ P, plaqAction (N := N) p U ≤ ∑ _p ∈ P, (2 : ℝ) :=
        Finset.sum_le_sum fun p _ => plaqAction_le_two p U
    _ = 2 * (P.card : ℝ) := by rw [Finset.sum_const, nsmul_eq_mul, mul_comm]

/-! ## The weight factorisation on the actual Gibbs density

`gibbsMeasure μ S β` has density `ENNReal.ofReal (Real.exp (-β * S x))`
against `μ` (see `WilsonGibbsMeasure.lean`), so the Wilson–Gibbs weight of a
configuration is `exp(-β·S_P(U))`: minus sign, coupling `β` multiplying the
action. The factorisation below is stated for exactly that expression. -/

/-- **The weight factorisation**: for every real `β`,
`exp(-β·S_P(U)) = exp(-2β)^|P| · Π_{p∈P} (1 + activity β (s_p(U)))`.
No sign condition on `β` is needed for the identity. -/
theorem exp_neg_wilsonGibbsAction_eq_prod (P : Finset (Fin 4 → E × Bool))
    (β : ℝ) (U : ConfigSpace N E) :
    Real.exp (-β * wilsonGibbsAction (N := N) P U)
      = Real.exp (-2 * β) ^ P.card
          * ∏ p ∈ P, (1 + activity β (plaqAction (N := N) p U)) := by
  rw [wilsonGibbsAction_eq_sum_plaqAction, Finset.mul_sum, Real.exp_sum,
    Finset.prod_congr rfl fun p _ => weight_split β (plaqAction (N := N) p U),
    Finset.prod_mul_distrib, Finset.prod_const]

/-- **The subset expansion** of the factorised weight: the product of
`(1 + activity)` over `P` is the sum over subsets `A ⊆ P` of the product
of the activities over `A`. This is an identity of real numbers; it is not
a joint probability measure (that is unit U3). -/
theorem exp_neg_wilsonGibbsAction_eq_sum_powerset
    (P : Finset (Fin 4 → E × Bool)) (β : ℝ) (U : ConfigSpace N E) :
    Real.exp (-β * wilsonGibbsAction (N := N) P U)
      = Real.exp (-2 * β) ^ P.card
          * ∑ A ∈ P.powerset, ∏ p ∈ A, activity β (plaqAction (N := N) p U) := by
  rw [exp_neg_wilsonGibbsAction_eq_prod, Finset.prod_one_add]

/-- **The Wilson–Gibbs measure with the factorised density**: the
constructed measure `wilsonGibbs P β` is `Z⁻¹` times the product Haar
measure weighted by `exp(-2β)^|P| · Π_{p∈P} (1 + activity β (s_p(U)))`,
for every real `β`. `Z` is the same partition function as in the
definition. -/
theorem wilsonGibbs_eq_activatedDensity [Fintype E] (P : Finset (Fin 4 → E × Bool))
    (β : ℝ) :
    wilsonGibbs (N := N) (E := E) P β
      = (ENNReal.ofReal
            (partitionZ (configMeasure N E) (wilsonGibbsAction (N := N) P) β))⁻¹
          • (configMeasure N E).withDensity fun U =>
              ENNReal.ofReal (Real.exp (-2 * β) ^ P.card
                * ∏ p ∈ P, (1 + activity β (plaqAction (N := N) p U))) := by
  unfold wilsonGibbs gibbsMeasure
  simp_rw [exp_neg_wilsonGibbsAction_eq_prod]

/-- **The Wilson partition function, factorised**:
`Z(β) = exp(-2β)^|P| · ∫ Π_{p∈P} (1 + activity β (s_p(U))) d(Haar)`,
for every real `β`. -/
theorem wilsonPartitionZ_eq_activated [Fintype E] (P : Finset (Fin 4 → E × Bool))
    (β : ℝ) :
    partitionZ (configMeasure N E) (wilsonGibbsAction (N := N) P) β
      = Real.exp (-2 * β) ^ P.card
          * ∫ U, ∏ p ∈ P, (1 + activity β (plaqAction (N := N) p U))
              ∂(configMeasure N E) := by
  unfold partitionZ
  simp_rw [exp_neg_wilsonGibbsAction_eq_prod]
  exact integral_const_mul _ _

/-! ## The scalar activation estimates on the actual plaquettes (`β ≥ 0`) -/

/-- For `0 ≤ β`, the activity of every actual plaquette is nonnegative. -/
theorem activity_plaqAction_nonneg {β : ℝ} (hβ : 0 ≤ β)
    (p : Fin 4 → E × Bool) (U : ConfigSpace N E) :
    0 ≤ activity β (plaqAction (N := N) p U) :=
  activity_nonneg hβ (plaqAction_le_two p U)

/-- For `0 ≤ β`, the activation probability of every actual plaquette is
nonnegative. -/
theorem activationProbability_plaqAction_nonneg {β : ℝ} (hβ : 0 ≤ β)
    (p : Fin 4 → E × Bool) (U : ConfigSpace N E) :
    0 ≤ activationProbability β (plaqAction (N := N) p U) :=
  activationProbability_nonneg hβ (plaqAction_le_two p U)

/-- For `0 ≤ β`, the activation probability of every actual plaquette is
at most the uniform value `1 - exp(-2β)`. -/
theorem activationProbability_plaqAction_le_uniform {β : ℝ} (hβ : 0 ≤ β)
    (p : Fin 4 → E × Bool) (U : ConfigSpace N E) :
    activationProbability β (plaqAction (N := N) p U)
      ≤ 1 - Real.exp (-2 * β) :=
  activationProbability_le_uniform hβ (plaqAction_nonneg p U)

/-- For `0 ≤ β`, the activation probability of every actual plaquette is
at most `2β`. -/
theorem activationProbability_plaqAction_le_two_mul {β : ℝ} (hβ : 0 ≤ β)
    (p : Fin 4 → E × Bool) (U : ConfigSpace N E) :
    activationProbability β (plaqAction (N := N) p U) ≤ 2 * β :=
  (activationProbability_plaqAction_le_uniform hβ p U).trans
    (uniformActivation_le_two_mul β)

/-- The activation probability of every actual plaquette is strictly below
`1`, for every real `β`. -/
theorem activationProbability_plaqAction_lt_one (β : ℝ)
    (p : Fin 4 → E × Bool) (U : ConfigSpace N E) :
    activationProbability β (plaqAction (N := N) p U) < 1 := by
  unfold activationProbability
  linarith [Real.exp_pos (-β * (2 - plaqAction (N := N) p U))]

/-- **The combined estimate**, for `0 ≤ β` and every actual plaquette:
`0 ≤ f`, `0 ≤ p`, `p ≤ 1 - exp(-2β)` and `1 - exp(-2β) ≤ 2β`, where
`f = activity β (s_p(U))` and `p = activationProbability β (s_p(U))`. -/
theorem plaqAction_activation_bounds {β : ℝ} (hβ : 0 ≤ β)
    (p : Fin 4 → E × Bool) (U : ConfigSpace N E) :
    0 ≤ activity β (plaqAction (N := N) p U)
      ∧ 0 ≤ activationProbability β (plaqAction (N := N) p U)
      ∧ activationProbability β (plaqAction (N := N) p U)
          ≤ 1 - Real.exp (-2 * β)
      ∧ 1 - Real.exp (-2 * β) ≤ 2 * β :=
  ⟨activity_plaqAction_nonneg hβ p U,
    activationProbability_plaqAction_nonneg hβ p U,
    activationProbability_plaqAction_le_uniform hβ p U,
    uniformActivation_le_two_mul β⟩

end Bounds

/-! ## The identity configuration: action `0` -/

section Identity

variable {N : ℕ} {E : Type*}

/-- At the identity configuration every plaquette holonomy is `1`. -/
theorem plaqHolonomy_one (p : Fin 4 → E × Bool) :
    plaqHolonomy (1 : ConfigSpace N E) p = 1 := by
  have h : ∀ eb : E × Bool, edgeFactor (1 : ConfigSpace N E) eb = 1 := by
    intro eb
    unfold edgeFactor
    by_cases hb : eb.2 <;> simp [hb]
  unfold plaqHolonomy
  rw [h, h, h, h, one_mul, one_mul, one_mul]

/-- For `0 < N`, the normalized trace at the identity configuration is
exactly `1`. -/
theorem plaqObservable_one (hN : 0 < N) (p : Fin 4 → E × Bool) :
    plaqObservable (N := N) p (1 : ConfigSpace N E) = 1 := by
  have hN' : (N : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hN.ne'
  unfold plaqObservable
  rw [plaqHolonomy_one]
  simp [Matrix.trace_one]
  field_simp

/-- For `0 < N`, every plaquette contributes action exactly `0` at the
identity configuration: the lower endpoint of `[0,2]` is attained. -/
theorem plaqAction_one (hN : 0 < N) (p : Fin 4 → E × Bool) :
    plaqAction (N := N) p (1 : ConfigSpace N E) = 0 := by
  unfold plaqAction
  rw [plaqObservable_one hN, sub_self]

end Identity

/-! ## The SU(2) anchor (`Fin 8` edges, no lattice geometry) -/

/-- The anchor plaquette contributes action `0` at the identity. -/
theorem su2_anchor_plaqAction_one :
    plaqAction (N := 2) (E := Fin 8) anchorPlaquette 1 = 0 :=
  plaqAction_one (by norm_num) anchorPlaquette

/-- **The upper endpoint is attained**: at the center flip of edge `0`
(the configuration `-1` on edge `0`, `1` elsewhere) the anchor plaquette
has normalized trace `-1` and action exactly `2`. -/
theorem su2_anchor_plaqAction_centerFlip :
    plaqAction (N := 2) (E := Fin 8) anchorPlaquette (centerFlip 0) = 2 := by
  have h := plaqObservable_centerFlip_mul (E := Fin 8) (0 : Fin 8)
    anchorPlaquette rfl (by decide) (by decide) (by decide) 1
  rw [mul_one, plaqObservable_one (by norm_num)] at h
  unfold plaqAction
  rw [h]
  norm_num

/-- **The weight factorisation on the anchor**: the one-plaquette family
`{anchorPlaquette}` on the 8-edge `SU(2)` anchor model, for every
real `β` and every configuration. -/
theorem su2_anchor_weight_factorisation (β : ℝ) (U : ConfigSpace 2 (Fin 8)) :
    Real.exp (-β * wilsonGibbsAction (N := 2) {anchorPlaquette} U)
      = Real.exp (-2 * β)
          * (1 + activity β (plaqAction (N := 2) anchorPlaquette U)) := by
  rw [exp_neg_wilsonGibbsAction_eq_prod, Finset.card_singleton, pow_one,
    Finset.prod_singleton]

/-- **The hypotheses are met on the anchor**: for `0 ≤ β` and every
configuration of the 8-edge `SU(2)` anchor model, the anchor plaquette action lies
in `[0,2]` and its activation estimates hold. -/
theorem su2_anchor_activation_bounds {β : ℝ} (hβ : 0 ≤ β)
    (U : ConfigSpace 2 (Fin 8)) :
    0 ≤ plaqAction (N := 2) anchorPlaquette U
      ∧ plaqAction (N := 2) anchorPlaquette U ≤ 2
      ∧ 0 ≤ activity β (plaqAction (N := 2) anchorPlaquette U)
      ∧ 0 ≤ activationProbability β (plaqAction (N := 2) anchorPlaquette U)
      ∧ activationProbability β (plaqAction (N := 2) anchorPlaquette U)
          ≤ 1 - Real.exp (-2 * β)
      ∧ 1 - Real.exp (-2 * β) ≤ 2 * β :=
  ⟨plaqAction_nonneg _ _, plaqAction_le_two _ _,
    plaqAction_activation_bounds hβ anchorPlaquette U⟩

/-- **The uniform bound is attained at both ends of the action range**:
on the anchor, the identity configuration has activation probability
exactly `1 - exp(-2β)`, and the center flip has activity exactly `0`. (At
`β = 0` both activities are `0`; the action itself differs for every `β`.) -/
theorem su2_anchor_activation_extremes (β : ℝ) :
    activationProbability β
        (plaqAction (N := 2) (E := Fin 8) anchorPlaquette 1)
        = 1 - Real.exp (-2 * β)
      ∧ activity β
        (plaqAction (N := 2) (E := Fin 8) anchorPlaquette (centerFlip 0)) = 0 := by
  rw [su2_anchor_plaqAction_one, su2_anchor_plaqAction_centerFlip]
  refine ⟨?_, ?_⟩
  · unfold activationProbability
    congr 2
    ring
  · unfold activity
    simp

end WilsonGibbs
end PhysProof

-- ============================================================
-- Type checks and concrete instances (Core Principle 6)
namespace PhysProof.WilsonGibbs
open ActivatedPlaquette WilsonConfiguration

#check @plaqAction
#check @plaqAction_nonneg
#check @plaqAction_le_two
#check @wilsonGibbsAction_eq_sum_plaqAction
#check @exp_neg_wilsonGibbsAction_eq_prod
#check @wilsonGibbs_eq_activatedDensity
#check @plaqAction_activation_bounds
#check @su2_anchor_activation_extremes

/-- At `β = 1/32` every configuration of the 8-edge `SU(2)` anchor model gives
the anchor plaquette activation probability at most `1/16`. -/
example (U : ConfigSpace 2 (Fin 8)) :
    activationProbability (1 / 32) (plaqAction (N := 2) anchorPlaquette U)
      ≤ 1 / 16 :=
  (activationProbability_plaqAction_le_two_mul (by norm_num) _ U).trans
    (by norm_num)

/-- The two-sided action bound at `SU(3)` on the same 8-edge lattice. -/
example (U : ConfigSpace 3 (Fin 8)) :
    0 ≤ plaqAction (N := 3) anchorPlaquette U
      ∧ plaqAction (N := 3) anchorPlaquette U ≤ 2 :=
  ⟨plaqAction_nonneg _ _, plaqAction_le_two _ _⟩

/-- The identity and the center flip give different anchor actions, so
the per-plaquette action is not constant on the anchor lattice. -/
example :
    plaqAction (N := 2) (E := Fin 8) anchorPlaquette 1
      ≠ plaqAction (N := 2) (E := Fin 8) anchorPlaquette (centerFlip 0) := by
  rw [su2_anchor_plaqAction_one, su2_anchor_plaqAction_centerFlip]
  norm_num

end PhysProof.WilsonGibbs
-- ============================================================

-- ============================================================
-- Sorry regression guards
namespace PhysProof.WilsonGibbs
assert_no_sorry plaqAction_nonneg
assert_no_sorry plaqAction_le_two
assert_no_sorry wilsonGibbsAction_eq_sum_plaqAction
assert_no_sorry exp_neg_wilsonGibbsAction_eq_prod
assert_no_sorry wilsonGibbs_eq_activatedDensity
assert_no_sorry plaqAction_activation_bounds
assert_no_sorry su2_anchor_activation_bounds
assert_no_sorry su2_anchor_activation_extremes
end PhysProof.WilsonGibbs
-- ============================================================

-- ============================================================
-- Pure-kernel guards: every theorem of this file
namespace PhysProof.WilsonGibbs
assert_pure_kernel abs_plaqObservable_le_one_general
assert_pure_kernel plaqObservable_le_one
assert_pure_kernel neg_one_le_plaqObservable
assert_pure_kernel plaqAction_eq_trace
assert_pure_kernel plaqAction_nonneg
assert_pure_kernel plaqAction_le_two
assert_pure_kernel plaqAction_N_zero
assert_pure_kernel continuous_plaqAction
assert_pure_kernel wilsonGibbsAction_eq_sum_plaqAction
assert_pure_kernel wilsonGibbsAction_nonneg
assert_pure_kernel wilsonGibbsAction_le_two_mul_card
assert_pure_kernel exp_neg_wilsonGibbsAction_eq_prod
assert_pure_kernel exp_neg_wilsonGibbsAction_eq_sum_powerset
assert_pure_kernel wilsonGibbs_eq_activatedDensity
assert_pure_kernel wilsonPartitionZ_eq_activated
assert_pure_kernel activity_plaqAction_nonneg
assert_pure_kernel activationProbability_plaqAction_nonneg
assert_pure_kernel activationProbability_plaqAction_le_uniform
assert_pure_kernel activationProbability_plaqAction_le_two_mul
assert_pure_kernel activationProbability_plaqAction_lt_one
assert_pure_kernel plaqAction_activation_bounds
assert_pure_kernel plaqHolonomy_one
assert_pure_kernel plaqObservable_one
assert_pure_kernel plaqAction_one
assert_pure_kernel su2_anchor_plaqAction_one
assert_pure_kernel su2_anchor_plaqAction_centerFlip
assert_pure_kernel su2_anchor_weight_factorisation
assert_pure_kernel su2_anchor_activation_bounds
assert_pure_kernel su2_anchor_activation_extremes
end PhysProof.WilsonGibbs
-- ============================================================
