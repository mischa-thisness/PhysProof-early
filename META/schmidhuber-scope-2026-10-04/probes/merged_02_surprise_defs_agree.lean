import PhysProof.Foundations.InformationTheory.JointDistribution

/-! Merger scoping file (2026-10-04).  NOT library code.

Resolves a definitional duplication between two designer slates:

* bayesian_core defines the S4.3 reward in CHANNEL form: prior `w`, likelihood `K`,
  `infoGain w K x h := klDivD (bayesUpdate w K x h) w`;
* adversary (and the earlier shannon map reader) define it in JOINT form:
  `bayesSurprise d a := if h : 0 < d.fst.prob a then klDivD (condSnd d a h) d.snd else 0`.

The definitions below are copied verbatim from
`design_bayesian_core_01_mixture.lean` and `design_adversary_05_shannon.lean`.
The theorem at the end shows the two rewards are the same number on the channel joint, so a
landed module needs only one of them and every theorem of either slate transfers.
-/

namespace SchmidhuberScope.Merged

open PhysProof.InformationTheory
open Real Finset
open scoped BigOperators

variable {X Θ : Type*} [Fintype X] [Fintype Θ]

/-- (bayesian_core) joint over (observation, hypothesis) from a prior and a likelihood. -/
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

/-- (bayesian_core) evidence of observation `x`. -/
noncomputable def evidence (w : FinDist Θ) (K : Θ → FinDist X) (x : X) : ℝ :=
  ∑ θ, w.prob θ * (K θ).prob x

theorem snd_mixJoint (w : FinDist Θ) (K : Θ → FinDist X) : (mixJoint w K).snd = w := by
  refine FinDist.ext fun θ => ?_
  show ∑ x, w.prob θ * (K θ).prob x = w.prob θ
  rw [← Finset.mul_sum, (K θ).sum_one, mul_one]

theorem fst_mixJoint_prob (w : FinDist Θ) (K : Θ → FinDist X) (x : X) :
    (mixJoint w K).fst.prob x = evidence w K x := rfl

/-- (bayesian_core) Bayes posterior. -/
noncomputable def bayesUpdate (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : FinDist Θ where
  prob := fun θ => w.prob θ * (K θ).prob x / evidence w K x
  nonneg := fun θ => div_nonneg (mul_nonneg (w.nonneg _) ((K θ).nonneg _)) h.le
  sum_one := by
    rw [← Finset.sum_div]
    exact div_self h.ne'

/-- (bayesian_core) S4.3 reward, channel form. -/
noncomputable def infoGain (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : ℝ :=
  klDivD (bayesUpdate w K x h) w

variable {α β : Type*} [Fintype α] [Fintype β]

/-- (adversary / shannon map) posterior over the second coordinate. -/
noncomputable def condSnd (d : FinDist (α × β)) (a : α) (h : 0 < d.fst.prob a) : FinDist β where
  prob := fun b => d.prob (a, b) / d.fst.prob a
  nonneg := fun b => div_nonneg (d.nonneg _) h.le
  sum_one := by
    rw [← Finset.sum_div]
    exact div_self h.ne'

/-- (adversary / shannon map) S4.3 reward, joint form. -/
noncomputable def bayesSurprise (d : FinDist (α × β)) (a : α) : ℝ :=
  if h : 0 < d.fst.prob a then klDivD (condSnd d a h) d.snd else 0

/-- The joint-form posterior of the channel joint is the channel-form posterior. -/
theorem condSnd_mixJoint (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) :
    condSnd (mixJoint w K) x ((fst_mixJoint_prob w K x).symm ▸ h) = bayesUpdate w K x h := by
  refine FinDist.ext fun θ => ?_
  rfl

/-- **The two definitions of the S4.3 reward agree.** -/
theorem bayesSurprise_mixJoint (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) :
    bayesSurprise (mixJoint w K) x = infoGain w K x h := by
  have hpos : 0 < (mixJoint w K).fst.prob x := (fst_mixJoint_prob w K x).symm ▸ h
  unfold bayesSurprise infoGain
  rw [dif_pos hpos, snd_mixJoint]
  congr 1

/-- ... and at zero evidence the joint form is `0` by convention (the channel form is undefined). -/
theorem bayesSurprise_mixJoint_of_not_pos (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : ¬ 0 < evidence w K x) : bayesSurprise (mixJoint w K) x = 0 := by
  unfold bayesSurprise
  rw [dif_neg (by rw [fst_mixJoint_prob]; exact h)]

end SchmidhuberScope.Merged

#print axioms SchmidhuberScope.Merged.bayesSurprise_mixJoint
#print axioms SchmidhuberScope.Merged.condSnd_mixJoint
