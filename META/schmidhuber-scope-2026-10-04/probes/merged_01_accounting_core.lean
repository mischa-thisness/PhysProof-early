import Mathlib

/-! Merger scoping file (2026-10-04).  NOT library code.

Resolves a formulation conflict between three designer slates:

* algorithmic_core states the conservation law and the procrastination theorem for an ARBITRARY
  two-index code length `C : ℕ → ℕ → ℤ` (bits);
* adversary states "reward is regret" and procrastination for ADDITIVE codes over `ℝ` (nats);
* bayesian_core states the same telescoping over `ℝ` for `FinDist` log-loss codes.

Here the whole accounting core is stated ONCE over an ordered additive commutative group, so that
`ℤ` (bit lengths) and `ℝ` (nats) are instances, and the additive (adversary) form is derived from
the general (algorithmic) form:  on additive codes `hhelp ↔ hlearn`, and the lazy schedule of an
additive code is the additive code of the procrastinated learner.
-/

open Finset

namespace SchmidhuberScope.Merged

section Identities

variable {R : Type*} [AddCommGroup R]

/-- instrument_00 over any additive commutative group. -/
theorem progress_eq_prequential_sub_hindsight (C : ℕ → ℕ → R) (n : ℕ) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      = ∑ t ∈ range n, (C t (t + 1) - C t t) + C 0 0 - C n n := by
  induction n with
  | zero => simp
  | succ n ih => rw [sum_range_succ, sum_range_succ, ih]; abel

/-- Conservation law: reward paid + online coding cost saved = hindsight gain. -/
theorem reward_add_onlineSaving_eq_hindsightGain (C : ℕ → ℕ → R) (n : ℕ) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      + ∑ t ∈ range n, ((C 0 (t + 1) - C 0 t) - (C t (t + 1) - C t t))
      = C 0 n - C n n := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [sum_range_succ, sum_range_succ, add_add_add_comm, ih]
    abel

/-- Hold the initial compressor until the last step, then jump to the final one. -/
def lazySchedule (C : ℕ → ℕ → R) (n : ℕ) : ℕ → ℕ → R :=
  fun s t => if s < n then C 0 t else C n t

theorem lazySchedule_total (C : ℕ → ℕ → R) (n : ℕ) :
    ∑ t ∈ range n, (lazySchedule C n t (t + 1) - lazySchedule C n (t + 1) (t + 1))
      = C 0 n - C n n := by
  have h := reward_add_onlineSaving_eq_hindsightGain (lazySchedule C n) n
  have hz : ∑ t ∈ range n, ((lazySchedule C n 0 (t + 1) - lazySchedule C n 0 t)
      - (lazySchedule C n t (t + 1) - lazySchedule C n t t)) = 0 := by
    apply sum_eq_zero
    intro t ht
    have htn := mem_range.mp ht
    have hpos : 0 < n := by omega
    simp [lazySchedule, htn, hpos]
  rw [hz, add_zero] at h
  rw [h]
  rcases Nat.eq_zero_or_pos n with hn | hn
  · subst hn; simp [lazySchedule]
  · simp [lazySchedule, hn]

/-- Additive two-part code: state `s` costs `M s`, and charges `ℓ s i` for symbol `i`. -/
def addCode (M : ℕ → R) (ℓ : ℕ → ℕ → R) (s t : ℕ) : R := M s + ∑ i ∈ range t, ℓ s i

theorem addCode_marginal (M : ℕ → R) (ℓ : ℕ → ℕ → R) (s t : ℕ) :
    addCode M ℓ s (t + 1) - addCode M ℓ s t = ℓ s t := by
  unfold addCode; rw [sum_range_succ]; abel

/-- "Reward is regret" (adversary form), now a corollary of the general identity. -/
theorem totalProgress_addCode (M : ℕ → R) (ℓ : ℕ → ℕ → R) (n : ℕ) :
    ∑ t ∈ range n, (addCode M ℓ t (t + 1) - addCode M ℓ (t + 1) (t + 1))
      = ∑ t ∈ range n, (ℓ t t - ℓ n t) + (M 0 - M n) := by
  rw [progress_eq_prequential_sub_hindsight]
  simp only [addCode_marginal]
  unfold addCode
  rw [sum_sub_distrib]
  simp
  abel

/-- The lazy schedule of an additive code is the additive code of the procrastinated learner
(adversary's `procrastinateM` / `procrastinate`). -/
theorem lazySchedule_addCode (M : ℕ → R) (ℓ : ℕ → ℕ → R) (n s t : ℕ) :
    lazySchedule (addCode M ℓ) n s t
      = addCode (fun s => if s < n then M 0 else M n)
          (fun s i => if s < n then ℓ 0 i else ℓ n i) s t := by
  by_cases h : s < n <;> simp [lazySchedule, addCode, h]

end Identities

section Order

variable {R : Type*} [AddCommGroup R] [PartialOrder R] [IsOrderedAddMonoid R]

/-- Procrastination (general form): if learning never hurts online prediction, deferring all
learning to the last step collects at least as much undiscounted reward. -/
theorem procrastination (C : ℕ → ℕ → R) (n : ℕ)
    (hhelp : ∀ t, t < n → C t (t + 1) - C t t ≤ C 0 (t + 1) - C 0 t) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      ≤ ∑ t ∈ range n, (lazySchedule C n t (t + 1) - lazySchedule C n (t + 1) (t + 1)) := by
  rw [lazySchedule_total, ← reward_add_onlineSaving_eq_hindsightGain C n]
  exact le_add_of_nonneg_right
    (sum_nonneg fun t ht => sub_nonneg.mpr (hhelp t (mem_range.mp ht)))

theorem procrastination_strict (C : ℕ → ℕ → R) (n : ℕ)
    (hhelp : ∀ t, t < n → C t (t + 1) - C t t ≤ C 0 (t + 1) - C 0 t)
    (t₀ : ℕ) (ht₀ : t₀ < n) (hstrict : C t₀ (t₀ + 1) - C t₀ t₀ < C 0 (t₀ + 1) - C 0 t₀) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      < ∑ t ∈ range n, (lazySchedule C n t (t + 1) - lazySchedule C n (t + 1) (t + 1)) := by
  rw [lazySchedule_total, ← reward_add_onlineSaving_eq_hindsightGain C n]
  exact lt_add_of_pos_right _
    (sum_pos' (fun t ht => sub_nonneg.mpr (hhelp t (mem_range.mp ht)))
      ⟨t₀, mem_range.mpr ht₀, sub_pos.mpr hstrict⟩)

omit [IsOrderedAddMonoid R] in
/-- On additive codes the algorithmic hypothesis `hhelp` IS the adversary hypothesis `hlearn`. -/
theorem hhelp_addCode_iff (M : ℕ → R) (ℓ : ℕ → ℕ → R) (n : ℕ) :
    (∀ t, t < n → addCode M ℓ t (t + 1) - addCode M ℓ t t
        ≤ addCode M ℓ 0 (t + 1) - addCode M ℓ 0 t)
      ↔ ∀ t, t < n → ℓ t t ≤ ℓ 0 t := by
  simp only [addCode_marginal]

/-- Raw-fallback ceiling in general form (algorithmic `progress_le_of_rawFallback`,
adversary `total_le_of_sane`): per-step marginal cost at most `b` gives total at most
`n • b + C 0 0 - C n n`. -/
theorem progress_le_of_marginalBound (C : ℕ → ℕ → R) (n : ℕ) (b : R)
    (hmarg : ∀ t, t < n → C t (t + 1) - C t t ≤ b) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1)) ≤ n • b + C 0 0 - C n n := by
  rw [progress_eq_prequential_sub_hindsight]
  have h : ∑ t ∈ range n, (C t (t + 1) - C t t) ≤ ∑ _t ∈ range n, b :=
    sum_le_sum fun t ht => hmarg t (mem_range.mp ht)
  rw [sum_const, card_range] at h
  exact sub_le_sub_right (add_le_add h le_rfl) _

end Order

/-! ### Instances: the same theorems at ℤ (bits) and ℝ (nats) -/

example (C : ℕ → ℕ → ℤ) (n : ℕ)
    (hhelp : ∀ t, t < n → C t (t + 1) - C t t ≤ C 0 (t + 1) - C 0 t) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      ≤ ∑ t ∈ range n, (lazySchedule C n t (t + 1) - lazySchedule C n (t + 1) (t + 1)) :=
  procrastination C n hhelp

example (C : ℕ → ℕ → ℝ) (n : ℕ)
    (hhelp : ∀ t, t < n → C t (t + 1) - C t t ≤ C 0 (t + 1) - C 0 t) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      ≤ ∑ t ∈ range n, (lazySchedule C n t (t + 1) - lazySchedule C n (t + 1) (t + 1)) :=
  procrastination C n hhelp

/-- Adversary's `procrastination_dominates`, recovered from the general theorem. -/
example (M : ℕ → ℝ) (ℓ : ℕ → ℕ → ℝ) (n : ℕ) (hlearn : ∀ t, t < n → ℓ t t ≤ ℓ 0 t) :
    ∑ t ∈ range n, (addCode M ℓ t (t + 1) - addCode M ℓ (t + 1) (t + 1))
      ≤ ∑ t ∈ range n,
          (addCode (fun s => if s < n then M 0 else M n)
              (fun s i => if s < n then ℓ 0 i else ℓ n i) t (t + 1)
            - addCode (fun s => if s < n then M 0 else M n)
              (fun s i => if s < n then ℓ 0 i else ℓ n i) (t + 1) (t + 1)) := by
  have h := procrastination (addCode M ℓ) n ((hhelp_addCode_iff M ℓ n).mpr hlearn)
  simpa only [lazySchedule_addCode] using h

end SchmidhuberScope.Merged

#print axioms SchmidhuberScope.Merged.reward_add_onlineSaving_eq_hindsightGain
#print axioms SchmidhuberScope.Merged.procrastination
#print axioms SchmidhuberScope.Merged.procrastination_strict
#print axioms SchmidhuberScope.Merged.totalProgress_addCode
#print axioms SchmidhuberScope.Merged.hhelp_addCode_iff
#print axioms SchmidhuberScope.Merged.lazySchedule_addCode
#print axioms SchmidhuberScope.Merged.progress_le_of_marginalBound
