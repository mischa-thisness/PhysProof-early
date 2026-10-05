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

/-! # Skeptic additions for c09 (2026-10-04).  NOT library code.

Everything above this line is a verbatim copy of `c09.lean` lines 1-377 (the prober's file,
minus its `#print axioms` block), so the statements attacked are the statements as they stand.
Everything below is the skeptic's. -/

namespace SchmidhuberScope.C09Skeptic

open PhysProof.InformationTheory
open SchmidhuberScope.C09
open Real Finset
open scoped BigOperators

/-! ## S1. The `[DecidableEq X]` binder and the `Type` universe are not needed -/

theorem noise_boredom_no_deceq (X : Type*) [Fintype X] [Nonempty X] :
    ∃ d₁ d₂ : FinDist (X × X), d₁.fst = uniformDist X ∧ d₂.fst = uniformDist X ∧
      mutualInfo d₁ = 0 ∧ mutualInfo d₂ = Real.log (Fintype.card X) := by
  classical
  refine ⟨(uniformDist X).prod (uniformDist X), reveal (uniformDist X),
    FinDist.fst_prod _ _, fst_reveal _, mutualInfo_prod _ _, ?_⟩
  rw [mutualInfo_reveal, H_uniform_eq_log_card]

/-! ## S2. Uniformity ("noise") plays no role: the same two observers exist for EVERY law -/

theorem surprise_range_any_law {X : Type*} [Fintype X] (p : FinDist X) :
    ∃ d₁ d₂ : FinDist (X × X), d₁.fst = p ∧ d₂.fst = p ∧
      mutualInfo d₁ = 0 ∧ mutualInfo d₂ = H p := by
  classical
  exact ⟨p.prod p, reveal p, FinDist.fst_prod _ _, fst_reveal _, mutualInfo_prod _ _,
    mutualInfo_reveal p⟩

/-! ## S3. The sharp statement: a law is boring for EVERY observer iff it is deterministic -/

/-- Bayes-boredom is observer-independent exactly for zero-entropy observation laws
    (the dark room).  Everything else, noise or not, is observer-relative. -/
theorem boring_for_every_observer_iff {X : Type*} [Fintype X] (p : FinDist X) :
    (∀ d : FinDist (X × X), d.fst = p → mutualInfo d = 0) ↔ H p = 0 := by
  classical
  constructor
  · intro h
    have h1 := h (reveal p) (fst_reveal p)
    rwa [mutualInfo_reveal] at h1
  · intro h d hd
    have h1 := mutualInfo_le_H_left d
    rw [hd, h] at h1
    exact le_antisymm h1 (mutualInfo_nonneg d)

/-- The `←` half holds over every hypothesis space, not only `Θ = X`. -/
theorem boring_for_every_observer_of_H_zero {X Θ : Type*} [Fintype X] [Fintype Θ]
    (p : FinDist X) (h : H p = 0) (d : FinDist (X × Θ)) (hd : d.fst = p) :
    mutualInfo d = 0 := by
  have h1 := mutualInfo_le_H_left d
  rw [hd, h] at h1
  exact le_antisymm h1 (mutualInfo_nonneg d)

/-- Dark room: every observer is bored (one-hot observation law). -/
theorem dark_room_boring_for_every_observer {X Θ : Type*} [Fintype X] [Fintype Θ]
    [DecidableEq X] (x₀ : X) (d : FinDist (X × Θ)) (hd : d.fst = dirac x₀) :
    mutualInfo d = 0 :=
  boring_for_every_observer_of_H_zero (dirac x₀) (H_dirac x₀) d hd

/-! ## S4. The hypothesis-count price: the dual bound the prober's file omits -/

section Price
variable {α β : Type*} [Fintype α] [Fintype β]

theorem mutualInfo_le_log_card_snd (d : FinDist (α × β)) :
    mutualInfo d ≤ Real.log (Fintype.card β) :=
  (mutualInfo_le_H_right d).trans (H_le_log_card d.snd)

/-- Any observer attaining the maximal surprise `log |X|` needs at least `|X|` hypotheses:
    the memoriser is FORCED, not merely one available witness. -/
theorem max_surprise_forces_card (d : FinDist (α × β))
    (h : mutualInfo d = Real.log (Fintype.card α)) :
    Fintype.card α ≤ Fintype.card β := by
  have h1 := mutualInfo_le_log_card_snd d
  rw [h] at h1
  have hα : (0 : ℝ) < Fintype.card α := by exact_mod_cast d.fst.card_pos
  have hβ : (0 : ℝ) < Fintype.card β := by exact_mod_cast d.snd.card_pos
  have h2 : (Fintype.card α : ℝ) ≤ Fintype.card β := (Real.log_le_log_iff hα hβ).mp h1
  exact_mod_cast h2

/-- A one-hypothesis observer is bored by everything. -/
theorem one_hypothesis_bored (d : FinDist (α × β)) (h : Fintype.card β = 1) :
    mutualInfo d = 0 := by
  have h1 := mutualInfo_le_log_card_snd d
  rw [h, Nat.cast_one, Real.log_one] at h1
  exact le_antisymm h1 (mutualInfo_nonneg d)

/-! ## S6. Pointwise upper bound: Bayesian surprise never exceeds Shannon surprisal -/

theorem bayesSurprise_le_surprisal (d : FinDist (α × β)) (a : α) (h : 0 < d.fst.prob a) :
    bayesSurprise d a ≤ - Real.log (d.fst.prob a) := by
  unfold bayesSurprise
  rw [dif_pos h]
  unfold klDivD
  have key : ∀ b ∈ (Finset.univ : Finset β),
      (condSnd d a h).prob b * Real.log ((condSnd d a h).prob b / d.snd.prob b)
        ≤ (condSnd d a h).prob b * (- Real.log (d.fst.prob a)) := by
    intro b _
    show d.prob (a, b) / d.fst.prob a
          * Real.log (d.prob (a, b) / d.fst.prob a / d.snd.prob b)
        ≤ d.prob (a, b) / d.fst.prob a * (- Real.log (d.fst.prob a))
    rcases (d.nonneg (a, b)).eq_or_lt with h0 | hpos
    · rw [← h0]; simp
    · have hs : 0 < d.snd.prob b := lt_of_lt_of_le hpos (d.prob_le_snd a b)
      refine mul_le_mul_of_nonneg_left ?_ (div_nonneg hpos.le h.le)
      rw [← Real.log_inv]
      refine Real.log_le_log (by positivity) ?_
      rw [div_div, div_le_iff₀ (mul_pos h hs), ← mul_assoc, inv_mul_cancel₀ h.ne', one_mul]
      exact d.prob_le_snd a b
  calc ∑ b, (condSnd d a h).prob b * Real.log ((condSnd d a h).prob b / d.snd.prob b)
      ≤ ∑ b, (condSnd d a h).prob b * (- Real.log (d.fst.prob a)) := Finset.sum_le_sum key
    _ = - Real.log (d.fst.prob a) := by
        rw [← Finset.sum_mul, (condSnd d a h).sum_one, one_mul]

/-! ## S7. Equality case of Gibbs under absolute continuity; pointwise and global iff -/

theorem klDivD_eq_zero_iff_of_ac (p q : FinDist α)
    (hac : ∀ i, q.prob i = 0 → p.prob i = 0) : klDivD p q = 0 ↔ p = q := by
  constructor
  · intro h0
    have hnn : ∀ i ∈ (Finset.univ : Finset α),
        0 ≤ p.prob i * Real.log (p.prob i / q.prob i) - (p.prob i - q.prob i) := by
      intro i _
      rcases (q.nonneg i).eq_or_lt with hqi | hqi
      · rw [← hqi, hac i hqi.symm]; simp
      · exact sub_nonneg.mpr (sub_le_mul_log_div (p.nonneg i) hqi)
    have hslack : ∑ i, (p.prob i * Real.log (p.prob i / q.prob i)
        - (p.prob i - q.prob i)) = 0 := by
      rw [Finset.sum_sub_distrib]
      have h1 : ∑ i, (p.prob i - q.prob i) = 0 := by
        rw [Finset.sum_sub_distrib, p.sum_one, q.sum_one]; norm_num
      have h2 : ∑ i, p.prob i * Real.log (p.prob i / q.prob i) = 0 := h0
      rw [h1, h2]; norm_num
    have hall := (Finset.sum_eq_zero_iff_of_nonneg hnn).mp hslack
    refine FinDist.ext fun i => ?_
    have hi := hall i (Finset.mem_univ i)
    rcases (q.nonneg i).eq_or_lt with hqi | hqi
    · rw [← hqi, hac i hqi.symm]
    · have hiq : p.prob i * Real.log (p.prob i / q.prob i) = p.prob i - q.prob i := by
        linarith [hi]
      rcases (p.nonneg i).eq_or_lt with hpi | hpi
      · exfalso
        rw [← hpi] at hiq
        simp only [zero_mul, zero_sub] at hiq
        linarith
      · by_contra hne
        exact absurd hiq (ne_of_gt (by linarith [sub_lt_mul_log_div hpi hqi hne]))
  · rintro rfl
    exact klDivD_self p

/-- **Pointwise characterisation** (subsumes `bayesSurprise_prod`, `noise_bayesSurprise_pos`
    and the prober's iff): observation `a` is Bayes-boring iff row `a` of the joint is the
    product of the marginals.  No positivity hypothesis: the zero-evidence convention agrees. -/
theorem bayesSurprise_eq_zero_iff (d : FinDist (α × β)) (a : α) :
    bayesSurprise d a = 0 ↔ ∀ b, d.prob (a, b) = d.fst.prob a * d.snd.prob b := by
  unfold bayesSurprise
  by_cases h : 0 < d.fst.prob a
  · rw [dif_pos h]
    have hac : ∀ b, d.snd.prob b = 0 → (condSnd d a h).prob b = 0 := by
      intro b hb
      have hab : d.prob (a, b) = 0 := le_antisymm (hb ▸ d.prob_le_snd a b) (d.nonneg _)
      show d.prob (a, b) / d.fst.prob a = 0
      rw [hab, zero_div]
    rw [klDivD_eq_zero_iff_of_ac _ _ hac]
    constructor
    · intro heq b
      have hb := congrArg (fun q => q.prob b) heq
      change d.prob (a, b) / d.fst.prob a = d.snd.prob b at hb
      rw [div_eq_iff h.ne'] at hb
      rw [hb]; ring
    · intro hrow
      refine FinDist.ext fun b => ?_
      show d.prob (a, b) / d.fst.prob a = d.snd.prob b
      rw [div_eq_iff h.ne', hrow b]; ring
  · rw [dif_neg h]
    have h0 : d.fst.prob a = 0 := le_antisymm (not_lt.mp h) (d.fst.nonneg a)
    refine ⟨fun _ b => ?_, fun _ => rfl⟩
    have hb : d.prob (a, b) = 0 := le_antisymm (h0 ▸ d.prob_le_fst a b) (d.nonneg _)
    rw [hb, h0, zero_mul]

/-- The third equivalent the prober's iff leaves out: independence. -/
theorem bayes_boring_iff_indep (d : FinDist (α × β)) :
    (∀ a, bayesSurprise d a = 0) ↔ d = d.fst.prod d.snd := by
  constructor
  · intro h
    refine FinDist.ext fun x => ?_
    obtain ⟨a, b⟩ := x
    rw [FinDist.prod_prob]
    exact (bayesSurprise_eq_zero_iff d a).mp (h a) b
  · intro h a
    rw [bayesSurprise_eq_zero_iff]
    intro b
    have hb := congrArg (fun q => q.prob (a, b)) h
    simpa [FinDist.prod_prob] using hb

theorem mutualInfo_eq_zero_iff_indep (d : FinDist (α × β)) :
    mutualInfo d = 0 ↔ d = d.fst.prod d.snd :=
  (bayes_boring_iff_mutualInfo_zero d).symm.trans (bayes_boring_iff_indep d)

end Price

/-! ## S5. The memoriser's surprise IS the cost of naming its hypothesis -/

section Reveal
variable {X : Type*} [Fintype X] [DecidableEq X]

/-- In the reveal world the Bayesian surprise at `x` equals `-log prior(θ = x)`. -/
theorem bayesSurprise_reveal_eq_model_cost (p : FinDist X) (x : X) (hx : 0 < p.prob x) :
    bayesSurprise (reveal p) x = - Real.log ((reveal p).snd.prob x) := by
  rw [bayesSurprise_reveal p x hx, snd_reveal]

/-- Two-part accounting: code length before = (name the hypothesis) + (residual given it).
    The residual is zero, the naming cost is the whole surprisal: NET saving zero. -/
theorem reveal_two_part_no_net_saving (p : FinDist X) (x : X) :
    - Real.log ((reveal p).fst.prob x)
      = - Real.log ((reveal p).snd.prob x) + - Real.log ((dirac x).prob x) := by
  rw [fst_reveal, snd_reveal]
  simp

/-- So: surprise minus hypothesis-naming cost is zero at every outcome. -/
theorem reveal_surprise_minus_model_cost (p : FinDist X) (x : X) (hx : 0 < p.prob x) :
    bayesSurprise (reveal p) x - (- Real.log ((reveal p).snd.prob x)) = 0 := by
  rw [bayesSurprise_reveal_eq_model_cost p x hx]; ring

/-- The reveal observer attains the pointwise upper bound of S6 with equality. -/
theorem reveal_attains_surprisal (p : FinDist X) (x : X) (hx : 0 < p.prob x) :
    bayesSurprise (reveal p) x = - Real.log ((reveal p).fst.prob x) := by
  rw [bayesSurprise_reveal p x hx, fst_reveal]

end Reveal

/-! ## S8. The general coin learner: "has not ruled out a biased coin" at ANY prior weight -/

section Coin
variable {Θ : Type*} [Fintype Θ]

theorem fst_mixJoint_prob {X : Type*} [Fintype X] (w : FinDist Θ) (K : Θ → FinDist X) (x : X) :
    (mixJoint w K).fst.prob x = ∑ θ, w.prob θ * (K θ).prob x := rfl

/-- Any Bayesian coin learner whose prior supports two hypotheses with different biases is
    strictly surprised by BOTH outcomes.  Holds at every prior weight, so (posterior weights
    staying positive) at every step of a sequence, not just at the first flip with prior 1/2. -/
theorem coin_learner_surprised (w : FinDist Θ) (K : Θ → FinDist Bool) (θ₁ θ₂ : Θ)
    (h1 : 0 < w.prob θ₁) (h2 : 0 < w.prob θ₂) (hK : K θ₁ ≠ K θ₂) (o : Bool) :
    0 < bayesSurprise (mixJoint w K) o := by
  refine lt_of_le_of_ne (bayesSurprise_nonneg _ _) fun h0 => hK ?_
  have hrow := (bayesSurprise_eq_zero_iff (mixJoint w K) o).mp h0.symm
  rw [snd_mixJoint] at hrow
  have e1 : (K θ₁).prob o = (mixJoint w K).fst.prob o := by
    have := hrow θ₁
    change w.prob θ₁ * (K θ₁).prob o = (mixJoint w K).fst.prob o * w.prob θ₁ at this
    have h' : w.prob θ₁ * (K θ₁).prob o = w.prob θ₁ * (mixJoint w K).fst.prob o := by
      rw [this]; ring
    exact mul_left_cancel₀ h1.ne' h'
  have e2 : (K θ₂).prob o = (mixJoint w K).fst.prob o := by
    have := hrow θ₂
    change w.prob θ₂ * (K θ₂).prob o = (mixJoint w K).fst.prob o * w.prob θ₂ at this
    have h' : w.prob θ₂ * (K θ₂).prob o = w.prob θ₂ * (mixJoint w K).fst.prob o := by
      rw [this]; ring
    exact mul_left_cancel₀ h2.ne' h'
  have e : (K θ₁).prob o = (K θ₂).prob o := e1.trans e2.symm
  have s1 := (K θ₁).sum_one
  have s2 := (K θ₂).sum_one
  rw [Fintype.sum_bool] at s1 s2
  refine FinDist.ext fun b => ?_
  cases o <;> cases b <;> linarith

/-- The prober's `noiseOrBias` is the instance `w = (1/2, 1/2)`, biases `1/2` and `3/4`;
    here is a different instance (prior 999/1000 on "fair") to show the weight is immaterial
    as long as it is not 0 or 1.  Non-vacuity witness for `coin_learner_surprised`. -/
noncomputable def skewPrior : FinDist Bool where
  prob := fun b => if b then 1 / 1000 else 999 / 1000
  nonneg := fun b => by cases b <;> norm_num
  sum_one := by rw [Fintype.sum_bool]; norm_num

noncomputable def biasedCoin : FinDist Bool where
  prob := fun b => if b then 1 / 4 else 3 / 4
  nonneg := fun b => by cases b <;> norm_num
  sum_one := by rw [Fintype.sum_bool]; norm_num

example (o : Bool) :
    0 < bayesSurprise (mixJoint skewPrior (fun h => if h then biasedCoin else fairCoin)) o := by
  refine coin_learner_surprised _ _ false true ?_ ?_ ?_ o
  · show (0 : ℝ) < if false then 1 / 1000 else 999 / 1000
    norm_num
  · show (0 : ℝ) < if true then 1 / 1000 else 999 / 1000
    norm_num
  · intro h
    have h1 := congrArg (fun q => q.prob true) h
    simp only [Bool.false_eq_true, if_false, if_true] at h1
    change (1 : ℝ) / 2 = if true then 1 / 4 else 3 / 4 at h1
    norm_num at h1

end Coin

/-! ## S9. The space ambiguity in S4.3: hypothesis-space KL versus predictive KL

S4.3 reads "the Kullback-Leibler distance between the learning predictor's subjective
probability distributions before and after new observations".  If those distributions are the
PREDICTIVE laws for the next observation (not the posterior over hypotheses), the change on
seeing `x₁` is `KL(P(x₂ | x₁) ‖ P(x₂)) = bayesSurprise (law of (x₁, x₂)) x₁`, a function of the
observer's sequence law alone.  For i.i.d. uniform noise that is zero for EVERY observer,
whatever its hypothesis class.  So the two-observer separation exists only on the
hypothesis-space reading. -/

section Predictive
variable {X : Type*} [Fintype X]

/-- Any observer (any hypothesis space `Θ`, any joint) whose law on the pair `(x₁, x₂)` is a
    product has zero predictive surprise at every first observation. -/
theorem predictive_surprise_zero_of_product_law {Θ : Type*} [Fintype Θ]
    (p q : FinDist X) (D : FinDist ((X × X) × Θ)) (hD : D.fst = p.prod q) (x₁ : X) :
    bayesSurprise D.fst x₁ = 0 := by
  rw [hD]; exact bayesSurprise_prod p q x₁

/-- The memoriser on length-2 noise: hypothesis-space information `2 log |X|`, the maximum,
    and exactly zero change in its predictive distribution.  One observer, two verdicts,
    depending only on which space S4.3's KL is taken over. -/
theorem memoriser_hyp_surprise_max_predictive_surprise_zero [Nonempty X] [DecidableEq X] :
    ∃ D : FinDist ((X × X) × (X × X)),
      D.fst = (uniformDist X).prod (uniformDist X) ∧
      mutualInfo D = 2 * Real.log (Fintype.card X) ∧
      ∀ x₁, bayesSurprise D.fst x₁ = 0 := by
  refine ⟨reveal ((uniformDist X).prod (uniformDist X)), fst_reveal _, ?_, fun x₁ => ?_⟩
  · rw [mutualInfo_reveal, H_prod, H_uniform_eq_log_card]; ring
  · rw [fst_reveal]; exact bayesSurprise_prod _ _ x₁

end Predictive

/-! ## S10. Mutant controls (each must be FALSE; proved false here) -/

/-- Mutant A: "noise is Bayes-boring for every observer".  False on `Bool`. -/
theorem mutant_noise_boring_for_all_false :
    ¬ (∀ d : FinDist (Bool × Bool), d.fst = uniformDist Bool → mutualInfo d = 0) := by
  intro h
  have h1 := (boring_for_every_observer_iff (uniformDist Bool)).mp h
  rw [H_uniform_eq_log_card, Fintype.card_bool] at h1
  have : (0 : ℝ) < Real.log (2 : ℕ) := Real.log_pos (by norm_num)
  linarith

/-- Mutant B: "the in-tree `klDivD` is nonnegative with no support hypothesis".  False. -/
theorem mutant_klDivD_nonneg_unconditional_false :
    ¬ (∀ p q : FinDist Bool, 0 ≤ klDivD p q) := by
  intro h
  have h1 := kl_direction_trap.2
  have h2 := h (uniformDist Bool) (dirac false)
  linarith

/-- Mutant C: "a surprised observer exists at every hypothesis count".  False at count 1
    (so the separation needs at least two hypotheses as well as at least two outcomes). -/
theorem mutant_surprise_with_one_hypothesis_false :
    ¬ (∃ d : FinDist (Bool × Unit), 0 < mutualInfo d) := by
  rintro ⟨d, hd⟩
  have := one_hypothesis_bored d (by simp)
  linarith

/-- `uniformDist Bool` and the in-tree `fairCoin` are the same distribution (the prober
    left this unproved). -/
theorem uniformDist_bool_eq_fairCoin : uniformDist Bool = fairCoin := by
  refine FinDist.ext fun b => ?_
  show (1 : ℝ) / (Fintype.card Bool) = 1 / 2
  rw [Fintype.card_bool]; norm_num

end SchmidhuberScope.C09Skeptic

/-! ## CRITIC ADDITION (2026-10-05): Lindley 1956 Theorem 1 in finite mixture form

Everything above this line is a verbatim copy of `c09_skeptic_01_strengthen.lean` (not modified).
One condition covers BOTH of S3.5's "two extreme examples of uninteresting, unsurprising, boring
data": the expected S4.3 reward is zero exactly when all hypotheses the observer has not ruled out
predict the same law.  The dark room (nothing left to distinguish) and white noise (nothing that
distinguishes) are the same zero set; anything else is strictly interesting. -/

namespace SchmidhuberScope.C09Critic

open PhysProof.InformationTheory
open SchmidhuberScope.C09 SchmidhuberScope.C09Skeptic
open Real Finset
open scoped BigOperators

variable {X Θ : Type*} [Fintype X] [Fintype Θ]

/-- **Boring iff the live hypotheses agree** (Lindley 1956, Thm 1, finite form). -/
theorem boring_iff_live_hypotheses_agree (w : FinDist Θ) (K : Θ → FinDist X) :
    mutualInfo (mixJoint w K) = 0 ↔
      ∀ θ θ', 0 < w.prob θ → 0 < w.prob θ' → K θ = K θ' := by
  rw [mutualInfo_eq_zero_iff_indep]
  constructor
  · intro h θ θ' hθ hθ'
    have key : ∀ η : Θ, 0 < w.prob η → ∀ x, (K η).prob x = (mixJoint w K).fst.prob x := by
      intro η hη x
      have hx := congrArg (fun q => q.prob (x, η)) h
      simp only [FinDist.prod_prob] at hx
      rw [snd_mixJoint] at hx
      have hx' : w.prob η * (K η).prob x = (mixJoint w K).fst.prob x * w.prob η := hx
      have hx'' : w.prob η * (K η).prob x = w.prob η * (mixJoint w K).fst.prob x := by
        rw [hx']; ring
      exact mul_left_cancel₀ hη.ne' hx''
    exact FinDist.ext fun x => by rw [key θ hθ x, key θ' hθ' x]
  · intro h
    obtain ⟨θ₀, hθ₀⟩ := w.exists_pos
    have hK : ∀ θ, 0 < w.prob θ → K θ = K θ₀ := fun θ hθ => h θ θ₀ hθ hθ₀
    have hev : ∀ x, (mixJoint w K).fst.prob x = (K θ₀).prob x := by
      intro x
      rw [fst_mixJoint_prob]
      have hterm : ∀ θ ∈ (Finset.univ : Finset Θ),
          w.prob θ * (K θ).prob x = w.prob θ * (K θ₀).prob x := by
        intro θ _
        rcases (w.nonneg θ).eq_or_lt with h0 | hp
        · rw [← h0, zero_mul, zero_mul]
        · rw [hK θ hp]
      rw [Finset.sum_congr rfl hterm, ← Finset.sum_mul, w.sum_one, one_mul]
    refine FinDist.ext fun p => ?_
    obtain ⟨x, θ⟩ := p
    rw [FinDist.prod_prob, snd_mixJoint, hev x]
    show w.prob θ * (K θ).prob x = (K θ₀).prob x * w.prob θ
    rcases (w.nonneg θ).eq_or_lt with h0 | hp
    · rw [← h0]; ring
    · rw [hK θ hp]; ring

/-- **Interesting iff two live hypotheses disagree.** -/
theorem interesting_iff_live_hypotheses_disagree (w : FinDist Θ) (K : Θ → FinDist X) :
    0 < mutualInfo (mixJoint w K) ↔
      ∃ θ θ', 0 < w.prob θ ∧ 0 < w.prob θ' ∧ K θ ≠ K θ' := by
  have hnn := mutualInfo_nonneg (mixJoint w K)
  constructor
  · intro hpos
    by_contra hcon
    have hall : ∀ θ θ', 0 < w.prob θ → 0 < w.prob θ' → K θ = K θ' := by
      intro θ θ' hθ hθ'
      by_contra hne
      exact hcon ⟨θ, θ', hθ, hθ', hne⟩
    have := (boring_iff_live_hypotheses_agree w K).mpr hall
    linarith
  · rintro ⟨θ, θ', hθ, hθ', hne⟩
    rcases hnn.eq_or_lt with h0 | hpos
    · exact absurd ((boring_iff_live_hypotheses_agree w K).mp h0.symm θ θ' hθ hθ') hne
    · exact hpos

/-- Extreme 1 (white noise): a likelihood that ignores the hypothesis is boring under every prior. -/
theorem noise_extreme (w : FinDist Θ) (k : FinDist X) : mutualInfo (mixJoint w (fun _ => k)) = 0 :=
  (boring_iff_live_hypotheses_agree w (fun _ => k)).mpr (fun _ _ _ _ => rfl)

/-- Extreme 2 (nothing left to learn): a prior with one live hypothesis is bored by every channel,
    noisy or not. -/
theorem known_world_extreme (w : FinDist Θ) (K : Θ → FinDist X) (θ₀ : Θ)
    (hone : ∀ θ, 0 < w.prob θ → θ = θ₀) : mutualInfo (mixJoint w K) = 0 :=
  (boring_iff_live_hypotheses_agree w K).mpr
    (fun θ θ' hθ hθ' => by rw [hone θ hθ, hone θ' hθ'])

/-- Choice between two experiments (S4.2 in one line): the expected S4.3 reward strictly prefers
    any channel on which two live hypotheses disagree to any pure-noise channel. -/
theorem infoGain_prefers_learnable_to_noise (w : FinDist Θ) (K : Θ → FinDist X) (k : FinDist X)
    (θ θ' : Θ) (hθ : 0 < w.prob θ) (hθ' : 0 < w.prob θ') (hne : K θ ≠ K θ') :
    mutualInfo (mixJoint w (fun _ => k)) < mutualInfo (mixJoint w K) := by
  rw [noise_extreme]
  exact (interesting_iff_live_hypotheses_disagree w K).mpr ⟨θ, θ', hθ, hθ', hne⟩

end SchmidhuberScope.C09Critic

#print axioms SchmidhuberScope.C09Critic.boring_iff_live_hypotheses_agree
#print axioms SchmidhuberScope.C09Critic.interesting_iff_live_hypotheses_disagree
#print axioms SchmidhuberScope.C09Critic.noise_extreme
#print axioms SchmidhuberScope.C09Critic.known_world_extreme
#print axioms SchmidhuberScope.C09Critic.infoGain_prefers_learnable_to_noise
