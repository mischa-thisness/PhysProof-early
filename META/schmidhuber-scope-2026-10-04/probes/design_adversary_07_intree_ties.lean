import PhysProof.Foundations.InformationTheory.JointDistribution

/-! Scoping file (designer, lens "adversary", 2026-10-04). Not a tracked module.

Ties of the abstract regret identity (file 03) to the in-tree Shannon types, plus the
paper's S2 storage arithmetic against a sensor-rate hypothesis. Definitions `totalProgress`
and `addCode` are repeated from file 03 because scoping files cannot import each other. -/

namespace SchmidhuberScope.Adversary

open PhysProof.InformationTheory
open Finset

def totalProgress (C : ℕ → ℕ → ℝ) (n : ℕ) : ℝ :=
  ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))

def addCode (M : ℕ → ℝ) (ℓ : ℕ → ℕ → ℝ) (s t : ℕ) : ℝ := M s + ∑ i ∈ range t, ℓ s i

theorem totalProgress_addCode (M : ℕ → ℝ) (ℓ : ℕ → ℕ → ℝ) (n : ℕ) :
    totalProgress (addCode M ℓ) n = ∑ t ∈ range n, (ℓ t t - ℓ n t) + (M 0 - M n) := by
  unfold totalProgress
  have key : ∀ m : ℕ, ∑ t ∈ range m, (addCode M ℓ t (t + 1) - addCode M ℓ (t + 1) (t + 1))
      = ∑ t ∈ range m, (addCode M ℓ t (t + 1) - addCode M ℓ t t)
        + addCode M ℓ 0 0 - addCode M ℓ m m := by
    intro m
    induction m with
    | zero => simp
    | succ m ih => rw [sum_range_succ, sum_range_succ, ih]; ring
  rw [key]
  have h1 : ∀ t, addCode M ℓ t (t + 1) - addCode M ℓ t t = ℓ t t := by
    intro t; unfold addCode; rw [sum_range_succ]; ring
  simp only [h1]
  unfold addCode
  rw [sum_sub_distrib]
  simp
  ring

variable {α : Type*} [Fintype α]

/-- **Sample-path form on in-tree types.** Data `x : ℕ → α`, predictor states
    `q : ℕ → FinDist α`, per-symbol code length `infoContent (q s) (x i)`:
    lifetime reward = sum over arrivals of (surprisal on arrival - surprisal in hindsight). -/
theorem lifetime_reward_eq_regret (q : ℕ → FinDist α) (x : ℕ → α) (n : ℕ) :
    totalProgress (addCode (fun _ => 0) (fun s i => infoContent (q s) (x i))) n
      = ∑ t ∈ range n, (infoContent (q t) (x t) - infoContent (q n) (x t)) := by
  rw [totalProgress_addCode]; simp

/-- **Expected form.** Source `p`, every predictor state of full support: expected
    lifetime reward = cumulative excess risk along the way minus `n` times the final
    excess risk. -/
theorem expected_lifetime_reward_eq_cumulative_redundancy (p : FinDist α) (q : ℕ → FinDist α)
    (hq : ∀ s i, 0 < (q s).prob i) (n : ℕ) :
    totalProgress (addCode (fun _ => 0) (fun s _ => crossEntropy p (q s))) n
      = ∑ t ∈ range n, klDivD p (q t) - (n : ℝ) * klDivD p (q n) := by
  rw [totalProgress_addCode]
  simp only [sub_self, add_zero]
  rw [sum_sub_distrib, sum_const, card_range, nsmul_eq_mul]
  have h : ∀ s, crossEntropy p (q s) = H p + klDivD p (q s) :=
    fun s => crossEntropy_eq_H_add_kl p (q s) (hq s)
  simp only [h]
  rw [sum_add_distrib, sum_const, card_range, nsmul_eq_mul]
  ring

/-- A learner that holds the true source from the start has zero expected lifetime reward. -/
theorem expected_lifetime_reward_zero_at_truth (p : FinDist α) (hp : ∀ i, 0 < p.prob i) (n : ℕ) :
    totalProgress (addCode (fun _ => 0) (fun (_ : ℕ) _ => crossEntropy p p)) n = 0 := by
  have := expected_lifetime_reward_eq_cumulative_redundancy p (fun _ => p) (fun _ => hp) n
  rw [this]
  simp [klDivD_self]

/-- The Laplace (rule-of-succession) predictor for a binary stream after `s` zeros. -/
noncomputable def laplaceCoin (s : ℕ) : FinDist Bool where
  prob := fun b => if b then 1 / ((s : ℝ) + 2) else ((s : ℝ) + 1) / ((s : ℝ) + 2)
  nonneg := fun b => by cases b <;> simp <;> positivity
  sum_one := by
    rw [Fintype.sum_bool]
    simp only [if_true, Bool.false_eq_true, if_false]
    field_simp
    ring

/-- The dark-room per-symbol code length of file 04 is the in-tree `infoContent` of the
    Laplace predictor. -/
theorem infoContent_laplaceCoin_false (s : ℕ) :
    infoContent (laplaceCoin s) false = Real.log (((s : ℝ) + 2) / ((s : ℝ) + 1)) := by
  unfold infoContent laplaceCoin
  simp only [Bool.false_eq_true, if_false]
  rw [← Real.log_inv, inv_div]

/-! ## Paper S2 storage arithmetic -/

/-- The paper's own figures close exactly (also compiled by other map readers). -/
theorem storage_exact : ((10 : ℚ) ^ 10 * 10 ^ 4 * 6 / 2) / (3 * 10 ^ 9) = 10 ^ 5 := by norm_num

/-- If the raw sensory stream is at least `10^9` bits/s (a named hypothesis, NOT a
    Measurement), a lifetime of it exceeds the paper's raw-data capacity by a factor of at
    least `10^4`. -/
theorem raw_sensor_stream_exceeds_capacity (rate : ℚ) (hrate : (10 : ℚ) ^ 9 ≤ rate) :
    (10 : ℚ) ^ 4 * ((10 : ℚ) ^ 10 * 10 ^ 4 * 6 / 2) ≤ rate * (3 * 10 ^ 9) := by
  have : (10 : ℚ) ^ 9 * (3 * 10 ^ 9) ≤ rate * (3 * 10 ^ 9) :=
    mul_le_mul_of_nonneg_right hrate (by norm_num)
  have e : (10 : ℚ) ^ 4 * ((10 : ℚ) ^ 10 * 10 ^ 4 * 6 / 2) = (10 : ℚ) ^ 9 * (3 * 10 ^ 9) := by norm_num
  rw [e]; exact this

end SchmidhuberScope.Adversary

#print axioms SchmidhuberScope.Adversary.lifetime_reward_eq_regret
#print axioms SchmidhuberScope.Adversary.expected_lifetime_reward_eq_cumulative_redundancy
#print axioms SchmidhuberScope.Adversary.expected_lifetime_reward_zero_at_truth
#print axioms SchmidhuberScope.Adversary.infoContent_laplaceCoin_false
#print axioms SchmidhuberScope.Adversary.raw_sensor_stream_exceeds_capacity
