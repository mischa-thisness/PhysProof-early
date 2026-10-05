import Mathlib

/-! Scoping file (designer, lens "adversary", 2026-10-04). Not a tracked module.

Paper S2 principle 3: "generate an intrinsic reward signal or curiosity reward signal in
proportion to the compression progress, that is, the number of saved bits."
Paper S2 principle 4: the controller will "maximize expected reward, including intrinsic
curiosity reward ... In other words, it will try to maximize the steepness of the
compressor's learning curve."
Paper S2.1: "a better explanation of the past can only help to better predict the future".

A4. For per-symbol (additive) codes the lifetime reward is the learner's online REGRET
against its own final compressor, minus model growth. Consequences: a learner that defers
all learning to the last step earns at least as much as any learner that learns along the
way; the reward is unbounded for a learner that predicts badly on purpose; a learner that
is already right earns zero; and discounting moves the optimal deferral, it does not
remove it. -/

namespace SchmidhuberScope.Adversary

open Finset

/-- instrument_00, restated locally so this file has a single import. -/
theorem cumulative_progress_eq_prequential_sub_hindsight (C : ℕ → ℕ → ℝ) (n : ℕ) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      = ∑ t ∈ range n, (C t (t + 1) - C t t) + C 0 0 - C n n := by
  induction n with
  | zero => simp
  | succ n ih => rw [sum_range_succ, sum_range_succ, ih]; ring

/-- Lifetime compression-progress reward over `n` steps. `C s t` = code length of the
    length-`t` history under the compressor held at step `s`. -/
def totalProgress (C : ℕ → ℕ → ℝ) (n : ℕ) : ℝ :=
  ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))

/-- Additive two-part code: compressor state `s` costs `M s` bits itself and charges
    `ℓ s i` bits for symbol `i`. -/
def addCode (M : ℕ → ℝ) (ℓ : ℕ → ℕ → ℝ) (s t : ℕ) : ℝ := M s + ∑ i ∈ range t, ℓ s i

/-- **Reward is regret.** Lifetime reward = (online loss of each symbol under the
    compressor in force when it arrived) - (loss of the final compressor on the same
    symbols) - (growth of the model). -/
theorem totalProgress_addCode (M : ℕ → ℝ) (ℓ : ℕ → ℕ → ℝ) (n : ℕ) :
    totalProgress (addCode M ℓ) n = ∑ t ∈ range n, (ℓ t t - ℓ n t) + (M 0 - M n) := by
  unfold totalProgress
  rw [cumulative_progress_eq_prequential_sub_hindsight]
  have h1 : ∀ t, addCode M ℓ t (t + 1) - addCode M ℓ t t = ℓ t t := by
    intro t; unfold addCode; rw [sum_range_succ]; ring
  simp only [h1]
  unfold addCode
  rw [sum_sub_distrib]
  simp
  ring

/-- The procrastinating learner: keep the initial compressor until the last step, then
    jump to the same final compressor. -/
def procrastinate (ℓ : ℕ → ℕ → ℝ) (n : ℕ) : ℕ → ℕ → ℝ :=
  fun s i => if s < n then ℓ 0 i else ℓ n i

def procrastinateM (M : ℕ → ℝ) (n : ℕ) : ℕ → ℝ := fun s => if s < n then M 0 else M n

theorem totalProgress_procrastinate (M : ℕ → ℝ) (ℓ : ℕ → ℕ → ℝ) (n : ℕ) :
    totalProgress (addCode (procrastinateM M n) (procrastinate ℓ n)) n
      = ∑ t ∈ range n, (ℓ 0 t - ℓ n t) + (M 0 - M n) := by
  rw [totalProgress_addCode]
  have hM0 : procrastinateM M n 0 = M 0 := by
    unfold procrastinateM; split_ifs with h
    · rfl
    · have : n = 0 := by omega
      rw [this]
  have hMn : procrastinateM M n n = M n := by simp [procrastinateM]
  rw [hM0, hMn]
  congr 1
  refine sum_congr rfl fun t ht => ?_
  have htn : t < n := mem_range.mp ht
  simp [procrastinate, htn]

/-- **Deferring learning never lowers the lifetime reward**, as long as each intermediate
    compressor codes the next symbol no worse than the initial one did. The gap is exactly
    the online saving the eager learner made along the way. -/
theorem procrastination_gap (M : ℕ → ℝ) (ℓ : ℕ → ℕ → ℝ) (n : ℕ) :
    totalProgress (addCode (procrastinateM M n) (procrastinate ℓ n)) n
      - totalProgress (addCode M ℓ) n = ∑ t ∈ range n, (ℓ 0 t - ℓ t t) := by
  rw [totalProgress_procrastinate, totalProgress_addCode, ← sub_sub_sub_cancel_right _ _ (M 0 - M n)]
  simp only [add_sub_cancel_right]
  rw [← sum_sub_distrib]
  refine sum_congr rfl fun t _ => ?_
  ring

theorem procrastination_dominates (M : ℕ → ℝ) (ℓ : ℕ → ℕ → ℝ) (n : ℕ)
    (hlearn : ∀ t < n, ℓ t t ≤ ℓ 0 t) :
    totalProgress (addCode M ℓ) n
      ≤ totalProgress (addCode (procrastinateM M n) (procrastinate ℓ n)) n := by
  have h := procrastination_gap M ℓ n
  have hnn : 0 ≤ ∑ t ∈ range n, (ℓ 0 t - ℓ t t) :=
    sum_nonneg fun t ht => sub_nonneg.mpr (hlearn t (mem_range.mp ht))
  linarith

theorem procrastination_strictly_dominates (M : ℕ → ℝ) (ℓ : ℕ → ℕ → ℝ) (n : ℕ)
    (hlearn : ∀ t < n, ℓ t t ≤ ℓ 0 t) (hstrict : ∃ t < n, ℓ t t < ℓ 0 t) :
    totalProgress (addCode M ℓ) n
      < totalProgress (addCode (procrastinateM M n) (procrastinate ℓ n)) n := by
  have h := procrastination_gap M ℓ n
  obtain ⟨t0, ht0, hlt⟩ := hstrict
  have hpos : 0 < ∑ t ∈ range n, (ℓ 0 t - ℓ t t) :=
    sum_pos' (fun t ht => sub_nonneg.mpr (hlearn t (mem_range.mp ht)))
      ⟨t0, mem_range.mpr ht0, sub_pos.mpr hlt⟩
  linarith

/-- **A learner that is right from the start earns nothing.** If each symbol is coded on
    arrival exactly as the final compressor codes it, and the model does not shrink,
    lifetime reward is zero, however regular the data. -/
theorem oracle_earns_zero (M : ℕ → ℝ) (ℓ : ℕ → ℕ → ℝ) (n : ℕ)
    (hright : ∀ t < n, ℓ t t = ℓ n t) (hM : M 0 = M n) :
    totalProgress (addCode M ℓ) n = 0 := by
  rw [totalProgress_addCode, hM, sub_self, add_zero]
  exact sum_eq_zero fun t ht => sub_eq_zero.mpr (hright t (mem_range.mp ht))

/-- **Sandbagging.** For any final compressor and any bound `B` there is a learning
    trajectory ending in that compressor whose lifetime reward exceeds `B`. -/
theorem sandbagging_unbounded (ℓfinal : ℕ → ℝ) (n : ℕ) (hn : 0 < n) (B : ℝ) :
    ∃ ℓ : ℕ → ℕ → ℝ, (∀ i, ℓ n i = ℓfinal i) ∧
      B < totalProgress (addCode (fun _ => 0) ℓ) n := by
  set S : ℝ := ∑ t ∈ range n, ℓfinal t with hS
  set K : ℝ := |B| + |S| + 1 with hK
  refine ⟨fun s i => if s < n then K else ℓfinal i, fun i => by simp, ?_⟩
  rw [totalProgress_addCode]
  have hsum : ∑ t ∈ range n, ((if t < n then K else ℓfinal t) - (if n < n then K else ℓfinal t))
      = ∑ t ∈ range n, (K - ℓfinal t) := by
    refine sum_congr rfl fun t ht => ?_
    simp [mem_range.mp ht]
  rw [hsum, sum_sub_distrib, sum_const, card_range, nsmul_eq_mul, ← hS]
  have hn1 : (1 : ℝ) ≤ n := by exact_mod_cast hn
  have hK0 : 0 ≤ K := by positivity
  have h1 : K ≤ n * K := by nlinarith
  have h2 : S ≤ |S| := le_abs_self S
  have h3 : B ≤ |B| := le_abs_self B
  linarith

/-- **Sane-learner ceiling.** If a new symbol never costs more than one bit under the
    compressor in force (raw storage is always available), and the final code is a valid
    description (not below a floor `F`), lifetime reward is at most `n - F + C 0 0`.
    On incompressible data (`n - c ≤ F`) that is at most `c + C 0 0`. -/
theorem total_le_of_sane (C : ℕ → ℕ → ℝ) (n : ℕ) (F : ℝ)
    (hmarg : ∀ t < n, C t (t + 1) - C t t ≤ 1) (hvalid : F ≤ C n n) :
    totalProgress C n ≤ n - F + C 0 0 := by
  unfold totalProgress
  rw [cumulative_progress_eq_prequential_sub_hindsight]
  have h : ∑ t ∈ range n, (C t (t + 1) - C t t) ≤ ∑ _t ∈ range n, (1 : ℝ) :=
    sum_le_sum fun t ht => hmarg t (mem_range.mp ht)
  rw [sum_const, card_range, nsmul_eq_mul, mul_one] at h
  linarith

theorem noise_bounded_under_valid_codes (C : ℕ → ℕ → ℝ) (n : ℕ) (F c : ℝ)
    (hmarg : ∀ t < n, C t (t + 1) - C t t ≤ 1) (hvalid : F ≤ C n n)
    (hincompressible : (n : ℝ) - c ≤ F) :
    totalProgress C n ≤ c + C 0 0 := by
  have := total_le_of_sane C n F hmarg hvalid
  linarith

/-! ### Discounting moves the optimal deferral; it does not remove it -/

/-- A one-switch learner on a stream whose symbols all cost `a` bits before the switch
    and `b` bits after it: the whole reward arrives as one lump of `k * (a - b)` at the
    switching step `k`. -/
theorem switch_reward (a b : ℝ) (k t : ℕ) :
    addCode (fun _ => 0) (fun s _ => if s < k then a else b) t (t + 1)
      - addCode (fun _ => 0) (fun s _ => if s < k then a else b) (t + 1) (t + 1)
      = if t + 1 = k then (k : ℝ) * (a - b) else 0 := by
  unfold addCode
  simp only [sum_const, card_range, nsmul_eq_mul, zero_add]
  by_cases h1 : t + 1 = k
  · have ht : t < k := by omega
    have ht' : ¬ (t + 1 < k) := by omega
    rw [if_pos ht, if_neg ht', if_pos h1, ← h1]
    push_cast; ring
  · rw [if_neg h1]
    by_cases ht : t + 1 < k
    · have : t < k := by omega
      rw [if_pos this, if_pos ht]; ring
    · have : ¬ t < k := by omega
      rw [if_neg this, if_neg ht]; ring

/-- Discounted value of switching at step `k` is `γ^k * (k * g)` with `g = a - b`.
    Switching one step LATER is strictly better exactly when `k < γ * (k + 1)`. -/
theorem discounted_deferral_pays_iff (γ g : ℝ) (k : ℕ) (hγ : 0 < γ) (hg : 0 < g) :
    γ ^ k * (k * g) < γ ^ (k + 1) * (((k : ℝ) + 1) * g) ↔ (k : ℝ) < γ * (k + 1) := by
  have hpow : 0 < γ ^ k := pow_pos hγ k
  have e : γ ^ (k + 1) * (((k : ℝ) + 1) * g) - γ ^ k * (k * g)
      = γ ^ k * g * (γ * (k + 1) - k) := by ring
  constructor
  · intro h
    have h' : 0 < γ ^ k * g * (γ * (k + 1) - k) := by rw [← e]; linarith
    have hc : 0 < γ ^ k * g := mul_pos hpow hg
    have := (mul_pos_iff_of_pos_left hc).mp h'
    linarith
  · intro h
    have hc : 0 < γ ^ k * g := mul_pos hpow hg
    have h' : 0 < γ ^ k * g * (γ * (k + 1) - k) := mul_pos hc (by linarith)
    rw [← e] at h'
    linarith

/-- With any discount factor above one half, learning at step 2 beats learning at step 1. -/
example (γ g : ℝ) (hγ : 1 / 2 < γ) (hg : 0 < g) :
    γ ^ 1 * ((1 : ℕ) * g) < γ ^ (1 + 1) * ((((1 : ℕ) : ℝ) + 1) * g) := by
  rw [discounted_deferral_pays_iff γ g 1 (by linarith) hg]
  push_cast; linarith

/-! ### Self-generated stream: a late self-model is the largest lump -/

/-- An agent whose own action bits cost 1 bit each until, at the last step, the
    compressor acquires a `P`-bit model that predicts them all: lifetime reward `n - P`. -/
theorem late_selfmodel_reward (n : ℕ) (P : ℝ) :
    totalProgress (addCode (procrastinateM (fun s => if s = 0 then 0 else P) n)
        (procrastinate (fun s _ => if s = 0 then 1 else 0) n)) n
      = (if n = 0 then 0 else (n : ℝ) - P) := by
  rw [totalProgress_procrastinate]
  by_cases hn : n = 0
  · subst hn; simp
  · simp [hn]; ring

end SchmidhuberScope.Adversary

#print axioms SchmidhuberScope.Adversary.totalProgress_addCode
#print axioms SchmidhuberScope.Adversary.procrastination_gap
#print axioms SchmidhuberScope.Adversary.procrastination_strictly_dominates
#print axioms SchmidhuberScope.Adversary.oracle_earns_zero
#print axioms SchmidhuberScope.Adversary.sandbagging_unbounded
#print axioms SchmidhuberScope.Adversary.noise_bounded_under_valid_codes
#print axioms SchmidhuberScope.Adversary.switch_reward
#print axioms SchmidhuberScope.Adversary.discounted_deferral_pays_iff
#print axioms SchmidhuberScope.Adversary.late_selfmodel_reward
