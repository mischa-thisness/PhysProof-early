/-
Scoping file (prober, candidate c10, 2026-10-04). NOT part of the build, not a tracked module.

Paper S3.8: "any objective theory of what is good art must take the subjective observer as a
parameter"; S3.3: "the subjectively most beautiful is the one with the simplest (shortest)
description, given the observer's current particular method for encoding and memorizing it".

Sections A, H, H', K are taken from design_algorithmic_core_05_observer_joke_self.lean and
section B from design_adversary_06_observer_band.lean (both compiled by their designers).
Section P is the prober's addition:
  P1. the producibility hypotheses hx / hy of BOTH stability lemmas are redundant (`_strong`)
  P2. `Nodup` is necessary for the ranking theorem (kernel-checked refutation without it)
  P3. the exact reverse simulation constant of a pet machine (corrects the merger's remark)
  P4. the trajectory observers simulate / are simulated by U; the constants grow with the
      trajectory, so the trajectory theorem lives INSIDE the band
  P5. bit-level non-vacuity and bit-level reversal witnesses
In-tree `kolmogorovComplexity` is a program INDEX; `Klen` (bit units) is a NEW definition here.
-/
import PhysProof.Foundations.Probability.MartinLofRandomness
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Nat.Log
import Mathlib.Tactic

set_option autoImplicit false

namespace SchmidhuberScope.C10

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


/-! ## H. Observer relativity -/

/-- The observer who has a pet list `xs`: its first programs print the pets in order,
after which it behaves like the reference machine `U`. -/
def petInterp (U : UniversalInterpreter) (xs : List (List UInt8)) : UniversalInterpreter where
  eval := fun p => if h : p < xs.length then some xs[p] else U.eval (p - xs.length)

theorem petInterp_universal (U : UniversalInterpreter) (hU : U.IsUniversal)
    (xs : List (List UInt8)) : (petInterp U xs).IsUniversal := by
  intro x
  obtain ⟨p, hp⟩ := hU x
  exact ⟨p + xs.length, by simp [petInterp, hp]⟩

/-- The pet observer runs every `U`-program at an index overhead of `xs.length`. -/
theorem petInterp_simulates (U : UniversalInterpreter) (xs : List (List UInt8)) :
    CanSimulate (petInterp U xs) U xs.length := by
  intro p x hp
  exact ⟨p + xs.length, by simp [petInterp, hp], le_rfl⟩

/-- **Any finite beauty ranking is realised by a universal observer.**  For every duplicate-free
finite list of data there is a universal observer, simulating the reference machine at a constant
equal to the length of the list, whose shortest-program index of the `i`-th datum is exactly `i`. -/
theorem any_finite_beauty_ranking_realizable (U : UniversalInterpreter) (hU : U.IsUniversal)
    (xs : List (List UInt8)) (hnd : xs.Nodup) :
    ∃ V : UniversalInterpreter, V.IsUniversal ∧ CanSimulate V U xs.length ∧
      ∀ (i : ℕ) (hi : i < xs.length), kolmogorovComplexity V xs[i] = i := by
  refine ⟨petInterp U xs, petInterp_universal U hU xs, petInterp_simulates U xs, fun i hi => ?_⟩
  have hev : (petInterp U xs).eval i = some xs[i] := by simp [petInterp, hi]
  apply le_antisymm (K_le_of_eval _ _ _ hev)
  by_contra hlt
  push Not at hlt
  have hspec := K_spec (petInterp U xs) xs[i] ⟨i, hev⟩
  generalize kolmogorovComplexity (petInterp U xs) xs[i] = j at hlt hspec
  have hj : j < xs.length := by omega
  have hev' : (petInterp U xs).eval j = some xs[j] := by simp [petInterp, hj]
  rw [hev'] at hspec
  have := (List.Nodup.getElem_inj_iff hnd).mp (Option.some.inj hspec)
  omega

/-- Two data, two universal observers, opposite strict orders. -/
theorem beauty_order_not_determined_by_data (U : UniversalInterpreter) (hU : U.IsUniversal)
    (x y : List UInt8) (hxy : x ≠ y) :
    ∃ V₁ V₂ : UniversalInterpreter, V₁.IsUniversal ∧ V₂.IsUniversal ∧
      CanSimulate V₁ U 2 ∧ CanSimulate V₂ U 2 ∧
      kolmogorovComplexity V₁ x < kolmogorovComplexity V₁ y ∧
      kolmogorovComplexity V₂ y < kolmogorovComplexity V₂ x := by
  obtain ⟨V₁, hu₁, hs₁, hk₁⟩ := any_finite_beauty_ranking_realizable U hU [x, y] (by simp [hxy])
  obtain ⟨V₂, hu₂, hs₂, hk₂⟩ := any_finite_beauty_ranking_realizable U hU [y, x] (by simp [Ne.symm hxy])
  refine ⟨V₁, V₂, hu₁, hu₂, hs₁, hs₂, ?_, ?_⟩
  · have a := hk₁ 0 (by simp); have b := hk₁ 1 (by simp)
    simp only [List.getElem_cons_zero, List.getElem_cons_succ] at a b
    omega
  · have a := hk₂ 0 (by simp); have b := hk₂ 1 (by simp)
    simp only [List.getElem_cons_zero, List.getElem_cons_succ] at a b
    omega

/-- **Rankings with a margin are observer-independent.**  If two observers run each other's
programs at `a` resp. `b` extra bits, a beauty gap of more than `a + b` bits for one is a strict
gap for the other. -/
theorem beauty_order_stable_beyond_sim_const (U V : UniversalInterpreter) (a b : ℕ)
    (hUV : CanSimulateBits U V a) (hVU : CanSimulateBits V U b)
    (x y : List UInt8) (hx : ∃ p, U.eval p = some x) (hy : ∃ p, V.eval p = some y)
    (hgap : Klen U x + a + b < Klen U y) :
    Klen V x < Klen V y := by
  have h1 := Klen_le_of_canSimulateBits hVU x hx
  have h2 := Klen_le_of_canSimulateBits hUV y hy
  omega

/-! ## H'. Freedom in time: any code-length trajectory of a datum is realisable -/

/-- A universal-style observer whose shortest program for `D` sits exactly at index `k`. -/
def trajInterp (U : UniversalInterpreter) (D : List UInt8) (k : ℕ) : UniversalInterpreter where
  eval := fun p => if p = k then some D else
    (U.eval (if p < k then p else p - 1)).bind (fun y => if y = D then none else some y)

theorem trajInterp_eval_ne (U : UniversalInterpreter) (D : List UInt8) (k p : ℕ) (hp : p ≠ k) :
    (trajInterp U D k).eval p ≠ some D := by
  simp only [trajInterp, hp, if_false]
  intro h
  rcases hu : U.eval (if p < k then p else p - 1) with _ | y
  · simp [hu] at h
  · rw [hu] at h
    by_cases hy : y = D
    · simp [hy] at h
    · simp [hy] at h

theorem K_trajInterp (U : UniversalInterpreter) (D : List UInt8) (k : ℕ) :
    kolmogorovComplexity (trajInterp U D k) D = k := by
  have hev : (trajInterp U D k).eval k = some D := by simp [trajInterp]
  have hspec := K_spec (trajInterp U D k) D ⟨k, hev⟩
  by_contra hne
  exact trajInterp_eval_ne U D k _ hne hspec

theorem trajInterp_universal (U : UniversalInterpreter) (hU : U.IsUniversal) (D : List UInt8)
    (k : ℕ) : (trajInterp U D k).IsUniversal := by
  intro x
  by_cases hx : x = D
  · exact ⟨k, by simp [trajInterp, hx]⟩
  · obtain ⟨p', hp'⟩ := hU x
    by_cases hlt : p' < k
    · refine ⟨p', ?_⟩
      have hne : p' ≠ k := by omega
      simp [trajInterp, hne, hlt, hp', hx]
    · refine ⟨p' + 1, ?_⟩
      have hne : p' + 1 ≠ k := by omega
      have hnlt : ¬ p' + 1 < k := by omega
      simp [trajInterp, hne, hnlt, hp', hx]

/-- **Any code-length trajectory is realisable.**  For every datum and every sequence `ℓ` of
natural numbers there is a time-indexed family of universal observers whose shortest-program index
of the datum at time `t` is exactly `ℓ t`.  Hence, with no constraint tying the observer at `t+1`
to the observer at `t`, beauty and interestingness (eq. (1)) can take any values whatsoever. -/
theorem any_codeLength_trajectory_realizable (U : UniversalInterpreter) (hU : U.IsUniversal)
    (D : List UInt8) (ℓ : ℕ → ℕ) :
    ∃ V : ℕ → UniversalInterpreter, (∀ t, (V t).IsUniversal) ∧
      ∀ t, kolmogorovComplexity (V t) D = ℓ t :=
  ⟨fun t => trajInterp U D (ℓ t), fun t => trajInterp_universal U hU D (ℓ t),
   fun t => K_trajInterp U D (ℓ t)⟩

/-! ## B. Index-level band and witnesses (adversary) -/

/-- Outside the invariance band the description-length order does not depend on the
    observer. -/
theorem order_observer_free_outside_band (U₁ U₂ : UniversalInterpreter) (c₁₂ c₂₁ : ℕ)
    (h₁₂ : CanSimulate U₁ U₂ c₁₂) (h₂₁ : CanSimulate U₂ U₁ c₂₁)
    (x y : List UInt8) (hx : ∃ p, U₁.eval p = some x) (hy : ∃ p, U₂.eval p = some y)
    (hgap : kolmogorovComplexity U₁ x + c₁₂ + c₂₁ < kolmogorovComplexity U₁ y) :
    kolmogorovComplexity U₂ x < kolmogorovComplexity U₂ y := by
  have hxle := kolmogorov_simulate_le U₂ U₁ c₂₁ h₂₁ x hx
  have hyle := kolmogorov_simulate_le U₁ U₂ c₁₂ h₁₂ y hy
  omega

/-- Helper: K is the least producing index. -/
theorem K_eq_of_least (U : UniversalInterpreter) (x : List UInt8) (n : ℕ)
    (h : U.eval n = some x) (hmin : ∀ m < n, U.eval m ≠ some x) :
    kolmogorovComplexity U x = n := by
  classical
  unfold kolmogorovComplexity
  rw [dif_pos ⟨n, h⟩]
  exact (Nat.find_eq_iff _).mpr ⟨h, hmin⟩

/-- Observer 1: program 0 prints `[0]`, program 1 prints `[1]`, program 5 prints `[2]`. -/
def obsA : UniversalInterpreter where
  eval := fun p => if p = 0 then some [0] else if p = 1 then some [1]
    else if p = 5 then some [2] else none

/-- Observer 2: the two short programs are swapped. -/
def obsB : UniversalInterpreter where
  eval := fun p => if p = 0 then some [1] else if p = 1 then some [0]
    else if p = 5 then some [2] else none

theorem obsA_sim_obsB : CanSimulate obsA obsB 1 := by
  intro p x hp
  simp only [obsB] at hp
  by_cases h0 : p = 0
  · subst h0; simp at hp; subst hp; exact ⟨1, by simp [obsA], by omega⟩
  · by_cases h1 : p = 1
    · subst h1; simp at hp; subst hp; exact ⟨0, by simp [obsA], by omega⟩
    · by_cases h5 : p = 5
      · subst h5; simp at hp; subst hp; exact ⟨5, by simp [obsA], by omega⟩
      · simp [h0, h1, h5] at hp

theorem obsB_sim_obsA : CanSimulate obsB obsA 1 := by
  intro p x hp
  simp only [obsA] at hp
  by_cases h0 : p = 0
  · subst h0; simp at hp; subst hp; exact ⟨1, by simp [obsB], by omega⟩
  · by_cases h1 : p = 1
    · subst h1; simp at hp; subst hp; exact ⟨0, by simp [obsB], by omega⟩
    · by_cases h5 : p = 5
      · subst h5; simp at hp; subst hp; exact ⟨5, by simp [obsB], by omega⟩
      · simp [h0, h1, h5] at hp

theorem K_obsA_zero : kolmogorovComplexity obsA [0] = 0 :=
  K_eq_of_least obsA [0] 0 (by simp [obsA]) (by intro m hm; omega)

theorem K_obsA_one : kolmogorovComplexity obsA [1] = 1 :=
  K_eq_of_least obsA [1] 1 (by simp [obsA]) (by
    intro m hm
    have : m = 0 := by omega
    subst this; simp [obsA])

theorem K_obsB_zero : kolmogorovComplexity obsB [0] = 1 :=
  K_eq_of_least obsB [0] 1 (by simp [obsB]) (by
    intro m hm
    have : m = 0 := by omega
    subst this; simp [obsB])

theorem K_obsB_one : kolmogorovComplexity obsB [1] = 0 :=
  K_eq_of_least obsB [1] 0 (by simp [obsB]) (by intro m hm; omega)

theorem K_obsA_two : kolmogorovComplexity obsA [2] = 5 :=
  K_eq_of_least obsA [2] 5 (by simp [obsA]) (by
    intro m hm
    interval_cases m <;> simp [obsA])

/-- **Inside the band the order reverses**: two mutually simulating observers (overhead 1
    each way) rank `[0]` and `[1]` oppositely. -/
theorem order_reverses_inside_band :
    CanSimulate obsA obsB 1 ∧ CanSimulate obsB obsA 1
      ∧ kolmogorovComplexity obsA [0] < kolmogorovComplexity obsA [1]
      ∧ kolmogorovComplexity obsB [1] < kolmogorovComplexity obsB [0] := by
  refine ⟨obsA_sim_obsB, obsB_sim_obsA, ?_, ?_⟩
  · rw [K_obsA_zero, K_obsA_one]; omega
  · rw [K_obsB_zero, K_obsB_one]; omega

/-- **Non-vacuity of the outside-band theorem** on the same pair: `[1]` vs `[2]`. -/
theorem order_agrees_outside_band_witness :
    kolmogorovComplexity obsB [1] < kolmogorovComplexity obsB [2] :=
  order_observer_free_outside_band obsA obsB 1 1 obsA_sim_obsB obsB_sim_obsA [1] [2]
    ⟨1, by simp [obsA]⟩ ⟨5, by simp [obsB]⟩ (by rw [K_obsA_one, K_obsA_two]; omega)

/-! ## K. Non-vacuity of `IsUniversal` -/

theorem exists_universal : ∃ U : UniversalInterpreter, U.IsUniversal := by
  haveI : Countable UInt8 := Function.Injective.countable (f := UInt8.toNat)
    (fun a b h => UInt8.toNat_inj.mp h)
  obtain ⟨f, hf⟩ := exists_surjective_nat (List UInt8)
  exact ⟨⟨fun p => some (f p)⟩, fun x => by obtain ⟨p, hp⟩ := hf x; exact ⟨p, by simp [hp]⟩⟩


/-! ## P. Prober additions -/

/-! ### P1. The producibility hypotheses are redundant -/

theorem producible_of_K_pos {U : UniversalInterpreter} {x : List UInt8}
    (h : 0 < kolmogorovComplexity U x) : ∃ p, U.eval p = some x := by
  by_contra hne
  unfold kolmogorovComplexity at h
  rw [dif_neg hne] at h
  omega

theorem K_eq_zero_of_not_producible {U : UniversalInterpreter} {x : List UInt8}
    (h : ¬ ∃ p, U.eval p = some x) : kolmogorovComplexity U x = 0 := by
  unfold kolmogorovComplexity
  rw [dif_neg h]

theorem K_pos_of_Klen_pos {U : UniversalInterpreter} {x : List UInt8}
    (h : 0 < Klen U x) : 0 < kolmogorovComplexity U x := by
  by_contra hne
  have h0 : kolmogorovComplexity U x = 0 := by omega
  simp [Klen, bitLen, h0] at h

/-- Index-level stability with NO producibility hypothesis: the gap hypothesis and the two
simulations already force both strings to be producible where it matters. -/
theorem order_observer_free_outside_band_strong (U₁ U₂ : UniversalInterpreter) (c₁₂ c₂₁ : ℕ)
    (h₁₂ : CanSimulate U₁ U₂ c₁₂) (h₂₁ : CanSimulate U₂ U₁ c₂₁) (x y : List UInt8)
    (hgap : kolmogorovComplexity U₁ x + c₁₂ + c₂₁ < kolmogorovComplexity U₁ y) :
    kolmogorovComplexity U₂ x < kolmogorovComplexity U₂ y := by
  obtain ⟨p, hp⟩ := producible_of_K_pos (U := U₁) (x := y) (by omega)
  obtain ⟨q, hq, -⟩ := h₂₁ p y hp
  have hyle := kolmogorov_simulate_le U₁ U₂ c₁₂ h₁₂ y ⟨q, hq⟩
  by_cases hx : ∃ p, U₁.eval p = some x
  · have hxle := kolmogorov_simulate_le U₂ U₁ c₂₁ h₂₁ x hx
    omega
  · have hx2 : ¬ ∃ p, U₂.eval p = some x := by
      rintro ⟨p', hp'⟩
      obtain ⟨q', hq', -⟩ := h₁₂ p' x hp'
      exact hx ⟨q', hq'⟩
    have := K_eq_zero_of_not_producible hx2
    omega

/-- Bit-level stability with NO producibility hypothesis. -/
theorem beauty_order_stable_beyond_sim_const_strong (U V : UniversalInterpreter) (a b : ℕ)
    (hUV : CanSimulateBits U V a) (hVU : CanSimulateBits V U b) (x y : List UInt8)
    (hgap : Klen U x + a + b < Klen U y) :
    Klen V x < Klen V y := by
  obtain ⟨p, hp⟩ := producible_of_K_pos (K_pos_of_Klen_pos (U := U) (x := y) (by omega))
  obtain ⟨q, hq, -⟩ := hVU p y hp
  have h2 := Klen_le_of_canSimulateBits hUV y ⟨q, hq⟩
  by_cases hx : ∃ p, U.eval p = some x
  · have h1 := Klen_le_of_canSimulateBits hVU x hx
    omega
  · have hx2 : ¬ ∃ p, V.eval p = some x := by
      rintro ⟨p', hp'⟩
      obtain ⟨q', hq', -⟩ := hUV p' x hp'
      exact hx ⟨q', hq'⟩
    have h0 : Klen V x = 0 := by simp [Klen, bitLen, K_eq_zero_of_not_producible hx2]
    omega

/-! ### P2. `Nodup` is necessary -/

/-- With a repeated datum no interpreter at all realises the ranking `K = i`. -/
theorem ranking_fails_with_duplicate (x : List UInt8) :
    ¬ ∃ V : UniversalInterpreter,
      ∀ (i : ℕ) (hi : i < [x, x].length), kolmogorovComplexity V [x, x][i] = i := by
  rintro ⟨V, h⟩
  have a := h 0 (by simp)
  have b := h 1 (by simp)
  simp only [List.getElem_cons_zero, List.getElem_cons_succ] at a b
  omega

/-! ### P3. The exact reverse simulation constant of a pet machine -/

/-- The reference machine simulates the pet observer at overhead `c` iff every pet's reference
complexity exceeds its rank by at most `c`.  (So the least constant is `max_i (K_U xs[i] - i)`,
not `max_i K_U xs[i]`.) -/
theorem canSimulate_petInterp_iff (U : UniversalInterpreter) (xs : List (List UInt8))
    (hprod : ∀ x ∈ xs, ∃ p, U.eval p = some x) (c : ℕ) :
    CanSimulate U (petInterp U xs) c ↔
      ∀ (i : ℕ) (hi : i < xs.length), kolmogorovComplexity U xs[i] ≤ i + c := by
  constructor
  · intro h i hi
    obtain ⟨q, hq, hle⟩ := h i xs[i] (by simp [petInterp, hi])
    have := K_le_of_eval U q xs[i] hq
    omega
  · intro h p x hp
    by_cases hlt : p < xs.length
    · simp only [petInterp, hlt, dif_pos] at hp
      have hx : xs[p] = x := Option.some.inj hp
      subst hx
      exact ⟨kolmogorovComplexity U xs[p], K_spec U _ (hprod _ (List.getElem_mem hlt)), h p hlt⟩
    · simp only [petInterp, hlt, dif_neg, not_false_eq_true] at hp
      exact ⟨p - xs.length, hp, by omega⟩

/-- The band of the ranking theorem: pet observer and reference machine simulate each other with
constants `xs.length` and `c`, where `c` bounds the pets' reference complexities. -/
theorem any_finite_beauty_ranking_realizable_banded (U : UniversalInterpreter)
    (hU : U.IsUniversal) (xs : List (List UInt8)) (hnd : xs.Nodup) (c : ℕ)
    (hc : ∀ (i : ℕ) (hi : i < xs.length), kolmogorovComplexity U xs[i] ≤ i + c) :
    ∃ V : UniversalInterpreter, V.IsUniversal ∧ CanSimulate V U xs.length ∧ CanSimulate U V c ∧
      ∀ (i : ℕ) (hi : i < xs.length), kolmogorovComplexity V xs[i] = i := by
  refine ⟨petInterp U xs, petInterp_universal U hU xs, petInterp_simulates U xs,
    (canSimulate_petInterp_iff U xs (fun x _ => hU x) c).mpr hc, fun i hi => ?_⟩
  have hev : (petInterp U xs).eval i = some xs[i] := by simp [petInterp, hi]
  apply le_antisymm (K_le_of_eval _ _ _ hev)
  by_contra hlt
  push Not at hlt
  have hspec := K_spec (petInterp U xs) xs[i] ⟨i, hev⟩
  generalize kolmogorovComplexity (petInterp U xs) xs[i] = j at hlt hspec
  have hj : j < xs.length := by omega
  have hev' : (petInterp U xs).eval j = some xs[j] := by simp [petInterp, hj]
  rw [hev'] at hspec
  have := (List.Nodup.getElem_inj_iff hnd).mp (Option.some.inj hspec)
  omega

/-! ### P4. The trajectory observers and the band -/

theorem trajInterp_simulates (U : UniversalInterpreter) (D : List UInt8) (k : ℕ) :
    CanSimulate (trajInterp U D k) U (k + 1) := by
  intro p x hp
  by_cases hx : x = D
  · exact ⟨k, by simp [trajInterp, hx], by omega⟩
  · by_cases hlt : p < k
    · have hne : p ≠ k := by omega
      exact ⟨p, by simp [trajInterp, hne, hlt, hp, hx], by omega⟩
    · have hne : p + 1 ≠ k := by omega
      have hnlt : ¬ p + 1 < k := by omega
      exact ⟨p + 1, by simp [trajInterp, hne, hnlt, hp, hx], by omega⟩

theorem simulates_trajInterp (U : UniversalInterpreter) (D : List UInt8) (k : ℕ)
    (hD : ∃ p, U.eval p = some D) :
    CanSimulate U (trajInterp U D k) (kolmogorovComplexity U D) := by
  intro p x hp
  by_cases hpk : p = k
  · have hx : D = x := by simpa [trajInterp, hpk] using hp
    subst hx
    exact ⟨kolmogorovComplexity U D, K_spec U D hD, by omega⟩
  · simp only [trajInterp, hpk, if_false] at hp
    rcases hu : U.eval (if p < k then p else p - 1) with _ | y
    · simp [hu] at hp
    · rw [hu] at hp
      by_cases hy : y = D
      · simp [hy] at hp
      · simp [hy] at hp
        subst hp
        exact ⟨if p < k then p else p - 1, hu, by split <;> omega⟩

/-- Trajectory theorem with its band made explicit: the observer at time `t` simulates `U` at
overhead `ℓ t + 1` and is simulated by `U` at overhead `K_U D`.  The forward constant is
unbounded in `t` exactly when the trajectory is. -/
theorem any_codeLength_trajectory_realizable_banded (U : UniversalInterpreter)
    (hU : U.IsUniversal) (D : List UInt8) (ℓ : ℕ → ℕ) :
    ∃ V : ℕ → UniversalInterpreter, (∀ t, (V t).IsUniversal) ∧
      (∀ t, CanSimulate (V t) U (ℓ t + 1)) ∧
      (∀ t, CanSimulate U (V t) (kolmogorovComplexity U D)) ∧
      ∀ t, kolmogorovComplexity (V t) D = ℓ t :=
  ⟨fun t => trajInterp U D (ℓ t), fun t => trajInterp_universal U hU D (ℓ t),
   fun t => trajInterp_simulates U D (ℓ t), fun t => simulates_trajInterp U D (ℓ t) (hU D),
   fun t => K_trajInterp U D (ℓ t)⟩

/-- Consequence of stability applied to the trajectory: with a UNIFORM simulation constant `c`
(observer at each time simulates `U` at overhead `c`), the code length of `D` is bounded, so an
unbounded trajectory is impossible.  This is the constraint the free theorem lacks. -/
theorem trajectory_bounded_of_uniform_sim (U : UniversalInterpreter) (V : ℕ → UniversalInterpreter)
    (c : ℕ) (D : List UInt8) (hD : ∃ p, U.eval p = some D)
    (hsim : ∀ t, CanSimulate (V t) U c) (t : ℕ) :
    kolmogorovComplexity (V t) D ≤ kolmogorovComplexity U D + c :=
  kolmogorov_simulate_le (V t) U c (hsim t) D hD

/-! ### P5. Bit-level witnesses -/

/-- Bit-level reversal inside the band: same toy pair, bit units, one bit each way. -/
theorem bit_order_reverses_inside_band :
    CanSimulateBits obsA obsB 1 ∧ CanSimulateBits obsB obsA 1
      ∧ Klen obsA [0] < Klen obsA [1] ∧ Klen obsB [1] < Klen obsB [0] := by
  refine ⟨(CanSimulate.toBits obsA_sim_obsB), (CanSimulate.toBits obsB_sim_obsA), ?_, ?_⟩
  · simp [Klen, bitLen, K_obsA_zero, K_obsA_one]
  · simp [Klen, bitLen, K_obsB_zero, K_obsB_one]

/-- Far program at index 62 (bit length 5) so the BIT gap exceeds the band 1 + 1. -/
def bitA : UniversalInterpreter where
  eval := fun p => if p = 0 then some [0] else if p = 1 then some [1]
    else if p = 62 then some [2] else none

def bitB : UniversalInterpreter where
  eval := fun p => if p = 0 then some [1] else if p = 1 then some [0]
    else if p = 62 then some [2] else none

theorem bitA_sim_bitB : CanSimulate bitA bitB 1 := by
  intro p x hp
  simp only [bitB] at hp
  by_cases h0 : p = 0
  · subst h0; simp at hp; subst hp; exact ⟨1, by simp [bitA], by omega⟩
  · by_cases h1 : p = 1
    · subst h1; simp at hp; subst hp; exact ⟨0, by simp [bitA], by omega⟩
    · by_cases h5 : p = 62
      · subst h5; simp at hp; subst hp; exact ⟨62, by simp [bitA], by omega⟩
      · simp [h0, h1, h5] at hp

theorem bitB_sim_bitA : CanSimulate bitB bitA 1 := by
  intro p x hp
  simp only [bitA] at hp
  by_cases h0 : p = 0
  · subst h0; simp at hp; subst hp; exact ⟨1, by simp [bitB], by omega⟩
  · by_cases h1 : p = 1
    · subst h1; simp at hp; subst hp; exact ⟨0, by simp [bitB], by omega⟩
    · by_cases h5 : p = 62
      · subst h5; simp at hp; subst hp; exact ⟨62, by simp [bitB], by omega⟩
      · simp [h0, h1, h5] at hp

theorem K_bitA_one : kolmogorovComplexity bitA [1] = 1 :=
  K_eq_of_least bitA [1] 1 (by simp [bitA]) (by
    intro m hm
    have : m = 0 := by omega
    subst this; simp [bitA])

theorem K_bitA_two : kolmogorovComplexity bitA [2] = 62 :=
  K_eq_of_least bitA [2] 62 (by simp [bitA]) (by
    intro m hm
    have h62 : m ≠ 62 := by omega
    by_cases h0 : m = 0
    · subst h0; simp [bitA]
    · by_cases h1 : m = 1
      · subst h1; simp [bitA]
      · simp [bitA, h0, h1, h62])

theorem bitLen_one : bitLen 1 = 1 := by
  unfold bitLen; exact (Nat.log_eq_iff (by norm_num)).mpr ⟨by norm_num, by norm_num⟩

theorem bitLen_sixtytwo : bitLen 62 = 5 := by
  unfold bitLen; exact (Nat.log_eq_iff (by norm_num)).mpr ⟨by norm_num, by norm_num⟩

/-- **Non-vacuity of the bit-level stability theorem**: gap 1 + 1 + 1 < 5 on a concrete
mutually simulating pair. -/
theorem bit_order_agrees_outside_band_witness : Klen bitB [1] < Klen bitB [2] :=
  beauty_order_stable_beyond_sim_const bitA bitB 1 1 (CanSimulate.toBits bitA_sim_bitB) (CanSimulate.toBits bitB_sim_bitA)
    [1] [2] ⟨1, by simp [bitA]⟩ ⟨62, by simp [bitB]⟩
    (by simp only [Klen, K_bitA_one, K_bitA_two, bitLen_one, bitLen_sixtytwo]; omega)


/-! ## S. Skeptic additions (2026-10-05) -/

/-! ### S1. The "trajectory" is a Skolemised pointwise statement -/
theorem trajectory_iff_pointwise (D : List UInt8) :
    (∀ ℓ : ℕ → ℕ, ∃ V : ℕ → UniversalInterpreter, (∀ t, (V t).IsUniversal) ∧
      ∀ t, kolmogorovComplexity (V t) D = ℓ t) ↔
    (∀ k : ℕ, ∃ V : UniversalInterpreter, V.IsUniversal ∧ kolmogorovComplexity V D = k) := by
  constructor
  · intro h k
    obtain ⟨V, hu, hk⟩ := h (fun _ => k)
    exact ⟨V 0, hu 0, hk 0⟩
  · intro h ℓ
    choose V hV using h
    exact ⟨fun t => V (ℓ t), fun t => (hV _).1, fun t => (hV _).2⟩

/-! ### S2. In BIT units the index ranking has ties -/
theorem bitLen_two : bitLen 2 = 1 := by
  unfold bitLen; exact (Nat.log_eq_iff (by norm_num)).mpr ⟨by norm_num, by norm_num⟩

/-- ANY observer satisfying the conclusion of `any_finite_beauty_ranking_realizable` on a list of
length ≥ 3 gives the 2nd and 3rd datum the SAME code length in bits. -/
theorem index_ranking_ties_in_bits (V : UniversalInterpreter) (xs : List (List UInt8))
    (h : ∀ (i : ℕ) (hi : i < xs.length), kolmogorovComplexity V xs[i] = i) (h3 : 2 < xs.length) :
    Klen V (xs[1]'(by omega)) = Klen V (xs[2]'(by omega)) := by
  simp only [Klen, h 1 (by omega), h 2 (by omega), bitLen_one, bitLen_two]

/-! ### S3. Repair: a bit-level ranking theorem -/
def powPet (U : UniversalInterpreter) (xs : List (List UInt8)) : UniversalInterpreter where
  eval := fun p => if h : bitLen p < xs.length then
      (if p + 1 = 2 ^ bitLen p then some xs[bitLen p] else none)
    else U.eval (p + 1 - 2 ^ xs.length)

theorem bitLen_pow_pred (i : ℕ) : bitLen (2 ^ i - 1) = i := by
  unfold bitLen
  have : 2 ^ i - 1 + 1 = 2 ^ i := Nat.sub_add_cancel Nat.one_le_two_pow
  rw [this]; exact Nat.log_pow (by norm_num) i

theorem bitLen_shift (p n : ℕ) :
    bitLen (p + 2 ^ n - 1) ≤ bitLen p + n ∧ n ≤ bitLen (p + 2 ^ n - 1) := by
  have h1 : 1 ≤ 2 ^ n := Nat.one_le_two_pow
  have e : p + 2 ^ n - 1 + 1 = p + 2 ^ n := by omega
  unfold bitLen; rw [e]
  constructor
  · have hlt : p + 1 < 2 ^ (Nat.log 2 (p + 1) + 1) := Nat.lt_pow_succ_log_self (by norm_num) _
    have : p + 2 ^ n < 2 ^ (Nat.log 2 (p + 1) + n + 1) := by
      calc p + 2 ^ n ≤ (p + 1) * 2 ^ n := by nlinarith
        _ < 2 ^ (Nat.log 2 (p + 1) + 1) * 2 ^ n := Nat.mul_lt_mul_of_pos_right hlt (by positivity)
        _ = 2 ^ (Nat.log 2 (p + 1) + n + 1) := by ring
    exact Nat.lt_succ_iff.mp (Nat.log_lt_of_lt_pow (by omega) this)
  · exact Nat.le_log_of_pow_le (by norm_num) (by omega)

theorem powPet_eval_shift (U : UniversalInterpreter) (xs : List (List UInt8)) (p : ℕ) :
    (powPet U xs).eval (p + 2 ^ xs.length - 1) = U.eval p := by
  have h1 : 1 ≤ 2 ^ xs.length := Nat.one_le_two_pow
  have hn := (bitLen_shift p xs.length).2
  have hnot : ¬ bitLen (p + 2 ^ xs.length - 1) < xs.length := by omega
  simp only [powPet, hnot, dif_neg, not_false_eq_true]
  congr 1; omega

/-- **Bit-level ranking**: for every duplicate-free list there is a surjective observer, running
every reference program at `xs.length` extra BITS, whose code length in bits of the `i`-th datum
is exactly `i` (a STRICT ranking in the paper's unit). -/
theorem any_finite_bit_ranking_realizable (U : UniversalInterpreter) (hU : U.IsUniversal)
    (xs : List (List UInt8)) (hnd : xs.Nodup) :
    ∃ V : UniversalInterpreter, V.IsUniversal ∧ CanSimulateBits V U xs.length ∧
      ∀ (i : ℕ) (hi : i < xs.length), Klen V xs[i] = i := by
  refine ⟨powPet U xs, ?_, ?_, ?_⟩
  · intro x; obtain ⟨p, hp⟩ := hU x; exact ⟨_, (powPet_eval_shift U xs p).trans hp⟩
  · intro p x hp
    exact ⟨_, (powPet_eval_shift U xs p).trans hp, (bitLen_shift p xs.length).1⟩
  · intro i hi
    have hb := bitLen_pow_pred i
    have h1 : 1 ≤ 2 ^ i := Nat.one_le_two_pow
    have hev : (powPet U xs).eval (2 ^ i - 1) = some xs[i] := by
      have e : 2 ^ i - 1 + 1 = 2 ^ i := by omega
      simp only [powPet, e, hb, if_true]
      rw [dif_pos hi]
    have hK : kolmogorovComplexity (powPet U xs) xs[i] = 2 ^ i - 1 := by
      apply K_eq_of_least _ _ _ hev
      intro m hm hem
      have hle : bitLen m ≤ i := hb ▸ bitLen_mono (by omega)
      have hlt : bitLen m < xs.length := by omega
      simp only [powPet, hlt, dif_pos] at hem
      split_ifs at hem with hpow
      have := (List.Nodup.getElem_inj_iff hnd).mp (Option.some.inj hem)
      rw [this] at hpow; omega
    rw [Klen, hK, hb]

/-! ### S4. Index-additive `CanSimulate` excludes the one-bit-prefix simulation -/
def halfInterp (U : UniversalInterpreter) : UniversalInterpreter where
  eval := fun p => if p % 2 = 0 then U.eval (p / 2) else none

theorem halfInterp_simBits (U : UniversalInterpreter) : CanSimulateBits (halfInterp U) U 1 := by
  intro p x hp
  refine ⟨2 * p, by simp [halfInterp, hp], ?_⟩
  unfold bitLen
  calc Nat.log 2 (2 * p + 1) ≤ Nat.log 2 ((p + 1) * 2) := Nat.log_mono_right (by omega)
    _ = Nat.log 2 (p + 1) + 1 := Nat.log_mul_base (by omega) (by omega)

theorem halfInterp_universal (U : UniversalInterpreter) (hU : U.IsUniversal) :
    (halfInterp U).IsUniversal := by
  intro x; obtain ⟨p, hp⟩ := hU x; exact ⟨2 * p, by simp [halfInterp, hp]⟩

/-- For a bijective reference enumeration, the machine that reads one prefix bit simulates it at
one extra BIT but at NO additive index constant. -/
theorem halfInterp_not_indexSim (U : UniversalInterpreter)
    (hinj : ∀ p q x, U.eval p = some x → U.eval q = some x → p = q)
    (htot : ∀ p, ∃ x, U.eval p = some x) (c : ℕ) : ¬ CanSimulate (halfInterp U) U c := by
  intro h
  obtain ⟨x, hx⟩ := htot (c + 1)
  obtain ⟨q, hq, hle⟩ := h (c + 1) x hx
  simp only [halfInterp] at hq
  split_ifs at hq with hpar
  have := hinj _ _ _ hq hx
  omega

theorem exists_bijective_universal : ∃ U : UniversalInterpreter, U.IsUniversal ∧
    (∀ p q x, U.eval p = some x → U.eval q = some x → p = q) ∧ (∀ p, ∃ x, U.eval p = some x) := by
  haveI : Countable UInt8 := Function.Injective.countable (f := UInt8.toNat)
    (fun a b h => UInt8.toNat_inj.mp h)
  obtain ⟨d⟩ := nonempty_denumerable (List UInt8)
  let e : List UInt8 ≃ ℕ := Denumerable.eqv _
  refine ⟨⟨fun p => some (e.symm p)⟩, fun x => ⟨e x, by simp⟩, ?_, fun p => ⟨_, rfl⟩⟩
  intro p q x hp hq
  simp only [Option.some.injEq] at hp hq
  exact e.symm.injective (hp.trans hq.symm)

/-- So the index-level band theorem's hypothesis fails for a standard universal pair. -/
theorem index_band_hypothesis_fails_for_prefix_pair : ∃ U V : UniversalInterpreter,
    U.IsUniversal ∧ V.IsUniversal ∧ CanSimulateBits V U 1 ∧ ∀ c, ¬ CanSimulate V U c := by
  obtain ⟨U, hU, hinj, htot⟩ := exists_bijective_universal
  exact ⟨U, halfInterp U, hU, halfInterp_universal U hU, halfInterp_simBits U,
    halfInterp_not_indexSim U hinj htot⟩

/-! ### S5. Index level: the band edge is included (non-strict gap suffices) -/
theorem order_observer_free_at_band_edge (U₁ U₂ : UniversalInterpreter) (c₁₂ c₂₁ : ℕ)
    (h₁₂ : CanSimulate U₁ U₂ c₁₂) (h₂₁ : CanSimulate U₂ U₁ c₂₁) (x y : List UInt8)
    (hx : ∃ p, U₁.eval p = some x) (hy : ∃ p, U₁.eval p = some y) (hxy : x ≠ y)
    (hgap : kolmogorovComplexity U₁ x + c₁₂ + c₂₁ ≤ kolmogorovComplexity U₁ y) :
    kolmogorovComplexity U₂ x < kolmogorovComplexity U₂ y := by
  obtain ⟨p, hp⟩ := hy
  obtain ⟨q, hq, -⟩ := h₂₁ p y hp
  obtain ⟨p', hp'⟩ := hx
  obtain ⟨q', hq', -⟩ := h₂₁ p' x hp'
  have hyle := kolmogorov_simulate_le U₁ U₂ c₁₂ h₁₂ y ⟨q, hq⟩
  have hxle := kolmogorov_simulate_le U₂ U₁ c₂₁ h₂₁ x ⟨p', hp'⟩
  have hsx := K_spec U₂ x ⟨q', hq'⟩
  have hsy := K_spec U₂ y ⟨q, hq⟩
  rcases Nat.lt_or_ge (kolmogorovComplexity U₂ x) (kolmogorovComplexity U₂ y) with h | h
  · exact h
  · have heq : kolmogorovComplexity U₂ x = kolmogorovComplexity U₂ y := by omega
    rw [heq, hsy] at hsx
    exact absurd (Option.some.inj hsx).symm hxy

/-! ### S6. The `_strong` bit lemma's extra coverage is the junk branch -/
/-- `[9]` is not producible by obsA/obsB (K = 0 by the else-branch); `_strong` then "proves" it is
strictly more beautiful than a producible string. -/
theorem strong_form_junk_instance : Klen bitB [9] < Klen bitB [2] :=
  beauty_order_stable_beyond_sim_const_strong bitA bitB 1 1 (CanSimulate.toBits bitA_sim_bitB)
    (CanSimulate.toBits bitB_sim_bitA) [9] [2]
    (by
      have h9 : ¬ ∃ p, bitA.eval p = some [9] := by
        rintro ⟨p, hp⟩
        simp only [bitA] at hp
        split_ifs at hp <;> simp at hp
      simp only [Klen, K_eq_zero_of_not_producible h9, K_bitA_two, bitLen_sixtytwo]
      simp [bitLen])

theorem bitB_nine_not_producible : ¬ ∃ p, bitB.eval p = some [9] := by
  rintro ⟨p, hp⟩
  simp only [bitB] at hp
  split_ifs at hp <;> simp at hp

end SchmidhuberScope.C10

#print axioms SchmidhuberScope.C10.trajectory_iff_pointwise
#print axioms SchmidhuberScope.C10.index_ranking_ties_in_bits
#print axioms SchmidhuberScope.C10.any_finite_bit_ranking_realizable
#print axioms SchmidhuberScope.C10.index_band_hypothesis_fails_for_prefix_pair
#print axioms SchmidhuberScope.C10.order_observer_free_at_band_edge
#print axioms SchmidhuberScope.C10.strong_form_junk_instance
#print axioms SchmidhuberScope.C10.bitB_nine_not_producible
