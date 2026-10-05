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

/-! ##########################################################################################
    SKEPTIC ADDITIONS (c04 mathematical skeptic, 2026-10-05).  Everything above this line is a
    verbatim copy of probes/c04.lean (the prober's file, not modified).  Everything below is mine.
    ########################################################################################## -/

namespace SchmidhuberScope.C04.Skeptic

open Finset SchmidhuberScope.C04

/-! ### S1. The conservation law is blind to the reward's leading term -/

/-- Replace `C t (t + 1)` (old compressor on the new history) by an ARBITRARY `X t`: the
"conservation law" still holds.  So it carries no information about how compressor `t` codes
symbol `t + 1`; it is `a - c = (a - b) + (b - c)` summed. -/
theorem law_blind_to_cross_term {R : Type*} [AddCommGroup R] (C : ℕ → ℕ → R) (X : ℕ → R) (n : ℕ) :
    ∑ t ∈ range n, (X t - C (t + 1) (t + 1))
      + ∑ t ∈ range n, ((C 0 (t + 1) - C 0 t) - (X t - C t t)) = C 0 n - C n n := by
  induction n with
  | zero => simp
  | succ n ih => rw [sum_range_succ, sum_range_succ, add_add_add_comm, ih]; abel

/-! ### S2. Exact characterisation: `hhelp` is sufficient, not necessary -/

section Order
variable {R : Type*} [AddCommGroup R] [PartialOrder R] [IsOrderedAddMonoid R]

theorem procrastination_iff (C : ℕ → ℕ → R) (n : ℕ) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
        ≤ ∑ t ∈ range n, (lazySchedule C n t (t + 1) - lazySchedule C n (t + 1) (t + 1))
      ↔ 0 ≤ ∑ t ∈ range n, ((C 0 (t + 1) - C 0 t) - (C t (t + 1) - C t t)) := by
  rw [← procrastination_gap C n, sub_nonneg]

theorem procrastination_strict_iff (C : ℕ → ℕ → R) (n : ℕ) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
        < ∑ t ∈ range n, (lazySchedule C n t (t + 1) - lazySchedule C n (t + 1) (t + 1))
      ↔ 0 < ∑ t ∈ range n, ((C 0 (t + 1) - C 0 t) - (C t (t + 1) - C t t)) := by
  rw [← procrastination_gap C n, sub_pos]

end Order

/-- `hhelp` FAILS (compressor 1 is worse than compressor 0 on symbol 1) and yet the lazy schedule
strictly out-earns the eager one.  ℤ-valued, all code lengths nonnegative. -/
theorem hhelp_not_necessary :
    ∃ C : ℕ → ℕ → ℤ, (∀ s t, 0 ≤ C s t) ∧
      ¬ (∀ t, t < 3 → C t (t + 1) - C t t ≤ C 0 (t + 1) - C 0 t) ∧
      ∑ t ∈ range 3, (C t (t + 1) - C (t + 1) (t + 1))
        < ∑ t ∈ range 3, (lazySchedule C 3 t (t + 1) - lazySchedule C 3 (t + 1) (t + 1)) := by
  refine ⟨fun s t => (if s = 0 then 10 else if s = 1 then 11 else 0) * (t : ℤ), ?_, ?_, ?_⟩
  · intro s t
    dsimp only
    split_ifs <;> positivity
  · intro h
    have := h 1 (by norm_num)
    norm_num at this
  · simp [sum_range_succ, lazySchedule]

/-! ### S3. Vacuity: the hypotheses of `procrastination_strict` are jointly satisfiable over ℤ
with nonnegative, history-monotone integer code lengths -/

theorem procrastination_strict_hyps_satisfiable :
    ∃ (C : ℕ → ℕ → ℤ) (n t₀ : ℕ), (∀ s t, 0 ≤ C s t) ∧ (∀ s t, C s t ≤ C s (t + 1)) ∧
      (∀ t, t < n → C t (t + 1) - C t t ≤ C 0 (t + 1) - C 0 t) ∧ t₀ < n ∧
      C t₀ (t₀ + 1) - C t₀ t₀ < C 0 (t₀ + 1) - C 0 t₀ ∧
      ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1)) = 1 ∧
      ∑ t ∈ range n, (lazySchedule C n t (t + 1) - lazySchedule C n (t + 1) (t + 1)) = 2 := by
  refine ⟨fun s t => if s = 0 then 2 * (t : ℤ) else (t : ℤ), 2, 1, ?_, ?_, ?_, by norm_num, ?_, ?_, ?_⟩
  · intro s t; dsimp only; split_ifs <;> positivity
  · intro s t; dsimp only; split_ifs <;> push_cast <;> linarith
  · intro t ht
    interval_cases t <;> simp
  · simp
  · simp [sum_range_succ]
  · simp [sum_range_succ, lazySchedule]

/-! ### S4. `expected_lifetime_reward_zero_at_truth` says nothing about truth -/

section Const
open PhysProof.InformationTheory
variable {α : Type*} [Fintype α]

/-- ANY constant predictor `q` (true or false), with NO support hypothesis, earns zero.
The prober's theorem is the case `q = p` with an unused `hp`. -/
theorem constant_predictor_earns_zero (p q : FinDist α) (n : ℕ) :
    totalProgress (addCode (fun _ => 0) (fun (_ : ℕ) _ => crossEntropy p q)) n = 0 := by
  simp [totalProgress, addCode]

/-- Same for a constant code of any shape. -/
theorem constant_code_earns_zero (c : ℕ → ℝ) (m : ℝ) (n : ℕ) :
    totalProgress (addCode (fun _ => m) (fun (_ : ℕ) i => c i)) n = 0 := by
  simp [totalProgress, addCode]

end Const

/-! ### S5. Sandbagging with the endpoints held fixed -/

/-- With the INITIAL compressor fixed, `hhelp` DOES bound the total (by the hindsight gain).
So `sandbagging_unbounded_with_hhelp` is unbounded only because it is free to pick a bad start. -/
theorem hhelp_bounds_reward_fixed_init (ℓ : ℕ → ℕ → ℝ) (n : ℕ)
    (hh : ∀ t, t < n → ℓ t t ≤ ℓ 0 t) :
    totalProgress (addCode (fun _ => 0) ℓ) n ≤ ∑ t ∈ range n, (ℓ 0 t - ℓ n t) := by
  rw [totalProgress_addCode']
  simp only [sub_self, add_zero]
  exact sum_le_sum fun t ht => sub_le_sub_right (hh t (mem_range.mp ht)) _

/-- Hence: "any bound is beaten under hhelp" is FALSE once the initial compressor is pinned. -/
theorem sandbagging_with_hhelp_false_for_fixed_init :
    ¬ ∀ (ℓinit ℓfinal : ℕ → ℝ) (n : ℕ), 0 < n → ∀ B : ℝ,
        ∃ ℓ : ℕ → ℕ → ℝ, (∀ i, ℓ 0 i = ℓinit i) ∧ (∀ i, ℓ n i = ℓfinal i) ∧
          (∀ t, t < n → ℓ t t ≤ ℓ 0 t) ∧ B < totalProgress (addCode (fun _ => 0) ℓ) n := by
  intro h
  obtain ⟨ℓ, h0, hn, hh, hB⟩ := h (fun _ => 0) (fun _ => 0) 1 one_pos 0
  have hb := hhelp_bounds_reward_fixed_init ℓ 1 hh
  simp [h0, hn] at hb
  linarith

/-- The statement the NAME "sandbagging" promises: both endpoints fixed, horizon at least 2,
no hhelp: the total is unbounded (get worse in the middle, then recover). -/
theorem sandbagging_fixed_endpoints (ℓinit ℓfinal : ℕ → ℝ) (n : ℕ) (hn : 2 ≤ n) (B : ℝ) :
    ∃ ℓ : ℕ → ℕ → ℝ, (∀ i, ℓ 0 i = ℓinit i) ∧ (∀ i, ℓ n i = ℓfinal i) ∧
      B < totalProgress (addCode (fun _ => 0) ℓ) n := by
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 2 := ⟨n - 2, by omega⟩
  set S : ℝ := ∑ t ∈ range (m + 1), ℓfinal (t + 1) with hS
  set d : ℝ := ℓinit 0 - ℓfinal 0 with hd
  set K : ℝ := |B| + |S| + |d| + 1 with hK
  let ℓw : ℕ → ℕ → ℝ := fun s i => if s = 0 then ℓinit i else if s = m + 2 then ℓfinal i else K
  have hw0 : ∀ i, ℓw 0 i = ℓinit i := fun i => by simp [ℓw]
  have hwn : ∀ i, ℓw (m + 2) i = ℓfinal i := fun i => by simp [ℓw]
  have hwmid : ∀ t, t < m + 1 → ℓw (t + 1) (t + 1) = K := by
    intro t ht
    have h1 : t ≠ m + 1 := by omega
    simp [ℓw, h1]
  refine ⟨ℓw, hw0, hwn, ?_⟩
  rw [totalProgress_addCode']
  have e : ∑ t ∈ range (m + 2), (ℓw t t - ℓw (m + 2) t) = ((m + 1 : ℕ) : ℝ) * K - S + d := by
    rw [sum_range_succ']
    have hsum : ∑ t ∈ range (m + 1), (ℓw (t + 1) (t + 1) - ℓw (m + 2) (t + 1))
        = ∑ t ∈ range (m + 1), (K - ℓfinal (t + 1)) :=
      sum_congr rfl fun t ht => by rw [hwmid t (mem_range.mp ht), hwn]
    rw [hsum, sum_sub_distrib, sum_const, card_range, nsmul_eq_mul, ← hS, hw0, hwn]
  rw [e]
  have hm1 : (1 : ℝ) ≤ ((m + 1 : ℕ) : ℝ) := by exact_mod_cast Nat.succ_le_succ (Nat.zero_le m)
  have hK0 : 0 ≤ K := by positivity
  have h1 : K ≤ ((m + 1 : ℕ) : ℝ) * K := by nlinarith
  have h2 : -|S| ≤ -S := neg_le_neg (le_abs_self S)
  have h3 : B ≤ |B| := le_abs_self B
  have h4 : -|d| ≤ d := neg_abs_le d
  have hz : ((0 : ℝ) - 0) = 0 := sub_self 0
  rw [hz, add_zero]
  linarith

/-- Horizon 1 with fixed endpoints: nothing to choose, the total is determined. -/
theorem horizon_one_total_determined (ℓ : ℕ → ℕ → ℝ) :
    totalProgress (addCode (fun _ => 0) ℓ) 1 = ℓ 0 0 - ℓ 1 0 := by
  rw [totalProgress_addCode']; simp

/-! ### S6. The general statement of which `procrastination` is one instance -/

section Compare
variable {R : Type*} [AddCommGroup R]

/-- Any two learners agreeing on the empty-history code length and on the final code length
differ in lifetime reward by exactly the difference of their ONLINE (prequential) coding costs.
`procrastination_gap` is the case `D = lazySchedule C n`.  This is instrument_00 applied twice. -/
theorem compare_schedules (C D : ℕ → ℕ → R) (n : ℕ) (h0 : D 0 0 = C 0 0) (hn : D n n = C n n) :
    ∑ t ∈ range n, (D t (t + 1) - D (t + 1) (t + 1))
        - ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      = ∑ t ∈ range n, ((D t (t + 1) - D t t) - (C t (t + 1) - C t t)) := by
  rw [progress_eq_prequential_sub_hindsight D n, progress_eq_prequential_sub_hindsight C n,
    h0, hn]
  have e := Finset.sum_sub_distrib (s := range n) (f := fun t => D t (t + 1) - D t t)
    (g := fun t => C t (t + 1) - C t t)
  simp only at e
  rw [e]
  abel

end Compare

section CompareOrder
variable {R : Type*} [AddCommGroup R] [PartialOrder R] [IsOrderedAddMonoid R]

/-- **Whoever predicts worse online earns more**, for ANY comparison learner `D` (not only the
lazy one).  `procrastination` is `D = lazySchedule C n`. -/
theorem worse_online_earns_more (C D : ℕ → ℕ → R) (n : ℕ) (h0 : D 0 0 = C 0 0)
    (hn : D n n = C n n)
    (hworse : ∀ t, t < n → C t (t + 1) - C t t ≤ D t (t + 1) - D t t) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      ≤ ∑ t ∈ range n, (D t (t + 1) - D (t + 1) (t + 1)) := by
  rw [← sub_nonneg, compare_schedules C D n h0 hn]
  exact sum_nonneg fun t ht => sub_nonneg.mpr (hworse t (mem_range.mp ht))

/-- Monotone in laziness: for a learner whose marginal costs are antitone in the compressor
index, EVERY delay `σ` (`σ t ≤ t`, `σ 0 = 0`, `σ n = n`) earns at least as much. -/
theorem every_delay_earns_more (C : ℕ → ℕ → R) (σ : ℕ → ℕ) (n : ℕ) (h0 : σ 0 = 0) (hn : σ n = n)
    (hσ : ∀ t, σ t ≤ t)
    (hanti : ∀ s s' t, s ≤ s' → C s' (t + 1) - C s' t ≤ C s (t + 1) - C s t) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      ≤ ∑ t ∈ range n, (C (σ t) (t + 1) - C (σ (t + 1)) (t + 1)) := by
  have h := worse_online_earns_more C (fun s t => C (σ s) t) n (by simp [h0]) (by simp [hn])
    (fun t _ => hanti (σ t) t t (hσ t))
  exact h

end CompareOrder

/-- The prober's `procrastination` recovered from `worse_online_earns_more` (so it is an instance,
not the general fact). -/
example {R : Type*} [AddCommGroup R] [PartialOrder R] [IsOrderedAddMonoid R]
    (C : ℕ → ℕ → R) (n : ℕ)
    (hhelp : ∀ t, t < n → C t (t + 1) - C t t ≤ C 0 (t + 1) - C 0 t) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      ≤ ∑ t ∈ range n, (lazySchedule C n t (t + 1) - lazySchedule C n (t + 1) (t + 1)) := by
  refine worse_online_earns_more C (lazySchedule C n) n ?_ ?_ ?_
  · rcases Nat.eq_zero_or_pos n with hn | hn
    · subst hn; simp [lazySchedule]
    · simp [lazySchedule, hn]
  · simp [lazySchedule]
  · intro t ht
    simpa [lazySchedule, ht] using hhelp t ht

end SchmidhuberScope.C04.Skeptic

#print axioms SchmidhuberScope.C04.Skeptic.law_blind_to_cross_term
#print axioms SchmidhuberScope.C04.Skeptic.procrastination_iff
#print axioms SchmidhuberScope.C04.Skeptic.procrastination_strict_iff
#print axioms SchmidhuberScope.C04.Skeptic.hhelp_not_necessary
#print axioms SchmidhuberScope.C04.Skeptic.procrastination_strict_hyps_satisfiable
#print axioms SchmidhuberScope.C04.Skeptic.constant_predictor_earns_zero
#print axioms SchmidhuberScope.C04.Skeptic.constant_code_earns_zero
#print axioms SchmidhuberScope.C04.Skeptic.hhelp_bounds_reward_fixed_init
#print axioms SchmidhuberScope.C04.Skeptic.sandbagging_with_hhelp_false_for_fixed_init
#print axioms SchmidhuberScope.C04.Skeptic.sandbagging_fixed_endpoints
#print axioms SchmidhuberScope.C04.Skeptic.horizon_one_total_determined
#print axioms SchmidhuberScope.C04.Skeptic.compare_schedules
#print axioms SchmidhuberScope.C04.Skeptic.worse_online_earns_more
#print axioms SchmidhuberScope.C04.Skeptic.every_delay_earns_more
