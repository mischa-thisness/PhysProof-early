import PhysProof.Foundations.InformationTheory.JointDistribution

/-! Scoping file, prober for candidate c07 (2026-10-04).  NOT library code.

Schmidhuber 2009 (J. SICE 48(1)), S4.1 - S4.3, on ONE finite Bayes mixture
(prior `w : FinDist Θ`, likelihood `K : Θ → FinDist X`) and ONE observation `x`:

* S4.1  surprisal          `-log ξ(x)`,             ξ = evidence under the prior
* S4.3  information gain   `KL(posterior ‖ prior)`
* "improvement" on the newest datum  `log ξ'(x) - log ξ(x)`,  ξ' = evidence under the posterior.

Sections
  1. definitions (six new ones, plus the joint form `condSnd` / `bayesSurprise`)
  2. pointwise ladder, exact gap, exact pointwise decomposition of surprisal
  3. noise separation, deterministic collapse
  4. expectation: chain rule, and the two bridges that make "expected" literal
  5. iff, and a kernel-checked refutation of the unguarded iff
  6. witnesses: all three inequalities strict at once; opposite ranking
  7. the two definitions of the S4.3 reward agree

Merged from design_bayesian_core_01_mixture.lean, design_bayesian_core_02_witnesses.lean,
merged_02_surprise_defs_agree.lean, design_adversary_05_shannon.lean; items marked NEW
were added by this prober.
-/

namespace SchmidhuberScope.C07

open PhysProof.InformationTheory
open Real Finset
open scoped BigOperators

variable {X Θ : Type*} [Fintype X] [Fintype Θ]

/-! ## 1. Definitions -/

/-- Joint over (observation, hypothesis) induced by a prior and a likelihood. -/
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

/-- Evidence (marginal likelihood) of observation `x`. -/
noncomputable def evidence (w : FinDist Θ) (K : Θ → FinDist X) (x : X) : ℝ :=
  ∑ θ, w.prob θ * (K θ).prob x

/-- Bayes posterior after observing `x` (needs positive evidence). -/
noncomputable def bayesUpdate (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : FinDist Θ where
  prob := fun θ => w.prob θ * (K θ).prob x / evidence w K x
  nonneg := fun θ => div_nonneg (mul_nonneg (w.nonneg _) ((K θ).nonneg _)) h.le
  sum_one := by
    rw [← Finset.sum_div]
    exact div_self h.ne'

/-- S4.3 reward: information gain of observation `x`. -/
noncomputable def infoGain (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : ℝ :=
  klDivD (bayesUpdate w K x h) w

/-- Improvement reward on the newest datum: old vs new predictor on the same `x`. -/
noncomputable def predictionGain (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : ℝ :=
  Real.log (evidence (bayesUpdate w K x h) K x) - Real.log (evidence w K x)

/-- S4.1 reward: surprisal of `x` under the current predictor. -/
noncomputable def surprisal (w : FinDist Θ) (K : Θ → FinDist X) (x : X) : ℝ :=
  - Real.log (evidence w K x)

/-! ### basic facts -/

lemma evidence_nonneg (w : FinDist Θ) (K : Θ → FinDist X) (x : X) :
    0 ≤ evidence w K x :=
  Finset.sum_nonneg fun θ _ => mul_nonneg (w.nonneg _) ((K θ).nonneg _)

lemma evidence_le_one (w : FinDist Θ) (K : Θ → FinDist X) (x : X) :
    evidence w K x ≤ 1 := by
  calc evidence w K x ≤ ∑ θ, w.prob θ * 1 :=
        Finset.sum_le_sum fun θ _ =>
          mul_le_mul_of_nonneg_left ((K θ).prob_le_one x) (w.nonneg θ)
    _ = 1 := by simp [w.sum_one]

@[simp] theorem snd_mixJoint (w : FinDist Θ) (K : Θ → FinDist X) :
    (mixJoint w K).snd = w := by
  refine FinDist.ext fun θ => ?_
  show ∑ x, w.prob θ * (K θ).prob x = w.prob θ
  rw [← Finset.mul_sum, (K θ).sum_one, mul_one]

theorem fst_mixJoint_prob (w : FinDist Θ) (K : Θ → FinDist X) (x : X) :
    (mixJoint w K).fst.prob x = evidence w K x := rfl

/-- NEW. Non-vacuity of the hypothesis `0 < evidence w K x`: every mixture gives
    positive evidence to at least one observation. -/
theorem exists_evidence_pos (w : FinDist Θ) (K : Θ → FinDist X) :
    ∃ x, 0 < evidence w K x :=
  (mixJoint w K).fst.exists_pos

/-- The posterior still gives `x` positive evidence. -/
lemma evidence_bayesUpdate_pos (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : 0 < evidence (bayesUpdate w K x h) K x := by
  obtain ⟨θ, -, hθ⟩ : ∃ θ ∈ (Finset.univ : Finset Θ), 0 < w.prob θ * (K θ).prob x := by
    by_contra hcon
    have hall : ∀ θ ∈ (Finset.univ : Finset Θ), w.prob θ * (K θ).prob x ≤ 0 :=
      fun θ hθ => not_lt.mp fun hlt => hcon ⟨θ, hθ, hlt⟩
    have : evidence w K x ≤ 0 := Finset.sum_nonpos hall
    linarith
  have hK : 0 < (K θ).prob x := by
    rcases ((K θ).nonneg x).eq_or_lt with h0 | hpos
    · rw [← h0, mul_zero] at hθ; exact absurd hθ (lt_irrefl _)
    · exact hpos
  have hterm : 0 < (bayesUpdate w K x h).prob θ * (K θ).prob x :=
    mul_pos (div_pos hθ h) hK
  exact lt_of_lt_of_le hterm
    (Finset.single_le_sum
      (f := fun θ' => (bayesUpdate w K x h).prob θ' * (K θ').prob x)
      (fun θ' _ => mul_nonneg ((bayesUpdate w K x h).nonneg _) ((K θ').nonneg _))
      (Finset.mem_univ θ))

/-! ## 2. The pointwise ladder -/

theorem infoGain_nonneg (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : 0 ≤ infoGain w K x h := by
  refine klDivD_nonneg_of_absolutelyContinuous _ _ fun θ hθ => ?_
  show w.prob θ * (K θ).prob x / evidence w K x = 0
  rw [hθ, zero_mul, zero_div]

/-- Positive posterior mass forces positive prior mass and positive likelihood. -/
lemma pos_of_bayesUpdate_pos (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) (θ : Θ) (hpos : 0 < (bayesUpdate w K x h).prob θ) :
    0 < w.prob θ ∧ 0 < (K θ).prob x := by
  have hpdef : (bayesUpdate w K x h).prob θ = w.prob θ * (K θ).prob x / evidence w K x := rfl
  have hnum : 0 < w.prob θ * (K θ).prob x := by
    by_contra hcon
    have h0 : w.prob θ * (K θ).prob x = 0 :=
      le_antisymm (not_lt.mp hcon) (mul_nonneg (w.nonneg _) ((K θ).nonneg _))
    rw [hpdef, h0, zero_div] at hpos
    exact lt_irrefl _ hpos
  constructor
  · rcases (w.nonneg θ).eq_or_lt with h0 | hp
    · rw [← h0, zero_mul] at hnum; exact absurd hnum (lt_irrefl _)
    · exact hp
  · rcases ((K θ).nonneg x).eq_or_lt with h0 | hp
    · rw [← h0, mul_zero] at hnum; exact absurd hnum (lt_irrefl _)
    · exact hp

/-- **Exact gap**: prediction gain = information gain + KL(posterior ‖ twice-updated posterior). -/
theorem predictionGain_eq_infoGain_add_kl (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) :
    predictionGain w K x h
      = infoGain w K x h
        + klDivD (bayesUpdate w K x h)
            (bayesUpdate (bayesUpdate w K x h) K x (evidence_bayesUpdate_pos w K x h)) := by
  set post := bayesUpdate w K x h with hpost
  have h' := evidence_bayesUpdate_pos w K x h
  set ξ := evidence w K x with hξ
  set ξ' := evidence post K x with hξ'
  unfold predictionGain infoGain klDivD
  rw [← Finset.sum_add_distrib]
  have hterm : ∀ θ ∈ (Finset.univ : Finset Θ),
      post.prob θ * Real.log (post.prob θ / w.prob θ)
        + post.prob θ * Real.log (post.prob θ / (bayesUpdate post K x h').prob θ)
        = post.prob θ * (Real.log ξ' - Real.log ξ) := by
    intro θ _
    rcases (post.nonneg θ).eq_or_lt with h0 | hpos
    · rw [← h0]; simp
    · have hpdef : post.prob θ = w.prob θ * (K θ).prob x / ξ := rfl
      obtain ⟨hw, hK⟩ := pos_of_bayesUpdate_pos w K x h θ hpos
      have e1 : post.prob θ / w.prob θ = (K θ).prob x / ξ := by
        rw [hpdef]; field_simp
      have e2 : post.prob θ / (bayesUpdate post K x h').prob θ = ξ' / (K θ).prob x := by
        show post.prob θ / (post.prob θ * (K θ).prob x / ξ') = ξ' / (K θ).prob x
        field_simp
      rw [e1, e2, Real.log_div hK.ne' h.ne', Real.log_div h'.ne' hK.ne']
      ring
  rw [Finset.sum_congr rfl hterm, ← Finset.sum_mul, post.sum_one, one_mul]

/-- **The reward ladder** on one mixture, one observation:
    `0 ≤ infoGain ≤ predictionGain ≤ surprisal`. -/
theorem reward_ladder (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) :
    0 ≤ infoGain w K x h ∧
    infoGain w K x h ≤ predictionGain w K x h ∧
    predictionGain w K x h ≤ surprisal w K x := by
  refine ⟨infoGain_nonneg w K x h, ?_, ?_⟩
  · rw [predictionGain_eq_infoGain_add_kl]
    have h' := evidence_bayesUpdate_pos w K x h
    have : 0 ≤ klDivD (bayesUpdate w K x h)
        (bayesUpdate (bayesUpdate w K x h) K x h') := by
      refine klDivD_nonneg_of_absolutelyContinuous _ _ fun θ hθ => ?_
      have hθ' : (bayesUpdate w K x h).prob θ * (K θ).prob x
          / evidence (bayesUpdate w K x h) K x = 0 := hθ
      rcases div_eq_zero_iff.mp hθ' with hz | hz
      · rcases mul_eq_zero.mp hz with hz1 | hz2
        · exact hz1
        · show w.prob θ * (K θ).prob x / evidence w K x = 0
          rw [hz2, mul_zero, zero_div]
      · exact absurd hz h'.ne'
    linarith
  · unfold predictionGain surprisal
    have h' := evidence_bayesUpdate_pos w K x h
    have : Real.log (evidence (bayesUpdate w K x h) K x) ≤ 0 :=
      Real.log_nonpos h'.le (evidence_le_one _ K x)
    linarith

/-- NEW. **Pointwise decomposition of surprisal** (the per-observation form of the
    expectation identity of section 4): surprisal = information gain + the posterior-weighted
    surprisal of the hypotheses' own likelihoods. -/
theorem surprisal_eq_infoGain_add_posterior_noise (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) :
    surprisal w K x
      = infoGain w K x h
        + ∑ θ, (bayesUpdate w K x h).prob θ * (- Real.log ((K θ).prob x)) := by
  set post := bayesUpdate w K x h with hpost
  unfold surprisal infoGain klDivD
  rw [← Finset.sum_add_distrib]
  have hterm : ∀ θ ∈ (Finset.univ : Finset Θ),
      post.prob θ * Real.log (post.prob θ / w.prob θ)
        + post.prob θ * (- Real.log ((K θ).prob x))
        = post.prob θ * (- Real.log (evidence w K x)) := by
    intro θ _
    rcases (post.nonneg θ).eq_or_lt with h0 | hpos
    · rw [← h0]; simp
    · have hpdef : post.prob θ = w.prob θ * (K θ).prob x / evidence w K x := rfl
      obtain ⟨hw, hK⟩ := pos_of_bayesUpdate_pos w K x h θ hpos
      have e1 : post.prob θ / w.prob θ = (K θ).prob x / evidence w K x := by
        rw [hpdef]; field_simp
      rw [e1, Real.log_div hK.ne' h.ne']
      ring
  rw [Finset.sum_congr rfl hterm, ← Finset.sum_mul, post.sum_one, one_mul]

/-! ## 3. Noise separation and deterministic collapse -/

theorem bayesUpdate_const (w : FinDist Θ) (k : FinDist X) (x : X)
    (h : 0 < evidence w (fun _ => k) x) :
    bayesUpdate w (fun _ => k) x h = w := by
  have hev : evidence w (fun _ => k) x = k.prob x := by
    unfold evidence
    rw [← Finset.sum_mul, w.sum_one, one_mul]
  have hk : 0 < k.prob x := hev ▸ h
  refine FinDist.ext fun θ => ?_
  show w.prob θ * k.prob x / evidence w (fun _ => k) x = w.prob θ
  rw [hev]; field_simp

/-- Hypothesis-independent likelihood: information gain = prediction gain = 0,
    while surprisal is `-log k(x)`. -/
theorem noise_separation (w : FinDist Θ) (k : FinDist X) (x : X)
    (h : 0 < evidence w (fun _ => k) x) :
    infoGain w (fun _ => k) x h = 0 ∧
    predictionGain w (fun _ => k) x h = 0 ∧
    surprisal w (fun _ => k) x = - Real.log (k.prob x) := by
  have hev : evidence w (fun _ => k) x = k.prob x := by
    unfold evidence
    rw [← Finset.sum_mul, w.sum_one, one_mul]
  refine ⟨?_, ?_, ?_⟩
  · unfold infoGain
    rw [bayesUpdate_const, klDivD_self]
  · unfold predictionGain
    have : evidence (bayesUpdate w (fun _ => k) x h) (fun _ => k) x
        = evidence w (fun _ => k) x := by
      rw [bayesUpdate_const]
    rw [this, sub_self]
  · unfold surprisal; rw [hev]

/-- NEW. **Deterministic collapse**: if every hypothesis either forbids `x` or predicts it with
    certainty, the ladder collapses at the top: all three rewards are the surprisal. -/
theorem ladder_collapses_of_deterministic (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x)
    (hdet : ∀ θ, (K θ).prob x = 0 ∨ (K θ).prob x = 1) :
    infoGain w K x h = surprisal w K x ∧ predictionGain w K x h = surprisal w K x := by
  have hIG : infoGain w K x h = surprisal w K x := by
    rw [surprisal_eq_infoGain_add_posterior_noise w K x h]
    have hz : ∑ θ, (bayesUpdate w K x h).prob θ * (- Real.log ((K θ).prob x)) = 0 := by
      refine Finset.sum_eq_zero fun θ _ => ?_
      rcases hdet θ with h0 | h1
      · rw [h0]; simp
      · rw [h1]; simp
    rw [hz, add_zero]
  obtain ⟨-, h2, h3⟩ := reward_ladder w K x h
  exact ⟨hIG, le_antisymm h3 (hIG ▸ h2)⟩

/-! ## 4. Expectation -/

/-- Chain rule for a channel joint: `H(X,Θ) = H(Θ) + ∑ w(θ) H(K θ)`. -/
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

/-- **Noisy-TV decomposition**, entropy form:
    `H(X) = I(X;Θ) + ∑ w(θ) H(K θ)`. -/
theorem expected_surprisal_eq_infoGain_add_noise (w : FinDist Θ) (K : Θ → FinDist X) :
    H (mixJoint w K).fst
      = mutualInfo (mixJoint w K) + ∑ θ, w.prob θ * H (K θ) := by
  unfold mutualInfo
  rw [snd_mixJoint, H_mixJoint]
  ring

/-- NEW (bridge 1). `H(X)` IS the evidence-weighted mean of the pointwise `surprisal`. -/
theorem expected_surprisal_eq_H (w : FinDist Θ) (K : Θ → FinDist X) :
    ∑ x, evidence w K x * surprisal w K x = H (mixJoint w K).fst := by
  unfold H surprisal
  refine Finset.sum_congr rfl fun x _ => ?_
  rw [fst_mixJoint_prob, Real.negMulLog]
  ring

variable {α β : Type*} [Fintype α] [Fintype β]

/-- Posterior over the second coordinate given the first is `a` (joint form). -/
noncomputable def condSnd (d : FinDist (α × β)) (a : α) (h : 0 < d.fst.prob a) : FinDist β where
  prob := fun b => d.prob (a, b) / d.fst.prob a
  nonneg := fun b => div_nonneg (d.nonneg _) h.le
  sum_one := by
    rw [← Finset.sum_div]
    exact div_self h.ne'

/-- S4.3 reward, joint form, total: KL(posterior ‖ prior); `0` at zero evidence. -/
noncomputable def bayesSurprise (d : FinDist (α × β)) (a : α) : ℝ :=
  if h : 0 < d.fst.prob a then klDivD (condSnd d a h) d.snd else 0

/-- Expected Bayesian surprise is mutual information (any joint). -/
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

/-- The joint-form posterior of the channel joint is the channel-form posterior. -/
theorem condSnd_mixJoint (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) :
    condSnd (mixJoint w K) x ((fst_mixJoint_prob w K x).symm ▸ h) = bayesUpdate w K x h := by
  refine FinDist.ext fun θ => ?_
  rfl

/-- **The two definitions of the S4.3 reward agree** on the channel joint. -/
theorem bayesSurprise_mixJoint (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) :
    bayesSurprise (mixJoint w K) x = infoGain w K x h := by
  have hpos : 0 < (mixJoint w K).fst.prob x := (fst_mixJoint_prob w K x).symm ▸ h
  unfold bayesSurprise infoGain
  rw [dif_pos hpos, snd_mixJoint]
  congr 1

theorem bayesSurprise_mixJoint_of_not_pos (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : ¬ 0 < evidence w K x) : bayesSurprise (mixJoint w K) x = 0 := by
  unfold bayesSurprise
  rw [dif_neg (by rw [fst_mixJoint_prob]; exact h)]

/-- NEW (bridge 2). `I(X;Θ)` IS the evidence-weighted mean of the pointwise `infoGain`
    (written with the total joint form, which equals `infoGain` wherever that is defined). -/
theorem expected_infoGain_eq_mutualInfo (w : FinDist Θ) (K : Θ → FinDist X) :
    ∑ x, evidence w K x * (if h : 0 < evidence w K x then infoGain w K x h else 0)
      = mutualInfo (mixJoint w K) := by
  rw [← expected_bayesSurprise_eq_mutualInfo]
  refine Finset.sum_congr rfl fun x _ => ?_
  rw [fst_mixJoint_prob]
  by_cases h : 0 < evidence w K x
  · rw [dif_pos h, bayesSurprise_mixJoint w K x h]
  · rw [dif_neg h, bayesSurprise_mixJoint_of_not_pos w K x h]

/-- NEW. **The expectation identity, literally in terms of the pointwise rewards**:
    mean S4.1 reward = mean S4.3 reward + prior-weighted entropy of the likelihoods. -/
theorem expected_surprisal_eq_expected_infoGain_add_noise (w : FinDist Θ) (K : Θ → FinDist X) :
    ∑ x, evidence w K x * surprisal w K x
      = ∑ x, evidence w K x * (if h : 0 < evidence w K x then infoGain w K x h else 0)
        + ∑ θ, w.prob θ * H (K θ) := by
  rw [expected_surprisal_eq_H, expected_infoGain_eq_mutualInfo,
    expected_surprisal_eq_infoGain_add_noise]

/-! ## 5. Equality case -/

/-- The two rewards agree in expectation IFF every hypothesis the prior gives
    weight to predicts with zero entropy. -/
theorem infoGain_eq_surprisal_iff (w : FinDist Θ) (K : Θ → FinDist X) :
    mutualInfo (mixJoint w K) = H (mixJoint w K).fst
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

/-- NEW (control). The guard `0 < w.prob θ` in the iff is load-bearing: without it the
    "only if" direction is FALSE.  Prior = point mass on hypothesis 0; hypothesis 1 is a fair
    coin that the prior never weighs. -/
theorem unguarded_iff_is_false :
    ∃ (w : FinDist (Fin 2)) (K : Fin 2 → FinDist (Fin 2)),
      mutualInfo (mixJoint w K) = H (mixJoint w K).fst ∧ ¬ ∀ θ, H (K θ) = 0 := by
  refine ⟨dirac 0, ![dirac 0, uniformDist (Fin 2)], ?_, ?_⟩
  · rw [infoGain_eq_surprisal_iff]
    intro θ hθ
    fin_cases θ
    · exact H_dirac 0
    · simp [dirac_prob] at hθ
  · intro hall
    have h1 : H (uniformDist (Fin 2)) = 0 := hall 1
    rw [H_uniform_eq_log_card] at h1
    have : (0 : ℝ) < Real.log (Fintype.card (Fin 2)) := by
      rw [Fintype.card_fin]; exact Real.log_pos (by norm_num)
    linarith

/-! ## 6. Witnesses -/

/-! ### 6a. NEW: all three inequalities of the ladder strict at once -/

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

lemma swing_ev0' : evidence leanZero swingK 0 = 5 / 8 := by
  simp [evidence, Fin.sum_univ_two, swingK, leanZero, leanOne]
  norm_num

lemma log_three_halves : Real.log (3 / 2) = Real.log 3 - Real.log 2 :=
  Real.log_div (by norm_num) (by norm_num)

lemma log_one_half : Real.log (1 / 2) = - Real.log 2 := by
  rw [one_div, Real.log_inv]

lemma log_five_eighths : Real.log (5 / 8) = Real.log 5 - 3 * Real.log 2 := by
  rw [Real.log_div (by norm_num) (by norm_num),
    show (8 : ℝ) = 2 ^ 3 by norm_num, Real.log_pow]
  push_cast; ring

lemma swing_infoGain :
    infoGain halfHalf swingK 0 swing_ev0_pos = 3 / 4 * Real.log 3 - Real.log 2 := by
  unfold infoGain
  rw [swing_post0]
  unfold klDivD
  rw [Fin.sum_univ_two]
  have a0 : leanZero.prob 0 = 3 / 4 := rfl
  have a1 : leanZero.prob 1 = 1 / 4 := rfl
  have b0 : halfHalf.prob 0 = 1 / 2 := rfl
  have b1 : halfHalf.prob 1 = 1 / 2 := rfl
  rw [a0, a1, b0, b1, show (3 / 4 : ℝ) / (1 / 2) = 3 / 2 by norm_num,
    show (1 / 4 : ℝ) / (1 / 2) = 1 / 2 by norm_num, log_three_halves, log_one_half]
  ring

lemma swing_predictionGain :
    predictionGain halfHalf swingK 0 swing_ev0_pos = Real.log 5 - 2 * Real.log 2 := by
  unfold predictionGain
  rw [swing_post0, swing_ev0', swing_ev0, log_five_eighths, log_one_half]
  ring

lemma swing_surprisal : surprisal halfHalf swingK 0 = Real.log 2 := by
  unfold surprisal
  rw [swing_ev0, log_one_half]; ring

/-- NEW. **The ladder is strict in general**: prior (1/2, 1/2), hypotheses (3/4, 1/4) and
    (1/4, 3/4), observation 0.  Values: `3/4 log 3 - log 2 < log 5 - 2 log 2 < log 2`
    (that is 16 < 27, 432 < 625, 5 < 8). -/
theorem reward_ladder_strict_witness :
    0 < infoGain halfHalf swingK 0 swing_ev0_pos ∧
    infoGain halfHalf swingK 0 swing_ev0_pos < predictionGain halfHalf swingK 0 swing_ev0_pos ∧
    predictionGain halfHalf swingK 0 swing_ev0_pos < surprisal halfHalf swingK 0 := by
  rw [swing_infoGain, swing_predictionGain, swing_surprisal]
  have l16 : Real.log 16 = 4 * Real.log 2 := by
    rw [show (16 : ℝ) = 2 ^ 4 by norm_num, Real.log_pow]; push_cast; ring
  have l27 : Real.log 27 = 3 * Real.log 3 := by
    rw [show (27 : ℝ) = 3 ^ 3 by norm_num, Real.log_pow]; push_cast; ring
  have l432 : Real.log 432 = 3 * Real.log 3 + 4 * Real.log 2 := by
    rw [show (432 : ℝ) = 27 * 16 by norm_num, Real.log_mul (by norm_num) (by norm_num),
      l27, l16]
  have l625 : Real.log 625 = 4 * Real.log 5 := by
    rw [show (625 : ℝ) = 5 ^ 4 by norm_num, Real.log_pow]; push_cast; ring
  have l8 : Real.log 8 = 3 * Real.log 2 := by
    rw [show (8 : ℝ) = 2 ^ 3 by norm_num, Real.log_pow]; push_cast; ring
  have i1 : Real.log 16 < Real.log 27 := Real.log_lt_log (by norm_num) (by norm_num)
  have i2 : Real.log 432 < Real.log 625 := Real.log_lt_log (by norm_num) (by norm_num)
  have i3 : Real.log 5 < Real.log 8 := Real.log_lt_log (by norm_num) (by norm_num)
  refine ⟨?_, ?_, ?_⟩ <;> linarith

/-! ### 6b. Opposite ranking -/

theorem mixJoint_const (w : FinDist Θ) (k : FinDist X) :
    mixJoint w (fun _ => k) = k.prod w := by
  refine FinDist.ext fun p => ?_
  show w.prob p.2 * k.prob p.1 = k.prob p.1 * w.prob p.2
  ring

theorem noise_world_rewards (w : FinDist Θ) (k : FinDist X) :
    mutualInfo (mixJoint w (fun _ => k)) = 0 ∧
    H (mixJoint w (fun _ => k)).fst = H k := by
  rw [mixJoint_const]
  exact ⟨mutualInfo_prod k w, by rw [FinDist.fst_prod]⟩

/-- Diagonal channel: hypothesis `θ ~ p`, observation `x = θ`. -/
noncomputable def reveal [DecidableEq X] (p : FinDist X) : FinDist (X × X) :=
  mixJoint p (fun θ => dirac θ)

theorem fst_reveal [DecidableEq X] (p : FinDist X) : (reveal p).fst = p := by
  refine FinDist.ext fun x => ?_
  show ∑ θ, p.prob θ * (dirac θ).prob x = p.prob x
  simp [dirac_prob]

theorem mutualInfo_reveal [DecidableEq X] (p : FinDist X) :
    mutualInfo (reveal p) = H p := by
  have h := expected_surprisal_eq_infoGain_add_noise p (fun θ => dirac θ)
  have hz : ∑ θ, p.prob θ * H (dirac θ) = 0 :=
    Finset.sum_eq_zero fun θ _ => by rw [H_dirac, mul_zero]
  have hf : (mixJoint p (fun θ => dirac θ)).fst = p := fst_reveal p
  rw [hz, add_zero, hf] at h
  exact h.symm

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
  have hk := klDivD_eq_crossEntropy_sub_H skewCoin (uniformDist (Fin 2)) hfull
  rw [crossEntropy_skew_flat, klDivD_skew_flat] at hk
  have h3 : Real.log 3 < 2 * Real.log 2 := by
    have : Real.log 3 < Real.log 4 := Real.log_lt_log (by norm_num) (by norm_num)
    have h4 : Real.log 4 = 2 * Real.log 2 := by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]; push_cast; ring
    linarith
  have hlog2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  linarith

/-- NEW (sharper form). **Same prior, two channels, opposite rankings.**
    Channel A: a fair coin whatever the hypothesis (pure noise).
    Channel B: read the hypothesis off.
    Mean S4.1 reward: A > B.  Mean S4.3 reward: B > A. -/
theorem surprisal_and_infoGain_rank_oppositely_channels :
    ∃ KA KB : Fin 2 → FinDist (Fin 2),
      H (mixJoint skewCoin KB).fst < H (mixJoint skewCoin KA).fst ∧
      mutualInfo (mixJoint skewCoin KA) < mutualInfo (mixJoint skewCoin KB) := by
  refine ⟨fun _ => uniformDist (Fin 2), fun θ => dirac θ, ?_, ?_⟩
  · rw [(noise_world_rewards skewCoin (uniformDist (Fin 2))).2, H_uniform_eq_log_card]
    have : (mixJoint skewCoin (fun θ => dirac θ)).fst = skewCoin := fst_reveal skewCoin
    rw [this]
    simpa using H_skewCoin_lt_log_two
  · rw [(noise_world_rewards skewCoin (uniformDist (Fin 2))).1]
    have : mutualInfo (mixJoint skewCoin (fun θ => dirac θ)) = H skewCoin :=
      mutualInfo_reveal skewCoin
    rw [this]
    exact H_skewCoin_pos

/-- The candidate's sketched form (arbitrary joints with the same hypothesis marginal). -/
theorem surprisal_and_infoGain_rank_oppositely :
    ∃ dA dB : FinDist (Fin 2 × Fin 2), dA.snd = skewCoin ∧ dB.snd = skewCoin ∧
      H dB.fst < H dA.fst ∧ mutualInfo dA < mutualInfo dB := by
  obtain ⟨KA, KB, h1, h2⟩ := surprisal_and_infoGain_rank_oppositely_channels
  exact ⟨mixJoint skewCoin KA, mixJoint skewCoin KB, snd_mixJoint _ _, snd_mixJoint _ _, h1, h2⟩


/-! ## SKEPTIC additions (c07_skeptic_local.lean) -/

/-- Top rung is one line: the gap is `-log ξ'(x)`, by unfolding the two definitions. -/
theorem sk_top_gap (w : FinDist Θ) (K : Θ → FinDist X) (x : X) (h : 0 < evidence w K x) :
    surprisal w K x - predictionGain w K x h
      = - Real.log (evidence (bayesUpdate w K x h) K x) := by
  unfold surprisal predictionGain; ring

/-- Local posterior fixpoint: only the likelihood OF THIS x ON THE PRIOR'S SUPPORT matters. -/
theorem sk_bayesUpdate_local (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) (c : ℝ) (hc : ∀ θ, 0 < w.prob θ → (K θ).prob x = c) :
    bayesUpdate w K x h = w := by
  have hev : evidence w K x = c := by
    unfold evidence
    have : ∀ θ ∈ (Finset.univ : Finset Θ), w.prob θ * (K θ).prob x = w.prob θ * c := by
      intro θ _
      rcases (w.nonneg θ).eq_or_lt with h0 | hp
      · rw [← h0, zero_mul, zero_mul]
      · rw [hc θ hp]
    rw [Finset.sum_congr rfl this, ← Finset.sum_mul, w.sum_one, one_mul]
  have hcpos : 0 < c := hev ▸ h
  refine FinDist.ext fun θ => ?_
  show w.prob θ * (K θ).prob x / evidence w K x = w.prob θ
  rw [hev]
  rcases (w.nonneg θ).eq_or_lt with h0 | hp
  · rw [← h0, zero_mul, zero_div]
  · rw [hc θ hp]; field_simp

/-- Strengthened noise separation: `noise_separation` with its hypothesis weakened from
    "K is constant in θ as a distribution" to "K θ x is constant on supp w, at this x". -/
theorem sk_noise_separation_local (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) (c : ℝ) (hc : ∀ θ, 0 < w.prob θ → (K θ).prob x = c) :
    infoGain w K x h = 0 ∧ predictionGain w K x h = 0 := by
  have hb := sk_bayesUpdate_local w K x h c hc
  refine ⟨?_, ?_⟩
  · unfold infoGain; rw [hb, klDivD_self]
  · unfold predictionGain
    have : evidence (bayesUpdate w K x h) K x = evidence w K x := by rw [hb]
    rw [this, sub_self]

/-- A likelihood that DOES depend on the hypothesis, with zero information gain at x = 0. -/
noncomputable def skA : FinDist (Fin 3) where
  prob := ![1/2, 1/2, 0]
  nonneg := fun i => by fin_cases i <;> simp
  sum_one := by rw [Fin.sum_univ_three]; simp; norm_num
noncomputable def skB : FinDist (Fin 3) where
  prob := ![1/2, 0, 1/2]
  nonneg := fun i => by fin_cases i <;> simp
  sum_one := by rw [Fin.sum_univ_three]; simp; norm_num
noncomputable def skK : Fin 2 → FinDist (Fin 3) := ![skA, skB]

theorem sk_dependent_likelihood_zero_gain :
    skK 0 ≠ skK 1 ∧ ∃ h : 0 < evidence halfHalf skK 0,
      infoGain halfHalf skK 0 h = 0 ∧ predictionGain halfHalf skK 0 h = 0 := by
  have hc : ∀ θ : Fin 2, 0 < halfHalf.prob θ → (skK θ).prob 0 = 1/2 := by
    intro θ _; fin_cases θ <;> simp [skK, skA, skB]
  have hev : 0 < evidence halfHalf skK 0 := by
    have : evidence halfHalf skK 0 = 1/2 := by
      simp [evidence, Fin.sum_univ_two, halfHalf, skK, skA, skB]; norm_num
    rw [this]; norm_num
  refine ⟨?_, hev, sk_noise_separation_local halfHalf skK 0 hev (1/2) hc⟩
  intro heq
  have : (skK 0).prob 1 = (skK 1).prob 1 := by rw [heq]
  simp [skK, skA, skB] at this

/-- Degenerate model: one hypothesis. Ladder reads 0 ≤ 0 ≤ 0 ≤ surprisal. -/
theorem sk_one_hypothesis (w : FinDist Unit) (K : Unit → FinDist X) (x : X)
    (h : 0 < evidence w K x) : infoGain w K x h = 0 ∧ predictionGain w K x h = 0 :=
  sk_noise_separation_local w K x h ((K ()).prob x) (fun θ _ => by cases θ; rfl)


/-! ## CRITIC ADDITION (2026-10-05): S3.13 in the paper's own S4.3 measure

Everything above this line is a verbatim copy of `c07_skeptic_local.lean` lines 1-700 (not modified).
"Once a joke is known, however, it is not funny any more, because additional compression progress
is impossible."  For a Bayesian observer and an observation that every hypothesis treats
deterministically (probability 0 or 1), the S4.3 reward of the FIRST telling is the whole
surprisal, and the reward of every RETELLING is exactly zero, in real numbers, with no rounding
and no model-cost convention.  Determinism is load-bearing: a noisy retelling still pays. -/

/-- After a deterministic observation the posterior is a fixed point of updating on it again. -/
theorem retold_posterior_fixed (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) (hdet : ∀ θ, (K θ).prob x = 0 ∨ (K θ).prob x = 1) :
    bayesUpdate (bayesUpdate w K x h) K x (evidence_bayesUpdate_pos w K x h)
      = bayesUpdate w K x h := by
  refine sk_bayesUpdate_local (bayesUpdate w K x h) K x (evidence_bayesUpdate_pos w K x h) 1 ?_
  intro θ hθ
  obtain ⟨-, hK⟩ := pos_of_bayesUpdate_pos w K x h θ hθ
  rcases hdet θ with h0 | h1
  · rw [h0] at hK; exact absurd hK (lt_irrefl _)
  · exact h1

/-- The retelling carries zero information gain and zero prediction gain. -/
theorem retold_deterministic_zero (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) (hdet : ∀ θ, (K θ).prob x = 0 ∨ (K θ).prob x = 1) :
    infoGain (bayesUpdate w K x h) K x (evidence_bayesUpdate_pos w K x h) = 0 ∧
    predictionGain (bayesUpdate w K x h) K x (evidence_bayesUpdate_pos w K x h) = 0 := by
  refine sk_noise_separation_local (bayesUpdate w K x h) K x
    (evidence_bayesUpdate_pos w K x h) 1 ?_
  intro θ hθ
  obtain ⟨-, hK⟩ := pos_of_bayesUpdate_pos w K x h θ hθ
  rcases hdet θ with h0 | h1
  · rw [h0] at hK; exact absurd hK (lt_irrefl _)
  · exact h1

/-- **A known joke is not funny** (Bayesian S4.3 reading): the first telling of a not-yet-certain
    deterministic observation pays strictly positive reward equal to its surprisal; the second
    telling pays exactly zero. -/
theorem known_joke_not_funny (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) (hdet : ∀ θ, (K θ).prob x = 0 ∨ (K θ).prob x = 1)
    (hnew : evidence w K x < 1) :
    0 < infoGain w K x h ∧
    infoGain w K x h = - Real.log (evidence w K x) ∧
    infoGain (bayesUpdate w K x h) K x (evidence_bayesUpdate_pos w K x h) = 0 := by
  obtain ⟨hIG, -⟩ := ladder_collapses_of_deterministic w K x h hdet
  have hs : surprisal w K x = - Real.log (evidence w K x) := rfl
  have hneg : Real.log (evidence w K x) < 0 := Real.log_neg h hnew
  refine ⟨?_, by rw [hIG, hs], (retold_deterministic_zero w K x h hdet).1⟩
  rw [hIG, hs]; linarith

/-- If the observation was already certain, even the first telling pays nothing. -/
theorem certain_observation_zero (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) (hdet : ∀ θ, (K θ).prob x = 0 ∨ (K θ).prob x = 1)
    (hold : evidence w K x = 1) : infoGain w K x h = 0 := by
  obtain ⟨hIG, -⟩ := ladder_collapses_of_deterministic w K x h hdet
  rw [hIG]
  show - Real.log (evidence w K x) = 0
  rw [hold, Real.log_one, neg_zero]

/-- CONTROL: determinism is load-bearing.  With the noisy pair `swingK` (3/4 vs 1/4), the SECOND
    observation of the same outcome still has strictly positive information gain. -/
theorem retold_noisy_still_informative :
    ∃ h' : 0 < evidence leanZero swingK 0, 0 < infoGain leanZero swingK 0 h' := by
  have hev : evidence leanZero swingK 0 = 5 / 8 := swing_ev0'
  have h' : 0 < evidence leanZero swingK 0 := by rw [hev]; norm_num
  refine ⟨h', ?_⟩
  unfold infoGain
  apply klDivD_pos
  · intro i
    fin_cases i
    · show (0 : ℝ) < 3 / 4; norm_num
    · show (0 : ℝ) < 1 / 4; norm_num
  · intro heq
    have h0 : (bayesUpdate leanZero swingK 0 h').prob 0 = leanZero.prob 0 := by rw [heq]
    have hdef : (bayesUpdate leanZero swingK 0 h').prob 0
        = leanZero.prob 0 * (swingK 0).prob 0 / evidence leanZero swingK 0 := rfl
    have a0 : leanZero.prob 0 = 3 / 4 := rfl
    have k0 : (swingK 0).prob 0 = 3 / 4 := rfl
    rw [hdef, hev, a0, k0] at h0
    norm_num at h0

/-- Non-vacuity of `known_joke_not_funny`: two deterministic hypotheses on a fair prior. -/
noncomputable def punchK : Fin 2 → FinDist (Fin 2) := ![dirac 0, dirac 1]

theorem known_joke_witness :
    ∃ h : 0 < evidence halfHalf punchK 0,
      infoGain halfHalf punchK 0 h = Real.log 2 ∧
      infoGain (bayesUpdate halfHalf punchK 0 h) punchK 0
        (evidence_bayesUpdate_pos halfHalf punchK 0 h) = 0 := by
  have hev : evidence halfHalf punchK 0 = 1 / 2 := by
    simp [evidence, Fin.sum_univ_two, halfHalf, punchK, dirac_prob]
  have h : 0 < evidence halfHalf punchK 0 := by rw [hev]; norm_num
  have hdet : ∀ θ : Fin 2, (punchK θ).prob 0 = 0 ∨ (punchK θ).prob 0 = 1 := by
    intro θ; fin_cases θ <;> simp [punchK, dirac_prob]
  obtain ⟨-, h2, h3⟩ := known_joke_not_funny halfHalf punchK 0 h hdet (by rw [hev]; norm_num)
  refine ⟨h, ?_, h3⟩
  rw [h2, hev, log_one_half, neg_neg]

end SchmidhuberScope.C07

#print axioms SchmidhuberScope.C07.retold_posterior_fixed
#print axioms SchmidhuberScope.C07.retold_deterministic_zero
#print axioms SchmidhuberScope.C07.known_joke_not_funny
#print axioms SchmidhuberScope.C07.certain_observation_zero
#print axioms SchmidhuberScope.C07.retold_noisy_still_informative
#print axioms SchmidhuberScope.C07.known_joke_witness
