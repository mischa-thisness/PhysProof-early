import PhysProof.Foundations.InformationTheory.JointDistribution

/-! Candidate c08 prober file (Schmidhuber 2009 scoping, 2026-10-04).  NOT library code.

Part A (from designer file 05): I(X;Θ) − I(X;X') = E[conditional info gain] ≥ 0, and the
  chain 0 ≤ I(X;X') ≤ I(X;Θ) ≤ H(X).
Part B (from designer file 04): expected KL(post‖v) = expected KL(post‖w) + KL(w‖v);
  pointwise path-dependence witness.
Part C (new): I(X;X') identified with the expected out-of-sample log-loss saving, compiled
  against `predJoint` (the candidate had this only "by instantiation").
Part D (new): n-step budget under history-dependent experiment choice:
  0 ≤ expected total step-wise surprise = expected net gain ≤ H(current belief).

New definitions (none exist in-tree; grep of PhysProof/ for mixJoint, bayesUpdate, evidence,
klPostTo, predJoint returned nothing): FinDist.mixJoint, evidence, bayesUpdate, predJoint,
condPast, condInfoGain, klPostTo, predAfter, totalGain, netGain, and the witness data
halfHalf, leanZero, leanOne, swingK. -/

namespace PhysProof.InformationTheory

open Real Finset
open scoped BigOperators

variable {X X' Θ : Type*} [Fintype X] [Fintype X'] [Fintype Θ]

noncomputable def FinDist.mixJoint {X Θ : Type*} [Fintype X] [Fintype Θ]
    (w : FinDist Θ) (K : Θ → FinDist X) : FinDist (X × Θ) where
  prob := fun p => w.prob p.2 * (K p.2).prob p.1
  nonneg := fun p => mul_nonneg (w.nonneg _) ((K p.2).nonneg _)
  sum_one := by
    rw [Fintype.sum_prod_type_right]
    have : ∀ θ ∈ (Finset.univ : Finset Θ),
        ∑ x, w.prob θ * (K θ).prob x = w.prob θ := by
      intro θ _
      rw [← Finset.mul_sum, (K θ).sum_one, mul_one]
    rw [Finset.sum_congr rfl this]
    exact w.sum_one

noncomputable def evidence {X Θ : Type*} [Fintype X] [Fintype Θ]
    (w : FinDist Θ) (K : Θ → FinDist X) (x : X) : ℝ :=
  ∑ θ, w.prob θ * (K θ).prob x

noncomputable def bayesUpdate {X Θ : Type*} [Fintype X] [Fintype Θ]
    (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : FinDist Θ where
  prob := fun θ => w.prob θ * (K θ).prob x / evidence w K x
  nonneg := fun θ => div_nonneg (mul_nonneg (w.nonneg _) ((K θ).nonneg _)) h.le
  sum_one := by
    rw [← Finset.sum_div]
    exact div_self h.ne'

theorem FinDist.snd_mixJoint {X Θ : Type*} [Fintype X] [Fintype Θ]
    (w : FinDist Θ) (K : Θ → FinDist X) :
    (FinDist.mixJoint w K).snd = w := by
  refine FinDist.ext fun θ => ?_
  show ∑ x, w.prob θ * (K θ).prob x = w.prob θ
  rw [← Finset.mul_sum, (K θ).sum_one, mul_one]

theorem H_mixJoint {X Θ : Type*} [Fintype X] [Fintype Θ]
    (w : FinDist Θ) (K : Θ → FinDist X) :
    H (FinDist.mixJoint w K) = H w + ∑ θ, w.prob θ * H (K θ) := by
  unfold H
  rw [Fintype.sum_prod_type_right]
  have h1 : ∀ θ ∈ (Finset.univ : Finset Θ),
      ∑ x, Real.negMulLog ((FinDist.mixJoint w K).prob (x, θ))
        = Real.negMulLog (w.prob θ)
          + w.prob θ * ∑ x, Real.negMulLog ((K θ).prob x) := by
    intro θ _
    have hterm : ∀ x ∈ (Finset.univ : Finset X),
        Real.negMulLog ((FinDist.mixJoint w K).prob (x, θ))
          = (K θ).prob x * Real.negMulLog (w.prob θ)
            + w.prob θ * Real.negMulLog ((K θ).prob x) :=
      fun x _ => Real.negMulLog_mul (w.prob θ) ((K θ).prob x)
    rw [Finset.sum_congr rfl hterm, Finset.sum_add_distrib, ← Finset.sum_mul,
      (K θ).sum_one, one_mul, ← Finset.mul_sum]
  rw [Finset.sum_congr rfl h1, Finset.sum_add_distrib]

theorem H_fst_mixJoint {X Θ : Type*} [Fintype X] [Fintype Θ]
    (w : FinDist Θ) (K : Θ → FinDist X) :
    H (FinDist.mixJoint w K).fst
      = mutualInfo (FinDist.mixJoint w K) + ∑ θ, w.prob θ * H (K θ) := by
  unfold mutualInfo
  rw [FinDist.snd_mixJoint, H_mixJoint]
  ring

/-- Joint law of (past observation, future observation) under the mixture. -/
noncomputable def predJoint (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X') :
    FinDist (X × X') where
  prob := fun p => ∑ θ, w.prob θ * (K₁ θ).prob p.1 * (K₂ θ).prob p.2
  nonneg := fun p => Finset.sum_nonneg fun θ _ =>
    mul_nonneg (mul_nonneg (w.nonneg _) ((K₁ θ).nonneg _)) ((K₂ θ).nonneg _)
  sum_one := by
    rw [Finset.sum_comm, Fintype.sum_congr _ (fun θ => w.prob θ) ?_]
    · exact w.sum_one
    · intro θ
      rw [Fintype.sum_prod_type]
      have : ∀ x ∈ (Finset.univ : Finset X),
          ∑ x', w.prob θ * (K₁ θ).prob x * (K₂ θ).prob x' = w.prob θ * (K₁ θ).prob x := by
        intro x _
        rw [← Finset.mul_sum, (K₂ θ).sum_one, mul_one]
      rw [Finset.sum_congr rfl this, ← Finset.mul_sum, (K₁ θ).sum_one, mul_one]

/-- Predictive law of the past observation given the future one (default on zero evidence). -/
noncomputable def condPast (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X')
    (x' : X') : FinDist X :=
  if h : 0 < evidence w K₂ x' then (FinDist.mixJoint (bayesUpdate w K₂ x' h) K₁).fst
  else (FinDist.mixJoint w K₁).fst

/-- Information about Θ still carried by X once X' = x' is known. -/
noncomputable def condInfoGain (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X')
    (x' : X') : ℝ :=
  if h : 0 < evidence w K₂ x' then mutualInfo (FinDist.mixJoint (bayesUpdate w K₂ x' h) K₁)
  else 0

lemma condInfoGain_nonneg (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X')
    (x' : X') : 0 ≤ condInfoGain w K₁ K₂ x' := by
  unfold condInfoGain
  split
  · exact mutualInfo_nonneg _
  · exact le_refl _

lemma evidence_zero_terms (w : FinDist Θ) (K₂ : Θ → FinDist X') (x' : X')
    (h : ¬ 0 < evidence w K₂ x') : ∀ θ, w.prob θ * (K₂ θ).prob x' = 0 := by
  have h0 : evidence w K₂ x' = 0 := le_antisymm (not_lt.mp h)
    (Finset.sum_nonneg fun θ _ => mul_nonneg (w.nonneg _) ((K₂ θ).nonneg _))
  have := (Finset.sum_eq_zero_iff_of_nonneg
    (fun θ _ => mul_nonneg (w.nonneg θ) ((K₂ θ).nonneg x'))).mp h0
  exact fun θ => this θ (Finset.mem_univ θ)

/-- The (past, future) joint factors through the future's evidence and `condPast`. -/
theorem predJoint_eq_mixJoint (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X') :
    predJoint w K₁ K₂
      = FinDist.mixJoint (FinDist.mixJoint w K₂).fst (condPast w K₁ K₂) := by
  refine FinDist.ext fun p => ?_
  obtain ⟨x, x'⟩ := p
  show ∑ θ, w.prob θ * (K₁ θ).prob x * (K₂ θ).prob x'
      = evidence w K₂ x' * (condPast w K₁ K₂ x').prob x
  unfold condPast
  by_cases h : 0 < evidence w K₂ x'
  · rw [dif_pos h]
    show _ = evidence w K₂ x'
        * ∑ θ, (w.prob θ * (K₂ θ).prob x' / evidence w K₂ x') * (K₁ θ).prob x
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun θ _ => ?_
    field_simp
  · rw [dif_neg h]
    have hz := evidence_zero_terms w K₂ x' h
    have h0 : evidence w K₂ x' = 0 := by
      unfold evidence; exact Finset.sum_eq_zero fun θ _ => hz θ
    rw [h0, zero_mul]
    refine Finset.sum_eq_zero fun θ _ => ?_
    have := hz θ
    calc w.prob θ * (K₁ θ).prob x * (K₂ θ).prob x'
        = (w.prob θ * (K₂ θ).prob x') * (K₁ θ).prob x := by ring
      _ = 0 := by rw [this, zero_mul]

theorem fst_predJoint (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X') :
    (predJoint w K₁ K₂).fst = (FinDist.mixJoint w K₁).fst := by
  refine FinDist.ext fun x => ?_
  show ∑ x', ∑ θ, w.prob θ * (K₁ θ).prob x * (K₂ θ).prob x'
      = ∑ θ, w.prob θ * (K₁ θ).prob x
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun θ _ => ?_
  rw [← Finset.mul_sum, (K₂ θ).sum_one, mul_one]

/-- **Exact data-processing gap.**
    `I(X;Θ) − I(X;X') = E_{x'}[ I(X;Θ | X' = x') ]`. -/
theorem infoGain_sub_predictiveInfo (w : FinDist Θ) (K₁ : Θ → FinDist X)
    (K₂ : Θ → FinDist X') :
    mutualInfo (FinDist.mixJoint w K₁) - mutualInfo (predJoint w K₁ K₂)
      = ∑ x', evidence w K₂ x' * condInfoGain w K₁ K₂ x' := by
  -- I(X;Θ) = H(X) − ∑ w θ H(K₁ θ)
  have hA := H_fst_mixJoint w K₁
  -- I(X;X') = H(X) − ∑ ev x' · H(condPast x')
  have hB : mutualInfo (predJoint w K₁ K₂)
      = H (FinDist.mixJoint w K₁).fst
        - ∑ x', evidence w K₂ x' * H (condPast w K₁ K₂ x') := by
    unfold mutualInfo
    rw [fst_predJoint]
    have hsnd : (predJoint w K₁ K₂).snd = (FinDist.mixJoint w K₂).fst := by
      rw [predJoint_eq_mixJoint, FinDist.snd_mixJoint]
    have hH : H (predJoint w K₁ K₂)
        = H (FinDist.mixJoint w K₂).fst
          + ∑ x', evidence w K₂ x' * H (condPast w K₁ K₂ x') := by
      rw [predJoint_eq_mixJoint, H_mixJoint]
      rfl
    rw [hsnd, hH]; ring
  -- per x':  ev · H(condPast) = ev · condInfoGain + ∑ θ, w θ K₂ θ x' · H(K₁ θ)
  have hC : ∀ x' ∈ (Finset.univ : Finset X'),
      evidence w K₂ x' * H (condPast w K₁ K₂ x')
        = evidence w K₂ x' * condInfoGain w K₁ K₂ x'
          + ∑ θ, w.prob θ * (K₂ θ).prob x' * H (K₁ θ) := by
    intro x' _
    unfold condPast condInfoGain
    by_cases h : 0 < evidence w K₂ x'
    · rw [dif_pos h, dif_pos h, H_fst_mixJoint, mul_add, Finset.mul_sum]
      congr 1
      refine Finset.sum_congr rfl fun θ _ => ?_
      show evidence w K₂ x' * (w.prob θ * (K₂ θ).prob x' / evidence w K₂ x' * H (K₁ θ))
          = w.prob θ * (K₂ θ).prob x' * H (K₁ θ)
      field_simp
    · rw [dif_neg h, dif_neg h]
      have hz := evidence_zero_terms w K₂ x' h
      have h0 : evidence w K₂ x' = 0 := by
        unfold evidence; exact Finset.sum_eq_zero fun θ _ => hz θ
      rw [h0, zero_mul, zero_mul, zero_add]
      symm
      exact Finset.sum_eq_zero fun θ _ => by rw [hz θ, zero_mul]
  have hD : ∑ x', ∑ θ, w.prob θ * (K₂ θ).prob x' * H (K₁ θ)
      = ∑ θ, w.prob θ * H (K₁ θ) := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun θ _ => ?_
    rw [← Finset.sum_mul, ← Finset.mul_sum, (K₂ θ).sum_one, mul_one]
  rw [hB, Finset.sum_congr rfl hC, Finset.sum_add_distrib, hD]
  linarith [hA]

/-- **Data processing: predictive progress ≤ information gain** (both in expectation). -/
theorem predictiveInfo_le_infoGain (w : FinDist Θ) (K₁ : Θ → FinDist X)
    (K₂ : Θ → FinDist X') :
    mutualInfo (predJoint w K₁ K₂) ≤ mutualInfo (FinDist.mixJoint w K₁) := by
  have h := infoGain_sub_predictiveInfo w K₁ K₂
  have hnn : 0 ≤ ∑ x', evidence w K₂ x' * condInfoGain w K₁ K₂ x' :=
    Finset.sum_nonneg fun x' _ => mul_nonneg
      (Finset.sum_nonneg fun θ _ => mul_nonneg (w.nonneg _) ((K₂ θ).nonneg _))
      (condInfoGain_nonneg w K₁ K₂ x')
  linarith

/-- The three expected rewards in one chain:
    `0 ≤ I(X;X') ≤ I(X;Θ) ≤ H(X)`. -/
theorem expected_reward_chain (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X') :
    0 ≤ mutualInfo (predJoint w K₁ K₂) ∧
    mutualInfo (predJoint w K₁ K₂) ≤ mutualInfo (FinDist.mixJoint w K₁) ∧
    mutualInfo (FinDist.mixJoint w K₁) ≤ H (FinDist.mixJoint w K₁).fst :=
  ⟨mutualInfo_nonneg _, predictiveInfo_le_infoGain w K₁ K₂, mutualInfo_le_H_left _⟩

/-! ## Part B: additivity in expectation, path-dependence pointwise -/

section PartB
variable {X Θ : Type*} [Fintype X] [Fintype Θ]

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

end PartB

/-! ## Part C (new in c08): the identification the candidate left "by instantiation"

`mutualInfo (predJoint w K₁ K₂)` IS the expected out-of-sample log-loss saving of the
updated predictor over the un-updated one, compiled directly against `predJoint`. -/

/-- Probability the learner assigns to future outcome `x'` after updating on past `x`
    (falls back to the prior predictive on zero-evidence pasts, which carry weight 0). -/
noncomputable def predAfter (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X')
    (x : X) (x' : X') : ℝ :=
  if h : 0 < evidence w K₁ x then evidence (bayesUpdate w K₁ x h) K₂ x'
  else evidence w K₂ x'

theorem fst_predJoint_prob (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X')
    (x : X) : (predJoint w K₁ K₂).fst.prob x = evidence w K₁ x := by
  rw [fst_predJoint]; rfl

theorem snd_predJoint_prob (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X')
    (x' : X') : (predJoint w K₁ K₂).snd.prob x' = evidence w K₂ x' := by
  rw [predJoint_eq_mixJoint, FinDist.snd_mixJoint]; rfl

/-- **Expected out-of-sample log-loss saving = I(X;X').**  Left side: mutual information
    of (past, future).  Right side: the expectation, over (past, future) drawn from the
    learner's own mixture, of [code length of the future under the prior predictive]
    minus [code length of the future under the posterior predictive]. -/
theorem predictiveInfo_eq_expected_logLoss_saving (w : FinDist Θ) (K₁ : Θ → FinDist X)
    (K₂ : Θ → FinDist X') :
    mutualInfo (predJoint w K₁ K₂)
      = ∑ p : X × X', (predJoint w K₁ K₂).prob p *
          ((- Real.log (evidence w K₂ p.2)) - (- Real.log (predAfter w K₁ K₂ p.1 p.2))) := by
  rw [mutualInfo_eq_klDivD_prod]
  unfold klDivD
  refine Finset.sum_congr rfl fun p _ => ?_
  obtain ⟨x, x'⟩ := p
  have hprod : ((predJoint w K₁ K₂).fst.prod (predJoint w K₁ K₂).snd).prob (x, x')
      = evidence w K₁ x * evidence w K₂ x' := by
    rw [← fst_predJoint_prob w K₁ K₂ x, ← snd_predJoint_prob w K₁ K₂ x']; rfl
  rw [hprod]
  rcases ((predJoint w K₁ K₂).nonneg (x, x')).eq_or_lt with h0 | hpos
  · rw [← h0, zero_mul, zero_mul]
  · have h1 : 0 < evidence w K₁ x := by
      rw [← fst_predJoint_prob w K₁ K₂ x]
      exact lt_of_lt_of_le hpos ((predJoint w K₁ K₂).prob_le_fst x x')
    have h2 : 0 < evidence w K₂ x' := by
      rw [← snd_predJoint_prob w K₁ K₂ x']
      exact lt_of_lt_of_le hpos ((predJoint w K₁ K₂).prob_le_snd x x')
    have hpa : predAfter w K₁ K₂ x x' = (predJoint w K₁ K₂).prob (x, x') / evidence w K₁ x := by
      unfold predAfter
      rw [dif_pos h1]
      show ∑ θ, (w.prob θ * (K₁ θ).prob x / evidence w K₁ x) * (K₂ θ).prob x'
          = (∑ θ, w.prob θ * (K₁ θ).prob x * (K₂ θ).prob x') / evidence w K₁ x
      rw [Finset.sum_div]
      refine Finset.sum_congr rfl fun θ _ => ?_
      ring
    rw [hpa]
    simp only []
    rw [Real.log_div hpos.ne' (mul_pos h1 h2).ne', Real.log_mul h1.ne' h2.ne',
      Real.log_div hpos.ne' h1.ne']
    ring

/-- **S2.1 as a theorem (expectation form).**  The expected out-of-sample log-loss saving
    from updating on the past is nonnegative and at most the expected information gain. -/
theorem expected_logLoss_saving_bounds (w : FinDist Θ) (K₁ : Θ → FinDist X)
    (K₂ : Θ → FinDist X') :
    0 ≤ ∑ p : X × X', (predJoint w K₁ K₂).prob p *
          ((- Real.log (evidence w K₂ p.2)) - (- Real.log (predAfter w K₁ K₂ p.1 p.2))) ∧
    ∑ p : X × X', (predJoint w K₁ K₂).prob p *
          ((- Real.log (evidence w K₂ p.2)) - (- Real.log (predAfter w K₁ K₂ p.1 p.2)))
      ≤ mutualInfo (FinDist.mixJoint w K₁) := by
  rw [← predictiveInfo_eq_expected_logLoss_saving]
  exact ⟨mutualInfo_nonneg _, predictiveInfo_le_infoGain w K₁ K₂⟩

/-- Degenerate model: an uninformative future (`K₂` does not depend on θ) has zero
    predictive information, whatever the past teaches about θ. -/
theorem predictiveInfo_const_future (w : FinDist Θ) (K₁ : Θ → FinDist X) (k : FinDist X') :
    mutualInfo (predJoint w K₁ (fun _ => k)) = 0 := by
  have : predJoint w K₁ (fun _ => k) = (FinDist.mixJoint w K₁).fst.prod k := by
    refine FinDist.ext fun p => ?_
    obtain ⟨x, x'⟩ := p
    show ∑ θ, w.prob θ * (K₁ θ).prob x * k.prob x'
        = (∑ θ, w.prob θ * (K₁ θ).prob x) * k.prob x'
    rw [Finset.sum_mul]
  rw [this, mutualInfo_prod]

/-! ## Part D (new in c08): the n-step budget, with history-dependent experiments

The candidate listed the n-step form as UNCOMPILED.  Here it is in recursive (tree) form.
`K hist` is the observation kernel in force after history `hist`: this covers any
deterministic experiment-selection policy (S2 principle 4), not only i.i.d. data.
NOT the `mutualInfo (history, Θ)` form of the sketch: no joint law over histories is built. -/

/-- Expected total step-wise Bayesian surprise over `n` further observations. -/
noncomputable def totalGain {X Θ : Type*} [Fintype X] [Fintype Θ]
    (K : List X → Θ → FinDist X) : ℕ → List X → FinDist Θ → ℝ
  | 0, _, _ => 0
  | n + 1, hist, w => ∑ x, evidence w (K hist) x *
      (klPostTo w w (K hist) x +
        (if h : 0 < evidence w (K hist) x then
          totalGain K n (x :: hist) (bayesUpdate w (K hist) x h) else 0))

/-- Expected KL of the belief after `n` further observations from a fixed reference `v`. -/
noncomputable def netGain {X Θ : Type*} [Fintype X] [Fintype Θ]
    (K : List X → Θ → FinDist X) (v : FinDist Θ) : ℕ → List X → FinDist Θ → ℝ
  | 0, _, w => klDivD w v
  | n + 1, hist, w => ∑ x, evidence w (K hist) x *
      (if h : 0 < evidence w (K hist) x then
        netGain K v n (x :: hist) (bayesUpdate w (K hist) x h) else 0)

lemma evidence_nonneg' {X Θ : Type*} [Fintype X] [Fintype Θ]
    (w : FinDist Θ) (K : Θ → FinDist X) (x : X) : 0 ≤ evidence w K x :=
  Finset.sum_nonneg fun θ _ => mul_nonneg (w.nonneg _) ((K θ).nonneg _)

lemma bayesUpdate_ac {X Θ : Type*} [Fintype X] [Fintype Θ]
    (w v : FinDist Θ) (K : Θ → FinDist X) (x : X) (h : 0 < evidence w K x)
    (hac : ∀ θ, v.prob θ = 0 → w.prob θ = 0) :
    ∀ θ, v.prob θ = 0 → (bayesUpdate w K x h).prob θ = 0 := by
  intro θ hv
  show w.prob θ * (K θ).prob x / evidence w K x = 0
  rw [hac θ hv, zero_mul, zero_div]

lemma klPostTo_self_nonneg {X Θ : Type*} [Fintype X] [Fintype Θ]
    (w : FinDist Θ) (K : Θ → FinDist X) (x : X) : 0 ≤ klPostTo w w K x := by
  unfold klPostTo
  split
  · next h =>
    exact klDivD_nonneg_of_absolutelyContinuous _ _ (bayesUpdate_ac w w K x h fun _ h => h)
  · exact le_refl _

/-- **n-step additivity in expectation**, any reference belief, any experiment policy:
    expected net KL from `v` after `n` steps = expected sum of step-wise surprises + KL(w‖v). -/
theorem netGain_eq_totalGain_add {X Θ : Type*} [Fintype X] [Fintype Θ]
    (K : List X → Θ → FinDist X) (v : FinDist Θ) :
    ∀ (n : ℕ) (hist : List X) (w : FinDist Θ),
      (∀ θ, v.prob θ = 0 → w.prob θ = 0) →
      netGain K v n hist w = totalGain K n hist w + klDivD w v := by
  intro n
  induction n with
  | zero => intro hist w _; simp [netGain, totalGain]
  | succ n ih =>
    intro hist w hac
    have hsplit := expected_klPostTo_split w v (K hist) hac
    have hx : ∀ x ∈ (Finset.univ : Finset X),
        evidence w (K hist) x *
          (if h : 0 < evidence w (K hist) x then
            netGain K v n (x :: hist) (bayesUpdate w (K hist) x h) else 0)
        = evidence w (K hist) x *
            (if h : 0 < evidence w (K hist) x then
              totalGain K n (x :: hist) (bayesUpdate w (K hist) x h) else 0)
          + evidence w (K hist) x * klPostTo w v (K hist) x := by
      intro x _
      unfold klPostTo
      by_cases h : 0 < evidence w (K hist) x
      · rw [dif_pos h, dif_pos h, dif_pos h,
          ih (x :: hist) _ (bayesUpdate_ac w v (K hist) x h hac)]
        ring
      · rw [dif_neg h, dif_neg h, dif_neg h]; ring
    have hy : ∀ x ∈ (Finset.univ : Finset X),
        evidence w (K hist) x *
          (klPostTo w w (K hist) x +
            (if h : 0 < evidence w (K hist) x then
              totalGain K n (x :: hist) (bayesUpdate w (K hist) x h) else 0))
        = evidence w (K hist) x * klPostTo w w (K hist) x
          + evidence w (K hist) x *
            (if h : 0 < evidence w (K hist) x then
              totalGain K n (x :: hist) (bayesUpdate w (K hist) x h) else 0) :=
      fun x _ => mul_add _ _ _
    show ∑ x, _ = ∑ x, _ + klDivD w v
    rw [Finset.sum_congr rfl hx, Finset.sum_congr rfl hy, Finset.sum_add_distrib,
      Finset.sum_add_distrib, hsplit]
    ring

/-- KL never exceeds cross-entropy on a finite type (no support hypothesis: Lean's
    `log 0 = 0` makes both sides agree off the support of `v`). -/
lemma klDivD_le_crossEntropy {Θ : Type*} [Fintype Θ] (w v : FinDist Θ) :
    klDivD w v ≤ crossEntropy w v := by
  unfold klDivD crossEntropy
  rw [← Finset.sum_neg_distrib]
  refine Finset.sum_le_sum fun θ _ => ?_
  rcases (w.nonneg θ).eq_or_lt with hw | hw
  · rw [← hw]; simp
  · rcases (v.nonneg θ).eq_or_lt with hv | hv
    · rw [← hv]; simp
    · rw [Real.log_div hw.ne' hv.ne']
      have : w.prob θ * Real.log (w.prob θ) ≤ 0 :=
        mul_nonpos_of_nonneg_of_nonpos hw.le (Real.log_nonpos hw.le (w.prob_le_one θ))
      linarith

/-- Expected net KL from `v` is capped by the cross-entropy of the current belief to `v`
    (belief is a martingale and cross-entropy is linear in its first argument). -/
theorem netGain_le_crossEntropy {X Θ : Type*} [Fintype X] [Fintype Θ]
    (K : List X → Θ → FinDist X) (v : FinDist Θ) :
    ∀ (n : ℕ) (hist : List X) (w : FinDist Θ),
      netGain K v n hist w ≤ crossEntropy w v := by
  intro n
  induction n with
  | zero => intro hist w; exact klDivD_le_crossEntropy w v
  | succ n ih =>
    intro hist w
    have hx : ∀ x ∈ (Finset.univ : Finset X),
        evidence w (K hist) x *
          (if h : 0 < evidence w (K hist) x then
            netGain K v n (x :: hist) (bayesUpdate w (K hist) x h) else 0)
        ≤ ∑ θ, w.prob θ * ((K hist) θ).prob x * (- Real.log (v.prob θ)) := by
      intro x _
      by_cases h : 0 < evidence w (K hist) x
      · rw [dif_pos h]
        refine le_trans (mul_le_mul_of_nonneg_left (ih (x :: hist) _) h.le) (le_of_eq ?_)
        unfold crossEntropy
        rw [← Finset.sum_neg_distrib, Finset.mul_sum]
        refine Finset.sum_congr rfl fun θ _ => ?_
        show evidence w (K hist) x *
            -(w.prob θ * ((K hist) θ).prob x / evidence w (K hist) x * Real.log (v.prob θ)) = _
        field_simp
      · rw [dif_neg h, mul_zero]
        have hz := evidence_zero_terms w (K hist) x h
        exact le_of_eq (Finset.sum_eq_zero fun θ _ => by rw [hz θ, zero_mul]).symm
    show ∑ x, _ ≤ _
    refine le_trans (Finset.sum_le_sum hx) (le_of_eq ?_)
    rw [Finset.sum_comm]
    unfold crossEntropy
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun θ _ => ?_
    rw [← Finset.sum_mul, ← Finset.mul_sum, ((K hist) θ).sum_one, mul_one, mul_neg]

theorem totalGain_nonneg {X Θ : Type*} [Fintype X] [Fintype Θ]
    (K : List X → Θ → FinDist X) :
    ∀ (n : ℕ) (hist : List X) (w : FinDist Θ), 0 ≤ totalGain K n hist w := by
  intro n
  induction n with
  | zero => intro hist w; exact le_refl _
  | succ n ih =>
    intro hist w
    show 0 ≤ ∑ x, _
    refine Finset.sum_nonneg fun x _ => mul_nonneg (evidence_nonneg' _ _ _)
      (add_nonneg (klPostTo_self_nonneg _ _ _) ?_)
    split
    · exact ih _ _
    · exact le_refl _

/-- **The curiosity budget.**  For any horizon `n`, any history-dependent choice of
    experiments `K`, and any current belief `w` over a finite hypothesis class, the expected
    total step-wise Bayesian surprise (S4.3 reward summed over `n` steps) lies in
    `[0, H w]`: it equals the expected net information gain and cannot exceed the entropy
    of the belief the learner starts from. -/
theorem totalGain_le_prior_entropy {X Θ : Type*} [Fintype X] [Fintype Θ]
    (K : List X → Θ → FinDist X) (n : ℕ) (hist : List X) (w : FinDist Θ) :
    0 ≤ totalGain K n hist w ∧
    totalGain K n hist w = netGain K w n hist w ∧
    totalGain K n hist w ≤ H w := by
  have heq := netGain_eq_totalGain_add K w n hist w (fun _ h => h)
  rw [klDivD_self, add_zero] at heq
  refine ⟨totalGain_nonneg K n hist w, heq.symm, ?_⟩
  rw [← heq, ← crossEntropy_self']
  exact netGain_le_crossEntropy K w n hist w

end PhysProof.InformationTheory


/-! # SKEPTIC ADDITIONS (c08 skeptic, 2026-10-05). Everything above is a verbatim copy of c08.lean. -/
namespace PhysProof.InformationTheory
open Real Finset

noncomputable def u3 : FinDist (Fin 3) where
  prob := ![1/3, 1/3, 1/3]
  nonneg := fun i => by fin_cases i <;> norm_num
  sum_one := by simp [Fin.sum_univ_three]; norm_num

noncomputable def dZero : FinDist (Fin 2) where
  prob := ![1, 0]
  nonneg := fun i => by fin_cases i <;> norm_num
  sum_one := by rw [Fin.sum_univ_two]; norm_num

noncomputable def dOne : FinDist (Fin 2) where
  prob := ![0, 1]
  nonneg := fun i => by fin_cases i <;> norm_num
  sum_one := by rw [Fin.sum_univ_two]; norm_num

/-- hypothesis 0 = fair coin (the TRUTH below), 1 = always 0, 2 = always 1. -/
noncomputable def K3 : Fin 3 → FinDist (Fin 2) := ![halfHalf, dZero, dOne]

lemma ev3 (x : Fin 2) : evidence u3 K3 x = 1 / 2 := by
  fin_cases x <;> simp [evidence, Fin.sum_univ_three, u3, K3, halfHalf, dZero, dOne] <;> norm_num

lemma ev3_pos (x : Fin 2) : 0 < evidence u3 K3 x := by rw [ev3]; norm_num

lemma pa3 (x x2 : Fin 2) : predAfter u3 K3 K3 x x2 = if x = x2 then 5 / 6 else 1 / 6 := by
  unfold predAfter
  rw [dif_pos (ev3_pos x)]
  show ∑ θ, (u3.prob θ * (K3 θ).prob x / evidence u3 K3 x) * (K3 θ).prob x2 = _
  rw [ev3]
  fin_cases x <;> fin_cases x2 <;>
    simp [Fin.sum_univ_three, u3, K3, halfHalf, dZero, dOne] <;> norm_num

/-- **Under a fixed TRUE hypothesis inside the support of the prior, the expected
    out-of-sample log-loss saving from Bayesian updating is strictly negative.**
    Truth = hypothesis 0 (fair coin); prior uniform on {fair, always-0, always-1}.
    The prior predictive is already exactly the truth; every observation moves it away. -/
theorem saving_negative_under_truth :
    ∑ p : Fin 2 × Fin 2, (K3 0).prob p.1 * (K3 0).prob p.2 *
        ((- Real.log (evidence u3 K3 p.2)) - (- Real.log (predAfter u3 K3 K3 p.1 p.2))) < 0 := by
  rw [Fintype.sum_prod_type]
  simp only [Fin.sum_univ_two, ev3, pa3]
  have h56 : Real.log (5/6) + (Real.log 2 + Real.log 2) < Real.log 6 := by
    rw [← Real.log_mul (by norm_num) (by norm_num),
      ← Real.log_mul (by norm_num) (by norm_num)]
    exact Real.log_lt_log (by norm_num) (by norm_num)
  simp [K3, halfHalf]
  linarith [h56]

/-- the same instance, averaged under the learner own prior, is of course >= 0 (c08). -/
example : 0 ≤ ∑ p : Fin 2 × Fin 2, (predJoint u3 K3 K3).prob p *
          ((- Real.log (evidence u3 K3 p.2)) - (- Real.log (predAfter u3 K3 K3 p.1 p.2))) :=
  (expected_logLoss_saving_bounds u3 K3 K3).1

end PhysProof.InformationTheory

namespace PhysProof.InformationTheory
open Real Finset

/-- fully revealing kernel on two hypotheses -/
noncomputable def revK : Fin 2 → FinDist (Fin 2) := ![dZero, dOne]

lemma evR (x : Fin 2) : evidence halfHalf revK x = 1 / 2 := by
  fin_cases x <;> simp [evidence, Fin.sum_univ_two, halfHalf, revK, dZero, dOne]

lemma evR_pos (x : Fin 2) : 0 < evidence halfHalf revK x := by rw [evR]; norm_num

lemma klR (v : FinDist (Fin 2)) (x : Fin 2) :
    klPostTo halfHalf v revK x
      = ∑ θ, (halfHalf.prob θ * (revK θ).prob x / (1/2)) *
          Real.log (halfHalf.prob θ * (revK θ).prob x / (1/2) / v.prob θ) := by
  unfold klPostTo
  rw [dif_pos (evR_pos x)]
  show ∑ θ, (halfHalf.prob θ * (revK θ).prob x / evidence halfHalf revK x) *
          Real.log (halfHalf.prob θ * (revK θ).prob x / evidence halfHalf revK x / v.prob θ) = _
  rw [evR]

/-- **`hac` in `expected_klPostTo_split` cannot be dropped**: with reference `v = (1,0)`,
    current belief `(1/2,1/2)` and a fully revealing observation, LHS = 0, RHS = (1/2) log 2. -/
theorem split_fails_without_ac :
    ∑ x, evidence halfHalf revK x * klPostTo halfHalf dZero revK x
      ≠ ∑ x, evidence halfHalf revK x * klPostTo halfHalf halfHalf revK x
          + klDivD halfHalf dZero := by
  have hL : ∑ x, evidence halfHalf revK x * klPostTo halfHalf dZero revK x = 0 := by
    simp only [Fin.sum_univ_two, evR, klR]
    simp [halfHalf, revK, dZero, dOne]
  have hR : ∑ x, evidence halfHalf revK x * klPostTo halfHalf halfHalf revK x
          + klDivD halfHalf dZero = 1/2 * Real.log 2 := by
    simp only [Fin.sum_univ_two, evR, klR, klDivD]
    simp [halfHalf, revK, dZero, dOne]
  rw [hL, hR]
  have := Real.log_pos (show (1:ℝ) < 2 by norm_num)
  linarith

end PhysProof.InformationTheory
open PhysProof.InformationTheory in
#print axioms split_fails_without_ac
