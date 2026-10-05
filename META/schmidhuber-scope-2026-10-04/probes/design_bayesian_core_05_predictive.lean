import PhysProof.Foundations.InformationTheory.JointDistribution

/-! Designer scoping file 5, lens "bayesian_core" (2026-10-04).  NOT library code.

S2.1: "a better explanation of the past can only help to better predict the future".
For a coherent Bayesian with prior `w`, past observation `X ~ K₁ θ`, future observation
`X' ~ K₂ θ` (conditionally independent given θ):

* expected out-of-sample progress  = I(X ; X')            (≥ 0)
* expected information gain        = I(X ; Θ)
* exact gap:  I(X;Θ) − I(X;X') = E_{x'}[ I(X;Θ | X' = x') ]  ≥ 0     (data processing)

Definitions repeated from file 01 (scoping files cannot import each other). -/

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

end PhysProof.InformationTheory

open PhysProof.InformationTheory in
#print axioms infoGain_sub_predictiveInfo
open PhysProof.InformationTheory in
#print axioms expected_reward_chain
