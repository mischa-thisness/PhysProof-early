/-
Scoping file (PROBER, candidate c02, 2026-10-04). NOT part of the build.

Candidate c02: curiosity_budget_eq_compressibility (budget family).
Paper S2 principle 3 ("the number of saved bits"), S3.5 ("In both cases the data is boring as it
does not allow for further compression progress").

Provenance: parts A-M are taken from merged_03_noise_horizon_nonvacuity.lean (designer probes
03/04/07 + merger part M), with these PROBER changes:
  * dropped: the superseded `Admissible` structure and the three theorems over it; the
    procrastination / conservation / discount block (not part of c02)
  * `memorizerTwoPart_admissible` restated in horizon-n form (`memorizerTwoPart_meetsHyps`)
  * `seqPrefix_extendWithFalse` replaced by in-tree `extendWithFalse` / `seqPrefix_extendWithFalse`
    (MartinLofRandomness.lean:504, :508)
  * part P (new): three mutants at an ARBITRARY reference machine, incl. a THIRD load-bearing
    hypothesis (losslessness) the candidate text does not name; degenerate-model controls.
-/
import PhysProof.Foundations.Probability.MartinLofRandomness
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Nat.Log
import Mathlib.Tactic

set_option autoImplicit false

namespace SchmidhuberScope.C02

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


/-! ## E. Raw storage and memorizing decoders -/

/-- The `p`-th binary string in length-lexicographic order. -/
def natToBits : ℕ → List Bool
  | 0 => []
  | n + 1 => natToBits (n / 2) ++ [decide (n % 2 = 1)]
decreasing_by omega

/-- Inverse of `natToBits`. -/
def bitsToNat (w : List Bool) : ℕ := w.foldl (fun acc b => 2 * acc + 1 + b.toNat) 0

theorem bitsToNat_append_singleton (w : List Bool) (b : Bool) :
    bitsToNat (w ++ [b]) = 2 * bitsToNat w + 1 + b.toNat := by
  simp [bitsToNat, List.foldl_append]

theorem natToBits_bitsToNat (w : List Bool) : natToBits (bitsToNat w) = w := by
  induction w using List.reverseRecOn with
  | nil => simp [bitsToNat, natToBits]
  | append_singleton w b ih =>
    rw [bitsToNat_append_singleton]
    have hre : 2 * bitsToNat w + 1 + b.toNat = (2 * bitsToNat w + b.toNat) + 1 := by omega
    rw [hre, natToBits]
    have hb : b.toNat ≤ 1 := Bool.toNat_le b
    have h1 : (2 * bitsToNat w + b.toNat) / 2 = bitsToNat w := by omega
    have h2 : decide ((2 * bitsToNat w + b.toNat) % 2 = 1) = b := by
      cases b <;> simp [Nat.add_mod]
    rw [h1, ih, h2]

theorem bitsToNat_natToBits (p : ℕ) : bitsToNat (natToBits p) = p := by
  induction p using Nat.strong_induction_on with
  | _ p ih =>
    cases p with
    | zero => simp [natToBits, bitsToNat]
    | succ n =>
      rw [natToBits, bitsToNat_append_singleton, ih (n / 2) (by omega)]
      rcases Nat.mod_two_eq_zero_or_one n with h | h <;> simp [h] <;> omega

theorem natToBits_length (p : ℕ) : (natToBits p).length = bitLen p := by
  induction p using Nat.strong_induction_on with
  | _ p ih =>
    cases p with
    | zero => simp [natToBits, bitLen]
    | succ n =>
      rw [natToBits, List.length_append, ih (n / 2) (by omega)]
      unfold bitLen
      rw [Nat.log_of_one_lt_of_le (b := 2) (n := n + 1 + 1) (by omega) (by omega)]
      have : (n + 1 + 1) / 2 = n / 2 + 1 := by omega
      simp [this]

theorem bitLen_bitsToNat (w : List Bool) : bitLen (bitsToNat w) = w.length := by
  rw [← natToBits_length, natToBits_bitsToNat]

/-- The decoder that already contains `w₀` and reads the rest raw. -/
def prefixInterp (w₀ : List Bool) : UniversalInterpreter where
  eval := fun p => some (encodeBoolListAsBytes (w₀ ++ natToBits p))

theorem K_prefixInterp (w₀ v : List Bool) :
    kolmogorovComplexity (prefixInterp w₀) (encodeBoolListAsBytes (w₀ ++ v)) = bitsToNat v := by
  have hev : (prefixInterp w₀).eval (bitsToNat v) = some (encodeBoolListAsBytes (w₀ ++ v)) := by
    simp [prefixInterp, natToBits_bitsToNat]
  apply le_antisymm (K_le_of_eval _ _ _ hev)
  have hspec := K_spec (prefixInterp w₀) _ ⟨_, hev⟩
  have h' : encodeBoolListAsBytes (w₀ ++ natToBits (kolmogorovComplexity (prefixInterp w₀)
      (encodeBoolListAsBytes (w₀ ++ v)))) = encodeBoolListAsBytes (w₀ ++ v) := Option.some.inj hspec
  have hK := congrArg bitsToNat (List.append_cancel_left (encodeBoolListAsBytes_injective h'))
  rw [bitsToNat_natToBits] at hK
  exact le_of_eq hK.symm

theorem Klen_prefixInterp (w₀ v : List Bool) :
    Klen (prefixInterp w₀) (encodeBoolListAsBytes (w₀ ++ v)) = v.length := by
  unfold Klen
  rw [K_prefixInterp, bitLen_bitsToNat]

/-- Raw storage: the decoder that knows nothing. -/
def rawInterp : UniversalInterpreter := prefixInterp []

theorem Klen_rawInterp (w : List Bool) : Klen rawInterp (encodeBoolListAsBytes w) = w.length := by
  have := Klen_prefixInterp [] w
  simpa [rawInterp] using this

theorem seqPrefix_add (x : InfSequence) (s k : ℕ) :
    seqPrefix x (s + k) = seqPrefix x s ++ (List.range k).map (fun i => x (s + i)) := by
  simp [seqPrefix, List.range_add, List.map_append, List.map_map, Function.comp_def]

/-- The memorizing decoder of step `s`: it contains the first `s` observations verbatim. -/
def memoInterp (x : InfSequence) (s : ℕ) : UniversalInterpreter := prefixInterp (seqPrefix x s)

theorem Klen_memoInterp (x : InfSequence) (s k : ℕ) :
    Klen (memoInterp x s) (hist x (s + k)) = k := by
  unfold hist memoInterp
  rw [seqPrefix_add, Klen_prefixInterp]
  simp

theorem Klen_rawInterp_hist (x : InfSequence) (t : ℕ) : Klen rawInterp (hist x t) = t := by
  unfold hist
  rw [Klen_rawInterp, seqPrefix_length]

/-! ## F. Model cost is load-bearing -/

/-- The memorizer scored WITHOUT charging the model (one-part code). -/
def memorizerOnePart (x : InfSequence) : TwoPartLearner := ⟨memoInterp x, fun _ => 0⟩

/-- The same memorizer, charged one bit per memorized bit (two-part code). -/
def memorizerTwoPart (x : InfSequence) : TwoPartLearner := ⟨memoInterp x, fun s => s⟩

/-- **Uncharged, the memorizer earns one bit of "compression progress" per step on EVERY
history, white noise included.** -/
theorem memorizerOnePart_reward (x : InfSequence) (t : ℕ) : (memorizerOnePart x).reward x t = 1 := by
  have h1 := Klen_memoInterp x t 1
  have h2 := Klen_memoInterp x (t + 1) 0
  simp only [Nat.add_zero] at h2
  simp [TwoPartLearner.reward, TwoPartLearner.codeLen, memorizerOnePart, h1, h2]

theorem memorizerOnePart_total (x : InfSequence) (n : ℕ) :
    ∑ t ∈ range n, (memorizerOnePart x).reward x t = n := by
  simp [memorizerOnePart_reward]

/-- **Charged, it earns nothing, on every history.** -/
theorem memorizerTwoPart_reward (x : InfSequence) (t : ℕ) : (memorizerTwoPart x).reward x t = 0 := by
  have h1 := Klen_memoInterp x t 1
  have h2 := Klen_memoInterp x (t + 1) 0
  simp only [Nat.add_zero] at h2
  simp [TwoPartLearner.reward, TwoPartLearner.codeLen, memorizerTwoPart, h1, h2]

theorem memorizerTwoPart_total (x : InfSequence) (n : ℕ) :
    ∑ t ∈ range n, (memorizerTwoPart x).reward x t = 0 := by
  simp [memorizerTwoPart_reward]

/-- Raw storage runs the memorizing decoder at a cost of exactly the memorized bits. -/
theorem rawInterp_simulates_memo (x : InfSequence) (s : ℕ) :
    CanSimulateBits rawInterp (memoInterp x s) s := by
  intro p y hp
  refine ⟨bitsToNat (seqPrefix x s ++ natToBits p), ?_, ?_⟩
  · simp only [memoInterp, prefixInterp, Option.some.injEq] at hp
    simp [rawInterp, prefixInterp, natToBits_bitsToNat, hp]
  · rw [bitLen_bitsToNat, List.length_append, seqPrefix_length, natToBits_length]
    omega

/-- The uncharged memorizer is NOT admissible: charging nothing for `s` memorized bits is not an
honest model cost once `s` exceeds the constant. -/
theorem memorizerOnePart_not_charged (x : InfSequence) (c s : ℕ) (hs : c < s) :
    ¬ CanSimulateBits rawInterp ((memorizerOnePart x).V s) ((memorizerOnePart x).m s + c) := by
  intro h
  obtain ⟨q, hq, hle⟩ := h 0 (encodeBoolListAsBytes (seqPrefix x s ++ natToBits 0)) rfl
  simp only [rawInterp, prefixInterp, Option.some.injEq, List.nil_append] at hq
  have hq' := encodeBoolListAsBytes_injective hq
  have hlen : bitLen q = s := by
    rw [← natToBits_length, hq']
    simp [natToBits, seqPrefix_length]
  have hz : bitLen 0 = 0 := by simp [bitLen]
  simp only [memorizerOnePart, hz, zero_add] at hle
  omega

/-! ## G. Tightness: the procrastinator attains the budget -/

/-- Sharper form of the budget theorem with the minimal hypotheses actually used. -/
theorem cumulative_progress_le_compressibility_of (L : TwoPartLearner) (U : UniversalInterpreter)
    (c : ℕ) (x : InfSequence) (n : ℕ)
    (hraw : ∀ t, t < n → Klen (L.V t) (hist x (t + 1)) ≤ Klen (L.V t) (hist x t) + 1)
    (hlossless : ∃ p, (L.V n).eval p = some (hist x n))
    (hcharged : CanSimulateBits U (L.V n) (L.m n + c)) :
    ∑ t ∈ range n, L.reward x t
      ≤ (n : ℤ) - (Klen U (hist x n) : ℤ) + L.codeLen x 0 0 + c := by
  have h1 : ∑ t ∈ range n, (L.codeLen x t (t + 1) - L.codeLen x (t + 1) (t + 1))
      ≤ n + L.codeLen x 0 0 - L.codeLen x n n :=
    progress_le_of_rawFallback (fun s t => L.codeLen x s t) n
      (fun t ht => by
        have := hraw t ht
        simp only [TwoPartLearner.codeLen]; omega)
  have h2 : (Klen U (hist x n) : ℤ) ≤ L.codeLen x n n + c := by
    have := Klen_le_of_canSimulateBits hcharged (hist x n) hlossless
    simp only [TwoPartLearner.codeLen]; omega
  simp only [TwoPartLearner.reward]
  omega

/-- Store raw until step `n`, then switch to the reference machine's own shortest code. -/
def procrastinator (U : UniversalInterpreter) (n : ℕ) : TwoPartLearner :=
  ⟨fun s => if s < n then rawInterp else U, fun _ => 0⟩

/-- **Tightness.**  The procrastinator's cumulative reward over `n ≥ 1` steps is EXACTLY
`n - K(x₁..xₙ)`: the budget bound holds with equality (its `codeLen 0 0` and constant are 0). -/
theorem procrastinator_total (U : UniversalInterpreter) (x : InfSequence) (n : ℕ) (hn : 0 < n) :
    ∑ t ∈ range n, (procrastinator U n).reward x t = (n : ℤ) - (Klen U (hist x n) : ℤ) := by
  have key : ∀ k, k ≤ n → ∑ t ∈ range k, (procrastinator U n).reward x t
      = if k < n then 0 else (n : ℤ) - (Klen U (hist x n) : ℤ) := by
    intro k
    induction k with
    | zero => intro _; simp [hn]
    | succ k ih =>
      intro hk
      rw [sum_range_succ, ih (by omega)]
      have hkn : k < n := by omega
      simp only [hkn, if_true, zero_add]
      by_cases hlast : k + 1 < n
      · simp [TwoPartLearner.reward, TwoPartLearner.codeLen, procrastinator, hkn, hlast]
      · have hkeq : k + 1 = n := by omega
        subst hkeq
        simp [TwoPartLearner.reward, TwoPartLearner.codeLen, procrastinator, Klen_rawInterp_hist]
  simpa using key n le_rfl

theorem procrastinator_hyps (U : UniversalInterpreter) (x : InfSequence) (n : ℕ)
    (hU : ∃ p, U.eval p = some (hist x n)) :
    (∀ t, t < n → Klen ((procrastinator U n).V t) (hist x (t + 1))
        ≤ Klen ((procrastinator U n).V t) (hist x t) + 1) ∧
    (∃ p, ((procrastinator U n).V n).eval p = some (hist x n)) ∧
    CanSimulateBits U ((procrastinator U n).V n) ((procrastinator U n).m n + 0) := by
  refine ⟨fun t ht => ?_, ?_, ?_⟩
  · simp [procrastinator, ht, Klen_rawInterp_hist]
  · simpa [procrastinator] using hU
  · intro p y hp
    exact ⟨p, by simpa [procrastinator] using hp, by simp⟩

/-- **The curiosity budget of a history is exactly its compressibility**: an upper bound for every
learner meeting the three hypotheses with `codeLen 0 0 = 0` and `c = 0`, attained by one of them. -/
theorem curiosity_budget_eq_compressibility (U : UniversalInterpreter) (x : InfSequence) (n : ℕ)
    (hn : 0 < n) (hU : ∃ p, U.eval p = some (hist x n)) :
    (∀ L : TwoPartLearner,
        (∀ t, t < n → Klen (L.V t) (hist x (t + 1)) ≤ Klen (L.V t) (hist x t) + 1) →
        (∃ p, (L.V n).eval p = some (hist x n)) →
        CanSimulateBits U (L.V n) (L.m n + 0) →
        L.codeLen x 0 0 = 0 →
        ∑ t ∈ range n, L.reward x t ≤ (n : ℤ) - (Klen U (hist x n) : ℤ)) ∧
    (∃ L : TwoPartLearner,
        (∀ t, t < n → Klen (L.V t) (hist x (t + 1)) ≤ Klen (L.V t) (hist x t) + 1) ∧
        (∃ p, (L.V n).eval p = some (hist x n)) ∧
        CanSimulateBits U (L.V n) (L.m n + 0) ∧
        L.codeLen x 0 0 = 0 ∧
        ∑ t ∈ range n, L.reward x t = (n : ℤ) - (Klen U (hist x n) : ℤ)) := by
  refine ⟨fun L h1 h2 h3 h4 => ?_, procrastinator U n, ?_⟩
  · have := cumulative_progress_le_compressibility_of L U 0 x n h1 h2 h3
    rw [h4] at this
    simpa using this
  · obtain ⟨h1, h2, h3⟩ := procrastinator_hyps U x n hU
    refine ⟨h1, h2, h3, ?_, procrastinator_total U x n hn⟩
    have := Klen_rawInterp_hist x 0
    simp [TwoPartLearner.codeLen, procrastinator, hn, this]

/-- **Mutant control, proved false.**  Dropping the model-charge hypothesis from the budget
theorem makes it false: the uncharged memorizer meets raw fallback and losslessness, yet beats
the bound relative to raw storage, for every constant `c` and every sequence. -/
theorem budget_fails_without_model_charge (x : InfSequence) (c : ℕ) :
    ∃ (L : TwoPartLearner) (n : ℕ),
      (∀ t, t < n → Klen (L.V t) (hist x (t + 1)) ≤ Klen (L.V t) (hist x t) + 1) ∧
      (∃ p, (L.V n).eval p = some (hist x n)) ∧
      ¬ (∑ t ∈ range n, L.reward x t
          ≤ (n : ℤ) - (Klen rawInterp (hist x n) : ℤ) + L.codeLen x 0 0 + c) := by
  refine ⟨memorizerOnePart x, c + 1, fun t _ => ?_, ?_, ?_⟩
  · have h1 := Klen_memoInterp x t 1
    have h2 := Klen_memoInterp x t 0
    simp only [Nat.add_zero] at h2
    simp [memorizerOnePart, h1, h2]
  · exact ⟨0, by simp [memorizerOnePart, memoInterp, prefixInterp, hist, natToBits]⟩
  · rw [memorizerOnePart_total, Klen_rawInterp_hist]
    have h0 := Klen_memoInterp x 0 0
    simp only [Nat.add_zero] at h0
    simp [TwoPartLearner.codeLen, memorizerOnePart, h0]

/-- **A dark room pays the procrastinator.**  If the reference machine codes the length-`n`
history in at most `k` bits, the learner that refuses to learn until the last step collects at
least `n - k` bits of curiosity reward from it. -/
theorem procrastinator_darkroom (U : UniversalInterpreter) (x : InfSequence) (n k : ℕ) (hn : 0 < n)
    (hk : Klen U (hist x n) ≤ k) :
    (n : ℤ) - k ≤ ∑ t ∈ range n, (procrastinator U n).reward x t := by
  rw [procrastinator_total U x n hn]
  omega

/-! ## G'. Second mutant: raw fallback is load-bearing ("confidently wrong, then corrected") -/

/-- The brittle memorizer of step `s`: it knows the first `s` observations, and any continuation
costs `j` wasted bits before the first useful one. -/
def brittleInterp (x : InfSequence) (s j : ℕ) : UniversalInterpreter where
  eval := fun p => some (encodeBoolListAsBytes (seqPrefix x s ++ (natToBits p).drop j))

theorem Klen_brittle_self (x : InfSequence) (s j : ℕ) :
    Klen (brittleInterp x s j) (hist x s) = 0 := by
  have hev : (brittleInterp x s j).eval 0 = some (hist x s) := by
    simp [brittleInterp, hist, natToBits]
  have h0 := Nat.le_zero.mp (K_le_of_eval _ _ _ hev)
  unfold Klen
  rw [h0]
  simp [bitLen]

theorem seqPrefix_succ (x : InfSequence) (s : ℕ) : seqPrefix x (s + 1) = seqPrefix x s ++ [x s] := by
  rw [seqPrefix_add]; simp

theorem Klen_brittle_next (x : InfSequence) (s j : ℕ) :
    Klen (brittleInterp x s j) (hist x (s + 1)) = j + 1 := by
  have hprod : ∃ p, (brittleInterp x s j).eval p = some (hist x (s + 1)) :=
    ⟨bitsToNat (List.replicate j false ++ [x s]), by
      simp [brittleInterp, hist, natToBits_bitsToNat, seqPrefix_succ]⟩
  have hspec := K_spec _ _ hprod
  unfold Klen
  generalize kolmogorovComplexity (brittleInterp x s j) (hist x (s + 1)) = K at hspec ⊢
  have h' : encodeBoolListAsBytes (seqPrefix x s ++ (natToBits K).drop j)
      = encodeBoolListAsBytes (seqPrefix x s ++ [x s]) := by
    have := Option.some.inj hspec
    rw [hist, seqPrefix_succ] at this
    exact this
  have hdrop := List.append_cancel_left (encodeBoolListAsBytes_injective h')
  have hlen := congrArg List.length hdrop
  rw [List.length_drop, natToBits_length] at hlen
  simp only [List.length_singleton] at hlen
  omega

/-- The brittle learner, charged honestly (one bit per memorized bit). -/
def brittleLearner (x : InfSequence) (j : ℕ) : TwoPartLearner :=
  ⟨fun s => brittleInterp x s j, fun s => s⟩

theorem brittleLearner_reward (x : InfSequence) (j t : ℕ) : (brittleLearner x j).reward x t = j := by
  simp [TwoPartLearner.reward, TwoPartLearner.codeLen, brittleLearner, Klen_brittle_next,
    Klen_brittle_self]

/-- Raw storage runs the brittle decoder at exactly the memorized bits: the model cost is honest. -/
theorem rawInterp_simulates_brittle (x : InfSequence) (s j : ℕ) :
    CanSimulateBits rawInterp (brittleInterp x s j) (s + 0) := by
  intro p y hp
  refine ⟨bitsToNat (seqPrefix x s ++ (natToBits p).drop j), ?_, ?_⟩
  · simp only [brittleInterp, Option.some.injEq] at hp
    simp [rawInterp, prefixInterp, natToBits_bitsToNat, hp]
  · rw [bitLen_bitsToNat, List.length_append, seqPrefix_length, List.length_drop, natToBits_length]
    omega

/-- **Second mutant control, proved false.**  Dropping RAW FALLBACK from the budget theorem makes
it false even for an honestly charged, lossless learner with empty initial code: the brittle
learner collects `n * j` bits on EVERY sequence (white noise included), while the bound relative
to raw storage is 0.  The reward pays for recovering from self-inflicted bad predictions. -/
theorem budget_fails_without_rawFallback (x : InfSequence) (j n : ℕ) :
    (∃ p, ((brittleLearner x j).V n).eval p = some (hist x n)) ∧
    CanSimulateBits rawInterp ((brittleLearner x j).V n) ((brittleLearner x j).m n + 0) ∧
    (brittleLearner x j).codeLen x 0 0 = 0 ∧
    ∑ t ∈ range n, (brittleLearner x j).reward x t = (n : ℤ) * j ∧
    (n : ℤ) - (Klen rawInterp (hist x n) : ℤ) = 0 := by
  refine ⟨⟨0, by simp [brittleLearner, brittleInterp, hist, natToBits]⟩,
    rawInterp_simulates_brittle x n j, ?_, ?_, ?_⟩
  · simp [TwoPartLearner.codeLen, brittleLearner, Klen_brittle_self]
  · simp [brittleLearner_reward]
  · simp [Klen_rawInterp_hist]

/-! ## L. Counting with the horizon-`n` hypotheses, and non-vacuity -/

/-- The horizon-`n` hypotheses of the budget theorem, bundled. -/
def MeetsBudgetHyps (L : TwoPartLearner) (U : UniversalInterpreter) (c : ℕ) (x : InfSequence)
    (n : ℕ) : Prop :=
  (∀ t, t < n → Klen (L.V t) (hist x (t + 1)) ≤ Klen (L.V t) (hist x t) + 1) ∧
  (∃ p, (L.V n).eval p = some (hist x n)) ∧
  CanSimulateBits U (L.V n) (L.m n + c) ∧
  L.codeLen x 0 0 = 0

/-- Histories of length `n` on which SOME learner meeting the hypotheses earns more than `d + c`. -/
def curiosityRich (U : UniversalInterpreter) (c n d : ℕ) : Set (List Bool) :=
  { w | w.length = n ∧ ∃ (L : TwoPartLearner) (x : InfSequence), seqPrefix x n = w ∧
      MeetsBudgetHyps L U c x n ∧ ((d : ℤ) + c < ∑ t ∈ range n, L.reward x t) }

/-- **Curiosity-rich histories are rare** (horizon-`n` form). -/
theorem ncard_curiosityRich_le (U : UniversalInterpreter) (hU : U.IsUniversal) (c n d : ℕ) :
    (curiosityRich U c n d).ncard ≤ 2 ^ (n - d) := by
  refine le_trans (Set.ncard_le_ncard ?_
    ((bool_lists_length_finite n).subset (fun w hw => hw.1))) (ncard_compressible_le U hU n d)
  rintro w ⟨hlen, L, x, hx, ⟨h1, h2, h3, h0⟩, hrich⟩
  refine ⟨hlen, ?_⟩
  have hb := cumulative_progress_le_compressibility_of L U c x n h1 h2 h3
  rw [h0] at hb
  have hh : hist x n = encodeBoolListAsBytes w := by rw [hist, hx]
  rw [hh] at hb
  omega

/-- The observer with one pet datum at program 0 (copied idea from probe 05). -/
def petInterp1 (U : UniversalInterpreter) (y : List UInt8) : UniversalInterpreter where
  eval := fun p => if p = 0 then some y else U.eval (p - 1)

theorem petInterp1_universal (U : UniversalInterpreter) (hU : U.IsUniversal) (y : List UInt8) :
    (petInterp1 U y).IsUniversal := by
  intro x
  obtain ⟨p, hp⟩ := hU x
  exact ⟨p + 1, by simp [petInterp1, hp]⟩

theorem exists_universal : ∃ U : UniversalInterpreter, U.IsUniversal := by
  haveI : Countable UInt8 := Function.Injective.countable (f := UInt8.toNat)
    (fun a b h => UInt8.toNat_inj.mp h)
  obtain ⟨f, hf⟩ := exists_surjective_nat (List UInt8)
  exact ⟨⟨fun p => some (f p)⟩, fun x => by obtain ⟨p, hp⟩ := hf x; exact ⟨p, by simp [hp]⟩⟩

theorem procrastinator_codeLen_zero (U : UniversalInterpreter) (x : InfSequence) (n : ℕ)
    (hn : 0 < n) : (procrastinator U n).codeLen x 0 0 = 0 := by
  have := Klen_rawInterp_hist x 0
  simp [TwoPartLearner.codeLen, procrastinator, hn, this]

/-- **Non-vacuity.**  Every history of length `n ≥ 1` is curiosity-rich (at every level `d < n`,
constant 0) relative to SOME universal reference machine: the one that has it as a pet.  So the
counting theorem is not counting an empty set, and which histories are rich is machine-relative. -/
theorem curiosityRich_nonempty (n d : ℕ) (hd : d < n) (w₀ : List Bool) (hw : w₀.length = n) :
    ∃ U : UniversalInterpreter, U.IsUniversal ∧ w₀ ∈ curiosityRich U 0 n d := by
  obtain ⟨U₀, hU₀⟩ := exists_universal
  refine ⟨petInterp1 U₀ (encodeBoolListAsBytes w₀), petInterp1_universal U₀ hU₀ _, hw, ?_⟩
  set U := petInterp1 U₀ (encodeBoolListAsBytes w₀) with hUdef
  have hn : 0 < n := by omega
  have hx : seqPrefix (extendWithFalse w₀) n = w₀ := by rw [← hw]; exact seqPrefix_extendWithFalse w₀
  have hh : hist (extendWithFalse w₀) n = encodeBoolListAsBytes w₀ := by rw [hist, hx]
  have hK : Klen U (hist (extendWithFalse w₀) n) = 0 := by
    have hev : U.eval 0 = some (hist (extendWithFalse w₀) n) := by
      rw [hh]; simp [hUdef, petInterp1]
    have h0 := Nat.le_zero.mp (K_le_of_eval _ _ _ hev)
    unfold Klen; rw [h0]; simp [bitLen]
  have hprodU : ∃ p, U.eval p = some (hist (extendWithFalse w₀) n) :=
    petInterp1_universal U₀ hU₀ _ _
  obtain ⟨h1, h2, h3⟩ := procrastinator_hyps U (extendWithFalse w₀) n hprodU
  refine ⟨procrastinator U n, extendWithFalse w₀, hx, ⟨h1, h2, h3, ?_⟩, ?_⟩
  · exact procrastinator_codeLen_zero U _ n hn
  · rw [procrastinator_total U _ n hn, hK]
    push_cast
    omega

/-! ## M. (MERGER, 2026-10-04) horizon-`n` form of the noise bound and its non-vacuity at a
UNIVERSAL reference machine.  Everything above this line is design_algorithmic_core_07 verbatim. -/

/-- Horizon-`n` form of `noise_progress_bounded` (the compiled designer form is over the full
`Admissible` structure, which has no witness at a universal `U`). -/
theorem noise_progress_bounded_of (L : TwoPartLearner) (U : UniversalInterpreter) (c : ℕ)
    (x : InfSequence) (n d : ℕ)
    (hraw : ∀ t, t < n → Klen (L.V t) (hist x (t + 1)) ≤ Klen (L.V t) (hist x t) + 1)
    (hlossless : ∃ p, (L.V n).eval p = some (hist x n))
    (hcharged : CanSimulateBits U (L.V n) (L.m n + c))
    (hinc : n ≤ Klen U (hist x n) + d) :
    ∑ t ∈ range n, L.reward x t ≤ L.codeLen x 0 0 + c + d := by
  have h := cumulative_progress_le_compressibility_of L U c x n hraw hlossless hcharged
  have h2 : (n : ℤ) ≤ (Klen U (hist x n) : ℤ) + d := by exact_mod_cast hinc
  omega

/-- Non-vacuity: for EVERY universal reference machine and every length `n ≥ 1` there is a history
and a learner meeting all hypotheses of the noise bound with `c = d = 0`; its total is `≤ 0`. -/
theorem noise_bound_nonvacuous (U : UniversalInterpreter) (hU : U.IsUniversal) (n : ℕ)
    (hn : 0 < n) :
    ∃ (x : InfSequence) (L : TwoPartLearner),
      (∀ t, t < n → Klen (L.V t) (hist x (t + 1)) ≤ Klen (L.V t) (hist x t) + 1) ∧
      (∃ p, (L.V n).eval p = some (hist x n)) ∧
      CanSimulateBits U (L.V n) (L.m n + 0) ∧
      n ≤ Klen U (hist x n) + 0 ∧
      L.codeLen x 0 0 = 0 ∧
      ∑ t ∈ range n, L.reward x t ≤ 0 := by
  obtain ⟨w, hwlen, hwK⟩ := exists_incompressible U hU n
  have hx : seqPrefix (extendWithFalse w) n = w := by rw [← hwlen]; exact seqPrefix_extendWithFalse w
  have hh : hist (extendWithFalse w) n = encodeBoolListAsBytes w := by rw [hist, hx]
  have hprod : ∃ p, U.eval p = some (hist (extendWithFalse w) n) := hU _
  obtain ⟨h1, h2, h3⟩ := procrastinator_hyps U (extendWithFalse w) n hprod
  refine ⟨extendWithFalse w, procrastinator U n, h1, h2, h3, ?_,
    procrastinator_codeLen_zero U _ n hn, ?_⟩
  · rw [hh]; simpa using hwK
  · rw [procrastinator_total U _ n hn, hh]
    have : (n : ℤ) ≤ (Klen U (encodeBoolListAsBytes w) : ℤ) := by exact_mod_cast hwK
    omega

/-! ## P. (PROBER) non-vacuity in horizon form, mutants at an arbitrary reference machine,
degenerate-model controls -/

/-- Horizon-`n` replacement for the designer's `memorizerTwoPart_admissible`: the charged
memorizer meets all budget hypotheses relative to raw storage, constant 0, on every sequence. -/
theorem memorizerTwoPart_meetsHyps (x : InfSequence) (n : ℕ) :
    MeetsBudgetHyps (memorizerTwoPart x) rawInterp 0 x n := by
  refine ⟨fun t _ => ?_, ?_, ?_, ?_⟩
  · have h1 := Klen_memoInterp x t 1
    have h2 := Klen_memoInterp x t 0
    simp only [Nat.add_zero] at h2
    simp [memorizerTwoPart, h1, h2]
  · exact ⟨0, by simp [memorizerTwoPart, memoInterp, prefixInterp, hist, natToBits]⟩
  · simpa [memorizerTwoPart] using rawInterp_simulates_memo x n
  · have h0 := Klen_memoInterp x 0 0
    simp only [Nat.add_zero] at h0
    simp [TwoPartLearner.codeLen, memorizerTwoPart, h0]

/-- **Degenerate-model control.**  Relative to raw storage the budget is 0 on EVERY history: the
theorem then says no learner meeting the hypotheses earns anything.  (Worst-case test of the
statement: it does not collapse to a triviality, it collapses to "raw storage sees no structure".) -/
theorem budget_at_rawInterp (L : TwoPartLearner) (x : InfSequence) (n : ℕ)
    (h : MeetsBudgetHyps L rawInterp 0 x n) : ∑ t ∈ range n, L.reward x t ≤ 0 := by
  obtain ⟨h1, h2, h3, h0⟩ := h
  have hb := cumulative_progress_le_compressibility_of L rawInterp 0 x n h1 h2 h3
  rw [h0, Klen_rawInterp_hist] at hb
  simpa using hb

/-- The interpreter that produces nothing. -/
def noneInterp : UniversalInterpreter where
  eval := fun _ => none

theorem Klen_noneInterp (y : List UInt8) : Klen noneInterp y = 0 := by
  have : ¬ ∃ p, noneInterp.eval p = some y := by simp [noneInterp]
  simp [Klen, kolmogorovComplexity, this, bitLen]

/-- **Mutant 1 at an arbitrary reference machine: model charge.**  The uncharged memorizer meets
raw fallback and losslessness at every horizon, and breaks the budget bound relative to ANY `U`
as soon as `K_U(history) > c`. -/
theorem budget_fails_without_model_charge_at (U : UniversalInterpreter) (x : InfSequence)
    (n c : ℕ) (hK : c < Klen U (hist x n)) :
    (∀ t, t < n → Klen ((memorizerOnePart x).V t) (hist x (t + 1))
        ≤ Klen ((memorizerOnePart x).V t) (hist x t) + 1) ∧
    (∃ p, ((memorizerOnePart x).V n).eval p = some (hist x n)) ∧
    (memorizerOnePart x).codeLen x 0 0 = 0 ∧
    ¬ (∑ t ∈ range n, (memorizerOnePart x).reward x t
        ≤ (n : ℤ) - (Klen U (hist x n) : ℤ) + (memorizerOnePart x).codeLen x 0 0 + c) := by
  have h0 : (memorizerOnePart x).codeLen x 0 0 = 0 := by
    have h0 := Klen_memoInterp x 0 0
    simp only [Nat.add_zero] at h0
    simp [TwoPartLearner.codeLen, memorizerOnePart, h0]
  refine ⟨fun t _ => ?_, ?_, h0, ?_⟩
  · have h1 := Klen_memoInterp x t 1
    have h2 := Klen_memoInterp x t 0
    simp only [Nat.add_zero] at h2
    simp [memorizerOnePart, h1, h2]
  · exact ⟨0, by simp [memorizerOnePart, memoInterp, prefixInterp, hist, natToBits]⟩
  · rw [memorizerOnePart_total, h0]
    have : (c : ℤ) < (Klen U (hist x n) : ℤ) := by exact_mod_cast hK
    omega

/-- **Mutant 3 (NEW; not named in the candidate): losslessness is load-bearing.**  Drop
`hlossless` and the bound fails relative to ANY `U` with `K_U(history) > c`: store raw, then
switch to a decoder that produces nothing.  Its "code length" is the junk value `Klen = 0` of an
unproducible string, and the simulation hypothesis holds vacuously. -/
theorem budget_fails_without_lossless (U : UniversalInterpreter) (x : InfSequence)
    (n c : ℕ) (hn : 0 < n) (hK : c < Klen U (hist x n)) :
    ∃ L : TwoPartLearner,
      (∀ t, t < n → Klen (L.V t) (hist x (t + 1)) ≤ Klen (L.V t) (hist x t) + 1) ∧
      CanSimulateBits U (L.V n) (L.m n + c) ∧
      L.codeLen x 0 0 = 0 ∧
      ¬ (∑ t ∈ range n, L.reward x t
          ≤ (n : ℤ) - (Klen U (hist x n) : ℤ) + L.codeLen x 0 0 + c) := by
  refine ⟨procrastinator noneInterp n, fun t ht => ?_, ?_,
    procrastinator_codeLen_zero noneInterp x n hn, ?_⟩
  · simp [procrastinator, ht, Klen_rawInterp_hist]
  · intro p y hp
    simp [procrastinator, noneInterp] at hp
  · rw [procrastinator_total noneInterp x n hn, procrastinator_codeLen_zero noneInterp x n hn,
      Klen_noneInterp]
    have : (c : ℤ) < (Klen U (hist x n) : ℤ) := by exact_mod_cast hK
    omega

/-- Brittle until the horizon (honestly charged one bit per memorized bit), then the reference
machine itself at zero charge. -/
def brittleThen (U : UniversalInterpreter) (x : InfSequence) (j n : ℕ) : TwoPartLearner :=
  ⟨fun s => if s < n then brittleInterp x s j else U, fun s => if s < n then s else 0⟩

theorem brittleThen_total (U : UniversalInterpreter) (x : InfSequence) (j n : ℕ) (hn : 0 < n) :
    ∑ t ∈ range n, (brittleThen U x j n).reward x t
      = (n : ℤ) * j + n - (Klen U (hist x n) : ℤ) := by
  have key : ∀ k, k ≤ n → ∑ t ∈ range k, (brittleThen U x j n).reward x t
      = if k < n then (k : ℤ) * j else (n : ℤ) * j + n - (Klen U (hist x n) : ℤ) := by
    intro k
    induction k with
    | zero => intro _; simp [hn]
    | succ k ih =>
      intro hk
      rw [sum_range_succ, ih (by omega)]
      have hkn : k < n := by omega
      simp only [hkn, if_true]
      by_cases hlast : k + 1 < n
      · simp [TwoPartLearner.reward, TwoPartLearner.codeLen, brittleThen, hkn, hlast,
          Klen_brittle_next, Klen_brittle_self]
        ring
      · have hkeq : k + 1 = n := by omega
        subst hkeq
        simp [TwoPartLearner.reward, TwoPartLearner.codeLen, brittleThen, Klen_brittle_next]
        ring
  simpa using key n le_rfl

/-- **Mutant 2 at an arbitrary reference machine: raw fallback.**  Drop `hraw` and the bound
fails relative to ANY `U` that can produce the history, on EVERY sequence, by `n * j` bits. -/
theorem budget_fails_without_rawFallback_at (U : UniversalInterpreter) (x : InfSequence)
    (j n c : ℕ) (hn : 0 < n) (hU : ∃ p, U.eval p = some (hist x n)) (hc : c < n * j) :
    ∃ L : TwoPartLearner,
      (∃ p, (L.V n).eval p = some (hist x n)) ∧
      CanSimulateBits U (L.V n) (L.m n + c) ∧
      L.codeLen x 0 0 = 0 ∧
      ¬ (∑ t ∈ range n, L.reward x t
          ≤ (n : ℤ) - (Klen U (hist x n) : ℤ) + L.codeLen x 0 0 + c) := by
  have h0 : (brittleThen U x j n).codeLen x 0 0 = 0 := by
    simp [TwoPartLearner.codeLen, brittleThen, hn, Klen_brittle_self]
  refine ⟨brittleThen U x j n, by simpa [brittleThen] using hU, ?_, h0, ?_⟩
  · intro p y hp
    exact ⟨p, by simpa [brittleThen] using hp, by omega⟩
  · rw [brittleThen_total U x j n hn, h0]
    have : (c : ℤ) < (n : ℤ) * j := by exact_mod_cast hc
    omega

/-- All three mutants are non-vacuous at every `IsUniversal` machine: for each constant `c` there
is a history on which each dropped hypothesis is exploited. -/
theorem mutants_nonvacuous_universal (U : UniversalInterpreter) (hU : U.IsUniversal) (c : ℕ) :
    ∃ (x : InfSequence) (n : ℕ), 0 < n ∧ c < Klen U (hist x n) ∧
      (∃ p, U.eval p = some (hist x n)) ∧ c < n * 1 := by
  obtain ⟨w, hwlen, hwK⟩ := exists_incompressible U hU (c + 1)
  have hx : seqPrefix (extendWithFalse w) (c + 1) = w := by
    rw [← hwlen]; exact seqPrefix_extendWithFalse w
  refine ⟨extendWithFalse w, c + 1, by omega, ?_, hU _, by omega⟩
  rw [hist, hx]; omega

/-- **`hn` is needed for the attainment half.**  At horizon 0 any learner meeting the hypotheses
with empty initial code forces `K_U(empty history) = 0`; a reference machine whose program 0
outputs something else admits no such learner. -/
theorem horizon_zero_forces_K_zero (U : UniversalInterpreter) (x : InfSequence)
    (L : TwoPartLearner) (h : MeetsBudgetHyps L U 0 x 0) : Klen U (hist x 0) = 0 := by
  obtain ⟨h1, h2, h3, h0⟩ := h
  have hb := cumulative_progress_le_compressibility_of L U 0 x 0 h1 h2 h3
  rw [h0] at hb
  simp at hb
  exact hb

end SchmidhuberScope.C02

#print axioms SchmidhuberScope.C02.natToBits_length
#print axioms SchmidhuberScope.C02.CanSimulate.toBits
#print axioms SchmidhuberScope.C02.Klen_le_of_canSimulateBits
#print axioms SchmidhuberScope.C02.cumulative_progress_le_compressibility_of
#print axioms SchmidhuberScope.C02.procrastinator_total
#print axioms SchmidhuberScope.C02.curiosity_budget_eq_compressibility
#print axioms SchmidhuberScope.C02.noise_progress_bounded_of
#print axioms SchmidhuberScope.C02.noise_bound_nonvacuous
#print axioms SchmidhuberScope.C02.budget_fails_without_model_charge
#print axioms SchmidhuberScope.C02.budget_fails_without_rawFallback
#print axioms SchmidhuberScope.C02.memorizerOnePart_total
#print axioms SchmidhuberScope.C02.memorizerTwoPart_total
#print axioms SchmidhuberScope.C02.memorizerOnePart_not_charged
#print axioms SchmidhuberScope.C02.exists_universal
#print axioms SchmidhuberScope.C02.exists_incompressible
#print axioms SchmidhuberScope.C02.ncard_compressible_le
#print axioms SchmidhuberScope.C02.ncard_curiosityRich_le
#print axioms SchmidhuberScope.C02.curiosityRich_nonempty
#print axioms SchmidhuberScope.C02.procrastinator_darkroom
#print axioms SchmidhuberScope.C02.memorizerTwoPart_meetsHyps
#print axioms SchmidhuberScope.C02.budget_at_rawInterp
#print axioms SchmidhuberScope.C02.budget_fails_without_model_charge_at
#print axioms SchmidhuberScope.C02.budget_fails_without_lossless
#print axioms SchmidhuberScope.C02.budget_fails_without_rawFallback_at
#print axioms SchmidhuberScope.C02.mutants_nonvacuous_universal
#print axioms SchmidhuberScope.C02.horizon_zero_forces_K_zero

/-! # SKEPTIC ADDITIONS (c02 mathematical skeptic, 2026-10-05).
Everything above this line is probes/c02.lean verbatim (copied, not modified). -/

namespace SchmidhuberScope.C02

open PhysProof Finset

/-! ## SK1. The bound never uses a property of K: ANY floor `B ≤ C n n + c` gives the same theorem. -/

theorem sk_budget_any_floor (L : TwoPartLearner) (x : InfSequence) (n : ℕ) (B c : ℤ)
    (hraw : ∀ t, t < n → Klen (L.V t) (hist x (t + 1)) ≤ Klen (L.V t) (hist x t) + 1)
    (hfloor : B ≤ L.codeLen x n n + c) :
    ∑ t ∈ range n, L.reward x t ≤ (n : ℤ) - B + L.codeLen x 0 0 + c := by
  have h1 : ∑ t ∈ range n, (L.codeLen x t (t + 1) - L.codeLen x (t + 1) (t + 1))
      ≤ n + L.codeLen x 0 0 - L.codeLen x n n :=
    progress_le_of_rawFallback (fun s t => L.codeLen x s t) n
      (fun t ht => by
        have := hraw t ht
        simp only [TwoPartLearner.codeLen]; omega)
  simp only [TwoPartLearner.reward]
  omega

/-- The prober's headline bound is the instance `B := Klen U (hist x n)`; `hlossless` and `hcharged`
are used ONLY to produce the pointwise floor. -/
theorem sk_original_is_instance (L : TwoPartLearner) (U : UniversalInterpreter)
    (c : ℕ) (x : InfSequence) (n : ℕ)
    (hraw : ∀ t, t < n → Klen (L.V t) (hist x (t + 1)) ≤ Klen (L.V t) (hist x t) + 1)
    (hlossless : ∃ p, (L.V n).eval p = some (hist x n))
    (hcharged : CanSimulateBits U (L.V n) (L.m n + c)) :
    ∑ t ∈ range n, L.reward x t
      ≤ (n : ℤ) - (Klen U (hist x n) : ℤ) + L.codeLen x 0 0 + c := by
  refine sk_budget_any_floor L x n _ c hraw ?_
  have := Klen_le_of_canSimulateBits hcharged (hist x n) hlossless
  simp only [TwoPartLearner.codeLen]; omega

/-! ## SK2. Exact identity and the prequential form: raw fallback is not needed once `n` is replaced
by the learner's own online cost. -/

theorem sk_total_identity (L : TwoPartLearner) (x : InfSequence) (n : ℕ) :
    ∑ t ∈ range n, L.reward x t
      = ∑ t ∈ range n, ((Klen (L.V t) (hist x (t + 1)) : ℤ) - (Klen (L.V t) (hist x t) : ℤ))
        + L.codeLen x 0 0 - L.codeLen x n n := by
  have h : ∑ t ∈ range n, (L.codeLen x t (t + 1) - L.codeLen x (t + 1) (t + 1))
      = ∑ t ∈ range n, (L.codeLen x t (t + 1) - L.codeLen x t t)
        + L.codeLen x 0 0 - L.codeLen x n n :=
    progress_eq_prequential_sub_hindsight (fun s t => L.codeLen x s t) n
  have hs : ∑ t ∈ range n, (L.codeLen x t (t + 1) - L.codeLen x t t)
      = ∑ t ∈ range n, ((Klen (L.V t) (hist x (t + 1)) : ℤ) - (Klen (L.V t) (hist x t) : ℤ)) :=
    sum_congr rfl (fun t _ => by simp only [TwoPartLearner.codeLen]; ring)
  simp only [TwoPartLearner.reward]
  rw [h, hs]

theorem sk_budget_prequential (L : TwoPartLearner) (U : UniversalInterpreter)
    (c : ℕ) (x : InfSequence) (n : ℕ)
    (hlossless : ∃ p, (L.V n).eval p = some (hist x n))
    (hcharged : CanSimulateBits U (L.V n) (L.m n + c)) :
    ∑ t ∈ range n, L.reward x t
      ≤ ∑ t ∈ range n, ((Klen (L.V t) (hist x (t + 1)) : ℤ) - (Klen (L.V t) (hist x t) : ℤ))
        - (Klen U (hist x n) : ℤ) + L.codeLen x 0 0 + c := by
  rw [sk_total_identity]
  have := Klen_le_of_canSimulateBits hcharged (hist x n) hlossless
  simp only [TwoPartLearner.codeLen]; omega

/-! ## SK3. Equality case: the budget is attained ONLY by learners that pay the full raw bit at
every step (no online compression at all) and end exactly at `K_U`. -/

theorem sk_budget_attained_iff (L : TwoPartLearner) (U : UniversalInterpreter) (x : InfSequence)
    (n : ℕ)
    (hraw : ∀ t, t < n → Klen (L.V t) (hist x (t + 1)) ≤ Klen (L.V t) (hist x t) + 1)
    (hlossless : ∃ p, (L.V n).eval p = some (hist x n))
    (hcharged : CanSimulateBits U (L.V n) (L.m n + 0))
    (h0 : L.codeLen x 0 0 = 0) :
    ∑ t ∈ range n, L.reward x t = (n : ℤ) - (Klen U (hist x n) : ℤ) ↔
      (∀ t, t < n → Klen (L.V t) (hist x (t + 1)) = Klen (L.V t) (hist x t) + 1) ∧
      L.codeLen x n n = (Klen U (hist x n) : ℤ) := by
  have hid := sk_total_identity L x n
  have hfloor : (Klen U (hist x n) : ℤ) ≤ L.codeLen x n n := by
    have := Klen_le_of_canSimulateBits hcharged (hist x n) hlossless
    simp only [TwoPartLearner.codeLen]; omega
  have hle : ∀ t ∈ range n,
      ((Klen (L.V t) (hist x (t + 1)) : ℤ) - (Klen (L.V t) (hist x t) : ℤ)) ≤ (1 : ℤ) := by
    intro t ht
    have := hraw t (mem_range.mp ht)
    omega
  have hsum_le := sum_le_sum hle
  have hiff := Finset.sum_eq_sum_iff_of_le hle
  simp only [sum_const, card_range, nsmul_eq_mul, mul_one] at hsum_le hiff
  rw [hid, h0]
  constructor
  · intro h
    have hS : ∑ t ∈ range n,
        ((Klen (L.V t) (hist x (t + 1)) : ℤ) - (Klen (L.V t) (hist x t) : ℤ)) = n := by omega
    refine ⟨fun t ht => ?_, by omega⟩
    have := (hiff.mp hS) t (mem_range.mpr ht)
    omega
  · rintro ⟨hall, hC⟩
    have hS : ∑ t ∈ range n,
        ((Klen (L.V t) (hist x (t + 1)) : ℤ) - (Klen (L.V t) (hist x t) : ℤ)) = n :=
      hiff.mpr (fun t ht => by have := hall t (mem_range.mp ht); omega)
    omega

/-! ## SK4. `IsUniversal` is an unnecessary hypothesis of the counting theorem, and the
"curiosity-rich" set IS the producible-compressible set. -/

theorem sk_ncard_producible_compressible_le (U : UniversalInterpreter) (n d : ℕ) :
    { w : List Bool | w.length = n ∧ (∃ p, U.eval p = some (encodeBoolListAsBytes w)) ∧
        Klen U (encodeBoolListAsBytes w) + d < n }.ncard ≤ 2 ^ (n - d) := by
  calc { w : List Bool | w.length = n ∧ (∃ p, U.eval p = some (encodeBoolListAsBytes w)) ∧
        Klen U (encodeBoolListAsBytes w) + d < n }.ncard
      ≤ (Set.Iio (2 ^ (n - d))).ncard := by
        apply Set.ncard_le_ncard_of_injOn (f := fun w => K_bits U w)
        · rintro w ⟨_, _, hk⟩
          have h1 : bitLen (K_bits U w) < n - d := by
            show Klen U (encodeBoolListAsBytes w) < n - d
            omega
          have := lt_two_pow_of_bitLen_lt h1
          show K_bits U w < 2 ^ (n - d)
          omega
        · rintro w₁ ⟨_, h₁, _⟩ w₂ ⟨_, h₂, _⟩ heq
          exact K_bits_eq_of_producible U w₁ w₂ h₁ h₂ heq
    _ = 2 ^ (n - d) := Set.ncard_Iio_nat _

theorem sk_curiosityRich_subset (U : UniversalInterpreter) (c n d : ℕ) :
    curiosityRich U c n d ⊆ { w : List Bool | w.length = n ∧
        (∃ p, U.eval p = some (encodeBoolListAsBytes w)) ∧
        Klen U (encodeBoolListAsBytes w) + d < n } := by
  rintro w ⟨hlen, L, x, hx, ⟨h1, h2, h3, h0⟩, hrich⟩
  have hh : hist x n = encodeBoolListAsBytes w := by rw [hist, hx]
  refine ⟨hlen, ?_, ?_⟩
  · obtain ⟨p, hp⟩ := h2
    obtain ⟨q, hq, _⟩ := h3 p _ hp
    exact ⟨q, by rw [← hh]; exact hq⟩
  · have hb := cumulative_progress_le_compressibility_of L U c x n h1 h2 h3
    rw [h0] at hb
    rw [hh] at hb
    omega

/-- The counting theorem WITHOUT `U.IsUniversal`. -/
theorem sk_ncard_curiosityRich_le_no_universal (U : UniversalInterpreter) (c n d : ℕ) :
    (curiosityRich U c n d).ncard ≤ 2 ^ (n - d) :=
  le_trans (Set.ncard_le_ncard (sk_curiosityRich_subset U c n d)
    ((bool_lists_length_finite n).subset (fun _ hw => hw.1)))
    (sk_ncard_producible_compressible_le U n d)

/-- At constant 0 and horizon `n ≥ 1` the "curiosity-rich" set is literally the set of producible
histories compressible by more than `d` bits. -/
theorem sk_curiosityRich_eq (U : UniversalInterpreter) (n d : ℕ) (hn : 0 < n) :
    curiosityRich U 0 n d = { w : List Bool | w.length = n ∧
        (∃ p, U.eval p = some (encodeBoolListAsBytes w)) ∧
        Klen U (encodeBoolListAsBytes w) + d < n } := by
  apply Set.Subset.antisymm (sk_curiosityRich_subset U 0 n d)
  rintro w ⟨hlen, hprod, hK⟩
  have hx : seqPrefix (extendWithFalse w) n = w := by
    rw [← hlen]; exact seqPrefix_extendWithFalse w
  have hh : hist (extendWithFalse w) n = encodeBoolListAsBytes w := by rw [hist, hx]
  have hprodU : ∃ p, U.eval p = some (hist (extendWithFalse w) n) := by rw [hh]; exact hprod
  obtain ⟨h1, h2, h3⟩ := procrastinator_hyps U (extendWithFalse w) n hprodU
  refine ⟨hlen, procrastinator U n, extendWithFalse w, hx,
    ⟨h1, h2, h3, procrastinator_codeLen_zero U _ n hn⟩, ?_⟩
  rw [procrastinator_total U _ n hn, hh]
  push_cast
  omega

/-! ## SK5. Among `IsUniversal` machines the budget of a FIXED history takes every value `n - k`. -/

def skShiftPet (U₀ : UniversalInterpreter) (P : ℕ) (y : List UInt8) : UniversalInterpreter where
  eval := fun p => if p < P then none else if p = P then some y else U₀.eval (p - P - 1)

theorem skShiftPet_universal (U₀ : UniversalInterpreter) (hU₀ : U₀.IsUniversal) (P : ℕ)
    (y : List UInt8) : (skShiftPet U₀ P y).IsUniversal := by
  intro z
  obtain ⟨p, hp⟩ := hU₀ z
  refine ⟨p + P + 1, ?_⟩
  have h1 : ¬ (p + P + 1 < P) := by omega
  have h2 : ¬ (p + P + 1 = P) := by omega
  have h3 : p + P + 1 - P - 1 = p := by omega
  simp [skShiftPet, h1, h2, h3, hp]

theorem K_skShiftPet (U₀ : UniversalInterpreter) (P : ℕ) (y : List UInt8) :
    kolmogorovComplexity (skShiftPet U₀ P y) y = P := by
  have hev : (skShiftPet U₀ P y).eval P = some y := by simp [skShiftPet]
  apply le_antisymm (K_le_of_eval _ _ _ hev)
  by_contra hcon
  have hlt : kolmogorovComplexity (skShiftPet U₀ P y) y < P := Nat.lt_of_not_le hcon
  have hspec := K_spec (skShiftPet U₀ P y) y ⟨P, hev⟩
  have hnone : (skShiftPet U₀ P y).eval (kolmogorovComplexity (skShiftPet U₀ P y) y) = none := by
    generalize kolmogorovComplexity (skShiftPet U₀ P y) y = K at hlt
    simp [skShiftPet, hlt]
  rw [hnone] at hspec
  exact absurd hspec (by simp)

theorem bitLen_two_pow_sub_one (k : ℕ) : bitLen (2 ^ k - 1) = k := by
  unfold bitLen
  have h : 2 ^ k - 1 + 1 = 2 ^ k := Nat.sub_add_cancel Nat.one_le_two_pow
  rw [h, Nat.log_pow (by omega)]

theorem sk_Klen_takes_every_value (x : InfSequence) (n k : ℕ) :
    ∃ U : UniversalInterpreter, U.IsUniversal ∧ Klen U (hist x n) = k := by
  obtain ⟨U₀, hU₀⟩ := exists_universal
  refine ⟨skShiftPet U₀ (2 ^ k - 1) (hist x n), skShiftPet_universal U₀ hU₀ _ _, ?_⟩
  unfold Klen
  rw [K_skShiftPet, bitLen_two_pow_sub_one]

/-- For every history, every horizon `n ≥ 1` and every `k`, some `IsUniversal` machine makes the
"curiosity budget" exactly `n - k` (max over the admissible class, attained). -/
theorem sk_budget_takes_every_value (x : InfSequence) (n k : ℕ) (hn : 0 < n) :
    ∃ U : UniversalInterpreter, U.IsUniversal ∧
      (∀ L : TwoPartLearner, MeetsBudgetHyps L U 0 x n →
        ∑ t ∈ range n, L.reward x t ≤ (n : ℤ) - k) ∧
      (∃ L : TwoPartLearner, MeetsBudgetHyps L U 0 x n ∧
        ∑ t ∈ range n, L.reward x t = (n : ℤ) - k) := by
  obtain ⟨U, hU, hK⟩ := sk_Klen_takes_every_value x n k
  obtain ⟨hup, L, h1, h2, h3, h4, htot⟩ :=
    curiosity_budget_eq_compressibility U x n hn (hU _)
  refine ⟨U, hU, ?_, L, ⟨h1, h2, h3, h4⟩, ?_⟩
  · rintro L' ⟨g1, g2, g3, g4⟩
    have := hup L' g1 g2 g3 g4
    rw [hK] at this
    exact this
  · rw [htot, hK]

/-! ## SK6. Junk instances of the two theorems that carry NO producibility hypothesis. -/

theorem sk_procrastinator_total_junk (x : InfSequence) (n : ℕ) (hn : 0 < n) :
    ∑ t ∈ range n, (procrastinator noneInterp n).reward x t = n := by
  rw [procrastinator_total noneInterp x n hn, Klen_noneInterp]
  simp

/-- `procrastinator_darkroom` fires with `k = 0` on EVERY sequence for a machine that cannot
produce the history at all. -/
theorem sk_darkroom_junk (x : InfSequence) (n : ℕ) (hn : 0 < n) :
    ((n : ℤ) - (0 : ℕ) ≤ ∑ t ∈ range n, (procrastinator noneInterp n).reward x t) ∧
    ¬ ∃ p, noneInterp.eval p = some (hist x n) :=
  ⟨procrastinator_darkroom noneInterp x n 0 hn (by simp [Klen_noneInterp]), by simp [noneInterp]⟩

/-! ## SK7. The bound is a statement about ONE horizon: a learner honest only at step `n` holds
`n - 1` bits of cumulative reward at step `n - 1` on every sequence. -/

def skLateHonest (U : UniversalInterpreter) (x : InfSequence) (n : ℕ) : TwoPartLearner :=
  ⟨fun s => if s < n then memoInterp x s else U, fun _ => 0⟩

theorem skLateHonest_meets (U : UniversalInterpreter) (x : InfSequence) (n : ℕ) (hn : 0 < n)
    (hU : ∃ p, U.eval p = some (hist x n)) : MeetsBudgetHyps (skLateHonest U x n) U 0 x n := by
  refine ⟨fun t ht => ?_, ?_, ?_, ?_⟩
  · have h1 := Klen_memoInterp x t 1
    have h2 := Klen_memoInterp x t 0
    simp only [Nat.add_zero] at h2
    simp [skLateHonest, ht, h1, h2]
  · simpa [skLateHonest] using hU
  · intro p y hp
    exact ⟨p, by simpa [skLateHonest] using hp, by simp⟩
  · have h0 := Klen_memoInterp x 0 0
    simp only [Nat.add_zero] at h0
    simp [TwoPartLearner.codeLen, skLateHonest, hn, h0]

theorem skLateHonest_interim (U : UniversalInterpreter) (x : InfSequence) (n k : ℕ) (hk : k < n) :
    ∑ t ∈ range k, (skLateHonest U x n).reward x t = k := by
  have hstep : ∀ t ∈ range k, (skLateHonest U x n).reward x t = 1 := by
    intro t ht
    have htk := mem_range.mp ht
    have ht1 : t < n := by omega
    have ht2 : t + 1 < n := by omega
    have h1 := Klen_memoInterp x t 1
    have h2 := Klen_memoInterp x (t + 1) 0
    simp only [Nat.add_zero] at h2
    simp [TwoPartLearner.reward, TwoPartLearner.codeLen, skLateHonest, ht1, ht2, h1, h2]
  rw [sum_congr rfl hstep]
  simp

end SchmidhuberScope.C02

#print axioms SchmidhuberScope.C02.sk_budget_any_floor
#print axioms SchmidhuberScope.C02.sk_original_is_instance
#print axioms SchmidhuberScope.C02.sk_total_identity
#print axioms SchmidhuberScope.C02.sk_budget_prequential
#print axioms SchmidhuberScope.C02.sk_budget_attained_iff
#print axioms SchmidhuberScope.C02.sk_ncard_producible_compressible_le
#print axioms SchmidhuberScope.C02.sk_ncard_curiosityRich_le_no_universal
#print axioms SchmidhuberScope.C02.sk_curiosityRich_eq
#print axioms SchmidhuberScope.C02.sk_Klen_takes_every_value
#print axioms SchmidhuberScope.C02.sk_budget_takes_every_value
#print axioms SchmidhuberScope.C02.sk_procrastinator_total_junk
#print axioms SchmidhuberScope.C02.sk_darkroom_junk
#print axioms SchmidhuberScope.C02.skLateHonest_meets
#print axioms SchmidhuberScope.C02.skLateHonest_interim

namespace SchmidhuberScope.C02

open PhysProof Finset

/-! ## SK8. The `+ L.codeLen x 0 0` term is an open reward channel: start with `R` bits of padding
in the model charge, delete the padding at step 1. All three "load-bearing" hypotheses hold with
`c = 0`, and the total is the budget PLUS `R`, on every history. -/

def skBloat (U : UniversalInterpreter) (n R : ℕ) : TwoPartLearner :=
  ⟨fun s => if s < n then rawInterp else U, fun s => if s = 0 then R else 0⟩

theorem skBloat_hyps (U : UniversalInterpreter) (x : InfSequence) (n R : ℕ) (hn : 0 < n)
    (hU : ∃ p, U.eval p = some (hist x n)) :
    (∀ t, t < n → Klen ((skBloat U n R).V t) (hist x (t + 1))
        ≤ Klen ((skBloat U n R).V t) (hist x t) + 1) ∧
    (∃ p, ((skBloat U n R).V n).eval p = some (hist x n)) ∧
    CanSimulateBits U ((skBloat U n R).V n) ((skBloat U n R).m n + 0) := by
  refine ⟨fun t ht => ?_, ?_, ?_⟩
  · simp [skBloat, ht, Klen_rawInterp_hist]
  · simpa [skBloat] using hU
  · intro p y hp
    exact ⟨p, by simpa [skBloat] using hp, by omega⟩

theorem skBloat_total (U : UniversalInterpreter) (x : InfSequence) (n R : ℕ) (hn : 0 < n) :
    ∑ t ∈ range n, (skBloat U n R).reward x t = (n : ℤ) - (Klen U (hist x n) : ℤ) + R := by
  rw [sk_total_identity]
  have hstep : ∀ t ∈ range n,
      ((Klen ((skBloat U n R).V t) (hist x (t + 1)) : ℤ)
        - (Klen ((skBloat U n R).V t) (hist x t) : ℤ)) = 1 := by
    intro t ht
    have := mem_range.mp ht
    simp [skBloat, this, Klen_rawInterp_hist]
  rw [sum_congr rfl hstep]
  have hn' : n ≠ 0 := by omega
  have h0 := Klen_rawInterp_hist x 0
  simp [TwoPartLearner.codeLen, skBloat, hn, hn', h0]
  ring

/-- On a history that `U` cannot compress at all (`Klen U = n`), with every budget hypothesis met at
`c = 0`, the total reward is `R` for any `R` the learner chose to start with. -/
theorem sk_noise_pays_initial_bloat (U : UniversalInterpreter) (x : InfSequence) (n R : ℕ)
    (hn : 0 < n) (hK : Klen U (hist x n) = n) :
    ∑ t ∈ range n, (skBloat U n R).reward x t = R := by
  rw [skBloat_total U x n R hn, hK]
  ring

end SchmidhuberScope.C02

#print axioms SchmidhuberScope.C02.skBloat_hyps
#print axioms SchmidhuberScope.C02.skBloat_total
#print axioms SchmidhuberScope.C02.sk_noise_pays_initial_bloat
