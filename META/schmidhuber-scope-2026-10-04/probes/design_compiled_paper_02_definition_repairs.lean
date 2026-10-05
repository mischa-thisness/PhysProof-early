/-
Scoping instrument (designer, lens compiled_paper, 2026-10-04). NOT project source.
Three places where the paper's printed definitions do not typecheck as printed.
-/
import Mathlib

set_option autoImplicit false

namespace SchmidhuberScope.CompiledPaper.Repairs

/-! ## R1. Sign of beauty (S3.3 "proportional to the number of bits", S3.4 eq. (1)) -/

/-- Printed convention: B = c * bits with c > 0. Then discrete interestingness
    I t = B (t+1) - B t is nonnegative at every step IFF the code length never falls. -/
theorem printed_sign_interest_nonneg_iff (c : ℝ) (hc : 0 < c) (L : ℕ → ℝ) :
    (∀ t, 0 ≤ c * L (t + 1) - c * L t) ↔ Monotone L := by
  constructor
  · intro h
    refine monotone_nat_of_le_succ (fun t => ?_)
    have := h t
    nlinarith
  · intro h t
    have := h (Nat.le_succ t)
    nlinarith

/-- Repaired convention (the author's 2010 wording, "the negative number of bits"):
    interestingness is nonnegative at every step IFF the code length never rises. -/
theorem repaired_sign_interest_nonneg_iff (c : ℝ) (hc : 0 < c) (L : ℕ → ℝ) :
    (∀ t, 0 ≤ (-(c * L (t + 1))) - (-(c * L t))) ↔ Antitone L := by
  constructor
  · intro h
    refine antitone_nat_of_succ_le (fun t => ?_)
    have := h t
    nlinarith
  · intro h t
    have := h (Nat.le_succ t)
    nlinarith

/-- Under the printed convention every step of actual learning is strictly negative interest. -/
theorem printed_sign_learning_is_negative (c : ℝ) (hc : 0 < c) (L : ℕ → ℝ) (t : ℕ)
    (hlearn : L (t + 1) < L t) : c * L (t + 1) - c * L t < 0 := by nlinarith

/-- Non-vacuity witness for both: a strictly improving compressor exists (L t = -t is antitone,
    not monotone), so the two conventions genuinely disagree. -/
example : Antitone (fun t : ℕ => -(t : ℝ)) ∧ ¬ Monotone (fun t : ℕ => -(t : ℝ)) := by
  refine ⟨fun a b h => by simpa using (Nat.cast_le (α := ℝ)).mpr h, fun h => ?_⟩
  have := h (Nat.zero_le 1)
  norm_num at this

/-! ## R2. The reward inside its own history (long version eqs (2), (5); SICE principles 1 + 3) -/

/-- `A r` = code length of the grown history under the OLD compressor when the reward entry
    of the newest history element is `r`; `B r` likewise under the NEW compressor.
    Eq. (5) with f(a,b) = a - b, g(a,b) = a + b, r_ext = 0 demands  r = A r - B r.
    (i) With nonnegative code lengths the equation can have NO solution. -/
theorem sync_reward_no_solution :
    ∃ A B : ℝ → ℝ, (∀ r, 0 ≤ A r) ∧ (∀ r, 0 ≤ B r) ∧ ¬ ∃ r : ℝ, r = A r - B r := by
  refine ⟨fun r => |r| + 1, fun _ => 0, fun r => by positivity, fun _ => le_refl 0, ?_⟩
  rintro ⟨r, hr⟩
  simp only [sub_zero] at hr
  have h1 : r ≤ |r| := le_abs_self r
  linarith

/-- (ii) ... or MORE THAN ONE solution. -/
theorem sync_reward_two_solutions :
    ∃ A B : ℝ → ℝ, (∀ r, 0 ≤ A r) ∧ (∀ r, 0 ≤ B r) ∧
      ∃ r₁ r₂ : ℝ, r₁ ≠ r₂ ∧ r₁ = A r₁ - B r₁ ∧ r₂ = A r₂ - B r₂ := by
  refine ⟨fun r => r ^ 2, fun _ => 0, fun r => sq_nonneg r, fun _ => le_refl 0, 0, 1, ?_, ?_, ?_⟩
  · norm_num
  · norm_num
  · norm_num

/-- (ii') If neither compressor's code length depends on the reward entry, the solution is unique:
    the loop is harmless exactly when the reward is not really in the compressed history. -/
theorem sync_reward_unique_of_const (a b : ℝ) : ∃! r : ℝ, r = (fun _ : ℝ => a) r - (fun _ : ℝ => b) r :=
  ⟨a - b, rfl, fun y hy => hy⟩

/-- The delayed scheme (eq. (6) with tau > t): the reward at step t+1 is a function `F t` of
    the reward sequence that depends only on entries of index ≤ t. -/
noncomputable def delayedReward (F : ℕ → (ℕ → ℝ) → ℝ) (r0 : ℝ) : ℕ → ℝ
  | 0 => r0
  | t + 1 => F t (fun i => if _h : i < t + 1 then delayedReward F r0 i else 0)

/-- (iii) With a one-step delay the reward sequence exists and is unique. -/
theorem delayed_reward_exists_unique (F : ℕ → (ℕ → ℝ) → ℝ) (r0 : ℝ)
    (hF : ∀ t (r r' : ℕ → ℝ), (∀ i, i ≤ t → r i = r' i) → F t r = F t r') :
    ∃! r : ℕ → ℝ, r 0 = r0 ∧ ∀ t, r (t + 1) = F t r := by
  refine ⟨delayedReward F r0, ⟨by rw [delayedReward], fun t => ?_⟩, ?_⟩
  · rw [delayedReward]
    refine hF t _ _ (fun i hi => ?_)
    have : i < t + 1 := Nat.lt_succ_of_le hi
    simp [this]
  · rintro r ⟨h0, hstep⟩
    have key : ∀ t, ∀ i, i ≤ t → r i = delayedReward F r0 i := by
      intro t
      induction t with
      | zero =>
        intro i hi
        have : i = 0 := Nat.le_zero.mp hi
        subst this
        rw [h0, delayedReward]
      | succ t ih =>
        intro i hi
        rcases Nat.lt_or_ge i (t + 1) with hlt | hge
        · exact ih i (Nat.lt_succ_iff.mp hlt)
        · have hi' : i = t + 1 := le_antisymm hi hge
          subst hi'
          rw [hstep t, delayedReward]
          refine hF t _ _ (fun j hj => ?_)
          have hjlt : j < t + 1 := Nat.lt_succ_of_le hj
          simp [hjlt, ih j hj]
    funext t
    exact key t t (le_refl t)

/-! ## R3. Figure 1 construction plan (S5 caption) -/

/-- "three rotated, superimposed grids based on lines with slopes ±1 or ±1/2^3 or ±2^3/1":
    the six slopes pair into exactly three perpendicular families. -/
theorem fig1_slopes_pair_into_three_orthogonal_grids :
    (1 : ℚ) * (-1) = -1 ∧ (1 / 2 ^ 3 : ℚ) * (-(2 ^ 3)) = -1 ∧ (2 ^ 3 : ℚ) * (-(1 / 2 ^ 3)) = -1 := by
  norm_num

/-- After the caption's final "vertically compressed by a factor of 1 - 2^-4" no pair stays
    perpendicular: the product of the compressed slopes is -(15/16)^2, not -1. -/
theorem fig1_compression_breaks_orthogonality (s s' : ℚ) (h : s * s' = -1) :
    ((1 - 1 / 2 ^ 4) * s) * ((1 - 1 / 2 ^ 4) * s') = -(225 / 256) ∧ (-(225 / 256) : ℚ) ≠ -1 := by
  refine ⟨?_, by norm_num⟩
  have : ((1 - 1 / 2 ^ 4 : ℚ) * s) * ((1 - 1 / 2 ^ 4) * s') = (1 - 1 / 2 ^ 4) ^ 2 * (s * s') := by ring
  rw [this, h]; norm_num

/-! ## R4. S2 budget against a measured compressed-TV rate (UNVERIFIED literals: Itti and Baldi 2009,
     Vision Research, Table 1, "0.25 ± 0.16 Mbyte/s", read by the empirical lit agent from the NIH author
     manuscript through tag-stripped XML; must be re-read against the version of record before landing). -/

/-- The paper's budget: exact equality of its own five numerals. -/
theorem storage_arithmetic_is_an_equality :
    ((10 : ℚ) ^ 10 * 10 ^ 4 * 6 / 2) = 3 * 10 ^ 9 * 10 ^ 5 := by norm_num

/-- Lower edge of the measured TV rate, in bits/s at 10^6 bytes per Mbyte, exceeds the budget 7.2-fold. -/
theorem tv_lower_edge_exceeds_budget :
    (72 / 10 : ℚ) * 10 ^ 5 = (25 / 100 - 16 / 100) * 8 * 10 ^ 6 := by norm_num

/-- Centre value exceeds it 20-fold. -/
theorem tv_centre_exceeds_budget : (20 : ℚ) * 10 ^ 5 = (25 / 100) * 8 * 10 ^ 6 := by norm_num

/-! ## Controls -/

/-- R1 control: the hypothesis 0 < c is needed — at c = 0 the left side holds for a strictly
    improving compressor, which is not monotone. -/
theorem printed_sign_iff_fails_at_zero :
    ¬ ((∀ t : ℕ, 0 ≤ (0 : ℝ) * (fun t : ℕ => -(t : ℝ)) (t + 1) - 0 * (fun t : ℕ => -(t : ℝ)) t) ↔
        Monotone (fun t : ℕ => -(t : ℝ))) := by
  intro h
  have hm := h.mp (fun t => by simp)
  have := hm (Nat.zero_le 1)
  norm_num at this

/-- R2 control: the locality hypothesis `hF` of the delayed scheme is needed — if `F t` may read
    index t+1 (no delay) there may be no reward sequence at all. -/
theorem delayed_reward_needs_locality :
    ¬ ∃ r : ℕ → ℝ, r 0 = 0 ∧ ∀ t, r (t + 1) = (fun (t : ℕ) (r : ℕ → ℝ) => r (t + 1) + 1) t r := by
  rintro ⟨r, -, h⟩
  have := h 0
  simp at this

/-- R2, sharper witness: BOUNDED, integer-valued code lengths. The old compressor spends one bit on the
    reward entry exactly when the reward is not positive ("I expected to be rewarded"); the new one
    spends none. Then eq. (5) reads  r = 1 if r ≤ 0, r = 0 otherwise  — a liar loop with no solution. -/
theorem sync_reward_liar_no_solution :
    ¬ ∃ r : ℝ, r = (fun r : ℝ => if r ≤ 0 then (1 : ℝ) else 0) r - (fun _ : ℝ => (0 : ℝ)) r := by
  rintro ⟨r, hr⟩
  simp only [sub_zero] at hr
  by_cases h : r ≤ 0
  · rw [if_pos h] at hr; linarith
  · rw [if_neg h] at hr; exact h (le_of_eq hr)

end SchmidhuberScope.CompiledPaper.Repairs

open SchmidhuberScope.CompiledPaper.Repairs in
#print axioms printed_sign_interest_nonneg_iff
open SchmidhuberScope.CompiledPaper.Repairs in
#print axioms sync_reward_no_solution
open SchmidhuberScope.CompiledPaper.Repairs in
#print axioms sync_reward_two_solutions
open SchmidhuberScope.CompiledPaper.Repairs in
#print axioms delayed_reward_exists_unique
open SchmidhuberScope.CompiledPaper.Repairs in
#print axioms fig1_compression_breaks_orthogonality
open SchmidhuberScope.CompiledPaper.Repairs in
#print axioms delayed_reward_needs_locality
open SchmidhuberScope.CompiledPaper.Repairs in
#print axioms sync_reward_liar_no_solution
