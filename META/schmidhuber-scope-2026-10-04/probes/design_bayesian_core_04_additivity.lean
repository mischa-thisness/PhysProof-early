import PhysProof.Foundations.InformationTheory.JointDistribution

/-! Designer scoping file 4, lens "bayesian_core" (2026-10-04).  NOT library code.

Information gain (S4.3 reward) across steps:
* additive IN EXPECTATION (one-step "Pythagorean" identity against any reference belief),
* NOT additive pointwise (a belief that swings out and back is paid twice for a net change of zero).
Definitions repeated from file 01 (scoping files cannot import each other). -/

namespace PhysProof.InformationTheory

open Real Finset
open scoped BigOperators

variable {X Θ : Type*} [Fintype X] [Fintype Θ]

noncomputable def evidence (w : FinDist Θ) (K : Θ → FinDist X) (x : X) : ℝ :=
  ∑ θ, w.prob θ * (K θ).prob x

noncomputable def bayesUpdate (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : FinDist Θ where
  prob := fun θ => w.prob θ * (K θ).prob x / evidence w K x
  nonneg := fun θ => div_nonneg (mul_nonneg (w.nonneg _) ((K θ).nonneg _)) h.le
  sum_one := by
    rw [← Finset.sum_div]
    exact div_self h.ne'

/-- KL of the posterior from an arbitrary reference belief `v`, `0` on zero-evidence outcomes. -/
noncomputable def klPostTo (w v : FinDist Θ) (K : Θ → FinDist X) (x : X) : ℝ :=
  if h : 0 < evidence w K x then klDivD (bayesUpdate w K x h) v else 0

/-- **One-step additivity in expectation.**  Starting from current belief `w`, for any
    reference belief `v` that `w` is absolutely continuous to (e.g. the original prior):
    `E_x[ KL(post_x ‖ v) ] = E_x[ KL(post_x ‖ w) ] + KL(w ‖ v)`. -/
theorem expected_klPostTo_split (w v : FinDist Θ) (K : Θ → FinDist X)
    (hac : ∀ θ, v.prob θ = 0 → w.prob θ = 0) :
    ∑ x, evidence w K x * klPostTo w v K x
      = ∑ x, evidence w K x * klPostTo w w K x + klDivD w v := by
  -- pointwise in x:  ev·KL(post‖v) = ev·KL(post‖w) + ∑θ w θ K θ x · log (w θ / v θ)
  have hx : ∀ x ∈ (Finset.univ : Finset X),
      evidence w K x * klPostTo w v K x
        = evidence w K x * klPostTo w w K x
          + ∑ θ, w.prob θ * (K θ).prob x * Real.log (w.prob θ / v.prob θ) := by
    intro x _
    unfold klPostTo
    by_cases h : 0 < evidence w K x
    · rw [dif_pos h, dif_pos h]
      unfold klDivD
      rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun θ _ => ?_
      show evidence w K x * (w.prob θ * (K θ).prob x / evidence w K x
            * Real.log (w.prob θ * (K θ).prob x / evidence w K x / v.prob θ))
          = evidence w K x * (w.prob θ * (K θ).prob x / evidence w K x
            * Real.log (w.prob θ * (K θ).prob x / evidence w K x / w.prob θ))
            + w.prob θ * (K θ).prob x * Real.log (w.prob θ / v.prob θ)
      rcases (mul_nonneg (w.nonneg θ) ((K θ).nonneg x)).eq_or_lt with h0 | hpos
      · rw [← h0]; simp
      · have hw : 0 < w.prob θ := by
          rcases (w.nonneg θ).eq_or_lt with hz | hp
          · rw [← hz, zero_mul] at hpos; exact absurd hpos (lt_irrefl _)
          · exact hp
        have hv : 0 < v.prob θ := by
          rcases (v.nonneg θ).eq_or_lt with hz | hp
          · exact absurd (hac θ hz.symm) hw.ne'
          · exact hp
        have hpost : 0 < w.prob θ * (K θ).prob x / evidence w K x := div_pos hpos h
        rw [Real.log_div hpost.ne' hv.ne', Real.log_div hpost.ne' hw.ne',
          Real.log_div hw.ne' hv.ne']
        field_simp
        ring
    · rw [dif_neg h, dif_neg h]
      have h0 : evidence w K x = 0 := le_antisymm (not_lt.mp h) (Finset.sum_nonneg
        fun θ _ => mul_nonneg (w.nonneg _) ((K θ).nonneg _))
      have hz : ∀ θ ∈ (Finset.univ : Finset Θ), w.prob θ * (K θ).prob x = 0 := by
        have := (Finset.sum_eq_zero_iff_of_nonneg
          (fun θ _ => mul_nonneg (w.nonneg θ) ((K θ).nonneg x))).mp h0
        exact this
      rw [mul_zero, zero_add]
      symm
      exact Finset.sum_eq_zero fun θ hθ => by rw [hz θ hθ, zero_mul]
  rw [Finset.sum_congr rfl hx, Finset.sum_add_distrib, Finset.sum_comm]
  congr 1
  unfold klDivD
  refine Finset.sum_congr rfl fun θ _ => ?_
  rw [← Finset.sum_mul, ← Finset.mul_sum, (K θ).sum_one, mul_one]

/-! ### Pointwise non-additivity witness -/

noncomputable def halfHalf : FinDist (Fin 2) where
  prob := ![1/2, 1/2]
  nonneg := fun i => by fin_cases i <;> norm_num
  sum_one := by rw [Fin.sum_univ_two]; norm_num

noncomputable def leanZero : FinDist (Fin 2) where
  prob := ![3/4, 1/4]
  nonneg := fun i => by fin_cases i <;> norm_num
  sum_one := by rw [Fin.sum_univ_two]; norm_num

noncomputable def leanOne : FinDist (Fin 2) where
  prob := ![1/4, 3/4]
  nonneg := fun i => by fin_cases i <;> norm_num
  sum_one := by rw [Fin.sum_univ_two]; norm_num

/-- Two symmetric hypotheses about a binary observation. -/
noncomputable def swingK : Fin 2 → FinDist (Fin 2) := ![leanZero, leanOne]

lemma swing_ev0 : evidence halfHalf swingK 0 = 1 / 2 := by
  simp [evidence, Fin.sum_univ_two, halfHalf, swingK, leanZero, leanOne]
  norm_num

lemma swing_ev0_pos : 0 < evidence halfHalf swingK 0 := by rw [swing_ev0]; norm_num

lemma swing_post0 : bayesUpdate halfHalf swingK 0 swing_ev0_pos = leanZero := by
  refine FinDist.ext fun θ => ?_
  show halfHalf.prob θ * (swingK θ).prob 0 / evidence halfHalf swingK 0 = leanZero.prob θ
  rw [swing_ev0]
  fin_cases θ <;> simp [halfHalf, swingK, leanZero, leanOne] <;> norm_num

lemma swing_ev1 : evidence leanZero swingK 1 = 3 / 8 := by
  simp [evidence, Fin.sum_univ_two, swingK, leanZero, leanOne]
  norm_num

lemma swing_ev1_pos : 0 < evidence leanZero swingK 1 := by rw [swing_ev1]; norm_num

lemma swing_post1 : bayesUpdate leanZero swingK 1 swing_ev1_pos = halfHalf := by
  refine FinDist.ext fun θ => ?_
  show leanZero.prob θ * (swingK θ).prob 1 / evidence leanZero swingK 1 = halfHalf.prob θ
  rw [swing_ev1]
  fin_cases θ <;> simp [halfHalf, swingK, leanZero, leanOne] <;> norm_num

lemma leanZero_ne_halfHalf : leanZero ≠ halfHalf := by
  intro h
  have h0 : leanZero.prob 0 = halfHalf.prob 0 := by rw [h]
  simp [leanZero, halfHalf] at h0
  norm_num at h0

/-- **Information gain is not additive along a path**: observe 0 then 1 under two
    symmetric hypotheses.  Beliefs go (1/2,1/2) → (3/4,1/4) → (1/2,1/2).  The net
    information gain is 0; each of the two step-wise gains is strictly positive. -/
theorem infoGain_not_additive_pointwise :
    klDivD (bayesUpdate leanZero swingK 1 swing_ev1_pos) halfHalf = 0 ∧
    0 < klDivD (bayesUpdate halfHalf swingK 0 swing_ev0_pos) halfHalf ∧
    0 < klDivD (bayesUpdate leanZero swingK 1 swing_ev1_pos) leanZero := by
  have hfullH : ∀ i, 0 < halfHalf.prob i := fun i => by
    fin_cases i <;> simp [halfHalf]
  have hfullZ : ∀ i, 0 < leanZero.prob i := fun i => by
    fin_cases i <;> simp [leanZero]
  refine ⟨?_, ?_, ?_⟩
  · rw [swing_post1, klDivD_self]
  · rw [swing_post0]
    exact klDivD_pos _ _ hfullH leanZero_ne_halfHalf
  · rw [swing_post1]
    exact klDivD_pos _ _ hfullZ (Ne.symm leanZero_ne_halfHalf)

end PhysProof.InformationTheory

open PhysProof.InformationTheory in
#print axioms expected_klPostTo_split
open PhysProof.InformationTheory in
#print axioms infoGain_not_additive_pointwise
