import PhysProof.Foundations.InformationTheory.JointDistribution

/-! Scoping file (designer, lens "adversary", 2026-10-04). Not a tracked module.

A7 (paper S3.12-3.13): "the observer's subjective description of the result is shorter than
the sum of the lengths of the descriptions of the parts, due to some previously unnoticed
regularity shared by the parts."
A8 (paper S3.5, S4.3): white noise is "boring"; the reward is "the relative entropy between
its prior and posterior".

`condSnd` / `bayesSurprise` are copied from `probes/shannon_01_bayes_surprise.lean`
(untracked) so that this file stands alone. -/

namespace SchmidhuberScope.Adversary

open PhysProof.InformationTheory
open Real Finset
open scoped BigOperators

variable {α β : Type*} [Fintype α] [Fintype β]

/-! ## A7. Subadditivity is generic; the reward is the transition -/

/-- For the observer whose model IS the joint, the whole is never longer than the parts:
    this holds for every joint source, so it marks nothing in particular. -/
theorem whole_le_parts (d : FinDist (α × β)) :
    crossEntropy d d ≤ crossEntropy d.fst d.fst + crossEntropy d.snd d.snd := by
  rw [crossEntropy_self', crossEntropy_self', crossEntropy_self']
  have := mutualInfo_nonneg d
  unfold mutualInfo at this
  linarith

/-- The reward for the insight (parts coded separately -> whole coded jointly) is exactly
    the mutual information of the parts. -/
theorem insight_reward_eq_mutualInfo (d : FinDist (α × β)) :
    crossEntropy d (d.fst.prod d.snd) - crossEntropy d d = mutualInfo d := by
  rw [crossEntropy_prod_marginals, crossEntropy_self']
  rfl

/-- A combination cannot be funnier than its simpler part is long. -/
theorem insight_reward_le_min (d : FinDist (α × β)) :
    crossEntropy d (d.fst.prod d.snd) - crossEntropy d d ≤ min (H d.fst) (H d.snd) := by
  rw [insight_reward_eq_mutualInfo]
  exact le_min (mutualInfo_le_H_left d) (mutualInfo_le_H_right d)

/-- Once the joint is known, no further model change yields positive expected progress. -/
theorem known_joint_no_progress (d q' : FinDist (α × β)) (hq' : ∀ x, 0 < q'.prob x) :
    crossEntropy d d - crossEntropy d q' ≤ 0 := by
  rw [crossEntropy_self']
  have := gibbs_inequality d q' hq'
  linarith

/-! ### Concrete joint used by A7 and A8: observation x hypothesis

Hypothesis `false` = "fair coin", `true` = "coin with P(false) = 3/4"; prior 1/2 each. -/

/-- Joint of (observation, hypothesis). -/
noncomputable def noiseOrBias : FinDist (Bool × Bool) where
  prob := fun x => match x with
    | (false, false) => 1 / 4
    | (true, false) => 1 / 4
    | (false, true) => 3 / 8
    | (true, true) => 1 / 8
  nonneg := by rintro ⟨a, b⟩; cases a <;> cases b <;> norm_num
  sum_one := by
    rw [Fintype.sum_prod_type]
    simp only [Fintype.sum_bool]
    norm_num

theorem noiseOrBias_fst (o : Bool) :
    noiseOrBias.fst.prob o = if o then 3 / 8 else 5 / 8 := by
  cases o <;> simp only [FinDist.fst_prob, Fintype.sum_bool, noiseOrBias] <;> norm_num

theorem noiseOrBias_snd (h : Bool) : noiseOrBias.snd.prob h = 1 / 2 := by
  cases h <;> simp only [FinDist.snd_prob, Fintype.sum_bool, noiseOrBias] <;> norm_num

theorem noiseOrBias_mutualInfo_pos : 0 < mutualInfo noiseOrBias := by
  rw [mutualInfo_eq_klDivD_prod]
  apply klDivD_pos
  · rintro ⟨a, b⟩
    rw [FinDist.prod_prob, noiseOrBias_fst, noiseOrBias_snd]
    cases a <;> norm_num
  · intro h
    have h1 := congrArg (fun d => d.prob (false, false)) h
    simp only [FinDist.prod_prob, noiseOrBias_fst, noiseOrBias_snd] at h1
    simp only [noiseOrBias] at h1
    norm_num at h1

/-- **Subadditive, known, and not funny.** For the observer who already holds the joint:
    the whole is strictly shorter than the sum of the parts, and no update is rewarded. -/
theorem subadditive_yet_no_fun :
    crossEntropy noiseOrBias noiseOrBias
        < crossEntropy noiseOrBias.fst noiseOrBias.fst + crossEntropy noiseOrBias.snd noiseOrBias.snd
      ∧ ∀ q' : FinDist (Bool × Bool), (∀ x, 0 < q'.prob x) →
          crossEntropy noiseOrBias noiseOrBias - crossEntropy noiseOrBias q' ≤ 0 := by
  refine ⟨?_, fun q' hq' => known_joint_no_progress _ q' hq'⟩
  rw [crossEntropy_self', crossEntropy_self', crossEntropy_self']
  have := noiseOrBias_mutualInfo_pos
  unfold mutualInfo at this
  linarith

/-- **Funny, and not subadditive.** Two independent skew coins: the whole costs exactly
    the sum of the parts (zero shared regularity), yet moving from the uniform model to the
    true one is strictly rewarded. -/
theorem fun_without_subadditivity :
    mutualInfo (skewCoin.prod skewCoin) = 0
      ∧ H (skewCoin.prod skewCoin) = H skewCoin + H skewCoin
      ∧ 0 < crossEntropy (skewCoin.prod skewCoin) (uniformDist (Fin 2 × Fin 2))
            - crossEntropy (skewCoin.prod skewCoin) (skewCoin.prod skewCoin) := by
  refine ⟨mutualInfo_prod _ _, H_prod _ _, ?_⟩
  have hfull : ∀ x, 0 < (uniformDist (Fin 2 × Fin 2)).prob x := by
    intro x; unfold uniformDist; positivity
  rw [crossEntropy_self', ← klDivD_eq_crossEntropy_sub_H _ _ hfull]
  apply klDivD_pos _ _ hfull
  intro h
  have h1 := congrArg (fun d => d.prob (0, 0)) h
  simp only [FinDist.prod_prob] at h1
  unfold skewCoin uniformDist at h1
  simp at h1

/-! ## A8. Noise is Bayes-surprising until it is believed to be noise -/

/-- Posterior over the second coordinate given the first is `a`. -/
noncomputable def condSnd (d : FinDist (α × β)) (a : α) (h : 0 < d.fst.prob a) : FinDist β where
  prob := fun b => d.prob (a, b) / d.fst.prob a
  nonneg := fun b => div_nonneg (d.nonneg _) h.le
  sum_one := by
    rw [← Finset.sum_div]
    exact div_self h.ne'

/-- Bayesian surprise of observation `a`: KL(posterior ‖ prior); `0` at zero evidence. -/
noncomputable def bayesSurprise (d : FinDist (α × β)) (a : α) : ℝ :=
  if h : 0 < d.fst.prob a then klDivD (condSnd d a h) d.snd else 0

theorem bayesSurprise_nonneg (d : FinDist (α × β)) (a : α) : 0 ≤ bayesSurprise d a := by
  unfold bayesSurprise
  by_cases h : 0 < d.fst.prob a
  · rw [dif_pos h]
    refine klDivD_nonneg_of_absolutelyContinuous _ _ fun b hb => ?_
    have hab : d.prob (a, b) = 0 := le_antisymm (hb ▸ d.prob_le_snd a b) (d.nonneg _)
    show d.prob (a, b) / d.fst.prob a = 0
    rw [hab, zero_div]
  · rw [dif_neg h]

/-- **Counter-model.** A learner that has not yet ruled out a biased coin is strictly
    surprised (KL > 0) by EITHER outcome of a flip, so also by every flip of a truly fair
    coin. -/
theorem noise_bayesSurprise_pos (o : Bool) : 0 < bayesSurprise noiseOrBias o := by
  have hpos : 0 < noiseOrBias.fst.prob o := by
    rw [noiseOrBias_fst]; cases o <;> norm_num
  unfold bayesSurprise
  rw [dif_pos hpos]
  apply klDivD_pos
  · intro b; rw [noiseOrBias_snd]; norm_num
  · intro h
    have h1 := congrArg (fun q => q.prob false) h
    simp only [noiseOrBias_snd] at h1
    change noiseOrBias.prob (o, false) / noiseOrBias.fst.prob o = 1 / 2 at h1
    rw [noiseOrBias_fst] at h1
    cases o <;> simp only [noiseOrBias] at h1 <;> norm_num at h1

/-- Expected surprise under the TRUE source (a fair coin), not under the learner's mixture. -/
theorem noise_expected_surprise_pos_under_truth :
    0 < ∑ o : Bool, (uniformDist Bool).prob o * bayesSurprise noiseOrBias o := by
  apply Finset.sum_pos
  · intro o _
    apply mul_pos
    · unfold uniformDist; positivity
    · exact noise_bayesSurprise_pos o
  · exact Finset.univ_nonempty

/-- **Corrected statement, pointwise.** If the learner's own model makes the observation
    independent of the hypothesis, every observation has zero Bayesian surprise. -/
theorem bayesSurprise_prod (p : FinDist α) (q : FinDist β) (a : α) :
    bayesSurprise (p.prod q) a = 0 := by
  unfold bayesSurprise
  by_cases h : 0 < (p.prod q).fst.prob a
  · rw [dif_pos h]
    have hpa : (p.prod q).fst.prob a = p.prob a := by rw [FinDist.fst_prod]
    have hpost : condSnd (p.prod q) a h = (p.prod q).snd := by
      refine FinDist.ext fun b => ?_
      show (p.prod q).prob (a, b) / (p.prod q).fst.prob a = (p.prod q).snd.prob b
      rw [hpa, FinDist.snd_prod, FinDist.prod_prob]
      have hne : p.prob a ≠ 0 := by rw [← hpa]; exact h.ne'
      field_simp
    rw [hpost]
    exact klDivD_self _
  · rw [dif_neg h]

/-- Expected Bayesian surprise is mutual information (restated from the shannon scoping
    file so that the iff below is self-contained). -/
theorem expected_bayesSurprise_eq_mutualInfo (d : FinDist (α × β)) :
    ∑ a, d.fst.prob a * bayesSurprise d a = mutualInfo d := by
  rw [mutualInfo_eq_klDivD_prod]
  unfold klDivD
  rw [Fintype.sum_prod_type]
  refine Finset.sum_congr rfl fun a _ => ?_
  unfold bayesSurprise
  by_cases h : 0 < d.fst.prob a
  · rw [dif_pos h]
    unfold klDivD
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun b _ => ?_
    show d.fst.prob a * (d.prob (a, b) / d.fst.prob a
        * Real.log (d.prob (a, b) / d.fst.prob a / d.snd.prob b))
      = d.prob (a, b) * Real.log (d.prob (a, b) / (d.fst.prob a * d.snd.prob b))
    rw [div_div]
    field_simp
  · rw [dif_neg h]
    have h0 : d.fst.prob a = 0 := le_antisymm (not_lt.mp h) (d.fst.nonneg a)
    rw [mul_zero]
    symm
    refine Finset.sum_eq_zero fun b _ => ?_
    have hb : d.prob (a, b) = 0 := le_antisymm (h0 ▸ d.prob_le_fst a b) (d.nonneg _)
    rw [hb, zero_mul]

/-- **Corrected statement, iff.** Every observation is Bayes-boring exactly when the
    learner's own joint carries zero mutual information between observation and
    hypothesis. Boredom is a property of the learner's model class, not of "noise". -/
theorem bayes_boring_iff_mutualInfo_zero (d : FinDist (α × β)) :
    (∀ a, bayesSurprise d a = 0) ↔ mutualInfo d = 0 := by
  rw [← expected_bayesSurprise_eq_mutualInfo]
  constructor
  · intro h
    exact Finset.sum_eq_zero fun a _ => by rw [h a, mul_zero]
  · intro h a
    have hterm : ∀ a ∈ (Finset.univ : Finset α), 0 ≤ d.fst.prob a * bayesSurprise d a :=
      fun a _ => mul_nonneg (d.fst.nonneg a) (bayesSurprise_nonneg d a)
    have h0 := (Finset.sum_eq_zero_iff_of_nonneg hterm).mp h a (Finset.mem_univ a)
    by_cases hpa : 0 < d.fst.prob a
    · rcases mul_eq_zero.mp h0 with h1 | h1
      · exact absurd h1 hpa.ne'
      · exact h1
    · unfold bayesSurprise; rw [dif_neg hpa]

/-! ### Direction trap for "the relative entropy between its prior and posterior" -/

/-- Deterministic hypotheses, one observation rules one out: posterior = point mass.
    KL(posterior ‖ prior) is one bit; the in-tree `klDivD prior posterior` is NEGATIVE
    (the true value is +infinity; `x / 0 = 0` and `log 0 = 0` in Lean). -/
theorem kl_direction_trap :
    klDivD (dirac false) (uniformDist Bool) = Real.log 2
      ∧ klDivD (uniformDist Bool) (dirac false) < 0 := by
  constructor
  · unfold klDivD
    rw [Fintype.sum_bool]
    simp [uniformDist]
  · unfold klDivD
    rw [Fintype.sum_bool]
    simp only [uniformDist, dirac_prob, Fintype.card_bool]
    norm_num
    have hlog : (0 : ℝ) < Real.log 2 := Real.log_pos (by norm_num)
    have h2 : Real.log (1 / 2) = - Real.log 2 := by rw [one_div, Real.log_inv]
    rw [h2]
    linarith

end SchmidhuberScope.Adversary

#print axioms SchmidhuberScope.Adversary.whole_le_parts
#print axioms SchmidhuberScope.Adversary.insight_reward_eq_mutualInfo
#print axioms SchmidhuberScope.Adversary.insight_reward_le_min
#print axioms SchmidhuberScope.Adversary.subadditive_yet_no_fun
#print axioms SchmidhuberScope.Adversary.fun_without_subadditivity
#print axioms SchmidhuberScope.Adversary.noise_bayesSurprise_pos
#print axioms SchmidhuberScope.Adversary.noise_expected_surprise_pos_under_truth
#print axioms SchmidhuberScope.Adversary.bayesSurprise_prod
#print axioms SchmidhuberScope.Adversary.bayes_boring_iff_mutualInfo_zero
#print axioms SchmidhuberScope.Adversary.kl_direction_trap
