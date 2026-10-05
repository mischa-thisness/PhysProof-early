import PhysProof.Foundations.InformationTheory.JointDistribution

/-! Scoping file for candidate c09 (prober, 2026-10-04).  NOT library code, not a tracked module.

Schmidhuber 2009 (J. SICE 48(1) 21-32), S3.5 "white noise is boring" read against S3.8
"the subjective observer as a parameter", and S4.3 "the relative entropy between its prior
and posterior".

Consolidates `design_bayesian_core_02_witnesses.lean` (channel joint, reveal world, the
two-observer witness) and `design_adversary_05_shannon.lean` (joint-form reward, the iff, the
concrete joint, the direction trap) into one self-contained file, and adds (new in this file):
`bayesSurprise_reveal`, `bayesSurprise_reveal_uniform`, `mutualInfo_le_log_card_fst`,
`mutualInfo_eq_zero_of_card_fst_eq_one`, `noise_boredom_is_model_relative_strict`,
`noise_boredom_pointwise`, `no_separation_at_card_one`, `noiseOrBias_fst_ne_uniform`.

New definitions (design decisions): `mixJoint`, `reveal`, `condSnd`, `bayesSurprise`,
`noiseOrBias`.  Everything else is in-tree (`FinDist`, `H`, `klDivD`, `mutualInfo`,
`uniformDist`, `dirac`, `FinDist.prod/fst/snd`). -/

namespace SchmidhuberScope.C09

open PhysProof.InformationTheory
open Real Finset
open scoped BigOperators

/-! ## 1. Channel joint and the "reveal" world -/

section Channel
variable {X Θ : Type*} [Fintype X] [Fintype Θ]

/-- Joint over (observation, hypothesis) from a prior `w` and a likelihood `K`. -/
noncomputable def mixJoint (w : FinDist Θ) (K : Θ → FinDist X) : FinDist (X × Θ) where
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

theorem snd_mixJoint (w : FinDist Θ) (K : Θ → FinDist X) : (mixJoint w K).snd = w := by
  refine FinDist.ext fun θ => ?_
  show ∑ x, w.prob θ * (K θ).prob x = w.prob θ
  rw [← Finset.mul_sum, (K θ).sum_one, mul_one]

theorem H_mixJoint (w : FinDist Θ) (K : Θ → FinDist X) :
    H (mixJoint w K) = H w + ∑ θ, w.prob θ * H (K θ) := by
  unfold H
  rw [Fintype.sum_prod_type_right]
  have h1 : ∀ θ ∈ (Finset.univ : Finset Θ),
      ∑ x, Real.negMulLog ((mixJoint w K).prob (x, θ))
        = Real.negMulLog (w.prob θ)
          + w.prob θ * ∑ x, Real.negMulLog ((K θ).prob x) := by
    intro θ _
    have hterm : ∀ x ∈ (Finset.univ : Finset X),
        Real.negMulLog ((mixJoint w K).prob (x, θ))
          = (K θ).prob x * Real.negMulLog (w.prob θ)
            + w.prob θ * Real.negMulLog ((K θ).prob x) :=
      fun x _ => Real.negMulLog_mul (w.prob θ) ((K θ).prob x)
    rw [Finset.sum_congr rfl hterm, Finset.sum_add_distrib, ← Finset.sum_mul,
      (K θ).sum_one, one_mul, ← Finset.mul_sum]
  rw [Finset.sum_congr rfl h1, Finset.sum_add_distrib]

/-- Chain rule (c07): expected surprisal = expected information gain + expected noise. -/
theorem expected_surprisal_eq_infoGain_add_noise (w : FinDist Θ) (K : Θ → FinDist X) :
    H (mixJoint w K).fst = mutualInfo (mixJoint w K) + ∑ θ, w.prob θ * H (K θ) := by
  unfold mutualInfo
  rw [snd_mixJoint, H_mixJoint]
  ring

/-- Diagonal joint: hypothesis `θ ~ p`, observation `x = θ` (one point-mass hypothesis per
    outcome). -/
noncomputable def reveal [DecidableEq X] (p : FinDist X) : FinDist (X × X) :=
  mixJoint p (fun θ => dirac θ)

theorem reveal_prob [DecidableEq X] (p : FinDist X) (x θ : X) :
    (reveal p).prob (x, θ) = if x = θ then p.prob θ else 0 := by
  show p.prob θ * (dirac θ).prob x = _
  rw [dirac_prob]; split <;> simp

theorem fst_reveal [DecidableEq X] (p : FinDist X) : (reveal p).fst = p := by
  refine FinDist.ext fun x => ?_
  show ∑ θ, p.prob θ * (dirac θ).prob x = p.prob x
  simp [dirac_prob]

theorem snd_reveal [DecidableEq X] (p : FinDist X) : (reveal p).snd = p := snd_mixJoint _ _

theorem mutualInfo_reveal [DecidableEq X] (p : FinDist X) : mutualInfo (reveal p) = H p := by
  have h := expected_surprisal_eq_infoGain_add_noise p (fun θ => dirac θ)
  have hz : ∑ θ, p.prob θ * H (dirac θ) = 0 :=
    Finset.sum_eq_zero fun θ _ => by rw [H_dirac, mul_zero]
  have hf : (mixJoint p (fun θ => dirac θ)).fst = p := fst_reveal p
  rw [hz, add_zero, hf] at h
  exact h.symm

end Channel

/-! ## 2. Two observers, one observation law -/

/-- **Noise-boredom is model-relative** (S3.5 against S3.8): two Bayesian observers whose
    observation law is the SAME uniform white noise; one has zero expected Bayesian surprise,
    the other `log |X|`. -/
theorem noise_boredom_is_model_relative (X : Type) [Fintype X] [Nonempty X] [DecidableEq X] :
    ∃ d₁ d₂ : FinDist (X × X), d₁.fst = uniformDist X ∧ d₂.fst = uniformDist X ∧
      mutualInfo d₁ = 0 ∧ mutualInfo d₂ = Real.log (Fintype.card X) := by
  refine ⟨(uniformDist X).prod (uniformDist X), reveal (uniformDist X),
    FinDist.fst_prod _ _, fst_reveal _, mutualInfo_prod _ _, ?_⟩
  rw [mutualInfo_reveal, H_uniform_eq_log_card]

variable {α β : Type*} [Fintype α] [Fintype β]

/-- The two observers above are the two EXTREMES: no joint has more mutual information than
    `log` of the observation alphabet size. -/
theorem mutualInfo_le_log_card_fst (d : FinDist (α × β)) :
    mutualInfo d ≤ Real.log (Fintype.card α) :=
  (mutualInfo_le_H_left d).trans (H_le_log_card d.fst)

/-- **Degenerate model.** On a one-point observation alphabet every observer is bored. -/
theorem mutualInfo_eq_zero_of_card_fst_eq_one (d : FinDist (α × β))
    (h : Fintype.card α = 1) : mutualInfo d = 0 := by
  have h1 := mutualInfo_le_log_card_fst d
  rw [h, Nat.cast_one, Real.log_one] at h1
  exact le_antisymm h1 (mutualInfo_nonneg d)

/-- Hence the separation of `noise_boredom_is_model_relative` is NOT available at
    `card X = 1`: the hypothesis `2 ≤ card X` of the strict version is necessary. -/
theorem no_separation_at_card_one (X : Type) [Fintype X] (h : Fintype.card X = 1)
    (d₁ d₂ : FinDist (X × X)) : mutualInfo d₁ = mutualInfo d₂ := by
  rw [mutualInfo_eq_zero_of_card_fst_eq_one d₁ h, mutualInfo_eq_zero_of_card_fst_eq_one d₂ h]

/-- **Strict version.** With at least two outcomes the two observers genuinely differ. -/
theorem noise_boredom_is_model_relative_strict (X : Type) [Fintype X] [Nonempty X]
    [DecidableEq X] (h2 : 2 ≤ Fintype.card X) :
    ∃ d₁ d₂ : FinDist (X × X), d₁.fst = uniformDist X ∧ d₂.fst = uniformDist X ∧
      mutualInfo d₁ = 0 ∧ 0 < mutualInfo d₂ := by
  obtain ⟨d₁, d₂, h1, h2', h3, h4⟩ := noise_boredom_is_model_relative X
  refine ⟨d₁, d₂, h1, h2', h3, ?_⟩
  rw [h4]
  apply Real.log_pos
  have : (2 : ℝ) ≤ (Fintype.card X : ℝ) := by exact_mod_cast h2
  linarith


/-! ## 3. Joint-form reward, the iff, the concrete joint, the direction trap -/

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


/-! ## 4. Pointwise form of the two-observer witness (new in this file) -/

section Pointwise
variable {X : Type*} [Fintype X] [DecidableEq X]

/-- In the reveal world the Bayesian surprise of outcome `x` is its full surprisal
    `-log p(x)`: nothing of the observation is "noise" for this observer. -/
theorem bayesSurprise_reveal (p : FinDist X) (x : X) (hx : 0 < p.prob x) :
    bayesSurprise (reveal p) x = - Real.log (p.prob x) := by
  have hpos : 0 < (reveal p).fst.prob x := by rw [fst_reveal]; exact hx
  unfold bayesSurprise
  rw [dif_pos hpos]
  have hpost : condSnd (reveal p) x hpos = dirac x := by
    refine FinDist.ext fun θ => ?_
    show (reveal p).prob (x, θ) / (reveal p).fst.prob x = (dirac x).prob θ
    rw [reveal_prob, fst_reveal, dirac_prob]
    by_cases h : x = θ
    · subst h; simp [hx.ne']
    · have h' : ¬ θ = x := fun e => h e.symm
      simp [h, h']
  rw [hpost, snd_reveal]
  unfold klDivD
  rw [Finset.sum_eq_single x]
  · simp [Real.log_inv]
  · intro b _ hb; simp [hb]
  · intro h; exact absurd (Finset.mem_univ x) h

theorem bayesSurprise_reveal_uniform [Nonempty X] (x : X) :
    bayesSurprise (reveal (uniformDist X)) x = Real.log (Fintype.card X) := by
  have hx : 0 < (uniformDist X).prob x := by unfold uniformDist; positivity
  rw [bayesSurprise_reveal _ x hx]
  simp [uniformDist, Real.log_inv]

/-- **Pointwise two-observer statement.** Same uniform observation law; observer 1 has zero
    Bayesian surprise at EVERY outcome, observer 2 has `log |X|` at EVERY outcome. -/
theorem noise_boredom_pointwise (X : Type) [Fintype X] [Nonempty X] [DecidableEq X] :
    ∃ d₁ d₂ : FinDist (X × X), d₁.fst = uniformDist X ∧ d₂.fst = uniformDist X ∧
      (∀ x, bayesSurprise d₁ x = 0) ∧
      (∀ x, bayesSurprise d₂ x = Real.log (Fintype.card X)) :=
  ⟨(uniformDist X).prod (uniformDist X), reveal (uniformDist X),
    FinDist.fst_prod _ _, fst_reveal _, fun x => bayesSurprise_prod _ _ x,
    fun x => bayesSurprise_reveal_uniform x⟩

end Pointwise

/-- **Scope note, kernel-checked.** The learner `noiseOrBias` does NOT itself predict a fair
    coin (its evidence is 5/8, 3/8); "surprised by every flip of a truly fair coin" is a
    statement about a source outside the learner's own marginal. -/
theorem noiseOrBias_fst_ne_uniform : noiseOrBias.fst ≠ uniformDist Bool := by
  intro h
  have h1 := congrArg (fun d => d.prob false) h
  simp only [noiseOrBias_fst] at h1
  simp [uniformDist] at h1
  norm_num at h1

end SchmidhuberScope.C09

#print axioms SchmidhuberScope.C09.mutualInfo_reveal
#print axioms SchmidhuberScope.C09.noise_boredom_is_model_relative
#print axioms SchmidhuberScope.C09.mutualInfo_le_log_card_fst
#print axioms SchmidhuberScope.C09.mutualInfo_eq_zero_of_card_fst_eq_one
#print axioms SchmidhuberScope.C09.no_separation_at_card_one
#print axioms SchmidhuberScope.C09.noise_boredom_is_model_relative_strict
#print axioms SchmidhuberScope.C09.noiseOrBias_mutualInfo_pos
#print axioms SchmidhuberScope.C09.bayesSurprise_nonneg
#print axioms SchmidhuberScope.C09.noise_bayesSurprise_pos
#print axioms SchmidhuberScope.C09.noise_expected_surprise_pos_under_truth
#print axioms SchmidhuberScope.C09.bayesSurprise_prod
#print axioms SchmidhuberScope.C09.expected_bayesSurprise_eq_mutualInfo
#print axioms SchmidhuberScope.C09.bayes_boring_iff_mutualInfo_zero
#print axioms SchmidhuberScope.C09.kl_direction_trap
#print axioms SchmidhuberScope.C09.bayesSurprise_reveal
#print axioms SchmidhuberScope.C09.bayesSurprise_reveal_uniform
#print axioms SchmidhuberScope.C09.noise_boredom_pointwise
#print axioms SchmidhuberScope.C09.noiseOrBias_fst_ne_uniform
