/-
Scoping file (designer, lens algorithmic_core, 2026-10-04). NOT part of the build.

Paper S2 principle 3 ("the number of saved bits"), S3.5 ("In both cases the data is boring as it
does not allow for further compression progress"), S2.1 ("a better explanation of the past can
only help to better predict the future").

Contents
  A. bit units on top of the in-tree index-valued K: `bitLen`, `Klen`, `CanSimulateBits`
  B. abstract accounting: raw-fallback bound, conservation law, procrastination theorem
  C. two-part learners over in-tree interpreters: the curiosity budget is the compressibility n - K
  D. counting: incompressible histories exist at every length; curiosity-rich histories are rare
-/
import PhysProof.Foundations.Probability.MartinLofRandomness
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Nat.Log
import Mathlib.Tactic

set_option autoImplicit false

namespace SchmidhuberScope.AlgoCore

open PhysProof Finset

/-! ## A. Bit units -/

/-- Length of the `p`-th binary string in length-lexicographic order (`0 ↦ ""`, `1 ↦ "0"`,
`2 ↦ "1"`, `3 ↦ "00"`, ...).  Converts the in-tree program INDEX into a program LENGTH. -/
def bitLen (p : ℕ) : ℕ := Nat.log 2 (p + 1)

theorem bitLen_mono : Monotone bitLen := fun _ _ h => Nat.log_mono_right (by omega)

theorem bitLen_succ_le (p : ℕ) : bitLen (p + 1) ≤ bitLen p + 1 := by
  unfold bitLen
  calc Nat.log 2 (p + 1 + 1) ≤ Nat.log 2 ((p + 1) * 2) := Nat.log_mono_right (by omega)
    _ = Nat.log 2 (p + 1) + 1 := Nat.log_mul_base (by omega) (by omega)

theorem bitLen_add_le (p c : ℕ) : bitLen (p + c) ≤ bitLen p + c := by
  induction c with
  | zero => simp
  | succ c ih =>
    calc bitLen (p + (c + 1)) = bitLen (p + c + 1) := by rw [Nat.add_assoc]
      _ ≤ bitLen (p + c) + 1 := bitLen_succ_le _
      _ ≤ bitLen p + c + 1 := by omega

theorem lt_two_pow_of_bitLen_lt {p k : ℕ} (h : bitLen p < k) : p + 1 < 2 ^ k :=
  Nat.lt_pow_of_log_lt (by omega) h

/-- Kolmogorov complexity in BITS: the length of the shortest program. -/
noncomputable def Klen (U : UniversalInterpreter) (x : List UInt8) : ℕ :=
  bitLen (kolmogorovComplexity U x)

/-- "U runs V's decoder at a cost of at most `k` extra BITS of program". -/
def CanSimulateBits (U V : UniversalInterpreter) (k : ℕ) : Prop :=
  ∀ (p : ℕ) (x : List UInt8), V.eval p = some x → ∃ q, U.eval q = some x ∧ bitLen q ≤ bitLen p + k

/-- The in-tree additive-index simulation implies the bit-level one with the same constant. -/
theorem CanSimulate.toBits {U V : UniversalInterpreter} {k : ℕ} (h : CanSimulate U V k) :
    CanSimulateBits U V k := by
  intro p x hp
  obtain ⟨q, hq, hle⟩ := h p x hp
  exact ⟨q, hq, (bitLen_mono hle).trans (bitLen_add_le p k)⟩

theorem K_le_of_eval (U : UniversalInterpreter) (p : ℕ) (x : List UInt8)
    (h : U.eval p = some x) : kolmogorovComplexity U x ≤ p := by
  unfold kolmogorovComplexity
  have hex : ∃ q, U.eval q = some x := ⟨p, h⟩
  rw [dif_pos hex]
  exact Nat.find_le h

theorem K_spec (U : UniversalInterpreter) (x : List UInt8) (h : ∃ p, U.eval p = some x) :
    U.eval (kolmogorovComplexity U x) = some x := by
  unfold kolmogorovComplexity
  rw [dif_pos h]
  exact Nat.find_spec h

/-- **A compressor's code upper-bounds K, in bits.** -/
theorem Klen_le_of_canSimulateBits {U V : UniversalInterpreter} {k : ℕ}
    (hsim : CanSimulateBits U V k) (x : List UInt8) (hV : ∃ p, V.eval p = some x) :
    Klen U x ≤ Klen V x + k := by
  obtain ⟨q, hq, hle⟩ := hsim _ x (K_spec V x hV)
  exact (bitLen_mono (K_le_of_eval U q x hq)).trans hle

/-! ## B. Abstract accounting.  `C s t` = code length of the length-`t` history under the
compressor held at step `s`. -/

/-- (established inline, repeated here over ℤ) cumulative progress = prequential - hindsight. -/
theorem progress_eq_prequential_sub_hindsight (C : ℕ → ℕ → ℤ) (n : ℕ) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      = ∑ t ∈ range n, (C t (t + 1) - C t t) + C 0 0 - C n n := by
  induction n with
  | zero => simp
  | succ n ih => rw [sum_range_succ, sum_range_succ, ih]; ring

/-- If every compressor can at worst store one more raw bit at a cost of one more bit,
the cumulative progress over `n` steps is at most `n + C 0 0 - C n n`. -/
theorem progress_le_of_rawFallback (C : ℕ → ℕ → ℤ) (n : ℕ)
    (hraw : ∀ t, t < n → C t (t + 1) ≤ C t t + 1) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1)) ≤ n + C 0 0 - C n n := by
  rw [progress_eq_prequential_sub_hindsight]
  have h : ∑ t ∈ range n, (C t (t + 1) - C t t) ≤ ∑ _t ∈ range n, (1 : ℤ) :=
    sum_le_sum (fun t ht => by have := hraw t (mem_range.mp ht); omega)
  simp only [sum_const, card_range, nsmul_eq_mul, mul_one] at h
  omega

/-- **Conservation law.**  Hindsight gain of the final compressor over the initial one on the
whole history = curiosity reward actually paid + online coding cost already saved.
Every bit the learner saves while predicting is a bit of reward it does not collect. -/
theorem reward_add_onlineSaving_eq_hindsightGain (C : ℕ → ℕ → ℤ) (n : ℕ) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      + ∑ t ∈ range n, ((C 0 (t + 1) - C 0 t) - (C t (t + 1) - C t t))
      = C 0 n - C n n := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [sum_range_succ, sum_range_succ]
    omega

/-- The schedule that holds the initial compressor until the last step, then jumps. -/
def lazySchedule (C : ℕ → ℕ → ℤ) (n : ℕ) : ℕ → ℕ → ℤ :=
  fun s t => if s < n then C 0 t else C n t

theorem lazySchedule_total (C : ℕ → ℕ → ℤ) (n : ℕ) :
    ∑ t ∈ range n, (lazySchedule C n t (t + 1) - lazySchedule C n (t + 1) (t + 1))
      = C 0 n - C n n := by
  have h := reward_add_onlineSaving_eq_hindsightGain (lazySchedule C n) n
  have h0 : ∀ t, lazySchedule C n 0 t = if 0 < n then C 0 t else C n t := fun t => rfl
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

/-- **Procrastination theorem.**  If learning never hurts online prediction (each intermediate
compressor codes the next observation at most as expensively as the initial compressor would),
then the learner that defers ALL learning to the last step collects at least as much cumulative
curiosity reward as the learner that learns as it goes. -/
theorem procrastination (C : ℕ → ℕ → ℤ) (n : ℕ)
    (hhelp : ∀ t, t < n → C t (t + 1) - C t t ≤ C 0 (t + 1) - C 0 t) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      ≤ ∑ t ∈ range n, (lazySchedule C n t (t + 1) - lazySchedule C n (t + 1) (t + 1)) := by
  rw [lazySchedule_total]
  have h := reward_add_onlineSaving_eq_hindsightGain C n
  have hnn : 0 ≤ ∑ t ∈ range n, ((C 0 (t + 1) - C 0 t) - (C t (t + 1) - C t t)) :=
    sum_nonneg (fun t ht => by have := hhelp t (mem_range.mp ht); omega)
  omega

/-- ... and strictly more as soon as learning helped prediction at even one step. -/
theorem procrastination_strict (C : ℕ → ℕ → ℤ) (n : ℕ)
    (hhelp : ∀ t, t < n → C t (t + 1) - C t t ≤ C 0 (t + 1) - C 0 t)
    (t₀ : ℕ) (ht₀ : t₀ < n) (hstrict : C t₀ (t₀ + 1) - C t₀ t₀ < C 0 (t₀ + 1) - C 0 t₀) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      < ∑ t ∈ range n, (lazySchedule C n t (t + 1) - lazySchedule C n (t + 1) (t + 1)) := by
  rw [lazySchedule_total]
  have h := reward_add_onlineSaving_eq_hindsightGain C n
  have hpos : 0 < ∑ t ∈ range n, ((C 0 (t + 1) - C 0 t) - (C t (t + 1) - C t t)) :=
    sum_pos' (fun t ht => by have := hhelp t (mem_range.mp ht); omega)
      ⟨t₀, mem_range.mpr ht₀, by omega⟩
  omega

/-- Counter-model: DISCOUNTING reverses the procrastination theorem.  History of two raw bits;
the eager learner knows everything after step 1; discount 1/4. -/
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

/-! ## C. Two-part learners over in-tree interpreters -/

/-- The length-`t` history of the observation stream `x`, as in-tree K input. -/
def hist (x : InfSequence) (t : ℕ) : List UInt8 := encodeBoolListAsBytes (seqPrefix x t)

/-- A learner: the decoder held at step `s`, and the number of bits charged for it. -/
structure TwoPartLearner where
  V : ℕ → UniversalInterpreter
  m : ℕ → ℕ

/-- Two-part code length of the length-`t` history under the compressor of step `s`. -/
noncomputable def TwoPartLearner.codeLen (L : TwoPartLearner) (x : InfSequence) (s t : ℕ) : ℤ :=
  (L.m s : ℤ) + (Klen (L.V s) (hist x t) : ℤ)

/-- Schmidhuber's intrinsic reward at step `t + 1` (long version eq. (5), `f(a,b) = a - b`). -/
noncomputable def TwoPartLearner.reward (L : TwoPartLearner) (x : InfSequence) (t : ℕ) : ℤ :=
  L.codeLen x t (t + 1) - L.codeLen x (t + 1) (t + 1)

/-- Admissibility relative to a reference machine `U` and a constant `c`. -/
structure TwoPartLearner.Admissible (L : TwoPartLearner) (U : UniversalInterpreter) (c : ℕ)
    (x : InfSequence) : Prop where
  /-- every compressor is lossless on the histories it is asked to code -/
  lossless : ∀ s t, s ≤ t → ∃ p, (L.V s).eval p = some (hist x t)
  /-- raw fallback: one more observed bit costs at most one more bit -/
  rawFallback : ∀ s t, s ≤ t → Klen (L.V s) (hist x (t + 1)) ≤ Klen (L.V s) (hist x t) + 1
  /-- the model cost is honest: `U` runs decoder `s` given `m s + c` extra bits -/
  modelCharged : ∀ s, CanSimulateBits U (L.V s) (L.m s + c)

/-- **The curiosity budget of a history is its compressibility.**  For every admissible two-part
learner, cumulative compression progress over `n` steps is at most `n - K(x₁..xₙ)` plus the
initial code length plus the simulation constant. -/
theorem cumulative_progress_le_compressibility (L : TwoPartLearner) (U : UniversalInterpreter)
    (c : ℕ) (x : InfSequence) (hL : L.Admissible U c x) (n : ℕ) :
    ∑ t ∈ range n, L.reward x t
      ≤ (n : ℤ) - (Klen U (hist x n) : ℤ) + L.codeLen x 0 0 + c := by
  have h1 : ∑ t ∈ range n, (L.codeLen x t (t + 1) - L.codeLen x (t + 1) (t + 1))
      ≤ n + L.codeLen x 0 0 - L.codeLen x n n :=
    progress_le_of_rawFallback (fun s t => L.codeLen x s t) n
      (fun t _ => by
        have := hL.rawFallback t t le_rfl
        simp only [TwoPartLearner.codeLen]; omega)
  have h2 : (Klen U (hist x n) : ℤ) ≤ L.codeLen x n n + c := by
    have := Klen_le_of_canSimulateBits (hL.modelCharged n) (hist x n) (hL.lossless n n le_rfl)
    simp only [TwoPartLearner.codeLen]; omega
  simp only [TwoPartLearner.reward]
  omega

/-- **White noise is boring, quantitatively.**  On a history whose prefix is incompressible up to
`d` bits, no admissible learner collects more than `d + c` bits beyond its initial code length. -/
theorem noise_progress_bounded (L : TwoPartLearner) (U : UniversalInterpreter)
    (c : ℕ) (x : InfSequence) (hL : L.Admissible U c x) (n d : ℕ)
    (hinc : n ≤ Klen U (hist x n) + d) :
    ∑ t ∈ range n, L.reward x t ≤ L.codeLen x 0 0 + c + d := by
  have := cumulative_progress_le_compressibility L U c x hL n
  omega

/-! ## D. Counting -/

theorem ncard_bool_lists_length (n : ℕ) : 2 ^ n ≤ { w : List Bool | w.length = n }.ncard := by
  have hinj : Function.Injective (fun f : Fin n → Bool => List.ofFn f) := List.ofFn_injective
  have hsub : Set.range (fun f : Fin n → Bool => List.ofFn f) ⊆ { w : List Bool | w.length = n } := by
    rintro w ⟨f, rfl⟩
    simp
  have hcard : (Set.range (fun f : Fin n → Bool => List.ofFn f)).ncard = 2 ^ n := by
    rw [← Set.image_univ, Set.ncard_image_of_injective _ hinj, Set.ncard_univ,
      Nat.card_eq_fintype_card]
    simp
  rw [← hcard]
  exact Set.ncard_le_ncard hsub (bool_lists_length_finite n)

/-- Few histories are compressible by more than `d` bits (bit-unit form of the in-tree lemma). -/
theorem ncard_compressible_le (U : UniversalInterpreter) (hU : U.IsUniversal) (n d : ℕ) :
    { w : List Bool | w.length = n ∧ Klen U (encodeBoolListAsBytes w) + d < n }.ncard
      ≤ 2 ^ (n - d) := by
  refine le_trans (Set.ncard_le_ncard (t := { w : List Bool | w.length = n ∧ K_bits U w < 2 ^ (n - d) })
    ?_ ((bool_lists_length_finite n).subset (fun w hw => hw.1))) ?_
  · rintro w ⟨hlen, hk⟩
    refine ⟨hlen, ?_⟩
    have : bitLen (K_bits U w) < n - d := by
      show Klen U (encodeBoolListAsBytes w) < n - d
      omega
    have := lt_two_pow_of_bitLen_lt this
    omega
  · exact compressible_at_length_bounded U hU n (2 ^ (n - d))

/-- **An incompressible history exists at every length** (for a universal reference machine). -/
theorem exists_incompressible (U : UniversalInterpreter) (hU : U.IsUniversal) (n : ℕ) :
    ∃ w : List Bool, w.length = n ∧ n ≤ Klen U (encodeBoolListAsBytes w) := by
  by_contra hcon
  push Not at hcon
  have hsub : { w : List Bool | w.length = n } ⊆
      { w : List Bool | w.length = n ∧ K_bits U w < 2 ^ n - 1 } := by
    intro w hw
    refine ⟨hw, ?_⟩
    have h1 : bitLen (K_bits U w) < n := hcon w hw
    have := lt_two_pow_of_bitLen_lt h1
    omega
  have h1 := Set.ncard_le_ncard hsub
    ((bool_lists_length_finite n).subset (fun w hw => hw.1))
  have h2 := compressible_at_length_bounded U hU n (2 ^ n - 1)
  have h3 := ncard_bool_lists_length n
  have h4 : 0 < 2 ^ n := Nat.pos_of_ne_zero (by positivity)
  omega

end SchmidhuberScope.AlgoCore

#print axioms SchmidhuberScope.AlgoCore.Klen_le_of_canSimulateBits
#print axioms SchmidhuberScope.AlgoCore.reward_add_onlineSaving_eq_hindsightGain
#print axioms SchmidhuberScope.AlgoCore.procrastination
#print axioms SchmidhuberScope.AlgoCore.procrastination_strict
#print axioms SchmidhuberScope.AlgoCore.discount_reverses_procrastination
#print axioms SchmidhuberScope.AlgoCore.cumulative_progress_le_compressibility
#print axioms SchmidhuberScope.AlgoCore.noise_progress_bounded
#print axioms SchmidhuberScope.AlgoCore.ncard_compressible_le
#print axioms SchmidhuberScope.AlgoCore.exists_incompressible
