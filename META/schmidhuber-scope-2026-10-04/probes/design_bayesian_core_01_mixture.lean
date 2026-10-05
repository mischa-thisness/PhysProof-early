import PhysProof.Foundations.InformationTheory.JointDistribution

/-! Designer scoping file, lens "bayesian_core" (2026-10-04).  NOT library code.

A finite Bayes mixture: prior `w : FinDist Θ`, likelihood `K : Θ → FinDist X`.
Three reward signals of Schmidhuber 2009 S4 on ONE mixture and ONE observation `x`:

* S4.1  surprisal            `-log ξ(x)`,                 ξ = evidence under the prior
* S4.3  information gain     `KL(posterior ‖ prior)`
* eq.(5) on the newest datum  `log ξ'(x) - log ξ(x)`,      ξ' = evidence under the posterior
  (old predictor vs new predictor, tested on the same datum; "prediction gain"
  in Bellemare et al. 2016).
-/

namespace PhysProof.InformationTheory

open Real Finset
open scoped BigOperators

variable {X Θ : Type*} [Fintype X] [Fintype Θ]

/-- Joint over (observation, hypothesis) induced by a prior and a likelihood. -/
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

/-- Evidence (marginal likelihood) of observation `x`. -/
noncomputable def evidence (w : FinDist Θ) (K : Θ → FinDist X) (x : X) : ℝ :=
  ∑ θ, w.prob θ * (K θ).prob x

lemma evidence_nonneg (w : FinDist Θ) (K : Θ → FinDist X) (x : X) :
    0 ≤ evidence w K x :=
  Finset.sum_nonneg fun θ _ => mul_nonneg (w.nonneg _) ((K θ).nonneg _)

lemma evidence_le_one (w : FinDist Θ) (K : Θ → FinDist X) (x : X) :
    evidence w K x ≤ 1 := by
  calc evidence w K x ≤ ∑ θ, w.prob θ * 1 :=
        Finset.sum_le_sum fun θ _ =>
          mul_le_mul_of_nonneg_left ((K θ).prob_le_one x) (w.nonneg θ)
    _ = 1 := by simp [w.sum_one]

@[simp] theorem FinDist.snd_mixJoint (w : FinDist Θ) (K : Θ → FinDist X) :
    (FinDist.mixJoint w K).snd = w := by
  refine FinDist.ext fun θ => ?_
  show ∑ x, w.prob θ * (K θ).prob x = w.prob θ
  rw [← Finset.mul_sum, (K θ).sum_one, mul_one]

theorem FinDist.fst_mixJoint_prob (w : FinDist Θ) (K : Θ → FinDist X) (x : X) :
    (FinDist.mixJoint w K).fst.prob x = evidence w K x := rfl

/-- Chain rule for a channel joint: `H(X,Θ) = H(Θ) + ∑ w(θ) H(K θ)`. -/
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

/-- **Noisy-TV decomposition** (S4.1 vs S4.3 in expectation):
    expected surprisal = expected information gain + expected irreducible noise. -/
theorem expected_surprisal_eq_infoGain_add_noise (w : FinDist Θ) (K : Θ → FinDist X) :
    H (FinDist.mixJoint w K).fst
      = mutualInfo (FinDist.mixJoint w K) + ∑ θ, w.prob θ * H (K θ) := by
  unfold mutualInfo
  rw [FinDist.snd_mixJoint, H_mixJoint]
  ring

/-- Deterministic world (every hypothesis predicts with certainty):
    the two rewards coincide in expectation. -/
theorem infoGain_eq_surprisal_of_deterministic (w : FinDist Θ) (K : Θ → FinDist X)
    (hdet : ∀ θ, H (K θ) = 0) :
    mutualInfo (FinDist.mixJoint w K) = H (FinDist.mixJoint w K).fst := by
  rw [expected_surprisal_eq_infoGain_add_noise w K]
  simp [hdet]

/-- Noise world (likelihood does not depend on the hypothesis): the joint is a
    product, expected information gain is zero, expected surprisal is `H k`. -/
theorem mixJoint_const (w : FinDist Θ) (k : FinDist X) :
    FinDist.mixJoint w (fun _ => k) = k.prod w := by
  refine FinDist.ext fun p => ?_
  show w.prob p.2 * k.prob p.1 = k.prob p.1 * w.prob p.2
  ring

theorem noise_world_rewards (w : FinDist Θ) (k : FinDist X) :
    mutualInfo (FinDist.mixJoint w (fun _ => k)) = 0 ∧
    H (FinDist.mixJoint w (fun _ => k)).fst = H k := by
  rw [mixJoint_const]
  exact ⟨mutualInfo_prod k w, by rw [FinDist.fst_prod]⟩

/-! ### Pointwise ladder -/

/-- Bayes posterior after observing `x` (needs positive evidence). -/
noncomputable def bayesUpdate (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : FinDist Θ where
  prob := fun θ => w.prob θ * (K θ).prob x / evidence w K x
  nonneg := fun θ => div_nonneg (mul_nonneg (w.nonneg _) ((K θ).nonneg _)) h.le
  sum_one := by
    rw [← Finset.sum_div]
    exact div_self h.ne'

/-- The posterior still gives `x` positive evidence. -/
lemma evidence_bayesUpdate_pos (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : 0 < evidence (bayesUpdate w K x h) K x := by
  -- some term of the prior evidence is positive
  obtain ⟨θ, -, hθ⟩ : ∃ θ ∈ (Finset.univ : Finset Θ), 0 < w.prob θ * (K θ).prob x := by
    by_contra hcon
    push_neg at hcon
    have : evidence w K x ≤ 0 := Finset.sum_nonpos hcon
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

/-- S4.3 reward: information gain of observation `x`. -/
noncomputable def infoGain (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : ℝ :=
  klDivD (bayesUpdate w K x h) w

/-- Principle-3 reward on the newest datum: old vs new predictor on the same `x`. -/
noncomputable def predictionGain (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : ℝ :=
  Real.log (evidence (bayesUpdate w K x h) K x) - Real.log (evidence w K x)

/-- S4.1 reward: surprisal of `x` under the current predictor. -/
noncomputable def surprisal (w : FinDist Θ) (K : Θ → FinDist X) (x : X) : ℝ :=
  - Real.log (evidence w K x)

theorem infoGain_nonneg (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : 0 ≤ infoGain w K x h := by
  refine klDivD_nonneg_of_absolutelyContinuous _ _ fun θ hθ => ?_
  show w.prob θ * (K θ).prob x / evidence w K x = 0
  rw [hθ, zero_mul, zero_div]

/-- **Exact gap** (Bellemare et al. 2016, Lemma for mixtures):
    prediction gain = information gain + KL(posterior ‖ twice-updated posterior). -/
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
    · -- post θ > 0 forces w θ > 0 and K θ x > 0
      have hpdef : post.prob θ = w.prob θ * (K θ).prob x / ξ := rfl
      have hnum : 0 < w.prob θ * (K θ).prob x := by
        by_contra hcon
        have h0 : w.prob θ * (K θ).prob x = 0 :=
          le_antisymm (not_lt.mp hcon) (mul_nonneg (w.nonneg _) ((K θ).nonneg _))
        rw [hpdef, h0, zero_div] at hpos
        exact lt_irrefl _ hpos
      have hw : 0 < w.prob θ := by
        rcases (w.nonneg θ).eq_or_lt with h0 | hp
        · rw [← h0, zero_mul] at hnum; exact absurd hnum (lt_irrefl _)
        · exact hp
      have hK : 0 < (K θ).prob x := by
        rcases ((K θ).nonneg x).eq_or_lt with h0 | hp
        · rw [← h0, mul_zero] at hnum; exact absurd hnum (lt_irrefl _)
        · exact hp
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
      -- twice-updated mass zero ⇒ once-updated mass zero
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

/-- Noise separation, pointwise: hypothesis-independent likelihood ⇒ posterior = prior,
    information gain = prediction gain = 0, while surprisal is `-log k(x)`. -/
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

end PhysProof.InformationTheory

open PhysProof.InformationTheory in
#print axioms reward_ladder
open PhysProof.InformationTheory in
#print axioms predictionGain_eq_infoGain_add_kl
open PhysProof.InformationTheory in
#print axioms expected_surprisal_eq_infoGain_add_noise
open PhysProof.InformationTheory in
#print axioms noise_separation
