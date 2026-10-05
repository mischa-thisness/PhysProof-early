import PhysProof.Foundations.Interpretability.ParetoMDL
import PhysProof.Foundations.Interpretability.StarvationBound
import PhysProof.Foundations.ProofEconomy.ExpositionChannel
import PhysProof.Foundations.ProofEconomy.Goodhart

/-! Scoping probe (mdl_economy map reader, 2026-10-04). Not a tracked module. -/

namespace SchmidhuberScope.MdlEconomy

open PhysProof.Interpretability PhysProof.ProofEconomy PhysProof.InformationTheory

/-! ## H1 (paper S1, S3.7): a discovery is a description-length drop -/

/-- Compression progress between two fits, in bits: old total minus new total. -/
def mdlProgress (old new : ℝ × ℝ) : ℝ := mdl old - mdl new

/-- A fit that Pareto-dominates the old one yields strictly positive progress. -/
theorem mdlProgress_pos_of_dominates (old new : ℝ × ℝ) (h : new < old) :
    0 < mdlProgress old new := by
  unfold mdlProgress
  have := mdl_strictMono h
  linarith

/-- Newton -> GR shape: a MORE complex theory is still progress exactly when the
    residual bits saved exceed the complexity bits added. -/
theorem mdlProgress_pos_iff (old new : ℝ × ℝ) :
    0 < mdlProgress old new ↔ new.1 - old.1 < old.2 - new.2 := by
  unfold mdlProgress mdl
  constructor <;> intro h <;> linarith

/-- On the in-tree pixel-read slide numbers: mv^2/2 -> Einstein saves 10 bits. -/
example : mdlProgress (15, 22) (27, 0) = 10 := by norm_num [mdlProgress, mdl]

/-- The MDL minimizer of a candidate set admits no further progress inside the set. -/
theorem no_progress_past_minimizer (S : Set (ℝ × ℝ)) (x : ℝ × ℝ)
    (h : MinimalFor (· ∈ S) mdl x) (y : ℝ × ℝ) (hy : y ∈ S) : mdlProgress x y ≤ 0 := by
  unfold mdlProgress
  have := h.2 hy
  by_cases hle : mdl y ≤ mdl x
  · have := this hle; linarith
  · have := not_le.mp hle; linarith

/-! ## H2 (paper S4.3, S3.13): expected progress is a KL drop; none once known -/

variable {α : Type*} [Fintype α]

/-- Expected code-length saving (nats) when the model moves a -> a' and truth is d
    equals the drop in KL divergence to the truth. -/
theorem expected_progress_eq_kl_drop (d a a' : FinDist α)
    (ha : ∀ i, 0 < a.prob i) (ha' : ∀ i, 0 < a'.prob i) :
    readingCost d a - readingCost d a' = klDivD d a - klDivD d a' := by
  rw [← friction_value_eq_klDiv d a ha, ← friction_value_eq_klDiv d a' ha']
  ring

/-- Expected progress is bounded by the current KL gap to the truth. -/
theorem expected_progress_le_kl (d a a' : FinDist α)
    (ha : ∀ i, 0 < a.prob i) (ha' : ∀ i, 0 < a'.prob i) :
    readingCost d a - readingCost d a' ≤ klDivD d a := by
  rw [← friction_value_eq_klDiv d a ha]
  have := readingCost_ge_entropy d a' ha'
  linarith

/-- "Once a joke is known it is not funny any more": from the exact model no
    update yields positive expected progress. Covers the dark room (d a point mass)
    and white noise (d uniform) alike; no full-support hypothesis on d. -/
theorem no_expected_progress_once_known (d a' : FinDist α) (ha' : ∀ i, 0 < a'.prob i) :
    readingCost d d - readingCost d a' ≤ 0 := by
  rw [readingCost_faithful]
  have := readingCost_ge_entropy d a' ha'
  linarith

/-! ## H3 (paper S3.5, S3.6, S6): per-sample reward in the GenEFT leak model -/

/-- Reward of sample m+1 = increment of the revealed fraction = (1/b)(1-1/b)^m. -/
theorem revealed_increment (b : ℝ) (m : ℕ) :
    revealedFraction b (m + 1) - revealedFraction b m = (1 / b) * (1 - 1 / b) ^ m := by
  unfold revealedFraction
  ring

/-- Total reward telescopes to the revealed fraction, hence stays below 1. -/
theorem total_reward_lt_one (b : ℝ) (hb : 1 < b) (n : ℕ) :
    ∑ m ∈ Finset.range n, (revealedFraction b (m + 1) - revealedFraction b m) < 1 := by
  rw [Finset.sum_range_sub (revealedFraction b) n, revealedFraction_zero, sub_zero]
  exact revealedFraction_lt_one b hb n

/-- Inverted U in the description length b for the second sample's reward:
    (1/b)(1-1/b) <= 1/4, zero at b = 1 (nothing left to learn), and equal to 1/4 at b = 2. -/
theorem second_sample_reward_le (b : ℝ) :
    revealedFraction b 2 - revealedFraction b 1 ≤ 1 / 4 := by
  have h := revealed_increment b 1
  rw [show (1:ℕ) + 1 = 2 from rfl] at h
  rw [h, pow_one]
  nlinarith [sq_nonneg (1 / b - 1 / 2)]

example : revealedFraction 1 2 - revealedFraction 1 1 = 0 := by norm_num [revealedFraction]
example : revealedFraction 2 2 - revealedFraction 2 1 = 1 / 4 := by norm_num [revealedFraction]

/-! ## H4 (paper S2.1): intrinsic reward as a Goodhart-prone proxy -/

/-- If intrinsic reward is order-aligned with external value on the WHOLE policy
    set, curiosity-maximizers are value-maximizers (direct reuse). -/
example {S : Type*} (intrinsic external : S → ℝ) (A : Set S)
    (h : AlignedOn intrinsic external A) (x : S) (hx : x ∈ A) :
    IsMaxOn intrinsic A x ↔ IsMaxOn external A x :=
  isMaxOn_iff_of_alignedOn h hx

end SchmidhuberScope.MdlEconomy

#print axioms SchmidhuberScope.MdlEconomy.mdlProgress_pos_of_dominates
#print axioms SchmidhuberScope.MdlEconomy.no_progress_past_minimizer
#print axioms SchmidhuberScope.MdlEconomy.expected_progress_eq_kl_drop
#print axioms SchmidhuberScope.MdlEconomy.expected_progress_le_kl
#print axioms SchmidhuberScope.MdlEconomy.no_expected_progress_once_known
#print axioms SchmidhuberScope.MdlEconomy.revealed_increment
#print axioms SchmidhuberScope.MdlEconomy.total_reward_lt_one
#print axioms SchmidhuberScope.MdlEconomy.second_sample_reward_le
