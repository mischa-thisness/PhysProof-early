/-
Scoping file (designer, lens algorithmic_core, 2026-10-04). NOT part of the build.

Paper S3.8-3.10 ("any objective theory of what is good art must take the subjective observer as a
parameter"), S3.13 ("Once a joke is known, however, it is not funny any more, because additional
compression progress is impossible"), S3.2 ("it will profit from creating some sort of internal
'symbol' or code ... representing itself").

Part A (bit units) is copied from design_algorithmic_core_03_budget.lean.
  H. observer relativity: any finite beauty ranking is realised by a universal observer;
     rankings separated by more than the simulation constants are shared
  I. the joke budget: finitely many laughs per datum, at most (initial code length) - K + c
  J. post-processing: K(g x) under a machine that applies g is at most K(x); self-model corollary
  K. a universal interpreter exists (non-vacuity of `IsUniversal`)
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

/-! ## I. The joke budget -/

/-- For a non-increasing ℕ-valued code length, strict improvements plus the final length never
exceed the initial length. -/
theorem card_strict_descents_add_le (f : ℕ → ℕ) (hf : Antitone f) (n : ℕ) :
    ((range n).filter (fun s => f (s + 1) < f s)).card + f n ≤ f 0 := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [range_add_one, filter_insert]
    have hstep : f (n + 1) ≤ f n := hf (Nat.le_succ n)
    by_cases h : f (n + 1) < f n
    · rw [if_pos h, card_insert_of_notMem (by simp)]
      omega
    · rw [if_neg h]
      omega

/-- **A joke is funny at most finitely often.**  For a learner whose two-part code length of a
FIXED datum `D` never increases, the number of steps at which it strictly improves is at most
(initial code length) − K(D) + c. -/
theorem joke_budget (U : UniversalInterpreter) (V : ℕ → UniversalInterpreter) (m : ℕ → ℕ)
    (c : ℕ) (D : List UInt8)
    (hprod : ∀ s, ∃ p, (V s).eval p = some D)
    (hcharged : ∀ s, CanSimulateBits U (V s) (m s + c))
    (hmono : Antitone (fun s => m s + Klen (V s) D)) (n : ℕ) :
    ((range n).filter (fun s => m (s + 1) + Klen (V (s + 1)) D < m s + Klen (V s) D)).card
      + Klen U D ≤ m 0 + Klen (V 0) D + c := by
  have h1 := card_strict_descents_add_le (fun s => m s + Klen (V s) D) hmono n
  have h2 := Klen_le_of_canSimulateBits (hcharged n) D (hprod n)
  simp only at h1
  omega

/-- Counter-model: without monotonicity the POSITIVE PART of the progress is unbounded
(forget and relearn).  Code length alternating 1, 0, 1, 0, ... -/
theorem clipped_progress_unbounded (k : ℕ) :
    ∑ s ∈ range (2 * k), ((if s % 2 = 0 then 1 else 0 : ℕ) - (if (s + 1) % 2 = 0 then 1 else 0 : ℕ))
      = k := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [show 2 * (k + 1) = 2 * k + 1 + 1 by ring, sum_range_succ, sum_range_succ, ih]
    have h1 : (2 * k) % 2 = 0 := by omega
    have h2 : (2 * k + 1) % 2 = 1 := by omega
    have h3 : (2 * k + 1 + 1) % 2 = 0 := by omega
    simp [h1, h2, h3]

/-! ## J. Post-processing and the self-model -/

/-- The machine that runs `U` and then applies `g` to the output. -/
def postInterp (U : UniversalInterpreter) (g : List UInt8 → List UInt8) : UniversalInterpreter where
  eval := fun p => (U.eval p).map g

/-- Post-processing never lengthens the shortest program. -/
theorem K_postInterp_le (U : UniversalInterpreter) (g : List UInt8 → List UInt8) (x : List UInt8)
    (hx : ∃ p, U.eval p = some x) :
    kolmogorovComplexity (postInterp U g) (g x) ≤ kolmogorovComplexity U x :=
  K_le_of_eval _ _ _ (by
    show (U.eval (kolmogorovComplexity U x)).map g = some (g x)
    rw [K_spec U x hx]; rfl)

/-- **A self-model costs a constant, whatever the length of the life.**  If the full history is
`g` applied to the observations (`g` inserts the agent's own actions, computed from what it has
seen), and the reference machine runs "`U` followed by `g`" at `cSelf` extra bits, then the full
history costs at most `cSelf` bits more than the observations alone. -/
theorem selfModel_costs_constant (U : UniversalInterpreter) (g : List UInt8 → List UInt8)
    (cSelf : ℕ) (hself : CanSimulateBits U (postInterp U g) cSelf)
    (obs : List UInt8) (hobs : ∃ p, U.eval p = some obs) :
    Klen U (g obs) ≤ Klen U obs + cSelf := by
  have hprod : ∃ p, (postInterp U g).eval p = some (g obs) :=
    ⟨kolmogorovComplexity U obs, by
      show (U.eval (kolmogorovComplexity U obs)).map g = some (g obs)
      rw [K_spec U obs hobs]; rfl⟩
  have h1 := Klen_le_of_canSimulateBits hself (g obs) hprod
  have h2 : Klen (postInterp U g) (g obs) ≤ Klen U obs := bitLen_mono (K_postInterp_le U g obs hobs)
  omega

/-! ## K. Non-vacuity of `IsUniversal` -/

theorem exists_universal : ∃ U : UniversalInterpreter, U.IsUniversal := by
  haveI : Countable UInt8 := Function.Injective.countable (f := UInt8.toNat)
    (fun a b h => UInt8.toNat_inj.mp h)
  obtain ⟨f, hf⟩ := exists_surjective_nat (List UInt8)
  exact ⟨⟨fun p => some (f p)⟩, fun x => by obtain ⟨p, hp⟩ := hf x; exact ⟨p, by simp [hp]⟩⟩

end SchmidhuberScope.AlgoCore

#print axioms SchmidhuberScope.AlgoCore.any_finite_beauty_ranking_realizable
#print axioms SchmidhuberScope.AlgoCore.beauty_order_not_determined_by_data
#print axioms SchmidhuberScope.AlgoCore.beauty_order_stable_beyond_sim_const
#print axioms SchmidhuberScope.AlgoCore.joke_budget
#print axioms SchmidhuberScope.AlgoCore.clipped_progress_unbounded
#print axioms SchmidhuberScope.AlgoCore.selfModel_costs_constant
#print axioms SchmidhuberScope.AlgoCore.exists_universal
#print axioms SchmidhuberScope.AlgoCore.any_codeLength_trajectory_realizable
