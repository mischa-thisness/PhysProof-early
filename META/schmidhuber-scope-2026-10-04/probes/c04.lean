import Mathlib
import PhysProof.Foundations.InformationTheory.JointDistribution

/-! Prober file for candidate c04 (scoping pass 2026-10-04).  NOT library code.

Schmidhuber 2009 (J. SICE 48(1) 21-32), S2 principles 3-4 and S2.1.

`C s t` = code length of the length-`t` history under the compressor held at step `s`.
Reward at step `t + 1` = `C t (t+1) - C (t+1) (t+1)` (bits saved when the compressor improves).

DISGUISE NOTE.  The conservation law below IS `instrument_00_telescoping.lean` rearranged: add and
subtract the telescoping sum of the initial compressor's marginals.  Nothing deeper is claimed.

Sections
  A. generic core over an ordered additive commutative group (ℤ bits and ℝ nats are instances)
  B. additive two-part codes ("reward is regret")
  C. ℝ corollaries: oracle, sandbagging, forget-relearn, marginal-bound ceiling
  D. discounting: algebraic iff, the same iff TIED to the actual discounted reward sum of the
     one-switch learner, and the ℤ/ℚ counter-model
  E. controls: non-vacuity witness of `hhelp`; kernel refutation of the hypothesis-free statement
  F. in-tree `FinDist` ties
-/

open Finset

namespace SchmidhuberScope.C04

/-! ## A. Generic core -/

section Identities

variable {R : Type*} [AddCommGroup R]

/-- Lifetime compression-progress reward over `n` steps. -/
def totalProgress (C : ℕ → ℕ → R) (n : ℕ) : R :=
  ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))

/-- instrument_00 over any additive commutative group. -/
theorem progress_eq_prequential_sub_hindsight (C : ℕ → ℕ → R) (n : ℕ) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      = ∑ t ∈ range n, (C t (t + 1) - C t t) + C 0 0 - C n n := by
  induction n with
  | zero => simp
  | succ n ih => rw [sum_range_succ, sum_range_succ, ih]; abel

/-- **Conservation law**: reward paid + online coding cost saved = hindsight gain. -/
theorem reward_add_onlineSaving_eq_hindsightGain (C : ℕ → ℕ → R) (n : ℕ) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      + ∑ t ∈ range n, ((C 0 (t + 1) - C 0 t) - (C t (t + 1) - C t t)) = C 0 n - C n n := by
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

/-- **Procrastination gap, as an EQUALITY, hypothesis-free** (new in this prober file for general
`C`): the lazy schedule out-earns the given one by exactly the online saving forgone.  The sign
of the gap is whatever the sign of the online saving is; `hhelp` is only needed for `≤`. -/
theorem procrastination_gap (C : ℕ → ℕ → R) (n : ℕ) :
    ∑ t ∈ range n, (lazySchedule C n t (t + 1) - lazySchedule C n (t + 1) (t + 1))
      - ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      = ∑ t ∈ range n, ((C 0 (t + 1) - C 0 t) - (C t (t + 1) - C t t)) := by
  rw [lazySchedule_total, ← reward_add_onlineSaving_eq_hindsightGain C n]
  abel

/-- Additive two-part code: state `s` costs `M s`, and charges `ℓ s i` for symbol `i`. -/
def addCode (M : ℕ → R) (ℓ : ℕ → ℕ → R) (s t : ℕ) : R := M s + ∑ i ∈ range t, ℓ s i

theorem addCode_marginal (M : ℕ → R) (ℓ : ℕ → ℕ → R) (s t : ℕ) :
    addCode M ℓ s (t + 1) - addCode M ℓ s t = ℓ s t := by
  unfold addCode; rw [sum_range_succ]; abel

/-- **Reward is regret** (against the learner's own final compressor) minus model growth. -/
theorem totalProgress_addCode (M : ℕ → R) (ℓ : ℕ → ℕ → R) (n : ℕ) :
    ∑ t ∈ range n, (addCode M ℓ t (t + 1) - addCode M ℓ (t + 1) (t + 1))
      = ∑ t ∈ range n, (ℓ t t - ℓ n t) + (M 0 - M n) := by
  rw [progress_eq_prequential_sub_hindsight]
  simp only [addCode_marginal]
  unfold addCode
  rw [sum_sub_distrib]
  simp
  abel

theorem lazySchedule_addCode (M : ℕ → R) (ℓ : ℕ → ℕ → R) (n s t : ℕ) :
    lazySchedule (addCode M ℓ) n s t
      = addCode (fun s => if s < n then M 0 else M n)
          (fun s i => if s < n then ℓ 0 i else ℓ n i) s t := by
  by_cases h : s < n <;> simp [lazySchedule, addCode, h]

end Identities

section Order

variable {R : Type*} [AddCommGroup R] [PartialOrder R] [IsOrderedAddMonoid R]

/-- **Procrastination**: if learning never hurts online prediction (`hhelp`, the paper's S2.1
assumption), deferring all learning to the last step collects at least as much undiscounted
reward. -/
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
theorem hhelp_addCode_iff (M : ℕ → R) (ℓ : ℕ → ℕ → R) (n : ℕ) :
    (∀ t, t < n → addCode M ℓ t (t + 1) - addCode M ℓ t t
        ≤ addCode M ℓ 0 (t + 1) - addCode M ℓ 0 t)
      ↔ ∀ t, t < n → ℓ t t ≤ ℓ 0 t := by
  simp only [addCode_marginal]

/-- Raw-fallback ceiling: per-step marginal cost at most `b` bounds the lifetime reward. -/
theorem progress_le_of_marginalBound (C : ℕ → ℕ → R) (n : ℕ) (b : R)
    (hmarg : ∀ t, t < n → C t (t + 1) - C t t ≤ b) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1)) ≤ n • b + C 0 0 - C n n := by
  rw [progress_eq_prequential_sub_hindsight]
  have h : ∑ t ∈ range n, (C t (t + 1) - C t t) ≤ ∑ _t ∈ range n, b :=
    sum_le_sum fun t ht => hmarg t (mem_range.mp ht)
  rw [sum_const, card_range] at h
  exact sub_le_sub_right (add_le_add h le_rfl) _

end Order

/-! ## C. Real-valued corollaries -/

theorem totalProgress_addCode' (M : ℕ → ℝ) (ℓ : ℕ → ℕ → ℝ) (n : ℕ) :
    totalProgress (addCode M ℓ) n = ∑ t ∈ range n, (ℓ t t - ℓ n t) + (M 0 - M n) :=
  totalProgress_addCode M ℓ n

/-- A learner right from the start earns nothing, however regular the data. -/
theorem oracle_earns_zero (M : ℕ → ℝ) (ℓ : ℕ → ℕ → ℝ) (n : ℕ)
    (hright : ∀ t < n, ℓ t t = ℓ n t) (hM : M 0 = M n) :
    totalProgress (addCode M ℓ) n = 0 := by
  rw [totalProgress_addCode', hM, sub_self, add_zero]
  exact sum_eq_zero fun t ht => sub_eq_zero.mpr (hright t (mem_range.mp ht))

/-- **Sandbagging**: any final compressor, any bound `B`: some trajectory ending there earns
more than `B`.  (The witness charges an unboundedly large per-symbol cost; see
`progress_le_of_marginalBound` for the ceiling once marginal cost is bounded.) -/
theorem sandbagging_unbounded (ℓfinal : ℕ → ℝ) (n : ℕ) (hn : 0 < n) (B : ℝ) :
    ∃ ℓ : ℕ → ℕ → ℝ, (∀ i, ℓ n i = ℓfinal i) ∧
      B < totalProgress (addCode (fun _ => 0) ℓ) n := by
  set S : ℝ := ∑ t ∈ range n, ℓfinal t with hS
  set K : ℝ := |B| + |S| + 1 with hK
  refine ⟨fun s i => if s < n then K else ℓfinal i, fun i => by simp, ?_⟩
  rw [totalProgress_addCode']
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

/-- The sandbagging witness can be taken to SATISFY `hhelp` (it is a lazy learner with a bad
start), so `hhelp` does not exclude it. -/
theorem sandbagging_unbounded_with_hhelp (ℓfinal : ℕ → ℝ) (n : ℕ) (hn : 0 < n) (B : ℝ) :
    ∃ ℓ : ℕ → ℕ → ℝ, (∀ i, ℓ n i = ℓfinal i) ∧ (∀ t, t < n → ℓ t t ≤ ℓ 0 t) ∧
      B < totalProgress (addCode (fun _ => 0) ℓ) n := by
  set S : ℝ := ∑ t ∈ range n, ℓfinal t with hS
  set K : ℝ := |B| + |S| + 1 with hK
  refine ⟨fun s i => if s < n then K else ℓfinal i, fun i => by simp, ?_, ?_⟩
  · intro t ht; simp [ht, hn]
  rw [totalProgress_addCode']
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

/-- **Forget-relearn**: `(a - b)` per symbol that arrived while the compressor was forgotten. -/
theorem forget_relearn_net (a b : ℝ) (F : ℕ → Prop) [DecidablePred F] (n : ℕ) (hn : ¬ F n) :
    totalProgress (addCode (fun _ => 0) (fun s _ => if F s then a else b)) n
      = (a - b) * ((range n).filter F).card := by
  rw [totalProgress_addCode']
  simp only [if_neg hn]
  have h : ∀ t ∈ range n, ((if F t then a else b) - b) = if F t then (a - b) else 0 := by
    intro t _; split_ifs <;> ring
  rw [sub_self, add_zero, sum_congr rfl h, ← sum_filter, sum_const, nsmul_eq_mul]
  ring

/-! ## D. Discounting -/

/-- Bare algebra (designer form). -/
theorem discounted_deferral_pays_iff (γ g : ℝ) (k : ℕ) (hγ : 0 < γ) (hg : 0 < g) :
    γ ^ k * (k * g) < γ ^ (k + 1) * (((k : ℝ) + 1) * g) ↔ (k : ℝ) < γ * (k + 1) := by
  have hpow : 0 < γ ^ k := pow_pos hγ k
  have e : γ ^ (k + 1) * (((k : ℝ) + 1) * g) - γ ^ k * (k * g)
      = γ ^ k * g * (γ * (k + 1) - k) := by ring
  have hc : 0 < γ ^ k * g := mul_pos hpow hg
  constructor
  · intro h
    have h' : 0 < γ ^ k * g * (γ * (k + 1) - k) := by rw [← e]; linarith
    have := (mul_pos_iff_of_pos_left hc).mp h'
    linarith
  · intro h
    have h' : 0 < γ ^ k * g * (γ * (k + 1) - k) := mul_pos hc (by linarith)
    rw [← e] at h'
    linarith

/-- Discounted lifetime reward, reward of step `t + 1` weighted `γ ^ t`. -/
def discountedProgress (γ : ℝ) (C : ℕ → ℕ → ℝ) (n : ℕ) : ℝ :=
  ∑ t ∈ range n, γ ^ t * (C t (t + 1) - C (t + 1) (t + 1))

/-- One-switch learner: every symbol costs `a` before the switch at step `k`, `b` after. -/
def switchCode (a b : ℝ) (k : ℕ) : ℕ → ℕ → ℝ :=
  addCode (fun _ => 0) (fun s _ => if s < k then a else b)

theorem switch_reward (a b : ℝ) (k t : ℕ) :
    switchCode a b k t (t + 1) - switchCode a b k (t + 1) (t + 1)
      = if t + 1 = k then (k : ℝ) * (a - b) else 0 := by
  unfold switchCode addCode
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

/-- The whole discounted reward of a switch at step `j + 1 ≤ n` is one lump, weighted `γ ^ j`
(NOT `γ ^ (j + 1)`: the designer iff's exponent is off by one, harmlessly, see next theorem). -/
theorem discountedProgress_switch (γ a b : ℝ) (j n : ℕ) (hj : j < n) :
    discountedProgress γ (switchCode a b (j + 1)) n = γ ^ j * (((j : ℝ) + 1) * (a - b)) := by
  unfold discountedProgress
  simp only [switch_reward]
  rw [sum_eq_single j]
  · simp
  · intro t _ htj
    have : ¬ (t + 1 = j + 1) := by omega
    rw [if_neg this, mul_zero]
  · intro h; exact absurd (mem_range.mpr hj) h

/-- **Discount boundary, tied to the actual reward sums**: for the one-switch learner with
gain `a - b > 0`, switching at step `j + 2` instead of `j + 1` raises the discounted lifetime
reward iff `j + 1 < γ (j + 2)`.  So for every `γ < 1` deferral stops paying at a finite step,
and for `γ = 1` it pays forever (which is `procrastination`). -/
theorem discounted_switch_deferral_iff (γ a b : ℝ) (j n : ℕ) (hγ : 0 < γ) (hab : b < a)
    (hj : j + 1 < n) :
    discountedProgress γ (switchCode a b (j + 1)) n
        < discountedProgress γ (switchCode a b (j + 2)) n
      ↔ (j : ℝ) + 1 < γ * ((j : ℝ) + 2) := by
  rw [discountedProgress_switch γ a b j n (by omega),
    discountedProgress_switch γ a b (j + 1) n hj]
  have h := discounted_deferral_pays_iff γ (a - b) (j + 1) hγ (sub_pos.mpr hab)
  push_cast at h ⊢
  have e1 : γ ^ j * ((↑j + 1) * (a - b)) < γ ^ (j + 1) * ((↑j + 1 + 1) * (a - b))
      ↔ γ ^ (j + 1) * ((↑j + 1) * (a - b)) < γ ^ (j + 1 + 1) * ((↑j + 1 + 1) * (a - b)) := by
    rw [pow_succ γ (j + 1), pow_succ γ j]
    constructor
    · intro h'
      have := mul_lt_mul_of_pos_right h' hγ
      nlinarith [this]
    · intro h'
      have h2 : γ ^ j * ((↑j + 1) * (a - b)) * γ < γ ^ j * γ * ((↑j + 1 + 1) * (a - b)) * γ := by
        nlinarith [h']
      exact lt_of_mul_lt_mul_right h2 hγ.le
  rw [e1, h]
  constructor <;> intro h' <;> linarith

/-- Undiscounted (`γ = 1`): deferring the switch always pays, at every step. -/
example (a b : ℝ) (j n : ℕ) (hab : b < a) (hj : j + 1 < n) :
    discountedProgress 1 (switchCode a b (j + 1)) n
      < discountedProgress 1 (switchCode a b (j + 2)) n := by
  rw [discounted_switch_deferral_iff 1 a b j n one_pos hab hj]; linarith

/-- Counter-model (algorithmic designer): under `hhelp`, with discount 1/4, the lazy schedule
earns strictly LESS than the eager one.  So `procrastination` is false once discounted. -/
theorem discount_reverses_procrastination :
    ∃ (C : ℕ → ℕ → ℤ) (γ : ℚ), 0 < γ ∧ γ < 1 ∧
      (∀ t, t < 2 → C t (t + 1) - C t t ≤ C 0 (t + 1) - C 0 t) ∧
      (∑ t ∈ range 2, γ ^ t * ((lazySchedule C 2 t (t + 1) - lazySchedule C 2 (t + 1) (t + 1) : ℤ) : ℚ))
        < ∑ t ∈ range 2, γ ^ t * ((C t (t + 1) - C (t + 1) (t + 1) : ℤ) : ℚ) := by
  refine ⟨fun s t => if s = 0 then (t : ℤ) else 0, 1 / 4, by norm_num, by norm_num, ?_, ?_⟩
  · intro t ht
    interval_cases t <;> simp
  · simp [sum_range_succ, lazySchedule]
    norm_num

/-! ## E. Controls -/

/-- Non-vacuity of `hhelp` + strictness: `ℓ s i = 1/(s+1)`, `n = 3`.  Eager earns 13/12, lazy 9/4. -/
theorem hhelp_witness :
    (∀ t, t < 3 → addCode (fun _ => (0:ℝ)) (fun s _ => 1 / ((s:ℝ) + 1)) t (t + 1)
          - addCode (fun _ => (0:ℝ)) (fun s _ => 1 / ((s:ℝ) + 1)) t t
        ≤ addCode (fun _ => (0:ℝ)) (fun s _ => 1 / ((s:ℝ) + 1)) 0 (t + 1)
          - addCode (fun _ => (0:ℝ)) (fun s _ => 1 / ((s:ℝ) + 1)) 0 t) ∧
    totalProgress (addCode (fun _ => (0:ℝ)) (fun s _ => 1 / ((s:ℝ) + 1))) 3 = 13 / 12 ∧
    totalProgress (lazySchedule (addCode (fun _ => (0:ℝ)) (fun s _ => 1 / ((s:ℝ) + 1))) 3) 3
      = 9 / 4 := by
  refine ⟨?_, ?_, ?_⟩
  · rw [hhelp_addCode_iff]
    intro t ht
    interval_cases t <;> norm_num
  · rw [totalProgress_addCode']
    simp [sum_range_succ]; norm_num
  · unfold totalProgress
    rw [lazySchedule_total]
    simp [addCode]; norm_num

/-- **The hypothesis-free procrastination statement is FALSE** (general-`C` form):
forget-then-relearn (`ℓ s _ = if s = 1 then 5 else 0`, `n = 2`) beats the lazy schedule. -/
theorem procrastination_needs_hhelp :
    ¬ ∀ (C : ℕ → ℕ → ℝ) (n : ℕ),
        ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
          ≤ ∑ t ∈ range n, (lazySchedule C n t (t + 1) - lazySchedule C n (t + 1) (t + 1)) := by
  intro h
  have h2 := h (addCode (fun _ => 0) (fun s _ => if s = 1 then 5 else 0)) 2
  rw [lazySchedule_total, totalProgress_addCode] at h2
  simp [addCode] at h2
  norm_num at h2

/-- Degenerate cases: empty history earns zero on both schedules; a constant compressor earns
zero. -/
example (C : ℕ → ℕ → ℝ) : totalProgress C 0 = 0 := by simp [totalProgress]
example (f : ℕ → ℝ) (n : ℕ) : totalProgress (fun _ t => f t) n = 0 := by simp [totalProgress]

/-! ## F. In-tree `FinDist` ties -/

section FinDistTies

open PhysProof.InformationTheory

variable {α : Type*} [Fintype α]

/-- Sample-path form: lifetime reward = Σ (surprisal on arrival − surprisal in hindsight). -/
theorem lifetime_reward_eq_regret (q : ℕ → FinDist α) (x : ℕ → α) (n : ℕ) :
    totalProgress (addCode (fun _ => 0) (fun s i => infoContent (q s) (x i))) n
      = ∑ t ∈ range n, (infoContent (q t) (x t) - infoContent (q n) (x t)) := by
  rw [totalProgress_addCode']; simp

/-- Expected form: cumulative redundancy along the way minus `n` × final redundancy. -/
theorem expected_lifetime_reward_eq_cumulative_redundancy (p : FinDist α) (q : ℕ → FinDist α)
    (hq : ∀ s i, 0 < (q s).prob i) (n : ℕ) :
    totalProgress (addCode (fun _ => 0) (fun s _ => crossEntropy p (q s))) n
      = ∑ t ∈ range n, klDivD p (q t) - (n : ℝ) * klDivD p (q n) := by
  rw [totalProgress_addCode']
  simp only [sub_self, add_zero]
  rw [sum_sub_distrib, sum_const, card_range, nsmul_eq_mul]
  have h : ∀ s, crossEntropy p (q s) = H p + klDivD p (q s) :=
    fun s => crossEntropy_eq_H_add_kl p (q s) (hq s)
  simp only [h]
  rw [sum_add_distrib, sum_const, card_range, nsmul_eq_mul]
  ring

/-- A learner holding the true (full-support) source from the start: zero expected reward. -/
theorem expected_lifetime_reward_zero_at_truth (p : FinDist α) (hp : ∀ i, 0 < p.prob i) (n : ℕ) :
    totalProgress (addCode (fun _ => 0) (fun (_ : ℕ) _ => crossEntropy p p)) n = 0 := by
  rw [expected_lifetime_reward_eq_cumulative_redundancy p (fun _ => p) (fun _ => hp) n]
  simp [klDivD_self]

end FinDistTies

end SchmidhuberScope.C04

#print axioms SchmidhuberScope.C04.progress_eq_prequential_sub_hindsight
#print axioms SchmidhuberScope.C04.reward_add_onlineSaving_eq_hindsightGain
#print axioms SchmidhuberScope.C04.lazySchedule_total
#print axioms SchmidhuberScope.C04.procrastination_gap
#print axioms SchmidhuberScope.C04.totalProgress_addCode
#print axioms SchmidhuberScope.C04.lazySchedule_addCode
#print axioms SchmidhuberScope.C04.procrastination
#print axioms SchmidhuberScope.C04.procrastination_strict
#print axioms SchmidhuberScope.C04.hhelp_addCode_iff
#print axioms SchmidhuberScope.C04.progress_le_of_marginalBound
#print axioms SchmidhuberScope.C04.oracle_earns_zero
#print axioms SchmidhuberScope.C04.sandbagging_unbounded
#print axioms SchmidhuberScope.C04.sandbagging_unbounded_with_hhelp
#print axioms SchmidhuberScope.C04.forget_relearn_net
#print axioms SchmidhuberScope.C04.discounted_deferral_pays_iff
#print axioms SchmidhuberScope.C04.switch_reward
#print axioms SchmidhuberScope.C04.discountedProgress_switch
#print axioms SchmidhuberScope.C04.discounted_switch_deferral_iff
#print axioms SchmidhuberScope.C04.discount_reverses_procrastination
#print axioms SchmidhuberScope.C04.hhelp_witness
#print axioms SchmidhuberScope.C04.procrastination_needs_hhelp
#print axioms SchmidhuberScope.C04.lifetime_reward_eq_regret
#print axioms SchmidhuberScope.C04.expected_lifetime_reward_eq_cumulative_redundancy
#print axioms SchmidhuberScope.C04.expected_lifetime_reward_zero_at_truth
