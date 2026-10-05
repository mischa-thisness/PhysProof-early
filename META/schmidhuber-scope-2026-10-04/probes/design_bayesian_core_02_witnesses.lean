import PhysProof.Foundations.InformationTheory.JointDistribution

/-! Designer scoping file 2, lens "bayesian_core" (2026-10-04).  NOT library code.
Witnesses / counter-models built on the channel joint.  The first block repeats
the two definitions of file 01 that are needed (scoping files cannot import
each other). -/

namespace PhysProof.InformationTheory

open Real Finset
open scoped BigOperators

variable {X Θ : Type*} [Fintype X] [Fintype Θ]

noncomputable def FinDist.mixJoint (w : FinDist Θ) (K : Θ → FinDist X) :
    FinDist (X × Θ) where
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

@[simp] theorem FinDist.snd_mixJoint (w : FinDist Θ) (K : Θ → FinDist X) :
    (FinDist.mixJoint w K).snd = w := by
  refine FinDist.ext fun θ => ?_
  show ∑ x, w.prob θ * (K θ).prob x = w.prob θ
  rw [← Finset.mul_sum, (K θ).sum_one, mul_one]

theorem H_mixJoint (w : FinDist Θ) (K : Θ → FinDist X) :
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

theorem expected_surprisal_eq_infoGain_add_noise (w : FinDist Θ) (K : Θ → FinDist X) :
    H (FinDist.mixJoint w K).fst
      = mutualInfo (FinDist.mixJoint w K) + ∑ θ, w.prob θ * H (K θ) := by
  unfold mutualInfo
  rw [FinDist.snd_mixJoint, H_mixJoint]
  ring

/-- The two rewards agree in expectation IFF every hypothesis the prior gives
    weight to predicts with zero entropy. -/
theorem infoGain_eq_surprisal_iff (w : FinDist Θ) (K : Θ → FinDist X) :
    mutualInfo (FinDist.mixJoint w K) = H (FinDist.mixJoint w K).fst
      ↔ ∀ θ, 0 < w.prob θ → H (K θ) = 0 := by
  rw [expected_surprisal_eq_infoGain_add_noise w K]
  have hnn : ∀ θ ∈ (Finset.univ : Finset Θ), 0 ≤ w.prob θ * H (K θ) :=
    fun θ _ => mul_nonneg (w.nonneg θ) (H_nonneg (K θ))
  constructor
  · intro h θ hθ
    have hsum : ∑ θ, w.prob θ * H (K θ) = 0 := by linarith
    have := (Finset.sum_eq_zero_iff_of_nonneg hnn).mp hsum θ (Finset.mem_univ θ)
    rcases mul_eq_zero.mp this with h0 | h0
    · exact absurd h0 hθ.ne'
    · exact h0
  · intro h
    have hsum : ∑ θ, w.prob θ * H (K θ) = 0 := by
      refine Finset.sum_eq_zero fun θ _ => ?_
      rcases (w.nonneg θ).eq_or_lt with h0 | hpos
      · rw [← h0, zero_mul]
      · rw [h θ hpos, mul_zero]
    linarith

/-! ### The "reveal" world: the observation IS the hypothesis -/

/-- Diagonal joint: hypothesis `θ ~ p`, observation `x = θ`. -/
noncomputable def FinDist.reveal [DecidableEq X] (p : FinDist X) : FinDist (X × X) :=
  FinDist.mixJoint p (fun θ => dirac θ)

theorem FinDist.fst_reveal [DecidableEq X] (p : FinDist X) : p.reveal.fst = p := by
  refine FinDist.ext fun x => ?_
  show ∑ θ, p.prob θ * (dirac θ).prob x = p.prob x
  simp [dirac_prob]

/-- First in-tree style witness of strictly positive mutual information:
    `I(reveal p) = H p`. -/
theorem mutualInfo_reveal [DecidableEq X] (p : FinDist X) :
    mutualInfo p.reveal = H p := by
  have h := expected_surprisal_eq_infoGain_add_noise p (fun θ => dirac θ)
  have hz : ∑ θ, p.prob θ * H (dirac θ) = 0 :=
    Finset.sum_eq_zero fun θ _ => by rw [H_dirac, mul_zero]
  have hf : (FinDist.mixJoint p (fun θ => dirac θ)).fst = p := FinDist.fst_reveal p
  rw [hz, add_zero, hf] at h
  exact h.symm

/-- **Noise-boredom is model-relative** (S3.5 against S3.8): two Bayesian
    observers face the SAME observation law (uniform white noise); one has
    zero expected Bayesian surprise, the other the maximum `log n`. -/
theorem noise_boredom_is_model_relative (X : Type) [Fintype X] [Nonempty X]
    [DecidableEq X] :
    ∃ d₁ d₂ : FinDist (X × X),
      d₁.fst = uniformDist X ∧ d₂.fst = uniformDist X ∧
      mutualInfo d₁ = 0 ∧ mutualInfo d₂ = Real.log (Fintype.card X) := by
  refine ⟨(uniformDist X).prod (uniformDist X), (uniformDist X).reveal,
    FinDist.fst_prod _ _, FinDist.fst_reveal _, mutualInfo_prod _ _, ?_⟩
  rw [mutualInfo_reveal, H_uniform_eq_log_card]

/-! ### Experiment choice: a surprisal-maximiser picks the coin -/

lemma skewCoin_ne_uniform : skewCoin ≠ uniformDist (Fin 2) := by
  intro h
  have h0 : skewCoin.prob 0 = (uniformDist (Fin 2)).prob 0 := by rw [h]
  simp [skewCoin, uniformDist] at h0

lemma H_skewCoin_lt_log_two : H skewCoin < Real.log 2 := by
  have hfull : ∀ i, 0 < (uniformDist (Fin 2)).prob i := fun i => by
    simp [uniformDist]
  have := gibbs_strict skewCoin (uniformDist (Fin 2)) hfull skewCoin_ne_uniform
  rwa [crossEntropy_skew_flat] at this

lemma H_skewCoin_pos : 0 < H skewCoin := by
  have hfull : ∀ i, 0 < (uniformDist (Fin 2)).prob i := fun i => by
    simp [uniformDist]
  -- H skew = log 2 - KL(skew ‖ flat) = 2 log 2 - (3/4) log 3 > 0  since 3^3 < 2^8
  have hk := klDivD_eq_crossEntropy_sub_H skewCoin (uniformDist (Fin 2)) hfull
  rw [crossEntropy_skew_flat, klDivD_skew_flat] at hk
  have h3 : Real.log 3 < 2 * Real.log 2 := by
    have : Real.log 3 < Real.log 4 := Real.log_lt_log (by norm_num) (by norm_num)
    have h4 : Real.log 4 = 2 * Real.log 2 := by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]; push_cast; ring
    linarith
  have hlog2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  linarith

/-- **A surprisal-maximiser and an information-gain-maximiser rank two
    experiments in opposite order.**
    Experiment A: a fair coin independent of the hypothesis (pure noise).
    Experiment B: read the hypothesis off directly (prior `(1/4, 3/4)`).
    Expected S4.1 reward: A > B.  Expected S4.3 reward: B > A = 0. -/
theorem surprisal_and_infoGain_rank_oppositely :
    ∃ dA dB : FinDist (Fin 2 × Fin 2),
      dA.snd = skewCoin ∧ dB.snd = skewCoin ∧
      H dB.fst < H dA.fst ∧ mutualInfo dA < mutualInfo dB := by
  refine ⟨(uniformDist (Fin 2)).prod skewCoin, skewCoin.reveal,
    FinDist.snd_prod _ _, FinDist.snd_mixJoint _ _, ?_, ?_⟩
  · rw [FinDist.fst_prod, FinDist.fst_reveal, H_uniform_eq_log_card]
    simpa using H_skewCoin_lt_log_two
  · rw [mutualInfo_prod, mutualInfo_reveal]
    exact H_skewCoin_pos

end PhysProof.InformationTheory

open PhysProof.InformationTheory in
#print axioms noise_boredom_is_model_relative
open PhysProof.InformationTheory in
#print axioms surprisal_and_infoGain_rank_oppositely
open PhysProof.InformationTheory in
#print axioms infoGain_eq_surprisal_iff
open PhysProof.InformationTheory in
#print axioms mutualInfo_reveal
