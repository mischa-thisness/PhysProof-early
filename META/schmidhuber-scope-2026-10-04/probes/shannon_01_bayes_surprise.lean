import PhysProof.Foundations.InformationTheory.JointDistribution

/-! Scoping check (shannon map reader, 2026-10-04): is
"expected KL(posterior ‖ prior) = mutual information" one step from the
in-house FinDist API?  Convention: joint `d : FinDist (α × β)`, `α` =
observation, `β` = hypothesis/parameter.  Prior = `d.snd`; posterior given
observation `a` = `condSnd d a h`. -/

namespace PhysProof.InformationTheory

open Real Finset
open scoped BigOperators

variable {α β : Type*} [Fintype α] [Fintype β]

/-- Posterior over the second coordinate given the first is `a`
    (needs positive evidence `0 < d.fst.prob a`). -/
noncomputable def FinDist.condSnd (d : FinDist (α × β)) (a : α)
    (h : 0 < d.fst.prob a) : FinDist β where
  prob := fun b => d.prob (a, b) / d.fst.prob a
  nonneg := fun b => div_nonneg (d.nonneg _) h.le
  sum_one := by
    rw [← Finset.sum_div]
    exact div_self h.ne'

/-- Bayesian surprise of observation `a`: KL(posterior ‖ prior), `0` on
    zero-evidence observations. -/
noncomputable def bayesSurprise (d : FinDist (α × β)) (a : α) : ℝ :=
  if h : 0 < d.fst.prob a then klDivD (d.condSnd a h) d.snd else 0

/-- Expected Bayesian surprise is mutual information. No support hypothesis. -/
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
    have hb : d.prob (a, b) = 0 :=
      le_antisymm (h0 ▸ d.prob_le_fst a b) (d.nonneg _)
    rw [hb, zero_mul]

/-- Per-observation Bayesian surprise is nonnegative (absolute continuity of
    the posterior w.r.t. the prior is automatic). -/
theorem bayesSurprise_nonneg (d : FinDist (α × β)) (a : α) :
    0 ≤ bayesSurprise d a := by
  unfold bayesSurprise
  by_cases h : 0 < d.fst.prob a
  · rw [dif_pos h]
    refine klDivD_nonneg_of_absolutelyContinuous _ _ fun b hb => ?_
    have hab : d.prob (a, b) = 0 :=
      le_antisymm (hb ▸ d.prob_le_snd a b) (d.nonneg _)
    show d.prob (a, b) / d.fst.prob a = 0
    rw [hab, zero_div]
  · rw [dif_neg h]

/-- Independent joint (observation carries no information about the
    hypothesis): zero expected surprise -- the "white noise is boring" case
    in Bayesian-surprise form. -/
theorem expected_bayesSurprise_prod (p : FinDist α) (q : FinDist β) :
    ∑ a, (p.prod q).fst.prob a * bayesSurprise (p.prod q) a = 0 := by
  rw [expected_bayesSurprise_eq_mutualInfo, mutualInfo_prod]

/-- Expected surprise is capped by the prior entropy (what is left to learn). -/
theorem expected_bayesSurprise_le_prior_entropy (d : FinDist (α × β)) :
    ∑ a, d.fst.prob a * bayesSurprise d a ≤ H d.snd := by
  rw [expected_bayesSurprise_eq_mutualInfo]
  exact mutualInfo_le_H_right d

end PhysProof.InformationTheory

open PhysProof.InformationTheory in
#print axioms expected_bayesSurprise_eq_mutualInfo
open PhysProof.InformationTheory in
#print axioms bayesSurprise_nonneg
open PhysProof.InformationTheory in
#print axioms expected_bayesSurprise_le_prior_entropy
